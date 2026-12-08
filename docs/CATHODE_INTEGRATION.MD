# Cathode and level-script integration

## Scope

`tools/CATHODE_EXPORTER` uses CathodeLib 0.12.2 at upstream commit `e89c3ef7ab654de65402a8fd333d0899cfc7c2d9`. It parsed all 36 shipped `COMMANDS.PAK` level graphs and scanned their function entities. The filtered audit contains 943 AI-related entities in `research/generated/cathode_ai_entities.json`.

## Menace-manager setup

Thirteen `NPC_SetupMenaceManager` entities were recovered. Shared xenomorph archetypes contain default instances; explicit mission instances include:

| Level/composite | Progression | Aggressive |
|---|---:|---|
| Challenge Map 16 | 0.4 | true |
| Challenge Map 16 | 0.8 | true |
| M32 Race to Free the Torrens | 0.7 | true |
| M10 Hospital E3 | 0.5 | true |

Cathode calls the property `AgressiveMenace` with one “g”; the behavior-node/executable string also contains `AggressiveMenace`. Both spellings are preserved because different serialization layers expose them.

## Dynamic intensity and context switching

Eighty-nine `NPC_AlienConfig` functions select BML configurations. Story and DLC scripts switch among `MILD`, `MODERATE`, `INTENSE`, `CANTEEN`, and Crew Expendable variants. Salvage waves change intensity per wave.

The shared `Archetypes\Gameplay\BackstagePlayerDetection` composite contains transitions among:

- `BACKSTAGEHOLD`
- `MODERATE`
- `BACKSTAGEALERT`

This is direct scripting evidence that player/backstage detection changes the active pressure configuration rather than merely changing an animation state.

## Backstage navigation and search

Fifty `PathfindingAlienBackstageNode` entities were found. Shared marker archetypes encode vertical positions of approximately `-4.25`, `-6`, and `-9` metres, `extra_cost = 1`, `open_on_reset = true`, and a flamethrower cancellation value of `20`. These are explicit routed backstage nodes, not evidence of unconstrained teleportation.

Thirty `JOB_AreaSweep` instances establish the shared area-sweep job. One `NPC_DefineBackstageAvoidanceArea` appears in the docking-platform level. Additionally, hundreds of `NPC_SuspiciousItem` entities carry `DetectableByBackstageAlien`, tying ordinary world stimuli to the off-stage alien system.

## Compiled behavior databases

All 36 `BEHAVIOR_TREE.DB` files decoded successfully. Each contains the same seven top-level registrations:

1. `alien_behave`
2. `android_behave`
3. `NoBehaviour`
4. `NPC_Human_behave`
5. `PlayerBehaviour`
6. `facehugger_behave`
7. `NPC_innocent_behave`

The database is therefore a per-level top-level behavior registry. The detailed alien policy remains in the global modular behavior-tree assets analyzed elsewhere.

## Reproduction

```powershell
dotnet run --project .\tools\CATHODE_EXPORTER -c Release -- `
  'D:\SteamLibrary\steamapps\common\Alien Isolation' `
  '.\research\generated\cathode_ai_entities.json'

python .\tools\decode_behavior_tree_db.py `
  'D:\SteamLibrary\steamapps\common\Alien Isolation\DATA\ENV\PRODUCTION' `
  '.\research\generated\behavior_tree_db.json'
```

Dummy resource tables are intentionally supplied to CathodeLib because this analysis needs script logic and parameters, not renderable/collision resource resolution. Functions that depend on those resource indices are outside this filtered result.
