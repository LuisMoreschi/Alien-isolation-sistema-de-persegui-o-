#!/usr/bin/env python3
"""Verify the target build, attach the read-only menace tracer, and emit JSONL."""
from __future__ import annotations
import argparse
import hashlib
import json
import threading
from datetime import datetime, timezone
from pathlib import Path
import frida

EXPECTED_SHA256 = "dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90"

def utc() -> str:
    return datetime.now(timezone.utc).isoformat()

ap = argparse.ArgumentParser()
ap.add_argument("--pid", type=int)
ap.add_argument("--process", default="AI.exe")
ap.add_argument("--exe", type=Path, required=True, help="AI.exe used to verify the exact build")
ap.add_argument("--output", type=Path, required=True)
ap.add_argument("--scenario", default="unspecified", help="Human-readable capture scenario label")
ap.add_argument("--allow-unknown-build", action="store_true")
a = ap.parse_args()

exe_hash = hashlib.sha256(a.exe.read_bytes()).hexdigest()
if exe_hash != EXPECTED_SHA256 and not a.allow_unknown_build:
    raise SystemExit(f"Refusing unknown AI.exe build: {exe_hash} (expected {EXPECTED_SHA256})")

device = frida.get_local_device()
target = a.pid if a.pid else a.process
session = device.attach(target)
source_path = Path(__file__).with_name("menace_trace.js")
source = source_path.read_text(encoding="utf-8")
script = session.create_script(source)
a.output.parent.mkdir(parents=True, exist_ok=True)
fh = a.output.open("a", encoding="utf-8", buffering=1)
stopped = threading.Event()

def write(row: dict) -> None:
    line = json.dumps(row, separators=(",", ":"))
    fh.write(line + "\n")
    print(line, flush=True)

write({"event": "SESSION_START", "utc": utc(), "target": str(target),
       "ai_exe": str(a.exe.resolve()), "ai_exe_sha256": exe_hash,
       "trace_script_sha256": hashlib.sha256(source.encode()).hexdigest(),
       "frida_version": frida.__version__, "scenario": a.scenario})

def message(msg, data):
    if msg.get("type") == "send":
        row = {**msg["payload"], "utc": utc()}
    else:
        row = {"event": "FRIDA_MESSAGE", "utc": utc(), "message": msg}
    write(row)

def detached(reason, crash):
    write({"event": "SESSION_DETACHED", "utc": utc(), "reason": str(reason),
           "crash": str(crash) if crash else None})
    stopped.set()

script.on("message", message)
session.on("detached", detached)
script.load()
try:
    while not stopped.wait(0.25):
        pass
except KeyboardInterrupt:
    write({"event": "SESSION_STOP", "utc": utc(), "reason": "keyboard_interrupt"})
finally:
    try:
        session.detach()
    except frida.InvalidOperationError:
        pass
    fh.close()
