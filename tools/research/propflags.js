const fs=require('fs');const b=fs.readFileSync(process.argv[2]);
const pe=b.readUInt32LE(0x3c);const nsec=b.readUInt16LE(pe+6);const optsz=b.readUInt16LE(pe+20);const opt=pe+24;const base=b.readBigUInt64LE(opt+24);
const secs=[];for(let i=0;i<nsec;i++){const s=opt+optsz+i*40;secs.push({name:b.toString('latin1',s,s+8).replace(/\0/g,''),va:b.readUInt32LE(s+12),vsz:b.readUInt32LE(s+8),raw:b.readUInt32LE(s+20),rsz:b.readUInt32LE(s+16)})}
const off2va=o=>{for(const s of secs)if(o>=s.raw&&o<s.raw+s.rsz)return base+BigInt(s.va+o-s.raw)};
const F={0x1:'Edit',0x2:'ConstParm',0x4:'BlueprintVisible',0x8:'ExportObject',0x10:'BlueprintReadOnly',0x20:'Net',0x40:'EditFixedSize',0x80:'Parm',0x100:'OutParm',0x200:'ZeroConstructor',0x400:'ReturnParm',0x800:'DisableEditOnTemplate',0x2000:'Transient',0x4000:'Config',0x10000:'DisableEditOnInstance',0x20000:'EditConst',0x40000:'GlobalConfig',0x80000:'InstancedReference',0x200000:'DuplicateTransient',0x1000000:'SaveGame',0x100000000:'RepNotify',0x200000000:'Interp',0x400000000:'NonTransactional',0x800000000:'EditorOnly',0x10000000000:'BlueprintAssignable',0x40000000000:'Protected',0x100000000000:'NativeAccessSpecifierPublic',0x200000000000:'NativeAccessSpecifierProtected',0x400000000000:'NativeAccessSpecifierPrivate',0x800000000000:'SkipSerialization'};
for(const w of process.argv.slice(3)){const pat=Buffer.concat([Buffer.from(w,'latin1'),Buffer.from([0])]);let i=-1;
 while((i=b.indexOf(pat,i+1))>=0){ if(i>0&&b[i-1]!==0)continue; const va=off2va(i);const pb=Buffer.alloc(8);pb.writeBigUInt64LE(va);let j=-1;
  while((j=b.indexOf(pb,j+1))>=0){const flags=b.readBigUInt64LE(j+16);const gen=b[j+24];const arr=b.readInt32LE(j+32);const offs=b.readInt32LE(j+36);
   const names=Object.entries(F).filter(([k])=>(flags&BigInt(k))!==0n).map(([,v])=>v);
   console.log(w,'flags=0x'+flags.toString(16),'gen=',gen,'arrayDim=',arr,'offset=',offs,names.join('|'))}}}
