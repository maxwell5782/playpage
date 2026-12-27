'use strict';
// 海上漂漂家 — 點陣風海上木筏求生建造
const $ = id => document.getElementById(id);
const rnd = (a, b) => a + Math.random() * (b - a);
const rint = (a, b) => Math.floor(rnd(a, b + 1));
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
const pick = a => a[Math.floor(Math.random() * a.length)];
const T = 16, GW = 9, GH = 11, REACH = 64;
const key = (i, j) => i + ',' + j;
const FH = 13; // 二樓有多高（像素）
const is2 = k => k.endsWith(',u'); // 二樓的格子 key 是 "i,j,u"
const sfx = k => is2(k) ? ',u' : '';
const k2 = (i, j) => i + ',' + j + ',u';
const gnd = k => is2(k) ? k.slice(0, -2) : k;
const unkey = k => k.split(',').map(Number);

// ================= 調色盤與點陣圖工具 =================
const PAL = {
  k: '#2b1d14', w: '#e6b27a', W: '#c0844e', d: '#8a5530', D: '#5e3820',
  b: '#3b7dd8', B: '#86c8ff', n: '#22549e', g: '#5cbf4a', G: '#2f8a3a', l: '#a8e070',
  r: '#e2493a', R: '#a32c2a', o: '#f39030', y: '#ffd23f', Y: '#fff3a8',
  c: '#efe3c6', C: '#c9b68e', m: '#a9b5c1', M: '#6c7885', s: '#e9f0f5',
  p: '#ff9fb4', x: '#ffffff', z: '#8d8d8d', Z: '#5d5d5d', h: '#7a4a28', H: '#4e2e18', e: '#1e1a1a', t: '#3cc4b4', u: '#8e5bd6',
};
function mkc(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
function spr(rows, pal = PAL) {
  const h = rows.length, w = Math.max(...rows.map(r => r.length));
  const c = mkc(w, h), g = c.getContext('2d');
  rows.forEach((row, y) => { for (let x = 0; x < row.length; x++) { const ch = row[x]; if (ch !== '.' && pal[ch]) { g.fillStyle = pal[ch]; g.fillRect(x, y, 1, 1); } } });
  return c;
}
function paint(w, h, fn) {
  const c = mkc(w, h), g = c.getContext('2d');
  const r = (x, y, ww, hh, col) => { if (col === null) g.clearRect(x, y, ww, hh); else { g.fillStyle = col; g.fillRect(x, y, ww, hh); } };
  fn(r, g); return c;
}
function outline(src, col = '#2b1d14') {
  const w = src.width + 2, h = src.height + 2, c = mkc(w, h), g = c.getContext('2d');
  g.drawImage(src, 1, 1);
  const d = g.getImageData(0, 0, w, h), a = d.data, o = new Uint8ClampedArray(a);
  const cr = parseInt(col.slice(1, 3), 16), cg = parseInt(col.slice(3, 5), 16), cb = parseInt(col.slice(5, 7), 16);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = (y * w + x) * 4; if (a[i + 3] >= 128) continue;
    const on = (xx, yy) => xx >= 0 && yy >= 0 && xx < w && yy < h && a[(yy * w + xx) * 4 + 3] >= 128;
    if (on(x - 1, y) || on(x + 1, y) || on(x, y - 1) || on(x, y + 1)) { o[i] = cr; o[i + 1] = cg; o[i + 2] = cb; o[i + 3] = 255; }
  }
  g.putImageData(new ImageData(o, w, h), 0, 0); return c;
}
function shade(hex, f) {
  const n = parseInt(hex.slice(1), 16); let r = n >> 16, g = (n >> 8) & 255, b = n & 255;
  r = clamp(Math.round(r * f), 0, 255); g = clamp(Math.round(g * f), 0, 255); b = clamp(Math.round(b * f), 0, 255);
  return '#' + ((1 << 24) | (r << 16) | (g << 8) | b).toString(16).slice(1);
}

// ================= 物品 =================
const ITEMS = {
  wood: { name: '木頭', map: ['...WWWWWWWW', '..WwwwwwwwW', '.WwwdwwwwdW', 'WWWWWWWWWWd', 'wwwwwwwwwd.', 'wdwwwwwdwd.', 'WWWWWWWWd..', 'dddddddd...'] },
  plastic: { name: '塑膠', map: ['..nn..', '..BB..', '.BBBB.', 'BxBBBB', 'BxBBBb', 'Bxrrrb', 'Bxrrrb', 'BxBBBb', 'BBBBbb', '.bbbb.'] },
  leaf: { name: '葉子', map: ['.........gG', '.......glG.', '..g.g.glG..', '.ggggglG...', 'glllllGg...', '.gGGGGg.g..', '..ggggggg..', '....g.g....'] },
  cloth: { name: '布', map: ['rrrrrrrrrr', 'cccccccccc', 'cccccccccc', 'CCCCCCCCCC', 'rrrrrrrrrr', 'cccccccccc', 'CCCCCCCCCC'] },
  metal: { name: '鐵片', map: ['..sss....', '.smmmms..', 'smmMmmmms', 'smmmmMMmm', 'smmmmmmmM', '.MmmmmmM.', '..MMMMM..'] },
  coco: { name: '椰子', map: ['..hhhh..', '.hHhhhh.', 'hhhhhhhh', 'hhHhhHhh', 'hhhhhhhH', 'hhhhhhHH', '.hhhhHH.', '..HHHH..'] },
  fish: { name: '生魚', map: ['...BBBB....', '.BBBBBBB.BB', 'BeBBBBBBBB.', 'BxxxxxxxBB.', '.xxxxxxx.BB'] },
  cfish: { name: '烤魚', map: ['...oooo....', '.ooodoodo.o', 'oeoodoodoo.', 'oyyyyyyyoo.', '.yyyyyyy.oo'] },
  veg: { name: '蔬菜', map: ['...Gg...', '.rrGGrr.', 'rrxrrrrr', 'rxrrrrrr', 'rrrrrrrR', 'rrrrrrRR', '.RRRRRR.'] },
  water: { name: '清水', map: ['...B...', '..BBB..', '.BBBBB.', 'BxBBBBb', 'BxBBBBb', 'BBBBBbb', '.BBbbb.', '..bbb..'] },
};
const MATS = ['wood', 'plastic', 'leaf', 'cloth', 'metal'];
const FOODS = { cfish: 30, veg: 22, coco: 14 };
const ALLRES = ['wood', 'plastic', 'leaf', 'cloth', 'metal', 'coco', 'fish', 'cfish', 'veg', 'water'];
const ISPR = {};
for (const k in ITEMS) ISPR[k] = outline(spr(ITEMS[k].map));
const ICONS = {
  hook: ['...C...', '...c...', '...c...', '..MmM..', 'm..m..m', 'm..m..m', '.m.m.m.', '..mmm..', '...M...'],
  rod: ['......d', '.....d.', '....d.B', '...d..B', '..d...B', '.d....r', 'd......'],
  fire: ['...r...', '..ror..', '.roor..', '.royor.', 'royyor.', 'royyyor', '.rooor.'],
  sprout: ['..g.g..', '.glGlg.', '..gGg..', '...G...', '.hhhhh.', 'hhhhhhh', '.hhhhh.'],
  hammer: ['.MMMM..', 'MmmmM..', '.MMMM..', '...d...', '...d...', '...d...', '...d...'],
  drop: ['..B..', '.BBB.', 'BBBBB', 'BxBBb', 'BBBbb', '.bbb.'],
  heart: ['.r.r.', 'rrrrr', 'rrrrr', '.rrr.', '..r..'],
  sad: ['.yyyyy.', 'yyyyyyy', 'yeyyyey', 'yyyyyyy', 'yyeeeyy', 'yeyyyey', '.yyyyy.'],
  excl: ['rr', 'rr', 'rr', 'rr', '..', 'rr'],
  ring: ['.rxr.', 'r...r', 'x...x', 'r...r', '.rxr.'],
  eye: ['.eee.', 'exxxe', 'exeex', 'exxxe', '.eee.'],
  zz: ['bbbb...', '..b....', '.b.....', 'bbbb...', '....bbb', '.....b.', '....bbb'],
  star: ['...y...', '..yyy..', 'yyyyyyy', '.yyyyy.', '.yy.yy.', 'y.....y'],
  bed: ['.......', 'x......', 'xccccc.', 'WrrrrrW', 'W.....W'],
  person: ['.hhh.', 'hffff', '.fff.', '.ttt.', 'ttttt', '.t.t.'],
  lock: ['.mmm.', 'm...m', 'm...m', 'yyyyy', 'yyhyy', 'yyhyy', 'yyyyy'],
  bag: ['d.....d', 'dcdcdcd', 'd.c.c.d', 'dcdcdcd', 'd.c.c.d', '.ddddd.'],
  xmark: ['r...r', '.r.r.', '..r..', '.r.r.', 'r...r'],
};
const ICSPR = {};
for (const k in ICONS) ICSPR[k] = spr(ICONS[k]);
ICSPR.excl = outline(ICSPR.excl, '#ffffff');

// ================= 人物 =================
const SKIN = ['#ffd6b0', '#f2c08e', '#d99a6c', '#b8784e'];
const PLAYER_LOOK = { id: 'p', skin: '#ffd6b0', hair: '#4e2e18', style: 'straw', shirt: '#f4f4f4', pants: '#3b6fc4', vest: true };
const MATES = [
  { name: '阿凱', fav: 'hook', look: { skin: '#e8b080', hair: '#1e1a1a', style: 'spiky', shirt: '#4aa84a', pants: '#7a5232' }, line: '撈東西最快！' },
  { name: '小珊', fav: 'farm', look: { skin: '#ffd6b0', hair: '#5a3018', style: 'long', shirt: '#ff7fa6', pants: '#ff7fa6', skirt: true }, line: '菜園交給我。' },
  { name: '陳伯', fav: 'fish', look: { skin: '#f2c08e', hair: '#d8d8d8', style: 'old', shirt: '#3b7dd8', pants: '#6a6a6a' }, line: '我釣了五十年的魚啦。' },
  { name: '米米', fav: 'cook', look: { skin: '#ffd6b0', hair: '#f08a2a', style: 'pony', shirt: '#ffd23f', pants: '#2aa89a' }, line: '我烤的魚最香！' },
  { name: '大熊', fav: 'hook', look: { skin: '#c88a5a', hair: '#2a2a2a', style: 'cap', cap: '#e2493a', shirt: '#8d8d8d', pants: '#3b4a6a' }, line: '力氣大，勾得遠。' },
  { name: '小雲', fav: 'farm', look: { skin: '#ffe0c0', hair: '#1e1a1a', style: 'bun', shirt: '#9a6ae0', pants: '#4a3a7a' }, line: '植物長得好開心。' },
  { name: '阿洛', fav: 'fish', look: { skin: '#f2c08e', hair: '#f2d060', style: 'short', shirt: '#e2493a', pants: '#2a3a5a' }, line: '我會看哪裡有魚。' },
  { name: '波波', fav: 'cook', look: { skin: '#b8784e', hair: '#3a2012', style: 'band', band: '#3cc4b4', shirt: '#f39030', pants: '#5a4a30' }, line: '肚子餓了找我！' },
];
MATES.forEach((m, i) => m.look.id = 'm' + i);
const JOBS = {
  hook: { name: '撈東西', icon: 'hook' },
  fish: { name: '釣魚', icon: 'rod' },
  farm: { name: '種菜', icon: 'sprout' },
  cook: { name: '煮飯', icon: 'fire' },
};

// 畫一個 14x22 的 Q 版人：dir 0 下 1 上 2 右；pose idle walk throw work fish cheer swim sit
function charCanvas(L, dir, fr, pose) {
  return paint(14, 22, (r, g) => {
    const sk = L.skin, sk2 = shade(sk, .86), hr = L.hair, hr2 = shade(hr, 1.25), sh = L.shirt, sh2 = shade(sh, .8), pa = L.pants, shoe = '#4a3020';
    const swim = pose === 'swim';
    // 腿
    if (!swim) {
      let lu = 0, ru = 0;
      if (pose === 'walk') { if (fr === 1) lu = 1; if (fr === 3) ru = 1; }
      if (pose === 'sit') { r(4, 17, 6, 2, pa); r(4, 19, 2, 1, shoe); r(8, 19, 2, 1, shoe); }
      else if (dir !== 2) {
        r(4, 17, 6, 1, L.skirt ? sh2 : pa);
        if (L.skirt) r(3, 17, 8, 1, sh2);
        const leg = L.skirt ? sk : pa;
        r(4, 18, 2, 2 - lu, L.skirt ? sk : sk); r(8, 18, 2, 2 - ru, sk);
        if (!L.skirt) { r(4, 18, 2, 1 - lu * 0, leg); r(8, 18, 2, 1, leg); }
        r(4, 20 - lu, 2, 1, shoe); r(8, 20 - ru, 2, 1, shoe);
      } else {
        r(5, 17, 4, 1, L.skirt ? sh2 : pa);
        if (L.skirt) r(4, 17, 6, 1, sh2);
        if (pose === 'walk' && (fr === 1 || fr === 3)) {
          r(8, 18, 2, 2, sk); r(4, 18, 2, 2, sk);
          if (!L.skirt) { r(8, 18, 2, 1, pa); r(4, 18, 2, 1, pa); }
          r(8, 20, 3, 1, shoe); r(3, 20, 2, 1, shoe);
        } else {
          r(6, 18, 3, 2, sk); if (!L.skirt) r(6, 18, 3, 1, pa); r(6, 20, 4, 1, shoe);
        }
      }
    }
    // 身體
    const bx = dir === 2 ? 5 : 4, bw = dir === 2 ? 4 : 6;
    r(bx, 12, bw, 5, sh); r(bx + bw - 1, 12, 1, 5, sh2); r(bx, 16, bw, 1, sh2);
    if (L.skirt) { r(bx - 1, 15, bw + 2, 2, sh); r(bx - 1, 16, bw + 2, 1, sh2); }
    if (L.vest) {
      const vc = '#f7782a', vc2 = '#c8561a';
      if (dir === 0) { r(4, 12, 2, 5, vc); r(8, 12, 2, 5, vc); r(9, 12, 1, 5, vc2); r(4, 14, 6, 1, '#ffd23f'); r(6, 14, 2, 1, '#ffd23f'); }
      else if (dir === 1) { r(4, 12, 6, 5, vc); r(9, 12, 1, 5, vc2); r(4, 14, 6, 1, '#ffd23f'); }
      else { r(5, 12, 3, 5, vc); r(5, 14, 3, 1, '#ffd23f'); }
    }
    // 手臂
    const arm = (x, y, len, up) => { r(x, y, 1, 2, sh); r(x, y + 2, 1, len - 2, sk); };
    if (swim) {
      if (fr % 2 === 0) { r(10, 8, 1, 3, sk); r(10, 11, 1, 2, sh); } else { r(11, 7, 1, 3, sk); r(10, 10, 1, 2, sk); r(10, 12, 1, 1, sh); }
      r(3, 12, 1, 3, sk);
    } else if (dir === 2) {
      if (pose === 'throw') { r(8, 8, 1, 2, sk); r(8, 10, 1, 2, sh); r(9, 7, 1, 2, sk); }
      else if (pose === 'work' || pose === 'fish') { r(7, 12, 3, 1, sh); r(10, 12, 2, 1, sk); r(10, 13, 2, 1, sk); }
      else if (pose === 'cheer') { r(7, 8, 1, 4, sk); r(7, 11, 1, 1, sh); }
      else { const s = pose === 'walk' ? (fr === 1 ? 1 : fr === 3 ? -1 : 0) : 0; r(7 + s, 12, 1, 2, sh); r(7 + s, 14, 1, 2, sk); }
    } else {
      if (pose === 'throw') { arm(3, 12, 4); r(10, 8, 1, 2, sk); r(10, 10, 1, 2, sh); }
      else if (pose === 'cheer') { r(3, 8, 1, 3, sk); r(3, 11, 1, 1, sh); r(10, 8, 1, 3, sk); r(10, 11, 1, 1, sh); }
      else if ((pose === 'work' || pose === 'fish') && dir === 0) { r(3, 12, 1, 2, sh); r(10, 12, 1, 2, sh); r(4, 14, 1, 1, sk); r(9, 14, 1, 1, sk); r(3, 14, 1, 1, sk); r(10, 14, 1, 1, sk); }
      else { const s = pose === 'walk' ? (fr === 1 ? 1 : fr === 3 ? -1 : 0) : 0; arm(3, 12 + Math.max(0, s), 4); arm(10, 12 + Math.max(0, -s), 4); }
    }
    // 頭
    r(2, 3, 10, 9, sk); r(2, 3, 1, 1, null); r(11, 3, 1, 1, null); r(2, 11, 1, 1, null); r(11, 11, 1, 1, null);
    r(3, 11, 8, 1, sk2);
    const st = L.style;
    if (dir === 0) {
      // 臉
      const eye = '#2a1a12';
      if (pose === 'sad') { r(4, 7, 2, 1, eye); r(8, 7, 2, 1, eye); } else { r(5, 7, 1, 2, eye); r(8, 7, 1, 2, eye); r(5, 7, 1, 1, '#4a3a6a'); r(8, 7, 1, 1, '#4a3a6a'); }
      r(4, 9, 1, 1, '#ff9aa0'); r(9, 9, 1, 1, '#ff9aa0');
      if (pose === 'cheer') { r(6, 9, 2, 2, '#a83a3a'); } else if (pose === 'sad') { r(6, 10, 2, 1, '#a0505a'); } else r(6, 10, 2, 1, '#c0605a');
      // 頭髮
      if (st === 'old') { r(2, 5, 1, 4, hr); r(11, 5, 1, 4, hr); r(3, 4, 2, 1, hr); r(9, 4, 2, 1, hr); r(3, 10, 8, 2, hr); r(6, 10, 2, 1, '#c0605a'); r(4, 6, 2, 1, hr); r(8, 6, 2, 1, hr); }
      else if (st === 'straw') {
        r(2, 6, 1, 3, hr); r(11, 6, 1, 3, hr); r(3, 6, 2, 1, hr); r(9, 6, 2, 1, hr);
        r(3, 1, 8, 4, '#f2cf6a'); r(4, 0, 6, 1, '#f2cf6a'); r(3, 4, 8, 1, '#e2493a'); r(0, 5, 14, 1, '#f2cf6a'); r(0, 5, 1, 1, '#d8a84a'); r(13, 5, 1, 1, '#d8a84a'); r(4, 1, 2, 1, '#fff0a8');
      } else if (st === 'cap') {
        r(2, 2, 10, 4, L.cap); r(4, 2, 3, 1, shade(L.cap, 1.25)); r(1, 6, 12, 1, shade(L.cap, .75)); r(2, 7, 1, 2, hr); r(11, 7, 1, 2, hr);
      } else {
        r(2, 3, 10, 3, hr); r(3, 2, 8, 1, hr); r(4, 3, 3, 1, hr2);
        r(2, 6, 1, 3, hr); r(11, 6, 1, 3, hr); r(3, 6, 2, 1, hr); r(9, 6, 2, 1, hr); r(6, 6, 1, 1, hr);
        if (st === 'spiky') { r(3, 1, 1, 1, hr); r(5, 0, 1, 2, hr); r(8, 0, 1, 2, hr); r(10, 1, 1, 1, hr); r(2, 2, 1, 1, hr); r(11, 2, 1, 1, hr); }
        if (st === 'long') { r(1, 5, 2, 10, hr); r(11, 5, 2, 10, hr); r(1, 5, 1, 9, shade(hr, .8)); }
        if (st === 'pony') { r(12, 4, 2, 2, hr); r(12, 6, 2, 4, hr); r(13, 10, 1, 1, hr); r(12, 4, 1, 1, '#ff5a7a'); }
        if (st === 'bun') { r(5, 0, 4, 2, hr); r(4, 1, 6, 1, hr); r(6, 0, 1, 1, hr2); }
        if (st === 'band') { r(2, 4, 10, 1, L.band); }
      }
    } else if (dir === 1) {
      if (st === 'straw') { r(2, 5, 10, 6, hr); r(3, 1, 8, 4, '#f2cf6a'); r(4, 0, 6, 1, '#f2cf6a'); r(3, 4, 8, 1, '#e2493a'); r(0, 5, 14, 1, '#f2cf6a'); }
      else if (st === 'cap') { r(2, 2, 10, 5, L.cap); r(2, 7, 10, 4, hr); r(5, 6, 4, 1, shade(L.cap, .75)); }
      else if (st === 'old') { r(2, 6, 10, 5, hr); r(3, 4, 8, 2, sk2); }
      else {
        r(2, 3, 10, 8, hr); r(3, 2, 8, 1, hr); r(4, 3, 4, 1, hr2);
        if (st === 'spiky') { r(3, 1, 1, 1, hr); r(5, 0, 1, 2, hr); r(8, 0, 1, 2, hr); r(10, 1, 1, 1, hr); }
        if (st === 'long') { r(1, 5, 12, 10, hr); r(2, 13, 10, 2, shade(hr, .8)); }
        if (st === 'pony') { r(6, 10, 2, 5, hr); r(6, 10, 2, 1, '#ff5a7a'); }
        if (st === 'bun') { r(5, 0, 4, 2, hr); r(4, 1, 6, 1, hr); }
        if (st === 'band') { r(2, 4, 10, 1, L.band); r(1, 4, 1, 3, L.band); }
      }
    } else {
      const eye = '#2a1a12';
      if (pose === 'sad') r(9, 7, 2, 1, eye); else { r(9, 7, 1, 2, eye); r(9, 7, 1, 1, '#4a3a6a'); }
      r(10, 9, 1, 1, '#ff9aa0'); r(11, 10, 1, 1, '#c0605a'); r(12, 7, 1, 2, sk);
      if (st === 'straw') { r(2, 5, 5, 5, hr); r(3, 1, 8, 4, '#f2cf6a'); r(4, 0, 6, 1, '#f2cf6a'); r(3, 4, 8, 1, '#e2493a'); r(0, 5, 14, 1, '#f2cf6a'); r(8, 1, 2, 1, '#fff0a8'); }
      else if (st === 'cap') { r(2, 2, 10, 4, L.cap); r(8, 6, 6, 1, shade(L.cap, .75)); r(2, 6, 5, 4, hr); }
      else if (st === 'old') { r(2, 5, 4, 5, hr); r(9, 10, 3, 2, hr); r(11, 10, 1, 1, '#c0605a'); r(8, 6, 3, 1, hr); }
      else {
        r(2, 3, 10, 3, hr); r(3, 2, 8, 1, hr); r(2, 6, 5, 4, hr); r(9, 6, 2, 1, hr); r(6, 3, 3, 1, hr2);
        if (st === 'spiky') { r(4, 1, 1, 1, hr); r(6, 0, 1, 2, hr); r(9, 0, 1, 2, hr); r(11, 1, 1, 2, hr); r(1, 3, 1, 2, hr); }
        if (st === 'long') { r(1, 5, 5, 10, hr); }
        if (st === 'pony') { r(0, 4, 2, 2, hr); r(0, 6, 2, 5, hr); r(1, 4, 1, 1, '#ff5a7a'); }
        if (st === 'bun') { r(3, 0, 4, 3, hr); }
        if (st === 'band') { r(2, 4, 10, 1, L.band); r(1, 4, 1, 3, L.band); }
      }
    }
  });
}
const CCACHE = {};
function charSpr(L, dir, fr, pose) {
  const k = L.id + dir + fr + pose;
  return CCACHE[k] || (CCACHE[k] = outline(charCanvas(L, dir, fr, pose)));
}

