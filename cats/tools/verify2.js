// node verify2.js ../levels.js — every level: right length, n connected regions, exactly one solution (= stored), logic-solvable, no duplicates incl. rotation/mirror/recolor
const {solve,logic,canon}=require('./gen2.js');const fs=require('fs');
const LV=fs.readFileSync(process.argv[2],'utf8').match(/"(.*)"/)[1].split(',');let bad=0;const seen=new Map(),sizes={};
LV.forEach((s,i)=>{let n=5;while(n*n+n<s.length)n++;if(n*n+n!==s.length){bad++;console.log(i,'len');return}
  const reg=[...s.slice(0,n*n)].map(c=>parseInt(c,36)),sol=[...s.slice(n*n)].map(c=>parseInt(c,36));sizes[n]=(sizes[n]||0)+1;
  if(new Set(reg).size!==n||reg.some(v=>v<0||v>=n)){bad++;console.log(i,'regions')}
  for(let g=0;g<n;g++){const cells=reg.map((v,k)=>v===g?k:-1).filter(k=>k>=0);const vis=new Set([cells[0]]),st=[cells[0]];
    while(st.length){const k=st.pop(),r=k/n|0,c=k%n;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const R=r+a,C=c+b;if(R<0||C<0||R>=n||C>=n)continue;const j=R*n+C;if(reg[j]===g&&!vis.has(j)){vis.add(j);st.push(j)}}}
    if(vis.size!==cells.length){bad++;console.log(i,'disconnected')}}
  const sols=solve(n,reg,2);if(sols.length!==1||sols[0].join()!==sol.join()){bad++;console.log(i,'not unique / wrong answer')}
  if(!logic(n,reg).ok){bad++;console.log(i,'needs guessing')}
  const c=canon(n,reg);if(seen.has(c)){bad++;console.log(i,'duplicate of',seen.get(c))}seen.set(c,i)});
console.log('levels',LV.length,'sizes',JSON.stringify(sizes),'problems',bad);
