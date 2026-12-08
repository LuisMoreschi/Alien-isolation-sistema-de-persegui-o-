#!/usr/bin/env python3
"""Generate build identity and byte fingerprints for recovered AI.exe functions."""
from __future__ import annotations
import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
import pefile
from extract_menace_disassembly import RANGES

ap = argparse.ArgumentParser()
ap.add_argument("exe", type=Path)
ap.add_argument("output", type=Path)
a = ap.parse_args()
data = a.exe.read_bytes()
pe = pefile.PE(data=data, fast_load=False)
base = pe.OPTIONAL_HEADER.ImageBase
functions = {}
for name, (start, end) in sorted(RANGES.items()):
    rva = start - base
    offset = pe.get_offset_from_rva(rva)
    raw = data[offset:offset + end - start]
    functions[name] = {
        "rva": f"0x{rva:08x}", "preferred_va": f"0x{start:08x}",
        "size": len(raw), "sha256": hashlib.sha256(raw).hexdigest(),
        "entry_bytes_16": raw[:16].hex(" "),
    }
result = {
    "schema": 1,
    "build": {"filename": a.exe.name, "size": len(data),
              "sha256": hashlib.sha256(data).hexdigest(),
              "pe_timestamp": pe.FILE_HEADER.TimeDateStamp,
              "pe_timestamp_utc": datetime.fromtimestamp(pe.FILE_HEADER.TimeDateStamp, timezone.utc).isoformat(),
              "machine": f"0x{pe.FILE_HEADER.Machine:04x}",
              "image_base": f"0x{base:08x}",
              "size_of_image": pe.OPTIONAL_HEADER.SizeOfImage},
    "sections": [{"name": s.Name.rstrip(b'\0').decode('ascii', 'replace'),
                  "rva": f"0x{s.VirtualAddress:08x}", "virtual_size": s.Misc_VirtualSize,
                  "raw_size": s.SizeOfRawData,
                  "sha256": hashlib.sha256(data[s.PointerToRawData:s.PointerToRawData+s.SizeOfRawData]).hexdigest()}
                 for s in pe.sections],
    "functions": functions,
    "matching_rule": "Require full-file SHA-256 for direct address use. Entry bytes and range hashes are comparison aids, not permission to apply addresses to another build."
}
a.output.parent.mkdir(parents=True, exist_ok=True)
a.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
print(f"Wrote {len(functions)} function fingerprints -> {a.output}")
