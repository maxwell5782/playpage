// Generator for any size (5..15): unique solution via targeted region edits,
// fast MRV solver, logic solver with confinement subsets up to size 4.
let seed=1;
function rnd(){seed|=0;seed=seed+0x6D2B79F5|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}
const ri=k=>Math.floor(rnd()*k);
function shuffle(a){for(let i=a.length-1;i>0;i--){const j=ri(i+1);[a[i],a[j]]=[a[j],a[i]]}return a}
function randPerm(n){for(;;){const p=[],used=new Array(n).fill(false);
  const go=r=>{if(r===n)return true;for(const c of shuffle([...Array(n).keys()])){if(used[c]||(r&&Math.abs(p[r-1]-c)<=1))continue;used[c]=true;p[r]=c;if(go(r+1))return true;used[c]=false}return false};
  if(go(0))return p}}
function grow(n,p){const reg=new Array(n*n).fill(-1);for(let r=0;r<n;r++)reg[r*n+p[r]]=r;
  const w=[...Array(n)].map(()=>0.3+rnd()*1.7);let left=n*n-n;
  while(left){const cands=[];for(let i=0;i<n*n;i++)if(reg[i]<0){const r=i/n|0,c=i%n;
      for(const[dr,dc]of[[1,0],[-1,0],[0,1],[0,-1]]){const R=r+dr,C=c+dc;if(R<0||C<0||R>=n||C>=n)continue;const g=reg[R*n+C];if(g>=0)cands.push([i,g])}}
    let tot=0;for(const[,g]of cands)tot+=w[g];let x=rnd()*tot,pick=cands[0];for(const k of cands){x-=w[k[1]];if(x<=0){pick=k;break}}
    reg[pick[0]]=pick[1];left--}
  return reg}
// geometry cache
const GEO={};
function geo(n){if(GEO[n])return GEO[n];const NN=n*n,near=[];
  for(let i=0;i<NN;i++){const r=i/n|0,c=i%n,s=[];for(let dr=-1;dr<=1;dr++)for(let dc=-1;dc<=1;dc++){if(!dr&&!dc)continue;const R=r+dr,C=c+dc;if(R>=0&&C>=0&&R<n&&C<n)s.push(R*n+C)}near.push(s)}
  return GEO[n]={near}}
function unitsOf(n,reg){const U=[];for(let r=0;r<n;r++){const u=[];for(let c=0;c<n;c++)u.push(r*n+c);U.push(u)}
  for(let c=0;c<n;c++){const u=[];for(let r=0;r<n;r++)u.push(r*n+c);U.push(u)}
  for(let g=0;g<n;g++)U.push([]);for(let i=0;i<n*n;i++)U[2*n+reg[i]].push(i);return U}
function killSets(n,reg,U){const {near}=geo(n),KS=[];for(let i=0;i<n*n;i++){const s=new Set([...U[i/n|0],...U[n+i%n],...U[2*n+reg[i]],...near[i]]);s.delete(i);KS.push([...s])}return KS}
// MRV solver: returns up to `limit` solutions (as arrays of col per row)
function solve(n,reg,limit=2){const U=unitsOf(n,reg),KS=killSets(n,reg,U),NN=n*n;
  const cand=new Uint8Array(NN).fill(1),done=new Uint8Array(3*n),sols=[],cur=[];
  const unitOf=i=>[i/n|0,n+i%n,2*n+reg[i]];
  const rec=()=>{let bu=-1,bc=1e9;for(let u=0;u<3*n;u++){if(done[u])continue;let c=0;for(const i of U[u])if(cand[i])c++;if(c<bc){bc=c;bu=u;if(c===0)return false}}
    if(bu<0){const s=new Array(n);for(const i of cur)s[i/n|0]=i%n;sols.push(s);return sols.length>=limit}
    for(const i of U[bu]){if(!cand[i])continue;const off=[];for(const j of KS[i])if(cand[j]){cand[j]=0;off.push(j)}cand[i]=0;
      const us=unitOf(i);for(const u of us)done[u]=1;cur.push(i);
      const stop=rec();cur.pop();for(const u of us)done[u]=0;cand[i]=1;for(const j of off)cand[j]=1;if(stop)return true;
      cand[i]=0;off.push(i);/* exclude i for remaining branches */ 
      // restore exclusion after loop
      i_ex.push(i)}
    return false};
  let i_ex=[];
  // wrap to restore exclusions per level
  const rec2=()=>{const save=i_ex;i_ex=[];const r=rec();for(const i of i_ex)cand[i]=1;i_ex=save;return r};
  // patch recursion to use rec2
  const recBody=rec;
  return (function(){ // simple non-patched version below
    const sols2=[];const cur2=[];
    const go=()=>{let bu=-1,bc=1e9;for(let u=0;u<3*n;u++){if(done[u])continue;let c=0;for(const i of U[u])if(cand[i])c++;if(c<bc){bc=c;bu=u;if(c===0)return false}}
      if(bu<0){const s=new Array(n);for(const i of cur2)s[i/n|0]=i%n;sols2.push(s);return sols2.length>=limit}
      const opts=U[bu].filter(i=>cand[i]);const excl=[];let stop=false;
      for(const i of opts){const off=[];for(const j of KS[i])if(cand[j]){cand[j]=0;off.push(j)}cand[i]=0;
        const us=unitOf(i);for(const u of us)done[u]=1;cur2.push(i);
        stop=go();cur2.pop();for(const u of us)done[u]=0;for(const j of off)cand[j]=1;
        if(stop){cand[i]=1;break}
        excl.push(i)} // i stays excluded for later siblings
      for(const i of excl)cand[i]=1;return stop};
    go();return sols2})()}
