param(
    [string]$GameRoot = 'D:\SteamLibrary\steamapps\common\Alien Isolation',
    [string]$Output = (Join-Path $PSScriptRoot '..\research\generated')
)
$ErrorActionPreference = 'Stop'
python (Join-Path $PSScriptRoot 'analyze_ai_assets.py') $GameRoot $Output
python (Join-Path $PSScriptRoot 'analyze_micro_brain.py') (Join-Path $PSScriptRoot '..\research\SOURCE_ASSETS\BEHAVIOR') $Output
python (Join-Path $PSScriptRoot 'hash_source_assets.py') (Join-Path $PSScriptRoot '..\research\SOURCE_ASSETS') (Join-Path $Output 'SOURCE_ASSET_HASHES.json')
python (Join-Path $PSScriptRoot 'decode_alienconfig_bml.py') (Join-Path $GameRoot 'DATA\ALIENCONFIGS') (Join-Path $Output 'alienconfigs_decoded.json')
python (Join-Path $PSScriptRoot 'decode_behavior_tree_db.py') (Join-Path $GameRoot 'DATA\ENV\PRODUCTION') (Join-Path $Output 'behavior_tree_db.json')
python (Join-Path $PSScriptRoot 'x86_string_xrefs.py') (Join-Path $GameRoot 'AI.exe') (Join-Path $Output 'ai_xrefs.json')
python (Join-Path $PSScriptRoot 'x86_string_xrefs.py') (Join-Path $GameRoot 'AI.exe') (Join-Path $Output 'micro_runtime_xrefs.json') --pattern 'CONDITION_HAS_MOTIVATION|ConditionHasMotivation|MotivationType|CBB_AGENT_MOTIVATION|CHARACTER_BB_ENTRY_AGENT_MOTIVATION|CONDITION_IS_SENSE_ACTIVATION_ABOVE|ConditionIsSenseActivationAbove|SenseType|CBB_SENSE_ABOVE'
python (Join-Path $PSScriptRoot 'extract_menace_disassembly.py') (Join-Path $GameRoot 'AI.exe') (Join-Path $Output 'MENACE_DISASSEMBLY.ASM')
python (Join-Path $PSScriptRoot 'generate_build_signatures.py') (Join-Path $GameRoot 'AI.exe') (Join-Path $Output 'BUILD_SIGNATURES.json')
dotnet run --project (Join-Path $PSScriptRoot 'CATHODE_EXPORTER') -c Release -- $GameRoot (Join-Path $Output 'cathode_ai_entities.json')
