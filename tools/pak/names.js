const fs=require('fs');
function fstr(b,o){let n=b.readInt32LE(o);o+=4;if(n===0)return['',o];if(n>0){const s=b.toString('latin1',o,o+n-1);return[s,o+n]}n=-n;return[b.toString('utf16le',o,o+2*n-2),o+2*n]}
for(const p of process.argv.slice(2)){
 const b=fs.readFileSync(p);let o=4;const legacy=b.readInt32LE(o);o+=4;if(legacy!==-4)o+=4;
 const ue4=b.readInt32LE(o);o+=8;if(legacy<=-8)o+=4;const ncv=b.readInt32LE(o);o+=4+ncv*20;o+=4;
 let f;[f,o]=fstr(b,o);const flags=b.readUInt32LE(o),nc=b.readInt32LE(o+4),no=b.readInt32LE(o+8);
 const names=[];let q=no;for(let i=0;i<nc;i++){let s;[s,q]=fstr(b,q);q+=4;names.push(s)}
 console.log('==',p,'ue4',ue4,'flags',flags.toString(16),'unversioned',!!(flags&0x2000),'names',nc);console.log(names.join(' | '));
}
