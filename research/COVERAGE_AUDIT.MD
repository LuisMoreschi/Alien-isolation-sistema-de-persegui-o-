# Coverage Audit

## Completion standard

This repository is complete as a reproducible static reconstruction when every in-scope shipped AI artifact is inventoried, the two layers and their integration are documented, core binary claims have instruction-level evidence, proprietary formats have repeatable decoders, all derived claims map to artifacts, and remaining runtime-only questions are stated honestly.

“Complete” does not mean source-identical recovery. Stripped retail binaries, absent symbols, engine helpers, and unrecorded live encounters impose hard epistemic limits.

## Covered

| Area | Coverage | Evidence |
|---|---|---|
| Executable identity and PE layout | Complete for analyzed build | SHA-256, PE report, string/xref catalogs |
| Menace action property loader and execution bridge | Instruction-level | `BINARY_REVERSAL.MD`, disassembly ranges |
| Aggressive/normal setters | Instruction-level | recovered x86 and pseudocode |
| Gauge fixed update and completion | Instruction-level | recovered x86, constants, field map |
| Reset/start and quota/event path | Instruction-level | recovered x86 and pseudocode |
| Core AlienConfig getters and layout | Instruction-level plus decoded data | executable and BML outputs |
| AlienConfig files | All 13 shipped files decoded | inherited JSON and flat CSV |
| Alien behavior XML | All 26 alien-prefixed files parsed | 1,033-node micro-brain catalog |
| Alien top-level registration | All 36 level databases parsed | seven registered behaviors per database |
| Cathode AI integration | All 36 level command archives parsed | filtered entity export and documented examples |
| Backstage/frontstage concepts | Cross-validated | executable, BML, XML, and Cathode evidence |
| Source asset subset | Exact local copies validated | 26 XML, 13 BML, attack table |
| Runtime menace mode cycle | Validated in Survivor Mode | two aggressive completions and one normal-to-aggressive setter event |
| Runtime micro sense/motivation gates | Validated in Survivor Mode | 98-record trace, five true sense channels, attack true/false, two contexts |
| Reproduction tools | Present | standard Python, optional x86 dependencies, .NET exporter, Frida tracer and validator |
| Generalized implementation handoff | Complete | `PROMPT.MD` |

## Explicit remaining limits

- The included live traces validate the recovered menace cycle plus local sense/motivation evaluators, but remain short Survivor Mode samples rather than exhaustive campaign coverage.
- The exact coordinate/region payload crossing every macro-to-micro boundary has not been proven.
- Helper functions outside the recovered menace ranges may add side effects not visible in the documented local slices.
- Selector scheduling frequency, every engine action implementation, and animation/navigation internals are not recoverable from authoring XML alone.
- Addresses are build-specific. They must not be applied to a differently hashed executable.
- Static data cannot prove how often a level-script branch occurs during a real playthrough.

These are evidence limits, not undocumented omissions. `RUNTIME_VALIDATION.MD` defines the next experiments needed to narrow them.

## Integrity requirements

- All Markdown filenames are uppercase and use underscores rather than spaces.
- Generated evidence can be regenerated from the named tools and a legal installation.
- Game binaries and full archives are excluded.
- Claims distinguish proven observations, strong reconstruction, inference, and clean-room design.
- No machine-learning, teleportation, omniscience, or universal-distance claim is made without evidence.
