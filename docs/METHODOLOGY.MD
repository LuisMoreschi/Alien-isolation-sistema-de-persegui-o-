# Methodology and reproducibility

## Installation analyzed

The analysis targets the Windows Steam installation located at `D:\SteamLibrary\steamapps\common\Alien Isolation` on 2026-07-31. `research/generated/evidence_manifest.csv` records SHA-256 hashes for the executable and core AI artifacts, making build comparisons possible without copying proprietary files.

## Procedure

1. Inventory the installation and identify behavior, config, per-level behavior DB, navigation, and executable artifacts.
2. Parse every behavior XML with the Python standard library.
3. Count node classes, comments, attributes, and cross-file references.
4. Extract printable ASCII and UTF-16LE strings from `AI.exe` and BML configs with byte offsets.
5. Filter executable strings only for discovery; retain offsets and the full relevant result set for audit.
6. Recover focused x86 routines and map operands to serialized fields and live structures.
7. Instrument identified read-only decision boundaries in a local offline session.
8. Validate traces against independently recovered equations, thresholds, latches, and transitions.
9. Correlate internal names with published descriptions, keeping primary/local evidence distinct from secondary interpretation.

Reproduce with:

```powershell
python .\tools\analyze_ai_assets.py 'D:\SteamLibrary\steamapps\common\Alien Isolation' .\research\generated
```

## Evidence levels

- **High:** directly represented in shipped identifiers or parseable assets, usually in more than one artifact.
- **Medium:** best-fit relationship among directly observed components, but not a verified runtime call path.
- **Low/speculative:** plausible explanation lacking enough artifact support; excluded from the central reconstruction.

## Deep-reversal additions

The second phase added Capstone x86 disassembly with PE RVA/file-offset mapping, direct function reconstruction, serialized-field recovery, effective-config getter mapping, full BML attribute decoding, CathodeLib parsing of every shipped level graph, compiled behavior-database decoding, and ASLR-safe Frida tracing. Generated assembly ranges are individually hashed in `research/generated/MENACE_DISASSEMBLY.json`; `BUILD_SIGNATURES.json` supplies relocatable byte fingerprints for the analyzed build.

Two gameplay sessions were captured in Survivor Mode. The first observes a complete menace-manager mode cycle and its progression/count setters. The expanded trace observes micro-brain motivation and sense-condition evaluations, including visual, flashlight, flamethrower-effect, movement-noise, and combat-noise transitions. Trace validators recompute the documented invariants rather than treating log presence alone as confirmation.

## Limitations

This is a focused static-and-dynamic reconstruction, not recovered source code. The executable is stripped of normal function symbols, though RTTI names, parameter names, class names, and a source path remain. The BML decoder recovers template inheritance and typed values for the AlienConfig family; unknown fields remain labeled rather than guessed. Behavior databases and all level scripting graphs are inventoried and decoded to the extent needed for this system.

The runtime captures cover representative Survivor gameplay, not every campaign script, animation, navigation side effect, or difficulty combination. Several subordinate controller classes are invoked through vtables whose original source symbols were stripped; their interfaces and roles are reconstructed, while invented class names are deliberately avoided. Runtime observations, instruction-level facts, asset facts, and clean-room proposals are labeled separately throughout the repository.
