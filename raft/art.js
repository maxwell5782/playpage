'use strict';
// 海上漂漂家 — 點陣美術（兩倍細的點陣：1 個遊戲像素 = 2×2 個小點）
const D = 2;
const FH = 13; // 二樓有多高（遊戲像素）
const PAL = {
  k: '#2b1d14', w: '#e6b27a', W: '#c0844e', d: '#8a5530', D: '#5e3820',
  b: '#3b7dd8', B: '#86c8ff', n: '#22549e', g: '#5cbf4a', G: '#2f8a3a', l: '#a8e070',
  r: '#e2493a', R: '#a32c2a', o: '#f39030', y: '#ffd23f', Y: '#fff3a8',
  c: '#efe3c6', C: '#c9b68e', m: '#a9b5c1', M: '#6c7885', s: '#e9f0f5',
  p: '#ff9fb4', x: '#ffffff', z: '#8d8d8d', Z: '#5d5d5d', h: '#7a4a28', H: '#4e2e18', e: '#1e1a1a', t: '#3cc4b4', u: '#8e5bd6',
  f: '#ffd6b0', F: '#e8a878', v: '#c8561a', q: '#2c63b8', a: '#d0603a', A: '#a8482a',
};
function mkc(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
function shade(hex, f) {
  const n = parseInt(hex.slice(1), 16); let r = n >> 16, g = (n >> 8) & 255, b = n & 255;
  const cl = v => v < 0 ? 0 : v > 255 ? 255 : v;
  r = cl(Math.round(r * f)); g = cl(Math.round(g * f)); b = cl(Math.round(b * f));
  return '#' + ((1 << 24) | (r << 16) | (g << 8) | b).toString(16).slice(1);
}
// 畫高解析度圖時自動換成細圖
const _di = CanvasRenderingContext2D.prototype.drawImage;
CanvasRenderingContext2D.prototype.drawImage = function (im, a, b, c, e, f, g, h, i) {
  if (im && im.hdc) {
    const s = im.hdc, n = arguments.length;
    if (n === 3) return _di.call(this, s, a, b, im.width, im.height);
    if (n === 5) return _di.call(this, s, a, b, c, e);
    return _di.call(this, s, a * D, b * D, c * D, e * D, f, g, h, i);
  }
  return _di.apply(this, arguments);
};
// 高解析度圖：寬高用遊戲像素算，畫的時候用 hdc 那張細圖
function HD(c) { return { width: c.width / D, height: c.height / D, hdc: c }; }
function spr(rows, pal = PAL) {
  const h = rows.length, w = Math.max(...rows.map(r => r.length));
  const c = mkc(w, h), g = c.getContext('2d');
  rows.forEach((row, y) => { for (let x = 0; x < row.length; x++) { const ch = row[x]; if (ch !== '.' && pal[ch]) { g.fillStyle = pal[ch]; g.fillRect(x, y, 1, 1); } } });
  return c;
}
// r(x,y,w,h) 用遊戲像素，d(x,y,w,h) 用細點
function paint2(w, h, fn) {
  const c = mkc(w * D, h * D), g = c.getContext('2d');
  const d = (x, y, ww, hh, col) => { if (col === null) g.clearRect(x, y, ww, hh); else { g.fillStyle = col; g.fillRect(x, y, ww, hh); } };
  const r = (x, y, ww, hh, col) => d(x * D, y * D, ww * D, hh * D, col);
  fn(r, d, g); return c;
}
function outline(src, col = '#2b1d14') {
  const w = src.width + 2, h = src.height + 2, c = mkc(w, h), g = c.getContext('2d');
  g.drawImage(src, 1, 1);
  const dd = g.getImageData(0, 0, w, h), a = dd.data, o = new Uint8ClampedArray(a);
  const cr = parseInt(col.slice(1, 3), 16), cg = parseInt(col.slice(3, 5), 16), cb = parseInt(col.slice(5, 7), 16);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = (y * w + x) * 4; if (a[i + 3] >= 128) continue;
    const on = (xx, yy) => xx >= 0 && yy >= 0 && xx < w && yy < h && a[(yy * w + xx) * 4 + 3] >= 128;
    if (on(x - 1, y) || on(x + 1, y) || on(x, y - 1) || on(x, y + 1)) { o[i] = cr; o[i + 1] = cg; o[i + 2] = cb; o[i + 3] = 255; }
  }
  g.putImageData(new ImageData(o, w, h), 0, 0); return c;
}
// 加外框後的高解析度圖（外框 1 細點，左上各多出半個遊戲像素）
const S2 = (c, col) => { const o = outline(c, col), p = mkc(o.width + 2, o.height + 2); p.getContext('2d').drawImage(o, 1, 1); return HD(p); };
function mulberry(a) { return () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// ================= 物品 =================
const ITEM_ART = {
  wood: () => paint2(12, 9, (r, d) => {
    // 兩塊交疊的木板
    d(6, 0, 18, 6, '#c0844e'); d(6, 0, 18, 1, '#f2c48e'); d(6, 1, 18, 4, '#e0a96d'); d(6, 5, 18, 1, '#8a5530');
    d(9, 2, 6, 1, '#c98c52'); d(17, 3, 5, 1, '#c98c52'); d(22, 1, 2, 4, '#f6d6a6'); d(22, 2, 1, 2, '#c0844e');
    d(0, 7, 20, 7, '#c0844e'); d(0, 7, 20, 1, '#f2c48e'); d(0, 8, 20, 5, '#d8a064'); d(0, 13, 20, 1, '#7a4a28');
    d(3, 9, 7, 1, '#b8783e'); d(12, 11, 6, 1, '#b8783e'); d(5, 11, 3, 1, '#b8783e'); d(18, 8, 2, 5, '#f0caa0'); d(18, 9, 1, 3, '#c0844e');
    d(2, 9, 1, 1, '#6c7885'); d(15, 9, 1, 1, '#6c7885'); d(0, 14, 19, 2, '#8a5530');
  }),
  plastic: () => paint2(7, 11, (r, d) => {
    d(5, 0, 4, 2, '#e2493a'); d(5, 0, 4, 1, '#ff8a6a'); d(5, 2, 4, 2, '#9ad6ff');
    d(3, 4, 8, 2, '#9ad6ff'); d(2, 6, 10, 15, '#7cc4ff'); d(3, 21, 8, 1, '#5aa8e8');
    d(2, 10, 10, 5, '#e2493a'); d(2, 10, 10, 1, '#ff8a6a'); d(4, 12, 6, 1, '#ffffff');
    d(3, 6, 2, 13, '#e6f6ff'); d(10, 6, 2, 15, '#4f98d8'); d(4, 16, 1, 3, '#ffffff');
  }),
  leaf: () => paint2(12, 9, (r, d) => {
    // 椰子葉：一根葉柄加兩排葉片
    for (let i = 0; i < 20; i++) d(2 + i, 15 - Math.round(i * .6), 1, 1, '#2f8a3a');
    for (let i = 0; i < 9; i++) { const x = 3 + i * 2, y = 14 - Math.round(i * 2 * .6); d(x, y - 5, 2, 5, i % 2 ? '#5cbf4a' : '#6fd05a'); d(x + 1, y + 1, 2, 4, i % 2 ? '#4aa83c' : '#5cbf4a'); d(x, y - 5, 1, 1, '#a8e070'); }
    d(20, 1, 3, 3, '#a8e070'); d(22, 0, 1, 2, '#2f8a3a');
  }),
  cloth: () => paint2(11, 8, (r, d) => {
    d(0, 2, 22, 12, '#efe3c6'); d(0, 2, 22, 1, '#ffffff');
    d(0, 4, 22, 2, '#e2493a'); d(0, 9, 22, 2, '#3b7dd8'); d(0, 12, 22, 2, '#c9b68e');
    d(18, 2, 4, 12, '#ddd0b0'); d(18, 4, 4, 2, '#b83a2a'); d(18, 9, 4, 2, '#2c63b8'); d(17, 2, 1, 12, '#c9b68e');
    for (let x = 1; x < 17; x += 3) d(x, 14, 1, 2, '#efe3c6');
  }),
  metal: () => paint2(10, 8, (r, d) => {
    d(2, 2, 15, 11, '#a9b5c1'); d(4, 0, 9, 2, '#c4cdd6'); d(0, 5, 2, 6, '#a9b5c1'); d(17, 4, 2, 7, '#8a96a2');
    d(3, 2, 13, 1, '#e9f0f5'); d(3, 3, 2, 8, '#d6dee6'); d(2, 12, 15, 2, '#6c7885');
    for (const [x, y] of [[5, 4], [13, 4], [5, 10], [13, 10]]) { d(x, y, 2, 2, '#6c7885'); d(x, y, 1, 1, '#ffffff'); }
    d(9, 6, 3, 2, '#c07a4a'); d(10, 8, 2, 1, '#a8603a'); d(7, 7, 1, 3, '#8a96a2');
  }),
  coco: () => paint2(8, 8, (r, d) => {
    d(3, 0, 10, 16, '#7a4a28'); d(1, 2, 14, 12, '#7a4a28'); d(0, 4, 16, 8, '#7a4a28');
    d(2, 3, 3, 2, '#a8703e'); d(4, 1, 3, 2, '#a8703e'); d(1, 6, 2, 3, '#a8703e');
    for (let i = 0; i < 6; i++) d(3 + i * 2, 5 + (i % 3), 2, 1, '#5e3820');
    d(10, 12, 4, 2, '#4e2e18'); d(12, 9, 3, 4, '#4e2e18'); d(6, 6, 2, 2, '#3a2010'); d(9, 6, 2, 2, '#3a2010'); d(7, 9, 2, 2, '#3a2010');
  }),
  fish: () => paint2(12, 6, (r, d) => {
    d(4, 2, 14, 8, '#3b7dd8'); d(2, 4, 4, 5, '#3b7dd8'); d(6, 1, 9, 1, '#3b7dd8'); d(5, 10, 11, 1, '#e9f0f5');
    d(4, 7, 13, 3, '#e9f0f5'); d(5, 2, 10, 1, '#86c8ff');
    for (let x = 8; x < 16; x += 3) { d(x, 4, 2, 1, '#2c63b8'); d(x + 1, 5, 1, 1, '#2c63b8'); }
    d(18, 3, 2, 6, '#3b7dd8'); d(20, 1, 3, 4, '#2c63b8'); d(20, 7, 3, 4, '#2c63b8');
    d(4, 4, 2, 2, '#ffffff'); d(5, 4, 1, 1, '#1e1a1a'); d(9, 0, 4, 2, '#2c63b8'); d(10, 10, 3, 2, '#2c63b8');
  }),
  cfish: () => paint2(12, 6, (r, d) => {
    d(4, 2, 14, 8, '#e0903a'); d(2, 4, 4, 5, '#e0903a'); d(6, 1, 9, 1, '#e0903a');
    d(4, 7, 13, 3, '#ffd27a'); d(5, 2, 10, 1, '#ffc060');
    for (let x = 7; x < 17; x += 3) d(x, 2, 1, 6, '#7a3a14');
    d(18, 3, 2, 6, '#c8702a'); d(20, 1, 3, 4, '#a85a20'); d(20, 7, 3, 4, '#a85a20');
    d(4, 4, 2, 2, '#ffffff'); d(5, 4, 1, 1, '#1e1a1a'); d(9, 0, 4, 2, '#c8702a');
    d(10, 9, 1, 1, '#ffffff'); d(14, 8, 1, 1, '#ffffff');
  }),
  veg: () => paint2(9, 8, (r, d) => {
    // 番茄加一片菜葉
    d(1, 5, 10, 10, '#e2493a'); d(0, 7, 12, 6, '#e2493a'); d(2, 4, 8, 1, '#e2493a'); d(9, 8, 3, 6, '#b83228'); d(2, 14, 8, 1, '#b83228');
    d(2, 6, 2, 3, '#ff8a70'); d(3, 6, 1, 1, '#ffffff');
    d(4, 2, 4, 3, '#2f8a3a'); d(5, 1, 2, 1, '#2f8a3a'); d(3, 4, 6, 1, '#5cbf4a');
    d(11, 3, 6, 10, '#5cbf4a'); d(12, 2, 4, 1, '#5cbf4a'); d(13, 3, 1, 10, '#a8e070'); d(15, 6, 2, 6, '#3a9a3a'); d(12, 13, 4, 2, '#2f8a3a');
  }),
  water: () => paint2(7, 9, (r, d) => {
    d(6, 0, 2, 2, '#86c8ff'); d(5, 2, 4, 2, '#86c8ff'); d(4, 4, 6, 2, '#5aa8f0'); d(3, 6, 8, 2, '#4a9ae8'); d(2, 8, 10, 6, '#3b8ae0'); d(3, 14, 8, 2, '#2c70c8'); d(5, 16, 4, 1, '#2c63b8');
    d(4, 8, 2, 4, '#c8ecff'); d(5, 6, 1, 2, '#c8ecff'); d(3, 10, 1, 2, '#e8f8ff'); d(9, 9, 2, 5, '#2c70c8');
  }),
};
const ISPR = {};
for (const k in ITEM_ART) ISPR[k] = S2(ITEM_ART[k]());
const BARREL = S2(paint2(10, 12, (r, d) => {
  d(0, 0, 20, 24, '#e2493a'); d(0, 0, 20, 3, '#a32c2a'); d(2, 1, 16, 1, '#ff8a6a');
  d(0, 7, 20, 2, '#a32c2a'); d(0, 17, 20, 2, '#a32c2a'); d(0, 8, 20, 1, '#c83a2a');
  d(2, 3, 2, 20, '#ff8a6a'); d(5, 4, 1, 18, '#f06a50'); d(15, 3, 5, 21, '#b83a2a'); d(17, 3, 1, 21, '#a32c2a');
  d(7, 11, 6, 4, '#ffd23f'); d(8, 12, 4, 2, '#e2493a');
}));
const CRATE = S2(paint2(12, 11, (r, d) => {
  d(0, 0, 24, 22, '#c0844e'); d(0, 0, 24, 2, '#e6b27a'); d(0, 10, 24, 2, '#8a5530'); d(0, 20, 24, 2, '#8a5530');
  d(1, 2, 3, 18, '#8a5530'); d(20, 2, 3, 18, '#8a5530'); for (let i = 0; i < 16; i++) d(4 + i, 2 + Math.floor(i * 8 / 16), 2, 2, '#8a5530');
  for (const [x, y] of [[2, 3], [21, 3], [2, 17], [21, 17]]) d(x, y, 1, 1, '#d6dee6');
  d(6, 4, 3, 1, '#d8a06a'); d(12, 15, 5, 1, '#d8a06a'); d(10, 5, 4, 3, '#ffd23f'); d(11, 6, 2, 1, '#c09020');
}));

// ================= 小圖示（細點畫的）=================
const ICONS = {
  hook: ['.....CC.....', '.....cc.....', '.....cc.....', '.....cc.....', '....MMMM....', '.....mm.....', '.m...mm...m.', 'mm...mm...mm', 'm....mm....m', 'mm...mm...mm', '.mm..mm..mm.', '..mmmmmmmm..', '....mmmm....'],
  rod: ['..........dd', '.........dd.', '........dd.B', '.......dd..B', '......dd...B', '.....dd....B', '....dd.....B', '...dd......B', '..dd......rr', '.dd.......xx', 'dd..........', 'MM..........'],
  fire: ['.....r......', '....rr......', '....ror..r..', '...roor.rr..', '..rooyorror.', '..royyyooor.', '.royyYyyoor.', '.royYYYyyor.', '.royYYYyyor.', '..royyyyor..', '...rooooR...', '....RRRR....'],
  sprout: ['...g....g...', '..gGg..gGg..', '.gllgggllg..', '..gggGGgg...', '.....GG.....', '.....GG.....', '..hhhhhhhh..', '.hHhhhhhhHh.', 'hhhhhhhhhhhh', '.hhhhhhhhhh.', '..HHHHHHHH..'],
  hammer: ['.MMMMMMM....', 'MmmmmmmmM...', 'MsssmmmmM...', '.MMMMMMM....', '....dd......', '....dd......', '....dd......', '....dd......', '....dd......', '....dd......', '....DD......'],
  drop: ['.....B.....', '....BBB....', '...BBBBB...', '..BBBBBBB..', '.BxBBBBBBb.', '.BxBBBBBBb.', 'BxxBBBBBbbb', 'BxBBBBBBbbb', '.BBBBBBbbb.', '..bbbbbbb..', '....bbb....'],
  heart: ['.rr...rr.', 'rxrr.rrrr', 'rxrrrrrrr', 'rrrrrrrrR', '.rrrrrrR.', '..rrrrR..', '...rrR...', '....R....'],
  sad: ['...yyyyy...', '.yyyyyyyyy.', 'yyyyyyyyyyy', 'yyeyyyyyeyy', 'yyeyyyyyeyy', 'yyyyyyyyyyy', 'yyyyeeeyyyy', 'yyyeyyyeyyy', '.yyyyyyyyy.', '...yyyyy...'],
  excl: ['rrr', 'rrr', 'rrr', 'rrr', 'rrr', 'rrr', '...', 'rrr', 'rrr'],
  ring: ['...rrrr...', '.rrxxxxrr.', '.rx....xr.', 'rx......xr', 'rr......rr', 'rr......rr', 'rx......xr', '.rx....xr.', '.rrxxxxrr.', '...rrrr...'],
  eye: ['...eeeee...', '.eexxxxxee.', 'exxxbbbxxxe', 'exxbeeebxxe', 'exxbexebxxe', 'exxxbbbxxxe', '.eexxxxxee.', '...eeeee...'],
  zz: ['nnnnn.....', '...n......', '..n.......', '.n........', 'nnnnn.....', '.....nnnn.', '.......n..', '......n...', '.....nnnn.'],
  star: ['.....y.....', '....yyy....', '....yYy....', 'yyyyyYyyyyy', '.yyyYYYyyy.', '..yyyyyyy..', '...yyyyy...', '..yyy.yyy..', '.yyy...yyy.', '.yy.....yy.'],
  bed: ['............', 'xx..........', 'xxcccccccccc', 'WrrrrrrrrrrW', 'WRRRRRRRRRRW', 'W..........W'],
  person: ['...HHHH...', '..HHHHHH..', '..ffffff..', '..fefeff..', '...ffff...', '..tttttt..', '.tttttttt.', '.t.tttt.t.', '...t..t...', '...e..e...'],
  lock: ['...MMMM...', '..M....M..', '..M....M..', '..M....M..', 'yyyyyyyyyy', 'yYYyyyyyyy', 'yyyyHHyyyy', 'yyyyHHyyyy', 'yyyyyHyyyy', 'yyyyyyyyyy'],
  bag: ['d........d', 'dcdcdcdcdd', 'd.c.c.c.cd', 'dcdcdcdcdd', 'd.c.c.c.cd', 'dcdcdcdcdd', '.dddddddd.'],
  xmark: ['RR......RR', 'RrR....RrR', '.RrR..RrR.', '..RrRRrR..', '...RrrR...', '...RrrR...', '..RrRRrR..', '.RrR..RrR.', 'RrR....RrR', 'RR......RR'],
  chat: ['.xxxxxxxx.', 'xxxxxxxxxx', 'xxeexxeexx', 'xxxxxxxxxx', '.xxxxxxxx.', '..xx......', '.x........'],
};
const ICSPR = {};
for (const k in ICONS) ICSPR[k] = HD(spr(ICONS[k]));
ICSPR.excl = HD(outline(spr(ICONS.excl), '#ffffff'));
ICSPR.ringO = HD(outline(spr(ICONS.ring)));

// ================= 人物（28×44 細點）=================
function charCanvas(L, dir, fr, pose) {
  return paint2(14, 22, (r, d) => {
    const sk = L.skin, sk2 = shade(sk, .86), sk3 = shade(sk, .74), hr = L.hair, hr2 = shade(hr, 1.35), hrD = shade(hr, .72);
    const sh = L.shirt, sh2 = shade(sh, .8), sh3 = shade(sh, 1.15), pa = L.pants, pa2 = shade(pa, .78), shoe = '#4a3020', shoeH = '#7a5a40';
    const eye = '#2a1a12', mouth = '#b0504a';
    const swim = pose === 'swim';
    const walk = pose === 'walk';
    // ---- 腿
    if (!swim) {
      let lu = 0, ru = 0; if (walk) { if (fr === 1) lu = 2; if (fr === 3) ru = 2; }
      if (pose === 'sit') {
        d(8, 34, 12, 4, pa); d(8, 37, 12, 1, pa2); d(8, 38, 4, 2, shoe); d(16, 38, 4, 2, shoe); d(9, 38, 2, 1, shoeH); d(17, 38, 2, 1, shoeH);
      } else if (dir !== 2) {
        if (L.skirt) { d(6, 32, 16, 4, sh); d(6, 35, 16, 1, sh2); for (let x = 7; x < 22; x += 3) d(x, 33, 1, 2, sh3); }
        else { d(8, 34, 12, 3, pa); d(8, 34, 12, 1, pa2); d(13, 35, 2, 2, pa2); }
        d(9, 36, 3, 4 - lu, sk); d(16, 36, 3, 4 - ru, sk); d(11, 36, 1, 4 - lu, sk2); d(18, 36, 1, 4 - ru, sk2);
        if (!L.skirt) { d(8, 36, 4, 1, pa2); d(16, 36, 4, 1, pa2); }
        d(8, 40 - lu, 4, 2, shoe); d(16, 40 - ru, 4, 2, shoe); d(9, 40 - lu, 2, 1, shoeH); d(17, 40 - ru, 2, 1, shoeH);
      } else {
        if (L.skirt) { d(8, 32, 12, 4, sh); d(8, 35, 12, 1, sh2); }
        else { d(10, 34, 8, 3, pa); d(10, 34, 8, 1, pa2); }
        if (walk && (fr === 1 || fr === 3)) {
          d(16, 36, 3, 4, sk); d(9, 36, 3, 4, sk2);
          d(16, 40, 6, 2, shoe); d(6, 40, 5, 2, shoe); d(18, 40, 2, 1, shoeH);
        } else {
          d(12, 36, 4, 4, sk); d(15, 36, 1, 4, sk2); d(12, 40, 7, 2, shoe); d(14, 40, 3, 1, shoeH);
        }
      }
    }
    // ---- 身體
    const bx = dir === 2 ? 10 : 8, bw = dir === 2 ? 8 : 12;
    d(bx, 24, bw, 10, sh); d(bx + bw - 2, 24, 2, 10, sh2); d(bx, 33, bw, 1, sh2); d(bx, 24, bw, 1, sh3);
    if (dir === 0) { d(11, 24, 6, 2, sk); d(12, 26, 4, 1, sk); d(10, 24, 1, 2, sh2); d(17, 24, 1, 2, sh2); d(12, 29, 1, 3, sh2); }
    if (dir === 1) { d(10, 24, 8, 1, sh2); d(13, 27, 2, 5, sh2); }
    if (L.skirt && dir !== 2) { d(8, 30, 12, 2, sh2); }
    if (L.vest) {
      const vc = '#f7782a', vc2 = '#c8561a', ref = '#ffe15a';
      if (dir === 0) {
        for (let y = 26; y < 33; y += 3) d(12, y, 4, 1, '#7fb0e8');
        d(8, 24, 4, 10, vc); d(16, 24, 4, 10, vc); d(18, 24, 2, 10, vc2); d(8, 24, 1, 10, '#ff9a4a');
        d(8, 28, 4, 2, ref); d(16, 28, 4, 2, ref); d(12, 29, 4, 1, '#3a3a3a'); d(13, 28, 2, 3, '#c0c0c0');
      } else if (dir === 1) { d(8, 24, 12, 10, vc); d(18, 24, 2, 10, vc2); d(8, 28, 12, 2, ref); d(13, 24, 2, 10, vc2); }
      else { d(10, 24, 6, 10, vc); d(10, 28, 6, 2, ref); d(15, 24, 1, 10, vc2); }
    }
    // ---- 手臂
    const armV = (x, y, len) => { d(x, y, 2, 4, sh); d(x, y + 3, 2, 1, sh2); d(x, y + 4, 2, len - 4, sk); d(x + 1, y + 4, 1, len - 4, sk2); };
    if (swim) {
      if (fr % 2 === 0) { d(20, 14, 2, 8, sk); d(19, 13, 4, 3, sk); d(20, 21, 2, 3, sh); } else { d(22, 12, 2, 7, sk); d(21, 11, 4, 3, sk); d(20, 19, 2, 5, sk); }
      d(6, 24, 2, 6, sk);
    } else if (dir === 2) {
      if (pose === 'throw') { d(16, 16, 2, 4, sk); d(16, 20, 2, 4, sh); d(17, 13, 3, 4, sk); }
      else if (pose === 'work' || pose === 'fish') { d(14, 24, 6, 3, sh); d(20, 24, 4, 3, sk); d(20, 26, 4, 1, sk2); }
      else if (pose === 'cheer') { d(14, 15, 2, 8, sk); d(14, 22, 2, 2, sh); d(13, 13, 4, 3, sk); }
      else { const s = walk ? (fr === 1 ? 2 : fr === 3 ? -2 : 0) : 0; armV(14 + s, 24, 8); }
    } else {
      if (pose === 'throw') { armV(6, 24, 8); d(20, 16, 2, 4, sk); d(20, 20, 2, 4, sh); d(19, 13, 4, 4, sk); }
      else if (pose === 'cheer') { d(6, 16, 2, 6, sk); d(5, 13, 4, 4, sk); d(6, 22, 2, 2, sh); d(20, 16, 2, 6, sk); d(19, 13, 4, 4, sk); d(20, 22, 2, 2, sh); }
      else if ((pose === 'work' || pose === 'fish') && dir === 0) { d(6, 24, 2, 4, sh); d(20, 24, 2, 4, sh); d(6, 28, 4, 2, sk); d(18, 28, 4, 2, sk); d(9, 29, 1, 1, sk2); d(18, 29, 1, 1, sk2); }
      else { const s = walk ? (fr === 1 ? 2 : fr === 3 ? -2 : 0) : 0; armV(6, 24 + Math.max(0, s), 8); armV(20, 24 + Math.max(0, -s), 8); }
    }
    // ---- 頭
    d(4, 6, 20, 18, sk);
    for (const [x, y] of [[4, 6], [5, 6], [4, 7], [23, 6], [22, 6], [23, 7], [4, 23], [4, 22], [5, 23], [23, 23], [23, 22], [22, 23]]) d(x, y, 1, 1, null);
    d(6, 22, 16, 1, sk2); d(7, 23, 14, 1, sk3);
    const st = L.style;
    const hairShine = (x, y, w) => { d(x, y, w, 1, hr2); d(x - 1, y + 1, 2, 1, hr2); };
    if (dir === 0) {
      d(3, 14, 1, 4, sk); d(24, 14, 1, 4, sk); d(3, 15, 1, 2, sk2); d(24, 15, 1, 2, sk2);
      // 臉
      if (pose === 'sad') { d(9, 16, 3, 1, eye); d(16, 16, 3, 1, eye); d(8, 15, 1, 1, eye); d(19, 15, 1, 1, eye); }
      else {
        d(9, 13, 3, 5, eye); d(16, 13, 3, 5, eye); d(9, 17, 3, 1, '#5a4a8a'); d(16, 17, 3, 1, '#5a4a8a');
        d(9, 13, 1, 2, '#ffffff'); d(16, 13, 1, 2, '#ffffff'); d(11, 16, 1, 1, '#c8c8ff'); d(18, 16, 1, 1, '#c8c8ff');
      }
      d(7, 19, 3, 1, '#ff9aa0'); d(18, 19, 3, 1, '#ff9aa0'); d(13, 18, 2, 1, sk3);
      if (pose === 'cheer') { d(12, 20, 4, 3, '#8a2a2a'); d(13, 22, 2, 1, '#ff7a8a'); d(12, 20, 4, 1, '#ffffff'); }
      else if (pose === 'sad') { d(12, 21, 1, 1, mouth); d(13, 20, 2, 1, mouth); d(15, 21, 1, 1, mouth); }
      else { d(12, 20, 1, 1, mouth); d(13, 21, 2, 1, mouth); d(15, 20, 1, 1, mouth); }
      // 頭髮
      if (st === 'old') {
        d(4, 10, 2, 8, hr); d(22, 10, 2, 8, hr); d(6, 8, 3, 2, hr); d(19, 8, 3, 2, hr); d(10, 7, 6, 1, '#fff3e6'); d(9, 8, 2, 1, '#fff3e6');
        d(8, 11, 4, 2, hr); d(16, 11, 4, 2, hr);
        d(6, 20, 16, 5, hr); d(8, 25, 12, 1, hr); d(12, 20, 4, 2, '#b0504a'); d(13, 21, 2, 1, '#8a3a3a'); for (let x = 7; x < 21; x += 3) d(x, 22, 1, 2, shade(hr, .85));
      } else if (st === 'straw') {
        d(4, 12, 2, 6, hr); d(22, 12, 2, 6, hr); d(6, 12, 4, 2, hr); d(18, 12, 4, 2, hr); d(11, 12, 2, 1, hr);
        const sw = '#f2cf6a', sw2 = '#d8a84a', sw3 = '#fff0a8';
        d(6, 2, 16, 8, sw); d(8, 0, 12, 2, sw); for (let y = 2; y < 8; y += 2) for (let x = 7 + (y % 4); x < 21; x += 4) d(x, y, 2, 1, sw2);
        d(8, 1, 4, 1, sw3); d(7, 2, 2, 2, sw3);
        d(6, 7, 16, 2, '#e2493a'); d(6, 7, 16, 1, '#ff7060');
        d(0, 9, 28, 3, sw); d(0, 11, 28, 1, sw2); d(0, 9, 2, 2, sw2); d(26, 9, 2, 2, sw2); d(3, 9, 6, 1, sw3);
      } else if (st === 'cap') {
        const cp = L.cap;
        d(4, 3, 20, 9, cp); d(6, 2, 16, 1, cp); d(8, 4, 6, 2, shade(cp, 1.3)); d(13, 3, 2, 1, shade(cp, .7));
        d(2, 11, 24, 3, shade(cp, .75)); d(2, 11, 24, 1, shade(cp, .9)); d(12, 6, 4, 3, '#ffffff'); d(13, 7, 2, 1, cp);
        d(4, 14, 2, 4, hr); d(22, 14, 2, 4, hr);
      } else {
        d(4, 5, 20, 7, hr); d(6, 3, 16, 2, hr); d(8, 2, 12, 1, hr);
        d(4, 12, 2, 6, hr); d(22, 12, 2, 6, hr); d(6, 12, 4, 2, hr); d(18, 12, 4, 2, hr); d(11, 12, 3, 2, hr); d(12, 14, 1, 1, hr); d(15, 12, 2, 1, hr);
        hairShine(8, 5, 6);
        d(10, 7, 1, 4, hrD); d(17, 6, 1, 5, hrD); d(14, 8, 1, 3, hrD); d(7, 9, 1, 3, hrD); d(20, 9, 1, 3, hrD);
        if (st === 'spiky') { d(6, 1, 2, 3, hr); d(10, 0, 2, 3, hr); d(16, 0, 2, 3, hr); d(20, 1, 2, 3, hr); d(3, 4, 2, 2, hr); d(23, 4, 2, 2, hr); d(5, 2, 1, 2, hr); d(13, 1, 2, 2, hr); }
        if (st === 'long') { d(2, 10, 4, 20, hr); d(22, 10, 4, 20, hr); d(2, 12, 1, 16, hrD); d(25, 12, 1, 16, hrD); d(4, 28, 2, 2, hrD); d(22, 28, 2, 2, hrD); d(3, 11, 1, 6, hr2); }
        if (st === 'pony') { d(24, 7, 4, 4, hr); d(24, 11, 4, 9, hr); d(25, 20, 2, 2, hr); d(24, 8, 2, 2, '#ff5a7a'); d(26, 12, 1, 6, hrD); }
        if (st === 'bun') { d(9, 0, 10, 4, hr); d(8, 1, 12, 2, hr); d(11, 0, 3, 1, hr2); d(10, 3, 8, 1, hrD); }
        if (st === 'band') { d(4, 8, 20, 2, L.band); d(4, 8, 20, 1, shade(L.band, 1.3)); }
      }
    } else if (dir === 1) {
      if (st === 'straw') {
        d(4, 10, 20, 12, hr); d(8, 12, 1, 8, hrD); d(14, 12, 1, 9, hrD); d(19, 12, 1, 8, hrD);
        const sw = '#f2cf6a', sw2 = '#d8a84a'; d(6, 2, 16, 8, sw); d(8, 0, 12, 2, sw); for (let y = 2; y < 8; y += 2) for (let x = 7 + (y % 4); x < 21; x += 4) d(x, y, 2, 1, sw2);
        d(6, 7, 16, 2, '#e2493a'); d(0, 9, 28, 3, sw); d(0, 9, 28, 1, sw2);
      } else if (st === 'cap') { const cp = L.cap; d(4, 3, 20, 10, cp); d(6, 2, 16, 1, cp); d(4, 13, 20, 8, hr); d(10, 12, 8, 2, shade(cp, .7)); d(11, 13, 6, 1, '#e9f0f5'); }
      else if (st === 'old') { d(4, 12, 20, 10, hr); d(6, 8, 16, 4, sk2); d(10, 8, 6, 1, '#fff3e6'); }
      else {
        d(4, 5, 20, 17, hr); d(6, 3, 16, 2, hr); d(8, 2, 12, 1, hr); hairShine(8, 5, 8);
        for (const x of [8, 12, 16, 20]) d(x, 9, 1, 11, hrD);
        if (st === 'spiky') { d(6, 1, 2, 3, hr); d(10, 0, 2, 3, hr); d(16, 0, 2, 3, hr); d(20, 1, 2, 3, hr); }
        if (st === 'long') { d(2, 10, 24, 20, hr); d(4, 26, 20, 4, hrD); for (const x of [6, 10, 14, 18, 22]) d(x, 14, 1, 14, hrD); }
        if (st === 'pony') { d(12, 20, 4, 10, hr); d(12, 20, 4, 2, '#ff5a7a'); d(13, 23, 1, 6, hrD); }
        if (st === 'bun') { d(9, 0, 10, 4, hr); d(8, 1, 12, 2, hr); }
        if (st === 'band') { d(4, 8, 20, 2, L.band); d(2, 8, 2, 6, L.band); }
      }
      d(8, 22, 12, 2, sk2);
    } else {
      // 側面（臉朝右）
      if (pose === 'sad') d(17, 16, 3, 1, eye);
      else { d(17, 13, 3, 5, eye); d(17, 17, 3, 1, '#5a4a8a'); d(18, 13, 1, 2, '#ffffff'); }
      d(19, 19, 3, 1, '#ff9aa0'); d(24, 16, 1, 3, sk); d(24, 18, 1, 1, sk2);
      if (pose === 'cheer') { d(20, 20, 3, 3, '#8a2a2a'); } else { d(20, 21, 3, 1, mouth); d(22, 20, 1, 1, mouth); }
      if (st === 'straw') {
        d(4, 10, 10, 10, hr); d(16, 12, 4, 2, hr);
        const sw = '#f2cf6a', sw2 = '#d8a84a'; d(6, 2, 16, 8, sw); d(8, 0, 12, 2, sw); for (let y = 2; y < 8; y += 2) for (let x = 7 + (y % 4); x < 21; x += 4) d(x, y, 2, 1, sw2);
        d(6, 7, 16, 2, '#e2493a'); d(0, 9, 28, 3, sw); d(0, 11, 28, 1, sw2); d(16, 2, 4, 1, '#fff0a8');
      } else if (st === 'cap') { const cp = L.cap; d(4, 3, 20, 9, cp); d(6, 2, 16, 1, cp); d(16, 11, 12, 3, shade(cp, .75)); d(4, 12, 10, 8, hr); d(10, 5, 6, 2, shade(cp, 1.3)); }
      else if (st === 'old') { d(4, 10, 8, 10, hr); d(18, 20, 6, 5, hr); d(20, 21, 3, 1, '#b0504a'); d(16, 11, 6, 2, hr); d(10, 7, 6, 1, '#fff3e6'); }
      else {
        d(4, 5, 20, 7, hr); d(6, 3, 16, 2, hr); d(8, 2, 12, 1, hr); d(4, 12, 10, 8, hr); d(18, 12, 4, 2, hr); hairShine(12, 5, 6);
        d(8, 8, 1, 10, hrD); d(11, 7, 1, 8, hrD); d(16, 7, 1, 4, hrD);
        if (st === 'spiky') { d(8, 1, 2, 3, hr); d(12, 0, 2, 3, hr); d(18, 0, 2, 3, hr); d(22, 2, 2, 3, hr); d(2, 6, 2, 4, hr); }
        if (st === 'long') { d(2, 10, 10, 20, hr); d(4, 14, 1, 14, hrD); d(8, 14, 1, 14, hrD); }
        if (st === 'pony') { d(0, 7, 4, 4, hr); d(0, 11, 4, 10, hr); d(2, 8, 2, 2, '#ff5a7a'); d(1, 13, 1, 6, hrD); }
        if (st === 'bun') { d(6, 0, 8, 5, hr); d(7, 0, 3, 1, hr2); }
        if (st === 'band') { d(4, 8, 20, 2, L.band); d(2, 8, 2, 6, L.band); }
      }
      d(12, 14, 3, 4, sk); d(13, 15, 1, 2, sk2);
    }
  });
}
const CCACHE = {};
function charSpr(L, dir, fr, pose) {
  const k = L.id + dir + fr + pose;
  return CCACHE[k] || (CCACHE[k] = S2(charCanvas(L, dir, fr, pose)));
}

// ================= 建築 =================
const BSPR = {};
const grain = (d, x, y, w, h, col, seed) => { const rand = mulberry(seed); for (let i = 0; i < w * h / 14; i++) d(x + Math.floor(rand() * (w - 3)), y + Math.floor(rand() * h), 2 + Math.floor(rand() * 3), 1, col); };
BSPR.catcher = S2(paint2(16, 26, (r, d) => {
  d(2, 6, 2, 28, '#8a5530'); d(28, 6, 2, 28, '#8a5530'); d(2, 6, 1, 28, '#c0844e'); d(28, 6, 1, 28, '#c0844e'); d(1, 4, 4, 2, '#5e3820'); d(27, 4, 4, 2, '#5e3820');
  // 布做的漏斗
  d(2, 6, 28, 2, '#efe3c6'); d(4, 8, 24, 2, '#e6d8b8'); d(6, 10, 20, 2, '#d8c8a2'); d(8, 12, 16, 2, '#c9b68e'); d(12, 14, 8, 2, '#a9b5c1');
  d(2, 6, 28, 1, '#ffffff'); for (let x = 6; x < 28; x += 6) d(x, 7, 1, 5, '#c9b68e'); d(10, 9, 12, 2, '#9ad8ff'); d(12, 11, 8, 1, '#bfeaff');
  d(14, 16, 4, 4, '#6c7885'); d(14, 16, 1, 4, '#a9b5c1');
  // 藍色水桶
  d(6, 20, 20, 32, '#3b7dd8'); d(6, 20, 20, 4, '#22549e'); d(8, 20, 16, 2, '#86c8ff'); d(9, 21, 14, 1, '#2c63b8');
  d(6, 28, 20, 2, '#22549e'); d(6, 40, 20, 2, '#22549e'); d(6, 29, 20, 1, '#5a9ae8'); d(6, 41, 20, 1, '#5a9ae8');
  d(8, 24, 2, 26, '#86c8ff'); d(11, 25, 1, 24, '#6ab0f0'); d(22, 24, 4, 28, '#2c63b8'); d(24, 24, 1, 28, '#22549e');
  d(6, 50, 20, 2, '#22549e');
}));
BSPR.grill = S2(paint2(16, 18, (r, d) => {
  d(2, 16, 28, 20, '#a0a0a0'); d(2, 16, 28, 2, '#c8c8c8');
  for (let row = 0; row < 6; row++) { const y = 18 + row * 3; d(2, y + 2, 28, 1, '#6e6e6e'); for (let x = (row % 2) * 4 + 1; x < 30; x += 8) d(x, y, 1, 2, '#6e6e6e'); }
  d(4, 18, 4, 2, '#b8b8b8'); d(18, 24, 5, 2, '#b8b8b8'); d(8, 30, 4, 2, '#8a8a8a');
  d(8, 22, 16, 10, '#2a1a14'); d(8, 22, 16, 2, '#1a0e0a'); d(9, 31, 14, 1, '#5a3020');
  d(2, 12, 28, 4, '#3a3a3a'); d(2, 12, 28, 1, '#6a6a6a'); for (let x = 4; x < 30; x += 3) d(x, 12, 1, 4, '#888888');
  d(26, 4, 4, 8, '#6c7885'); d(26, 4, 1, 8, '#a9b5c1'); d(25, 3, 6, 2, '#4a5460');
}));
BSPR.bed = S2(paint2(16, 16, (r, d) => {
  d(0, 2, 32, 8, '#c0844e'); d(0, 2, 32, 2, '#e6b27a'); grain(d, 1, 4, 30, 5, '#a86a3a', 3); d(2, 0, 3, 3, '#8a5530'); d(27, 0, 3, 3, '#8a5530');
  d(0, 10, 32, 20, '#8a5530'); d(2, 10, 28, 17, '#efe3c6');
  d(4, 10, 24, 6, '#ffffff'); d(4, 15, 24, 1, '#d6dee6'); d(6, 11, 6, 1, '#f0f4f8');
  d(2, 18, 28, 10, '#5a9ae0'); d(2, 18, 28, 2, '#86c8ff');
  for (let y = 20; y < 28; y += 4) for (let x = 2 + (y % 8 ? 0 : 4); x < 30; x += 8) d(x, y, 4, 4, '#7ab4f0');
  d(2, 27, 28, 1, '#3a7ac0'); d(0, 28, 4, 4, '#5e3820'); d(28, 28, 4, 4, '#5e3820');
}));
BSPR.chest = S2(paint2(16, 14, (r, d) => {
  d(2, 2, 28, 10, '#c0844e'); d(4, 0, 24, 2, '#c0844e'); d(4, 2, 24, 2, '#e6b27a'); grain(d, 3, 4, 26, 7, '#a86a3a', 9);
  d(2, 12, 28, 16, '#e6b27a'); d(2, 12, 28, 2, '#8a5530'); d(2, 26, 28, 2, '#8a5530'); grain(d, 3, 15, 26, 10, '#c89058', 4);
  for (const x of [6, 22]) { d(x, 0, 4, 28, '#6c7885'); d(x, 0, 1, 28, '#c4cdd6'); for (let y = 3; y < 28; y += 7) d(x + 2, y, 1, 1, '#e9f0f5'); }
  d(14, 10, 4, 6, '#ffd23f'); d(14, 10, 4, 1, '#fff3a8'); d(15, 12, 2, 3, '#5e3820');
}));
BSPR.planter = S2(paint2(16, 10, (r, d) => {
  d(0, 0, 32, 20, '#c0844e'); d(0, 0, 32, 2, '#e6b27a'); d(2, 2, 28, 6, '#6b4126'); d(2, 2, 28, 2, '#4e2e18');
  const rand = mulberry(5); for (let i = 0; i < 14; i++) d(3 + Math.floor(rand() * 26), 4 + Math.floor(rand() * 4), 1, 1, '#8a5a36');
  d(0, 12, 32, 2, '#8a5530'); d(0, 18, 32, 2, '#8a5530'); d(10, 8, 2, 12, '#8a5530'); d(20, 8, 2, 12, '#8a5530');
  grain(d, 1, 9, 30, 9, '#a86a3a', 12); for (const x of [2, 13, 23]) d(x, 14, 1, 1, '#6c7885');
}));
BSPR.flower = S2(paint2(12, 14, (r, d) => {
  d(10, 8, 2, 10, '#2f8a3a'); d(4, 10, 2, 8, '#2f8a3a'); d(18, 8, 2, 10, '#2f8a3a'); d(6, 13, 4, 2, '#5cbf4a'); d(14, 12, 4, 2, '#5cbf4a'); d(12, 15, 3, 1, '#5cbf4a');
  const fl = (x, y, c, c2) => { d(x + 1, y, 3, 1, c); d(x, y + 1, 5, 3, c); d(x + 1, y + 4, 3, 1, c); d(x + 2, y + 2, 1, 1, c2); d(x + 1, y + 1, 1, 1, '#ffffff'); };
  fl(8, 3, '#ff7fa6', '#ffd23f'); fl(2, 7, '#ffd23f', '#f39030'); fl(16, 3, '#9a6ae0', '#ffffff');
  d(4, 18, 16, 10, '#d0603a'); d(2, 18, 20, 3, '#e8804a'); d(2, 18, 20, 1, '#ffa070'); d(16, 21, 3, 7, '#a8482a'); d(5, 22, 2, 4, '#e8804a');
}));
BSPR.lantern = S2(paint2(12, 24, (r, d) => {
  d(10, 8, 4, 40, '#8a5530'); d(10, 8, 1, 40, '#c0844e'); d(12, 6, 10, 2, '#8a5530'); d(18, 8, 1, 4, '#2b1d14');
  d(14, 12, 10, 12, '#e2493a'); d(16, 12, 6, 12, '#ff7a5a'); d(14, 12, 10, 2, '#2b1d14'); d(14, 22, 10, 2, '#2b1d14');
  for (let y = 15; y < 22; y += 2) d(14, y, 10, 1, '#c8362a'); d(17, 14, 2, 8, '#ffb08a');
  d(18, 24, 2, 4, '#ffd23f'); d(17, 27, 4, 1, '#ffd23f'); d(6, 44, 12, 4, '#5e3820'); d(6, 44, 12, 1, '#8a5530');
}));
BSPR.lookout = S2(paint2(16, 46, (r, d) => {
  d(4, 28, 4, 64, '#8a5530'); d(24, 28, 4, 64, '#8a5530'); d(4, 28, 1, 64, '#c0844e'); d(24, 28, 1, 64, '#c0844e');
  for (let y = 36; y < 88; y += 16) for (let i = 0; i < 16; i++) { d(8 + i, y + i, 2, 1, '#8a5530'); d(23 - i, y + i, 2, 1, '#8a5530'); }
  for (let y = 34; y < 90; y += 6) d(14, y, 4, 2, '#c0844e');
  d(0, 26, 32, 6, '#c0844e'); d(0, 26, 32, 2, '#e6b27a'); d(0, 31, 32, 1, '#5e3820'); grain(d, 1, 28, 30, 3, '#a86a3a', 7);
  d(0, 14, 2, 12, '#8a5530'); d(30, 14, 2, 12, '#8a5530'); d(0, 14, 32, 2, '#8a5530'); d(0, 14, 32, 1, '#c0844e');
  for (let x = 5; x < 30; x += 5) d(x, 16, 1, 10, '#8a5530');
  d(14, 0, 4, 14, '#5e3820');
  for (let i = 0; i < 6; i++) d(14 - i * 2 - 2, 2 + i * 2, (i + 1) * 4 + 4, 2, i % 2 ? '#ffffff' : '#e2493a');
  d(2, 12, 28, 2, '#a32c2a');
}));
BSPR.sail = S2(paint2(22, 46, (r, d) => {
  d(20, 0, 4, 92, '#8a5530'); d(20, 0, 1, 92, '#c0844e'); d(2, 72, 40, 4, '#5e3820'); d(2, 72, 40, 1, '#8a5530');
  for (let y = 6; y < 72; y++) { const w = Math.round((y - 6) / 66 * 18) + 1; d(20 - w, y, w, 1, '#efe3c6'); const w2 = Math.round((y - 6) / 66 * 16); d(24, y, w2, 1, '#e8dcc0'); }
  for (let y = 18; y < 72; y += 12) { const w = Math.round((y - 6) / 66 * 18); d(20 - w, y, w, 1, '#d8c8a2'); }
  d(8, 52, 8, 8, '#5a9ae0'); d(8, 52, 8, 1, '#86c8ff'); for (let i = 8; i < 16; i += 2) { d(i, 52, 1, 1, '#2b1d14'); d(i, 59, 1, 1, '#2b1d14'); }
  d(26, 28, 6, 8, '#e2493a'); d(26, 28, 6, 1, '#ff7060'); d(3, 66, 16, 1, '#c9b68e'); d(24, 66, 14, 1, '#c9b68e');
  for (let y = 10; y < 70; y += 6) d(18, y, 2, 1, '#8a5530');
}));
BSPR.windmill = S2(paint2(16, 40, (r, d) => {
  d(14, 16, 4, 52, '#6c7885'); d(14, 16, 1, 52, '#c4cdd6'); for (let y = 20; y < 64; y += 8) d(13, y, 6, 1, '#4a5460');
  d(6, 64, 20, 16, '#c0844e'); d(6, 64, 20, 2, '#e6b27a'); d(6, 72, 20, 1, '#8a5530'); grain(d, 7, 66, 18, 12, '#a86a3a', 21); d(14, 70, 4, 10, '#5e3820'); d(16, 74, 1, 1, '#ffd23f');
}));
BSPR.fishspot = S2(paint2(16, 18, (r, d) => {
  d(20, 22, 10, 12, '#3b7dd8'); d(20, 22, 10, 2, '#86c8ff'); d(21, 24, 1, 9, '#86c8ff'); d(28, 24, 2, 10, '#2c63b8'); d(20, 26, 10, 1, '#22549e');
  d(22, 18, 6, 4, '#86c8ff'); d(22, 18, 2, 1, '#e9f0f5'); d(25, 15, 4, 4, '#3b7dd8'); d(27, 14, 3, 2, '#2c63b8');
  d(2, 4, 2, 30, '#8a5530'); d(6, 4, 2, 30, '#8a5530'); d(2, 12, 6, 2, '#c0844e'); d(2, 24, 6, 2, '#c0844e'); d(4, 0, 2, 6, '#5e3820'); d(0, 2, 2, 8, '#c0844e');
  d(8, 6, 1, 20, '#5e3820'); d(9, 7, 1, 2, '#a9b5c1');
}));
BSPR.stairs = S2(paint2(16, 16 + FH, (r, d) => {
  const h = (16 + FH) * D;
  d(2, 0, 4, h, '#8a5530'); d(26, 0, 4, h, '#8a5530'); d(2, 0, 1, h, '#c0844e'); d(26, 0, 1, h, '#c0844e');
  for (let y = 2; y < h - 4; y += 8) { d(6, y, 20, 6, '#e6b27a'); d(6, y, 20, 1, '#f6d09a'); d(6, y + 5, 20, 1, '#a86a3a'); d(8, y + 2, 5, 1, '#d09a62'); d(17, y + 3, 6, 1, '#d09a62'); d(7, y + 2, 1, 1, '#6c7885'); d(24, y + 2, 1, 1, '#6c7885'); }
  d(0, h - 4, 32, 4, '#5e3820');
}));
const ROOMS = [['#3b7dd8', '#2a5fae'], ['#3aa860', '#27804a'], ['#e2493a', '#a83226'], ['#f2a33a', '#c07a20']].map(([a, b2], vi) => S2(paint2(16, 25, (r, d) => {
  d(0, 8, 32, 42, a); for (let x = 2; x < 32; x += 4) { d(x, 11, 1, 37, b2); d(x + 1, 11, 1, 37, shade(a, 1.12)); }
  d(0, 2, 32, 7, '#6d6d6d'); d(0, 2, 32, 1, '#a8a8a8'); d(0, 8, 32, 2, '#4d4d4d'); for (let x = 3; x < 32; x += 6) d(x, 4, 1, 1, '#d0d0d0');
  d(4, 26, 10, 24, '#6b4126'); d(6, 28, 6, 22, '#8a5530'); d(6, 28, 6, 1, '#a86a3a'); d(10, 38, 2, 2, '#ffd23f'); d(7, 31, 4, 4, '#a86a3a');
  d(18, 18, 10, 10, '#2b1d14'); d(19, 19, 8, 8, '#ffd87a'); d(22, 19, 1, 8, '#2b1d14'); d(19, 22, 8, 1, '#2b1d14'); d(19, 19, 3, 2, '#fff6c8');
  d(16, 30, 14, 4, '#8a5530'); d(16, 30, 14, 1, '#c0844e'); d(17, 27, 3, 3, '#5cbf4a'); d(21, 26, 3, 4, '#2f8a3a'); d(25, 27, 3, 3, '#5cbf4a'); d(18, 26, 1, 1, '#ff7fa6'); d(26, 26, 1, 1, vi === 3 ? '#e2493a' : '#ffd23f');
  d(0, 48, 32, 2, b2); d(30, 10, 2, 40, b2);
})));
BSPR.room = ROOMS[0];
BSPR.awning = S2(paint2(16, 22, (r, d) => {
  d(2, 8, 2, 36, '#8a5530'); d(28, 8, 2, 36, '#8a5530'); d(2, 8, 1, 36, '#c0844e');
  for (let x = 0; x < 32; x += 4) d(x, 0, 4, 10, (x / 4) % 2 ? '#ffffff' : '#3cc4b4');
  d(0, 0, 32, 2, '#2a9a8c'); for (let x = 0; x < 32; x += 4) { d(x, 10, 4, 1, (x / 4) % 2 ? '#ffffff' : '#3cc4b4'); d(x + 1, 11, 2, 1, (x / 4) % 2 ? '#ffffff' : '#3cc4b4'); }
  d(0, 2, 32, 1, '#9aeee0');
  d(20, 30, 10, 3, '#c0844e'); d(20, 30, 10, 1, '#e6b27a'); d(22, 33, 2, 11, '#8a5530'); d(27, 33, 2, 11, '#8a5530');
  d(22, 25, 3, 5, '#86c8ff'); d(22, 25, 3, 1, '#e9f0f5'); d(26, 27, 3, 3, '#ffd23f'); d(27, 26, 1, 1, '#2f8a3a');
}));
BSPR.tank = S2(paint2(16, 32, (r, d) => {
  d(4, 32, 4, 32, '#6c7885'); d(24, 32, 4, 32, '#6c7885'); d(4, 32, 1, 32, '#c4cdd6');
  for (let i = 0; i < 16; i++) { d(8 + i, 36 + i, 2, 1, '#6c7885'); d(23 - i, 36 + i, 2, 1, '#6c7885'); }
  d(0, 28, 32, 6, '#c0844e'); d(0, 28, 32, 2, '#e6b27a'); d(0, 33, 32, 1, '#5e3820');
  d(4, 4, 24, 24, '#3b7dd8'); d(6, 0, 20, 4, '#22549e'); d(8, 0, 16, 1, '#5a9ae8'); d(4, 10, 24, 2, '#22549e'); d(4, 20, 24, 2, '#22549e');
  d(6, 4, 2, 24, '#86c8ff'); d(9, 5, 1, 22, '#6ab0f0'); d(24, 4, 4, 24, '#2c63b8');
  for (const y of [11, 21]) for (let x = 6; x < 28; x += 4) d(x, y, 1, 1, '#c4cdd6');
  d(14, 13, 4, 6, '#1d4a8a'); d(15, 14, 2, 4, '#9ad8ff');
  d(28, 16, 4, 2, '#a9b5c1'); d(30, 16, 2, 48, '#a9b5c1'); d(30, 16, 1, 48, '#e9f0f5');
}));
BSPR.net = S2(paint2(16, 14, (r, d) => {
  d(0, 0, 4, 28, '#8a5530'); d(28, 0, 4, 28, '#8a5530'); d(0, 0, 32, 4, '#c0844e'); d(0, 0, 32, 1, '#e6b27a');
  for (let x = 5; x < 28; x += 4) d(x, 4, 1, 20, '#efe3c6'); for (let y = 7; y < 26; y += 4) d(4, y, 24, 1, '#efe3c6');
  d(8, 16, 9, 6, '#e6b27a'); d(8, 16, 9, 1, '#f6d6a6'); d(19, 18, 5, 5, '#3b7dd8');
}));

// ================= 木板與海水 =================
const PLANK_TEX = (light, seed) => HD(paint2(16, 16, (r, d) => {
  const rand = mulberry(seed);
  const cols = light ? ['#f2c68c', '#ecbc80', '#f6cc94', '#eec286'] : ['#d9a46c', '#cf9a62', '#e0ad75', '#d39e66'];
  for (let row = 0; row < 4; row++) {
    const y = row * 8, c = cols[(row + seed) % 4];
    d(0, y, 32, 8, c); d(0, y, 32, 1, shade(c, 1.12)); d(0, y + 6, 32, 1, shade(c, .82)); d(0, y + 7, 32, 1, light ? '#8a5530' : '#6b4126');
    for (let i = 0; i < 4; i++) d(Math.floor(rand() * 26), y + 2 + Math.floor(rand() * 4), 3 + Math.floor(rand() * 5), 1, shade(c, .88));
    const cut = 6 + Math.floor(rand() * 20); d(cut, y, 1, 7, light ? '#a06a3a' : '#8a5530'); d(cut + 1, y + 1, 1, 5, shade(c, 1.08));
    if (rand() < .4) { const kx = 3 + Math.floor(rand() * 24); d(kx, y + 3, 3, 2, shade(c, .75)); d(kx + 1, y + 3, 1, 1, shade(c, .6)); }
    const nx = (row + seed) % 2 ? 2 : 28; d(nx, y + 3, 2, 2, shade(c, .55)); d(nx, y + 3, 1, 1, shade(c, .8));
  }
}));
const PLANK = [0, 1, 2, 3].map(v => PLANK_TEX(false, v * 31 + 5));
const PLANK2 = [0, 1, 2, 3].map(v => PLANK_TEX(true, v * 17 + 3));
const WATER = HD(paint2(64, 64, (r, d) => {
  const rand = mulberry(7);
  for (let i = 0; i < 46; i++) {
    const x = Math.floor(rand() * 128), y = Math.floor(rand() * 128), w = 4 + Math.floor(rand() * 8);
    d(x, y, w, 1, 'rgba(255,255,255,.22)'); d(x + 2, y - 1, Math.max(2, w - 4), 1, 'rgba(255,255,255,.12)'); d(x - 1, y + 1, w + 2, 1, 'rgba(10,40,110,.12)');
  }
  for (let i = 0; i < 30; i++) { const x = Math.floor(rand() * 128), y = Math.floor(rand() * 128); d(x, y, 5, 1, 'rgba(10,40,110,.16)'); }
}));
const WATER2 = HD(paint2(64, 64, (r, d) => {
  const rand = mulberry(11);
  for (let i = 0; i < 22; i++) { const x = Math.floor(rand() * 128), y = Math.floor(rand() * 128), w = 6 + Math.floor(rand() * 10); d(x, y, w, 1, 'rgba(170,225,255,.26)'); d(x + 3, y + 1, w - 4, 1, 'rgba(170,225,255,.12)'); }
}));

// ================= 遠景：沉在海裡的東西 =================
const SCENERY = {
  roof: S2(paint2(30, 16, (r, d) => {
    // 半沉的紅屋頂和煙囪
    for (let i = 0; i < 14; i++) d(30 - i * 2 - 2, 6 + i * 2 - 2, i * 4 + 4, 2, i % 2 ? '#c84a3a' : '#e05a48');
    for (let y = 8; y < 32; y += 4) d(4, y, 52, 1, 'rgba(120,30,20,.35)');
    d(30, 2, 2, 28, '#a83a2a'); d(40, 0, 6, 14, '#8a8a8a'); d(40, 0, 6, 2, '#b8b8b8'); d(41, 2, 1, 12, '#a8a8a8');
    d(20, 18, 8, 8, '#2b3a4a'); d(21, 19, 6, 6, '#4a6a8a'); d(24, 19, 1, 6, '#2b3a4a'); d(21, 21, 6, 1, '#2b3a4a');
    d(2, 28, 56, 4, 'rgba(60,150,230,.55)');
  })),
  tower: S2(paint2(18, 26, (r, d) => {
    // 沉了一半的大樓頂端
    d(2, 6, 32, 46, '#8a96a2'); d(2, 6, 32, 3, '#b8c2cc'); d(30, 6, 4, 46, '#6c7885'); d(0, 4, 36, 3, '#6c7885');
    for (let y = 12; y < 50; y += 8) for (let x = 5; x < 30; x += 7) { d(x, y, 5, 5, '#2b3a4a'); d(x, y, 2, 2, '#5a7a9a'); }
    d(19, 20, 5, 5, '#1a2028'); d(26, 36, 5, 5, '#1a2028');
    d(8, 0, 2, 6, '#6c7885'); d(24, 1, 1, 5, '#6c7885'); d(26, 0, 1, 3, '#6c7885');
    d(4, 8, 6, 4, '#5cbf4a'); d(22, 7, 8, 3, '#5cbf4a'); d(5, 7, 3, 1, '#a8e070');
  })),
  buoy: S2(paint2(8, 12, (r, d) => {
    d(4, 8, 8, 14, '#e2493a'); d(4, 12, 8, 4, '#ffffff'); d(4, 8, 2, 14, '#ff8a6a'); d(10, 8, 2, 14, '#a32c2a');
    d(7, 2, 2, 6, '#6c7885'); d(6, 0, 4, 3, '#ffd23f'); d(2, 21, 12, 2, '#a32c2a');
  })),
  rock: S2(paint2(16, 9, (r, d) => {
    d(4, 4, 22, 12, '#7d858c'); d(8, 1, 14, 4, '#9aa2aa'); d(2, 8, 28, 8, '#6a7278'); d(9, 2, 6, 2, '#c4ccd2'); d(5, 5, 4, 3, '#a8b0b8');
    d(10, 9, 3, 2, '#5a6268'); d(20, 6, 4, 2, '#5a6268'); d(13, 3, 3, 1, '#ffffff'); d(17, 4, 2, 1, '#ffffff');
    d(14, 0, 4, 2, '#ffffff'); d(13, 1, 1, 1, '#2b1d14'); d(18, 0, 2, 1, '#f39030'); d(15, 2, 2, 1, '#e0e0e0');
    d(0, 15, 32, 3, 'rgba(60,150,230,.5)');
  })),
  weed: HD(paint2(14, 8, (r, d) => {
    const rand = mulberry(3); for (let i = 0; i < 26; i++) { const x = Math.floor(rand() * 24) + 2, y = Math.floor(rand() * 12) + 2; d(x, y, 3, 2, i % 3 ? 'rgba(70,150,80,.7)' : 'rgba(120,190,90,.75)'); }
    d(10, 6, 3, 3, 'rgba(255,200,80,.8)');
  })),
  lamp: S2(paint2(8, 16, (r, d) => {
    d(7, 6, 2, 26, '#4a5460'); d(7, 6, 1, 26, '#8a96a2'); d(4, 2, 8, 4, '#3a4450'); d(5, 5, 6, 2, '#ffe9a0'); d(6, 0, 4, 2, '#3a4450');
    d(2, 28, 12, 3, 'rgba(60,150,230,.5)');
  })),
};

// ================= 商船、鯊魚、裝飾 =================
const SHIP = S2(paint2(40, 30, (r, d) => {
  // 船身
  for (let y = 0; y < 12; y++) { const inset = Math.round(y * y / 14); d(4 + inset, 44 + y, 72 - inset * 2, 1, y < 2 ? '#e6b27a' : y < 9 ? '#a0522d' : '#7a3a1a'); }
  d(4, 44, 72, 2, '#f2c48e'); d(6, 48, 68, 2, '#ffd23f'); for (let x = 12; x < 70; x += 12) { d(x, 50, 4, 3, '#2b3a4a'); d(x + 1, 51, 2, 1, '#86c8ff'); }
  // 桅杆和帆
  d(38, 4, 3, 40, '#5e3820'); d(38, 4, 1, 40, '#8a5530');
  for (let y = 8; y < 36; y++) { const w = Math.round(6 + (y - 8) * .9); d(41, y, w, 1, (Math.floor((y - 8) / 5)) % 2 ? '#ffffff' : '#3cc4b4'); }
  for (let y = 12; y < 36; y++) { const w = Math.round(4 + (y - 12) * .7); d(37 - w, y, w, 1, '#efe3c6'); }
  d(39, 0, 10, 5, '#e2493a'); d(40, 1, 3, 1, '#ff8a6a');
  // 商人和貨物
  d(14, 34, 10, 10, '#c0844e'); d(14, 34, 10, 2, '#e6b27a'); d(18, 36, 2, 6, '#8a5530');
  d(56, 36, 9, 8, '#3b7dd8'); d(56, 36, 9, 2, '#86c8ff');
  d(26, 30, 8, 8, '#ffd6b0'); d(25, 28, 10, 3, '#5e3820'); d(24, 27, 12, 2, '#3a2a1a'); d(28, 33, 1, 1, '#1e1a1a'); d(31, 33, 1, 1, '#1e1a1a'); d(29, 35, 2, 1, '#b0504a');
  d(26, 38, 8, 6, '#8e5bd6'); d(29, 38, 2, 6, '#ffd23f');
}));
const FIN = S2(paint2(10, 7, (r, d) => {
  for (let y = 0; y < 12; y++) { const w = Math.round(2 + y * .9); d(10 - Math.round(y * .2), y, w, 1, y < 2 ? '#9aa4ae' : '#6c7885'); }
  d(10, 2, 1, 8, '#c4cdd6');
}));
const SHARK_ANGRY = S2(paint2(16, 8, (r, d) => {
  d(2, 6, 28, 8, '#6c7885'); d(4, 4, 22, 2, '#7d8894'); d(4, 12, 24, 3, '#e9f0f5'); d(14, 0, 6, 6, '#6c7885');
  d(6, 8, 2, 2, '#1e1a1a'); for (let x = 3; x < 12; x += 2) { d(x, 12, 1, 2, '#ffffff'); } d(26, 4, 4, 4, '#5a6470'); d(28, 10, 4, 4, '#5a6470');
}));
BSPR.flag = S2(paint2(12, 24, (r, d) => {
  d(4, 4, 2, 44, '#8a5530'); d(4, 4, 1, 44, '#c0844e'); d(1, 44, 8, 4, '#5e3820');
  const cols = ['#e2493a', '#ffd23f', '#3cc4b4', '#3b7dd8', '#ff7fa6'];
  for (let i = 0; i < 5; i++) { const x = 6 + i * 3.4, y = 6 + i * 2; d(Math.round(x), y, 4, 5, cols[i]); d(Math.round(x) + 1, y + 5, 2, 1, cols[i]); }
  d(5, 6, 18, 1, '#efe3c6');
  d(10, 20, 12, 8, '#ffd23f'); d(10, 20, 12, 1, '#fff3a8'); d(14, 22, 4, 4, '#e2493a');
}));
BSPR.chime = S2(paint2(12, 22, (r, d) => {
  d(10, 2, 4, 40, '#8a5530'); d(10, 2, 1, 40, '#c0844e'); d(4, 2, 16, 3, '#5e3820'); d(6, 40, 12, 4, '#5e3820');
  const sh = (x, y, c) => { d(x, y, 4, 4, c); d(x + 1, y + 4, 2, 1, c); d(x + 1, y, 1, 1, '#ffffff'); };
  d(5, 5, 1, 6, '#c9b68e'); d(12, 5, 1, 10, '#c9b68e'); d(19, 5, 1, 7, '#c9b68e');
  sh(3, 11, '#ff9fb4'); sh(10, 15, '#ffe7c2'); sh(17, 12, '#9ad8ff');
  d(8, 22, 8, 6, '#3cc4b4'); d(8, 22, 8, 1, '#9aeee0'); d(11, 24, 2, 2, '#ffd23f');
}));
ICONS.ship = ['.....r......', '.....rtt....', '.....rttt...', '.....rtttt..', '.cc..rxxxx..', 'ccccHrrrrr..', 'wwwwwwwwwwww', '.WWWWWWWWWW.', '..WWWWWWWW..'];
ICSPR.ship = HD(spr(ICONS.ship));
ICONS.fin = ['....m...', '...mm...', '..mmm...', '.mmmm...', 'mmmmmb..', 'BBBBBBBB'];
ICSPR.fin = HD(spr(ICONS.fin));
