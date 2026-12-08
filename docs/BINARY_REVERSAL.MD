# Binary reversal

## Build and addressing

The analyzed `AI.exe` is PE32/x86 with image base `0x00400000`. Addresses below are preferred-image virtual addresses for the executable identified in `research/generated/evidence_manifest.csv`. ASLR relocates them at runtime.

## `ActionSetMenaceManager` property loader — `0x004103F0`

This 124-byte function is a concrete behavior-node/Cathode property loader. It performs case-insensitive property lookup through `0x0040C380`, converts booleans by comparing text with `True`, and converts the progression value with a string-to-float routine.

Recovered object layout:

| Offset | Type | Property |
|---:|---|---|
| `+0x08` | byte/bool | `AggressiveMenace` |
| `+0x09` | byte/bool | `ResetMenaceGauge` |
| `+0x0C` | float | `ProgressionFraction` |

Equivalent pseudocode:

```cpp
void SetMenaceAction::Load(Properties* p) {
    if (auto v = p->FindInsensitive("AggressiveMenace"))
        aggressive = !strcmp(v->text, "True");
    if (auto v = p->FindInsensitive("ResetMenaceGauge"))
        resetGauge = !strcmp(v->text, "True");
    if (auto v = p->FindInsensitive("ProgressionFraction"))
        progressionFraction = parseFloat(v->text);
}
```

## Behavior-node execution bridge — `0x004103A0`

The node retrieves the menace manager from the behavior/game context at `context + 0x34D0`. It passes the progression float and reset flag to one of two methods selected by the aggressive flag, then writes behavior status `9` to the result object.

```cpp
BehaviorStatus SetMenaceAction::Execute(Context* context) {
    MenaceManager* manager = *(MenaceManager**)((byte*)context + 0x34D0);
    if (aggressive)
        manager->SetAggressive(progressionFraction, resetGauge); // 0x006F42D0
    else
        manager->SetNormal(progressionFraction, resetGauge);     // 0x006F4520
    return STATUS_9;
}
```

This proves that scripted/behavior-node properties feed a persistent global manager rather than directly commanding an alien action.

## Aggressive transition — `0x006F42D0`

The method:

1. Changes manager mode at `+0x1E4` to `1`.
2. Performs a player/global-state eligibility check and may clear the byte at `+0x1F4` based on the menace counter at `+0x1F5`.
3. Clamps a spatial/config-derived value to a minimum of `10.0`.
4. Selects different controller operations depending on whether `ProgressionFraction < 1.0`.
5. Optionally resets a subordinate gauge/history object at `+0x1E0` when `ResetMenaceGauge` is true.
6. Stops/resets normal-mode controller state and enables manager processing through `0x006CE9C0`.

The subordinate objects at `+0x19C`, `+0x1AC`, and `+0x1BC` are polymorphic controllers (their operations are indirect vtable calls). Their exact production class names remain unresolved, so the documentation names them by role rather than inventing symbols.

## Normal transition — `0x006F4520`

This is structurally parallel to the aggressive method but sets mode `0`, uses the other component of the spatial/config pair, resets both controller tracks, marks byte `+0x1F2`, and enables processing. It has the same `(float progressionFraction, bool resetGauge)` calling convention.

## Manager update/completion — `0x006F4720`

This function accepts a frame/time delta. Unless subordinate state `+0x79` suppresses accumulation, it adds the delta to `subordinate(+0x1E0)->+0x6C`. When the subordinate state/index at `+0x74` reaches at least `3`, it stops one controller. If current mode is aggressive (`+0x1E4 == 1`), it:

- increments the menace counter byte at `+0x1F5`;
- reads current progression from the controller at `+0x19C`;
- switches mode back to normal;
- initializes the normal controller from global/player-indexed configuration data, clamped to at least `10.0`;
- performs an additional player-state condition; below a `0.4` threshold it pushes a `0.35` controller value;
- re-enables manager processing.

