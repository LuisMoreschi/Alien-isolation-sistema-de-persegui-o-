#!/usr/bin/env python3
"""Build a deterministic redistributable ZIP that excludes proprietary source assets."""
from __future__ import annotations
import argparse,hashlib,subprocess,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
ap=argparse.ArgumentParser();ap.add_argument('output',type=Path);a=ap.parse_args()
tracked=subprocess.run(['git','ls-files'],cwd=ROOT,capture_output=True,text=True,check=True).stdout.splitlines()
excluded_prefixes=('research/SOURCE_ASSETS/','.github/')
excluded_names={'.gitattributes'}
files=[x for x in tracked if not x.startswith(excluded_prefixes) and x not in excluded_names]
a.output.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(a.output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
 for rel in sorted(files):
  data=(ROOT/rel).read_bytes();info=zipfile.ZipInfo('aio-twobrains-system-research/'+rel,date_time=(1980,1,1,0,0,0));info.compress_type=zipfile.ZIP_DEFLATED;info.external_attr=0o100644<<16;z.writestr(info,data)
raw=a.output.read_bytes();sha=hashlib.sha256(raw).hexdigest();a.output.with_suffix(a.output.suffix+'.sha256').write_text(f'{sha}  {a.output.name}\n',encoding='ascii')
print(f'Packaged {len(files)} original/derived files; excluded proprietary SOURCE_ASSETS -> {a.output}\nSHA-256 {sha}')