// ================= 建築 =================
const BLD = {
  catcher: { name: '集水器', cost: { wood: 4, plastic: 4 }, lv: 1, desc: '接雨水變成清水，滿了點一下就能收', icon: 'catcher' },
  grill: { name: '烤架', cost: { wood: 4, plastic: 2, leaf: 2 }, lv: 1, desc: '把生魚烤成烤魚', icon: 'grill' },
  bed: { name: '床', cost: { wood: 4, leaf: 4, cloth: 2 }, lv: 2, desc: '一張床可以收留一位落海的人', icon: 'bed' },
  net: { name: '撈網', cost: { wood: 3, plastic: 3, cloth: 1 }, lv: 2, desc: '放在木筏邊邊，會自動攔下漂過的東西', edge: true, icon: 'net' },
  fishspot: { name: '釣魚台', cost: { wood: 5, plastic: 2 }, lv: 3, desc: '放在邊邊，站上去就能釣魚', edge: true, walk: true, icon: 'fishspot' },
  flower: { name: '小花盆', cost: { wood: 1, leaf: 2 }, lv: 3, desc: '裝飾，讓木筏更像家', icon: 'flower' },
  planter: { name: '菜園', cost: { wood: 4, leaf: 3, plastic: 1 }, lv: 4, desc: '澆水就會長出蔬菜', icon: 'planter' },
  chest: { name: '儲物箱', cost: { wood: 8, metal: 1 }, lv: 5, desc: '每樣東西可以多放 30 個', icon: 'chest' },
  lantern: { name: '燈籠', cost: { wood: 2, cloth: 1, metal: 1 }, lv: 5, desc: '裝飾，暴風雨的時候會亮', icon: 'lantern' },
  lookout: { name: '瞭望台', cost: { wood: 10, metal: 3, cloth: 2 }, lv: 6, desc: '看得更遠：漂來的東西更多，也更常遇到落海的人', one: true, icon: 'lookout' },
  sail: { name: '船帆', cost: { wood: 8, cloth: 6 }, lv: 7, desc: '木筏漂得更快，漂流物更多', one: true, icon: 'sail' },
  windmill: { name: '風車', cost: { wood: 8, metal: 4, cloth: 2 }, lv: 8, desc: '旁邊 8 格的集水器、菜園、烤架變快一半', icon: 'windmill' },
  stairs: { name: '樓梯', cost: { wood: 12, metal: 2 }, lv: 6, desc: '往上蓋二樓！樓梯前面（上面那格）會變成二樓的第一塊地板', walk: true, fl: 'g', one: true, icon: 'stairs' },
  room: { name: '小屋', cost: { wood: 10, metal: 3, cloth: 3 }, lv: 6, desc: '可以住兩位夥伴，夥伴累了會進去睡一下', fl: '2', icon: 'room' },
  awning: { name: '涼棚', cost: { wood: 6, cloth: 4, leaf: 4 }, lv: 7, desc: '夥伴休息喝水、聊天的地方', fl: '2', walk: true, icon: 'awning' },
  tank: { name: '大水塔', cost: { wood: 6, plastic: 8, metal: 3 }, lv: 8, desc: '在高處接雨水，裝得比集水器多一倍、也接得快', fl: '2', icon: 'tank' },
};
BLD.net.fl = 'g'; BLD.fishspot.fl = 'g';
const isCatch = t => t === 'catcher' || t === 'tank';
const capW = t => t === 'tank' ? 10 : 5;
const BORDER = ['catcher', 'grill', 'bed', 'net', 'fishspot', 'flower', 'planter', 'chest', 'lantern', 'stairs', 'room', 'lookout', 'awning', 'sail', 'tank', 'windmill'];
const BSPR = {};
BSPR.catcher = outline(paint(16, 26, r => {
  r(1, 3, 1, 14, '#8a5530'); r(14, 3, 1, 14, '#8a5530');
  r(1, 3, 14, 1, '#efe3c6'); r(2, 4, 12, 1, '#efe3c6'); r(3, 5, 10, 1, '#c9b68e'); r(4, 6, 8, 1, '#c9b68e'); r(6, 7, 4, 1, '#a9b5c1');
  r(7, 8, 2, 2, '#6c7885');
  r(3, 10, 10, 16, '#3b7dd8'); r(3, 10, 10, 2, '#22549e'); r(4, 10, 8, 1, '#86c8ff');
  r(3, 14, 10, 1, '#22549e'); r(3, 20, 10, 1, '#22549e'); r(4, 12, 1, 13, '#86c8ff'); r(12, 12, 1, 14, '#2c63b8');
}));
BSPR.grill = outline(paint(16, 18, r => {
  r(1, 8, 14, 10, '#9a9a9a'); for (let y = 10; y < 18; y += 3) r(1, y, 14, 1, '#6e6e6e');
  r(5, 8, 1, 2, '#6e6e6e'); r(10, 11, 1, 2, '#6e6e6e'); r(4, 14, 1, 2, '#6e6e6e'); r(12, 14, 1, 2, '#6e6e6e');
  r(4, 11, 8, 5, '#2a1a14'); r(1, 6, 14, 2, '#3a3a3a'); for (let x = 2; x < 15; x += 2) r(x, 6, 1, 1, '#777');
  r(2, 8, 12, 1, '#b8b8b8');
}));
BSPR.bed = outline(paint(16, 16, r => {
  r(0, 1, 16, 4, '#c0844e'); r(0, 1, 16, 1, '#e6b27a'); r(0, 5, 16, 10, '#8a5530');
  r(1, 5, 14, 9, '#efe3c6'); r(2, 5, 12, 3, '#ffffff'); r(2, 7, 12, 1, '#dfe6ee');
  r(1, 9, 14, 5, '#5a9ae0'); r(1, 9, 14, 1, '#86c8ff'); r(1, 11, 14, 1, '#ffffff');
  r(0, 14, 2, 2, '#5e3820'); r(14, 14, 2, 2, '#5e3820');
}));
BSPR.chest = outline(paint(16, 14, r => {
  r(1, 1, 14, 5, '#c0844e'); r(2, 0, 12, 1, '#c0844e'); r(2, 1, 12, 1, '#e6b27a');
  r(1, 6, 14, 8, '#e6b27a'); r(1, 6, 14, 1, '#8a5530'); r(1, 13, 14, 1, '#8a5530');
  r(3, 0, 2, 14, '#6c7885'); r(11, 0, 2, 14, '#6c7885'); r(3, 0, 1, 14, '#a9b5c1'); r(11, 0, 1, 14, '#a9b5c1');
  r(7, 5, 2, 3, '#ffd23f');
}));
BSPR.planter = outline(paint(16, 10, r => {
  r(0, 0, 16, 10, '#c0844e'); r(0, 0, 16, 1, '#e6b27a'); r(1, 1, 14, 3, '#6b4126'); r(1, 1, 14, 1, '#4e2e18');
  r(0, 6, 16, 1, '#8a5530'); r(0, 9, 16, 1, '#8a5530'); r(5, 4, 1, 6, '#8a5530'); r(10, 4, 1, 6, '#8a5530');
}));
BSPR.flower = outline(paint(12, 14, r => {
  r(5, 4, 1, 5, '#2f8a3a'); r(2, 5, 1, 4, '#2f8a3a'); r(9, 4, 1, 5, '#2f8a3a'); r(3, 7, 2, 1, '#5cbf4a'); r(7, 6, 2, 1, '#5cbf4a');
  r(4, 2, 3, 3, '#ff7fa6'); r(5, 3, 1, 1, '#ffd23f'); r(1, 4, 3, 2, '#ffd23f'); r(8, 2, 3, 3, '#9a6ae0'); r(9, 3, 1, 1, '#fff');
  r(2, 9, 8, 5, '#d0603a'); r(1, 9, 10, 1, '#e8804a'); r(8, 10, 1, 4, '#a8482a');
}));
BSPR.lantern = outline(paint(12, 24, r => {
  r(5, 4, 2, 20, '#8a5530'); r(5, 4, 1, 20, '#c0844e'); r(6, 3, 5, 1, '#8a5530'); r(9, 4, 1, 2, '#2b1d14');
  r(7, 6, 5, 6, '#e2493a'); r(8, 6, 3, 6, '#ff7a5a'); r(7, 6, 5, 1, '#2b1d14'); r(7, 11, 5, 1, '#2b1d14'); r(9, 12, 1, 2, '#ffd23f');
  r(3, 22, 6, 2, '#5e3820');
}));
BSPR.lookout = outline(paint(16, 46, r => {
  r(2, 14, 2, 32, '#8a5530'); r(12, 14, 2, 32, '#8a5530'); r(2, 14, 1, 32, '#c0844e'); r(12, 14, 1, 32, '#c0844e');
  for (let y = 18; y < 44; y += 8) { for (let i = 0; i < 8; i++) { r(4 + i, y + i, 1, 1, '#8a5530'); r(11 - i, y + i, 1, 1, '#8a5530'); } }
  r(0, 13, 16, 3, '#c0844e'); r(0, 13, 16, 1, '#e6b27a'); r(0, 7, 1, 6, '#8a5530'); r(15, 7, 1, 6, '#8a5530'); r(0, 7, 16, 1, '#8a5530'); r(5, 7, 1, 6, '#8a5530'); r(10, 7, 1, 6, '#8a5530');
  r(7, 0, 2, 7, '#5e3820');
  for (let i = 0; i < 6; i++) r(7 - i - 1, 1 + i, (i + 1) * 2 + 2, 1, i % 2 ? '#ffffff' : '#e2493a');
}));
BSPR.sail = outline(paint(22, 46, r => {
  r(10, 0, 2, 46, '#8a5530'); r(10, 0, 1, 46, '#c0844e'); r(1, 36, 20, 2, '#5e3820');
  for (let y = 3; y < 36; y++) { const w = Math.round((y - 3) / 33 * 9) + 1; r(10 - w, y, w, 1, '#efe3c6'); const w2 = Math.round((y - 3) / 33 * 8); r(12, y, w2, 1, '#e8dcc0'); }
  r(4, 26, 4, 4, '#5a9ae0'); r(13, 14, 3, 4, '#e2493a'); r(2, 33, 8, 1, '#c9b68e'); r(12, 33, 7, 1, '#c9b68e');
}));
BSPR.windmill = outline(paint(16, 40, r => {
  r(7, 8, 2, 26, '#6c7885'); r(7, 8, 1, 26, '#a9b5c1'); r(3, 32, 10, 8, '#c0844e'); r(3, 32, 10, 1, '#e6b27a'); r(3, 36, 10, 1, '#8a5530'); r(7, 35, 2, 5, '#5e3820');
}));
BSPR.fishspot = outline(paint(16, 18, r => {
  r(10, 11, 5, 6, '#3b7dd8'); r(10, 11, 5, 1, '#86c8ff'); r(11, 9, 3, 2, '#86c8ff'); r(11, 9, 1, 1, '#e9f0f5'); r(13, 8, 2, 2, '#86c8ff');
  r(1, 2, 1, 15, '#8a5530'); r(3, 2, 1, 15, '#8a5530'); r(1, 6, 3, 1, '#c0844e'); r(1, 12, 3, 1, '#c0844e'); r(2, 0, 1, 3, '#5e3820'); r(0, 1, 1, 4, '#c0844e');
}));
BSPR.stairs = outline(paint(16, 16 + FH, r => {
  const h = 16 + FH;
  r(1, 0, 2, h, '#8a5530'); r(13, 0, 2, h, '#8a5530'); r(1, 0, 1, h, '#c0844e'); r(13, 0, 1, h, '#c0844e');
  for (let y = 1; y < h - 1; y += 4) { r(3, y, 10, 3, '#e6b27a'); r(3, y, 10, 1, '#f6d09a'); r(3, y + 2, 10, 1, '#a86a3a'); }
  r(0, h - 2, 16, 2, '#5e3820');
}));
const ROOMS = [['#3b7dd8', '#2a5fae'], ['#3aa860', '#27804a'], ['#e2493a', '#a83226'], ['#f2a33a', '#c07a20']].map(([a, b2]) => outline(paint(16, 25, r => {
  r(0, 4, 16, 21, a); for (let x = 1; x < 16; x += 3) r(x, 6, 1, 18, b2);
  r(0, 1, 16, 4, '#6d6d6d'); r(0, 1, 16, 1, '#9d9d9d'); r(0, 4, 16, 1, '#4d4d4d');
  r(2, 13, 5, 12, '#6b4126'); r(3, 14, 3, 11, '#8a5530'); r(5, 19, 1, 1, '#ffd23f');
  r(9, 9, 5, 5, '#2b1d14'); r(10, 10, 3, 3, '#ffd87a'); r(10, 10, 1, 1, '#fff6c8');
  r(8, 15, 7, 2, '#5cbf4a'); r(9, 14, 1, 1, '#ff7fa6'); r(12, 14, 1, 1, '#ffd23f');
  r(0, 24, 16, 1, b2);
})));
BSPR.room = ROOMS[0];
BSPR.awning = outline(paint(16, 22, r => {
  r(1, 4, 1, 18, '#8a5530'); r(14, 4, 1, 18, '#8a5530');
  for (let x = 0; x < 16; x += 2) { r(x, 0, 2, 5, (x / 2) % 2 ? '#ffffff' : '#3cc4b4'); }
  r(0, 0, 16, 1, '#2a9a8c'); for (let x = 0; x < 16; x += 4) { r(x, 5, 2, 1, '#3cc4b4'); r(x + 2, 5, 2, 1, '#ffffff'); }
  r(10, 15, 5, 2, '#c0844e'); r(11, 17, 1, 5, '#8a5530'); r(14, 17, 1, 5, '#8a5530'); r(11, 13, 2, 2, '#86c8ff'); r(13, 14, 1, 1, '#ffd23f');
}));
BSPR.tank = outline(paint(16, 32, r => {
  r(2, 16, 2, 16, '#6c7885'); r(12, 16, 2, 16, '#6c7885'); r(2, 16, 1, 16, '#a9b5c1');
  for (let i = 0; i < 8; i++) { r(4 + i, 18 + i, 1, 1, '#6c7885'); r(11 - i, 18 + i, 1, 1, '#6c7885'); }
  r(0, 14, 16, 3, '#c0844e'); r(0, 14, 16, 1, '#e6b27a');
  r(2, 2, 12, 12, '#3b7dd8'); r(3, 0, 10, 2, '#22549e'); r(2, 5, 12, 1, '#22549e'); r(2, 10, 12, 1, '#22549e'); r(3, 2, 1, 12, '#86c8ff'); r(12, 2, 2, 12, '#2c63b8');
  r(14, 8, 2, 1, '#a9b5c1'); r(15, 8, 1, 24, '#a9b5c1');
}));
// 撈網的圖示
BSPR.net = outline(paint(16, 14, r => {
  r(0, 0, 2, 14, '#8a5530'); r(14, 0, 2, 14, '#8a5530'); r(0, 0, 16, 2, '#c0844e');
  for (let x = 2; x < 14; x += 3) r(x, 2, 1, 10, '#efe3c6'); for (let y = 4; y < 13; y += 3) r(2, y, 12, 1, '#efe3c6');
  r(4, 8, 4, 3, '#e6b27a');
}));

// ================= 畫面 =================
const cv = $('c'), ctx = cv.getContext('2d');
const low = mkc(160, 300), LOWC = low.getContext('2d'); let L = LOWC;
const lay = mkc(160, 300), LAY = lay.getContext('2d');
let lastZoomTiles = 0, DPR = 1, SC = 4, W = 160, H = 300, CW = 0, CH = 0;
function resize() {
  DPR = Math.min(window.devicePixelRatio || 1, 3);
  CW = Math.round(innerWidth * DPR); CH = Math.round(innerHeight * DPR);
  cv.width = CW; cv.height = CH;
  // 木筏小的時候放大一點，變大了再拉遠
  let vw = 112, vh = 230;
  if (typeof S !== 'undefined' && S.tiles) { const bx = raftBox(); vw = Math.max(vw, bx.x1 - bx.x0 + 40); vh = Math.max(vh, bx.y1 - bx.y0 + 150); }
  SC = Math.max(1, Math.floor(Math.min(CW / vw, CH / vh)));
  W = Math.ceil(CW / SC); H = Math.ceil(CH / SC);
  low.width = W; low.height = H; lay.width = W; lay.height = H;
  lastZoomTiles = typeof S !== 'undefined' && S.tiles ? S.tiles.length + Object.keys(S.ghost).length : 0;
  ctx.imageSmoothingEnabled = false; LOWC.imageSmoothingEnabled = false; LAY.imageSmoothingEnabled = false;
}
addEventListener('resize', () => { resize(); closeMenu(); });

