// Independent check of levels.js: count, unique solution, matches stored answer, logic-solvable, no duplicates (rotation/mirror/recolor), regions connected & n regions.
const {countSol,logic,canon}=require('./gen.js');const fs=require('fs');
const src=fs.readFileSync(process.argv[2],'utf8');const LV=src.match(/"(.*)"/)[1].split(',');
let bad=0;const seen=new Map();const sizes={};
LV.forEach((s,i)=>{let n=5;while(n*n+n<s.length)n++;if(n*n+n!==s.length){bad++;console.log(i,'len');return}
  const reg=[...s.slice(0,n*n)].map(Number),sol=[...s.slice(n*n)].map(Number);sizes[n]=(sizes[n]||0)+1;
  if(new Set(reg).size!==n){bad++;console.log(i,'regions')}
  for(let g=0;g<n;g++){const cells=reg.map((v,k)=>v===g?k:-1).filter(k=>k>=0);const vis=new Set([cells[0]]);const st=[cells[0]];
    while(st.length){const k=st.pop();const r=k/n|0,c=k%n;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const R=r+a,C=c+b;if(R<0||C<0||R>=n||C>=n)continue;const j=R*n+C;if(reg[j]===g&&!vis.has(j)){vis.add(j);st.push(j)}}}
    if(vis.size!==cells.length){bad++;console.log(i,'disconnected')}}
  if(countSol(n,reg,3)!==1){bad++;console.log(i,'not unique')}
  // stored answer valid
  const cs=new Set(sol),rs=new Set(sol.map((c,r)=>reg[r*n+c]));let adj=false;for(let r=1;r<n;r++)if(Math.abs(sol[r]-sol[r-1])<=1)adj=true;
  if(cs.size!==n||rs.size!==n||adj){bad++;console.log(i,'bad answer')}
  if(!logic(n,reg).ok){bad++;console.log(i,'needs guessing')}
  const c=canon(n,reg);if(seen.has(c)){bad++;console.log(i,'duplicate of',seen.get(c))}seen.set(c,i)});
console.log('levels',LV.length,'sizes',JSON.stringify(sizes),'problems',bad);
