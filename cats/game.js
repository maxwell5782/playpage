(()=>{
'use strict';
const $=id=>document.getElementById(id);
// ---------- art (all drawn here, no emoji) ----------
function catSVG(mood){ // ginger tabby face, viewBox 0 0 100 100
  const eyes = mood==='happy'
    ? '<path d="M29 54q6-7 12 0M59 54q6-7 12 0" stroke="#3A2A24" stroke-width="4.5" fill="none" stroke-linecap="round"/>'
    : mood==='sad'
    ? '<path d="M29 52q6 5 12 0M59 52q6 5 12 0" stroke="#3A2A24" stroke-width="4.5" fill="none" stroke-linecap="round"/><path d="M33 60q-2 6 0 8" stroke="#6FB7E8" stroke-width="3.5" fill="none" stroke-linecap="round"/>'
    : '<ellipse cx="35" cy="53" rx="6" ry="7.5" fill="#3A2A24"/><ellipse cx="65" cy="53" rx="6" ry="7.5" fill="#3A2A24"/><circle cx="37.2" cy="50" r="2.3" fill="#fff"/><circle cx="67.2" cy="50" r="2.3" fill="#fff"/>';
  return `<path d="M14 44L18 10L42 28Z" fill="#F29A3E" stroke="#B9601C" stroke-width="3" stroke-linejoin="round"/>
<path d="M86 44L82 10L58 28Z" fill="#F29A3E" stroke="#B9601C" stroke-width="3" stroke-linejoin="round"/>
<path d="M21 36L23 19L35 29Z" fill="#FFC6C9"/><path d="M79 36L77 19L65 29Z" fill="#FFC6C9"/>
<ellipse cx="50" cy="58" rx="40" ry="34" fill="#F29A3E" stroke="#B9601C" stroke-width="3"/>
<path d="M50 25v11M41 27l2 9M59 27l-2 9" stroke="#C96A22" stroke-width="4" stroke-linecap="round"/>
<path d="M11 58h9M12 66l8-3M89 58h-9M88 66l-8-3" stroke="#C96A22" stroke-width="3.5" stroke-linecap="round"/>
<ellipse cx="50" cy="72" rx="19" ry="14" fill="#FFF4E6"/>
${eyes}
<path d="M46 64h8l-4 4.5z" fill="#E86A7A" stroke="#C24C5C" stroke-width="1.5" stroke-linejoin="round"/>
<path d="M50 68.5v3.5M50 72q-4 4-8 1M50 72q4 4 8 1" stroke="#3A2A24" stroke-width="2.6" fill="none" stroke-linecap="round"/>
<ellipse cx="25" cy="67" rx="6" ry="3.6" fill="#FF9AA6" opacity=".55"/><ellipse cx="75" cy="67" rx="6" ry="3.6" fill="#FF9AA6" opacity=".55"/>`;
}
const HEART='<svg viewBox="0 0 24 24"><path d="M12 21s-8-5.3-8-11.2A4.6 4.6 0 0 1 12 7a4.6 4.6 0 0 1 8 2.8C20 15.7 12 21 12 21z" fill="#E84A5F" stroke="#B5283C" stroke-width="1.6"/></svg>';
const HEART0='<svg viewBox="0 0 24 24"><path d="M12 21s-8-5.3-8-11.2A4.6 4.6 0 0 1 12 7a4.6 4.6 0 0 1 8 2.8C20 15.7 12 21 12 21z" fill="#E9DCD2" stroke="#CDBBAE" stroke-width="1.6"/></svg>';
$('heroCat').innerHTML=catSVG('happy');$('winCat').innerHTML=catSVG('happy');$('loseCat').innerHTML=catSVG('sad');
document.querySelectorAll('svg.mini').forEach(s=>s.innerHTML=catSVG());
const catImg=new Image();catImg.src='data:image/svg+xml,'+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'+catSVG()+'</svg>');
catImg.onload=()=>{draw();howDraw()};

// colors: distinct hues + dark borders between regions, so color is never the only cue
const COL=['#F49AB0','#F6D25A','#78AEEA','#B39BEA','#8FD27F','#F5A05A','#C4BCB3','#5DCBC4','#C9A27A','#E07FD0','#E86B6B','#5B7FD6','#C5D86D','#4FA37A','#7D8A99'];
// pick which color goes to which region so touching regions look as different as possible
function hex2lab(h){let [r,g,b]=[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)/255).map(v=>v>.04045?((v+.055)/1.055)**2.4:v/12.92);
  let x=(r*.4124+g*.3576+b*.1805)/.9505,y=r*.2126+g*.7152+b*.0722,z=(r*.0193+g*.1192+b*.9505)/1.089;
  const f=t=>t>.008856?Math.cbrt(t):7.787*t+16/116;x=f(x);y=f(y);z=f(z);return[116*y-16,500*(x-y),200*(y-z)]}
const LAB=COL.map(hex2lab);const DARK=LAB.map(l=>l[0]<62);const DE=COL.map((_,i)=>COL.map((_,j)=>Math.hypot(LAB[i][0]-LAB[j][0],LAB[i][1]-LAB[j][1],LAB[i][2]-LAB[j][2])));
function colorMap(n,reg,seed){const adj=new Set();
  for(let r=0;r<n;r++)for(let c=0;c<n;c++){const k=r*n+c;for(const j of[c<n-1?k+1:-1,r<n-1?k+n:-1,(c<n-1&&r<n-1)?k+n+1:-1,(c>0&&r<n-1)?k+n-1:-1]){if(j<0)continue;const a=reg[k],b=reg[j];if(a!==b)adj.add(Math.min(a,b)*16+Math.max(a,b))}}
  const pairs=[...adj].map(v=>[v>>4,v&15]);let s=seed|0;const rnd=()=>(s=Math.imul(s^s>>>15,2246822507)+1013904223|0,(s>>>0)/4294967296);
  const score=m=>{let mn=1e9,sum=0;for(const[a,b]of pairs){const d=DE[m[a]][m[b]];if(d<mn)mn=d;sum+=d}return mn*1000+sum};
  let best=[...Array(n).keys()],bs=score(best);
  for(let t=0;t<400;t++){const m=[...Array(COL.length).keys()];for(let i=m.length-1;i>0;i--){const j=Math.floor(rnd()*(i+1));[m[i],m[j]]=[m[j],m[i]]}const sc=score(m);if(sc>bs){bs=sc;best=m}}
  return best}

// ---------- levels ----------
const LV=window.LEVELS.split(',');
const TOTAL=LV.length;
function parse(i){const s=LV[i];let n=5;while(n*n+n<s.length)n++;
  return{n,reg:[...s.slice(0,n*n)].map(ch=>parseInt(ch,36)),sol:[...s.slice(n*n)].map(ch=>parseInt(ch,36))}}

// ---------- save ----------
const KEY='cats_v3'; // bump whenever the level set changes
let S={done:'',cur:0,how:false};
try{Object.assign(S,JSON.parse(localStorage.getItem(KEY)||'{}'))}catch(e){}
if(S.done.length<TOTAL)S.done=S.done.padEnd(TOTAL,'0');
const save=()=>{try{localStorage.setItem(KEY,JSON.stringify(S))}catch(e){}};
const isDone=i=>S.done[i]==='1';
const doneCount=()=>{let c=0;for(const ch of S.done)if(ch==='1')c++;return c};
const maxOpen=()=>{let m=0;for(let i=0;i<TOTAL;i++)if(isDone(i))m=i+1;return Math.min(TOTAL-1,m)};
const firstUndone=()=>{for(let i=0;i<TOTAL;i++)if(!isDone(i))return i;return TOTAL-1};

// ---------- views ----------
function show(v){document.querySelectorAll('.view').forEach(e=>e.classList.toggle('on',e.id===v));if(v==='game')requestAnimationFrame(layout);if(v==='home')homeUpd()}
function homeUpd(){const d=doneCount();$('hProg').textContent=`已過 ${d} / ${TOTAL} 關`;$('hPlay').textContent=d?'繼續玩':'開始玩'}
$('hPlay').onclick=()=>startLevel(firstUndone());
$('hLevels').onclick=()=>{page=Math.floor(Math.min(S.cur,maxOpen())/PER);cards();show('levels')};
$('lBack').onclick=()=>show('home');
$('gBack').onclick=()=>{page=Math.floor(S.cur/PER);cards();show('levels')};
const ov=(id,on)=>$(id).classList.toggle('on',on);
$('hHow').onclick=()=>{ov('ovHow',true);howDraw()};$('howOk').onclick=()=>{ov('ovHow',false);S.how=true;save()};
const PER=50;let page=0;
function sizeOf(i){let n=5;while(n*n+n<LV[i].length)n++;return n}
function cards(){const el=$('cards');el.innerHTML='';const mo=maxOpen();
  const pages=Math.ceil(TOTAL/PER);page=Math.max(0,Math.min(pages-1,page));
  $('pTxt').textContent=`${page*PER+1}–${Math.min(TOTAL,(page+1)*PER)} 關`;
  for(let i=page*PER;i<Math.min(TOTAL,(page+1)*PER);i++){const b=document.createElement('button');b.className='lvb';
    const n=sizeOf(i);b.innerHTML=`${i+1}<small>${n}×${n}</small>`;
    if(isDone(i))b.classList.add('done');if(i===S.cur)b.classList.add('cur');
    if(i>mo){b.classList.add('lock');b.disabled=true}else b.onclick=()=>startLevel(i);
    el.appendChild(b)}}
$('pPrev').onclick=()=>{page--;cards()};$('pNext').onclick=()=>{page++;cards()};

// ---------- game ----------
let G=null; // {i,n,reg,sol,st[] 0 empty 1 X 2 auto 3 cat, hp, flash, hints}
function startLevel(i){S.cur=i;save();const L=parse(i);
  G={i,...L,cm:colorMap(L.n,L.reg,i*7919+13),st:new Array(L.n*L.n).fill(0),hp:3,flash:-1,ft:0,cats:0,hints:0,over:false};
  $('gTitle').textContent=`第${i+1}關`;lastTap=null;hud();show('game');
  if(!S.how&&i===0){ov('ovHow',true);howDraw()}}
$('gRestart').onclick=()=>startLevel(G.i);
function hud(){$('gCount').textContent=`${G.cats}/${G.n}`;
  $('gHp').innerHTML=HEART.repeat(G.hp)+HEART0.repeat(3-G.hp);
  // rule chips light up when that rule is fully satisfied
  const n=G.n;const rows=new Set(),cols=new Set(),regs=new Set();
  for(let k=0;k<n*n;k++)if(G.st[k]===3){rows.add(k/n|0);cols.add(k%n);regs.add(G.reg[k])}
  $('r1').classList.toggle('ok',regs.size===n);$('r2').classList.toggle('ok',rows.size===n&&cols.size===n);$('r3').classList.toggle('ok',G.cats===n)}
const RULE_TXT={r1:'每一個顏色區塊裡，剛好有 1 隻貓。',r2:'每一橫行、每一直列，都剛好有 1 隻貓。',r3:'貓咪旁邊的 8 格（上下左右和斜角）都不會有別的貓。'};
for(const k of['r1','r2','r3'])$(k).onclick=()=>{$('ruleTxt').textContent=RULE_TXT[k];ov('ovRule',true)};
$('ruleOk').onclick=()=>ov('ovRule',false);

function placeCat(k,byHint){const n=G.n;G.st[k]=3;G.cats++;
  const r=k/n|0,c=k%n;
  pop={k,t:performance.now()};
  hud();anim();
  if(G.cats===G.n){G.over=true;S.done=S.done.slice(0,G.i)+'1'+S.done.slice(G.i+1);save();setTimeout(win,650)}}
function tapCat(k){if(G.over)return;const n=G.n;if(G.st[k]===3)return;
  const r=k/n|0;
  if(G.sol[r]===k%n){placeCat(k)}
  else{G.hp--;G.st[k]=1;G.flash=k;G.ft=performance.now();$('board').classList.remove('shake');void $('board').offsetWidth;$('board').classList.add('shake');hud();anim();
    if(G.hp<=0){G.over=true;setTimeout(()=>ov('ovLose',true),600)}}}
$('tHint').onclick=()=>{if(!G||G.over)return;const n=G.n;
  // reveal the cat of the region with the fewest open cells
  let best=-1,bc=1e9;
  for(let r=0;r<n;r++){const k=r*n+G.sol[r];if(G.st[k]===3)continue;const g=G.reg[k];let c=0;for(let j=0;j<n*n;j++)if(G.reg[j]===g&&G.st[j]===0)c++;if(c<bc){bc=c;best=k}}
  if(best>=0){G.hints++;placeCat(best,true)}};
function win(){const extra=G.hp===3?'一顆愛心都沒少，超厲害！':`還剩 ${G.hp} 顆愛心。`;
  $('winT').textContent=`第${G.i+1}關 過關！`;$('winP').textContent=`找到全部 ${G.n} 隻貓咪！`+extra;
  $('winNext').style.display=G.i+1<TOTAL?'':'none';if(G.i+1>=TOTAL)$('winP').textContent+=' 1000 關全部完成！';
  ov('ovWin',true)}
$('winNext').onclick=()=>{ov('ovWin',false);startLevel(G.i+1)};
$('winLv').onclick=()=>{ov('ovWin',false);page=Math.floor(G.i/PER);cards();show('levels')};
$('loseRe').onclick=()=>{ov('ovLose',false);startLevel(G.i)};

// ---------- board drawing ----------
const cv=$('cv'),cx=cv.getContext('2d');let cs=0,bs=0,dpr=1,pop=null,raf=0;
function layout(){if(!G)return;const w=$('boardWrap');const avail=Math.min(w.clientWidth,w.clientHeight)-16;
  bs=Math.max(200,Math.floor(avail));dpr=Math.min(3,window.devicePixelRatio||1);
  cv.style.width=cv.style.height=bs+'px';cv.width=cv.height=Math.round(bs*dpr);cs=bs/G.n;draw()}
addEventListener('resize',layout);
function anim(){if(raf)return;const step=()=>{raf=0;draw();const t=performance.now();if((pop&&t-pop.t<400)||(G.flash>=0&&t-G.ft<600))raf=requestAnimationFrame(step)};raf=requestAnimationFrame(step)}
function draw(){if(!G||!cs)return;const n=G.n;cx.setTransform(dpr,0,0,dpr,0,0);cx.clearRect(0,0,bs,bs);
  const g=Math.max(1.5,cs*.04);const now=performance.now();
  for(let k=0;k<n*n;k++){const r=k/n|0,c=k%n,x=c*cs,y=r*cs;
    cx.fillStyle=COL[G.cm[G.reg[k]]];rr(x+g/2,y+g/2,cs-g,cs-g,cs*.12);cx.fill();
    if(G.flash===k&&now-G.ft<600){cx.fillStyle=`rgba(232,74,95,${.75*(1-(now-G.ft)/600)})`;rr(x+g/2,y+g/2,cs-g,cs-g,cs*.12);cx.fill()}
    const s=G.st[k];
    if(s===1){cx.strokeStyle=DARK[G.cm[G.reg[k]]]?'rgba(255,255,255,.9)':'rgba(70,45,38,.72)';cx.lineWidth=Math.max(2.5,cs*.09);cx.lineCap='round';const m=cs*.3;
      cx.beginPath();cx.moveTo(x+m,y+m);cx.lineTo(x+cs-m,y+cs-m);cx.moveTo(x+cs-m,y+m);cx.lineTo(x+m,y+cs-m);cx.stroke()}
    else if(s===2){cx.fillStyle='rgba(70,45,38,.35)';cx.beginPath();cx.arc(x+cs/2,y+cs/2,Math.max(2.5,cs*.07),0,7);cx.fill()}
    else if(s===3){let sc=1;if(pop&&pop.k===k){const t=Math.min(1,(now-pop.t)/400);sc=t<.6?t/.6*1.15:1.15-.15*(t-.6)/.4}
      cx.fillStyle='rgba(255,255,255,.55)';rr(x+g/2,y+g/2,cs-g,cs-g,cs*.12);cx.fill();
      const p=cs*.1,d=(cs-2*p)*sc;if(catImg.complete)cx.drawImage(catImg,x+cs/2-d/2,y+cs/2-d/2,d,d)}}
}
function rr(x,y,w,h,r){cx.beginPath();cx.moveTo(x+r,y);cx.arcTo(x+w,y,x+w,y+h,r);cx.arcTo(x+w,y+h,x,y+h,r);cx.arcTo(x,y+h,x,y,r);cx.arcTo(x,y,x+w,y,r);cx.closePath()}

// ---------- input ----------
let drag=null;
function cellAt(e){const b=cv.getBoundingClientRect();const c=Math.floor((e.clientX-b.left)/cs),r=Math.floor((e.clientY-b.top)/cs);
  if(r<0||c<0||r>=G.n||c>=G.n)return -1;return r*G.n+c}
let lastTap=null; // single tap = toggle X, double tap = cat
cv.addEventListener('pointerdown',e=>{if(!G||G.over)return;const k=cellAt(e);if(k<0)return;e.preventDefault();
  const now=performance.now();
  if(lastTap&&lastTap.k===k&&now-lastTap.t<400){G.st[k]=lastTap.prev;lastTap=null;drag=null;tapCat(k);draw();return}
  if(G.st[k]===3){lastTap=null;return}
  lastTap={k,t:now,prev:G.st[k]};
  const to=G.st[k]===1?0:1;drag={to,last:k};G.st[k]=to;cv.setPointerCapture(e.pointerId);draw()});
cv.addEventListener('pointermove',e=>{if(!drag)return;const k=cellAt(e);if(k<0||k===drag.last)return;drag.last=k;
  lastTap=null;if(G.st[k]!==3){G.st[k]=drag.to;draw()}});
const end=()=>{drag=null};cv.addEventListener('pointerup',end);cv.addEventListener('pointercancel',end);

// ---------- how-to mini boards ----------
function howDraw(){const ex=[
  {id:'how1',reg:[0,0,1,0,1,1,2,2,1],cats:[1],hl:k=>[0,0,1,0,1,1,2,2,1][k]===0},
  {id:'how2',reg:[0,0,0,0,0,0,0,0,0],cats:[4],hl:k=>(k/3|0)===1||k%3===1},
  {id:'how3',reg:[0,0,0,0,0,0,0,0,0],cats:[4],hl:k=>k!==4}];
  for(const e of ex){const c=$(e.id),x=c.getContext('2d'),s=32;x.clearRect(0,0,96,96);
    for(let k=0;k<9;k++){const r=k/3|0,cc=k%3;x.fillStyle=e.id==='how1'?COL[e.reg[k]]:'#F6CF5E';x.fillRect(cc*s+1,r*s+1,s-2,s-2);
      if(e.cats.includes(k)){if(catImg.complete)x.drawImage(catImg,cc*s+3,r*s+3,s-6,s-6)}
      else if(e.hl(k)&&e.id!=='how1'){x.strokeStyle='rgba(70,45,38,.7)';x.lineWidth=3.5;x.lineCap='round';x.beginPath();x.moveTo(cc*s+10,r*s+10);x.lineTo(cc*s+s-10,r*s+s-10);x.moveTo(cc*s+s-10,r*s+10);x.lineTo(cc*s+10,r*s+s-10);x.stroke()}}
  }}
// iOS Safari ignores user-scalable=no: block pinch and double-tap zoom ourselves
for(const ev of['gesturestart','gesturechange','gestureend'])document.addEventListener(ev,e=>e.preventDefault(),{passive:false});
document.addEventListener('touchmove',e=>{if(e.touches.length>1)e.preventDefault()},{passive:false});
let lastTouchEnd=0;document.addEventListener('touchend',e=>{const t=Date.now();if(t-lastTouchEnd<350&&!e.target.closest('#cv'))e.preventDefault();lastTouchEnd=t},{passive:false});
homeUpd();
window.__cats={get G(){return G},S,startLevel,tapCat,parse,TOTAL};
})();