// ================= 存檔 =================
const SAVE = 'raft_save_v1';
function fresh() {
  const res = {}; ALLRES.forEach(k => res[k] = 0);
  Object.assign(res, { wood: 4, plastic: 2, coco: 3, cfish: 2, water: 3 });
  const stat = {}; ALLRES.forEach(k => stat[k] = 0); Object.assign(stat, { rescued: 0, storms: 0, cooked: 0, harvest: 0, built: 0 });
  return { v: 1, res, stat, tiles: [key(3, 5), key(4, 5), key(3, 6), key(4, 6)], tiles2: [], ghost: {}, bld: {}, cracks: {}, ps: [], lv: 1, xp: 0, q: 0, need: { food: 90, water: 90 }, stormIn: 360, t: 0, last: Date.now(), sound: true, seen: false };
}
let S = fresh();
try { const d = JSON.parse(localStorage.getItem(SAVE)); if (d && d.v === 1) S = Object.assign(fresh(), d); } catch (e) { }
function save() { S.last = Date.now(); try { localStorage.setItem(SAVE, JSON.stringify(S)); } catch (e) { } }
setInterval(save, 4000);
addEventListener('pagehide', save);

// ================= 聲音 =================
let AC = null;
function tone(f, d, type = 'square', v = .06, slide = 0) {
  if (!S.sound) return;
  try {
    if (!AC) AC = new (window.AudioContext || window.webkitAudioContext)();
    const o = AC.createOscillator(), g = AC.createGain(), t = AC.currentTime;
    o.type = type; o.frequency.setValueAtTime(f, t); if (slide) o.frequency.exponentialRampToValueAtTime(Math.max(40, f + slide), t + d);
    g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.001, t + d);
    o.connect(g); g.connect(AC.destination); o.start(t); o.stop(t + d);
  } catch (e) { }
}
function noise(d, v = .08, lp = 800) {
  if (!S.sound) return;
  try {
    if (!AC) AC = new (window.AudioContext || window.webkitAudioContext)();
    const n = AC.sampleRate * d, b = AC.createBuffer(1, n, AC.sampleRate), a = b.getChannelData(0);
    for (let i = 0; i < n; i++) a[i] = (Math.random() * 2 - 1) * (1 - i / n);
    const s = AC.createBufferSource(), f = AC.createBiquadFilter(), g = AC.createGain();
    f.type = 'lowpass'; f.frequency.value = lp; g.gain.value = v; s.buffer = b; s.connect(f); f.connect(g); g.connect(AC.destination); s.start();
  } catch (e) { }
}
const SND = {
  throw: () => tone(700, .12, 'triangle', .05, -400),
  catch: () => { tone(660, .08, 'square', .04); setTimeout(() => tone(990, .1, 'square', .04), 70); },
  splash: () => noise(.25, .06, 1200),
  hammer: () => tone(180, .05, 'square', .05, -60),
  build: () => { tone(523, .1, 'square', .05); setTimeout(() => tone(659, .1, 'square', .05), 90); setTimeout(() => tone(784, .16, 'square', .05), 180); },
  fish: () => { noise(.15, .05, 2000); tone(880, .1, 'triangle', .05, 300); },
  level: () => [523, 659, 784, 1046].forEach((f, i) => setTimeout(() => tone(f, .18, 'square', .05), i * 110)),
  thunder: () => noise(1.4, .18, 300),
  no: () => tone(200, .15, 'square', .04, -60),
  pop: () => tone(900, .06, 'triangle', .05, 200),
};

// ================= 狀態工具 =================
const tileSet = () => new Set(S.tiles.concat(S.tiles2));
let TS = tileSet();
const isRaft = (i, j) => TS.has(key(i, j));
const isGhost = (i, j) => S.ghost[key(i, j)] !== undefined;
const inGrid = (i, j) => i >= 0 && j >= 0 && i < GW && j < GH;
const D4 = [[0, -1], [1, 0], [-1, 0], [0, 1]];
const capOf = () => 30 + 30 * countB('chest');
const ghostN = fl => Object.keys(S.ghost).filter(k => is2(k) === !!fl).length;
function countB(t) { let n = 0; for (const k in S.bld) if (S.bld[k].t === t) n++; return n; }
function bedCount() { let n = 0; for (const k in S.bld) { const b = S.bld[k]; if (b.bp >= 1) n += b.t === 'bed' ? 1 : b.t === 'room' ? 2 : 0; } return n; }
function waterDir(k) { if (is2(k)) return null; const [i, j] = unkey(k); for (const [dx, dy] of D4) { if (!isRaft(i + dx, j + dy) && !isGhost(i + dx, j + dy)) return [dx, dy]; } return null; }
function walkable(k) { if (!TS.has(k)) return false; const b = S.bld[k]; return !b || (BLD[b.t].walk && b.bp >= 1); }
function nbrs(k) {
  const [i, j] = unkey(k), s = sfx(k); const out = D4.map(([dx, dy]) => key(i + dx, j + dy) + s);
  if (!s) { const b = S.bld[k]; if (b && b.t === 'stairs' && b.bp >= 1) out.push(k2(i, j - 1)); }
  else { const g = key(i, j + 1), b = S.bld[g]; if (b && b.t === 'stairs' && b.bp >= 1) out.push(g); }
  return out;
}
const same4 = k => { const [i, j] = unkey(k), s = sfx(k); return D4.map(([dx, dy]) => key(i + dx, j + dy) + s); };
function stairsKey() { for (const k in S.bld) if (S.bld[k].t === 'stairs') return k; return null; }
function landingKey() { const st = stairsKey(); if (!st) return null; const [i, j] = unkey(st); return k2(i, j - 1); }
const isTall = t => (BSPR[t] ? BSPR[t].height : 0) > 16 + FH + 2 || t === 'room' || t === 'awning' || t === 'tank' || t === 'stairs';
function can2F(g) {
  // 地面格 g 上面能不能加二樓地板
  if (!TS.has(g) || TS.has(g + ',u') || S.ghost[g + ',u'] !== undefined) return false;
  const b = S.bld[g]; if (b && isTall(b.t)) return false;
  const [i, j] = unkey(g); const below = S.bld[key(i, j + 1)]; if (below && below.t === 'stairs') return false;
  return D4.some(([dx, dy]) => walkable(k2(i + dx, j + dy)));
}
function addable2() { return S.tiles.filter(can2F); }
function maxTiles2() { return Math.max(0, Math.min(40, 4 + (S.lv - 6) * 6)); }
function floorCost2() { const n = S.tiles2.length + ghostN(true); return { wood: 4 + Math.floor(n / 3), plastic: 2 + Math.floor(n / 6), metal: 1 + Math.floor(n / 8) }; }
function isEdge(k) { return walkable(k) && !!waterDir(k); }
function canPlace(k, t) {
  // 蓋了之後：能走的格子要連在一起，而且至少留 2 格邊邊可以撈東西
  const up = is2(k), old = S.bld[k]; S.bld[k] = { t, bp: 1 };
  const wk = (up ? S.tiles2 : S.tiles).filter(walkable); let ok = wk.length >= (up ? 1 : 2);
  if (ok) {
    const seen = new Set([wk[0]]), q = [wk[0]];
    while (q.length) { for (const nk of same4(q.shift())) { if (!seen.has(nk) && walkable(nk)) { seen.add(nk); q.push(nk); } } }
    ok = seen.size === wk.length && (up || wk.filter(isEdge).length >= 2);
    if (ok && up) { const lk = landingKey(); ok = !lk || walkable(lk); }
    if (ok && !BLD[t].walk) ok = same4(k).some(walkable);
    // 旁邊蓋到一半的地板也要留一格能站
    if (ok && !BLD[t].walk) for (const nk of same4(k)) { if (S.ghost[nk] !== undefined && !same4(nk).some(walkable)) { ok = false; break; } }
    // 旁邊原本的建築也要留一格能站
    if (ok && !BLD[t].walk) for (const nk of same4(k)) { const nb = S.bld[nk]; if (nb && !BLD[nb.t].walk && !same4(nk).some(walkable)) { ok = false; break; } }
    if (ok && !up && TS.has(k + ',u') && isTall(t)) ok = false;
  }
  if (old) S.bld[k] = old; else delete S.bld[k];
  return ok;
}
function maxTiles() { return Math.min(GW * GH, 15 + S.lv * 7); }
function have(cost, n = 1) { for (const k in cost) if (S.res[k] < cost[k] * n) return false; return true; }
function pay(cost) { for (const k in cost) S.res[k] -= cost[k]; }
function floorCost() { const n = S.tiles.length + ghostN(false); const c = { wood: 2 + Math.floor(n / 6), plastic: 1 + Math.floor(n / 12) }; if (n >= 30) c.metal = Math.floor(n / 30); return c; }
const fullToast = {};
function addRes(k, n, noStat) {
  const cap = capOf(); const before = S.res[k];
  S.res[k] = Math.min(cap, S.res[k] + n);
  const got = S.res[k] - before; if (!noStat) S.stat[k] = (S.stat[k] || 0) + got;
  if (got < n && !SIM && !(fullToast[k] > gameT - 90)) { fullToast[k] = gameT; toast(ITEMS[k].name + '放滿了，蓋儲物箱可以放更多'); }
  return got;
}
function nearWind(k) { const [i, j] = unkey(k), s = sfx(k); for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) { const b = S.bld[key(i + dx, j + dy) + s]; if (b && b.t === 'windmill' && b.bp >= 1) return 1.5; } return 1; }
const tileCenter = k => { const [i, j] = unkey(k); return { x: i * T + 8, y: j * T + 11, h: is2(k) ? FH : 0 }; };
const ctile = c => tileOf(c.x, c.y) + (c.h > FH / 2 ? ',u' : '');
const tileOf = (x, y) => key(Math.floor(x / T), Math.floor((y - 1) / T));
let storm = 0; // 0..1 暴風雨強度
let stormT = 0; // 暴風雨剩下秒數
let SIM = false; // 離線快轉

// ================= 世界物件 =================
let debris = [], survivors = [], hooks = [], fx = [], floats = [], birds = [], chars = [];
let spawnT = 2, survT = 60, birdT = 8, gameT = 0;
const DEB = [
  { k: 'wood', w: 30 }, { k: 'plastic', w: 24 }, { k: 'leaf', w: 18 }, { k: 'coco', w: 9 }, { k: 'cloth', w: 6 }, { k: 'metal', w: 3 }, { k: 'barrel', w: 7 }, { k: 'crate', w: 3 },
];
function debGive(k) {
  if (k === 'barrel') { const g = {}; for (let i = 0; i < 3; i++) { const t = pick(['wood', 'plastic', 'plastic', 'leaf', 'cloth', 'coco']); g[t] = (g[t] || 0) + 1; } return g; }
  if (k === 'crate') return { metal: rint(1, 2), cloth: 1, plastic: 1, wood: 1 };
  if (k === 'wood' || k === 'plastic' || k === 'leaf') return { [k]: Math.random() < .35 ? 2 : 1 };
  return { [k]: 1 };
}
function raftBox() {
  let x0 = 99, x1 = -99, y0 = 99, y1 = -99;
  for (const k of S.tiles.concat(Object.keys(S.ghost).filter(k => !is2(k)))) { const [i, j] = unkey(k); x0 = Math.min(x0, i); x1 = Math.max(x1, i); y0 = Math.min(y0, j); y1 = Math.max(y1, j); }
  return { x0: x0 * T, x1: (x1 + 1) * T, y0: y0 * T, y1: (y1 + 1) * T };
}
function spawnRate() { let r = 2.3; if (countB('lookout')) r *= .72; if (countB('sail')) r *= .82; if (storm > .3) r *= .6; return r; }
const CURRENT = 8; // 水流速度 px/s
function spawnDebris(y) {
  const bx = raftBox(); let tot = 0; DEB.forEach(d => tot += d.w);
  let r = Math.random() * tot, k = 'wood'; for (const d of DEB) { r -= d.w; if (r < 0) { k = d.k; break; } }
  if (storm > .3 && Math.random() < .3) k = 'wood';
  const x = rnd(bx.x0 - 44, bx.x1 + 44);
  debris.push({ k, x, y: y !== undefined ? y : camY - 14, vx: rnd(-1.5, 1.5), ph: Math.random() * 6, claim: null, stuck: 0, give: debGive(k) });
}
function spawnSurvivor() {
  const used = new Set(S.ps.map(p => p.mi)); survivors.forEach(s => used.add(s.mi));
  const left = MATES.map((m, i) => i).filter(i => !used.has(i)); if (!left.length) return;
  const bx = raftBox(); const side = Math.random() < .5 ? -1 : 1;
  const x = side < 0 ? bx.x0 - rnd(18, 34) : bx.x1 + rnd(18, 34);
  survivors.push({ mi: left[0], x, y: camY - 12, ph: 0, claim: null, stuck: 0 });
  if (!SIM) { toast('有人落海了！快點他救上來'); tone(880, .15, 'square', .05); setTimeout(() => tone(880, .15, 'square', .05), 220); }
}

// 角色
function makeChar(isP, mi, k) {
  const c = tileCenter(k || S.tiles[0]);
  const ch = { id: isP ? 'p' : 'm' + mi, isP, mi, look: isP ? PLAYER_LOOK : MATES[mi].look, x: c.x, y: c.y, h: 0, path: [], dir: 0, anim: 0, pose: 'idle', task: null, act: 0, bob: 0, say: null };
  return ch;
}
function partnerData(ch) { return S.ps.find(p => p.mi === ch.mi); }
function initChars() {
  chars = [makeChar(true, -1, S.tiles[0])];
  S.ps.forEach((p, i) => chars.push(makeChar(false, p.mi, S.tiles[(i + 1) % S.tiles.length])));
}
const player = () => chars[0];

// ================= 路徑 =================
function findPath(from, to) {
  if (from === to) return [];
  const prev = { [from]: null }, q = [from];
  while (q.length) {
    const cur = q.shift();
    for (const nk of nbrs(cur)) {
      if (nk in prev) continue;
      if (nk !== to && !walkable(nk)) continue; if (!TS.has(nk)) continue;
      prev[nk] = cur; if (nk === to) { const p = []; let c = to; while (c !== from) { p.unshift(c); c = prev[c]; } return p; }
      q.push(nk);
    }
  }
  return null;
}
function standNear(c, k) {
  // 建築旁邊可以站的格子
  let best = null, bd = 1e9;
  const taken = new Set(chars.filter(o => o !== c && o.task && o.task.at).map(o => o.task.at));
  for (const nk of same4(k)) {
    if (!walkable(nk)) continue;
    const p = tileCenter(nk); const d = Math.hypot(p.x - c.x, p.y - c.y) + (taken.has(nk) ? 40 : 0);
    if (d < bd && findPath(ctile(c), nk) !== null) { bd = d; best = nk; }
  }
  return best;
}
function edgeNear(c, x, y) {
  let best = null, bd = 1e9; const cur = ctile(c);
  const taken = new Set(chars.filter(o => o !== c && o.task && o.task.at).map(o => o.task.at));
  for (const k of S.tiles) {
    if (!isEdge(k)) continue; const p = tileCenter(k);
    const d = Math.hypot(p.x - x, p.y - y) + Math.hypot(p.x - c.x, p.y - c.y) * .3 + (taken.has(k) ? 30 : 0);
    if (d < bd && findPath(cur, k) !== null) { bd = d; best = k; }
  }
  return best;
}
function faceTo(c, x, y) { const dx = x - c.x, dy = y - c.y; if (Math.abs(dx) > Math.abs(dy)) { c.dir = 2; c.flip = dx < 0; } else { c.dir = dy < 0 ? 1 : 0; } }

