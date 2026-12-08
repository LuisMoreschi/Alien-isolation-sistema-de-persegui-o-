#!/usr/bin/env python3
"""Recover attribute/value records from Alien: Isolation AlienConfig BML files.

The format stores absolute file offsets into a trailing NUL-terminated string
pool. Attribute records are 16 bytes; the second dword points to the value and
the fourth points to the attribute name. This decoder intentionally preserves
unknown control/owner fields for further format research.
"""
from __future__ import annotations
import argparse, csv, json, struct
from pathlib import Path

def cstring(data: bytes, off: int) -> str | None:
    if not 0 <= off < len(data): return None
    end=data.find(b"\0",off)
    if end < 0: return None
    raw=data[off:end]
    if not raw or any(x < 0x20 or x >= 0x7f for x in raw): return None
    return raw.decode("ascii")

def decode(path: Path) -> dict:
    data=path.read_bytes()
    if data[:4] != b"xml\0": raise ValueError(f"{path}: bad BML magic")
    pool_hint, aux_hint, file_size_hint=struct.unpack_from("<III",data,4)
    rows=[]
    # Records begin at 0x10. The string pool starts one byte after pool_hint in
    # observed files; stop before it and keep only records with two valid refs.
    for off in range(0x10,min(pool_hint+1,len(data)-15),4):
        name_ref,control,value_ref,owner_ref=struct.unpack_from("<IIII",data,off)
        name,value=cstring(data,name_ref),cstring(data,value_ref)
        if name and value and control in (0x300,0x600,0x700,0x900,0x1300):
            rows.append({"record_offset":off,"control":hex(control),"owner_ref":hex(owner_ref),
                         "name_ref":name_ref,"value_ref":value_ref,"name":name,"value":value})
    attrs={r["name"]:r["value"] for r in rows if not r["name"].startswith("?")}
    return {"file":path.name,"size":len(data),"header":{"pool_hint":pool_hint,
            "aux_hint":aux_hint,"file_size_hint":file_size_hint},"records":rows,
            "attributes":attrs,"template":attrs.get("Template_Name")}

def main():
    ap=argparse.ArgumentParser(); ap.add_argument("input",type=Path); ap.add_argument("output",type=Path)
    args=ap.parse_args(); files=sorted(args.input.glob("*.BML")) if args.input.is_dir() else [args.input]
    decoded=[decode(p) for p in files]; byname={x["file"]:x for x in decoded}
    def resolve(name,seen=None):
        seen=set() if seen is None else seen
        key=name if name.upper().endswith(".BML") else name+".BML"
        if key in seen or key not in byname:return {}
        seen.add(key); item=byname[key]; merged={}
        if item["template"]: merged.update(resolve(item["template"],seen))
        merged.update(item["attributes"]); return merged
    result={"format_notes":{"magic":"xml\\0","record_size":16,
            "attribute_layout":["name_string_offset","control","value_string_offset","owner_or_context"]},
            "files":byname,"resolved_templates":{x["file"]:resolve(x["file"]) for x in decoded}}
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(result,indent=2),encoding="utf-8")
    csvpath=args.output.with_suffix(".csv")
    names=sorted({k for v in result["resolved_templates"].values() for k in v})
    with csvpath.open("w",newline="",encoding="utf-8") as f:
        w=csv.DictWriter(f,fieldnames=["file"]+names);w.writeheader()
        for name,attrs in result["resolved_templates"].items():w.writerow({"file":name,**attrs})
    print(f"Decoded {len(decoded)} BML files -> {args.output} and {csvpath}")
if __name__=="__main__":main()
