#!/usr/bin/env python3
"""Decode every per-level BEHAVIOR_TREE.DB name table."""
import argparse,json,struct
from pathlib import Path
def decode(p):
 b=p.read_bytes(); count=struct.unpack_from('<I',b)[0]; pos=8+count*8; rows=[]
 for _ in range(count):
  end=b.find(b'\0',pos)
  if end<0: raise ValueError('unterminated string')
  rows.append(b[pos:end].decode('ascii','replace'));pos=end+1
 return {"count":count,"entries":rows}
def main():
 ap=argparse.ArgumentParser();ap.add_argument('production',type=Path);ap.add_argument('output',type=Path);a=ap.parse_args();out={}
 for p in sorted(a.production.rglob('BEHAVIOR_TREE.DB')):out[p.relative_to(a.production).as_posix()]=decode(p)
 a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text(json.dumps(out,indent=2),encoding='utf-8')
 print(f'Decoded {len(out)} databases / {sum(x["count"] for x in out.values())} entries -> {a.output}')
if __name__=='__main__':main()
