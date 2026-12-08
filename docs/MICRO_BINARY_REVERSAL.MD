# Micro-Brain Binary Reversal

## Scope

The authoring XML establishes tree structure; these recovered x86 evaluators establish how two important node types consume live runtime state. Addresses apply only to the executable identified by `BUILD_SIGNATURES.json`.

## `ConditionHasMotivation` evaluator — `0x006D3630`

The node stores `MotivationType` as a 32-bit enum at node offset `+0x14`. The evaluator accepts a behavior context, follows `context + 0x31EC` to the current agent-motivation state, range-checks `(motivation - 1)` against 34, and jumps through a table at `0x006D3824`. Each case returns the truth value of the corresponding motivation byte/state member.

```cpp
bool ConditionHasMotivation::Evaluate(BehaviorContext* context) {
    AgentMotivations* state = *(AgentMotivations**)((byte*)context + 0x31EC);
    if (!state || motivation < 1 || motivation > 35)
        return false;
    return state->value_for(motivation) != 0; // recovered jump-table cases
}
```

The XML enum suffixes provide direct mappings for the alien subset: attack 1, despawn 2, systematic search 5, stalk 6, backstage stalk 7, shot 8, suspect response 9, threat aware 10, suspicious item 22, stun damage 24, breakout 25, player hide 26, and ambush 29. Cinematic is encoded as zero and follows the evaluator's default/range behavior; runtime logging retains it because it exists in the alien tree but does not reinterpret the out-of-range path.

## `ConditionIsSenseActivationAbove` evaluator — `0x006D2D10`

Recovered node layout:

| Offset | Type | Meaning |
|---:|---|---|
| `+0x14` | integer | sense index |
| `+0x18` | integer | activation threshold |
| `+0x1C` | byte/bool | require the sense's active flag |

The evaluator indexes two context arrays: a value pointer at `context + 0x3160 + 4*sense` and an active-state pointer at `context + 0x3180 + 4*sense`. It fails if either pointer is null, if `value->+0x14` is below the threshold, or—when required—if `activeState->+0x14` is false.

```cpp
bool ConditionIsSenseActivationAbove::Evaluate(BehaviorContext* context) {
    Value* value = context->sense_values[sense];       // base +0x3160
    Active* active = context->sense_active[sense];     // base +0x3180
    if (!value || !active || value->activation < threshold)
        return false;
    return !requireActive || active->active;
}
```

This proves that local behavior conditions evaluate a thresholded live sense channel and optional activation latch, rather than querying an omniscient director result.

## Runtime instrumentation

`menace_trace.js` hooks both evaluator entries and emits only state changes per `(node, behavior_context)` pair. `MOTIVATION_CONDITION` records the enum/name and boolean result. `SENSE_CONDITION` records sense, threshold, live activation, active latch, and result. Transition-only logging avoids a per-frame flood while preserving eligibility changes.

These hooks are read-only. A runtime event proves the evaluator ran with the recorded values; absence of an event does not prove a node or sense was absent because unchanged results are deliberately suppressed.
