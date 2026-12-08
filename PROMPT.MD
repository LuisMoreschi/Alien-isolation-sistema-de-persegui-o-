# Generalized Two-Layer Monster AI Implementation Prompt

Copy the prompt below into a capable coding agent when you are ready to build an engine-independent monster system from this research. Replace bracketed choices when known; otherwise the agent should choose sensible defaults and document them.

---

## Prompt

You are building a production-quality two-layer monster AI system based on the research repository:

`https://github.com/LuisMoreschi/Alien-isolation-sistema-de-persegui-o-`

Clone this repository (or use a local clone if one already exists) and treat it as read-only reference material. Every file path below is relative to the repository root. Do not use any other source for the research.

For the Unreal Engine 5 implementation, also read `Sistema_Perseguicao_UE5/README.md` and `Sistema_Perseguicao_UE5/CAMINHOS_BLUEPRINTS.md`; they define the target asset layout, Blueprint names, Blackboard keys and Behavior Tree structure. Target: Unreal Engine 5 (Blueprints, with C++ only where Blueprints cannot do the job).

Read the repository before designing or implementing anything. At minimum, study `README.MD`, `docs/ARCHITECTURE.MD`, `docs/BINARY_REVERSAL.MD`, `docs/MICRO_BRAIN.MD`, `docs/CONFIG_REFERENCE.MD`, `docs/CATHODE_INTEGRATION.MD`, `docs/RUNTIME_VALIDATION.MD`, and `research/EVIDENCE_MAP.MD`. Use machine-readable files under `research/generated` when details need verification.

Treat confidence labels strictly: proven facts may define an Alien: Isolation-inspired compatibility preset; inferred behavior must remain configurable and must not be presented as exact; clean-room proposals are architecture guidance, not recovered proprietary source.

### Objective

Create a reusable library for any pursuing monster, predator, nemesis, stalker, boss, creature, or hostile agent. It must combine:

1. a macro pressure controller that decides when and where the creature should create tension;
2. a micro autonomous agent that decides what it can do from local perception and navigation state.

Use generalized terminology in the public API: `PressureDirector`, `MonsterAgent`, `Opportunity`, `Perception`, `Search`, `ThreatResponse`, `Attack`, `Retreat`, `OffstageArea`, and `Ingress`. Game-specific names belong only in an optional compatibility preset.

Do not require *Alien: Isolation*, Cathode, Steam, native hooks, binaries, or shipped assets at runtime. Do not copy or redistribute game code or assets.

### Technical direction

- Target `[LANGUAGE AND RUNTIME]`; if unspecified, choose a mature cross-platform runtime and explain the choice.
- Separate a deterministic policy core from engine adapters.
- Consume immutable world snapshots and return declarative decisions; never move or spawn entities directly from core policy.
- Make time explicit and monotonic. Never read wall-clock time inside policy code.
- Use a seedable RNG whose complete state can be saved and restored.
- Identical configuration, seed, ticks, snapshots, and host acknowledgements must produce identical output.
- Make research-derived constants a named compatibility preset, not universal hard-coded behavior.
- Express senses, navigation, animation, combat, and scripting through typed host interfaces.
- Prefer small composable state machines and behavior modules over a monolithic AI class.

### Required macro systems

Implement configurable pressure progression, fill/decrease/cooldown timing, aggressive and normal modes, opportunity quotas, reset behavior, spatial exclusion rules, offstage sweep/staging, ingress selection, and script overrides. Pressure may suggest a region or opportunity, but must not silently give the micro agent perfect target coordinates.

The macro output should contain reasons, urgency/progression, allowed roles, candidate region, constraints, and expiry—not frame-by-frame movement instructions.

### Required micro systems

Implement hierarchical or utility-composed modules for lifecycle/reset, local perception and memory, motivation arbitration, suspicious-stimulus investigation, systematic search, stalking, offstage/frontstage traversal, ambush, threat awareness, chase, attack, damage/stun response, retreat/withdrawal, pathfinding-failure recovery, and scripted overrides.

Perception must distinguish current evidence from remembered evidence. Support visual, auditory, touch, damage, light, and game-defined stimuli with configurable confidence/decay. All actions must check reachability, distance, target state, cooldowns, flags, animation/combat feasibility, and host acknowledgements.

### Host contract

Define clear types for world snapshots, monster snapshots, target snapshots, sensed stimuli, memory records, navigation candidates, offstage regions, ingress/vent points, pressure opportunities, script directives, decision batches, action results, configuration presets, telemetry, and deterministic saved state.

The host must acknowledge actions on a later tick as succeeded, partially succeeded, rejected, deferred, interrupted, or failed. Failed navigation and rejected actions must feed back into timers, flags, recovery, and alternative selection.

### Invariants and boundaries

- Macro policy can bias presence and opportunity; micro policy retains local action choice.
- No omniscient target location unless an explicit game policy enables it.
- Offstage repositioning must use host-approved transitions and must be observable in diagnostics.
- Pressure, timers, probabilities, distances, and thresholds must have documented units and validated ranges.
- Configuration inheritance must resolve deterministically and expose the final effective values.
- Save/restore must include all timers, modes, gauges, counters, memory, active branches, pending actions, and RNG state.
- Tick order and conflict resolution must be explicit.

### Testing requirements

Build unit tests for every formula, timer, state transition, selector/utility rule, memory decay, configuration inheritance, and action-result path. Add property tests for bounds and invariants; replay tests for byte-equivalent decisions; save/restore continuation tests; failure and pathfinding-recovery tests; macro/micro integration tests using an in-memory fake host; and tests proving multiple monster archetypes can be configured without changing core code.

Create scenarios for calm-to-pressure progression, scripted aggressive mode, quota exhaustion, cooldown/decrease, lost sight into search, stimulus investigation, vent/ingress stalking, threat-aware hesitation, chase/attack, damage-driven retreat, inaccessible target, and host rejection.

### Documentation and examples

Provide architecture and public API documentation, tick-order diagrams, configuration reference with units/defaults/ranges, evidence-to-compatibility mapping, a minimal host example, at least two contrasting monster archetypes, an offstage-stalker example, scripted encounter overrides, deterministic replay, save/restore, telemetry inspection, and engine-adapter guidance.

### Engineering quality

Use clear names and cohesive modules; validate configuration at startup; avoid globals and engine types in the core; document numeric precision; version saved-state/config schemas; keep generated build artifacts out of version control; and run formatting, static analysis, unit/integration/property tests, example builds, and package verification before completion.

### Workflow

1. Inspect all research and generated evidence.
2. Write an evidence-to-component matrix and implementation plan.
3. Define interfaces, invariants, tick order, decisions, acknowledgements, and serialization.
4. Implement the deterministic macro and micro cores in verified increments.
5. Add the research-inspired compatibility preset without leaking game-specific names into generic APIs.
6. Add multiple generalized monster examples and fake-host integration.
7. Run the complete verification suite.
8. Report implemented behavior, tests, assumptions, and remaining gaps.

Do not claim exact parity for behavior marked inferred or unresolved. Do not stop after scaffolding: complete and verify a usable library while safe, in-scope work remains.

---

Suggested information to append:

```text
Language/runtime: ...
Package name: ...
Target engines: ...
Monster archetypes: ...
Serialization preference: ...
Threading constraints: ...
Minimum platforms: ...
Repository/output directory: your Unreal project folder, e.g. D:\Games\Projetos\<seu projeto> (do not write into the research repository)
```
