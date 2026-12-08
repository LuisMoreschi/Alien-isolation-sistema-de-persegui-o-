#!/usr/bin/env python3
"""Offline integrity and reproducibility gate for the committed research repository."""
from __future__ import annotations
import csv
import hashlib
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parents[1]
failures=[]
checks=[]
def check(name,condition,detail):
    checks.append((name,bool(condition),detail))
    if not condition: failures.append(f"{name}: {detail}")

# Naming and local Markdown links.
markdown=sorted(set(ROOT.rglob('*.MD'))|set(ROOT.rglob('*.md')))
for p in markdown:
    check("markdown_name",p.suffix=='.MD' and p.stem==p.stem.upper() and ' ' not in p.name,str(p.relative_to(ROOT)))
link_count=0
for p in markdown:
    text=p.read_text(encoding='utf-8')
    check("markdown_encoding",'\ufffd' not in text,str(p.relative_to(ROOT)))
    for target in re.findall(r'\[[^]]*\]\(([^)]+)\)',text):
        target=target.strip().split('#',1)[0]
        if not target or re.match(r'^[a-z][a-z0-9+.-]*://',target,re.I): continue
        link_count+=1; check("local_link",(p.parent/target).resolve().exists(),f"{p.relative_to(ROOT)} -> {target}")

# Parse every committed JSON and alien XML document.
json_files=sorted(ROOT.joinpath('research','generated').glob('*.json'))
for p in json_files:
    try: json.loads(p.read_text(encoding='utf-8'))
    except Exception as e: failures.append(f"json_parse: {p.name}: {e}")
xml_files=sorted(ROOT.joinpath('research','SOURCE_ASSETS','BEHAVIOR').glob('ALIEN*.XML'))
for p in xml_files:
    try: ET.parse(p)
    except Exception as e: failures.append(f"xml_parse: {p.name}: {e}")
check("alien_xml_count",len(xml_files)==26,f"found {len(xml_files)}, expected 26")
bml_files=sorted(ROOT.joinpath('research','SOURCE_ASSETS','ALIENCONFIGS').glob('*.BML'))
check("alienconfig_count",len(bml_files)==13,f"found {len(bml_files)}, expected 13")

# Verify the committed source-asset hash catalog.
catalog=json.loads(ROOT.joinpath('research','generated','SOURCE_ASSET_HASHES.json').read_text(encoding='utf-8'))
actual=[]
asset_root=ROOT/'research'/'SOURCE_ASSETS'
for p in sorted((p for p in asset_root.rglob('*') if p.is_file() and p.suffix.upper()!='.MD'),key=lambda p:p.as_posix().upper()):
    raw=p.read_bytes(); actual.append({"path":p.relative_to(asset_root).as_posix(),"size":len(raw),"sha256":hashlib.sha256(raw).hexdigest()})
check("source_asset_hashes",actual==catalog['files'],f"verified {len(actual)} files")

# Regenerate portable XML/BML outputs and require byte equality.
with tempfile.TemporaryDirectory() as td:
    out=Path(td)
    commands=[
      ([sys.executable,str(ROOT/'tools'/'analyze_micro_brain.py'),str(asset_root/'BEHAVIOR'),str(out)],
       ['alien_micro_brain.json','alien_micro_brain_parameters.csv']),
      ([sys.executable,str(ROOT/'tools'/'decode_alienconfig_bml.py'),str(asset_root/'ALIENCONFIGS'),str(out/'alienconfigs_decoded.json')],
       ['alienconfigs_decoded.json','alienconfigs_decoded.csv'])]
    for command,outputs in commands:
        run=subprocess.run(command,capture_output=True,text=True)
        check("portable_regenerator",run.returncode==0,run.stderr or run.stdout)
        for name in outputs:
            check("generated_match",(out/name).read_bytes()==(ROOT/'research'/'generated'/name).read_bytes(),name)