// ================= 工作 =================
function workMul(c) {
  let m = (S.need.food < 15 || S.need.water < 15) ? .6 : 1;
  if (!c.isP) { const p = partnerData(c); if (p && c.task && JOBS[p.job] && c.task.job === MATES[c.mi].fav) m *= 1.3; }
  return m;
}
function release(t) { if (t && t.rest) t.rest = null; if (!t) return; if (t.deb) { if (t.deb.claim === t.cid) t.deb.claim = null; } if (t.sv && t.sv.claim === t.cid) t.sv.claim = null; if (t.b && t.b.claim === t.cid) t.b.claim = null; if (t.crack && S.cracks[t.crack] === t.cid) S.cracks[t.crack] = 1; }
function setTask(c, t) {
  release(c.task); c.task = t; c.path = []; c.act = 0; c.hidden = false;
  if (t) { t.cid = c.id; if (t.deb && !t.tgt) t.tgt = () => t.deb; if (t.sv && !t.tgt) t.tgt = () => t.sv; if (t.deb) t.deb.claim = c.id; if (t.sv) t.sv.claim = c.id; if (t.b && t.k !== 'build') t.b.claim = c.id; if (t.crack) S.cracks[t.crack] = c.id; }
}
function pendingBuild() {
  const out = [];
  for (const k in S.ghost) out.push({ k, ghost: true });
  for (const k in S.bld) if (S.bld[k].bp < 1) out.push({ k, ghost: false });
  return out;
}
function freeDebris(c) {
  let best = null, bd = 1e9;
  for (const d of debris) {
    if (d.claim || d.hooked || d.net) continue; if (d.y < camY + 2) continue;
    if (Object.keys(d.give).every(k => S.res[k] >= capOf())) continue;
    const dist = Math.hypot(d.x - c.x, d.y - c.y); const bonus = (d.k === 'crate' || d.k === 'barrel') ? -30 : 0;
    if (dist + bonus < bd && dist < 150) { bd = dist + bonus; best = d; }
  }
  return best;
}
function tryJob(c, job) {
  if (job === 'fish') {
    for (const k in S.bld) { const b = S.bld[k]; if (b.t === 'fishspot' && b.bp >= 1 && !S.cracks[k] && (!b.claim || b.claim === c.id) && waterDir(k) && S.res.fish < capOf()) { if (findPath(ctile(c), k) !== null) return { k: 'fish', b, bk: k, at: k, job }; } }
  }
  if (job === 'farm') {
    let best = null;
    for (const k in S.bld) { const b = S.bld[k]; if (b.t !== 'planter' || b.bp < 1 || S.cracks[k] || (b.claim && b.claim !== c.id)) continue; if (b.g >= 1 || (b.wet < 4 && S.res.water > 0)) { best = { b, k }; if (b.g >= 1) break; } }
    if (best) { const at = standNear(c, best.k); if (at) return { k: 'farm', b: best.b, bk: best.k, at, job }; }
  }
  if (job === 'cook') {
    let g = null;
    for (const k in S.bld) { const b = S.bld[k]; if (b.t === 'grill' && b.bp >= 1 && !S.cracks[k] && (!b.claim || b.claim === c.id)) { g = { b, k }; break; } }
    if (g && S.res.fish > 0 && S.res.cfish < capOf()) { const at = standNear(c, g.k); if (at) return { k: 'cook', b: g.b, bk: g.k, at, job }; }
    for (const k in S.bld) { const b = S.bld[k]; if (isCatch(b.t) && b.bp >= 1 && b.w >= 2 && !b.claim && S.res.water < capOf()) { const at = standNear(c, k); if (at) return { k: 'collect', b, bk: k, at, job }; } }
  }
  if (job === 'hook') {
    for (const k in S.bld) { const b = S.bld[k]; if (b.t === 'net' && b.bp >= 1 && (b.items || []).length >= 3 && !b.claim) { const at = standNear(c, k); if (at) return { k: 'empty', b, bk: k, at, job: 'hook' }; } }
    const d = freeDebris(c);
    if (d) { const at = edgeNear(c, d.x, d.y + 20); if (at) return { k: 'hook', deb: d, at, job: 'hook' }; }
  }
  return null;
}
function leisure(c) {
  // 休息：進小屋睡一下、在涼棚坐著喝水，沒有的話坐在木筏邊邊晃腳
  const spots = [];
  for (const k in S.bld) {
    const b = S.bld[k]; if (b.bp < 1 || S.cracks[k] || (b.t !== 'room' && b.t !== 'awning')) continue;
    const n = chars.filter(o => o.task && o.task.k === 'rest' && o.task.bk === k).length; if (n >= 2) continue;
    const at = b.t === 'room' ? standNear(c, k) : k; if (!at || findPath(ctile(c), at) === null) continue;
    spots.push({ k: 'rest', bk: k, kind: b.t, at, t: b.t === 'room' ? rnd(6, 10) : rnd(5, 8), job: 'rest' });
  }
  if (spots.length) return pick(spots);
  if (Math.random() < .5) { const bx = raftBox(); const at = edgeNear(c, rnd(bx.x0, bx.x1), rnd(bx.y0, bx.y1)); if (at) return { k: 'chill', at, t: rnd(4, 7), job: 'rest' }; }
  return null;
}
function chooseTask(c) {
  const p = partnerData(c); const job = p ? p.job : 'hook';
  // 修補裂掉的木板
  for (const k in S.cracks) if (S.cracks[k] === 1) { const at = standNear(c, k) || (walkable(k) ? k : null); if (at) return { k: 'repair', crack: k, at, job: 'hook' }; }
  let t = tryJob(c, job); if (t) return t;
  // 幫忙蓋東西
  for (const pbi of pendingBuild()) {
    const pk = pbi.k; let at;
    if (pbi.ghost) { for (const nk of same4(pk)) { if (walkable(nk) && findPath(ctile(c), nk) !== null) { at = nk; break; } } }
    else at = standNear(c, pk);
    if (at) return { k: 'build', bk: pk, ghost: pbi.ghost, at, job: 'build' };
  }
  // 自己的工作沒事做：去幫別人的工作
  for (const j of ['farm', 'cook', 'fish', 'hook']) { if (j === job) continue; t = tryJob(c, j); if (t) { t.help = true; return t; } }
  // 都沒事：休息一下
  c.idleN = (c.idleN || 0) + 1;
  if (c.idleN > 1) { t = leisure(c); if (t) { c.idleN = 0; return t; } }
  const bx = raftBox(); const at = edgeNear(c, rnd(bx.x0, bx.x1), bx.y0 - 30);
  return at ? { k: 'watch', at, t: rnd(1.5, 3), job: 'hook' } : { k: 'wait', t: 1, job: 'hook' };
}
function nextPlayerTask(c) {
  const pb = pendingBuild();
  pb.sort((a, b) => { const ta = tileCenter(a.k), tb = tileCenter(b.k); return Math.hypot(ta.x - c.x, ta.y - c.y) - Math.hypot(tb.x - c.x, tb.y - c.y); });
  for (const best of pb) {
    let at;
    if (best.ghost) { let bdd = 1e9; for (const nk of same4(best.k)) { if (walkable(nk) && findPath(ctile(c), nk) !== null) { const tc = tileCenter(nk); const dd = Math.hypot(tc.x - c.x, tc.y - c.y); if (dd < bdd) { bdd = dd; at = nk; } } } }
    else at = standNear(c, best.k);
    if (at) return { k: 'build', bk: best.k, ghost: best.ghost, at, job: 'build' };
  }
  return null;
}
function goPath(c, at) {
  const p = findPath(ctile(c), at);
  if (p === null) return false;
  c.path = p.map(tileCenter); if (!p.length) c.path = [tileCenter(at)];
  return true;
}
function moveChar(c, dt) {
  if (!c.path.length) return true;
  const t = c.path[0]; const dx = t.x - c.x, dy = t.y - c.y, dh = (t.h || 0) - c.h, d = Math.hypot(dx, dy) || Math.abs(dh);
  const sp = (c.isP ? 34 : 28) * workMul(c) * dt;
  if (d <= sp) { c.x = t.x; c.y = t.y; c.h = t.h || 0; c.path.shift(); }
  else { c.x += dx / d * sp; c.y += dy / d * sp; c.h += dh / d * sp; faceTo(c, t.x, t.y); }
  c.pose = 'walk'; c.anim += dt * 8;
  return !c.path.length;
}
function throwHook(c, tx, ty, kind, target) {
  faceTo(c, tx, ty); c.pose = 'throw'; c.act = .35;
  hooks.push({ c, x: c.x, y: c.y - 10 - c.h, tx, ty, st: 'fly', kind, target, t: 0 });
  if (!SIM) SND.throw();
}
function giveItems(give, x, y) {
  let i = 0;
  for (const k in give) { const got = addRes(k, give[k]); if (got > 0 && !SIM) { floats.push({ x: x + i * 8 - 4, y: y - 14, k, n: got, t: 0 }); i++; } S.xp += give[k] > 0 ? 1 : 0; }
  checkLevel();
}

function updateChar(c, dt) {
  c.act = Math.max(0, c.act - dt);
  if (c.act > 0 && c.pose === 'throw') return;
  if (!c.task) {
    if (c.isP) { const t = nextPlayerTask(c); if (t) setTask(c, t); }
    else setTask(c, chooseTask(c));
  }
  const t = c.task;
  if (!t) { c.pose = c.cheer > 0 ? 'cheer' : 'idle'; return; }
  // 走過去
  if (t.at && !t.arrived) {
    if (!t.pathed) { t.pathed = true; if (!goPath(c, t.at)) { setTask(c, null); return; } }
    // 撈東西：走到一半夠近就丟
    if ((t.k === 'hook' || t.k === 'rescue') && t.tgt()) {
      const g = t.tgt(); if (Math.hypot(g.x - c.x, g.y - c.y) < REACH && isEdgeish(c)) { c.path = []; t.arrived = true; }
    }
    if (!t.arrived && moveChar(c, dt)) t.arrived = true;
    if (!t.arrived) return;
  }
  const m = workMul(c);
  switch (t.k) {
    case 'walk': setTask(c, null); break;
    case 'rest': {
      const b = S.bld[t.bk]; if (!b) { setTask(c, null); break; }
      if (t.kind === 'room') { c.hidden = true; c.pose = 'idle'; } else { c.pose = 'sit'; c.dir = 0; }
      t.t -= dt; if (t.t <= 0) { c.hidden = false; c.cheer = .6; setTask(c, null); }
      break;
    }
    case 'chill': {
      const wd = waterDir(t.at) || [0, 1]; faceTo(c, c.x + wd[0], c.y + wd[1]); c.pose = 'sit';
      t.t -= dt; if (t.t <= 0 || (freeDebris(c) && Math.random() < dt * .3)) setTask(c, null); break;
    }
    case 'wait': c.pose = 'idle'; t.t -= dt; if (t.t <= 0) setTask(c, null); break;
    case 'watch': {
      const wd = waterDir(t.at) || [0, -1]; faceTo(c, c.x + wd[0], c.y + wd[1]); c.pose = 'idle';
      t.t -= dt; if (t.t <= 0 || freeDebris(c)) setTask(c, null); break;
    }
    case 'hook': case 'rescue': {
      const g = t.tgt();
      if (!g || g.gone) { setTask(c, null); break; }
      if (t.thrown) { c.pose = 'fish'; if (t.done) setTask(c, null); break; }
      const d = Math.hypot(g.x - c.x, g.y - c.y);
      if (d < REACH) { t.thrown = true; throwHook(c, g.x, g.y, t.k === 'rescue' ? 'ring' : 'hook', g); }
      else {
        // 還沒漂過來：等一下，漂走了就換一個
        faceTo(c, g.x, g.y); c.pose = 'idle'; t.wait = (t.wait || 0) + dt;
        if (g.y > c.y + 40 || t.wait > 9) { if (t.k === 'hook') setTask(c, null); else if (g.y > c.y + 40) { t.arrived = false; t.pathed = false; t.at = edgeNear(c, g.x, g.y + 20); if (!t.at) setTask(c, null); } }
        else if (t.wait > 1.2 && !c.isP) { const nat = edgeNear(c, g.x, g.y + 16); if (nat && nat !== t.at) { t.at = nat; t.arrived = false; t.pathed = false; t.wait = 0; } }
      }
      break;
    }
    case 'build': {
      const exists = t.ghost ? S.ghost[t.bk] !== undefined : (S.bld[t.bk] && S.bld[t.bk].bp < 1);
      if (!exists) { setTask(c, null); break; }
      const tc = tileCenter(t.bk); faceTo(c, tc.x, tc.y); c.pose = 'work';
      c.anim += dt * 6; if (!SIM && Math.floor(c.anim) !== Math.floor(c.anim - dt * 6) && Math.floor(c.anim) % 2 === 0) { SND.hammer(); fx.push({ k: 'spark', x: tc.x + rnd(-4, 4), y: tc.y - rnd(4, 10), t: 0 }); }
      const sp = dt * m / (t.ghost ? 2.2 : 3.2);
      if (t.ghost) { S.ghost[t.bk] += sp; if (S.ghost[t.bk] >= 1) finishFloor(t.bk); }
      else { const b = S.bld[t.bk]; b.bp += sp; if (b.bp >= 1) finishBuild(t.bk); }
      break;
    }
    case 'repair': {
      if (!S.cracks[t.crack]) { setTask(c, null); break; }
      const tc = tileCenter(t.crack); faceTo(c, tc.x, tc.y); c.pose = 'work'; c.anim += dt * 6;
      if (!SIM && Math.floor(c.anim) % 2 === 0 && Math.floor(c.anim) !== Math.floor(c.anim - dt * 6)) SND.hammer();
      t.p = (t.p || 0) + dt * m / 1.6;
      if (t.p >= 1) {
        if (S.res.wood >= 1) { S.res.wood--; delete S.cracks[t.crack]; if (!SIM) { SND.build(); floats.push({ x: tc.x, y: tc.y - 12, txt: '修好了', t: 0 }); } }
        else if (!SIM && c.isP) toast('修木板要 1 個木頭');
        setTask(c, null);
      }
      break;
    }
    case 'fish': {
      const b = t.b; if (!S.bld[t.bk] || S.cracks[t.bk] || !waterDir(t.bk)) { setTask(c, null); break; }
      const wd = waterDir(t.bk); faceTo(c, c.x + wd[0], c.y + wd[1]); c.pose = 'fish';
      t.ft = (t.ft || rnd(6, 10)) - dt * m;
      if (t.bite > 0) { t.bite -= dt; if (t.bite <= 0) { const got = addRes('fish', 1); if (got) { S.xp += 1; checkLevel(); } if (!SIM) { SND.fish(); fx.push({ k: 'fishjump', x: c.x + wd[0] * 22, y: c.y + wd[1] * 22 - 6, tx: c.x, ty: c.y - 12, t: 0 }); } t.ft = rnd(8, 13); } }
      else if (t.ft <= 0) { t.bite = .7; if (!SIM) fx.push({ k: 'splash', x: c.x + wd[0] * 22, y: c.y + wd[1] * 22 - 4, t: 0 }); }
      if (!c.isP && S.res.fish >= capOf()) setTask(c, null);
      if (!c.isP && partnerData(c) && partnerData(c).job !== 'fish') setTask(c, null);
      break;
    }
    case 'cook': {
      if (!S.bld[t.bk] || S.cracks[t.bk]) { setTask(c, null); break; }
      const tc = tileCenter(t.bk); faceTo(c, tc.x, tc.y); c.pose = 'work';
      if (!t.has) { if (S.res.fish <= 0) { setTask(c, null); break; } S.res.fish--; t.has = true; t.p = 0; t.b.cooking = 0; }
      t.p += dt * m * nearWind(t.bk) / 6; t.b.cooking = t.p;
      if (t.p >= 1) { t.b.cooking = -1; addRes('cfish', 1); S.stat.cooked++; S.xp += 2; checkLevel(); if (!SIM) { SND.pop(); floats.push({ x: tc.x, y: tc.y - 18, k: 'cfish', n: 1, t: 0 }); } setTask(c, null); }
      break;
    }
    case 'farm': {
      const b = t.b; if (!S.bld[t.bk]) { setTask(c, null); break; }
      const tc = tileCenter(t.bk); faceTo(c, tc.x, tc.y); c.pose = 'work';
      t.p = (t.p || 0) + dt * m / 1.8;
      if (t.p >= 1) {
        if (b.g >= 1) { const n = 2 + (Math.random() < .4 ? 1 : 0); b.g = 0; const got = addRes('veg', n); S.stat.harvest += got; S.xp += 3; checkLevel(); if (!SIM) { SND.pop(); floats.push({ x: tc.x, y: tc.y - 14, k: 'veg', n: got, t: 0 }); } }
        else if (S.res.water > 0) { S.res.water--; b.wet = 40; if (!SIM) fx.push({ k: 'drops', x: tc.x, y: tc.y - 6, t: 0 }); }
        setTask(c, null);
      }
      break;
    }
    case 'collect': {
      const b = t.b; const tc = tileCenter(t.bk); faceTo(c, tc.x, tc.y); c.pose = 'work';
      t.p = (t.p || 0) + dt / .8;
      if (t.p >= 1) { collectB(t.bk, true); setTask(c, null); }
      break;
    }
    case 'empty': {
      const tc = tileCenter(t.bk); faceTo(c, tc.x, tc.y); c.pose = 'work';
      t.p = (t.p || 0) + dt / 1;
      if (t.p >= 1) { collectB(t.bk, true); setTask(c, null); }
      break;
    }
    default: setTask(c, null);
  }
}
function isEdgeish(c) { return isEdge(ctile(c)) || !walkable(ctile(c)); }

function finishFloor(k) {
  delete S.ghost[k]; (is2(k) ? S.tiles2 : S.tiles).push(k); TS = tileSet(); S.xp += 3; S.stat.built++; checkLevel();
  if (!SIM) { SND.build(); const tc = tileCenter(k); fx.push({ k: 'splash', x: tc.x, y: tc.y, t: 0 }); }
}
function finishBuild(k) {
  const b = S.bld[k]; b.bp = 1; S.xp += 6; S.stat.built++; checkLevel();
  if (b.t === 'stairs') { const [i, j] = unkey(k); const up = k2(i, j - 1); if (!TS.has(up)) { delete S.ghost[up]; S.tiles2.push(up); TS = tileSet(); } if (!SIM) { view = 2; setTimeout(() => toast('樓梯蓋好了！點「看二樓」可以在上面加地板'), 900); } }
  if (!SIM) { SND.build(); const tc = tileCenter(k); for (let i = 0; i < 6; i++) fx.push({ k: 'spark', x: tc.x + rnd(-7, 7), y: tc.y - rnd(2, 16), t: -i * .05 }); toast(BLD[b.t].name + '蓋好了！'); }
}
function collectB(k, byMate) {
  const b = S.bld[k]; if (!b) return 0; const tc = tileCenter(k);
  if (isCatch(b.t)) { const n = Math.floor(b.w); if (n < 1) return 0; b.w -= n; const got = addRes('water', n); if (!SIM) { SND.catch(); floats.push({ x: tc.x, y: tc.y - 22, k: 'water', n: got, t: 0 }); } S.xp += 1; checkLevel(); return n; }
  if (b.t === 'net') { const it = b.items || []; if (!it.length) return 0; const g = {}; it.forEach(d => { for (const kk in d.give) g[kk] = (g[kk] || 0) + d.give[kk]; }); b.items = []; giveItems(g, tc.x, tc.y); if (!SIM) SND.catch(); return 1; }
  if (b.t === 'planter' && b.g >= 1) { const n = 2 + (Math.random() < .4 ? 1 : 0); b.g = 0; const got = addRes('veg', n); S.stat.harvest += got; S.xp += 3; checkLevel(); if (!SIM) { SND.pop(); floats.push({ x: tc.x, y: tc.y - 14, k: 'veg', n: got, t: 0 }); } return n; }
  return 0;
}

// ================= 升級與任務 =================
const xpNeed = lv => 20 + lv * lv * 10;
function checkLevel() {
  while (S.lv < 12 && S.xp >= xpNeed(S.lv)) {
    S.xp -= xpNeed(S.lv); S.lv++;
    if (!SIM) {
      const un = BORDER.filter(t => BLD[t].lv === S.lv).map(t => BLD[t].name);
      SND.level(); toast('升到 ' + S.lv + ' 級！' + (un.length ? '可以蓋：' + un.join('、') : '木筏可以再加大'));
      chars.forEach(c => c.cheer = 1.5);
    }
  }
  if (S.lv >= 12) S.xp = Math.min(S.xp, xpNeed(12));
}
const Q = [
  { t: '點漂來的木頭，把它勾上來', ic: 'wood', f: () => [S.stat.wood, 3], r: { plastic: 2 } },
  { t: '撈到 3 個塑膠', ic: 'plastic', f: () => [S.stat.plastic, 3], r: { wood: 2 } },
  { t: '點木筏旁邊的海，加一塊木板', ic: 'wood', f: () => [S.tiles.length - 4, 1], r: { wood: 3 } },
  { t: '點木板，蓋一個集水器', ic: 'catcher', f: () => [builtN('catcher'), 1], r: { plastic: 2 } },
  { t: '集水器滿了點一下，收 2 瓶清水', ic: 'water', f: () => [S.stat.water, 2], r: { coco: 2 } },
  { t: '把木筏加到 8 塊', ic: 'wood', f: () => [S.tiles.length, 8], r: { leaf: 3, cloth: 1 } },
  { t: '升到 2 級，蓋一張床', ic: 'bed', f: () => [builtN('bed'), 1], r: { cloth: 1 } },
  { t: '點落海的人，用救生圈救他', ic: 'ring', f: () => [S.stat.rescued, 1], r: { wood: 4 } },
  { t: '點夥伴，看看他能做什麼', ic: 'person', f: () => [S.seenMate ? 1 : 0, 1], r: { plastic: 2 } },
  { t: '在木筏邊邊蓋一個撈網', ic: 'net', f: () => [builtN('net'), 1], r: { wood: 3 } },
  { t: '蓋烤架，再蓋釣魚台（3 級）', ic: 'fishspot', f: () => [builtN('grill') + builtN('fishspot'), 2], r: { plastic: 3 } },
  { t: '讓夥伴去釣魚，烤 3 條魚', ic: 'cfish', f: () => [S.stat.cooked, 3], r: { wood: 4, leaf: 2 } },
  { t: '升到 4 級，蓋菜園', ic: 'planter', f: () => [builtN('planter'), 1], r: { water: 3 } },
  { t: '收成 4 個蔬菜', ic: 'veg', f: () => [S.stat.harvest, 4], r: { cloth: 2 } },
  { t: '把木筏加到 16 塊', ic: 'wood', f: () => [S.tiles.length, 16], r: { metal: 2 } },
  { t: '救起 3 位夥伴', ic: 'ring', f: () => [S.stat.rescued, 3], r: { wood: 6 } },
  { t: '撐過一場暴風雨', ic: 'drop', f: () => [S.stat.storms, 1], r: { metal: 2, cloth: 2 } },
  { t: '蓋一個儲物箱（5 級）', ic: 'chest', f: () => [builtN('chest'), 1], r: { plastic: 4 } },
  { t: '蓋瞭望台（6 級）', ic: 'lookout', f: () => [builtN('lookout'), 1], r: { metal: 2 } },
  { t: '在上面那格有木板的地方蓋樓梯', ic: 'stairs', f: () => [builtN('stairs'), 1], r: { wood: 6 } },
  { t: '點「看二樓」，把二樓加到 4 塊', ic: 'wood', f: () => [S.tiles2.length, 4], r: { metal: 2 } },
  { t: '在二樓蓋一間小屋', ic: 'room', f: () => [builtN('room'), 1], r: { cloth: 3 } },
  { t: '把木筏加到 30 塊', ic: 'wood', f: () => [S.tiles.length, 30], r: { cloth: 3, metal: 2 } },
  { t: '在二樓蓋涼棚給大家休息（7 級）', ic: 'awning', f: () => [builtN('awning'), 1], r: { leaf: 4, cloth: 2 } },
  { t: '救起 5 位夥伴', ic: 'ring', f: () => [S.stat.rescued, 5], r: { wood: 8 } },
  { t: '升起船帆（7 級）', ic: 'sail', f: () => [builtN('sail'), 1], r: { metal: 3 } },
  { t: '蓋風車，讓旁邊的東西變快（8 級）', ic: 'windmill', f: () => [builtN('windmill'), 1], r: { cloth: 4 } },
  { t: '在二樓蓋大水塔（8 級）', ic: 'tank', f: () => [builtN('tank'), 1], r: { plastic: 6 } },
  { t: '把木筏加到 50 塊', ic: 'wood', f: () => [S.tiles.length, 50], r: { metal: 4 } },
  { t: '把二樓加到 16 塊', ic: 'wood', f: () => [S.tiles2.length, 16], r: { metal: 5 } },
  { t: '救起全部 8 位夥伴', ic: 'ring', f: () => [S.stat.rescued, 8], r: { metal: 5 } },
  { t: '撐過 5 場暴風雨', ic: 'drop', f: () => [S.stat.storms, 5], r: { metal: 5 } },
  { t: '把木筏蓋滿 99 塊！', ic: 'star', f: () => [S.tiles.length, GW * GH], r: { metal: 9 } },
];
function builtN(t) { let n = 0; for (const k in S.bld) if (S.bld[k].t === t && S.bld[k].bp >= 1) n++; return n; }
let qFlash = 0;
function checkQuest() {
  if (S.q >= Q.length) return;
  const q = Q[S.q]; const [a, b] = q.f();
  if (a >= b) {
    S.q++; S.xp += 8 + S.q * 2;
    for (const k in q.r) addRes(k, q.r[k], true);
    if (!SIM) { qFlash = 1.2; SND.level(); toast('完成：' + q.t.replace(/，.*/, '') + '　獎勵 ' + Object.entries(q.r).map(([k, n]) => ITEMS[k].name + '×' + n).join(' ')); }
    checkLevel();
  }
}

