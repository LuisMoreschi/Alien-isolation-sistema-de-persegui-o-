#!/usr/bin/env python3
"""Build a reproducible catalog of the alien behavior-tree XML vocabulary."""
from __future__ import annotations
import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path
import xml.etree.ElementTree as ET

def enum_name(value: str) -> str:
    return value.rsplit(":", 1)[0] if ":" in value else value

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("behavior_dir", type=Path)
    parser.add_argument("output_dir", type=Path)
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    files: dict[str, dict] = {}
    vocabulary: dict[str, Counter] = defaultdict(Counter)
    rows: list[dict[str, str]] = []
    for path in sorted(args.behavior_dir.glob("ALIEN*.XML")):
        nodes = list(ET.parse(path).getroot().iter("Node"))
        classes = Counter(n.get("Class", "") for n in nodes)
        references, motivations = [], []
        for ordinal, node in enumerate(nodes):
            cls = node.get("Class", "").rsplit(".", 1)[-1]
            attrs = {k: v for k, v in node.attrib.items() if k not in {"Class", "Name"}}
            if "ReferenceFilename" in attrs:
                references.append(attrs["ReferenceFilename"])
            if "MotivationType" in attrs:
                motivations.append(enum_name(attrs["MotivationType"]))
            for key, value in attrs.items():
                low = key.lower()
                if key.endswith("Type") or key in {"Motivation", "Sense", "Flag", "Gauge"}:
                    vocabulary[key][enum_name(value)] += 1
                if any(token in low for token in ("time", "distance", "percent", "probability", "radius", "range")):
                    rows.append({"file": path.name, "ordinal": str(ordinal), "node_class": cls,
                                 "parameter": key, "value": value})
        files[path.name] = {
            "node_count": len(nodes),
            "action_count": sum(v for k, v in classes.items() if ".Action" in k),
            "condition_count": sum(v for k, v in classes.items() if ".Condition" in k),
            "classes": dict(sorted(classes.items())), "references": references,
            "motivations_in_document_order": motivations,
        }
    report = {"format_note": "Counts describe authoring XML nodes, not runtime execution frequency.",
              "file_count": len(files), "total_nodes": sum(f["node_count"] for f in files.values()),
              "files": files,
              "vocabulary": {k: dict(v.most_common()) for k, v in sorted(vocabulary.items())}}
    (args.output_dir / "alien_micro_brain.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    with (args.output_dir / "alien_micro_brain_parameters.csv").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=["file", "ordinal", "node_class", "parameter", "value"])
        writer.writeheader(); writer.writerows(rows)
    print(f"Parsed {len(files)} files, {report['total_nodes']} nodes, {len(rows)} parameter rows")

if __name__ == "__main__":
    main()