This is direct evidence for a stateful pressure cycle: aggressive menace completion increments history/count and transitions back into a normal accumulation state.

## Fixed update and autonomous mode switching — `0x006FBEB0`

This is the central manager tick. It first refuses to advance when the game/context is paused or when relevant player-state flags are absent. It resolves the current player entity, validates it, and runs candidate/eligibility checks. When a viable menace opportunity exists, it computes an increment equivalent to:

```cpp
increment = (1.0f - candidateProgression)
          * (1.0f / EffectiveConfig.menace_gauge_seconds_to_fill)
          * (1.0f / 60.0f);
AdvanceAndComplete(increment);
```

The `1/60` value is stored as the double at `0x016410C0`. `EffectiveConfig` is not a single BML struct: getter functions add the current player/difficulty modifier struct to the active alien configuration struct before clamping. This explains the shipped `*_modifier` identifiers.

After updating the subordinate gauge, the function evaluates mode `+0x1E4`:

- **Normal mode (`0`)** compares accumulated/current thresholds and can transition to aggressive mode (`1`). On transition it checks the current menace count against the effective maximum, initializes the aggressive controller from effective config, and enables processing.
- **Aggressive mode (`1`)** updates the active controller against sweep geometry/configuration. When its completion predicate succeeds, it increments the menace counter, returns to normal mode, initializes the normal controller, and enables processing.

This establishes that the manager is not only a script-controlled switch. Scripts can force progression/mode, but the fixed update autonomously advances and transitions the pressure cycle using player state, candidate suitability, configuration, and modifier data.

## Effective configuration getters

The executable loader stores the following BML fields in the active configuration structure:

| Config offset | BML property | Getter |
|---:|---|---:|
| `+0x28` | `menace_gauge_decrease_time` | controller-specific |
| `+0x2C` | `menace_cool_down_time` | controller-specific |
| `+0x30` | `meance_deemed_time` | `0x006E2D00` reads this same offset for one sweep calculation |
| `+0x34` | `max_menaces` | `0x006E2D50` |
| `+0x38` | `menace_gauge_seconds_to_fill` | `0x006E2DC0` |

`0x006E2D50` adds base and modifier `max_menaces`, clamps the result to at least `1.0`, and truncates it to an integer. `0x006E2DC0` adds base and modifier gauge-fill values and clamps to at least `0.5`. Other getters at `0x006E2C60` and `0x006E2CB0` combine the first two spatial fields and clamp them to at least `10.0`.

## Reset/start helper — `0x006FC3F0`

This helper clears the menace counter and multiple latch bytes, obtains a small randomized/state value, and starts aggressive mode with progression `1.0` or `0.0` depending on its boolean argument. It provides a concrete implementation behind full/empty menace reset behavior.

## Quota/event path — `0x00733570`

Another manager entry point increments byte `+0x1F6` and compares it with randomized/state quota byte `+0x1F7`. When that quota is reached it increments the menace count at `+0x1F5`, obtains effective `max_menaces` through `0x006E2D50`, and, on reaching the maximum, signals a related context object at `context + 0x34F0`. That signal path clears the count/latches and starts a fresh aggressive cycle.

This confirms that `max_menaces` is an enforced encounter quota with a script/event consequence, not a passive telemetry value.

## Important constants

| Address | Float | Observed use |
|---:|---:|---|
| `0x011BED34` | `1.0` | progression branch threshold |
| `0x012F1C18` | `10.0` | minimum derived spatial/config value |
| `0x011BB280` | `-1.0` | subordinate reset sentinel |
| `0x011BC084` | `0.4` | completion/player-state threshold |
| `0x01236E34` | `0.35` | controller value applied below that threshold |

## Confidence boundary

Function addresses, branches, fields, constants, and calls above are direct disassembly facts. Semantic names such as `SetAggressive` and “controller” are analyst-assigned. Exact subordinate class names and the world-space meaning of the indexed configuration pair require further RTTI/vtable recovery or runtime type inspection.
