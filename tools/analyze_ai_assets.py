#!/usr/bin/env python3
"""Static, read-only analyzer for Alien: Isolation AI assets.

Uses only Python's standard library. It inventories evidence, summarizes behavior
trees, extracts strings from opaque binary formats, and records hashes so every
claim can be traced back to the installed game files.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import struct
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from pathlib import Path


ASCII = re.compile(rb"[\x20-\x7e]{4,}")
UTF16 = re.compile(rb"(?:[\x20-\x7e]\x00){4,}")


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def strings(path: Path, minimum: int = 4) -> list[dict]:
    data = path.read_bytes()
    a = re.compile(rb"[\x20-\x7e]{%d,}" % minimum)
    u = re.compile(rb"(?:[\x20-\x7e]\x00){%d,}" % minimum)
    out = []
    for enc, rx in (("ascii", a), ("utf16le", u)):
        for m in rx.finditer(data):
            raw = m.group()
            text = raw.decode("ascii" if enc == "ascii" else "utf-16le")
            out.append({"offset": m.start(), "encoding": enc, "text": text})
    return sorted(out, key=lambda x: (x["offset"], x["encoding"]))


def pe_info(path: Path) -> dict:
    data = path.read_bytes()
    if data[:2] != b"MZ":
        return {"error": "not a PE file"}
    pe = struct.unpack_from("<I", data, 0x3C)[0]
    if data[pe:pe + 4] != b"PE\0\0":
        return {"error": "invalid PE signature"}
    machine, sections, timestamp, _, _, opt_size, characteristics = struct.unpack_from("<HHIIIHH", data, pe + 4)
    magic = struct.unpack_from("<H", data, pe + 24)[0]
    image_base = struct.unpack_from("<I" if magic == 0x10B else "<Q", data, pe + 52 if magic == 0x10B else pe + 48)[0]
    section_rows = []
    pos = pe + 24 + opt_size
    for _ in range(sections):
        name = data[pos:pos + 8].split(b"\0", 1)[0].decode("ascii", "replace")
        vsize, vaddr, raw_size, raw_ptr = struct.unpack_from("<IIII", data, pos + 8)
        section_rows.append({"name": name, "virtual_address": vaddr, "virtual_size": vsize,
                             "raw_offset": raw_ptr, "raw_size": raw_size})
        pos += 40
    return {"machine": hex(machine), "sections": sections, "timestamp": timestamp,
            "optional_header_magic": hex(magic), "image_base": hex(image_base),
            "characteristics": hex(characteristics), "section_table": section_rows}


def analyze_behavior(path: Path) -> dict:
    root = ET.parse(path).getroot()
    classes, refs, comments, attrs = Counter(), [], [], Counter()
    for elem in root.iter():
        if elem.tag == "Node" and "Class" in elem.attrib:
            classes[elem.attrib["Class"]] += 1
        if elem.attrib.get("ReferenceFilename"):
            refs.append(elem.attrib["ReferenceFilename"].lower())
        if elem.tag == "Comment" and elem.attrib.get("Text"):
            comments.append(elem.attrib["Text"])
        for key in elem.attrib:
            attrs[key] += 1
    return {"file": path.name, "bytes": path.stat().st_size, "nodes": sum(classes.values()),
            "classes": dict(classes.most_common()), "references": sorted(set(refs)),
            "comments": comments, "attribute_names": dict(attrs.most_common())}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("game_root", type=Path)
    ap.add_argument("output", type=Path)
    args = ap.parse_args()
    game, out = args.game_root.resolve(), args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)

    behavior_dir = game / "DATA" / "BEHAVIOR"
    analyses, failures = [], []
    for p in sorted(behavior_dir.glob("*.XML")):
        try:
            analyses.append(analyze_behavior(p))
        except Exception as exc:
            failures.append({"file": str(p), "error": str(exc)})
    alien = [x for x in analyses if x["file"].upper().startswith("ALIEN")]
    totals = Counter()
    refs = defaultdict(list)
    for item in alien:
        totals.update(item["classes"])
        for ref in item["references"]:
            refs[item["file"]].append(ref)
    (out / "behavior_trees.json").write_text(json.dumps({"all": analyses, "failures": failures}, indent=2), encoding="utf-8")
    (out / "alien_behavior_summary.json").write_text(json.dumps({
        "tree_count": len(alien), "total_nodes": sum(x["nodes"] for x in alien),
        "class_frequencies": dict(totals.most_common()), "references": refs,
    }, indent=2), encoding="utf-8")
    dot = ["digraph alien_behaviors {", "  rankdir=LR;", "  node [shape=box,fontname=\"Arial\"];" ]
    for item in alien:
        src = item["file"].lower()
        dot.append(f'  "{src}";')
        for ref in item["references"]:
            dot.append(f'  "{src}" -> "{ref}";')
    dot.append("}")
    (out / "alien_behavior_references.dot").write_text("\n".join(dot) + "\n", encoding="utf-8")

    evidence = [game / "AI.exe", game / "DATA" / "BINARY_BEHAVIOR" / "_DIRECTORY_CONTENTS.BML"]
    evidence += sorted((game / "DATA" / "ALIENCONFIGS").glob("*.BML"))
    evidence += sorted((game / "DATA" / "BEHAVIOR").glob("ALIEN*.XML"))
    with (out / "evidence_manifest.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["relative_path", "bytes", "sha256", "header_hex"])
        w.writeheader()
        for p in evidence:
            raw = p.read_bytes()
            w.writerow({"relative_path": p.relative_to(game).as_posix(), "bytes": len(raw),
                        "sha256": sha256(p), "header_hex": raw[:16].hex(" ")})

    exe = game / "AI.exe"
    (out / "ai_exe_pe.json").write_text(json.dumps(pe_info(exe), indent=2), encoding="utf-8")
    key = re.compile(r"alien|director|menace|tension|motivation|backstage|search|sense|vent|stalk|psych", re.I)
    selected = [x for x in strings(exe) if key.search(x["text"])]
    (out / "ai_exe_relevant_strings.json").write_text(json.dumps(selected, indent=2), encoding="utf-8")

    opaque = sorted((game / "DATA" / "ALIENCONFIGS").glob("*.BML"))
    bml = {}
    for p in opaque:
        raw = p.read_bytes()
        header = {"magic": raw[:4].decode("ascii", "replace"), "u32_after_magic": list(struct.unpack_from("<III", raw, 4))}
        bml[p.name] = {"bytes": len(raw), "header": header, "strings": strings(p)}
    (out / "alienconfigs_bml.json").write_text(json.dumps(bml, indent=2), encoding="utf-8")
    print(f"Analyzed {len(analyses)} behavior trees ({len(alien)} alien-prefixed); output: {out}")


if __name__ == "__main__":
    main()
