'use strict';
// Frida tracer for the Steam PE32 build hashed in evidence_manifest.csv.
// Read-only instrumentation: hooks functions and reads manager/action fields.
const mod=Process.getModuleByName('AI.exe');
const IMAGE_BASE=0x400000;
function at(va){return mod.base.add(va-IMAGE_BASE);}
function u8(p,o){return p.add(o).readU8();}
function u32(p,o){return p.add(o).readU32();}
function f32(p,o){return p.add(o).readFloat();}
function snapshot(p){
  try {
    const controller=p.add(0x1e0).readPointer();
    return {manager:p.toString(),mode:u32(p,0x1e4),menace_count:u8(p,0x1f5),
      enabled:u8(p,0x1f2),candidate_latch:u8(p,0x1f3),max_reached:u8(p,0x1f4),
      controller:controller.toString(),accumulator:controller.isNull()?null:f32(controller,0x6c)};
  } catch(e) {
    return {manager:p.toString(),snapshot_error:String(e)};
  }
}
function hookMethod(name,va){
 Interceptor.attach(at(va),{
  onEnter(args){
   this.self=this.context.ecx;this.before=snapshot(this.self);
   this.progression=this.context.esp.add(4).readFloat();
   this.reset=this.context.esp.add(8).readU8()!==0;
  },
  onLeave(){send({event:name,progression:this.progression,reset:this.reset,before:this.before,after:snapshot(this.self)});}
 });
}
hookMethod('SET_AGGRESSIVE',0x6f42d0);
hookMethod('SET_NORMAL',0x6f4520);
Interceptor.attach(at(0x6f4720),{
 onEnter(){this.self=this.context.ecx;this.before=snapshot(this.self);this.increment=this.context.esp.add(4).readFloat();},
 onLeave(){const after=snapshot(this.self);if(after.mode!==this.before.mode||after.menace_count!==this.before.menace_count)
  send({event:'ADVANCE_TRANSITION',increment:this.increment,before:this.before,after});}
});
Interceptor.attach(at(0x6fc3f0),{
 onEnter(){this.self=this.context.ecx;this.full=this.context.esp.add(4).readU8()!==0;this.before=snapshot(this.self);},
 onLeave(){send({event:'RESET_OR_START',full:this.full,before:this.before,after:snapshot(this.self)});}
});
Interceptor.attach(at(0x4103a0),{
 onEnter(){const action=this.context.ecx;send({event:'ACTION_SET_MENACE_MANAGER',aggressive:u8(action,8)!==0,
  reset:u8(action,9)!==0,progression:f32(action,0xc)});}
});
const motivationNames={0:'CINEMATIC_MOTIVATION',1:'ATTACK_MOTIVATION',2:'DESPAWN_MOTIVATION',
  5:'SEARCH_SYSTEMATIC_MOTIVATION',6:'STALK_MOTIVATION',7:'BACKSTAGE_STALK_MOTIVATION',
  8:'SHOT_MOTIVATION',9:'SUSPECT_TARGET_RESPONSE_MOTIVATION',10:'THREAT_AWARE_MOTIVATION',
  22:'SUSPICIOUS_ITEM_MOTIVATION',24:'STUN_DAMAGE_MOTIVATION',25:'BREAKOUT_MOTIVATION',
  26:'PLAYER_HIDE_MOTIVATION',29:'AMBUSH_MOTIVATION'};
const senseNames={0:'VISUAL',1:'HEARD_COMBAT',3:'HEARD_MOVEMENT',4:'DAMAGED',5:'TOUCHED',
  6:'AFFECTED_BY_FLAME_THROWER',7:'SEE_FLASH_LIGHT',8:'COMBINED'};
const motivationState={};
Interceptor.attach(at(0x6d3630),{
 onEnter(args){this.node=this.context.ecx;this.behaviorContext=args[0];
   try{this.kind=u32(this.node,0x14);}catch(e){this.kind=-1;}
   this.key=this.node.toString()+':'+this.behaviorContext.toString();},
 onLeave(retval){
   if(!(this.kind in motivationNames))return;
   const pass=retval.toInt32()!==0,previous=motivationState[this.key];
   if(previous===pass)return; motivationState[this.key]=pass;
   send({event:'MOTIVATION_CONDITION',node:this.node.toString(),behavior_context:this.behaviorContext.toString(),
     motivation:this.kind,motivation_name:motivationNames[this.kind],pass,previous:previous===undefined?null:previous});
 }
});
const senseState={};
Interceptor.attach(at(0x6d2d10),{
 onEnter(args){this.node=this.context.ecx;this.behaviorContext=args[0];
   try{
     this.sense=u32(this.node,0x14);this.threshold=u32(this.node,0x18);this.requireActive=u8(this.node,0x1c)!==0;
     const valuePtr=this.behaviorContext.add(0x3160+this.sense*4).readPointer();
     const activePtr=this.behaviorContext.add(0x3180+this.sense*4).readPointer();
     this.activation=valuePtr.isNull()?null:u32(valuePtr,0x14);
     this.active=activePtr.isNull()?null:u8(activePtr,0x14)!==0;
   }catch(e){this.sense=-1;this.activation=null;this.active=null;}
   this.key=this.node.toString()+':'+this.behaviorContext.toString();},
 onLeave(retval){
   if(!(this.sense in senseNames))return;
   const pass=retval.toInt32()!==0,previous=senseState[this.key];
   if(previous===pass)return; senseState[this.key]=pass;
   send({event:'SENSE_CONDITION',node:this.node.toString(),behavior_context:this.behaviorContext.toString(),
     sense:this.sense,sense_name:senseNames[this.sense],threshold:this.threshold,
     require_active:this.requireActive,activation:this.activation,active:this.active,
     pass,previous:previous===undefined?null:previous});
 }
});
send({event:'TRACE_READY',module_base:mod.base.toString(),module_size:mod.size});
