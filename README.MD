# Alien: Isolation Two-Brains AI System Research

Reproducible static reverse engineering of *Alien: Isolation*'s paired AI architecture: the macro menace/pacing manager and the micro xenomorph behavior system.

This repository is written for two audiences:

- game-AI programmers who want a clear account of pressure-driven monster design;
- reverse engineers who want addresses, control flow, decoded configuration, level-graph evidence, confidence labels, and repeatable tools.

No reusable game library is implemented here. This is the research phase only. Ready to implement the generalized pattern? Give a coding agent the reusable [monster-system implementation prompt](PROMPT.MD).

## What are the two brains?

“Two brains” is a useful design description, not two neural networks. The shipped system separates responsibilities:

```mermaid
flowchart LR
    W[Player and world state] --> M[Macro menace manager]
    C[AlienConfig and level policy] --> M
    M --> P[Pressure, mode, progression, opportunity]
    P --> B[Micro alien behavior tree]
    S[Local senses, target, route, timers, flags] --> B
    B --> A[Search, stalk, vent, threaten, attack, withdraw]
    A --> W
```

The macro layer controls encounter pressure and broad opportunities. The micro layer chooses concrete actions from local sensory and navigation state. The evidence does not show a director issuing frame-by-frame movement commands or continuously revealing the player's exact position to the alien.

## Important results

- The analyzed PC `AI.exe` is 21,822,464 bytes, SHA-256 `dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90`.
- A dedicated menace manager is proven by shipped identifiers, configuration names, level actions, and recovered x86 control flow.
- Its fixed update uses a frame-scaled gauge increment proportional to `(1 - candidate_progression) / effective_fill_seconds`, with a `1/60` factor.
- Aggressive/normal setters, scripted progression/reset, completion, menace-count quota, reset/start, and configuration getters were recovered at instruction level.
- All 13 shipped AlienConfig BML files were decoded with inheritance; core presets range from mild to intense and change fill, cooldown, decrease, maximum menaces, sweep, and vent attraction.
- All 36 level `COMMANDS.PAK` graphs were parsed. They contain 13 menace-manager setup actions, 89 AlienConfig switches, 50 backstage nodes, 30 alien sweep jobs, and hundreds of backstage-detectability markers.
- All 36 `BEHAVIOR_TREE.DB` files register the same seven top-level behaviors, including `alien_behave`.
- The 26 alien XML trees contain 1,033 nodes. The reconstructed micro layer covers lifecycle arbitration, motivations, attack, threat-aware behavior, vents, search, suspicious items, ambush, backstage stalking, and withdrawal.
- Static evidence supports authored adaptation through gauges, probabilities, senses, timers, flags, difficulty templates, and scripts—not machine learning or persistent player profiling.
- A hash-attributed Survivor Mode trace validates a full `normal → aggressive → normal` cycle, two menace-count increments, the progression/reset arguments, and subordinate accumulator writes.
- A second 98-record Survivor trace validates micro-brain visual, flashlight, flame, movement-noise, and combat-noise gates; attack motivation true/false transitions; thresholds; active latches; and behavior-context reset.

Start with:

1. [Architecture](docs/ARCHITECTURE.MD)
2. [Recovered menace-manager binary logic](docs/BINARY_REVERSAL.MD)
3. [Alien micro-brain reconstruction](docs/MICRO_BRAIN.MD)
4. [Micro-brain x86 evaluators](docs/MICRO_BINARY_REVERSAL.MD)
5. [Decoded configuration reference](docs/CONFIG_REFERENCE.MD)
6. [Cathode level integration](docs/CATHODE_INTEGRATION.MD)
7. [Evidence-backed findings](docs/FINDINGS.MD)
8. [Runtime validation status and tracer](docs/RUNTIME_VALIDATION.MD)
9. [Method and limitations](docs/METHODOLOGY.MD)
10. [Claim-to-artifact evidence map](research/EVIDENCE_MAP.MD)
11. [Runtime experiment log](research/EXPERIMENT_LOG.MD)
12. [Coverage and remaining limits](research/COVERAGE_AUDIT.MD)
13. [Detailed system diagrams](docs/SYSTEM_DIAGRAMS.MD)
14. [Clean-room specification](research/CLEAN_ROOM_SPECIFICATION.MD)
15. [Generalized implementation prompt](PROMPT.MD)

## Menace manager in plain language

The manager accumulates pressure toward an encounter opportunity. A candidate's remaining progression, the effective fill duration, and a fixed frame factor determine the increment. Configuration and script actions can change mode, initial progression, reset behavior, cooldown/decrease behavior, and the permitted menace count. Level graphs also supply backstage nodes, sweeps, exclusion geometry, and alien profiles.

```mermaid
stateDiagram-v2
    [*] --> Normal
    Normal --> Normal: progression accumulates
    Normal --> Aggressive: aggressive setter
    Aggressive --> Aggressive: menace count/progression updates
    Aggressive --> Normal: normal setter
    Normal --> Normal: reset/start or scripted progression
```

This is best understood as a stateful pacing controller. It decides when pressure should rise or relax and constrains where menace can develop. It does not replace the alien's local decision process.

