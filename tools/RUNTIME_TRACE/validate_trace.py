#!/usr/bin/env python3
"""Validate a menace JSONL capture against recovered field-transition invariants."""
from __future__ import annotations
import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

EXPECTED = "dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90"
ap = argparse.ArgumentParser()
ap.add_argument("trace", type=Path)
ap.add_argument("output", type=Path)
a = ap.parse_args()
raw = a.trace.read_bytes()
rows = [json.loads(line) for line in raw.decode("utf-8").splitlines() if line.strip()]
counts = Counter(row.get("event") for row in rows)
checks: list[dict] = []

def check(name: str, passed: bool, detail: str) -> None:
    checks.append({"name": name, "passed": passed, "detail": detail})

starts = [r for r in rows if r.get("event") == "SESSION_START"]
check("known_executable", bool(starts) and all(r.get("ai_exe_sha256") == EXPECTED for r in starts),
      f"{len(starts)} session header(s), expected {EXPECTED}")
check("trace_ready", counts["TRACE_READY"] == len(starts),
      f"ready={counts['TRACE_READY']} starts={len(starts)}")
aggressive = [r for r in rows if r.get("event") == "SET_AGGRESSIVE"]
check("normal_to_aggressive", any(r["before"]["mode"] == 0 and r["after"]["mode"] == 1 for r in aggressive),
      f"observed {len(aggressive)} aggressive setter call(s)")
transitions = [r for r in rows if r.get("event") == "ADVANCE_TRANSITION"]
valid_transitions = [r for r in transitions if r["before"]["mode"] == 1 and r["after"]["mode"] == 0
                     and r["after"]["menace_count"] == r["before"]["menace_count"] + 1
                     and abs(r["after"]["accumulator"] - r["increment"]) < 1e-12]
check("aggressive_completion", len(valid_transitions) == len(transitions) and len(transitions) >= 1,
      f"{len(valid_transitions)}/{len(transitions)} transitions satisfy mode/count/accumulator invariants")
check("clean_detach", counts["SESSION_DETACHED"] == len(starts),
      f"detached={counts['SESSION_DETACHED']} starts={len(starts)}")

summary = {"trace": str(a.trace), "sha256": hashlib.sha256(raw).hexdigest(),
           "record_count": len(rows), "event_counts": dict(sorted(counts.items())),
           "first_utc": rows[0].get("utc") if rows else None,
           "last_utc": rows[-1].get("utc") if rows else None,
           "observations": {"aggressive_progressions": [r["progression"] for r in aggressive],
                            "completion_increments": [r["increment"] for r in transitions],
                            "menace_counts_after_completion": [r["after"]["menace_count"] for r in transitions]},
           "checks": checks, "passed": all(c["passed"] for c in checks)}
a.output.parent.mkdir(parents=True, exist_ok=True)
a.output.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
print(json.dumps(summary, indent=2))
raise SystemExit(0 if summary["passed"] else 1)
