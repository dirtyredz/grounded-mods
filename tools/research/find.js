// usage: node find.js file.json regex  -> prints export ObjectName/class and matching property Name/Value
const fs=require('fs');const j=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));const re=new RegExp(process.argv[3],'i');
function walk(node,path){ if(Array.isArray(node)){node.forEach((x,i)=>walk(x,path));return}
 if(node&&typeof node==='object'){ if(typeof node.Name==='string'&&re.test(node.Name)&&('Value' in node)){const v=node.Value;console.log(path,'::',node.Name,'(',(node.$type||'').split(',')[0].split('.').pop(),') =',typeof v==='object'?JSON.stringify(v).slice(0,200):v)}
  for(const k of Object.keys(node)) if(k!=='$type') walk(node[k],path+(node.Name&&k==='Value'?'.'+node.Name:''))}}
(j.Exports||[]).forEach((e,i)=>walk(e.Data||[],`[${i+1}] ${e.ObjectName} <${(j.Imports[-e.ClassIndex-1]||{}).ObjectName||e.ClassIndex}>`));
