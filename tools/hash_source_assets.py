#!/usr/bin/env python3
"""Create a deterministic hash inventory for the vendored research corpus."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
ap = argparse.ArgumentParser()
ap.add_argument("source_assets", type=Path)
ap.add_argument("output", type=Path)
a = ap.parse_args()
files=[]
for p in sorted((p for p in a.source_assets.rglob('*') if p.is_file()), key=lambda p:p.as_posix().upper()):
    if p.suffix.upper() == '.MD':
        continue
    raw=p.read_bytes()
    files.append({"path":p.relative_to(a.source_assets).as_posix(),"size":len(raw),
                  "sha256":hashlib.sha256(raw).hexdigest()})
result={"schema":1,"file_count":len(files),"total_bytes":sum(x['size'] for x in files),"files":files}
a.output.parent.mkdir(parents=True,exist_ok=True)
a.output.write_text(json.dumps(result,indent=2)+"\n",encoding='utf-8')
print(f"Hashed {len(files)} source assets -> {a.output}")