function connected(n,reg,g){let s=-1,cnt=0;for(let i=0;i<n*n;i++)if(reg[i]===g){cnt++;if(s<0)s=i}
  if(!cnt)return false;const vis=new Uint8Array(n*n);vis[s]=1;const st=[s];let seen=1;
  while(st.length){const k=st.pop(),r=k/n|0,c=k%n;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const R=r+a,C=c+b;if(R<0||C<0||R>=n||C>=n)continue;const j=R*n+C;if(!vis[j]&&reg[j]===g){vis[j]=1;seen++;st.push(j)}}}
  return seen===cnt}
const nbrs=(n,k)=>{const r=k/n|0,c=k%n;return[[1,0],[-1,0],[0,1],[0,-1]].map(([a,b])=>[r+a,c+b]).filter(([R,C])=>R>=0&&C>=0&&R<n&&C<n).map(([R,C])=>R*n+C)};
// make the puzzle unique by editing cells that alternative solutions rely on
function makeUnique(n,p,reg,maxSteps=4000){const isCat=new Set(p.map((c,r)=>r*n+c));
  for(let step=0;step<maxSteps;step++){const sols=solve(n,reg,2);if(sols.length===1)return reg;
    const other=sols.find(s=>s.some((c,r)=>c!==p[r]));const oc=other.map((c,r)=>r*n+c).filter(i=>!isCat.has(i));
    shuffle(oc);let moved=false;
    for(const x of oc){const old=reg[x];const hs=shuffle([...new Set(nbrs(n,x).map(j=>reg[j]))].filter(h=>h!==old));
      // prefer a region that already holds another cat of `other` (breaks it)
      hs.sort((a,b)=>(other.some((c,r)=>r*n+c!==x&&reg[r*n+c]===b)?1:0)-(other.some((c,r)=>r*n+c!==x&&reg[r*n+c]===a)?1:0));
      for(const h of hs){reg[x]=h;if(connected(n,reg,old)){moved=true;break}reg[x]=old}
      if(moved)break}
    if(!moved){// random boundary move
      for(let t=0;t<50;t++){const x=ri(n*n);if(isCat.has(x))continue;const old=reg[x];const hs=nbrs(n,x).map(j=>reg[j]).filter(h=>h!==old);if(!hs.length)continue;reg[x]=hs[ri(hs.length)];if(connected(n,reg,old))break;reg[x]=old}}
  }
  return null}
