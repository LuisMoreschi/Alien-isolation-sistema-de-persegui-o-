# Runtime Experiment Log

## Environment

- Date: July 31, 2026
- Platform: Windows PC, Steam installation
- Executable SHA-256: `dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90`
- Instrumentation: Frida 17.16.4, read-only entry/return hooks
- Addressing: preferred VAs translated relative to runtime module base `0x00880000`
- Game data changes: none
- Save overwrite: explicitly declined during the first campaign launch

## Experiment 1 — menace cycle

The first attach covered the campaign prologue and produced no manager transition, as expected before an alien-active level. The game was restarted into Survivor Mode, “The Basement.” The round was started, the player moved/sprinted through the map, changed heading, and discharged available equipment to create pressure and stimuli.

The trace observed:

1. aggressive completion: mode 1→0, count 0→1;
2. explicit/aggressive setter: mode 0→1, progression `0.40899381041526794`, reset false;
3. aggressive completion: mode 1→0, count 1→2.

Raw evidence: `runtime/MENACE_TRACE.jsonl`. Validator: `tools/RUNTIME_TRACE/validate_trace.py`.

## Experiment 2 — micro senses and motivations

The game was launched, Survivor Mode and “The Basement” were selected explicitly, and a labeled trace was attached before the round. Inputs included forward/sideways sprinting, large heading changes, flashlight/light exposure during traversal, and weapon/flamethrower discharge. The round reset at least once, producing a second behavior-context identity.

Observed condition transitions:

- visual: true and false at thresholds 1 and 2, including active-latch changes;
- flashlight: false→true;
- affected by flamethrower: false→true;
- heard movement: false→true;
- heard combat: false→true;
- attack motivation: false→true→false;
- two aggressive setter invocations, progressions `0.5139820575714111` and `0.7404294013977051`, reset false.

Raw evidence: `runtime/EXPANDED_MICRO_TRACE.jsonl`. Validator and derived timeline: `tools/RUNTIME_TRACE/validate_micro_trace.py`, `generated/expanded_micro_trace_summary.json`, and `.csv`.

## Interpretation discipline

The experiment proves those evaluators ran and returned the recorded values. It does not equate a passing condition with the final action selected on the same frame, because an earlier branch can preempt it. Input periods were controlled, but individual event timestamps were not manually annotated against video; conclusions therefore use the instrumented state itself rather than claiming frame-perfect stimulus causality.
