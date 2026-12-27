// OUT=../levels.js node build2.js pools...  — places puzzles by schedule.js, hardest of each size's pool, easy→hard in order of appearance
const {canon,logic,score}=require('./gen2.js');const {schedule}=require('./schedule.js');const fs=require('fs');
let all=[];for(const f of process.argv.slice(2))all=all.concat(JSON.parse(fs.readFileSync(f,'utf8')));
const S=schedule();const need={};for(const n of S)need[n]=(need[n]||0)+1;
const seen=new Set(),by={};
for(const p of all){const reg=[...p.reg].map(ch=>parseInt(ch,36));const c=canon(p.n,reg);if(seen.has(c))continue;seen.add(c);(by[p.n]=by[p.n]||[]).push(p)}
const q={};for(const n in need){const L=(by[n]||[]).sort((a,b)=>a.s-b.s);if(L.length<need[n])throw new Error('size '+n+' has '+L.length+' need '+need[n]);q[n]=L.slice(L.length-need[n]);console.error(n,'pool',L.length,'use',need[n],'score',q[n][0].s,'..',q[n][need[n]-1].s)}
const out=S.map(n=>q[n].shift());
fs.writeFileSync(process.env.OUT,'window.LEVELS="'+out.map(p=>p.reg+p.sol).join(',')+'";\n');console.error('total',out.length);