function popc(x){let c=0;while(x){x&=x-1;c++}return c}
function* combos(m,k,start=0,acc=[]){if(acc.length===k){yield acc.slice();return}for(let i=start;i<m;i++){acc.push(i);yield* combos(m,k,i+1,acc);acc.pop()}}
// logic solver; maxK limits confinement subset size (humans rarely see more than 3-4)
function logic(n,reg,maxK=4){const NN=n*n,U=unitsOf(n,reg),KS=killSets(n,reg,U).map(a=>new Set(a));
  const cand=new Uint8Array(NN).fill(1),done=new Uint8Array(3*n);let placed=0;
  const used={t1:0,t2:0,t2k:0,t3:0,k1:0,k2:0,k3:0};
  const place=i=>{placed++;cand[i]=0;for(const j of KS[i])cand[j]=0;done[i/n|0]=done[n+i%n]=done[2*n+reg[i]]=1};
  const lineOf=(B,i)=>B===0?(i/n|0):B===1?i%n:reg[i];
  while(placed<n){let prog=false;
    for(let u=0;u<3*n;u++){if(done[u])continue;let c=0,last=-1;for(const i of U[u])if(cand[i]){c++;last=i}if(c===0)return{ok:false};if(c===1){place(last);used.t1++;prog=true;break}}
    if(prog)continue;
    let best=null;
    for(let k=1;k<=maxK&&!best;k++){
      for(const[A,B]of[[2,0],[2,1],[0,2],[1,2]]){if(best)break;
        const idx=[];for(let a=0;a<n;a++)if(!done[A*n+a])idx.push(a);if(k>=idx.length)continue;
        for(const cmb of combos(idx.length,k)){const lines=new Set();const inSub=new Set();
          for(const b of cmb)for(const i of U[A*n+idx[b]]){inSub.add(i);if(cand[i])lines.add(lineOf(B,i))}
          if(lines.size!==k)continue;const el=[];for(const L of lines)for(const i of U[B*n+L])if(cand[i]&&!inSub.has(i))el.push(i);
          if(el.length){best={k,el};break}}}}
    if(best){for(const i of best.el)cand[i]=0;used.t2++;used.t2k=Math.max(used.t2k,best.k);if(best.k===1)used.k1++;else if(best.k===2)used.k2++;else used.k3++;continue}
    const el=[];for(let i=0;i<NN;i++){if(!cand[i])continue;const K=KS[i];
      for(let u=0;u<3*n;u++){if(done[u])continue;let ok=true,has=false;for(const j of U[u]){if(j===i){has=true;break}if(cand[j]&&!K.has(j)){ok=false;break}}if(!has&&ok){el.push(i);break}}}
    if(el.length){for(const i of el)cand[i]=0;used.t3++;continue}
    return{ok:false,used}}
  return{ok:true,used}}
const score=u=>u.k1+3*u.k2+6*u.k3+4*u.t3;
function canon(n,reg){let best=null;for(let t=0;t<8;t++){const map={};let nx=0,s='';
  for(let r=0;r<n;r++)for(let c=0;c<n;c++){let R=r,C=c;if(t&1)C=n-1-C;if(t&2)R=n-1-R;if(t&4)[R,C]=[C,R];const g=reg[R*n+C];if(map[g]===undefined)map[g]=String.fromCharCode(97+nx++);s+=map[g]}
  if(best===null||s<best)best=s}return best}
// one puzzle: unique + logic-solvable, then climb difficulty for `iters` edits
function make(n,iters){for(;;){const p=randPerm(n);let reg=grow(n,p);reg=makeUnique(n,p,reg);if(!reg)continue;
  let L=logic(n,reg);if(!L.ok)continue;let s=score(L.used),u=L.used;const isCat=new Set(p.map((c,r)=>r*n+c));
  for(let it=0,fail=0;it<iters&&fail<Math.max(60,iters/2);it++){const k=ri(n*n);if(isCat.has(k)){continue}
    const old=reg[k],hs=nbrs(n,k).map(j=>reg[j]).filter(h=>h!==old);if(!hs.length){fail++;continue}
    reg[k]=hs[ri(hs.length)];if(!connected(n,reg,old)||solve(n,reg,2).length!==1){reg[k]=old;fail++;continue}
    const L2=logic(n,reg);if(L2.ok&&score(L2.used)>=s){if(score(L2.used)>s)fail=0;s=score(L2.used);u=L2.used}else{reg[k]=old;fail++}}
  return{n,reg,sol:p,u,s}}}
module.exports={solve,logic,canon,make,score,setSeed:s=>seed=s,makeUnique,randPerm,grow};
