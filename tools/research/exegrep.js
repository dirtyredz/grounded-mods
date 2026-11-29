const fs=require('fs');const b=fs.readFileSync(process.argv[2]);
for(const w of process.argv.slice(3)){const a=Buffer.from(w,'utf16le'),c=Buffer.from(w,'latin1');let n=0,m=0,i=-1;while((i=b.indexOf(a,i+1))>=0)n++;i=-1;while((i=b.indexOf(c,i+1))>=0)m++;console.log(w,'utf16:',n,'ascii:',m)}