## Alien behavior in plain language

The top-level `alien_behave` selector first handles lifecycle and exceptional conditions, then evaluates motivation-gated branches such as despawn, cinematic, damage, breakout, ambush, threat-aware, attack, suspect response, hiding-player response, suspicious-item investigation, systematic search, stalk, and backstage stalk.

Attack is itself a composition of precondition and core trees. Threat-aware behavior branches on flame, distance, aimed weapons, retained or lost sight, animation state, and vent opportunities. Search moves from a stimulus toward staged local inspection and systematic area search. This separation lets macro pressure feel purposeful while preserving imperfect local knowledge.

```mermaid
flowchart TD
    T[Alien behavior-tree tick] --> L{Lifecycle or exceptional state?}
    L -->|yes| X[Despawn, cinematic, damage, or breakout]
    L -->|no| S[Read senses, target memory, timers, and flags]
    S --> M{Highest valid motivation}
    M --> A[Attack or ambush]
    M --> H[Threat-aware retreat or vent]
    M --> I[Investigate stimulus or suspicious item]
    M --> R[Systematic search or stalk]
    M --> B[Backstage stalk or idle fallback]
    A --> O[Animation, navigation, and combat actions]
    H --> O
    I --> O
    R --> O
    B --> O
    O --> T
```

## Repository layout

```text
docs/
  ARCHITECTURE.MD          Plain-language system and data flow
  BINARY_REVERSAL.MD       x86 addresses, fields, equations, pseudocode
  MICRO_BRAIN.MD           XML control flow, senses, timers, constants
  CONFIG_REFERENCE.MD      Decoded BML templates and inheritance
  CATHODE_INTEGRATION.MD   Level-script connections and examples
  RUNTIME_VALIDATION.MD    Trace procedure, scenarios, current limits
  SYSTEM_DIAGRAMS.MD       State, sequence, topology, and field diagrams
research/
  SOURCE_ASSETS/           Alien XML, AlienConfig BML, attack table
  generated/               Machine-readable catalogs and disassembly
  EVIDENCE_MAP.MD          Claim-to-artifact traceability
  ARTIFACT_INVENTORY.MD    Installation evidence inventory
  CLEAN_ROOM_SPECIFICATION.MD  Engine-independent behavioral contract
tools/
  *.py / run_analysis.ps1  Read-only extraction and analysis tools
  CATHODE_EXPORTER/        CathodeLib-based level graph exporter
  RUNTIME_TRACE/           Read-only Frida trace scripts
PROMPT.MD                  Generalized monster-system build prompt
```

## Reproducing the analysis

Requirements:

- a legally installed PC copy of *Alien: Isolation*;
- Python 3.9+;
- optional `capstone` and `pefile` for x86 analysis;
- .NET SDK for the Cathode exporter;
- the exact executable hash above if matching virtual addresses are required.

Run the core asset analysis from PowerShell:

```powershell
.\tools\run_analysis.ps1
```

Or specify another installation:

```powershell
python .\tools\analyze_ai_assets.py "D:\path\to\Alien Isolation" .\research\generated
python .\tools\analyze_micro_brain.py .\research\SOURCE_ASSETS\BEHAVIOR .\research\generated
```

See [TOOLS/README.MD](tools/README.MD) for deep binary, BML, behavior database, Cathode, and runtime-trace workflows.

Build a deterministic redistributable package that excludes all proprietary source assets:

```powershell
python .\tools\build_clean_room_package.py .\dist\AIO_TWO_BRAINS_CLEAN_ROOM.zip
```

## Evidence labels

- **Proven** means a shipped asset, decoded structure, direct instruction sequence, or runtime observation establishes the claim.
- **Strong reconstruction** means multiple independent artifacts support the interpretation, but not every connecting runtime call has been observed.
- **Inferred** means nearby facts support a possibility that remains unconfirmed.
- **Clean-room design** means a proposed generalized implementation, not recovered Creative Assembly source.

Absolute addresses apply only to the identified non-ASLR image layout/build. Prefer RVAs or verify the hash before applying them elsewhere. Generated node counts describe authoring data, not runtime execution frequency.

## Safety, ownership, and scope

The tools are read-only and do not modify the installed game. The runtime tracer is intended for local offline research. The repository does not contain `AI.exe`, full level archives, audio, models, textures, PDBs, or reconstructed proprietary source.

`research/SOURCE_ASSETS` contains the narrow AI-specific subset requested for this research: 26 behavior XML files, 13 AlienConfig BML files, and the alien attack table. Those remain SEGA/Creative Assembly material and should not be treated as freely redistributable.

## Can this recreate the system?

The evidence is sufficient to build a generalized behavioral equivalent: macro pressure/progression, mode and quota control, spatial opportunity selection, backstage/frontstage staging, and a modular sensory monster agent with search, threat, chase, attack, retreat, and vent traversal.

It does not claim source-identical or byte-identical reconstruction. The included gameplay capture validates the core menace cycle, but it is not an exhaustive trace of every campaign script, helper, or animation/navigation side effect.