// ================= 每一幀 =================
let camX = 0, camY = 0, camTX = null, camTY = null, viewTop = 60;
function update(dt) {
  gameT += dt; S.t += dt;
  // 需求
  const np = S.ps.length;
  S.need.food = Math.max(0, S.need.food - dt * (100 / 260) * (1 + .55 * np));
  S.need.water = Math.max(0, S.need.water - dt * (100 / 220) * (1 + .55 * np));
  if (S.need.food <= 68) { for (const k of ['cfish', 'veg', 'coco']) if (S.res[k] > 0) { S.res[k]--; S.need.food = Math.min(100, S.need.food + FOODS[k]); break; } }
  if (S.need.water <= 68 && S.res.water > 0) { S.res.water--; S.need.water = Math.min(100, S.need.water + 30); }
  // 暴風雨
  if (S.lv >= 3 && S.stat.rescued >= 1) {
    if (stormT > 0) {
      stormT -= dt; storm = Math.min(1, storm + dt / 3);
      if (!S.crackDone && stormT < 18) { S.crackDone = 1; crackSome(); }
      if (!SIM && Math.random() < dt * .25) { flash = 1; setTimeout(() => SND.thunder(), 200); }
      if (stormT <= 0) { S.stat.storms++; S.stormIn = rnd(260, 360); if (!SIM) toast('暴風雨過去了！大家都平安'); }
    } else {
      storm = Math.max(0, storm - dt / 4);
      if (!SIM) { S.stormIn -= dt; if (S.stormIn < 10 && !S.warned) { S.warned = 1; toast('天空變暗了……暴風雨要來了！'); } if (S.stormIn <= 0) { stormT = 38; S.crackDone = 0; S.warned = 0; } }
    }
  }
  // 漂流物
  spawnT -= dt; if (spawnT <= 0) { spawnT = spawnRate() * rnd(.6, 1.4); if (debris.length < 16) spawnDebris(); }
  const bx = raftBox(), rcx = (bx.x0 + bx.x1) / 2;
  const floatMove = (o, dt, sp) => {
    o.ph += dt;
    const nx = o.x + (o.vx || 0) * dt, ny = o.y + sp * dt;
    const k1 = tileOf(nx, ny + 4); const [i, j] = unkey(k1);
    if (isRaft(i, j) || isGhost(i, j)) { o.x += (o.x < rcx ? -1 : 1) * 14 * dt; o.stuck += dt; }
    else { o.x = nx; o.y = ny; }
  };
  for (const d of debris) {
    if (d.hooked || d.net) continue;
    floatMove(d, dt, CURRENT * (1 + storm * .6));
    // 撈網
    const ck = tileOf(d.x, d.y);
    for (const k in S.bld) {
      const b = S.bld[k]; if (b.t !== 'net' || b.bp < 1 || S.cracks[k]) continue; const wd = waterDir(k); if (!wd) continue;
      const [i, j] = unkey(k); if (ck === key(i + wd[0], j + wd[1]) && (b.items || (b.items = [])).length < 5 && !d.claim) { b.items.push({ k: d.k, give: d.give }); d.gone = true; if (!SIM) SND.pop(); break; }
    }
    if (d.y > camY + H + 20 || d.stuck > 10) d.gone = true;
  }
  debris = debris.filter(d => !d.gone);
  // 落海的人
  if (S.lv >= 2 || builtN('bed')) {
    survT -= dt * (countB('lookout') ? 1.5 : 1);
    const needNow = S.ps.length < 8 && bedCount() > S.ps.length && !survivors.length;
    if (needNow && survT > 12) survT = Math.min(survT, rnd(6, 12));
    if (survT <= 0 && !SIM) { survT = rnd(90, 150); if (S.ps.length + survivors.length < 8) spawnSurvivor(); }
  }
  for (const s of survivors) {
    if (s.pulled) continue; floatMove(s, dt, CURRENT * .55);
    if (s.y > camY + H + 20 || s.stuck > 14) { s.gone = true; if (!SIM) toast('沒救到……下次漂過來要快點喔'); }
  }
  survivors = survivors.filter(s => !s.gone);
  // 鉤子
  for (const h of hooks) {
    h.t += dt;
    if (h.st === 'fly') {
      const tg = h.target; if (tg && !tg.gone) { h.tx = tg.x; h.ty = tg.y; }
      const dx = h.tx - h.x, dy = h.ty - h.y, d = Math.hypot(dx, dy), sp = 170 * dt;
      if (d <= sp) {
        h.x = h.tx; h.y = h.ty; h.st = 'back';
        if (tg && !tg.gone && Math.hypot(tg.x - h.x, tg.y - h.y) < 10) { h.got = tg; tg.hooked = true; if (!SIM) SND.splash(); }
      } else { h.x += dx / d * sp; h.y += dy / d * sp; }
    } else {
      const c = h.c, ex = c.x, ey = c.y - 10 - c.h; const dx = ex - h.x, dy = ey - h.y, d = Math.hypot(dx, dy), sp = (h.got ? (h.kind === 'ring' ? 40 : 70) : 140) * dt;
      if (d <= sp || d < 6) {
        h.done = true;
        if (h.got) {
          h.got.gone = true;
          if (h.kind === 'ring') rescue(h.got, c);
          else { giveItems(h.got.give, c.x, c.y); if (!SIM) SND.catch(); }
        }
        if (c.task && (c.task.k === 'hook' || c.task.k === 'rescue')) { if (!h.got && c.task.k === 'rescue') { c.task.thrown = false; } else c.task.done = true; }
      } else { h.x += dx / d * sp; h.y += dy / d * sp; if (h.got) { h.got.x = h.x; h.got.y = h.y; } }
    }
  }
  hooks = hooks.filter(h => !h.done);
  debris = debris.filter(d => !d.gone); survivors = survivors.filter(s => !s.gone);
  // 建築
  for (const k in S.bld) {
    const b = S.bld[k]; if (b.bp < 1 || S.cracks[k]) continue;
    if (isCatch(b.t)) b.w = Math.min(capW(b.t), (b.w || 0) + dt / 32 * (b.t === 'tank' ? 1.6 : 1) * (1 + storm * 4) * nearWind(k));
    if (b.t === 'planter') { if (b.wet > 0) { b.wet -= dt; b.g = Math.min(1, (b.g || 0) + dt / 45 * nearWind(k)); } }
  }
  // 角色
  for (const c of chars) { updateChar(c, dt); if (c.cheer > 0) c.cheer -= dt; }
  separate();
  checkQuest();
  // 效果
  for (const f of fx) f.t += dt; fx = fx.filter(f => f.t < 1);
  for (const f of floats) f.t += dt; floats = floats.filter(f => f.t < 1.4);
  // 海鷗
  birdT -= dt; if (birdT <= 0 && !SIM) { birdT = rnd(10, 22); const lr = Math.random() < .5; birds.push({ x: lr ? camX - 10 : camX + W + 10, y: camY + rnd(40, H - 60), vx: lr ? 22 : -22, t: 0 }); }
  for (const b of birds) { b.x += b.vx * dt; b.t += dt; } birds = birds.filter(b => b.t < 20);
}
function separate() {
  for (let i = 0; i < chars.length; i++) for (let j = i + 1; j < chars.length; j++) {
    const a = chars[i], b = chars[j]; if (Math.abs(a.h - b.h) > 4 || a.hidden || b.hidden) continue; const dx = b.x - a.x, dy = b.y - a.y, d = Math.hypot(dx, dy);
    if (d < 6 && d > 0.01) { const push = (6 - d) / 2 * .3; const ax = a.path.length ? 0 : 1, bx = b.path.length ? 0 : 1; a.x -= dx / d * push * ax; a.y -= dy / d * push * ax; b.x += dx / d * push * bx; b.y += dy / d * push * bx; }
  }
}
function crackSome() {
  const edges = S.tiles.filter(k => waterDir(k) && !S.cracks[k]); const n = Math.min(edges.length, 1 + Math.floor(S.tiles.length / 20));
  for (let i = 0; i < n; i++) { const k = edges.splice(Math.floor(Math.random() * edges.length), 1)[0]; S.cracks[k] = 1; }
  if (!SIM && n) toast('大浪把木板打裂了！點裂掉的木板修好它');
}
function rescue(sv, c) {
  const m = MATES[sv.mi];
  const job = m.fav === 'fish' && !builtN('fishspot') ? 'hook' : m.fav === 'farm' && !builtN('planter') ? 'hook' : m.fav === 'cook' && !builtN('grill') ? 'hook' : m.fav;
  S.ps.push({ mi: sv.mi, job }); S.stat.rescued++; S.xp += 15; checkLevel();
  const nc = makeChar(false, sv.mi, ctile(c)); nc.x = c.x + 3; nc.y = c.y; nc.h = c.h; nc.cheer = 2; chars.push(nc);
  if (!SIM) { SND.level(); showMateCard(sv.mi, true); }
}

