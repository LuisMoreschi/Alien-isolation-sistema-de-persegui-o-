#!/usr/bin/env python3
"""Find x86 code/data references to selected strings in a PE32 executable."""
from __future__ import annotations
import argparse, json, re, struct
from pathlib import Path
import pefile
from capstone import Cs, CS_ARCH_X86, CS_MODE_32
from capstone.x86 import X86_OP_IMM, X86_OP_MEM

DEFAULT = re.compile(r"menace|backstage|alienconfig|areasweep|setmenacemanager", re.I)

def ascii_strings(data, minimum=4):
    for m in re.finditer(rb"[\x20-\x7e]{%d,}\x00" % minimum, data):
        yield m.start(), m.group()[:-1].decode("ascii", "replace")

def section_for(pe, rva):
    for s in pe.sections:
        lo, hi = s.VirtualAddress, s.VirtualAddress + max(s.Misc_VirtualSize, s.SizeOfRawData)
        if lo <= rva < hi: return s.Name.rstrip(b"\0").decode("ascii", "replace")
    return None

def main():
    ap=argparse.ArgumentParser(); ap.add_argument("exe",type=Path); ap.add_argument("output",type=Path)
    ap.add_argument("--pattern",default=DEFAULT.pattern); args=ap.parse_args()
    data=args.exe.read_bytes(); pe=pefile.PE(data=data,fast_load=False); base=pe.OPTIONAL_HEADER.ImageBase
    rx=re.compile(args.pattern,re.I)
    targets={base+pe.get_rva_from_offset(off): {"text":text,"file_offset":off}
             for off,text in ascii_strings(data) if rx.search(text)}
    # Include every byte-level absolute pointer to target strings (vtable/config tables often point indirectly).
    pointer_sites={}
    for va in targets:
        needle=struct.pack("<I",va)
        pointer_sites[va]=[m.start() for m in re.finditer(re.escape(needle),data)]
    textsec=next(s for s in pe.sections if s.Name.startswith(b".text"))
    code=data[textsec.PointerToRawData:textsec.PointerToRawData+textsec.SizeOfRawData]
    codeva=base+textsec.VirtualAddress
    md=Cs(CS_ARCH_X86,CS_MODE_32); md.detail=True
    instructions=list(md.disasm(code,codeva))
    byaddr={i.address:n for n,i in enumerate(instructions)}
    refs=[]
    for n,ins in enumerate(instructions):
        hit=[]
        for op in ins.operands:
            candidate=None
            if op.type==X86_OP_IMM: candidate=op.imm & 0xffffffff
            elif op.type==X86_OP_MEM and op.mem.base==0 and op.mem.index==0: candidate=op.mem.disp & 0xffffffff
            if candidate in targets: hit.append(candidate)
        if hit:
            window=instructions[max(0,n-8):min(len(instructions),n+9)]
            refs.append({"instruction_va":hex(ins.address),"targets":[hex(x) for x in hit],
                         "window":[{"va":hex(x.address),"mnemonic":x.mnemonic,"op_str":x.op_str} for x in window]})
    rows=[]
    for va,meta in sorted(targets.items()):
        sites=[]
        for off in pointer_sites[va]:
            try: rva=pe.get_rva_from_offset(off); siteva=base+rva
            except Exception: continue
            sites.append({"file_offset":off,"va":hex(siteva),"section":section_for(pe,rva)})
        rows.append({"va":hex(va),**meta,"pointer_sites":sites,
                     "code_xrefs":[r["instruction_va"] for r in refs if hex(va) in r["targets"]]})
    imports=[]
    for entry in getattr(pe,"DIRECTORY_ENTRY_IMPORT",[]):
        imports.append({"dll":entry.dll.decode("ascii","replace"),"symbols":[
            {"name":i.name.decode("ascii","replace") if i.name else None,"ordinal":i.ordinal,"iat_va":hex(i.address)} for i in entry.imports]})
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps({"image_base":hex(base),"targets":rows,"code_reference_windows":refs,"imports":imports},indent=2),encoding="utf-8")
    print(f"{len(rows)} target strings, {len(refs)} direct code references -> {args.output}")
if __name__=="__main__": main()
