/* 齒輪擂台 語言切換（繁中 / English）
 * 遊戲本體的字都還是用中文寫；英文模式時，這支檔案在畫面上把中文換成英文：
 *  - 網頁上的文字（MutationObserver 看到新文字就換）、title / aria-label / placeholder
 *  - canvas 的 fillText / strokeText / measureText
 * 查表順序：整句 → 數字換成 # → 名字（關卡、外觀、寵物、規則…）換成 @ → 全部都是名字就直接接起來。
 * 字典在 lang_en.js（EN = 句子，EN_ENT = 名字）。
 * 只影響顯示，不影響對戰模擬、存檔、機器人代碼和連線。 */
(function(){
const LK='gearbot_lang';
let lang=null;try{lang=localStorage.getItem(LK)}catch(e){}
if(lang!=='en'&&lang!=='zh'){
  const ls=(navigator.languages&&navigator.languages.length?navigator.languages:[navigator.language||'']).map(x=>String(x).toLowerCase());
  lang=ls.some(x=>x.startsWith('zh'))?'zh':'en';
}
const q=new URLSearchParams(location.search).get('lang');if(q==='en'||q==='zh')lang=q;
if(lang==='en')document.documentElement.classList.add('en');
const CJK=/[\u3400-\u9fff\u3001-\u303f\uff00-\uffef]/;
const miss=new Map();
const cache=new Map();
let entRe=null,ent=null;
function buildEnt(){
  ent=new Map(Object.entries(window.EN_ENT||{}));
  try{/* 機器人名字＝NAME_A＋NAME_B（遊戲本體的字庫） */
    const A=window.EN_NAME_A||{},B=window.EN_NAME_B||{};
    for(const a of Object.keys(A))for(const b of Object.keys(B))if(!ent.has(a+b))ent.set(a+b,A[a]+' '+B[b]);
  }catch(e){}
  const ks=[...ent.keys()].filter(k=>k.length>=2||ent.get(k)).sort((a,b)=>b.length-a.length);
  entRe=new RegExp(ks.map(k=>k.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')).join('|'),'g');
}
const NUM=/[+-]?\d+(?:\.\d+)?/g;
function fill(tpl,nums,ents){
  let ni=0,ei=0;
  return tpl.replace(/([#@])(\d?)/g,(m,t,i)=>{
    if(t==='#'){const v=i?nums[+i-1]:nums[ni++];return v===undefined?m:v}
    const v=i?ents[+i-1]:ents[ei++];return v===undefined?m:v});
}
function tr1(t){
  const EN=window.EN||{};
  if(EN[t]!==undefined)return EN[t];
  const nums=t.match(NUM)||[];
  if(nums.length){const k=t.replace(NUM,'#');if(EN[k]!==undefined)return fill(EN[k],nums,[])}
  if(!entRe)buildEnt();
  const ents=[];const k2=t.replace(entRe,m=>{ents.push(ent.get(m));return '\u0001'});
  if(ents.length){
    const nums2=k2.match(NUM)||[];
    const key=k2.replace(NUM,'#').replace(/\u0001/g,'@');
    if(EN[key]!==undefined)return fill(EN[key],nums2,ents);
    const q=quoted(t);if(q!==null)return q;
    if(!CJK.test(k2)){/* 全部是名字（中間只有符號、數字、空白） */
      let i=0;return k2.replace(/\u0001+/g,m=>m.split('').map(()=>ents[i++]).join(' ')).replace(/・/g,' · ');
    }
    if(!miss.has(key))miss.set(key,t);
    return null;
  }
  const q=quoted(t);if(q!==null)return q;
  const key=nums.length?t.replace(NUM,'#'):t;
  if(!miss.has(key))miss.set(key,t);
  return null;
}
/* 「…」裡面整段先翻（例如機器人名字、「如果 … 就 …」規則），句子查表時當成 @ */
function quoted(t){
  if(t.indexOf('「')<0)return null;
  const EN=window.EN||{};const vals=[];let qn=0;
  const k=t.replace(new RegExp('「([^「」]*)」|'+entRe.source,'g'),(m,x)=>{
    if(x!==undefined){const v=x.startsWith('如果 ')?ruleTr(x):T(x);if(CJK.test(v))return m;qn++;vals.push(v);return '「\u0001」'}
    vals.push(ent.get(m));return '\u0001'});
  if(!qn)return null;
  const nums=k.match(NUM)||[];const key=k.replace(NUM,'#').replace(/\u0001/g,'@');
  if(EN[key]!==undefined)return fill(EN[key],nums,vals);
  if(!miss.has(key))miss.set(key,t);
  return null;
}
/* 「如果 A 而且 不是B 就 C 然後 D 持續 2 秒」 */
function ruleTr(x){
  const m=x.match(/^如果 (.*) 就 (.*)$/);if(!m)return x;
  const cs=m[1].split(' 而且 ').map(c=>c.startsWith('不是')?'NOT '+T(c.slice(2)):T(c));
  const a=m[2].match(/^(.*?)(?: 然後 (.*?))?(?: 持續 (\d+) 秒)?$/);
  return 'If '+cs.join(' and ')+' then '+T(a[1])+(a[2]?' then '+T(a[2]):'')+(a[3]?' for '+a[3]+' s':'');
}
function T(s){
  if(lang!=='en'||typeof s!=='string'||!CJK.test(s))return s;
  let r=cache.get(s);if(r!==undefined)return r;
  const m=s.match(/^(\s*)([\s\S]*?)(\s*)$/);
  let out=tr1(m[2]);
  if(out===null){/* 多行或「・」分段：一段一段翻 */
    const parts=m[2].split(/(\n|　|・| · )/);
    if(parts.length>1){const ps=parts.map(p=>(!CJK.test(p)||/^(\n|　|・| · )$/.test(p))?(p==='・'?' · ':p):tr1(p.trim())===null?null:(p.match(/^\s*/)[0]+tr1(p.trim())+p.match(/\s*$/)[0]));
      if(ps.every(p=>p!==null))out=ps.join('')}
  }
  r=out===null?s:m[1]+out+m[3];
  cache.set(s,r);return r;
}
/* ---- 網頁文字 ---- */
const ATTRS=['title','aria-label','placeholder'];
function doNode(n){
  if(n.nodeType===3){const v=n.nodeValue;if(v&&CJK.test(v)){const t=T(v);if(t!==v)n.nodeValue=t}return}
  if(n.nodeType!==1)return;
  if(n.tagName==='SCRIPT'||n.tagName==='STYLE')return;
  for(const a of ATTRS)if(n.hasAttribute(a)){const v=n.getAttribute(a);if(CJK.test(v)){const t=T(v);if(t!==v)n.setAttribute(a,t)}}
  if((n.tagName==='INPUT'||n.tagName==='BUTTON')&&n.value&&CJK.test(n.value)&&n.type!=='text'){n.value=T(n.value)}
  for(let c=n.firstChild;c;c=c.nextSibling)doNode(c);
}
function start(){
  if(lang!=='en')return;
  document.documentElement.lang='en';
  document.title=T(document.title);
  doNode(document.body);
  new MutationObserver(ms=>{for(const m of ms){
    if(m.type==='characterData')doNode(m.target);
    else if(m.type==='attributes')doNode(m.target);
    else m.addedNodes.forEach(doNode);
  }}).observe(document.body,{subtree:true,childList:true,characterData:true,attributes:true,attributeFilter:ATTRS});
}
/* ---- canvas ---- */
if(lang==='en'){
  const P=CanvasRenderingContext2D.prototype;
  for(const f of ['fillText','strokeText','measureText']){const o=P[f];P[f]=function(t,...a){return o.call(this,typeof t==='string'?T(t):t,...a)}}
}
window.I18N={get lang(){return lang},T,miss,
  set(l){try{localStorage.setItem(LK,l)}catch(e){}location.reload()},
  start};
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();