// ================= 繪圖 =================
let flash = 0;
const WATER = paint(64, 64, (r) => {
  const rand = mulberry(7);
  for (let i = 0; i < 28; i++) { const x = Math.floor(rand() * 64), y = Math.floor(rand() * 64), w = 2 + Math.floor(rand() * 4); r(x, y, w, 1, 'rgba(255,255,255,.16)'); r(x + 1, y - 1, Math.max(1, w - 2), 1, 'rgba(255,255,255,.09)'); }
  for (let i = 0; i < 18; i++) { const x = Math.floor(rand() * 64), y = Math.floor(rand() * 64); r(x, y, 3, 1, 'rgba(10,40,110,.18)'); }
});
const WATER2 = paint(64, 64, (r) => {
  const rand = mulberry(11);
  for (let i = 0; i < 14; i++) { const x = Math.floor(rand() * 64), y = Math.floor(rand() * 64), w = 3 + Math.floor(rand() * 5); r(x, y, w, 1, 'rgba(160,220,255,.22)'); }
});
function mulberry(a) { return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
const PLANK = [0, 1, 2, 3].map(v => paint(16, 16, r => {
  const rand = mulberry(v * 31 + 5);
  for (let row = 0; row < 4; row++) {
    const y = row * 4, cols = ['#d9a46c', '#cf9a62', '#e0ad75', '#d39e66'], c = cols[(row + v) % 4];
    r(0, y, 16, 4, c); r(0, y, 16, 1, shade(c, 1.12)); r(0, y + 3, 16, 1, '#7a4a28');
    const cut = 3 + Math.floor(rand() * 10); r(cut, y, 1, 3, '#8a5530');
    if (rand() < .5) r(Math.floor(rand() * 14) + 1, y + 1, 2, 1, shade(c, .85));
    r(1, y + 1, 1, 1, '#6c7885'); r(14, y + 1, 1, 1, '#6c7885');
  }
}));
function wx(x) { return Math.round(x - camX); }
function wy(y) { return Math.round(y - camY); }
function drawWater() {
  const deep = storm > 0 ? lerpCol('#2f86d6', '#1d4a7a', storm) : '#2f86d6';
  L.fillStyle = deep; L.fillRect(0, 0, W, H);
  const off = (gameT * CURRENT * (1 + storm * .6));
  const ox = -((camX % 64) + 64) % 64, oy = (((off - camY) % 64) + 64) % 64 - 64;
  for (let x = ox - 64; x < W + 64; x += 64) for (let y = oy; y < H + 64; y += 64) L.drawImage(WATER, x, y);
  const sw = Math.round(Math.sin(gameT * .7) * 3);
  const oy2 = (((off * .8 - camY) % 64) + 64) % 64 - 64;
  for (let x = ox - 64 + sw; x < W + 64; x += 64) for (let y = oy2; y < H + 64; y += 64) L.drawImage(WATER2, x + 20, y + 30);
  // 閃光
  const rand = mulberry(Math.floor(gameT * 2));
  L.fillStyle = 'rgba(255,255,255,.7)';
  for (let i = 0; i < 6; i++) { L.fillRect(Math.floor(rand() * W), Math.floor(rand() * H), 1, 1); }
}
function lerpCol(a, b, t) {
  const pa = parseInt(a.slice(1), 16), pb = parseInt(b.slice(1), 16);
  const r = Math.round((pa >> 16) * (1 - t) + (pb >> 16) * t), g = Math.round(((pa >> 8) & 255) * (1 - t) + ((pb >> 8) & 255) * t), bb = Math.round((pa & 255) * (1 - t) + (pb & 255) * t);
  return `rgb(${r},${g},${bb})`;
}
function drawRaft(bob) {
  const all = S.tiles;
  // 水下陰影、浮筒和浪花
  for (const k of all) {
    const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob;
    L.fillStyle = 'rgba(10,40,90,.35)'; L.fillRect(x - 1, y + 2, T + 2, T + 3);
  }
  for (const k of all) {
    const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob;
    const h = (i * 7 + j * 13) % 4;
    L.drawImage(PLANK[h], x, y);
    if (!isRaft(i - 1, j)) { L.fillStyle = '#8a5530'; L.fillRect(x, y, 1, T); }
    if (!isRaft(i + 1, j)) { L.fillStyle = '#6b4126'; L.fillRect(x + T - 1, y, 1, T); }
    if (!isRaft(i, j - 1)) { L.fillStyle = '#f2c48e'; L.fillRect(x, y, T, 1); }
  }
  // 前面（南邊）的側面：木樑和藍色浮桶
  for (const k of all) {
    const [i, j] = unkey(k); if (isRaft(i, j + 1)) continue;
    const x = wx(i * T), y = wy(j * T + T) + bob;
    L.fillStyle = '#7a4a28'; L.fillRect(x, y, T, 2); L.fillStyle = '#5e3820'; L.fillRect(x, y + 2, T, 1);
    for (let b = 0; b < 2; b++) {
      const bx2 = x + 1 + b * 8, by = y + 3 + ((Math.floor(gameT * 1.5 + i + b) % 2));
      L.fillStyle = '#22549e'; L.fillRect(bx2, by, 6, 3); L.fillStyle = '#3b7dd8'; L.fillRect(bx2, by, 6, 2); L.fillStyle = '#86c8ff'; L.fillRect(bx2 + 1, by, 2, 1);
    }
  }
  // 浪花
  L.fillStyle = 'rgba(235,250,255,.85)';
  for (const k of all) {
    const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob;
    const ph = Math.floor(gameT * 3 + i * 3 + j * 5);
    if (!isRaft(i, j - 1)) for (let p = 0; p < 16; p += 3) if ((ph + p) % 5 < 3) L.fillRect(x + p, y - 2 - ((ph + p) % 2), 2, 1);
    if (!isRaft(i - 1, j)) for (let p = 0; p < 16; p += 4) if ((ph + p) % 4 < 2) L.fillRect(x - 2, y + p + 1, 1, 2);
    if (!isRaft(i + 1, j)) for (let p = 0; p < 16; p += 4) if ((ph + p + 1) % 4 < 2) L.fillRect(x + T + 1, y + p + 1, 1, 2);
    if (!isRaft(i, j + 1)) for (let p = 0; p < 16; p += 3) if ((ph + p) % 4 < 2) L.fillRect(x + p, y + T + 7, 2, 1);
  }
  // 裂痕
  for (const k in S.cracks) {
    const [i, j] = unkey(k); if (!isRaft(i, j)) continue; const x = wx(i * T), y = wy(j * T) + bob;
    L.fillStyle = '#2b1d14'; [[3, 3], [4, 4], [5, 4], [6, 5], [7, 6], [7, 7], [8, 8], [9, 8], [10, 9], [11, 10], [6, 6], [5, 7], [4, 8], [11, 11], [12, 12]].forEach(([a, b]) => L.fillRect(x + a, y + b, 1, 1));
    if (Math.floor(gameT * 3) % 2) { L.drawImage(ICSPR.excl, x + 6, y - 4); }
  }
  // 蓋到一半的木板
  // 二樓底下的影子
  L.fillStyle = 'rgba(40,20,5,.22)';
  for (const k of S.tiles2) { const [i, j] = unkey(k); L.fillRect(wx(i * T), wy(j * T) + bob, T, T); }
  for (const k in S.ghost) {
    if (is2(k)) continue;
    const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob;
    L.globalAlpha = .35 + S.ghost[k] * .5; L.drawImage(PLANK[0], x, y); L.globalAlpha = 1;
    L.fillStyle = '#2b1d14'; L.fillRect(x + 2, y + 13, 12, 2); L.fillStyle = '#7bd34a'; L.fillRect(x + 2, y + 13, Math.round(12 * S.ghost[k]), 2);
  }
}
function drawItem(k, x, y, ph, submerge) {
  const im = k === 'barrel' ? BARREL : k === 'crate' ? CRATE : ISPR[k];
  const bobY = Math.round(Math.sin(ph * 2) * 1);
  const X = wx(x) - (im.width >> 1), Y = wy(y) - im.height + 3 + bobY;
  L.fillStyle = 'rgba(10,40,90,.3)'; L.fillRect(X + 1, wy(y) + 2, im.width - 2, 2);
  L.drawImage(im, X, Y);
  if (submerge) { L.fillStyle = 'rgba(60,150,230,.55)'; L.fillRect(X, wy(y) + 1 + bobY, im.width, 3); }
  L.fillStyle = 'rgba(235,250,255,.8)'; const f = Math.floor(ph * 3) % 2;
  L.fillRect(X - 1 - f, wy(y) + 1 + bobY, 2, 1); L.fillRect(X + im.width - 1 + f, wy(y) + 1 + bobY, 2, 1);
}
const BARREL = outline(paint(10, 12, r => { r(0, 0, 10, 12, '#e2493a'); r(0, 0, 10, 2, '#a32c2a'); r(1, 0, 8, 1, '#ff8a6a'); r(0, 4, 10, 1, '#a32c2a'); r(0, 9, 10, 1, '#a32c2a'); r(1, 2, 1, 9, '#ff8a6a'); r(8, 2, 2, 10, '#b83a2a'); }));
const CRATE = outline(paint(12, 11, r => { r(0, 0, 12, 11, '#c0844e'); r(0, 0, 12, 1, '#e6b27a'); r(0, 5, 12, 1, '#8a5530'); r(0, 10, 12, 1, '#8a5530'); r(1, 1, 1, 9, '#8a5530'); r(10, 1, 1, 9, '#8a5530'); for (let i = 0; i < 8; i++) r(2 + i, 1 + Math.floor(i * 9 / 8), 1, 1, '#8a5530'); r(5, 3, 2, 2, '#ffd23f'); }));
function drawBuilding(k, b, bob) {
  const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob - (is2(k) ? FH : 0), bot = y + T;
  const im = b.t === 'room' ? ROOMS[(i * 3 + j * 5) % ROOMS.length] : BSPR[b.t];
  const bp = b.bp;
  if (bp < 1) {
    // 鷹架
    L.globalAlpha = .45; if (im) L.drawImage(im, x + 8 - (im.width >> 1), bot - im.height + 1); L.globalAlpha = 1;
    L.fillStyle = '#8a5530'; L.fillRect(x + 1, bot - 14, 1, 13); L.fillRect(x + 14, bot - 14, 1, 13); L.fillRect(x + 1, bot - 14, 14, 1); L.fillRect(x + 1, bot - 8, 14, 1);
    L.fillStyle = '#2b1d14'; L.fillRect(x + 2, bot - 3, 12, 2); L.fillStyle = '#7bd34a'; L.fillRect(x + 2, bot - 3, Math.round(12 * bp), 2);
    return;
  }
  const t = gameT, cracked = !!S.cracks[k];
  switch (b.t) {
    case 'net': {
      const wd = waterDir(k) || [0, -1]; const it = b.items || [];
      const nx = x + wd[0] * 12, ny = y + wd[1] * 12;
      L.fillStyle = '#8a5530';
      if (wd[1] !== 0) { const yy = wd[1] < 0 ? y - 10 : y + T; L.fillRect(x + 1, Math.min(yy, y), 2, 14); L.fillRect(x + 13, Math.min(yy, y), 2, 14); L.fillStyle = 'rgba(239,227,198,.9)'; for (let xx = 3; xx < 13; xx += 3) L.fillRect(x + xx, yy, 1, 10); for (let yy2 = 0; yy2 < 10; yy2 += 3) L.fillRect(x + 3, yy + yy2, 10, 1); L.fillStyle = '#c0844e'; L.fillRect(x + 1, wd[1] < 0 ? yy : yy + 9, 14, 1); }
      else { const xx = wd[0] < 0 ? x - 10 : x + T; L.fillRect(Math.min(xx, x), y + 2, 14, 2); L.fillRect(Math.min(xx, x), y + 13, 14, 2); L.fillStyle = 'rgba(239,227,198,.9)'; for (let yy = 4; yy < 13; yy += 3) L.fillRect(xx, y + yy, 10, 1); for (let x2 = 0; x2 < 10; x2 += 3) L.fillRect(xx + x2, y + 4, 1, 9); }
      it.slice(0, 5).forEach((d, n) => { const im2 = d.k === 'barrel' ? BARREL : d.k === 'crate' ? CRATE : ISPR[d.k]; L.drawImage(im2, nx + 2 + (n % 3) * 4 - 2, ny + 2 + Math.floor(n / 3) * 4 - 2, Math.min(10, im2.width), Math.min(9, im2.height)); });
      if (it.length >= 3) bubble(x + 8, y - 10, 'bag', it.length >= 5);
      break;
    }
    case 'fishspot': {
      const wd = waterDir(k) || [0, -1];
      L.fillStyle = '#c0844e';
      if (wd[1] !== 0) { const yy = wd[1] < 0 ? y - 7 : y + T; L.fillRect(x + 3, yy, 10, 7); L.fillStyle = '#8a5530'; L.fillRect(x + 3, yy + (wd[1] < 0 ? 0 : 6), 10, 1); L.fillRect(x + 3, yy, 1, 7); L.fillRect(x + 12, yy, 1, 7); }
      else { const xx = wd[0] < 0 ? x - 7 : x + T; L.fillRect(xx, y + 3, 7, 10); L.fillStyle = '#8a5530'; L.fillRect(xx, y + 3, 7, 1); L.fillRect(xx, y + 12, 7, 1); }
      L.drawImage(im, x - 1, bot - im.height + 1);
      break;
    }
    case 'windmill': {
      L.drawImage(im, x - 1, bot - im.height + 1);
      const cx = x + 8, cy = bot - 32; const a = t * 2.2;
      for (let q = 0; q < 4; q++) {
        const an = a + q * Math.PI / 2, ca = Math.cos(an), sa = Math.sin(an);
        for (let s = 2; s < 11; s++) { const px = Math.round(cx + ca * s), py = Math.round(cy + sa * s * .9); L.fillStyle = '#2b1d14'; L.fillRect(px - 1, py - 1, 3, 3); }
        for (let s = 2; s < 11; s++) { const px = Math.round(cx + ca * s), py = Math.round(cy + sa * s * .9); L.fillStyle = s > 4 ? '#efe3c6' : '#c0844e'; L.fillRect(px, py, 1 + (s > 4 ? 1 : 0), 1 + (s > 4 ? 1 : 0)); }
      }
      L.fillStyle = '#ffd23f'; L.fillRect(cx - 1, cy - 1, 2, 2);
      break;
    }
    default:
      if (im) L.drawImage(im, x + 8 - (im.width >> 1), bot - im.height + 1);
  }
  if (cracked) { L.globalAlpha = .35; L.fillStyle = '#000'; L.fillRect(x, y, T, T); L.globalAlpha = 1; }
  if (b.t === 'tank') {
    const lvl = Math.floor(b.w || 0);
    for (let n = 0; n < 5; n++) { L.fillStyle = n < lvl / 2 ? '#bff0ff' : '#1d4a8a'; L.fillRect(x + 5 + n * 2, bot - 26, 1, 2); }
    if (lvl >= 1) bubble(x + 8, bot - 33, 'drop', lvl >= 10);
  }
  if (b.t === 'room') {
    const n = chars.filter(o => o.task && o.task.k === 'rest' && o.task.bk === k && o.hidden).length;
    if (n) { bubble(x + 8, bot - 26, 'zz', false); L.fillStyle = '#fff6c8'; L.fillRect(x + 10, bot - 14, 3, 3); }
  }
  if (b.t === 'catcher') {
    const w = b.w || 0, lvl = Math.floor(w);
    L.fillStyle = '#9ad8ff'; L.fillRect(x + 6, bot - 24 + 8 - 0, 4, 0);
    // 桶子旁邊的刻度
    for (let n = 0; n < 5; n++) { L.fillStyle = n < lvl ? '#bff0ff' : '#1d4a8a'; L.fillRect(x + 13, bot - 4 - n * 3, 2, 2); }
    if (storm > .3 && Math.floor(t * 6) % 2) { L.fillStyle = '#bff0ff'; L.fillRect(x + 8, bot - 17, 1, 2); }
    if (lvl >= 1) bubble(x + 8, bot - 30, 'drop', lvl >= 5);
  }
  if (b.t === 'grill') {
    const cook = b.cooking >= 0 && chars.some(c => c.task && c.task.k === 'cook' && c.task.bk === k && c.task.arrived);
    if (cook) {
      for (let n = 0; n < 4; n++) { const f = (Math.floor(t * 10) + n) % 3; L.fillStyle = f === 0 ? '#ffd23f' : f === 1 ? '#f39030' : '#e2493a'; L.fillRect(x + 5 + n * 2, bot - 5 - f, 2, 2 + f); }
      L.drawImage(ISPR.fish, x + 2, bot - 15); if (b.cooking > .5) L.drawImage(ISPR.cfish, x + 2, bot - 15);
      for (let n = 0; n < 3; n++) { const sy = (t * 10 + n * 6) % 16; L.fillStyle = `rgba(230,230,230,${.6 - sy / 30})`; L.fillRect(x + 6 + Math.round(Math.sin(t * 3 + n) * 2), bot - 16 - sy, 2, 2); }
    } else { L.fillStyle = '#5a2a14'; L.fillRect(x + 6, bot - 4, 4, 1); }
  }
  if (b.t === 'planter') {
    if (b.wet > 0) { L.fillStyle = '#3e2414'; L.fillRect(x + 2, bot - 8, 12, 3); }
    const g = b.g || 0;
    [3, 8, 12].forEach((px, n) => {
      const X = x + px, Y = bot - 9;
      if (g < .25) { L.fillStyle = '#5cbf4a'; L.fillRect(X, Y - 1, 1, 2); L.fillRect(X + 1, Y - 2, 1, 1); }
      else if (g < .6) { L.fillStyle = '#2f8a3a'; L.fillRect(X, Y - 4, 1, 4); L.fillStyle = '#5cbf4a'; L.fillRect(X - 2, Y - 4, 2, 2); L.fillRect(X + 1, Y - 5, 2, 2); }
      else {
        L.fillStyle = '#2f8a3a'; L.fillRect(X, Y - 6, 1, 6); L.fillStyle = '#5cbf4a'; L.fillRect(X - 2, Y - 5, 2, 2); L.fillRect(X + 1, Y - 7, 2, 2); L.fillRect(X - 1, Y - 8, 3, 2);
        if (g >= 1) { L.fillStyle = '#2b1d14'; L.fillRect(X - 2, Y - 4, 4, 4); L.fillStyle = n === 1 ? '#ffd23f' : '#e2493a'; L.fillRect(X - 1, Y - 3, 3, 3); L.fillStyle = '#fff'; L.fillRect(X - 1, Y - 3, 1, 1); }
      }
    });
    if (g >= 1) bubble(x + 8, bot - 26, 'star', true); else if (!(b.wet > 0)) bubble(x + 8, bot - 24, 'drop', false, true);
  }
  if (b.t === 'lantern' && storm > .2) { L.fillStyle = `rgba(255,220,120,${.25 * storm})`; L.fillRect(x + 2, bot - 22, 14, 12); }
  if (b.t === 'sail' || b.t === 'lookout') {
    const fx2 = x + (b.t === 'sail' ? 10 : 8), fy = bot - im.height + (b.t === 'sail' ? 1 : 1);
    for (let n = 0; n < 6; n++) { L.fillStyle = n < 3 ? '#3cc4b4' : '#ffd23f'; L.fillRect(fx2 + 1 + n, fy + Math.round(Math.sin(t * 6 + n * .8)), 1, 3); }
  }
  if (b.t === 'bed') {
    const occ = S.ps.length; // 有人住就畫枕頭上的小圖
  }
}
function bubble(x, y, ic, big, pale) {
  const im = ic === 'bag' || ic === 'drop' || ic === 'star' || ic === 'excl' ? ICSPR[ic] : (ISPR[ic] || ICSPR[ic]);
  const bb = Math.round(Math.sin(gameT * 4) * (big ? 1.5 : .5));
  const w = im.width + 4, h = im.height + 4, X = Math.round(x - w / 2), Y = Math.round(y - h + bb);
  L.globalAlpha = pale ? .65 : 1;
  L.fillStyle = '#2b1d14'; L.fillRect(X - 1, Y, w + 2, h); L.fillRect(X, Y - 1, w, h + 2);
  L.fillStyle = big ? '#fff3a8' : '#ffffff'; L.fillRect(X, Y, w, h);
  L.fillStyle = '#2b1d14'; L.fillRect(Math.round(x) - 1, Y + h + 1, 3, 1); L.fillRect(Math.round(x), Y + h + 2, 1, 1);
  L.fillStyle = big ? '#fff3a8' : '#ffffff'; L.fillRect(Math.round(x) - 1, Y + h, 3, 1); L.fillRect(Math.round(x), Y + h + 1, 1, 1);
  L.drawImage(im, X + 2, Y + 2);
  L.globalAlpha = 1;
}
function drawChar(c, bob) {
  if (c.hidden) return;
  const fr = c.pose === 'walk' ? Math.floor(c.anim) % 4 : 0;
  let pose = c.pose; if (pose === 'idle' && (S.need.food < 15 || S.need.water < 15)) pose = 'sad';
  if (pose === 'work' && Math.floor(c.anim) % 2 && c.task && (c.task.k === 'build' || c.task.k === 'repair')) pose = 'throw';
  if (c.cheer > 0 && !c.path.length && (!c.task || c.task.k === 'watch' || c.task.k === 'wait')) pose = 'cheer';
  const im = charSpr(c.look, c.dir, fr, pose === 'sad' ? 'sad' : pose);
  const X = wx(c.x) - 8, Y = wy(c.y) - 23 + bob - Math.round(c.h) + (pose === 'sit' ? 2 : 0);
  const sy0 = wy(c.y) + bob - Math.round(c.h); L.fillStyle = 'rgba(40,20,10,.28)'; L.fillRect(wx(c.x) - 4, sy0 - 1, 8, 2); L.fillRect(wx(c.x) - 3, sy0 + 1, 6, 1);
  if (c.dir === 2 && c.flip) { L.save(); L.translate(X + 16, Y); L.scale(-1, 1); L.drawImage(im, 0, 0); L.restore(); }
  else L.drawImage(im, X, Y);
  // 拿的工具
  const t = c.task, hx = c.dir === 2 ? (c.flip ? X + 3 : X + 13) : X + 11, hy = Y + 15;
  if (t && t.arrived && !c.path.length) {
    if (t.k === 'fish' || ((t.k === 'hook' || t.k === 'rescue') && t.thrown)) {
      const wd = t.k === 'fish' ? (waterDir(t.bk) || [0, -1]) : null;
      if (t.k === 'fish') {
        const tipx = hx + wd[0] * 8 + (wd[1] !== 0 ? 3 : 0), tipy = hy - 8 + wd[1] * 4;
        L.fillStyle = '#5e3820'; line(hx, hy, tipx, tipy);
        const bx = wx(c.x) + wd[0] * 22, by = wy(c.y) + wd[1] * 22 - 2 + bob + (t.bite > 0 ? 2 : Math.round(Math.sin(gameT * 3)));
        L.fillStyle = 'rgba(255,255,255,.7)'; line(tipx, tipy, bx, by);
        L.fillStyle = '#e2493a'; L.fillRect(bx - 1, by - 1, 2, 2); L.fillStyle = '#fff'; L.fillRect(bx - 1, by - 2, 2, 1);
        if (t.bite > 0) { L.fillStyle = 'rgba(235,250,255,.9)'; L.fillRect(bx - 4, by + 1, 2, 1); L.fillRect(bx + 3, by + 1, 2, 1); }
      }
    }
    if (t.k === 'farm' && !(t.b.g >= 1)) { // 澆水壺
      const wx2 = hx + (c.dir === 2 ? (c.flip ? -3 : 1) : 0); L.fillStyle = '#2b1d14'; L.fillRect(wx2 - 1, hy - 1, 6, 5); L.fillStyle = '#3cc4b4'; L.fillRect(wx2, hy, 4, 3); L.fillRect(wx2 + 4, hy - 1, 2, 1);
      if (Math.floor(gameT * 6) % 2) { L.fillStyle = '#9ad8ff'; L.fillRect(wx2 + 6, hy + 1, 1, 1); L.fillRect(wx2 + 7, hy + 3, 1, 1); }
    }
    if (t.k === 'cook') { L.fillStyle = '#2b1d14'; L.fillRect(hx - 1, hy - 6, 1, 7); L.fillStyle = '#a9b5c1'; L.fillRect(hx - 2, hy - 7, 3, 2); }
    if ((t.k === 'build' || t.k === 'repair') && pose !== 'throw') { L.drawImage(ICSPR.hammer, hx - 3, hy - 6); }
  }
  // 頭上的小泡泡：正在做什麼
  if (!c.isP) {
    let ic = null;
    if (S.need.food < 15 || S.need.water < 15) ic = 'sad';
    else if (t && t.k === 'rest') ic = t.kind === 'room' ? null : 'heart';
    else if (t && t.k === 'chill') ic = 'heart';
    else if (t) ic = t.k === 'fish' ? 'rod' : t.k === 'cook' ? 'fire' : t.k === 'farm' ? (t.b && t.b.g >= 1 ? 'veg' : 'sprout') : (t.k === 'build' || t.k === 'repair') ? 'hammer' : t.k === 'collect' ? 'drop' : t.k === 'empty' ? 'bag' : t.k === 'watch' ? 'eye' : 'hook';
    if (c.cheer > 0) ic = 'heart';
    if (ic) smallBubble(wx(c.x), Y - 2, ic);
  }
}
function smallBubble(x, y, ic) {
  const im = ISPR[ic] && !ICSPR[ic] ? ISPR[ic] : ICSPR[ic];
  const s = im.width > 8 ? .6 : 1; const iw = Math.round(im.width * s), ih = Math.round(im.height * s);
  const w = Math.max(iw, 5) + 4, h = Math.max(ih, 5) + 4, X = Math.round(x - w / 2), Y = Math.round(y - h);
  L.fillStyle = 'rgba(43,29,20,.85)'; L.fillRect(X - 1, Y, w + 2, h); L.fillRect(X, Y - 1, w, h + 2);
  L.fillStyle = '#fff'; L.fillRect(X, Y, w, h);
  L.drawImage(im, X + Math.round((w - iw) / 2), Y + Math.round((h - ih) / 2), iw, ih);
}
function line(x0, y0, x1, y1) {
  x0 = Math.round(x0); y0 = Math.round(y0); x1 = Math.round(x1); y1 = Math.round(y1);
  const dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1; let e = dx + dy, n = 0;
  while (n++ < 400) { L.fillRect(x0, y0, 1, 1); if (x0 === x1 && y0 === y1) break; const e2 = 2 * e; if (e2 >= dy) { e += dy; x0 += sx; } if (e2 <= dx) { e += dx; y0 += sy; } }
}
function drawSurvivor(s) {
  const L2 = MATES[s.mi].look; const fr = Math.floor(gameT * 3) % 2;
  const im = charSpr(L2, 0, fr, 'swim');
  const X = wx(s.x) - 8, Y = wy(s.y) - 18 + Math.round(Math.sin(gameT * 2));
  // 抱著木桶
  L.drawImage(BARREL, wx(s.x) - 6, wy(s.y) - 6);
  L.save(); L.beginPath(); L.rect(X - 2, Y - 4, 20, 18); L.clip(); L.drawImage(im, X, Y); L.restore();
  L.fillStyle = 'rgba(60,150,230,.6)'; L.fillRect(X, Y + 14, 16, 3);
  L.fillStyle = 'rgba(235,250,255,.9)'; const f = Math.floor(gameT * 4) % 2; L.fillRect(X - 1 - f, Y + 14, 3, 1); L.fillRect(X + 14 + f, Y + 14, 3, 1);
  if (!s.pulled && !s.claim) bubble(wx(s.x), wy(s.y) - 20, 'excl', true);
}
function drawHook(h) {
  const c = h.c; const sx = wx(c.x) + (c.dir === 2 ? (c.flip ? -5 : 5) : 3), sy = wy(c.y) - 14;
  const ex = wx(h.x), ey = wy(h.y);
  // 下垂的繩子
  L.fillStyle = 'rgba(255,255,255,.75)';
  const mx = (sx + ex) / 2, my = (sy + ey) / 2 + 4;
  let px = sx, py = sy;
  for (let s = 1; s <= 10; s++) { const u = s / 10; const qx = (1 - u) * (1 - u) * sx + 2 * u * (1 - u) * mx + u * u * ex, qy = (1 - u) * (1 - u) * sy + 2 * u * (1 - u) * my + u * u * ey; line(px, py, qx, qy); px = qx; py = qy; }
  if (h.kind === 'ring') { L.drawImage(outline(ICSPR.ring), ex - 3, ey - 3); }
  else { L.fillStyle = '#2b1d14'; L.fillRect(ex - 2, ey - 2, 4, 4); L.fillStyle = '#e9f0f5'; L.fillRect(ex - 1, ey - 1, 2, 2); }
}
function drawFx(f) {
  const x = wx(f.x), y = wy(f.y);
  if (f.t < 0) return;
  if (f.k === 'spark') { L.fillStyle = f.t < .3 ? '#fff3a8' : '#ffd23f'; const r = Math.round(f.t * 8); L.fillRect(x - r, y, 1, 1); L.fillRect(x + r, y, 1, 1); L.fillRect(x, y - r, 1, 1); L.fillRect(x, y + r, 1, 1); }
  if (f.k === 'splash') { L.fillStyle = `rgba(235,250,255,${1 - f.t})`; const r = Math.round(2 + f.t * 8); for (let a = 0; a < 8; a++) { const an = a / 8 * Math.PI * 2; L.fillRect(x + Math.round(Math.cos(an) * r), y + Math.round(Math.sin(an) * r * .5) - Math.round(Math.sin(f.t * 3) * 3), 1, 1); } }
  if (f.k === 'drops') { L.fillStyle = '#9ad8ff'; for (let n = 0; n < 4; n++) L.fillRect(x - 4 + n * 3, y + Math.round(f.t * 10) + (n % 2) * 2, 1, 2); }
  if (f.k === 'fishjump') { const u = f.t, px = f.x + (f.tx - f.x) * u, py = f.y + (f.ty - f.y) * u - Math.sin(u * Math.PI) * 16; L.drawImage(ISPR.fish, wx(px) - 6, wy(py) - 3); }
}
function drawBird(b) {
  const x = wx(b.x), y = wy(b.y), fl = Math.floor(b.t * 6) % 2;
  L.fillStyle = 'rgba(10,40,90,.25)'; L.fillRect(x - 3, y + 26, 6, 1);
  L.fillStyle = '#2b1d14';
  const dir = b.vx > 0 ? 1 : -1;
  if (fl) { L.fillRect(x - 4, y - 1, 3, 1); L.fillRect(x + 2, y - 1, 3, 1); L.fillRect(x - 1, y, 3, 1); }
  else { L.fillRect(x - 4, y + 1, 3, 1); L.fillRect(x + 2, y + 1, 3, 1); L.fillRect(x - 1, y, 3, 1); }
  L.fillStyle = '#fff'; L.fillRect(x, y, 1, 1); L.fillStyle = '#f39030'; L.fillRect(x + dir, y, 1, 1);
}
let view = 2;
const PLANK2 = [0, 1, 2, 3].map(v => paint(16, 16, r => {
  const rand = mulberry(v * 17 + 3);
  for (let row = 0; row < 4; row++) {
    const y = row * 4, cols = ['#f2c68c', '#ecbc80', '#f6cc94', '#eec286'], c = cols[(row + v) % 4];
    r(0, y, 16, 4, c); r(0, y, 16, 1, shade(c, 1.1)); r(0, y + 3, 16, 1, '#8a5530');
    const cut = 2 + Math.floor(rand() * 12); r(cut, y, 1, 3, '#a06a3a');
  }
}));
function deckGhostOrTile(k) { return TS.has(k) || S.ghost[k] !== undefined; }
function drawDeck(k, bob) {
  const [i, j] = unkey(k); const x = wx(i * T), y = wy(j * T) + bob - FH;
  const has = (a, b) => TS.has(k2(a, b));
  const ghost = S.ghost[k] !== undefined;
  if (ghost) L.globalAlpha = .4 + S.ghost[k] * .5;
  L.drawImage(PLANK2[(i * 5 + j * 3) % 4], x, y);
  const OL = '#3a2010';
  if (!has(i - 1, j)) { L.fillStyle = OL; L.fillRect(x, y, 1, T); }
  if (!has(i + 1, j)) { L.fillStyle = OL; L.fillRect(x + T - 1, y, 1, T); }
  if (!has(i, j - 1)) { L.fillStyle = '#fff4d8'; L.fillRect(x, y, T, 1); }
  // 正面：下面暗暗的空間、橫樑和柱子
  if (!has(i, j + 1)) {
    L.fillStyle = 'rgba(25,12,4,.5)'; L.fillRect(x, y + T + 3, T, FH - 3);
    L.fillStyle = '#6b3f1e'; L.fillRect(x, y + T, T, 3); L.fillStyle = '#b87a44'; L.fillRect(x, y + T, T, 1); L.fillStyle = OL; L.fillRect(x, y + T + 3, T, 1);
    for (const px of [1, 12]) { L.fillStyle = OL; L.fillRect(x + px - 1, y + T + 3, 5, FH - 3); L.fillStyle = '#8a5530'; L.fillRect(x + px, y + T + 3, 3, FH - 3); L.fillStyle = '#c0844e'; L.fillRect(x + px, y + T + 3, 1, FH - 3); }
  }
  // 後面和旁邊的欄杆
  const rail = (rx, ry, rw, rh) => { L.fillStyle = OL; L.fillRect(rx - 1, ry - 1, rw + 2, rh + 2); L.fillStyle = '#d89a5a'; L.fillRect(rx, ry, rw, rh); };
  if (!has(i, j - 1)) { for (const px of [1, 7, 13]) rail(x + px, y - 6, 2, 6); rail(x, y - 7, T, 2); }
  if (!has(i - 1, j)) { rail(x, y - 7, 2, T); }
  if (!has(i + 1, j)) { rail(x + T - 2, y - 7, 2, T); }
  L.globalAlpha = 1;
  if (ghost) { L.fillStyle = '#2b1d14'; L.fillRect(x + 2, y + 13, 12, 2); L.fillStyle = '#7bd34a'; L.fillRect(x + 2, y + 13, Math.round(12 * S.ghost[k]), 2); }
}
function drawRail(k, bob) {
  const [i, j] = unkey(k); if (TS.has(k2(i, j + 1))) return;
  const st = S.bld[key(i, j + 1)]; if (st && st.t === 'stairs') return;
  const x = wx(i * T), y = wy(j * T) + bob - FH + T;
  const OL = '#3a2010'; const rail = (rx, ry, rw, rh) => { L.fillStyle = OL; L.fillRect(rx - 1, ry - 1, rw + 2, rh + 2); L.fillStyle = '#e8aa66'; L.fillRect(rx, ry, rw, rh); };
  for (const px of [1, 7, 13]) rail(x + px, y - 6, 2, 6); rail(x, y - 7, T, 2);
}
let rainDrops = [], shadows = [];
function drawShadows(dt) {
  while (shadows.length < 4) shadows.push({ x: camX + rnd(0, W), y: camY + rnd(0, H), vx: rnd(-6, 6), vy: rnd(-3, 3), n: rint(1, 3), t: 0 });
  L.fillStyle = 'rgba(15,50,110,.28)';
  for (const f of shadows) {
    f.t += 1 / 60; f.x += f.vx / 60; f.y += f.vy / 60 + Math.sin(f.t) * .02;
    for (let i = 0; i < f.n; i++) { const x = wx(f.x) + i * 7, y = wy(f.y) + (i % 2) * 4; L.fillRect(x, y, 5, 2); L.fillRect(x + 1, y - 1, 3, 1); L.fillRect(x + (f.vx > 0 ? -2 : 5), y, 2, 1); }
    if (f.x < camX - 40 || f.x > camX + W + 20 || f.y < camY - 20 || f.y > camY + H + 20 || f.t > 40) f.dead = true;
  }
  shadows = shadows.filter(f => !f.dead);
}
function render() {
  if (S.tiles.length + Object.keys(S.ghost).length !== lastZoomTiles) { const oSC = SC; resize(); if (SC !== oSC) { camX += 0; camTX = null; placeMenu(); } }
  const bx = raftBox();
  const vt = viewTop, vb = H - 10;
  const tx = (bx.x0 + bx.x1) / 2 - W / 2, ty = (bx.y0 + bx.y1) / 2 - (vt + (vb - vt) / 2) + 4;
  if (camTX === null) { camX = tx; camY = ty; }
  camTX = tx; camTY = ty; camX += (tx - camX) * .05; camY += (ty - camY) * .05;
  const cX = camX, cY = camY; camX = Math.round(cX); camY = Math.round(cY);
  const bob = Math.round(Math.sin(gameT * (1.4 + storm)) * (0.6 + storm * 1.6));
  drawWater(); drawShadows();
  for (const d of debris) if (!d.hooked) drawItem(d.k, d.x, d.y, d.ph, true);
  for (const s of survivors) if (!s.pulled) drawSurvivor(s);
  // 水裡游的影子
  drawRaft(bob);
  // 依 y 排序
  const list = [], up = [];
  for (const k in S.bld) { const [, j] = unkey(k); const b = S.bld[k]; if (is2(k)) up.push({ y: j * T + 15.7, f: () => drawBuilding(k, b, bob) }); else list.push({ y: j * T + T - (BLD[b.t].walk ? 8 : 1), f: () => drawBuilding(k, b, bob) }); }
  for (const c of chars) { if (c.h > FH / 2) up.push({ y: c.y + 4.6, f: () => drawChar(c, bob) }); else list.push({ y: c.y + c.h * .3, f: () => drawChar(c, bob) }); }
  for (const k of S.tiles2.concat(Object.keys(S.ghost).filter(is2))) { const [, j] = unkey(k); up.push({ y: j * T + 15.5, f: () => drawDeck(k, bob) }); up.push({ y: j * T + 15.95, f: () => drawRail(k, bob) }); }
  const byY = (a, b) => a.y - b.y;
  if (view === 2 || !up.length) { list.concat(up).sort(byY).forEach(o => o.f()); }
  else {
    list.sort(byY).forEach(o => o.f());
    LAY.clearRect(0, 0, W, H); L = LAY; up.sort(byY).forEach(o => o.f()); L = LOWC;
    L.globalAlpha = .38; L.drawImage(lay, 0, 0); L.globalAlpha = 1;
  }
  for (const d of debris) if (d.hooked) drawItem(d.k, d.x, d.y, d.ph, false);
  for (const h of hooks) drawHook(h);
  for (const f of fx) drawFx(f);
  for (const b of birds) drawBird(b);
  // 加木板的提示（+）
  if (!openMenuKey) {
    const can = S.tiles.length + Object.keys(S.ghost).length < maxTiles();
    if (can && (S.q <= 6 || Math.floor(gameT) % 4 === 0)) {
      L.fillStyle = `rgba(255,255,255,${.25 + .15 * Math.sin(gameT * 4)})`;
      for (const k of addable()) { const [i, j] = unkey(k); const x = wx(i * T) + 6, y = wy(j * T) + 6 + bob; L.fillRect(x + 1, y, 2, 4); L.fillRect(x, y + 1, 4, 2); }
    }
    if (view === 2 && S.tiles2.length && S.tiles2.length + ghostN(true) < maxTiles2()) {
      L.fillStyle = `rgba(255,240,180,${.45 + .2 * Math.sin(gameT * 4)})`;
      for (const k of addable2()) { const [i, j] = unkey(k); const x = wx(i * T) + 6, y = wy(j * T) + 6 + bob - FH; L.fillRect(x + 1, y, 2, 4); L.fillRect(x, y + 1, 4, 2); }
    }
  }
  // 選到的格子
  if (openMenuKey) { const [i, j] = unkey(openMenuKey); const x = wx(i * T), y = wy(j * T) + bob - (is2(openMenuKey) ? FH : 0); L.fillStyle = Math.floor(gameT * 4) % 2 ? '#fff' : '#ffd23f'; L.fillRect(x, y, T, 1); L.fillRect(x, y + T - 1, T, 1); L.fillRect(x, y, 1, T); L.fillRect(x + T - 1, y, 1, T); }
  // 暴風雨
  if (storm > 0) {
    L.fillStyle = `rgba(20,30,60,${.32 * storm})`; L.fillRect(0, 0, W, H);
    while (rainDrops.length < 90 * storm) rainDrops.push({ x: Math.random() * W, y: Math.random() * H, s: rnd(.8, 1.2) });
    L.fillStyle = 'rgba(200,220,255,.55)';
    for (const r of rainDrops) { r.y += 3 * r.s; r.x -= 1 * r.s; if (r.y > H) { r.y = -4; r.x = Math.random() * (W + 40); } L.fillRect(Math.round(r.x), Math.round(r.y), 1, 3); }
    if (rainDrops.length > 90 * storm) rainDrops.length = Math.floor(90 * storm);
  }
  if (flash > 0) { L.fillStyle = `rgba(255,255,255,${flash * .6})`; L.fillRect(0, 0, W, H); flash = Math.max(0, flash - .08); }
  // 放大到螢幕
  ctx.drawImage(low, 0, 0, W * SC, H * SC);
  // 浮起來的字
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  for (const f of floats) {
    const u = f.t / 1.4, x = (f.x - camX) * SC, y = (f.y - camY - u * 14) * SC;
    ctx.globalAlpha = u > .7 ? (1 - u) / .3 : 1;
    if (f.txt) { ctx.font = `900 ${6 * SC}px ${getComputedStyle(document.body).fontFamily}`; ctx.lineWidth = SC * 1.4; ctx.strokeStyle = '#2b1d14'; ctx.strokeText(f.txt, x, y); ctx.fillStyle = '#fff'; ctx.fillText(f.txt, x, y); }
    else {
      const im = ISPR[f.k]; ctx.drawImage(im, x - im.width * SC * .5 - 4 * SC, y - im.height * SC * .5, im.width * SC * .8, im.height * SC * .8);
      ctx.font = `900 ${6 * SC}px sans-serif`; ctx.lineWidth = SC * 1.4; ctx.strokeStyle = '#2b1d14'; const s = '+' + f.n; ctx.strokeText(s, x + 5 * SC, y); ctx.fillStyle = '#fff'; ctx.fillText(s, x + 5 * SC, y);
    }
    ctx.globalAlpha = 1;
  }
}
function addable() {
  const out = new Set();
  for (const k of S.tiles) { const [i, j] = unkey(k); for (const [dx, dy] of D4) { const ni = i + dx, nj = j + dy; if (inGrid(ni, nj) && !isRaft(ni, nj) && !isGhost(ni, nj)) out.add(key(ni, nj)); } }
  return [...out];
}

// ================= 介面 =================
const icCache = {};
function iconCanvas(k, size) {
  const src = BSPR[k] || ISPR[k] || ICSPR[k] || (k === 'barrel' ? BARREL : null);
  const c = mkc(src.width, src.height); c.getContext('2d').drawImage(src, 0, 0); c.className = 'px';
  if (size) { const s = Math.min(size / src.width, size / src.height); c.style.width = Math.round(src.width * s) + 'px'; c.style.height = Math.round(src.height * s) + 'px'; }
  return c;
}
function charIcon(L2, size) { const src = charSpr(L2, 0, 0, 'idle'); const c = mkc(src.width, src.height); c.getContext('2d').drawImage(src, 0, 0); c.className = 'px'; c.style.width = size + 'px'; c.style.height = Math.round(size * src.height / src.width) + 'px'; return c; }
const matsEl = $('mats'); const chipEls = {};
MATS.forEach(k => { const d = document.createElement('div'); d.className = 'chip'; d.appendChild(iconCanvas(k, 22)); const s = document.createElement('span'); d.appendChild(s); matsEl.appendChild(d); chipEls[k] = { d, s }; });
$('icFood').replaceWith(Object.assign(iconCanvas('cfish', 22), { id: 'icFood' }));
$('icWater').replaceWith(Object.assign(iconCanvas('water', 22), { id: 'icWater' }));
let lastQ = -1;
function updateHud() {
  const cap = capOf();
  MATS.forEach(k => { chipEls[k].s.textContent = S.res[k]; chipEls[k].d.classList.toggle('full', S.res[k] >= cap); });
  $('lv').textContent = S.lv; $('xp').style.width = (S.lv >= 12 ? 100 : S.xp / xpNeed(S.lv) * 100) + '%';
  $('bFood').style.width = S.need.food + '%'; $('bWater').style.width = S.need.water + '%';
  $('cFood').textContent = S.res.cfish + S.res.veg + S.res.coco; $('cWater').textContent = S.res.water;
  $('nFood').classList.toggle('low', S.need.food < 25); $('nWater').classList.toggle('low', S.need.water < 25);
  const qe = $('quest');
  if (S.q < Q.length) {
    const q = Q[S.q]; const [a, b] = q.f();
    if (lastQ !== S.q) { lastQ = S.q; const ic = iconCanvas(q.ic, 22); ic.id = 'qIcon'; $('qIcon').replaceWith(ic); }
    $('qText').innerHTML = ''; $('qText').append(q.t); if (b > 1) { const sp = document.createElement('span'); sp.textContent = Math.min(a, b) + '/' + b; $('qText').append(sp); }
  } else { $('qText').textContent = '海上家園完成了！繼續收集吧'; }
  qe.classList.toggle('done', qFlash > 0);
  const fb = $('floorBtn'); const has2 = S.tiles2.length > 0; fb.style.display = has2 ? '' : 'none'; fb.textContent = view === 2 ? '看一樓' : '看二樓'; fb.classList.toggle('on', view === 2);
  const r = $('hud').getBoundingClientRect(); viewTop = Math.ceil(r.bottom * DPR / SC) + 22;
}
let toastT = null;
function toast(msg) { const t = $('toast'); t.textContent = msg; t.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove('on'), 2400); }

