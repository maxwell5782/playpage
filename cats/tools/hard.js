// Hill-climbs region shapes toward puzzles that need more/harder deductions.
// node hard.js '{"8":10}' seed > pool.json
const G=require('./gen.js');
const T=JSON.parse(process.argv[2]);G.setSeed(+(process.argv[3]||1));
const rnd=G.rnd,ri=k=>Math.floor(rnd()*k);
const score=u=>u.k1+3*u.k2+6*u.k3+4*u.t3;
function connected(n,reg,g){let s=-1,cnt=0;for(let i=0;i<n*n;i++)if(reg[i]===g){cnt++;if(s<0)s=i}
  if(!cnt)return false;const vis=new Uint8Array(n*n);vis[s]=1;const st=[s];let seen=1;
  while(st.length){const k=st.pop(),r=k/n|0,c=k%n;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const R=r+a,C=c+b;if(R<0||C<0||R>=n||C>=n)continue;const j=R*n+C;if(!vis[j]&&reg[j]===g){vis[j]=1;seen++;st.push(j)}}}
  return seen===cnt}
function evalP(n,reg){if(G.countSol(n,reg)!==1)return null;const L=G.logic(n,reg);if(!L.ok)return null;return{u:L.used,s:score(L.used)}}
const out=[];
for(const[ns,want]of Object.entries(T)){const n=+ns;const t0=Date.now();
  for(let got=0;got<want;){
    let p,reg,e;do{p=G.randPerm(n);reg=G.grow(n,p);e=evalP(n,reg)}while(!e);
    const catCell=new Set(p.map((c,r)=>r*n+c));
    for(let it=0,fail=0;it<(n*n*4)&&fail<n*n*2;it++){
      const k=ri(n*n);if(catCell.has(k)){fail++;continue}
      const r=k/n|0,c=k%n;const nb=[[1,0],[-1,0],[0,1],[0,-1]].map(([a,b])=>[r+a,c+b]).filter(([R,C])=>R>=0&&C>=0&&R<n&&C<n).map(([R,C])=>reg[R*n+C]).filter(g=>g!==reg[k]);
      if(!nb.length){fail++;continue}
      const old=reg[k],ng=nb[ri(nb.length)];reg[k]=ng;
      if(!connected(n,reg,old)){reg[k]=old;fail++;continue}
      const e2=evalP(n,reg);
      if(e2&&e2.s>=e.s){if(e2.s>e.s)fail=0;e=e2}else{reg[k]=old;fail++}
    }
    out.push({n,reg:reg.join(''),sol:p.join(''),u:e.u,s:e.s});got++;
  }
  console.error(n,want,(Date.now()-t0)+'ms',out.filter(x=>x.n===n).map(x=>x.s).sort((a,b)=>a-b).join(' '));
}
console.log(JSON.stringify(out));
