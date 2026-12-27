// Generates logic-solvable, unique-solution cat puzzles.
const N_TARGET = require.main===module?JSON.parse(process.argv[2]||'{"5":10}'):{};
let seed = require.main===module?+(process.argv[3]||1):1;
function rnd(){seed|=0;seed=seed+0x6D2B79F5|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}
const ri=k=>Math.floor(rnd()*k);
function shuffle(a){for(let i=a.length-1;i>0;i--){const j=ri(i+1);[a[i],a[j]]=[a[j],a[i]]}return a}
function randPerm(n){ // non-adjacent permutation p[row]=col
  for(;;){const p=[];const used=new Array(n).fill(false);
    const go=r=>{if(r===n)return true;const cs=shuffle([...Array(n).keys()]);for(const c of cs){if(used[c])continue;if(r&&Math.abs(p[r-1]-c)<=1)continue;used[c]=true;p[r]=c;if(go(r+1))return true;used[c]=false}return false};
    if(go(0))return p}
}
function grow(n,p){
  const reg=new Array(n*n).fill(-1);const fr=[];
  for(let r=0;r<n;r++){reg[r*n+p[r]]=r}
  const w=[...Array(n)].map(()=>0.3+rnd()*1.7);
  let left=n*n-n;
  while(left){
    // pick random region weighted, then random frontier cell of it
    const cands=[];
    for(let i=0;i<n*n;i++)if(reg[i]<0){const r=i/n|0,c=i%n;
      for(const[dr,dc]of[[1,0],[-1,0],[0,1],[0,-1]]){const rr=r+dr,cc=c+dc;if(rr<0||cc<0||rr>=n||cc>=n)continue;const g=reg[rr*n+cc];if(g>=0)cands.push([i,g])}}
    let tot=0;for(const[,g]of cands)tot+=w[g];let x=rnd()*tot;let pick=cands[0];
    for(const k of cands){x-=w[k[1]];if(x<=0){pick=k;break}}
    reg[pick[0]]=pick[1];left--;
  }
  return reg;
}
function countSol(n,reg,limit=2){
  let cnt=0;const colU=new Array(n).fill(false),regU=new Array(n).fill(false);let prev=-9;const p=[];
  const go=r=>{if(r===n){cnt++;return cnt>=limit}
    for(let c=0;c<n;c++){if(colU[c])continue;if(r&&Math.abs(p[r-1]-c)<=1)continue;const g=reg[r*n+c];if(regU[g])continue;
      colU[c]=regU[g]=true;p[r]=c;if(go(r+1))return true;colU[c]=regU[g]=false}return false};
  go(0);return cnt;
}
// Logical solver. returns {ok, score, used}
function logic(n,reg){
  const NN=n*n;const cand=new Array(NN).fill(true);const cat=new Array(NN).fill(false);
  const units=[];for(let r=0;r<n;r++){const u=[];for(let c=0;c<n;c++)u.push(r*n+c);units.push(u)}
  for(let c=0;c<n;c++){const u=[];for(let r=0;r<n;r++)u.push(r*n+c);units.push(u)}
  for(let g=0;g<n;g++){const u=[];for(let i=0;i<NN;i++)if(reg[i]===g)u.push(i);units.push(u)}
  const kills=i=>{const r=i/n|0,c=i%n,s=new Set();for(let k=0;k<n;k++){s.add(r*n+k);s.add(k*n+c)}for(const j of units[2*n+reg[i]])s.add(j);
    for(let dr=-1;dr<=1;dr++)for(let dc=-1;dc<=1;dc++){const rr=r+dr,cc=c+dc;if(rr>=0&&cc>=0&&rr<n&&cc<n)s.add(rr*n+cc)}s.delete(i);return s};
  const KS=[];for(let i=0;i<NN;i++)KS.push(kills(i));
  let placed=0;const used={t1:0,t2:0,t2k:0,t3:0,k1:0,k2:0,k3:0};
  const place=i=>{cat[i]=true;cand[i]=false;placed++;for(const j of KS[i])cand[j]=false};
  const unitDone=u=>u.some(i=>cat[i]);
  while(placed<n){
    // T1
    let prog=false;
    for(const u of units){if(unitDone(u))continue;const cs=u.filter(i=>cand[i]);if(cs.length===0)return{ok:false};if(cs.length===1){place(cs[0]);used.t1++;prog=true;break}}
    if(prog)continue;
    // T2: k regions in k rows/cols, k rows/cols in k regions
    let best=null;
    const open=g=>!unitDone(units[2*n+g]);
    for(const [A,B] of [[0,2],[1,2],[2,0],[2,1]]){ // unit-type A subsets confined to type-B lines
      const idxA=[...Array(n).keys()].filter(k=>!unitDone(units[A*n+k]));
      const m=idxA.length;
      for(let mask=1;mask<(1<<m)-1;mask++){
        const k=popc(mask);if(best&&k>=best.k)continue;
        const lines=new Set();
        for(let b=0;b<m;b++)if(mask>>b&1)for(const i of units[A*n+idxA[b]])if(cand[i])lines.add(B===0?(i/n|0):B===1?i%n:reg[i]);
        if(lines.size===k){ // eliminate cands in those lines not in subset
          const inSub=new Set();for(let b=0;b<m;b++)if(mask>>b&1)for(const i of units[A*n+idxA[b]])inSub.add(i);
          const el=[];for(const L of lines)for(const i of units[B*n+L])if(cand[i]&&!inSub.has(i))el.push(i);
          if(el.length)best={k,el};
        }
      }
    }
    if(best){for(const i of best.el)cand[i]=false;used.t2++;used.t2k=Math.max(used.t2k,best.k);if(best.k===1)used.k1++;else if(best.k===2)used.k2++;else used.k3++;continue}
    // T3: a candidate whose placement empties a unit
    let el=[];
    for(let i=0;i<NN;i++){if(!cand[i])continue;const K=KS[i];
      for(const u of units){if(unitDone(u)||u.includes(i))continue;if(u.every(j=>!cand[j]||K.has(j))){el.push(i);break}}}
    if(el.length){for(const i of el)cand[i]=false;used.t3++;continue}
    return{ok:false,used};
  }
  return{ok:true,used};
}
function popc(x){let c=0;while(x){x&=x-1;c++}return c}
function canon(n,reg){
  let best=null;
  for(let t=0;t<8;t++){const map={};let nx=0;let s='';
    for(let r=0;r<n;r++)for(let c=0;c<n;c++){let R=r,C=c;if(t&1)C=n-1-C;if(t&2)R=n-1-R;if(t&4)[R,C]=[C,R];
      const g=reg[R*n+C];if(map[g]===undefined)map[g]=String.fromCharCode(97+nx++);s+=map[g]}
    if(best===null||s<best)best=s}
  return best;
}
module.exports={randPerm,grow,countSol,logic,canon,rnd:()=>rnd(),setSeed:s=>seed=s};
if(require.main===module){
  const out=[];const seen=new Set();
  for(const [ns,want] of Object.entries(N_TARGET)){const n=+ns;let got=0,tries=0,uniq=0;const t0=Date.now();
    while(got<want){tries++;const p=randPerm(n);const reg=grow(n,p);
      if(countSol(n,reg)!==1)continue;uniq++;
      const L=logic(n,reg);if(!L.ok)continue;const cs=canon(n,reg);if(seen.has(cs))continue;seen.add(cs);
      out.push({n,reg:reg.join(''),sol:p.join(''),u:L.used});got++}
    console.error(n,'tries',tries,'uniq',uniq,'got',got,(Date.now()-t0)+'ms');
  }
  console.log(JSON.stringify(out));
}
