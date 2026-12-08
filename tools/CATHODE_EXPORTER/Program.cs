using CATHODE;
using CATHODE.Scripting;
using CATHODE.Scripting.Internal;
using System.Text.Json;

if (args.Length != 2) { Console.Error.WriteLine("Usage: CATHODE_EXPORTER <game-root> <output-json>"); return 2; }
string gameRoot=Path.GetFullPath(args[0]), output=Path.GetFullPath(args[1]);
string[] terms={"menace","alienconfig","alien_config","backstage","areasweep","area_sweep"};
var levels=new List<object>();
var dummyEnv=new EnvironmentAnimations("__MISSING__",null!);
var dummyCol=new CollisionMaps("__MISSING__",null!,null!);
var dummyReds=new RenderableElements("__MISSING__",null!,null!);
foreach(string pak in Directory.EnumerateFiles(Path.Combine(gameRoot,"DATA","ENV","PRODUCTION"),"COMMANDS.PAK",SearchOption.AllDirectories).Order()) {
  try {
    var commands=new Commands(pak,dummyEnv,dummyCol,dummyReds);
    var matches=new List<object>(); int entities=0;
    foreach(var comp in commands.Entries) {
      foreach(var ent in comp.functions) {
        entities++; string fname=ent.function.ToString(); string ename=ent.shortGUID.ToString();
        var pars=ent.parameters.Select(p=>new {name=p.name.ToString(),guid=$"0x{p.name.AsUInt32:x8}",variant=p.variant.ToString(),type=p.content?.dataType.ToString(),value=p.content?.ToString()}).ToList();
        string hay=(fname+" "+ename+" "+string.Join(" ",pars.Select(p=>p.name+" "+p.value))).ToLowerInvariant();
        if(terms.Any(hay.Contains)) matches.Add(new {composite=comp.name,composite_guid=$"0x{comp.shortGUID.AsUInt32:x8}",entity=ename,entity_guid=$"0x{ent.shortGUID.AsUInt32:x8}",function=fname,function_guid=$"0x{ent.function.AsUInt32:x8}",parameters=pars,links=ent.childLinks.Select(l=>l.ToString()).ToList()});
      }
    }
    if(matches.Count>0) levels.Add(new {path=Path.GetRelativePath(gameRoot,pak).Replace('\\','/'),composites=commands.Entries.Count,entities,matches});
    Console.WriteLine($"{Path.GetFileName(Path.GetDirectoryName(pak))}: {matches.Count} matches / {entities} functions");
  } catch(Exception e) { levels.Add(new {path=Path.GetRelativePath(gameRoot,pak).Replace('\\','/'),error=e.ToString()}); }
}
Directory.CreateDirectory(Path.GetDirectoryName(output)!);
File.WriteAllText(output,JsonSerializer.Serialize(new {cathodeLib="0.12.2",gameRoot,levels},new JsonSerializerOptions{WriteIndented=true}));
return 0;
