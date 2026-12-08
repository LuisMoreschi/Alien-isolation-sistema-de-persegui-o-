# Findings

## Confirmed from shipped files

| Finding | Evidence | Confidence |
|---|---|---|
| A dedicated menace manager exists | Executable source-path string `behavior_manager/menace_manager.cpp`; menace class/action identifiers | High |
| Pressure is gauge-based and time-configurable | Executable and BML names for fill, decrease, cooldown, reset, and maximum menace count | High |
| Alien decisions use hierarchical behavior trees | 86 parseable Brainiac/Legend XML trees; 26 alien-prefixed trees and 1,033 alien nodes | High |
| Motivations arbitrate high-level alien behavior | 25 `ConditionHasMotivation` nodes across alien trees, including attack and backstage stalk motivations | High |
| Local action uses imperfect sensory state | 29 sense-activation conditions plus sense-history conditions | High |
| Search is spatial and stateful | routing-distance tests, search timers, last-search conditions, systematic-search modules | High |
| Off-stage stalking is a first-class subsystem | backstage state, sweeps, roles, timers, vent transitions and configs | High |
| Pacing has intensity templates | `MILD`, `MODERATE`, `MODERATELY_INTENSE`, `INTENSE`, plus specialized configs | High |
| Micro conditions consume live local sense channels | recovered evaluators plus visual/light/flame/movement/combat runtime transitions | High |

## Strong reconstruction

The menace manager likely raises and relaxes encounter pressure using a time-filled gauge. On reaching a relevant condition, it selects or enables a menace opportunity subject to cooldown, count, spatial exclusion, and backstage sweep constraints. The alien behavior tree receives high-level motivations/permissions and resolves them against immediate senses, target state, route distance, and local feasibility.

This explains the characteristic experience: the alien is kept near enough to matter, but does not receive a continuous exact player-location command at the micro level. The player experiences a hunting agent whose local failures and searches remain legible while overall pacing stays authored.

Confidence: **high for identified components and recovered menace paths; medium for the complete cross-system interpretation**. Static x86 reversal recovers gauge update, mode setters, reset, completion, and quota/event paths. A live trace is still needed to establish which paths execute in a particular encounter and how frequently.

## Claims not established by this research

- The precise coordinate or region passed from supervisor to alien.
- Whether all “director” behavior is inside `menace_manager.cpp` or split across other managers.
- A hard distance tether value that applies universally.
- Arbitrary teleportation during normal unscripted hunting.
- Machine learning or persistent per-player profiling.
- The often-repeated claim that the alien has “100 behavior nodes, with only 30 active.” The shipped XML contains more nodes; that statement may describe a runtime subset, an older build, or a simplified presentation.

## Design interpretation

The system divides responsibility cleanly:

- The macro layer asks, “How much pressure should the player feel, and where can the next menace plausibly develop?”
- The micro layer asks, “Given my current motivation and evidence, what can I do right now?”

That separation is the reusable design pattern. It permits dramatic pacing without destroying the internal credibility of the agent.
