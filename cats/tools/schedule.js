// Board size for each of the 1000 levels: grows 5→15, sometimes smaller (a breather) or one bigger.
function schedule(total=1000,seed=7){let s=seed;const r=()=>(s=Math.imul(s^s>>>15,2246822507)+1013904223|0,(s>>>0)/4294967296);
  const out=[];for(let i=0;i<total;i++){const base=5+Math.floor(11*i/total);let n=base;
    if(i>=10){const x=r();if(x<.12)n=base-1;else if(x<.2)n=base-2;else if(x<.27)n=base+1}
    out.push(Math.max(5,Math.min(15,n)))}return out}
module.exports={schedule};
if(require.main===module){const S=schedule();const c={};for(const n of S)c[n]=(c[n]||0)+1;console.log(JSON.stringify(c));console.log(S.slice(0,60).join(' '))}
