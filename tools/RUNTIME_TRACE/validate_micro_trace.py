#!/usr/bin/env python3
"""Validate and summarize transition-only micro-brain runtime evidence."""
from __future__ import annotations
import argparse,csv,hashlib,json
from collections import Counter
from pathlib import Path
EXPECTED="dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90"
ap=argparse.ArgumentParser();ap.add_argument('trace',type=Path);ap.add_argument('output',type=Path);a=ap.parse_args()
raw=a.trace.read_bytes();rows=[json.loads(x) for x in raw.decode('utf-8').splitlines() if x.strip()]
counts=Counter(x.get('event') for x in rows);checks=[]
def check(name,ok,detail): checks.append({'name':name,'passed':bool(ok),'detail':detail})
starts=[x for x in rows if x.get('event')=='SESSION_START']; senses=[x for x in rows if x.get('event')=='SENSE_CONDITION']; motivations=[x for x in rows if x.get('event')=='MOTIVATION_CONDITION']; setters=[x for x in rows if x.get('event')=='SET_AGGRESSIVE']
contexts=sorted({x['behavior_context'] for x in senses+motivations})
check('known_executable',len(starts)==1 and starts[0].get('ai_exe_sha256')==EXPECTED,f"sessions={len(starts)}")
check('labeled_scenario',bool(starts and starts[0].get('scenario')!='unspecified'),starts[0].get('scenario') if starts else 'missing')
check('ready_and_clean_detach',counts['TRACE_READY']==1 and counts['SESSION_DETACHED']==1,f"ready={counts['TRACE_READY']} detached={counts['SESSION_DETACHED']}")
check('multiple_behavior_contexts',len(contexts)>=2,f"contexts={len(contexts)}")
attack=[x for x in motivations if x.get('motivation_name')=='ATTACK_MOTIVATION']
check('attack_motivation_transition',any(x['pass'] for x in attack) and any(not x['pass'] for x in attack),f"events={len(attack)}")
required={'VISUAL','SEE_FLASH_LIGHT','AFFECTED_BY_FLAME_THROWER','HEARD_MOVEMENT','HEARD_COMBAT'}
true_senses={x['sense_name'] for x in senses if x['pass']}
check('local_sense_channels',required<=true_senses,f"true={sorted(true_senses)}")
check('visual_thresholds',any(x['pass'] and x['sense_name']=='VISUAL' and x['threshold']==1 for x in senses) and any(x['pass'] and x['sense_name']=='VISUAL' and x['threshold']==2 for x in senses),'thresholds 1 and 2')
check('visual_gain_and_loss',any(x['sense_name']=='VISUAL' and x['pass'] and x.get('previous') is False for x in senses) and any(x['sense_name']=='VISUAL' and not x['pass'] and x.get('previous') is True for x in senses),'observed true/false transitions')
valid_pass=[x for x in senses if x['pass']]
check('sense_value_invariants',all(x['activation'] is not None and x['activation']>=x['threshold'] and (not x['require_active'] or x['active']) for x in valid_pass),f"checked={len(valid_pass)}")
check('aggressive_setters',len(setters)>=2 and all(not x['reset'] for x in setters),f"progressions={[x['progression'] for x in setters]}")
summary={'trace':a.trace.name,'sha256':hashlib.sha256(raw).hexdigest(),'record_count':len(rows),'event_counts':dict(sorted(counts.items())),'scenario':starts[0].get('scenario') if starts else None,'first_utc':rows[0].get('utc') if rows else None,'last_utc':rows[-1].get('utc') if rows else None,'behavior_contexts':contexts,'true_sense_channels':sorted(true_senses),'motivation_counts':{f"{k[0]}:{str(k[1]).lower()}":v for k,v in sorted(Counter((x['motivation_name'],x['pass']) for x in motivations).items())},'sense_counts':{f"{k[0]}:{str(k[1]).lower()}":v for k,v in sorted(Counter((x['sense_name'],x['pass']) for x in senses).items())},'aggressive_progressions':[x['progression'] for x in setters],'checks':checks,'passed':all(x['passed'] for x in checks)}
a.output.parent.mkdir(parents=True,exist_ok=True);a.output.write_text(json.dumps(summary,indent=2)+'\n',encoding='utf-8')
with a.output.with_suffix('.csv').open('w',newline='',encoding='utf-8') as f:
 w=csv.writer(f);w.writerow(['utc','event','behavior_context','name','pass','activation','threshold','active','progression','reset'])
 for x in rows:
  if x.get('event') not in {'SENSE_CONDITION','MOTIVATION_CONDITION','SET_AGGRESSIVE','ADVANCE_TRANSITION'}:continue
  w.writerow([x.get('utc'),x['event'],x.get('behavior_context'),x.get('sense_name') or x.get('motivation_name'),x.get('pass'),x.get('activation'),x.get('threshold'),x.get('active'),x.get('progression'),x.get('reset')])
print(json.dumps(summary,indent=2));raise SystemExit(0 if summary['passed'] else 1)
