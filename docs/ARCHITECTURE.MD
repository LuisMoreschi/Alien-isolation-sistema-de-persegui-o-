# Reconstructed architecture

## High-level model

```text
Player/world state ─────────────────────────────────────────────┐
  position, objective, recent pressure, senses, navigation     │
                                                               v
                  MACRO: MENACE / PACING MANAGER
                  - menace gauge accumulation/decrease
                  - menace count and cooldown
                  - target/objective exclusion radii
                  - backstage sweep distances/times
                  - intensity templates and modifiers
                                   │
                  motivations / role eligibility / area choices
                                   │
                                   v
                  MICRO: ALIEN BEHAVIOR TREE
                  - motivation gates
                  - auditory/visual sense thresholds
                  - target and routing distance
                  - timers, gauges, flags and probability
                  - search / threat-aware / attack / withdraw
                  - frontstage ↔ backstage via vents
                                   │
                                   v
                  movement, search, ambush, attack, retreat
```

The arrow from macro to micro is deliberately described as influence rather than direct control. Static data proves both layers and their shared concepts, but a precise runtime call graph requires dynamic tracing or disassembly beyond this repository's evidence.

## Macro layer

`AI.exe` retains the source path `game/source/behavior_manager/menace_manager.cpp` and identifiers for a `SetMenaceManager` behavior action, menace resets, aggressive menace, and four core parameters:

- `menace_gauge_seconds_to_fill`
- `max_menaces`
- `menace_cool_down_time`
- `menace_gauge_decrease_time`

The BML templates add `meance_deemed_time` (spelling preserved), sweep duration changes, vent-attract time, target/objective exclusion radii, role timeouts, sweep-box geometry, and backstage sweep distance/idle/ambush/killtrap controls. Template names range from `MILD` through `INTENSE`, with specialized backstage configurations.

This is best modeled as a stateful pressure controller. A gauge rises toward a menace event, can cool or decrease, and is constrained by counts and spatial/temporal rules. “Director” is the common explanatory name; the strongest shipped implementation name is **menace manager**.

## Micro layer

Detailed recovered menace-manager call paths are documented in `BINARY_REVERSAL.MD`. The fixed-update path applies a `1/60` frame factor to an increment proportional to `(1 - candidate_progression) / effective_fill_seconds`; separate setters control aggressive/normal modes, scripted progression, and reset, while quota logic compares accumulated menace count with the configured maximum.

The 26 `ALIEN*.XML` files contain 1,033 behavior nodes in this installation. They form a modular hierarchy through 39 referenced-behavior nodes. Frequent mechanisms include selectors, sequences, branch decorators, timers, sense activation tests, motivations, routing-distance tests, character flags, vents, and backstage status.

Representative behavior modules:

- `ALIEN_BEHAVE.XML`: top-level motivation-driven arbitration.
- `ALIEN_ALL_SEARCH_VARIANTS.XML`: search mode selection.
- `ALIEN_SYSTEMATIC_SEARCH.XML`: systematic local search.
- `ALIEN_THREAT_AWARE.XML`: target-aware response and attack transitions.
- `ALIEN_ATTACK.XML` / `ALIEN_ATTACK_CORE.XML`: attack policy and execution.
- `ALIEN_BACKSTAGE_STALK.XML`: off-stage stalking and area sweep.
- `ALIEN_SCRIPTED_WITHDRAWL.XML`: explicit withdrawal path (original misspelling).

See `MICRO_BRAIN.MD` for the complete top-level order, attack composition, threat-aware paths, vent logic, search behavior, and concrete XML tuning values.

## Frontstage and backstage

The shipped vocabulary distinguishes `Backstage` state and navigation nodes from ordinary on-map stalking. Behavior nodes can sweep backstage areas, choose killtraps, move to backstage through the nearest vent, wait on backstage timers, and return to frontstage. This supports encounter pacing without requiring visible traversal for every repositioning event.

It does not, by itself, prove arbitrary teleportation. The behavior trees explicitly refer to movement through vents, while other respawn/script systems may exist elsewhere.

## Search and imperfect information

The micro tree tests visual sense activation, any-sense history, last-search time, target state, and routing distance. The director is widely described as knowing player and alien position, but the local behavior is not handed a perfect attack command: it searches based on sensory and motivational state. The architectural trick is asymmetry—the supervisor can bias the hunt while the creature still has to resolve the player locally.

## Adaptation versus learning

Static evidence supports configurable probabilities, gates, senses, timers, flags, difficulty modifiers, and behavior unlock-style structure. It does not demonstrate machine learning, model training, or persistent statistical learning of a specific player. “Learns you” should therefore be treated as player-facing shorthand unless runtime evidence establishes a persistent adaptation mechanism.
