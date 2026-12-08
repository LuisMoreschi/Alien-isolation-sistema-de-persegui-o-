# Evidence map

This file maps major claims to reproducible generated artifacts. Paths to proprietary originals are installation-relative.

| Claim | Original artifact | Generated evidence |
|---|---|---|
| Menace manager implementation exists | `AI.exe` | executable strings plus `generated/MENACE_DISASSEMBLY.ASM` and its hashed range manifest |
| Gauge/cooldown/decrease/count parameters exist | `AI.exe`; `DATA/ALIENCONFIGS/*.BML` | decoded configuration JSON/CSV and menace disassembly |
| Alien uses modular hierarchical behavior trees | `DATA/BEHAVIOR/ALIEN*.XML` | `generated/alien_behavior_summary.json`, `behavior_trees.json`, reference DOT |
| Motivations connect high-level state to behaviors | alien XML | `generated/alien_micro_brain.json` ordered motivations and references |
| Senses, timers, and distance govern local decisions | alien XML | `generated/alien_micro_brain.json` and `alien_micro_brain_parameters.csv` |
| Level scripts configure menace and alien profiles | 36 `COMMANDS.PAK` files | `generated/cathode_ai_entities.json` |
| Recovered mode/count/accumulator fields work in gameplay | exact `AI.exe`, Survivor Mode | `runtime/MENACE_TRACE.jsonl`, `generated/runtime_trace_summary.json` |
| Micro behavior uses thresholded local senses and motivation gates at runtime | exact `AI.exe`, Survivor Mode | `runtime/EXPANDED_MICRO_TRACE.jsonl`, generated summary/timeline and xrefs, `docs/MICRO_BINARY_REVERSAL.MD` |
| Backstage/vent stalking is first-class | executable, BML, alien XML | all three generated datasets |
| Core artifact identity | executable/config/tree files | `generated/evidence_manifest.csv` |

Useful exact executable-string offsets are stored as decimal byte offsets. They are file offsets from the extraction scan, not virtual addresses or function boundaries.

## Particularly probative identifiers

`menace_manager.cpp`, `menace_gauge_seconds_to_fill`, `menace_cool_down_time`, `menace_gauge_decrease_time`, `max_menaces`, `ResetMenaceGauge`, `ATOMIC_SET_MENACE_MANAGER`, `BACKSTAGE_STALK_MOTIVATION`, `ATOMIC_BACKSTAGE_AREA_SWEEP`, and `ATOMIC_MOVE_TO_BACKSTAGE_VIA_VENT_CLOSEST_TO_ALIEN`.

These names co-occur in the executable and overlap with schema strings in BML and concrete behavior nodes in XML, which is why the reconstructed model has higher confidence than a secondary-source-only account.
