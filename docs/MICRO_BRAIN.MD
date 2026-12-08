# Alien Micro-Brain Reconstruction

## What this layer is

The alien's local decision system is an authored, modular behavior tree, not a neural network. The shipped top-level registration names it `alien_behave`; `ALIEN_BEHAVE.XML` is a linear selector that gates referenced subtrees with motivations, senses, timers, flags, target state, and routing tests. Earlier children of a linear selector are evaluated before later children, but document order alone does not prove that every child is continuously eligible at runtime.

The repository contains the complete alien-specific XML set used by this reconstruction: 26 files, 1,033 `Node` elements. `tools/analyze_micro_brain.py` regenerates class counts, module references, ordered motivations, enum vocabulary, and the parameter table in `research/generated/alien_micro_brain.json` and `alien_micro_brain_parameters.csv`.

## Top-level selection order

Before the motivation-driven section, `ALIEN_BEHAVE.XML` handles repeated pathfinding failure, target switching, primary damage response, suspension, reset, death, and other lifecycle/control cases. Motivation checks then occur in this document order:

1. despawn
2. cinematic
3. stun damage
4. breakout
5. shot
6. backstage stalk
7. ambush
8. threat aware
9. attack
10. breakout and backstage checks associated with flame/unaware handling
11. suspect-target response
12. player hiding
13. high-priority suspicious item
14. systematic-search precondition and general search variants
15. medium- and low-priority suspicious items
16. backstage stalk, stalk, and final backstage fallback

Repeated motivation names are separate guarded branches, not duplicate evidence. Surrounding conditions determine which variant can run.

The top tree directly references 16 modules: breakout, scripted withdrawal, NPC-target handling, in-vent, ambush, threat-aware, attack, flamed-unaware, suspect-target response, player hiding, three suspicious-item variants, systematic-search precondition, all-search variants, and backstage stalk.

## Attack pipeline

`ALIEN_ATTACK.XML` composes `ALIEN_ATTACK_PRECONDITION.XML` followed by `ALIEN_ATTACK_CORE.XML`. The precondition family admits attack using target and sense state; the XML vocabulary explicitly includes visual, touched, flashlight, heard-combat, combined-sense, and damaged inputs. The core family uses attack-state flags, attack-ban/chase/flanked-vent timers, target visibility, routing distance, hiding state, grapple availability, and vent opportunities.

This is a guarded action pipeline: the high-level attack motivation does not prescribe every movement. Local conditions continue choosing chase, grapple/attack, vent flank, or termination behavior.

## Threat-aware state

`ALIEN_THREAT_AWARE.XML` is the largest specialized subtree (185 nodes). It separates reactions for flame exposure, close and very-close targets, whether a weapon is aimed, animation state, vent flanking, retained sight, and lost sight. Concrete authored values include:

- 20, 8, 5, 14, 12, and 9.5 routing-distance tests in distinct branches;
- a 0.5-second recent-visual check and a 0.5-second timer;
- 20/80 percentage branches;
- 30- and 25-second sensory decorators and a 120-second timer in a long-lived path;
- threat-aware timeout/visual-retention timers and `DONE_THREAT_AWARE` state.

These constants belong to distinct nodes and must not be collapsed into one universal detection radius or timeout.

## Vents, searching, and suspicious items

`ALIEN_IN_VENT.XML` reacts to visual, movement-noise, flashlight, and flamethrower-related state. It uses 1.5, 2, and 4 distance tests; 20-, 25-, and 30-second timer operations; vent-attract and vent-ban timers; and the `ALIEN_ALWAYS_KNOWS_WHEN_IN_VENT` flag. BML configuration separately supplies vent-attraction tuning, so behavior logic and difficulty/config data meet at runtime.

The common suspicious-item path is staged: react, approach, react at close range, wait/inspect, then search. Its explicit proximity tests are 15 and 8, with slow/fast/fastest movement choices in variants and a two-second facing action. `ALIEN_SYSTEMATIC_SEARCH_PRECONDITION.XML` allows the systematic branch when the sensed position has already been searched or relevant sensing/search state is within a 20-second window. This supports a shift from exact stimulus response to local systematic search without implying the director supplies the player's coordinates.

## Shared state vocabulary

Across the 26 XML files the analyzer finds eight sense types: visual, flashlight, touch, combined, heard combat, heard movement, damaged, and affected by flamethrower. Important timers cover suspect response delay, heightened senses, flanked vent attack, attack ban/chase, threat-aware timeout/visual retention, ambush timeout, vent ban/attract, backstage stalk, pathfinding failure, and recent NPC combat. The two explicit gauges in this XML subset are retreat and stun-damage gauges.

This is the clearest boundary between the conceptual brains: the menace manager controls encounter pressure and broad mode/progression, while this tree consumes local perceptual and agent state and decides concrete behavior. Level Cathode graphs can configure both sides, but no shipped artifact examined here shows a director node issuing frame-by-frame movement commands.

## Evidence limits

The XML proves authored structure, names, and constants. Static analysis does not by itself prove tick frequency, selector implementation details beyond the class semantics, or exact runtime values after all modifiers. Those questions require the supplied read-only runtime tracer or a debugger capture; no gameplay trace is represented as completed evidence here.
