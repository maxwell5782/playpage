// node run2.js '{"15":60}' seed > pool.json
const G=require('./gen2.js');const T=JSON.parse(process.argv[2]);G.setSeed(+(process.argv[3]||1));const out=[];
for(const[ns,want]of Object.entries(T)){const n=+ns,t0=Date.now();for(let k=0;k<want;k++){const P=G.make(n,Math.min(n*n*3,400));out.push({n,reg:P.reg.map(v=>v.toString(36)).join(''),sol:P.sol.map(v=>v.toString(36)).join(''),u:P.u,s:P.s});
  if(k%10===9)console.error(n,k+1,((Date.now()-t0)/1000|0)+'s')}
 console.error('done',n,((Date.now()-t0)/1000|0)+'s')}
console.log(JSON.stringify(out));
