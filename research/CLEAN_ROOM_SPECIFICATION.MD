# Clean-Room Two-Layer Monster AI Specification

## Status

This document is an engine-independent behavioral specification derived from the evidence. It is not Creative Assembly source and does not require game assets. Research-compatible values belong in an optional preset; the public model is generalized for any stalking or pursuing agent.

## Deterministic inputs

At tick `n`, the core consumes an immutable `WorldSnapshot`, `MonsterSnapshot`, resolved `MonsterProfile`, prior `SystemState`, explicit `delta_time`, and a seedable RNG state. Engine queries are forbidden during policy evaluation.

Minimum world facts:

- monotonic simulation time and tick index;
- participant validity, position region, objective progress, and recent pressure eligibility;
- monster lifecycle, target, frontstage/backstage state, route status, and action acknowledgement;
- current stimuli plus remembered stimuli with age and confidence;
- host-provided navigation/ingress candidates with reachability and visibility facts;
- script directives and profile-selection changes.

## Macro state

```text
PressureState
  mode: Normal | Aggressive
  progression: float [0,1]
  completed_opportunities: integer >= 0
  event_quota_progress: integer >= 0
  enabled: bool
  candidate_latched: bool
  cooldown_remaining: seconds >= 0
  decrease_delay_remaining: seconds >= 0
  active_candidate_id: optional stable identifier
  rng_state: complete serializable state
```

An Alien: Isolation-inspired compatibility policy advances an eligible candidate by:

```text
increment = (1 - candidate_progression)
          / max(effective_fill_seconds, 0.5)
          * fixed_step_scale
```

The recovered build uses `fixed_step_scale = 1/60`. A portable host should instead either tick at the documented fixed rate or express an equivalent explicit time policy; it must never silently mix variable delta time with a fixed-step preset.

Aggressive completion increments `completed_opportunities`, switches to normal, resets/initializes the normal controller, and emits a diagnostic reason. Normal eligibility may switch to aggressive subject to maximum count, cooldown, spatial rules, and candidate validity. Script directives may set mode, progression, profile, and reset semantics, but are recorded as explicit overrides.

## Macro output contract

The macro returns a declarative `PressureDecision`:

```text
mode, progression, urgency, candidate_region, allowed_roles,
ingress_constraints, exclusion_constraints, expiry_tick,
reason_code, evidence[], state_delta
```

It does not return movement vectors or perfect target coordinates. The host may reject or defer an opportunity and must acknowledge that result on a later tick.

## Micro state and arbitration

The micro agent owns perception memory, motivation flags, timers, gauges, target state, active module, pending action, pathfinding-failure history, and frontstage/backstage traversal state.

Arbitration uses ordered guarded modules or a semantically equivalent deterministic priority system:

1. lifecycle, death, suspend, reset, and pathfinding recovery;
2. scripted/cinematic and damage control;
3. despawn, breakout, withdrawal, and ambush;
4. threat-aware and attack;
5. suspect-target and hiding-player responses;
6. suspicious-item investigation and systematic search;
7. stalk and backstage fallback.

Every module returns `Ineligible`, `Running`, `Succeeded`, `Failed`, or a declarative action request. A rejected/failed request feeds back into the next tick rather than being treated as success.

## Perception and memory

Stimuli are typed records with source, observed region/position, confidence, creation tick, last-confirmed tick, and optional target identity. Visual, auditory, touch, damage, light, and game-specific channels remain distinct. Memory decay and cross-sense combination are configurable and deterministic.

The director may increase opportunity pressure, but the micro agent searches from its own stimulus memory unless an explicit omniscience policy is enabled. Omniscience must be visible in configuration and telemetry.

## Search, threat, and attack

Suspicious investigation progresses through initial reaction, approach, close inspection, wait/group response, and local search. Systematic search consumes a region and search history, not an exact hidden target position.

Threat-aware behavior considers recent visual retention, route distance, weapon/target threat, flame exposure, vent opportunities, and timers. Attack is separated into eligibility/precondition and execution/core modules. Attack termination, chase continuation, vent flank, grapple, and retreat remain guarded by local feasibility.

## Offstage contract

Backstage/offstage movement uses host-approved nodes and ingress edges. Every transition records source node, destination node, ingress kind, reason, and host result. A compatibility policy may hide traversal presentation, but may not mutate the monster to an arbitrary frontstage point without an explicit teleport policy.

## Tick order

1. Validate input and resolve configuration inheritance.
2. Apply prior host acknowledgements.
3. Age stimuli, timers, cooldowns, and gauges.
4. Evaluate script/profile changes.
5. Update macro pressure and produce at most one opportunity state transition.
6. Update perception memory.
7. Evaluate micro arbitration and produce declarative action requests.
8. Resolve internal conflicts deterministically.
9. Commit the next immutable state and telemetry batch.
10. Return decisions for later host acknowledgement.

## Persistence and replay

Serialized state includes schema/config version, all macro and micro state, active/pending identifiers, timers, gauges, memories, profile inheritance result, tick index, numeric precision policy, and complete RNG state. Restoring at tick `n` with identical subsequent inputs must produce byte-equivalent decisions.

## Required invariants

- progressions and normalized gauges remain finite and within declared bounds;
- counts never become negative and do not exceed policy limits without an explicit override event;
- only one macro mode is active;
- action requests have stable IDs and receive at most one terminal acknowledgement;
- failed pathfinding cannot silently complete an action;
- no hidden wall clock, global RNG, or engine singleton enters deterministic policy;
- configuration inheritance is acyclic or fails with an actionable diagnostic;
- every mode/module transition emits a reason code;
- save/restore preserves future decisions exactly.

## Compatibility boundary

Recovered constants and ordering can define an `AlienIsolationInspired` preset, clearly labeled as research-derived. Other monsters can replace pressure formulas, module order, senses, ingress policy, and combat actions without modifying the deterministic core. Exact game names and copyrighted data must not leak into the generic API or redistributed default assets.
