// scratch toolchain trial: add CozinessCheckRadius=4000 to GlobalBuildingData; set PlankStorage Capacity=40
const fs=require('fs');
function load(p){return JSON.parse(fs.readFileSync(p,'utf8'))}
const g=load('json/GlobalBuildingData.json');
const props=g.Exports[0].Data; const tmpl=props.find(p=>p.Name==='BuildSoundRange');
const np=JSON.parse(JSON.stringify(tmpl)); np.Name='CozinessCheckRadius'; np.Value=4000;
props.push(np); if(!g.NameMap.includes('CozinessCheckRadius')) g.NameMap.push('CozinessCheckRadius');
fs.writeFileSync('trial/GlobalBuildingData.json',JSON.stringify(g));
const s=load('json/BP_PlankStorage.json'); s.Exports[1].Data.find(p=>p.Name==='Capacity').Value=40;
fs.writeFileSync('trial/BP_PlankStorage.json',JSON.stringify(s));