// 選單
let openMenuKey = null, menuAnchor = null;
const menu = $('menu');
function closeMenu() { menu.style.display = 'none'; openMenuKey = null; menuAnchor = null; }
function costEl(cost, n = 1) {
  const d = document.createElement('div'); d.className = 'cost';
  for (const k in cost) { const i = document.createElement('i'); if (S.res[k] < cost[k] * n) i.className = 'no'; i.appendChild(iconCanvas(k, 14)); i.append(cost[k] * n); d.appendChild(i); }
  return d;
}
function opt(icon, name, cost, onClick, cls) {
  const b = document.createElement('button'); b.className = 'opt' + (cls ? ' ' + cls : '');
  if (icon instanceof HTMLElement) b.appendChild(icon); else if (icon) b.appendChild(iconCanvas(icon, 36));
  const s = document.createElement('div'); s.textContent = name; b.appendChild(s);
  if (cost) b.appendChild(typeof cost === 'string' ? Object.assign(document.createElement('div'), { className: 'cost', textContent: cost }) : costEl(cost));
  b.addEventListener('click', e => { e.stopPropagation(); onClick(); });
  return b;
}
function showMenu(title, icon, info, opts, wxp, wyp, k, cols) {
  menu.innerHTML = '';
  const h = document.createElement('h3'); if (icon) h.appendChild(icon instanceof HTMLElement ? icon : iconCanvas(icon, 26)); h.append(title); menu.appendChild(h);
  if (info) { const p = document.createElement('div'); p.className = 'info'; p.textContent = info; menu.appendChild(p); }
  const g = document.createElement('div'); g.className = 'grid' + (cols === 2 ? ' two' : cols === 1 ? ' one' : ''); opts.forEach(o => g.appendChild(o)); menu.appendChild(g);
  const tip = document.createElement('div'); tip.className = 'tip'; menu.appendChild(tip);
  menu.style.display = 'block'; openMenuKey = k; menuAnchor = { x: wxp, y: wyp };
  placeMenu();
}
function placeMenu() {
  if (!menuAnchor) return;
  const sx = (menuAnchor.x - camX) * SC / DPR, sy = (menuAnchor.y - camY) * SC / DPR;
  const mw = menu.offsetWidth, mh = menu.offsetHeight, tip = menu.querySelector('.tip');
  let left = clamp(sx - mw / 2, 6, innerWidth - mw - 6);
  let top = sy - mh - 26 * SC / DPR, up = false;
  if (top < 70) { top = sy + 8 * SC / DPR; up = true; }
  top = clamp(top, 6, innerHeight - mh - 6);
  menu.style.left = left + 'px'; menu.style.top = top + 'px';
  tip.className = 'tip ' + (up ? 'up' : 'dn'); tip.style.left = clamp(sx - left, 18, mw - 18) + 'px';
}

