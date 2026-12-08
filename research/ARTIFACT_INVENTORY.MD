# AI-relevant artifact inventory

## Directly analyzed

- `AI.exe` — 32-bit Windows executable; retained strings, RTTI class names, parameter names, and one menace-manager source path.
- `DATA/BEHAVIOR/*.XML` — 86 parseable authoring trees, including 26 alien-prefixed modules.
- `DATA/ALIENCONFIGS/*.BML` — binary XML-like configuration templates for menace and backstage sweep behavior.
- `DATA/BINARY_BEHAVIOR/_DIRECTORY_CONTENTS.BML` — compiled behavior directory/index.

## Vendored source subset

`research/SOURCE_ASSETS` contains exact copies of all 26 `DATA/BEHAVIOR/ALIEN*.XML` trees, all 13 `DATA/ALIENCONFIGS/*.BML` configurations, and `DATA/ALIEN_ATTACK_DATA.TXT`. These permit inspection of the core micro-AI policy and macro configuration without reaching back into the game directory. Hashes remain traceable through the generated manifest.

## Identified for future work

- `DATA/ENV/PRODUCTION/*/WORLD/BEHAVIOR_TREE.DB` — per-level compiled behavior data.
- `DATA/ENV/PRODUCTION/*/WORLD/CUTSCENE_DIRECTOR_DATA.BIN` — cutscene director data; name alone does not imply AI Director behavior.
- Per-level `NAV_MESH`, `TRAVERSAL`, `SPOTTING_POSITIONS`, `CRAWL_SPACE_SPOTTING_POSITIONS`, `ASSAULT_POSITIONS`, and `PATH_BARRIER_RESOURCES` — navigation and tactical substrates.
- Cathode level scripting resources such as `COMMANDS.PAK` and `RESOURCES.BIN` — probable location of level-specific menace-manager setup nodes and scripted overrides.

## Naming trap

`CUTSCENE_DIRECTOR_DATA.BIN` should not be treated as evidence of the macro AI Director. “Director” is overloaded: cinematic/cutscene direction and encounter pacing are separate concepts unless a runtime link is demonstrated.
