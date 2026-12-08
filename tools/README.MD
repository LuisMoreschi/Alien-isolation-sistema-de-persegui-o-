# Tools

`run_analysis.ps1` regenerates the complete static evidence set: asset inventory, micro-brain catalog, decoded BML, behavior databases, x86 xrefs/disassembly, and Cathode level-graph export. All operations are read-only with respect to the game installation.

Run from PowerShell:

```powershell
.\tools\run_analysis.ps1
```

If local execution policy blocks scripts, use the direct Python command below or
invoke PowerShell with `-ExecutionPolicy Bypass -File .\tools\run_analysis.ps1`.

Or point it at another installation:

```powershell
python .\tools\analyze_ai_assets.py 'D:\path\to\Alien Isolation' .\research\generated
```

The scripts never change game files. Python 3.9+ is sufficient for asset, XML, BML, and behavior-database analysis. The full wrapper also requires `capstone`, `pefile`, and the .NET SDK.

## Deep binary and format tools

- `x86_string_xrefs.py` maps selected PE32 strings to direct x86 references and includes surrounding disassembly. It requires `capstone` and `pefile`.
- `generate_build_signatures.py` records the exact PE identity, section hashes, RVAs, range hashes, and 16-byte entry fingerprints for recovered functions. It requires `pefile`.
- `decode_alienconfig_bml.py` decodes BML attribute/value records and resolves configuration inheritance. It uses only the standard library.
- `decode_behavior_tree_db.py` decodes per-level top-level behavior registrations. It uses only the standard library.
- `analyze_micro_brain.py` catalogs alien XML classes, referenced modules, ordered motivations, senses, timers, and numeric tuning parameters. It uses only the standard library.
- `hash_source_assets.py` creates a deterministic SHA-256 inventory of the 40 shipped source artifacts.
- `verify_repository.py` is the offline CI gate: it checks Markdown naming/links/encoding, parses JSON/XML, verifies asset hashes and headline coverage, regenerates portable XML/BML outputs, and validates runtime invariants.
- `build_clean_room_package.py` creates a deterministic ZIP of original/derived research while excluding `research/SOURCE_ASSETS` and writes a SHA-256 sidecar.
- `CATHODE_EXPORTER` parses and filters all level `COMMANDS.PAK` graphs through CathodeLib 0.12.2. It requires the .NET 10 SDK; NuGet dependencies restore automatically.
- `RUNTIME_TRACE/trace_host.py` verifies the executable hash and records read-only Frida events; `validate_trace.py` checks mode, count, accumulator, session, and build invariants and emits a summary.
- `RUNTIME_TRACE/validate_micro_trace.py` validates local sense/motivation transitions, context resets, thresholds, active latches, and aggressive setters, then emits JSON plus a compact timeline CSV.

Install the optional Python binary-analysis dependencies with:

```powershell
python -m pip install capstone pefile
```
