#!/usr/bin/env python3
"""Emit stable assembly listings for the recovered menace-manager functions."""
import argparse,hashlib,json
from pathlib import Path
import pefile
from capstone import Cs,CS_ARCH_X86,CS_MODE_32
RANGES={
 "SET_MENACE_ACTION_EXECUTE":(0x4103A0,0x4103E6),
 "SET_MENACE_ACTION_LOAD":(0x4103F0,0x41046C),
 "MENACE_SET_AGGRESSIVE":(0x6F42D0,0x6F4511),
 "MENACE_SET_NORMAL":(0x6F4520,0x6F4712),
 "MENACE_ADVANCE_AND_COMPLETE":(0x6F4720,0x6F485B),
 "MENACE_FIXED_UPDATE":(0x6FBEB0,0x6FC3F0),
 "MENACE_RESET_OR_START":(0x6FC3F0,0x6FC450),
 "CONFIG_GET_MIN_DISTANCE":(0x6E2C60,0x6E2CA6),
 "CONFIG_GET_MAX_DISTANCE":(0x6E2CB0,0x6E2CF8),
 "CONFIG_GET_SWEEP_HALF_WIDTH":(0x6E2D00,0x6E2D48),
 "CONFIG_GET_MAX_MENACES":(0x6E2D50,0x6E2DBC),
 "CONFIG_GET_GAUGE_FILL_SECONDS":(0x6E2DC0,0x6E2E08),
 "MICRO_SENSE_CONDITION_EVALUATE":(0x6D2D10,0x6D2D4F),
 "MICRO_MOTIVATION_CONDITION_EVALUATE":(0x6D3630,0x6D3820),
}
def main():
 ap=argparse.ArgumentParser();ap.add_argument('exe',type=Path);ap.add_argument('output',type=Path);a=ap.parse_args()
 b=a.exe.read_bytes();pe=pefile.PE(data=b);base=pe.OPTIONAL_HEADER.ImageBase;md=Cs(CS_ARCH_X86,CS_MODE_32)
 lines=[f'; AI.exe SHA-256 {hashlib.sha256(b).hexdigest()}',f'; image base 0x{base:08X}','']
 manifest={}
 for name,(start,end) in RANGES.items():
  off=pe.get_offset_from_rva(start-base);raw=b[off:off+end-start];manifest[name]={"start":hex(start),"end":hex(end),"sha256":hashlib.sha256(raw).hexdigest()}
  lines+=[';'+'='*78,f'; {name} 0x{start:08X}..0x{end:08X}']
  for i in md.disasm(raw,start):lines.append(f'{i.address:08X}  {i.bytes.hex(" "):<30} {i.mnemonic:<9} {i.op_str}'.rstrip())
  lines.append('')
 a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text('\n'.join(lines),encoding='utf-8');a.output.with_suffix('.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
 print(f'Wrote {len(RANGES)} ranges -> {a.output}')
if __name__=='__main__':main()