function stairsOk(k) {
  if (is2(k)) return false; const [i, j] = unkey(k); const n = key(i, j - 1);
  if (!TS.has(n) || TS.has(k + ',u')) return false;
  const nb = S.bld[n]; if (nb && isTall(nb.t)) return false;
  return true;
}
function buildMenu(k) {
  const tc = tileCenter(k); const opts = []; const up = is2(k);
  const fits = t => { const B = BLD[t]; if (B.fl === 'g' && up) return false; if (B.fl === '2' && !up) return false; if (!up && TS.has(k + ',u') && isTall(t)) return false; return true; };
  const avail = BORDER.filter(t => BLD[t].lv <= S.lv && fits(t));
  const next = BORDER.find(t => BLD[t].lv > S.lv && fits(t));
  const edge = !!waterDir(k);
  const blockOk = canPlace(k, 'chest'), walkOk = canPlace(k, 'fishspot');
  if (!walkOk) { showMenu('這裡不能蓋', null, up ? '蓋了會擋住樓梯口或把路堵住。' : '蓋了會把路擋住，大家就走不到邊邊撈東西了。先加木板吧！', [], tc.x, tc.y - 10 - tc.h, k); return; }
  for (const t of avail) {
    const B = BLD[t]; if (B.edge && !edge) continue; if (B.one && countB(t)) continue; if (!B.walk && !blockOk) continue;
    if (t === 'stairs' && !stairsOk(k)) continue;
    if (!B.walk && !canPlace(k, t)) continue;
    opts.push(opt(t, B.name, B.cost, () => {
      if (!have(B.cost)) { SND.no(); toast('材料不夠：' + Object.entries(B.cost).filter(([kk, n]) => S.res[kk] < n).map(([kk, n]) => ITEMS[kk].name + '還差 ' + (n - S.res[kk])).join('、')); return; }
      pay(B.cost); S.bld[k] = { t, bp: 0, w: 0, g: 0, wet: 0 };
      const p = player(); setTask(p, null); closeMenu(); SND.pop();
      chars.forEach(c => { if (ctile(c) === k) { const n = standNear(c, k); if (n) { c.path = [tileCenter(n)]; } } });
    }, have(B.cost) ? '' : 'lock'));
  }
  if (next) { const B = BLD[next]; opts.push(opt('lock', B.name, S.lv < B.lv ? B.lv + ' 級解鎖' : '', () => toast(B.name + '：' + B.desc + '（' + B.lv + ' 級解鎖）'), 'lock')); }
  let info = !blockOk ? '這格是通道，只能蓋能走上去的東西' : up ? '二樓：小屋、涼棚、大水塔只能蓋在這裡' : edge ? '' : '撈網和釣魚台要蓋在木筏邊邊';
  if (!up && S.lv >= 6 && !countB('stairs') && !stairsOk(k)) info = (info ? info + '。' : '') + '樓梯要蓋在上面那格還有木板的地方';
  if (!up && TS.has(k + ',u')) info = '這格上面有二樓，只能蓋矮的東西';
  showMenu(up ? '二樓要蓋什麼？' : '要蓋什麼？', null, info, opts, tc.x, tc.y - 10 - tc.h, k);
}
function floor2Menu(k) {
  const tc = tileCenter(k); const cost = floorCost2();
  if (S.tiles2.length + ghostN(true) >= maxTiles2()) { toast('升級之後二樓才能再加大（' + maxTiles2() + ' 塊）'); return; }
  showMenu('加一塊二樓地板', 'wood', '', [opt(null, '加二樓地板', cost, () => {
    if (!have(cost)) { SND.no(); toast('材料不夠：二樓地板要木頭、塑膠和鐵片'); return; }
    pay(cost); S.ghost[k] = 0; closeMenu(); SND.pop(); setTask(player(), null);
  }, 'go')], tc.x, tc.y - 8 - FH, k, 1);
}
function floorMenu(k) {
  const tc = tileCenter(k); const cost = floorCost();
  { const [i, j] = unkey(k); if (!D4.some(([dx, dy]) => walkable(key(i + dx, j + dy)))) { SND.no(); toast('旁邊要有空的木板，才能站著釘新木板'); return; } }
  if (S.tiles.length + Object.keys(S.ghost).length >= maxTiles()) { toast('升級之後木筏才能再加大（' + maxTiles() + ' 塊）'); return; }
  showMenu('加一塊木板', 'wood', '', [opt(null, '加木板', cost, () => {
    if (!have(cost)) { SND.no(); toast('材料不夠，先撈一些木頭和塑膠吧'); return; }
    pay(cost); S.ghost[k] = 0; closeMenu(); SND.pop(); setTask(player(), null);
  }, 'go')], tc.x, tc.y - 8, k, 1);
}
function bldMenu(k) {
  const b = S.bld[k], B = BLD[b.t], tc = tileCenter(k); const opts = [];
  let info = B.desc;
  if (b.bp < 1) info = '正在蓋……（' + Math.round(b.bp * 100) + '%）';
  if (S.cracks[k]) info = '木板裂了，修好才能用';
  if (isCatch(b.t)) info = '清水 ' + Math.floor(b.w) + '/' + capW(b.t) + (storm > .3 ? '（下雨收得快！）' : '，滿一瓶點一下就能收');
  if (b.t === 'planter') { info = b.g >= 1 ? '可以收成了！' : '長大 ' + Math.round((b.g || 0) * 100) + '%' + (b.wet > 0 ? '，土是濕的' : '，土乾了要澆水'); if (b.g < 1) opts.push(opt('water', '澆水', { water: 1 }, () => { if (S.res.water < 1) { SND.no(); toast('沒有清水了'); return; } setTask(player(), { k: 'farm', b, bk: k, at: standNear(player(), k), job: 'farm' }); closeMenu(); })); }
  if (b.t === 'grill') { info = '生魚 ' + S.res.fish + ' 條，烤魚 ' + S.res.cfish + ' 條'; opts.push(opt('cfish', '烤一條魚', { fish: 1 }, () => { if (S.res.fish < 1) { SND.no(); toast('沒有生魚，要先蓋釣魚台釣魚'); return; } if (b.claim && b.claim !== 'p') { toast('有人正在烤了'); return; } setTask(player(), { k: 'cook', b, bk: k, at: standNear(player(), k), job: 'cook' }); closeMenu(); })); }
  if (b.t === 'fishspot') { info = '站上去就會一直釣魚，生魚 ' + S.res.fish + ' 條'; opts.push(opt('fish', '我來釣', '', () => { if (b.claim && b.claim !== 'p') { toast('有夥伴在這裡釣魚了'); return; } setTask(player(), { k: 'fish', b, bk: k, at: k, job: 'fish' }); closeMenu(); })); }
  if (b.t === 'bed') info = '床 ' + bedCount() + ' 張，夥伴 ' + S.ps.length + ' 位' + (bedCount() > S.ps.length ? '，有空床可以救人' : '，床都滿了');
  if (b.t === 'net') info = '攔下來的東西 ' + (b.items || []).length + '/5';
  if (b.t === 'chest') info = '每樣東西最多放 ' + capOf() + ' 個';
  if (b.t === 'windmill') info = B.desc;
  if (S.cracks[k]) opts.unshift(opt('wood', '修好它', { wood: 1 }, () => { setTask(player(), { k: 'repair', crack: k, at: standNear(player(), k) || k, job: 'hook' }); closeMenu(); }, 'go'));
  opts.push(opt('xmark', '拆掉', '退一半材料', () => {
    if ((b.t === 'bed' || b.t === 'room') && bedCount() - (b.t === 'room' ? 2 : 1) < S.ps.length && b.bp >= 1) { SND.no(); toast('夥伴需要這裡睡覺，不能拆'); return; }
    for (const kk in B.cost) addRes(kk, Math.floor(B.cost[kk] / 2), true); delete S.bld[k]; closeMenu(); chars.forEach(c => { if (c.task && c.task.bk === k) setTask(c, null); });
  }, 'red'));
  if (b.t === 'room') info = '夥伴 ' + S.ps.length + ' 位，床位 ' + bedCount() + ' 個。' + B.desc;
  if (b.t === 'stairs') info = '從這裡可以走上二樓。點左下角「看二樓」就能在上面加地板';
  if (b.t === 'stairs') opts.length = 0;
  if (b.t === 'stairs') opts.push(opt('stairs', view === 2 ? '看一樓' : '看二樓', '', () => { toggleView(); closeMenu(); }));
  showMenu(B.name, b.t === 'room' ? 'room' : b.t, info, opts, tc.x, tc.y - 14 - tc.h, k, opts.length <= 2 ? 2 : 3);
}
function mateMenu(c) {
  const p = partnerData(c), m = MATES[c.mi]; S.seenMate = 1;
  const opts = [];
  for (const j in JOBS) {
    const J = JOBS[j];
    const need = j === 'fish' ? 'fishspot' : j === 'farm' ? 'planter' : j === 'cook' ? 'grill' : null;
    const ok = !need || builtN(need);
    opts.push(opt(J.icon, J.name, j === m.fav ? '最拿手' : ok ? '' : '要先蓋' + BLD[need].name, () => {
      if (!ok) { SND.no(); toast('要先蓋' + BLD[need].name + '才能' + J.name); return; }
      p.job = j; setTask(c, null); closeMenu(); SND.pop(); c.cheer = .8;
    }, p.job === j ? 'sel' : ok ? '' : 'lock'));
  }
  const doing = c.task ? ({ hook: '正在撈漂流物', rescue: '正在救人', watch: '在邊邊看有沒有東西漂過來', rest: '正在休息', chill: '坐在邊邊吹海風', fish: '正在釣魚', cook: '正在烤魚', farm: '正在照顧菜園', collect: '正在收清水', empty: '正在清撈網', build: '正在幫忙蓋東西', repair: '正在修木板', wait: '在想要做什麼' })[c.task.k] : '';
  showMenu(m.name, charIcon(m.look, 22), doing + '。點一個工作交給' + m.name + '：', opts, c.x, c.y - 22 - c.h, null, 2);
}
function showMateCard(mi, isNew) {
  const m = MATES[mi]; const d = $('cardIn'); d.innerHTML = '';
  const h = document.createElement('h2'); h.textContent = isNew ? m.name + ' 加入了！' : m.name; d.appendChild(h);
  const ic = charIcon(m.look, 84); ic.classList.add('big'); d.appendChild(ic);
  const p = document.createElement('p'); p.textContent = '「謝謝你救了我！' + m.line + '」'; d.appendChild(p);
  const p2 = document.createElement('p'); p2.textContent = '最拿手：' + JOBS[m.fav].name + '（做這個快 30%）。點夥伴就能換工作。'; d.appendChild(p2);
  const b = document.createElement('button'); b.textContent = '歡迎！'; b.onclick = () => $('card').style.display = 'none'; d.appendChild(b);
  $('card').style.display = 'flex';
}
function showIntro() {
  const d = $('cardIn'); d.innerHTML = '';
  const h = document.createElement('h2'); h.textContent = '海上漂漂家'; d.appendChild(h);
  const ic = charIcon(PLAYER_LOOK, 72); d.appendChild(ic);
  [
    '一場大風暴過後，你醒來時只剩一塊小木筏。',
    '點海上漂來的東西，丟鉤子把它勾上來。',
    '點木筏旁邊的海加木板，點木板蓋東西。',
    '看到有人落海就快點他，救上來當夥伴！',
  ].forEach(t => { const p = document.createElement('p'); p.textContent = t; d.appendChild(p); });
  const list = document.createElement('div'); list.className = 'list';
  [['wood', '木頭'], ['plastic', '塑膠'], ['leaf', '葉子'], ['cloth', '布'], ['metal', '鐵片']].forEach(([k, n]) => { const i = document.createElement('i'); i.appendChild(iconCanvas(k, 22)); i.append(n); list.appendChild(i); });
  d.appendChild(list);
  const b = document.createElement('button'); b.textContent = S.seen ? '繼續' : '開始漂流'; b.onclick = () => { $('card').style.display = 'none'; S.seen = true; tone(660, .1); }; d.appendChild(b);
  $('card').style.display = 'flex';
}
$('help').onclick = showIntro;
function toggleView() { view = view === 2 ? 1 : 2; SND.pop(); updateHud(); }
$('floorBtn').onclick = toggleView;
$('snd').onclick = () => { S.sound = !S.sound; $('snd').textContent = '聲音：' + (S.sound ? '開' : '關'); };
$('snd').textContent = '聲音：' + (S.sound ? '開' : '關');

// 點擊
let down = null;
cv.addEventListener('pointerdown', e => { down = { x: e.clientX, y: e.clientY }; });
cv.addEventListener('pointerup', e => {
  if (!down) return; const moved = Math.hypot(e.clientX - down.x, e.clientY - down.y); down = null; if (moved > 14) return;
  tap(e.clientX * DPR / SC + camX, e.clientY * DPR / SC + camY);
});
function tap(x, y) {
  if (AC && AC.state === 'suspended') AC.resume();
  const wasOpen = openMenuKey || menuAnchor; closeMenu();
  const p = player();
  // 落海的人
  for (const s of survivors) if (!s.pulled && Math.hypot(s.x - x, s.y - 8 - y) < 14) {
    if (bedCount() <= S.ps.length) { SND.no(); toast(bedCount() ? '床都滿了，再蓋一張床才能救他' : '先蓋一張床，他才有地方睡喔'); return; }
    if (s.claim && s.claim !== 'p') { const o = chars.find(c => c.id === s.claim); if (o) setTask(o, null); }
    const at = edgeNear(p, s.x, s.y + 10); if (!at) return;
    setTask(p, { k: 'rescue', sv: s, tgt: () => s, at, job: 'hook' }); return;
  }
  // 漂流物
  let bd = 13, best = null;
  for (const d of debris) { if (d.hooked) continue; const dd = Math.hypot(d.x - x, d.y - 3 - y); if (dd < bd) { bd = dd; best = d; } }
  if (best) {
    if (best.claim && best.claim !== 'p') { const o = chars.find(c => c.id === best.claim); if (o && !(o.task && o.task.thrown)) setTask(o, null); else { toast('夥伴已經在撈了'); return; } }
    const at = Math.hypot(best.x - p.x, best.y - p.y) < REACH && isEdgeish(p) ? ctile(p) : edgeNear(p, best.x, best.y + 12);
    if (!at) return;
    setTask(p, { k: 'hook', deb: best, tgt: () => best, at, job: 'hook' });
    return;
  }
  // 人
  for (const c of chars) { if (c.hidden) continue; const cy = c.y - c.h; if (Math.abs(c.x - x) < 7 && y > cy - 22 && y < cy + 3) { if (c.isP) { c.cheer = 1; SND.pop(); return; } mateMenu(c); return; } }
  // 二樓
  if (view === 2 && (S.tiles2.length || ghostN(true))) {
    const kk = tileOf(x, y + FH) + ',u';
    if (S.bld[kk]) { const b = S.bld[kk]; if (b.bp >= 1 && isCatch(b.t) && b.w >= 1) { collectB(kk); return; } if (b.bp >= 1 && b.t === 'planter' && b.g >= 1) { collectB(kk); return; } if (wasOpen === kk) return; bldMenu(kk); return; }
    const [bi, bj] = unkey(kk); const bk2 = k2(bi, bj + 1);
    if (S.bld[bk2] && isTall(S.bld[bk2].t) && !TS.has(kk)) { if (wasOpen === bk2) return; bldMenu(bk2); return; }
    if (TS.has(kk)) { if (wasOpen === kk) return; setTask(p, { k: 'walk', at: kk }); buildMenu(kk); return; }
    if (S.ghost[kk] !== undefined) { toast('正在蓋這塊二樓地板'); return; }
    if (can2F(gnd(kk))) { if (wasOpen === kk) return; floor2Menu(kk); return; }
  }
  // 建築（高的建築也可以點上半部）
  let k = tileOf(x, y);
  const [ti, tj] = unkey(k);
  const below = key(ti, tj + 1);
  if (!S.bld[k] && S.bld[below] && (BSPR[S.bld[below].t] || {}).height > 20 && !TS.has(k)) k = below;
  if (!S.bld[k] && S.bld[below] && (BSPR[S.bld[below].t] || {}).height > 20 && y > tj * T + 6) k = below;
  if (S.bld[k]) {
    const b = S.bld[k];
    if (b.bp >= 1 && !S.cracks[k]) {
      if (isCatch(b.t) && b.w >= 1) { collectB(k); return; }
      if (b.t === 'net' && (b.items || []).length) { collectB(k); return; }
      if (b.t === 'planter' && b.g >= 1) { collectB(k); return; }
    }
    if (wasOpen === k) return; bldMenu(k); return;
  }
  if (TS.has(k)) {
    if (S.cracks[k]) { setTask(p, { k: 'repair', crack: k, at: k, job: 'hook' }); return; }
    if (wasOpen === k) return;
    setTask(p, { k: 'walk', at: k }); buildMenu(k); return;
  }
  if (S.ghost[k] !== undefined) { toast('正在蓋這塊木板'); return; }
  const [i, j] = unkey(k);
  if (inGrid(i, j) && D4.some(([dx, dy]) => isRaft(i + dx, j + dy))) { if (wasOpen === k) return; floorMenu(k); return; }
  if (!inGrid(i, j) && D4.some(([dx, dy]) => isRaft(i + dx, j + dy))) toast('木筏最大就這麼大了');
}

// ================= 離線快轉 =================
function offline() {
  const now = Date.now(); let sec = Math.min(3600, (now - (S.last || now)) / 1000);
  if (sec < 40) return;
  const before = Object.assign({}, S.res);
  SIM = true; const dt = .25; const steps = Math.floor(sec / dt);
  for (let n = 0; n < steps; n++) update(dt);
  SIM = false; debris = []; hooks = []; fx = []; floats = []; spawnT = 1;
  for (let n = 0; n < 8; n++) spawnDebris(camY + rnd(10, H - 20));
  const gains = ALLRES.map(k => [k, S.res[k] - before[k]]).filter(([, n]) => n > 0);
  if (!gains.length) return;
  const d = $('cardIn'); d.innerHTML = '';
  const h = document.createElement('h2'); h.textContent = '你不在的時候……'; d.appendChild(h);
  const p = document.createElement('p'); p.textContent = (S.ps.length ? '夥伴們很努力' : '集水器一直在接水') + '，過了 ' + Math.round(sec / 60) + ' 分鐘：'; d.appendChild(p);
  const list = document.createElement('div'); list.className = 'list';
  gains.forEach(([k, n]) => { const i = document.createElement('i'); i.appendChild(iconCanvas(k, 22)); i.append('+' + n); list.appendChild(i); });
  d.appendChild(list);
  const b = document.createElement('button'); b.textContent = '太好了'; b.onclick = () => $('card').style.display = 'none'; d.appendChild(b);
  $('card').style.display = 'flex';
}

// ================= 開始 =================
resize();
initChars();
updateHud();
render();
for (let n = 0; n < 7; n++) spawnDebris(camY + rnd(10, H - 40));
if (!S.seen) showIntro(); else offline();
let last = performance.now(), hudT = 0;
function loop(now) {
  const dt = Math.min(.05, (now - last) / 1000); last = now;
  update(dt); qFlash = Math.max(0, qFlash - dt);
  render(); placeMenu();
  hudT -= dt; if (hudT <= 0) { hudT = .2; updateHud(); }
  requestAnimationFrame(loop);
}
requestAnimationFrame(loop);
document.addEventListener('visibilitychange', () => { if (document.hidden) save(); else { offline(); last = performance.now(); } });
window.__game = { api: { same4, findPath, nbrs, ctile, addable2, floorCost2, maxTiles2, stairsOk, ghostN, isTall, walkable, canPlace, addable, collectB, BLD, have, pay, floorCost, maxTiles, builtN, bedCount, waterDir, isEdge, edgeNear, standNear, Q, BORDER, capOf, get hooks() { return hooks; } }, S, step: dt => update(dt), get debris() { return debris; }, get chars() { return chars; }, get survivors() { return survivors; }, tap, tileCenter, render, spawnSurvivor, setTask, player, closeMenu, get cam() { return { camX, camY, SC, DPR, W, H }; } };
