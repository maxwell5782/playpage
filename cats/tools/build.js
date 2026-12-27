const {countSol,logic,canon}=require('./gen.js');const fs=require('fs');
const files=process.argv.slice(2);let all=[];for(const f of files)all=all.concat(JSON.parse(fs.readFileSync(f,'utf8')));
const WANT={5:80,6:140,7:200,8:240,9:190,10:150};
const seen=new Set();const by={};
for(const p of all){const reg=[...p.reg].map(Number);const c=canon(p.n,reg);if(seen.has(c))continue;seen.add(c);
  const u=p.u;p.score=u.t2+3*Math.max(0,u.t2k-1)+2*u.t3;(by[p.n]=by[p.n]||[]).push(p)}
const out=[];
for(const n of Object.keys(WANT).map(Number)){const L=(by[n]||[]).sort((a,b)=>a.score-b.score);const w=WANT[n];
  if(L.length<w)throw new Error('not enough '+n+' '+L.length);
  const pick=[];for(let i=0;i<w;i++)pick.push(L[Math.floor(i*(L.length-1)/(w-1))]);
  // de-dup index collisions (shouldn't happen when L.length>=w)
  if(new Set(pick).size!==w)throw new Error('pick collision');
  out.push(...pick);console.error(n,'pool',L.length,'score',pick[0].score,'..',pick[w-1].score)}
fs.writeFileSync(process.env.OUT,'window.LEVELS="'+out.map(p=>p.reg+p.sol).join(',')+'";\n');
console.error('total',out.length);
