# Runtime validation

## Completed capture

A read-only capture was completed on July 31, 2026 against the exact hashed Steam executable. The raw nine-record JSONL is `research/runtime/MENACE_TRACE.jsonl` (SHA-256 `ff8204a76fece516b41d5a5d1007fdaf34dff0a23635d579da45376455788c4f`); the machine-checked result is `research/generated/runtime_trace_summary.json`.

The first session covered campaign initialization and intentionally produced only attach/readiness records because the Torrens prologue has no active alien. The second session loaded a Survivor Mode encounter and observed:

| UTC | Event | Proven transition |
|---|---|---|
| `22:12:17.189149` | `ADVANCE_TRANSITION` | mode `1 → 0`, menace count `0 → 1`, increment and post-accumulator `0.00022259168326854706` |
| `22:12:54.151855` | `SET_AGGRESSIVE` | mode `0 → 1`, progression `0.40899381041526794`, reset false, count preserved at 1 |
| `22:14:04.800065` | `ADVANCE_TRANSITION` | mode `1 → 0`, menace count `1 → 2`, increment and post-accumulator `0.00048787088599056005` |

`validate_trace.py` passes all five invariants: known executable, one ready record per session, normal-to-aggressive setter behavior, aggressive completion with count increment and accumulator equality, and clean detach. This confirms the recovered mode/count/controller offsets and both sides of the mode cycle under gameplay. It does not turn unhooked helper behavior into proven evidence.

## Expanded micro-brain capture

`research/runtime/EXPANDED_MICRO_TRACE.jsonl` is a second, labeled Survivor Mode capture collected after recovering the live motivation and sense evaluators. It contains 98 records and has SHA-256 `b0a6bcd8b99297d74685429df5d6411ef3f2827d9d958bbaf6e743a830b25442`. Its validator output and compact timeline are `research/generated/expanded_micro_trace_summary.json` and `.csv`.

The ten validator checks all pass. Direct observations include:

- 59 sense-condition transitions and 34 motivation-condition transitions;
- visual conditions at thresholds 1 and 2, including both sight acquisition and loss;
- true transitions for visual, flashlight, flamethrower effect, heard movement, and heard combat;
- every passing sense record satisfying `activation >= threshold` and the required active latch;
- attack motivation evaluating both true and false in the same behavior context;
- two behavior-context identities across round/agent reinitialization;
- two aggressive setter calls with progression `0.5139820575714111` and `0.7404294013977051`, both without reset.

This is direct runtime confirmation that the micro layer gates behavior on local live sense state and motivation conditions. It does not prove that a passing condition became the final selected action on that tick; selection can still be preempted by earlier branches.

The repository includes read-only Frida instrumentation for the exact Steam build in the evidence manifest. It hooks the recovered manager entry points without patching `AI.exe` and records JSON Lines suitable for later comparison with static pseudocode.

## Setup

The game is a 32-bit process. Install a Frida Python release that supports attaching to local x86 processes:

```powershell
python -m pip install frida frida-tools
```

Start the game normally, load a level containing the alien, then run an elevated terminal if process permissions require it:

```powershell
python .\tools\RUNTIME_TRACE\trace_host.py `
  --process AI.exe `
  --exe 'D:\SteamLibrary\steamapps\common\Alien Isolation\AI.exe' `
  --output .\research\runtime\MENACE_TRACE.jsonl
```

## Captured events

- `ACTION_SET_MENACE_MANAGER`: serialized behavior/Cathode action fields before dispatch.
- `SET_AGGRESSIVE`: progression, reset flag, and manager state before/after `0x006F42D0`.
- `SET_NORMAL`: equivalent data for `0x006F4520`.
- `ADVANCE_TRANSITION`: emitted when `0x006F4720` changes mode or menace count.
- `RESET_OR_START`: full/empty reset at `0x006FC3F0`.

Snapshots record mode, menace count, processing flag, candidate latch, maximum-reached flag, and the subordinate accumulator. The first JSONL record captures the executable hash, tracer hash, Frida version, UTC time, and target, so a trace remains independently attributable.

## Validation scenarios

1. Load M10 Hospital and capture the scripted `ProgressionFraction = 0.5`, aggressive transition found in Cathode data.
2. Remain safely hidden and observe normal accumulation without a direct action dispatch.
3. Trigger a loud stimulus and compare candidate-latch changes with alien search behavior.
4. Survive an aggressive encounter until withdrawal; verify count increment and aggressive-to-normal transition.
5. Change difficulty or trigger a config-changing composite and compare transition timing.

## Safety and build check

Addresses are valid only for the executable SHA-256 in `research/generated/evidence_manifest.csv`. The scripts calculate addresses relative to the loaded module base, so ASLR is supported. Do not use them with another build until addresses are regenerated. The tracer reads memory and hooks calls in the local process; it does not write game data or bypass platform authentication.

Validate the included capture with:

```powershell
python .\tools\RUNTIME_TRACE\validate_trace.py `
  .\research\runtime\MENACE_TRACE.jsonl `
  .\research\generated\runtime_trace_summary.json

python .\tools\RUNTIME_TRACE\validate_micro_trace.py `
  .\research\runtime\EXPANDED_MICRO_TRACE.jsonl `
  .\research\generated\expanded_micro_trace_summary.json
```

Gameplay evidence is claimed only for events present in that capture and checks performed by the validator. Static facts remain separately labeled.