# Runtime trace invariants.
trace=ROOT/'research'/'runtime'/'MENACE_TRACE.jsonl'
rows=[json.loads(x) for x in trace.read_text(encoding='utf-8').splitlines() if x.strip()]
starts=[x for x in rows if x.get('event')=='SESSION_START']
aggressive=[x for x in rows if x.get('event')=='SET_AGGRESSIVE']
transitions=[x for x in rows if x.get('event')=='ADVANCE_TRANSITION']
expected='dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90'
check("runtime_build",bool(starts) and all(x.get('ai_exe_sha256')==expected for x in starts),f"sessions={len(starts)}")
check("runtime_aggressive",any(x['before']['mode']==0 and x['after']['mode']==1 for x in aggressive),f"events={len(aggressive)}")
check("runtime_completions",len(transitions)>=2 and all(x['before']['mode']==1 and x['after']['mode']==0 and x['after']['menace_count']==x['before']['menace_count']+1 and abs(x['increment']-x['after']['accumulator'])<1e-12 for x in transitions),f"events={len(transitions)}")

micro_trace=ROOT/'research'/'runtime'/'EXPANDED_MICRO_TRACE.jsonl'
micro_rows=[json.loads(x) for x in micro_trace.read_text(encoding='utf-8').splitlines() if x.strip()]
micro_senses=[x for x in micro_rows if x.get('event')=='SENSE_CONDITION']; micro_motivations=[x for x in micro_rows if x.get('event')=='MOTIVATION_CONDITION']
true_channels={x['sense_name'] for x in micro_senses if x['pass']}
check("micro_sense_runtime",{'VISUAL','SEE_FLASH_LIGHT','AFFECTED_BY_FLAME_THROWER','HEARD_MOVEMENT','HEARD_COMBAT'}<=true_channels,f"channels={sorted(true_channels)}")
check("micro_attack_runtime",any(x.get('motivation_name')=='ATTACK_MOTIVATION' and x['pass'] for x in micro_motivations) and any(x.get('motivation_name')=='ATTACK_MOTIVATION' and not x['pass'] for x in micro_motivations),f"events={len(micro_motivations)}")
check("micro_context_reset",len({x['behavior_context'] for x in micro_senses+micro_motivations})>=2,'at least two contexts')
with tempfile.TemporaryDirectory() as td:
    out=Path(td)/'expanded_micro_trace_summary.json'
    run=subprocess.run([sys.executable,str(ROOT/'tools'/'RUNTIME_TRACE'/'validate_micro_trace.py'),str(micro_trace),str(out)],capture_output=True,text=True)
    check("micro_trace_validator",run.returncode==0,run.stderr or 'validator pass')
    check("micro_trace_summary_match",out.read_bytes()==(ROOT/'research'/'generated'/'expanded_micro_trace_summary.json').read_bytes(),'JSON summary')
    check("micro_trace_timeline_match",out.with_suffix('.csv').read_bytes()==(ROOT/'research'/'generated'/'expanded_micro_trace_summary.csv').read_bytes(),'CSV timeline')

# Stable headline counts prevent accidentally replacing broad exports with partial runs.
cathode=json.loads((ROOT/'research'/'generated'/'cathode_ai_entities.json').read_text(encoding='utf-8'))
check("cathode_levels",len(cathode.get('levels',[]))==36,f"levels={len(cathode.get('levels',[]))}")
db=json.loads((ROOT/'research'/'generated'/'behavior_tree_db.json').read_text(encoding='utf-8'))
check("behavior_databases",len(db)==36,f"databases={len(db)}")

passed=sum(ok for _,ok,_ in checks)
print(f"Repository verification: {passed}/{len(checks)} checks passed; Markdown={len(markdown)}, links={link_count}, JSON={len(json_files)}, XML={len(xml_files)}")
if failures:
    print("\n".join("FAIL " + x for x in failures),file=sys.stderr); raise SystemExit(1)
print("VERIFY PASS")
