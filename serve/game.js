'use strict';
// 端盤小店長 — 走來走去端盤子的漢堡店經營遊戲
const T = THREE;
const $ = id => document.getElementById(id);
const rnd = (a, b) => a + Math.random() * (b - a);
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;

// ---------------- 設定 ----------------
const FOODS = {
  burger: { name: '漢堡', price: 5, t: 2.4, h: .26 },
  drink: { name: '飲料', price: 4, t: 2.0, h: .36 },
  fries: { name: '薯條', price: 6, t: 2.6, h: .32 },
  ice: { name: '霜淇淋', price: 9, t: 3.0, h: .36 },
  // 二樓
  pizza: { name: '披薩', price: 12, t: 3.0, h: .12, floor: 2 },
  donut: { name: '甜甜圈', price: 10, t: 2.6, h: .14, floor: 2 },
  coffee: { name: '咖啡', price: 14, t: 3.2, h: .3, floor: 2 },
};
const OX = 60; // 二樓放在 x = 60 的地方（畫面上看不到一樓）
const floorOf = x => x > 40 ? 2 : 1;
const TIP_MUL = [0.5, 1, 1.6], MOOD_COL = ['#3a8ad8', '#c08a10', '#2f9a3a'];
const ICE_COLORS = ['#ffffff', '#ffb3cf', '#ffe08a'];
// 解鎖格子，照順序出現
const UNLOCKS = [
  { id: 'grill', kind: 'station', food: 'burger', cost: 10, x: -5, z: -8.2, need: [], label: '漢堡烤爐' },
  { id: 'counter', kind: 'counter', cost: 15, x: 0, z: -3, need: ['grill'], label: '櫃台' },
  { id: 't1', kind: 'table', cost: 25, x: -4.6, z: 0.8, need: ['counter'], label: '餐桌' },
  { id: 't2', kind: 'table', cost: 40, x: 4.6, z: 0.8, need: ['t1'], label: '餐桌' },
  { id: 'upg', kind: 'upgrade', cost: 40, x: 6.2, z: -5.4, need: ['t1'], label: '升級台' },
  { id: 'drink', kind: 'station', food: 'drink', cost: 60, x: -1.7, z: -8.2, need: ['t2'], label: '飲料機' },
  { id: 't3', kind: 'table', cost: 80, x: -4.6, z: 4.4, need: ['drink'], label: '餐桌' },
  { id: 'cashier', kind: 'staff', role: 'cashier', cost: 120, x: 3.2, z: -4.9, need: ['t3'], label: '收銀員' },
  { id: 't4', kind: 'table', cost: 120, x: 4.6, z: 4.4, need: ['cashier'], label: '餐桌' },
  { id: 'fries', kind: 'station', food: 'fries', cost: 160, x: 1.7, z: -8.2, need: ['t4'], label: '薯條機' },
  { id: 'runner', kind: 'staff', role: 'runner', cost: 220, x: -3.2, z: -4.9, need: ['fries'], label: '送餐員' },
  { id: 't5', kind: 'table', cost: 200, x: -4.6, z: 8, need: ['runner'], label: '餐桌' },
  { id: 't6', kind: 'table', cost: 260, x: 4.6, z: 8, need: ['t5'], label: '餐桌' },
  { id: 'cleaner', kind: 'staff', role: 'cleaner', cost: 300, x: -1.8, z: 7.2, need: ['t6'], label: '清潔員' },
  { id: 'expand', kind: 'expand', cost: 600, x: 6.4, z: 3.6, need: ['cleaner'], label: '開放露台' },
  { id: 'ice', kind: 'station', food: 'ice', cost: 500, x: 5, z: -8.2, need: ['expand'], label: '霜淇淋機' },
  { id: 'e1', kind: 'table', cost: 300, x: 9.6, z: 0.6, need: ['expand'], label: '露台餐桌' },
  { id: 'e2', kind: 'table', cost: 350, x: 13.4, z: 0.6, need: ['e1'], label: '露台餐桌' },
  { id: 'runner2', kind: 'staff', role: 'runner', cost: 700, x: -6, z: -6.8, need: ['ice'], label: '送餐員' },
  { id: 'e3', kind: 'table', cost: 400, x: 9.6, z: 4.4, need: ['e2'], label: '露台餐桌' },
  { id: 'e4', kind: 'table', cost: 450, x: 13.4, z: 4.4, need: ['e3'], label: '露台餐桌' },
  { id: 'cleaner2', kind: 'staff', role: 'cleaner', cost: 800, x: 11.5, z: 8.6, need: ['e4'], label: '清潔員' },
  { id: 'e5', kind: 'table', cost: 500, x: 9.6, z: 8.2, need: ['e4'], label: '露台餐桌' },
  { id: 'e6', kind: 'table', cost: 550, x: 13.4, z: 8.2, need: ['e5'], label: '露台餐桌' },
  // 二樓：搭電扶梯上去
  { id: 'esc', kind: 'esc', cost: 2500, x: -6.3, z: -1.6, need: ['e6'], label: '電扶梯' },
  { id: 'pizza', kind: 'station', food: 'pizza', cost: 800, x: OX - 5, z: -8.2, need: ['esc'], label: '披薩烤箱' },
  { id: 'counter2', kind: 'counter', cost: 1000, x: OX, z: -3, need: ['pizza'], label: '二樓櫃台' },
  { id: 'f1', kind: 'table', cost: 1000, x: OX - 4.6, z: 0.8, need: ['counter2'], label: '餐桌' },
  { id: 'f2', kind: 'table', cost: 1300, x: OX + 4.6, z: 0.8, need: ['f1'], label: '餐桌' },
  { id: 'donut', kind: 'station', food: 'donut', cost: 1800, x: OX - 1.7, z: -8.2, need: ['f2'], label: '甜甜圈機' },
  { id: 'f3', kind: 'table', cost: 1800, x: OX - 4.6, z: 4.4, need: ['donut'], label: '餐桌' },
  { id: 'cashier2', kind: 'staff', role: 'cashier', cost: 2400, x: OX + 3.2, z: -4.9, need: ['f3'], label: '收銀員' },
  { id: 'f4', kind: 'table', cost: 2400, x: OX + 4.6, z: 4.4, need: ['cashier2'], label: '餐桌' },
  { id: 'coffee', kind: 'station', food: 'coffee', cost: 3000, x: OX + 1.7, z: -8.2, need: ['f4'], label: '咖啡機' },
  { id: 'runner3', kind: 'staff', role: 'runner', cost: 3500, x: OX - 3.2, z: -4.9, need: ['coffee'], label: '送餐員' },
  { id: 'f5', kind: 'table', cost: 3000, x: OX - 4.6, z: 8, need: ['runner3'], label: '餐桌' },
  { id: 'f6', kind: 'table', cost: 3500, x: OX + 4.6, z: 8, need: ['f5'], label: '餐桌' },
  { id: 'cleaner3', kind: 'staff', role: 'cleaner', cost: 4000, x: OX - 1.8, z: 7.2, need: ['f6'], label: '清潔員' },
];
const UPGRADES = [
  { id: 'cap', name: '手更大', desc: '一次多拿 2 個', icon: 'hands', costs: [50, 120, 250, 500, 900, 1500] },
  { id: 'spd', name: '跑更快', desc: '走路速度變快', icon: 'shoe', costs: [60, 150, 300, 600, 1000] },
  { id: 'price', name: '料理漲價', desc: '每份多賺 20%', icon: 'bill', costs: [100, 250, 500, 1000, 1800, 3000] },
  { id: 'cook', name: '出餐更快', desc: '機器做得更快', icon: 'fire', costs: [80, 200, 450, 900, 1600] },
  { id: 'staff', name: '員工更快', desc: '員工走更快、拿更多', icon: 'person', costs: [150, 350, 700, 1300], need: 'cashier' },
];

// ---------------- 存檔 ----------------
const SAVE_KEY = 'serve_save_v1';
let S = { money: 25, bought: [], upg: { cap: 0, spd: 0, price: 0, cook: 0, staff: 0 }, served: 0, collected: 0, trashed: 0, moved: false, sound: true };
try { const d = JSON.parse(localStorage.getItem(SAVE_KEY)); if (d && d.bought) S = Object.assign(S, d, { upg: Object.assign(S.upg, d.upg || {}) }); } catch (e) { }
function save() { try { localStorage.setItem(SAVE_KEY, JSON.stringify(S)); } catch (e) { } }
setInterval(save, 3000);
window.addEventListener('pagehide', save);
const has = id => S.bought.includes(id);
const carryCap = () => 4 + S.upg.cap * 2;
const walkSpeed = () => 4.4 + S.upg.spd * 0.55;
const priceOf = f => Math.round(FOODS[f].price * (1 + 0.2 * S.upg.price));
const cookTime = f => FOODS[f].t * Math.pow(0.8, S.upg.cook);
const staffSpeed = () => 3.0 + S.upg.staff * 0.45;
const staffCap = () => 3 + S.upg.staff;

// ---------------- 聲音 ----------------
let AC = null;
function beep(freq, dur, type, vol) {
  if (!S.sound) return;
  try {
    if (!AC) AC = new (window.AudioContext || window.webkitAudioContext)();
    const o = AC.createOscillator(), g = AC.createGain();
    o.type = type || 'sine'; o.frequency.value = freq;
    g.gain.setValueAtTime(vol || .08, AC.currentTime);
    g.gain.exponentialRampToValueAtTime(.0001, AC.currentTime + dur);
    o.connect(g); g.connect(AC.destination); o.start(); o.stop(AC.currentTime + dur);
  } catch (e) { }
}
let lastCoin = 0;
const sCoin = () => { const n = performance.now(); if (n - lastCoin < 60) return; lastCoin = n; beep(1200 + Math.random() * 300, .08, 'square', .03); };
const sPop = () => beep(600 + Math.random() * 200, .06, 'triangle', .06);
const sBuild = () => { [523, 659, 784, 1046].forEach((f, i) => setTimeout(() => beep(f, .15, 'triangle', .08), i * 80)); };
$('snd').textContent = '聲音：' + (S.sound ? '開' : '關');
$('snd').onclick = e => { S.sound = !S.sound; $('snd').textContent = '聲音：' + (S.sound ? '開' : '關'); save(); e.stopPropagation(); };

// ---------------- 2D 圖示（全部自己畫） ----------------
function rr(g, x, y, w, h, r) { g.beginPath(); g.moveTo(x + r, y); g.arcTo(x + w, y, x + w, y + h, r); g.arcTo(x + w, y + h, x, y + h, r); g.arcTo(x, y + h, x, y, r); g.arcTo(x, y, x + w, y, r); g.closePath(); }
function icon(g, type, cx, cy, s) {
  g.save(); g.translate(cx, cy); g.scale(s / 100, s / 100); g.lineJoin = 'round'; g.lineCap = 'round';
  const ol = (c, w) => { g.strokeStyle = c || '#4a2a14'; g.lineWidth = w || 5; g.stroke(); };
  if (type === 'burger') {
    g.fillStyle = '#e39a3b'; g.beginPath(); g.moveTo(-40, -4); g.bezierCurveTo(-40, -46, 40, -46, 40, -4); g.closePath(); g.fill(); ol();
    g.fillStyle = '#fff4d0'; [[-18, -22], [0, -30], [16, -20], [-4, -14], [24, -10]].forEach(([x, y]) => { g.beginPath(); g.ellipse(x, y, 4, 2.5, .4, 0, 7); g.fill(); });
    g.fillStyle = '#5cc23a'; g.beginPath(); g.moveTo(-44, 0); for (let i = 0; i <= 8; i++) g.lineTo(-44 + i * 11, i % 2 ? 9 : 2); g.lineTo(44, 6); g.lineTo(-44, 6); g.closePath(); g.fill();
    g.fillStyle = '#ffc928'; g.beginPath(); g.moveTo(-40, 4); g.lineTo(40, 4); g.lineTo(28, 18); g.lineTo(-30, 12); g.closePath(); g.fill();
    rr(g, -42, 8, 84, 15, 7); g.fillStyle = '#6b3519'; g.fill(); ol();
    rr(g, -40, 24, 80, 16, 8); g.fillStyle = '#d98a2e'; g.fill(); ol();
  } else if (type === 'drink') {
    g.beginPath(); g.moveTo(-26, -24); g.lineTo(26, -24); g.lineTo(19, 44); g.lineTo(-19, 44); g.closePath(); g.fillStyle = '#e8413a'; g.fill();
    g.save(); g.clip(); g.fillStyle = '#fff'; g.fillRect(-40, 2, 80, 10); g.restore();
    g.beginPath(); g.moveTo(-26, -24); g.lineTo(26, -24); g.lineTo(19, 44); g.lineTo(-19, 44); g.closePath(); ol();
    rr(g, -31, -34, 62, 12, 5); g.fillStyle = '#fff'; g.fill(); ol();
    g.beginPath(); g.moveTo(4, -34); g.lineTo(16, -52); g.lineTo(28, -52); g.strokeStyle = '#4a2a14'; g.lineWidth = 11; g.stroke(); g.strokeStyle = '#7fd4ff'; g.lineWidth = 5; g.stroke();
  } else if (type === 'fries') {
    const cols = ['#ffd84a', '#ffcc2a', '#ffe070'];
    for (let i = 0; i < 7; i++) { const x = -24 + i * 8; g.save(); g.translate(x, -6); g.rotate((i - 3) * .08); rr(g, -4, -38 + (i % 2) * 8, 9, 46, 3); g.fillStyle = cols[i % 3]; g.fill(); g.strokeStyle = '#4a2a14'; g.lineWidth = 3; g.stroke(); g.restore(); }
    g.beginPath(); g.moveTo(-32, -8); g.quadraticCurveTo(0, 6, 32, -8); g.lineTo(24, 44); g.lineTo(-24, 44); g.closePath(); g.fillStyle = '#e8413a'; g.fill(); ol();
    g.beginPath(); g.arc(0, 22, 9, 0, 7); g.fillStyle = '#ffd84a'; g.fill();
  } else if (type === 'ice') {
    g.beginPath(); g.moveTo(-22, -4); g.lineTo(22, -4); g.lineTo(0, 48); g.closePath(); g.fillStyle = '#e8b46a'; g.fill();
    g.save(); g.clip(); g.strokeStyle = '#b8803c'; g.lineWidth = 3; for (let i = -40; i < 60; i += 12) { g.beginPath(); g.moveTo(i, -4); g.lineTo(i - 30, 50); g.stroke(); g.beginPath(); g.moveTo(i - 30, -4); g.lineTo(i, 50); g.stroke(); } g.restore();
    g.beginPath(); g.moveTo(-22, -4); g.lineTo(22, -4); g.lineTo(0, 48); g.closePath(); ol();
    g.fillStyle = '#ffb3cf'; g.beginPath(); g.ellipse(0, -10, 28, 12, 0, 0, 7); g.fill(); ol();
    g.fillStyle = '#ffd1e2'; g.beginPath(); g.ellipse(0, -24, 21, 10, 0, 0, 7); g.fill(); ol();
    g.fillStyle = '#ffe6ef'; g.beginPath(); g.moveTo(-12, -30); g.quadraticCurveTo(0, -56, 6, -46); g.quadraticCurveTo(14, -36, 12, -30); g.closePath(); g.fill(); ol();
  } else if (type === 'bill') {
    g.save(); g.rotate(-.12);
    rr(g, -44, -14, 88, 46, 6); g.fillStyle = '#2f8f3a'; g.fill(); ol('#173f1c');
    rr(g, -48, -26, 88, 46, 6); g.fillStyle = '#4fc25a'; g.fill(); ol('#173f1c');
    rr(g, -40, -19, 72, 32, 4); g.strokeStyle = '#2f8f3a'; g.lineWidth = 3; g.stroke();
    g.beginPath(); g.arc(-4, -3, 11, 0, 7); g.fillStyle = '#9ff0a3'; g.fill();
    g.fillStyle = '#1f6b28'; g.font = 'bold 18px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('$', -4, -2);
    g.fillStyle = '#ffcf3a'; g.fillRect(14, -26, 9, 46);
    g.restore();
  } else if (type === 'table') {
    g.fillStyle = '#8a5a32'; g.fillRect(-30, 0, 9, 40); g.fillRect(21, 0, 9, 40);
    g.beginPath(); g.ellipse(0, -2, 46, 18, 0, 0, 7); g.fillStyle = '#fff3dc'; g.fill(); ol();
    g.fillStyle = '#e8413a'; g.beginPath(); g.ellipse(0, -4, 28, 9, 0, 0, 7); g.fill();
    g.strokeStyle = '#4a2a14'; g.lineWidth = 5; g.strokeRect(-30, 14, 9, 26); g.strokeRect(21, 14, 9, 26);
  } else if (type === 'person') {
    g.beginPath(); g.moveTo(-30, 46); g.quadraticCurveTo(-30, 2, 0, 2); g.quadraticCurveTo(30, 2, 30, 46); g.closePath(); g.fillStyle = '#4aa3ff'; g.fill(); ol();
    g.beginPath(); g.arc(0, -20, 20, 0, 7); g.fillStyle = '#ffd7b0'; g.fill(); ol();
    g.beginPath(); g.arc(0, -24, 21, Math.PI * 1.05, Math.PI * 1.95); g.fillStyle = '#6b3a1e'; g.fill();
    g.fillStyle = '#fff'; rr(g, -14, -52, 28, 14, 6); g.fill(); ol('#4a2a14', 3);
    g.fillStyle = '#4a2a14'; g.beginPath(); g.arc(-7, -18, 2.5, 0, 7); g.arc(7, -18, 2.5, 0, 7); g.fill();
  } else if (type === 'register') {
    rr(g, -40, 4, 80, 38, 8); g.fillStyle = '#5b6a80'; g.fill(); ol();
    rr(g, -20, -40, 52, 34, 6); g.fillStyle = '#2d3a4d'; g.fill(); ol();
    rr(g, -14, -34, 40, 22, 3); g.fillStyle = '#7fe0a0'; g.fill();
    g.fillStyle = '#c9d3e0'; for (let i = 0; i < 3; i++)for (let j = 0; j < 2; j++)g.fillRect(-30 + i * 16, 12 + j * 12, 10, 7);
  } else if (type === 'up' || type === 'hands') {
    if (type === 'hands') {
      g.fillStyle = '#ffd7b0'; g.beginPath(); g.ellipse(-22, 20, 18, 12, .3, 0, 7); g.ellipse(22, 20, 18, 12, -.3, 0, 7); g.fill(); ol();
      icon(g, 'burger', 0, -10, 60);
    } else {
      g.beginPath(); g.moveTo(0, -44); g.lineTo(38, 0); g.lineTo(16, 0); g.lineTo(16, 42); g.lineTo(-16, 42); g.lineTo(-16, 0); g.lineTo(-38, 0); g.closePath(); g.fillStyle = '#3fc24f'; g.fill(); ol('#1d6b27', 6);
    }
  } else if (type === 'shoe') {
    g.beginPath(); g.moveTo(-36, 10); g.quadraticCurveTo(-36, -24, -14, -24); g.lineTo(-2, -24); g.quadraticCurveTo(4, -4, 26, 0); g.quadraticCurveTo(42, 4, 40, 22); g.lineTo(-36, 22); g.closePath(); g.fillStyle = '#ff6b4a'; g.fill(); ol();
    g.fillStyle = '#fff'; g.fillRect(-36, 22, 76, 8); g.strokeRect(-36, 22, 76, 8);
    g.strokeStyle = '#ffcf3a'; g.lineWidth = 5; [[-46, -10], [-50, 4], [-46, 18]].forEach(([x, y]) => { g.beginPath(); g.moveTo(x, y); g.lineTo(x - 14, y); g.stroke(); });
  } else if (type === 'fire') {
    g.beginPath(); g.moveTo(0, -46); g.bezierCurveTo(30, -16, 36, 6, 30, 22); g.quadraticCurveTo(20, 44, 0, 44); g.quadraticCurveTo(-20, 44, -30, 22); g.bezierCurveTo(-34, 4, -20, -6, -14, -22); g.quadraticCurveTo(-8, -6, -2, -6); g.quadraticCurveTo(6, -24, 0, -46); g.closePath(); g.fillStyle = '#ff7a2a'; g.fill(); ol();
    g.beginPath(); g.moveTo(0, -4); g.quadraticCurveTo(18, 14, 14, 26); g.quadraticCurveTo(8, 40, 0, 40); g.quadraticCurveTo(-12, 40, -14, 26); g.quadraticCurveTo(-12, 12, 0, -4); g.fillStyle = '#ffd84a'; g.fill();
  } else if (type === 'expand') {
    g.fillStyle = '#ffcf3a'; g.beginPath(); g.moveTo(-44, -6); g.lineTo(0, -40); g.lineTo(44, -6); g.closePath(); g.fill(); ol();
    rr(g, -34, -6, 68, 48, 4); g.fillStyle = '#fff3dc'; g.fill(); ol();
    for (let i = 0; i < 4; i++) { g.fillStyle = i % 2 ? '#fff' : '#e8413a'; g.fillRect(-34 + i * 17, -6, 17, 10); }
    rr(g, -12, 14, 24, 28, 3); g.fillStyle = '#8a5a32'; g.fill(); ol('#4a2a14', 4);
  } else if (type === 'face2' || type === 'face1' || type === 'face0') {
    const m = +type[4];
    g.beginPath(); g.arc(0, 0, 44, 0, 7); g.fillStyle = ['#8fc7ff', '#ffd84a', '#7fe07a'][m]; g.fill(); ol();
    g.fillStyle = '#4a2a14';
    if (m === 2) { g.lineWidth = 6; g.strokeStyle = '#4a2a14'; g.beginPath(); g.arc(-15, -6, 8, Math.PI * 1.1, Math.PI * 1.9); g.stroke(); g.beginPath(); g.arc(15, -6, 8, Math.PI * 1.1, Math.PI * 1.9); g.stroke(); }
    else { g.beginPath(); g.arc(-15, -8, 6, 0, 7); g.arc(15, -8, 6, 0, 7); g.fill(); }
    g.lineWidth = 6; g.strokeStyle = '#4a2a14'; g.beginPath();
    if (m === 2) { g.arc(0, 6, 22, .15 * Math.PI, .85 * Math.PI); }
    else if (m === 1) { g.moveTo(-16, 18); g.lineTo(16, 18); }
    else { g.arc(0, 30, 18, 1.2 * Math.PI, 1.8 * Math.PI); }
    g.stroke();
    if (m === 2) { g.fillStyle = 'rgba(255,120,120,.6)'; g.beginPath(); g.ellipse(-28, 10, 8, 5, 0, 0, 7); g.ellipse(28, 10, 8, 5, 0, 0, 7); g.fill(); }
    if (m === 0) { g.fillStyle = '#4fb6ff'; g.beginPath(); g.moveTo(32, -30); g.quadraticCurveTo(44, -10, 32, -6); g.quadraticCurveTo(20, -10, 32, -30); g.fill(); g.lineWidth = 3; g.stroke(); }
  } else if (type === 'pizza') {
    g.beginPath(); g.moveTo(0, 46); g.lineTo(-38, -26); g.quadraticCurveTo(0, -48, 38, -26); g.closePath(); g.fillStyle = '#ffd25a'; g.fill(); ol();
    g.beginPath(); g.moveTo(-38, -26); g.quadraticCurveTo(0, -48, 38, -26); g.lineTo(34, -18); g.quadraticCurveTo(0, -38, -34, -18); g.closePath(); g.fillStyle = '#e0953a'; g.fill(); ol('#4a2a14', 4);
    g.fillStyle = '#e8413a'; [[-12, -12], [12, -8], [0, 12], [-4, -26], [16, -24]].forEach(([x, y]) => { g.beginPath(); g.arc(x, y, 7, 0, 7); g.fill(); });
    g.fillStyle = '#5cc23a'; [[-18, 0], [6, -2], [4, 26]].forEach(([x, y]) => { g.beginPath(); g.ellipse(x, y, 4, 2.5, .6, 0, 7); g.fill(); });
  } else if (type === 'donut') {
    g.beginPath(); g.arc(0, 4, 42, 0, 7); g.arc(0, 4, 14, 0, 7, true); g.fillStyle = '#e0a056'; g.fill('evenodd'); ol();
    g.beginPath(); for (let i = 0; i <= 24; i++) { const a = i / 24 * Math.PI * 2, r = 36 + (i % 2) * 4; g.lineTo(Math.cos(a) * r, Math.sin(a) * r - 2); } g.closePath(); g.arc(0, -2, 17, 0, 7, true); g.fillStyle = '#ff8fc0'; g.fill('evenodd');
    g.beginPath(); g.arc(0, -2, 17, 0, 7); ol('#4a2a14', 4);
    const sp = ['#fff', '#5ad0ff', '#ffe04a', '#7fe07a']; for (let i = 0; i < 12; i++) { const a = i * 2.4, r = 24 + (i % 3) * 4; g.save(); g.translate(Math.cos(a) * r, Math.sin(a) * r - 2); g.rotate(a * 3); g.fillStyle = sp[i % 4]; g.fillRect(-5, -2, 10, 4); g.restore(); }
  } else if (type === 'coffee') {
    g.beginPath(); g.moveTo(-26, -18); g.lineTo(26, -18); g.lineTo(20, 44); g.lineTo(-20, 44); g.closePath(); g.fillStyle = '#ffffff'; g.fill(); ol();
    g.beginPath(); g.moveTo(-24, 2); g.lineTo(24, 2); g.lineTo(22, 24); g.lineTo(-22, 24); g.closePath(); g.fillStyle = '#b5743a'; g.fill(); ol('#4a2a14', 4);
    rr(g, -31, -30, 62, 14, 6); g.fillStyle = '#6b3f22'; g.fill(); ol();
    g.strokeStyle = '#c9b8a8'; g.lineWidth = 6; for (const x of [-10, 8]) { g.beginPath(); g.moveTo(x, -38); g.bezierCurveTo(x - 10, -46, x + 10, -52, x, -60); g.stroke(); }
  } else if (type === 'esc') {
    g.beginPath(); g.moveTo(-44, 40); g.lineTo(-20, 40); g.lineTo(24, -20); g.lineTo(44, -20); g.lineTo(44, -6); g.lineTo(30, -6); g.lineTo(-14, 54); g.lineTo(-44, 54); g.closePath(); g.fillStyle = '#9aa6b8'; g.fill(); ol();
    for (let i = 0; i < 5; i++) { const x = -26 + i * 11, y = 34 - i * 15; g.fillStyle = '#5b6a80'; g.fillRect(x, y, 10, 4); }
    g.beginPath(); g.moveTo(-30, -14); g.lineTo(-6, -44); g.lineTo(18, -14); g.lineTo(4, -14); g.lineTo(4, 6); g.lineTo(-16, 6); g.lineTo(-16, -14); g.closePath(); g.fillStyle = '#3fc24f'; g.fill(); ol('#1d6b27', 5);
  } else if (type === 'clock') {
    g.beginPath(); g.arc(0, 4, 40, 0, 7); g.fillStyle = '#fff'; g.fill(); ol('#4a2a14', 7);
    g.strokeStyle = '#4a2a14'; g.lineWidth = 7; g.beginPath(); g.moveTo(0, 4); g.lineTo(0, -22); g.moveTo(0, 4); g.lineTo(18, 14); g.stroke();
    g.fillStyle = '#e8413a'; g.beginPath(); g.arc(0, 4, 6, 0, 7); g.fill();
    g.fillStyle = '#ffcf3a'; for (const sx of [-1, 1]) { g.beginPath(); g.arc(sx * 30, -34, 11, 0, 7); g.fill(); ol('#4a2a14', 4); }
  } else if (type === 'sparkle') {
    const star = (x, y, r, c) => { g.beginPath(); for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2, rr_ = i % 2 ? r * .32 : r; g.lineTo(x + Math.sin(a) * rr_, y - Math.cos(a) * rr_); } g.closePath(); g.fillStyle = c; g.fill(); ol('#4a2a14', 4); };
    star(-8, 6, 40, '#ffe04a'); star(28, -26, 18, '#7fd4ff'); star(30, 30, 14, '#ffb3cf');
  } else if (type === 'full') {
    rr(g, -40, -6, 80, 44, 8); g.fillStyle = '#c96f3a'; g.fill(); ol();
    icon(g, 'burger', -16, -18, 38); icon(g, 'drink', 16, -20, 38);
    g.beginPath(); g.arc(26, 26, 18, 0, 7); g.fillStyle = '#3fc24f'; g.fill(); ol('#1d6b27', 4);
    g.strokeStyle = '#fff'; g.lineWidth = 6; g.beginPath(); g.moveTo(17, 26); g.lineTo(24, 33); g.lineTo(35, 19); g.stroke();
  } else if (type === 'tray') {
    rr(g, -44, -8, 88, 26, 10); g.fillStyle = '#d0563a'; g.fill(); ol();
    g.beginPath(); g.ellipse(-10, -6, 18, 7, 0, 0, 7); g.fillStyle = '#fff'; g.fill(); ol('#4a2a14', 3);
    g.fillStyle = '#c9a070'; g.beginPath(); g.arc(14, -10, 5, 0, 7); g.arc(-14, -8, 4, 0, 7); g.fill();
  }
  g.restore();
}
function iconCanvas(type, w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; icon(c.getContext('2d'), type, w / 2, h / 2, Math.min(w, h) * .9); return c; }
icon($('cashIcon').getContext('2d'), 'bill', 44, 34, 70);

// ---------------- 3D 場景 ----------------
const canvas = $('c');
const renderer = new T.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = T.PCFSoftShadowMap;
renderer.outputColorSpace = T.SRGBColorSpace;

const scene = new T.Scene();
scene.background = new T.Color('#9fd46b');
const camera = new T.PerspectiveCamera(38, 1, 0.5, 120);
const CAM_YAW = 0.62, CAM_PITCH = 0.98;
const camDir = new T.Vector3(Math.sin(CAM_YAW) * Math.cos(CAM_PITCH), Math.sin(CAM_PITCH), Math.cos(CAM_YAW) * Math.cos(CAM_PITCH));
let camDist = 22;
scene.add(new T.HemisphereLight('#fffaf0', '#c89a70', 1.35));
scene.add(new T.AmbientLight('#ffffff', .25));
const sun = new T.DirectionalLight('#fff0d8', 2.1);
sun.position.set(-6, 14, 8); sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048); sun.shadow.radius = 4;
Object.assign(sun.shadow.camera, { left: -14, right: 14, top: 14, bottom: -14, near: 1, far: 50 });
sun.shadow.bias = -0.0015;
scene.add(sun); scene.add(sun.target);

const matCache = {};
const M = c => matCache[c] || (matCache[c] = new T.MeshStandardMaterial({ color: c, roughness: .72, metalness: 0 }));
function box(w, h, d, c, x, y, z, parent, cast) {
  const m = new T.Mesh(new T.BoxGeometry(w, h, d), typeof c === 'string' ? M(c) : c);
  m.position.set(x || 0, y || 0, z || 0); m.castShadow = cast !== false; m.receiveShadow = true;
  if (parent) parent.add(m); return m;
}
function cyl(rt, rb, h, c, x, y, z, parent, seg) {
  const m = new T.Mesh(new T.CylinderGeometry(rt, rb, h, seg || 20), typeof c === 'string' ? M(c) : c);
  m.position.set(x || 0, y || 0, z || 0); m.castShadow = true; m.receiveShadow = true;
  if (parent) parent.add(m); return m;
}
function canvasTex(c, rep) { const t = new T.CanvasTexture(c); t.colorSpace = T.SRGBColorSpace; t.anisotropy = 4; if (rep) { t.wrapS = t.wrapT = T.RepeatWrapping; t.repeat.set(rep[0], rep[1]); } return t; }

// 地板
function checkerCanvas() { const c = document.createElement('canvas'); c.width = c.height = 128; const g = c.getContext('2d'); for (let i = 0; i < 2; i++)for (let j = 0; j < 2; j++) { g.fillStyle = (i + j) % 2 ? '#f6c79a' : '#fff1de'; g.fillRect(i * 64, j * 64, 64, 64); } return c; }
function woodCanvas() {
  const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d');
  for (let r = 0; r < 8; r++) {
    const off = (r % 2) * 128; for (let k = -1; k < 2; k++) {
      const shade = ['#d98e5c', '#d4875a', '#dc9462', '#cf8455'][(r * 3 + k + 4) % 4]; g.fillStyle = shade; g.fillRect(off + k * 256, r * 32, 256, 32);
      g.fillStyle = 'rgba(120,60,30,.35)'; g.fillRect(off + k * 256, r * 32, 2, 32);
    }
    g.fillStyle = 'rgba(120,60,30,.3)'; g.fillRect(0, r * 32 + 30, 256, 2);
  }
  return c;
}
const ground = new T.Mesh(new T.PlaneGeometry(200, 200), M('#9fd46b')); ground.rotation.x = -Math.PI / 2; ground.position.y = -0.02; ground.receiveShadow = true; scene.add(ground);
// 小路
const path = new T.Mesh(new T.PlaneGeometry(3, 30), M('#e9d39a')); path.rotation.x = -Math.PI / 2; path.position.set(0, -0.01, 25); path.receiveShadow = true; scene.add(path);
function floor(x0, x1, z0, z1, tex) {
  const m = new T.Mesh(new T.PlaneGeometry(x1 - x0, z1 - z0), new T.MeshStandardMaterial({ roughness: .85, map: tex }));
  m.rotation.x = -Math.PI / 2; m.position.set((x0 + x1) / 2, 0, (z0 + z1) / 2); m.receiveShadow = true; scene.add(m); return m;
}
floor(-7.5, 7.5, -10.5, -3.5, canvasTex(checkerCanvas(), [7.5, 3.5]));
floor(-7.5, 7.5, -3.5, 10.5, canvasTex(woodCanvas(), [4, 4]));
// 地板邊上的紅線（跟櫃台區分）
box(15, 0.03, 0.12, '#e8562a', 0, 0.015, -3.55, scene, false);

// 碰撞
const OBST = [];
function addObst(x0, x1, z0, z1) { const o = { x0, x1, z0, z1 }; OBST.push(o); return o; }
function wall(x0, x1, z0, z1, h, c) { box(x1 - x0, h, z1 - z0, c || '#fff3dc', (x0 + x1) / 2, h / 2, (z0 + z1) / 2, scene); return addObst(x0, x1, z0, z1); }
// 後牆 + 海報
wall(-7.8, 7.8, -11, -10.5, 2.4, '#ffe8c9');
box(15.6, 0.3, 0.6, '#e8562a', 0, 2.5, -10.75, scene);
function poster(type, x) {
  const c = document.createElement('canvas'); c.width = 256; c.height = 200; const g = c.getContext('2d');
  rr(g, 4, 4, 248, 192, 20); g.fillStyle = '#c0c4cc'; g.fill();
  rr(g, 16, 16, 224, 168, 12); g.fillStyle = '#ffc928'; g.fill();
  g.save(); g.clip(); g.translate(128, 100); g.fillStyle = '#ff9f1a'; for (let i = 0; i < 16; i++) { g.rotate(Math.PI / 8); g.beginPath(); g.moveTo(0, 0); g.lineTo(200, -18); g.lineTo(200, 18); g.fill(); } g.restore();
  icon(g, type, 128, 100, 130);
  const m = new T.Mesh(new T.PlaneGeometry(2.2, 1.7), new T.MeshStandardMaterial({ roughness: .85, map: canvasTex(c) }));
  m.position.set(x, 1.5, -10.48); scene.add(m);
}
poster('burger', -5); poster('drink', -1.7); poster('fries', 1.7); poster('ice', 5);
// 左牆、前牆
wall(-7.8, -7.5, -10.5, -2.9, 0.9, '#ffe8c9'); wall(-7.8, -7.5, -.3, 10.8, 0.9, '#ffe8c9');
const leftDoorMesh = box(.3, .9, 2.6, '#ffe8c9', -7.65, .45, -1.6, scene), leftDoorObst = addObst(-7.8, -7.5, -2.9, -.3); // 電扶梯門（蓋好才打開）
wall(-7.8, -1.6, 10.5, 10.8, 0.9, '#ffe8c9');
let frontR = wall(1.6, 7.8, 10.5, 10.8, 0.9, '#ffe8c9');
// 門邊的花盆
function plant(x, z) { cyl(.35, .28, .5, '#c9643a', x, .25, z, scene); const b = new T.Mesh(new T.SphereGeometry(.55, 12, 10), M('#4fae3a')); b.position.set(x, .95, z); b.castShadow = true; scene.add(b); addObst(x - .4, x + .4, z - .4, z + .4); }
plant(-2.3, 11.5); plant(2.3, 11.5);
// 戶外的樹
function tree(x, z, s) { cyl(.15 * s, .2 * s, 1.2 * s, '#8a5a32', x, .6 * s, z, scene); const b = new T.Mesh(new T.ConeGeometry(1.1 * s, 2.2 * s, 9), M('#3f9a3a')); b.position.set(x, 2.1 * s, z); b.castShadow = true; scene.add(b); }
[[-11, -6, 1.2], [-12, 3, 1], [-10, 11, 1.3], [-6, 15, 1], [5, 15, 1.1], [18, 12, 1.2], [19, -3, 1], [-12, -12, 1.1], [10, -13, 1.2], [18, 4, .9]].forEach(a => tree(...a));
// 右牆（開放露台時會拆掉一段）
wall(7.5, 7.8, -10.5, -2.5, 0.9, '#ffe8c9');
const rightWallMesh = box(0.3, 0.9, 13, '#ffe8c9', 7.65, 0.45, 4, scene);
const rightWallObst = addObst(7.5, 7.8, -2.5, 10.5);
// 露台（先藏起來）
const terrace = new T.Group(); terrace.visible = false; scene.add(terrace);
{
  const m = new T.Mesh(new T.PlaneGeometry(8, 13), new T.MeshStandardMaterial({ roughness: .85, map: canvasTex(woodCanvas(), [2, 3.3]) }));
  m.rotation.x = -Math.PI / 2; m.position.set(11.5, 0.005, 4); m.receiveShadow = true; terrace.add(m);
  box(8.3, 0.9, 0.3, '#ffe8c9', 11.65, 0.45, -2.65, terrace);
  box(0.3, 0.9, 13.3, '#ffe8c9', 15.65, 0.45, 4, terrace);
  box(2.4, 0.9, 0.3, '#ffe8c9', 8.7, 0.45, 10.65, terrace);
  box(2.4, 0.9, 0.3, '#ffe8c9', 14.3, 0.45, 10.65, terrace);
}
// 露台的圍籬（還沒開放時）
const fence = new T.Group(); scene.add(fence);
for (let z = -2; z <= 10; z += 1.2) { box(.12, .7, .12, '#c98a52', 9.5, .35, z, fence); }
box(.08, .1, 12.4, '#c98a52', 9.5, .55, 4, fence);

// ---------------- 食物模型 ----------------
const GEO = {
  bun: new T.CylinderGeometry(.2, .19, .07, 16), patty: new T.CylinderGeometry(.21, .21, .06, 16), lettuce: new T.CylinderGeometry(.225, .225, .025, 12),
  top: new T.SphereGeometry(.2, 16, 8, 0, Math.PI * 2, 0, Math.PI / 2), cheese: new T.BoxGeometry(.32, .02, .32),
  cup: new T.CylinderGeometry(.13, .1, .3, 14), lid: new T.CylinderGeometry(.14, .14, .03, 14), straw: new T.CylinderGeometry(.015, .015, .18, 6),
  fbox: new T.CylinderGeometry(.16, .11, .2, 4), fry: new T.BoxGeometry(.035, .16, .035),
  cone: new T.ConeGeometry(.1, .22, 12), scoop: new T.SphereGeometry(.12, 12, 10), swirl: new T.ConeGeometry(.08, .12, 10),
  pbox: new T.BoxGeometry(.42, .09, .42), donut: new T.TorusGeometry(.12, .065, 10, 20), icing: new T.TorusGeometry(.12, .045, 8, 20), mug: new T.CylinderGeometry(.11, .085, .25, 14),
  bill: new T.BoxGeometry(.42, .06, .26), tray: new T.BoxGeometry(.5, .04, .36), plate: new T.CylinderGeometry(.12, .12, .02, 12),
};
function billMat() { const c = document.createElement('canvas'); c.width = 128; c.height = 80; const g = c.getContext('2d'); g.fillStyle = '#4fc25a'; g.fillRect(0, 0, 128, 80); g.strokeStyle = '#2f8f3a'; g.lineWidth = 6; g.strokeRect(8, 8, 112, 64); g.fillStyle = '#9ff0a3'; g.beginPath(); g.arc(64, 40, 18, 0, 7); g.fill(); g.fillStyle = '#ffcf3a'; g.fillRect(92, 0, 12, 80); return new T.MeshStandardMaterial({ roughness: .85, map: canvasTex(c) }); }
const BILL_MAT = billMat();
function makeItem(type) {
  const g = new T.Group(); g.userData.type = type;
  const add = (geo, c, y, rx) => { const m = new T.Mesh(geo, M(c)); m.position.y = y; if (rx) m.rotation.z = rx; m.castShadow = true; g.add(m); return m; };
  if (type === 'burger') { add(GEO.bun, '#d98a2e', .035); add(GEO.patty, '#6b3519', .1); add(GEO.lettuce, '#5cc23a', .14); const ch = add(GEO.cheese, '#ffc928', .16); ch.rotation.y = .6; add(GEO.top, '#e39a3b', .165); }
  else if (type === 'drink') { add(GEO.cup, '#e8413a', .15); add(GEO.lid, '#ffffff', .315); const s = add(GEO.straw, '#7fd4ff', .4, -.3); s.position.x = .04; }
  else if (type === 'fries') { for (let i = 0; i < 5; i++) { const f = add(GEO.fry, '#ffd84a', .26); f.position.x = -.08 + i * .04; f.position.z = (i % 2) * .03 - .015; f.rotation.z = (i - 2) * .1; } const b = add(GEO.fbox, '#e8413a', .1); b.rotation.y = Math.PI / 4; }
  else if (type === 'ice') { const c = add(GEO.cone, '#e8b46a', .11); c.rotation.x = Math.PI; add(GEO.scoop, ICE_COLORS[(Math.random() * 3) | 0], .25); add(GEO.swirl, '#ffffff', .37); }
  else if (type === 'pizza') { add(GEO.pbox, '#f4e2c0', .045); const t = add(GEO.cheese, '#e8413a', .095); t.scale.set(.7, 1, .7); t.rotation.y = .78; }
  else if (type === 'donut') { const d = add(GEO.donut, '#d99450', .065); d.rotation.x = Math.PI / 2; const ic = add(GEO.icing, ['#ff8fc0', '#7a4a2a', '#fff2f6'][(Math.random() * 3) | 0], .095); ic.rotation.x = Math.PI / 2; }
  else if (type === 'coffee') { add(GEO.mug, '#ffffff', .125); const sl = add(GEO.mug, '#b5743a', .12); sl.scale.set(1.04, .4, 1.04); add(GEO.lid, '#6b3f22', .26); }
  else if (type === 'tray') { add(GEO.tray, '#d0563a', .02); const p = add(GEO.plate, '#ffffff', .05); p.position.x = -.08; const p2 = add(GEO.cup, '#e8e8e8', .06); p2.scale.set(.5, .3, .5); p2.position.x = .14; }
  else if (type === 'bill') { const m = new T.Mesh(GEO.bill, BILL_MAT); m.position.y = .03; m.castShadow = true; g.add(m); }
  return g;
}
const ITEM_H = { burger: .26, drink: .36, fries: .32, ice: .36, pizza: .1, donut: .14, coffee: .29, tray: .07, bill: .06 };

// ---------------- 小人 ----------------
const EYE_GEO = new T.SphereGeometry(.065, 12, 10), HI_GEO = new T.SphereGeometry(.024, 6, 5), BLUSH_GEO = new T.SphereGeometry(.05, 10, 8), MOUTH_GEO = new T.TorusGeometry(.045, .014, 6, 12, Math.PI);
const BLUSH_MAT = new T.MeshBasicMaterial({ color: '#ff9aa8', transparent: true, opacity: .7 });
const HI_MAT = new T.MeshBasicMaterial({ color: '#ffffff' });
const OUTLINE_MAT = new T.MeshBasicMaterial({ color: '#3a2216', side: T.BackSide });
function outline(m, k) { const o = new T.Mesh(m.geometry, OUTLINE_MAT); o.scale.setScalar(k || 1.06); o.userData.ol = true; m.add(o); return m; }
// 髮型：髮流紋理＋光澤＋一絡一絡尖尖的髮絲
const CLUMP = new T.SphereGeometry(1, 14, 10), SPIKE = new T.ConeGeometry(1, 1, 10);
const HAIR_MATS = {};
function hairMat(hex) {
  if (HAIR_MATS[hex]) return HAIR_MATS[hex];
  const c = document.createElement('canvas'); c.width = 128; c.height = 256; const g = c.getContext('2d');
  const base = new T.Color(hex), dark = base.clone().multiplyScalar(.78), light = base.clone().lerp(new T.Color('#ffffff'), .12), shine = base.clone().lerp(new T.Color('#ffffff'), .38);
  const css = col => '#' + col.getHexString();
  // 上亮下暗的底色
  const gr = g.createLinearGradient(0, 0, 0, 256); gr.addColorStop(0, css(base.clone().lerp(new T.Color('#ffffff'), .08))); gr.addColorStop(1, css(base.clone().multiplyScalar(.82)));
  g.fillStyle = gr; g.fillRect(0, 0, 128, 256);
  // 細細的髮絲
  let seed = 7; const r = () => (seed = (seed * 9301 + 49297) % 233280) / 233280;
  for (let i = 0; i < 70; i++) {
    const x = r() * 128, w = .8 + r() * 1.6, dk = r() < .55;
    g.strokeStyle = dk ? css(dark) : css(light); g.globalAlpha = .18 + r() * .2; g.lineWidth = w * 1.6;
    g.beginPath(); g.moveTo(x, 0); g.bezierCurveTo(x + (r() - .5) * 10, 90, x + (r() - .5) * 10, 170, x + (r() - .5) * 6, 256); g.stroke();
  }
  g.globalAlpha = 1;
  // 天使光圈
  const sg = g.createLinearGradient(0, 120, 0, 175); sg.addColorStop(0, 'rgba(255,255,255,0)'); sg.addColorStop(.5, css(shine)); sg.addColorStop(1, 'rgba(255,255,255,0)');
  g.globalAlpha = .45; g.fillStyle = sg;
  for (let x = 0; x < 128; x += 8) { const h = 18 + r() * 14; g.fillRect(x, 147 - h / 2 + (r() - .5) * 6, 6, h); }
  g.globalAlpha = 1;
  const t = new T.CanvasTexture(c); t.colorSpace = T.SRGBColorSpace; t.wrapS = T.RepeatWrapping; t.repeat.set(3, 1);
  return HAIR_MATS[hex] = new T.MeshStandardMaterial({ map: t, roughness: .5, metalness: 0 });
}
const LOCK_GEO = {};
function lockGeo(len, w, bend) { // 一絡頭髮：上圓下尖、扁扁的、往外彎
  const k = len.toFixed(2) + w.toFixed(2) + bend.toFixed(2);
  if (LOCK_GEO[k]) return LOCK_GEO[k];
  const pts = [];
  for (let i = 0; i <= 12; i++) { const t = i / 12; const rr_ = w * Math.pow(1 - t, .6) * Math.min(1, .55 + t * 4); pts.push(new T.Vector2(Math.max(.002, rr_), -t * len)); }
  pts[0].x = .002;
  const geo = new T.LatheGeometry(pts, 10);
  const pos = geo.attributes.position;
  for (let i = 0; i < pos.count; i++) { const y = pos.getY(i), t = -y / len; pos.setZ(i, pos.getZ(i) * .62 + bend * t * t * len); }
  geo.computeVertexNormals();
  // 尖端和頂端的法線會是 0（看起來一條黑線），補成朝上／朝下
  const nr = geo.attributes.normal;
  for (let i = 0; i < nr.count; i++) { const l = Math.hypot(nr.getX(i), nr.getY(i), nr.getZ(i)); if (!(l > .2)) nr.setXYZ(i, 0, pos.getY(i) > -len / 2 ? 1 : -1, 0); else nr.setXYZ(i, nr.getX(i) / l, nr.getY(i) / l, nr.getZ(i) / l); }
  return LOCK_GEO[k] = geo;
}
function lock(g, mat, len, w, theta, elev, tilt, bend, twist, R) {
  const m = new T.Mesh(lockGeo(len, w, bend || 0), mat);
  const rad = R || .35;
  m.position.set(Math.sin(elev) * Math.sin(theta) * rad, 1.08 + Math.cos(elev) * rad * .95, Math.sin(elev) * Math.cos(theta) * rad - .01);
  m.rotation.order = 'YXZ'; m.rotation.set(-tilt, theta, twist || 0); m.userData.noShadow = true;
  g.add(m); return m;
}
function clump(g, mat, r, x, y, z, sx, sy, sz) { const m = new T.Mesh(CLUMP, mat); m.scale.set(r * (sx || 1), r * (sy || 1), r * (sz || 1)); m.position.set(x, y, z); g.add(m); return m; }
// 髮束：從髮旋沿著頭形長出去的一整條厚髮束（中間寬、根部和尾端尖）
const HC = new T.Vector3(0, 1.08, -.02);
function sdir(phi, th) { return new T.Vector3(Math.sin(phi) * Math.sin(th), Math.cos(phi), Math.sin(phi) * Math.cos(th)); }
function strandPath(W, phiE, thE, ext, curl, flick) {
  const a = sdir(W.phi, W.th), b = sdir(phiE, thE), ang = a.angleTo(b), pts = [];
  const N1 = 16;
  for (let i = 0; i <= N1; i++) {
    const t = i / N1, d = ang < 1e-4 ? a.clone() : a.clone().multiplyScalar(Math.sin((1 - t) * ang) / Math.sin(ang)).add(b.clone().multiplyScalar(Math.sin(t * ang) / Math.sin(ang)));
    const r = .352 + .03 * Math.sin(Math.PI * Math.min(1, t * 1.15)) + (ext ? 0 : flick * t * t * t * 3);
    pts.push(HC.clone().add(d.multiplyScalar(r)));
  }
  if (ext > 0) { // 長髮：從頭的下緣直直往下垂，尾端往內彎
    const last = pts[pts.length - 1], out = new T.Vector3(last.x - HC.x, 0, last.z - HC.z).normalize();
    const N2 = 8;
    for (let i = 1; i <= N2; i++) { const t = i / N2; pts.push(last.clone().add(new T.Vector3(0, -ext * t, 0)).add(out.clone().multiplyScalar(.035 * Math.sin(t * Math.PI * .8) - curl * t * t * 1.6))); }
  }
  return pts;
}
function strandGeo(pts, wmax, inflate, thick) {
  const n = pts.length, R = 8, pos = [], idx = [];
  const len = []; let L = 0; for (let i = 0; i < n; i++) { if (i) L += pts[i].distanceTo(pts[i - 1]); len.push(L); }
  for (let i = 0; i < n; i++) {
    const t = len[i] / L, p = pts[i];
    const T_ = pts[Math.min(n - 1, i + 1)].clone().sub(pts[Math.max(0, i - 1)]).normalize();
    const c = new T.Vector3(HC.x, Math.min(p.y, HC.y), HC.z), Nn = p.clone().sub(c).normalize();
    Nn.sub(T_.clone().multiplyScalar(Nn.dot(T_))).normalize();
    const B = new T.Vector3().crossVectors(T_, Nn).normalize();
    const f = t < .45 ? .3 + .7 * Math.sin(t / .45 * Math.PI / 2) : Math.pow(Math.cos((t - .45) / .55 * Math.PI / 2), .75);
    const ii = inflate * Math.min(1, f * 1.3), w = Math.max(.004, wmax * f) + ii, h = (.012 + .04 * f) * (thick || 1) + ii;
    for (let k = 0; k < R; k++) { const q = k / R * Math.PI * 2; pos.push(...p.clone().add(B.clone().multiplyScalar(Math.cos(q) * w)).add(Nn.clone().multiplyScalar(Math.sin(q) * h + h * .35 - .01)).toArray()); }
  }
  for (let i = 0; i < n - 1; i++) for (let k = 0; k < R; k++) { const a = i * R + k, b = i * R + (k + 1) % R, c2 = a + R, d = b + R; idx.push(a, c2, b, b, c2, d); }
  const tip = pos.length / 3; pos.push(...pts[n - 1].toArray()); for (let k = 0; k < R; k++) idx.push((n - 1) * R + k, tip, (n - 1) * R + (k + 1) % R);
  const g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(pos, 3)); g.setIndex(idx); g.computeVertexNormals();
  return g;
}
const STRAND_GEO = {};
function strand(g, mat, W, phiE, thE, wmax, ext, curl, flick) {
  const k = [phiE, thE, wmax, ext, curl, flick].map(v => v.toFixed(3)).join();
  if (!STRAND_GEO[k]) { const pts = strandPath(W, phiE, thE, ext, curl, flick); STRAND_GEO[k] = [strandGeo(pts, wmax, 0), strandGeo(pts, wmax, .014)]; }
  const m = new T.Mesh(STRAND_GEO[k][0], mat); m.userData.noShadow = true; g.add(m);
  const o = new T.Mesh(STRAND_GEO[k][1], OUTLINE_MAT); o.userData.ol = true; m.add(o);
  return m;
}
const HB_GEO = {};
function hairBaseGeo(deep) { // 頭形的髮底，前面停在髮際線、兩側和後面比較低
  const k = deep ? 1 : 0; if (HB_GEO[k]) return HB_GEO[k];
  const geo = new T.SphereGeometry(.358, 32, 20), p = geo.attributes.position;
  for (let i = 0; i < p.count; i++) {
    const v = new T.Vector3(p.getX(i), p.getY(i), p.getZ(i)).normalize();
    let phi = Math.acos(v.y); const th = Math.atan2(v.x, v.z), fr = (1 + Math.cos(th)) / 2;
    const lim = 1.05 * fr + (deep ? 1.8 : 1.7) * (1 - fr);
    if (phi > lim) phi = lim;
    const d = sdir(phi, th).multiplyScalar(.358);
    p.setXYZ(i, d.x + HC.x, d.y + HC.y, d.z + HC.z);
  }
  geo.computeVertexNormals();
  return HB_GEO[k] = geo;
}
let HAIR_MODE = 1;
const SOLID_HAIR = {};
function solidHair(hex) { return SOLID_HAIR[hex] || (SOLID_HAIR[hex] = new T.MeshStandardMaterial({ color: hex, roughness: .5, metalness: 0 })); }
function hairMatFor(o) { return (o.hm != null ? o.hm : HAIR_MODE) ? solidHair(o.hair) : hairMat(o.hair); }
// 三種新髮型做法：1 大片厚髮束（公仔風）2 蓬鬆大波浪 3 厚實齊瀏海
function addHairV(g, o, hm) {
  const st = o.style || 'fluffy', covered = o.cap || o.hat;
  const mat = solidHair(o.hair), mat2 = solidHair('#' + new T.Color(o.hair).multiplyScalar(.86).getHexString());
  const longish = st === 'long', bobish = st === 'bob';
  if (hm === 1) {
    // 底層：順著頭形的深色髮底，邊緣藏在髮束下面，只用來補髮束之間的縫
    const under = solidHair('#' + new T.Color(o.hair).multiplyScalar(.7).getHexString());
    const base = new T.Mesh(hairBaseGeo(longish || bobish), under); g.add(base);
    const W = { phi: .42, th: Math.PI }; // 髮旋（頭頂偏後）
    const spk = st === 'spiky', cur = st === 'curly';
    const flick = covered ? .015 : spk ? .06 : cur ? .04 : .02;
    let n = 0; const S = (phiE, thE, wmax, ext, curl, fl) => strand(g, n++ % 2 ? mat2 : mat, W, phiE, thE, wmax, ext || 0, curl || 0, fl == null ? flick : fl);
    // 瀏海：從髮旋越過頭頂一路長到額頭，稍微往一邊斜
    const bang = spk ? 1.12 : 1.22;
    [-.78, -.47, -.17, .12, .42, .72].forEach((t, i) => S(bang + Math.abs(t) * .22 + (i % 2) * .05, t + .1, .15));
    // 兩側：蓋過耳朵上緣；長髮、鮑伯頭再往下垂
    const sideExt = longish ? .34 : bobish ? .14 : 0, backExt = longish ? .4 : bobish ? .14 : 0;
    for (const sd of [-1, 1]) [1.05, 1.38, 1.7, 2.0].forEach((t, j) => S((longish || bobish ? 1.78 : 1.6) + j * .06, sd * t, .17, j ? sideExt : sideExt * .8, bobish ? .06 : longish ? .03 : 0));
    // 後面
    for (let j = 0; j < 5; j++) { const t = Math.PI + (j - 2) * .36; S(longish || bobish ? 1.75 : 1.85, t, .19, backExt + (longish || bobish ? .07 : 0), bobish ? .07 : longish ? .03 : 0); }
    // 頭頂多疊兩束短的，讓輪廓有層次
    if (spk && !covered) for (let k = 0; k < 5; k++) lock(g, mat, .22, .12, k / 5 * Math.PI * 2 + .5, .32, 2.4, -.15, 0, .36);
    return base;
  }
  if (hm === 2) {
    const cap = new T.Mesh(new T.SphereGeometry(.4, 24, 16, 0, Math.PI * 2, 0, Math.PI * .5), mat); cap.position.set(0, 1.1, -.05); cap.rotation.x = -.45; cap.scale.set(1.06, 1.05, 1.05); g.add(cap);
    // 一圈一圈蓬蓬的大波浪
    const pts = covered ? 18 : 34;
    for (let k = 0; k < pts; k++) {
      const el = Math.acos(1 - (k + .5) / pts * 1.2), th = k * 2.399 + .4;
      if (Math.cos(th) > .45 && el > .62) continue;
      if (covered && el < .95) continue;
      const r = .16 + (k % 3) * .015;
      clump(g, k % 2 ? mat : mat2, r, Math.sin(el) * Math.sin(th) * .38, 1.1 + Math.cos(el) * .35, Math.sin(el) * Math.cos(th) * .37 - .03);
    }
    // 波浪瀏海
    for (let i = 0; i < 5; i++) { const th = (i - 2) * .32 + .05; clump(g, i % 2 ? mat2 : mat, .12, Math.sin(th) * .31, 1.31 - Math.abs(i - 2) * .025, Math.cos(th) * .27, 1.15, .8, .8); }
    const rows = longish ? 4 : bobish ? 2 : 0;
    for (let rI = 0; rI < rows; rI++) for (let k = 0; k < 9; k++) {
      const th = Math.PI * (.45 + 1.1 * k / 8), y = .98 - rI * .13, rad = .36 + rI * .02;
      clump(g, (k + rI) % 2 ? mat : mat2, .14, Math.sin(th) * rad + Math.sin(rI * 2 + k) * .015, y, Math.cos(th) * rad - .04);
    }
    return cap;
  }
  // hm === 3 齊瀏海、實心大塊
  const cap = new T.Mesh(new T.SphereGeometry(.405, 30, 18, 0, Math.PI * 2, 0, Math.PI * .5), mat); cap.position.set(0, 1.11, -.03); cap.rotation.x = -.15; cap.scale.set(1.08, 1.06, 1.06); g.add(cap);
  if (!covered) { // 頭頂髮旋小隆起
    clump(g, mat, .2, 0, 1.42, -.08, 1.25, .45, 1.2);
  }
  // 齊瀏海：順著頭形的一片厚瀏海，下緣切齊
  const PL = Math.PI * .78; // 前方的弧（瀏海寬度）
  const fr = new T.Mesh(new T.SphereGeometry(.425, 30, 10, Math.PI / 2 - PL / 2, PL, Math.PI * .15, Math.PI * .28), mat); fr.material.side = T.DoubleSide;
  fr.position.set(0, 1.1, -.03); fr.scale.set(1.08, 1.06, 1.06); g.add(fr);
  const frEdge = new T.Mesh(new T.TorusGeometry(.425 * Math.sin(Math.PI * .43), .03, 8, 24, PL), mat2); frEdge.rotation.set(Math.PI / 2, 0, Math.PI / 2 - PL / 2); frEdge.position.set(0, 1.1 + .425 * 1.06 * Math.cos(Math.PI * .43), -.03); frEdge.scale.set(1.08, 1.06, 1); g.add(frEdge);
  // 後面和兩側：順著頭形往下，長髮再接一段直直的
  const bk = new T.Mesh(new T.SphereGeometry(.43, 30, 12, Math.PI / 2 + PL / 2, Math.PI * 2 - PL, Math.PI * .15, Math.PI * (bobish || longish ? .5 : .42)), mat); bk.material.side = T.DoubleSide;
  bk.position.set(0, 1.1, -.03); bk.scale.set(1.08, 1.06, 1.06); g.add(bk);
  if (longish) { const ln = new T.Mesh(new T.CylinderGeometry(.46, .5, .4, 30, 1, true, PL / 2, Math.PI * 2 - PL), mat); ln.material.side = T.DoubleSide; ln.position.set(0, .9, -.03); ln.scale.set(1.08, 1, 1.06); g.add(ln); }
  if (longish || bobish) for (const sd of [-1, 1]) { const sl = new T.Mesh(new T.CapsuleGeometry(.08, longish ? .4 : .2, 6, 12), mat); sl.position.set(sd * .38, longish ? .88 : 1.0, .14); sl.scale.set(.85, 1, .9); g.add(sl); outline(sl, 1.06); }
  return cap;
}
function addHair(g, o) {
  const mat = hairMat(o.hair), st = o.style || 'fluffy';
  const covered = o.cap || o.hat;
  // 瀏海：七絡，中間長、旁邊短，稍微斜向一邊
  if (st !== 'curly') {
    const n = 9;
    for (let i = 0; i < n; i++) {
      const u = (i - (n - 1) / 2) / ((n - 1) / 2); // -1..1
      const th = u * 1.0 + .06;
      const len = (st === 'spiky' ? .24 : .31) - Math.abs(u) * .04 + (i % 2) * .03;
      lock(g, mat, len, .125, th, .3 + Math.abs(u) * .22, .74 + Math.abs(u) * .12, .3, -u * .3 + .12, .37);
    }
  }
  // 兩側和後面
  const sideLen = st === 'long' ? .62 : st === 'bob' ? .42 : .28;
  const backLen = st === 'long' ? .72 : st === 'bob' ? .44 : .3;
  if (st !== 'curly') {
    for (const sd of [-1, 1]) for (let j = 0; j < 4; j++) {
      lock(g, mat, sideLen - j * .02, st === 'long' ? .17 : .15, sd * (1.22 + j * .24), 1.0 + j * .04, .02, .05, 0, .38);
    }
    for (let j = 0; j < 12; j++) {
      const th = Math.PI * (.6 + .8 * j / 11);
      lock(g, mat, backLen - (j % 2) * .04, .18, th, 1.05, .12, .06, (j - 5.5) * .025, .38);
    }
    // 髮量底：補滿縫隙
    if (st === 'long') { clump(g, mat, .34, 0, .96, -.17, 1.12, 1.45, .78); for (const sd of [-1, 1]) clump(g, mat, .14, sd * .3, .86, .0, .75, 2.3, 1.05); }
    else if (st === 'bob') { clump(g, mat, .34, 0, 1.0, -.12, 1.15, 1.12, .88); for (const sd of [-1, 1]) clump(g, mat, .15, sd * .31, .96, .02, .75, 1.5, 1.05); }
    else clump(g, mat, .33, 0, 1.1, -.08, 1.12, 1.0, 1.0);
  }
  // 頭頂往上翹
  if (st === 'spiky' && !covered) {
    for (let k = 0; k < 9; k++) { const th = k / 9 * Math.PI * 2; lock(g, mat, .22, .07, th, .35, 2.4, -.1, 0, .3); }
  }
  if (st === 'curly') {
    const cm = mat;
    for (let k = 0; k < 40; k++) {
      const el = Math.acos(1 - (k + .5) / 40 * 1.25), th = k * 2.399;
      if (Math.cos(th) > .55 && el > .75) continue; // 留出臉
      if (covered && el < .9) continue;
      clump(g, cm, .085, Math.sin(el) * Math.sin(th) * .36, 1.1 + Math.cos(el) * .34, Math.sin(el) * Math.cos(th) * .35 - .02);
    }
    for (let i = 0; i < 6; i++) { const th = (i - 2.5) * .28; clump(g, cm, .07, Math.sin(th) * .3, 1.33 - Math.abs(th) * .05, Math.cos(th) * .25); }
  }
  if (o.tuft && !covered) lock(g, mat, .2, .05, .3, .05, 2.6, .25, .4, .32);
}
// 衣服：洋裝、吊帶裙、連帽衣、條紋、吊帶褲、廚師服、背心
function addOutfit(g, o, arms) {
  const f = o.outfit; if (!f) return;
  const sh = M(o.shirt);
  const skirt = (col, len) => {
    const sk = new T.Mesh(new T.CylinderGeometry(.19, .34, len || .3, 20, 1, true), M(col)); sk.material.side = T.DoubleSide;
    sk.position.y = .5 - (len || .3) / 2; g.add(sk); outline(sk, 1.04);
    const hem = new T.Mesh(new T.TorusGeometry(.335, .02, 6, 24), M(o.trim || '#ffffff')); hem.rotation.x = Math.PI / 2; hem.position.y = .5 - (len || .3); g.add(hem);
    return sk;
  };
  if (f === 'dress' || f === 'jumper') {
    const col = f === 'dress' ? o.shirt : o.dress;
    const sk = skirt(col, .32);
    if (o.dots) for (let i = 0; i < 14; i++) { const a = i * 2.4, h = .08 + (i % 3) * .08, r = .2 + h * .4; const d = new T.Mesh(CLUMP, M(o.dots)); d.scale.setScalar(.025); d.position.set(Math.sin(a) * (r + .3 * (.3 - h) * 0 + .02 + (1 - h / .32) * .1), .5 - h - .02, Math.cos(a) * (r + .02 + (1 - h / .32) * .1)); g.add(d); }
    if (f === 'jumper') {
      box(.26, .2, .05, o.dress, 0, .6, .18, g); for (const s of [-1, 1]) { box(.05, .26, .05, o.dress, s * .1, .66, .12, g).rotation.x = -.35; const b = new T.Mesh(CLUMP, M('#ffd84a')); b.scale.setScalar(.025); b.position.set(s * .09, .68, .21); g.add(b); }
    } else {
      const belt = new T.Mesh(new T.TorusGeometry(.2, .03, 6, 20), M(o.trim || '#ffffff')); belt.rotation.x = Math.PI / 2; belt.position.y = .5; g.add(belt);
      if (!o.apron) for (const s of [-1, 1]) { const bw = new T.Mesh(CLUMP, M(o.trim || '#ffffff')); bw.scale.set(.06, .045, .03); bw.position.set(s * .055, .5, -.21); bw.rotation.z = s * .4; g.add(bw); }
    }
    for (const a of arms) { const pf = new T.Mesh(CLUMP, sh); pf.scale.setScalar(.095); pf.position.y = -.02; a.add(pf); outline(pf, 1.12); }
  } else if (f === 'overall') {
    box(.27, .22, .05, o.pants, 0, .55, .18, g); for (const s of [-1, 1]) { box(.05, .28, .05, o.pants, s * .1, .64, .1, g).rotation.x = -.45; box(.05, .28, .05, o.pants, s * .1, .64, -.1, g).rotation.x = .45; const b = new T.Mesh(CLUMP, M('#ffd84a')); b.scale.setScalar(.028); b.position.set(s * .1, .64, .21); g.add(b); }
    box(.12, .08, .02, o.pants, 0, .5, .21, g);
    const waist = new T.Mesh(new T.CylinderGeometry(.205, .21, .14, 20), M(o.pants)); waist.position.y = .42; g.add(waist); outline(waist, 1.05);
  } else if (f === 'hoodie') {
    const hood = new T.Mesh(new T.TorusGeometry(.15, .075, 8, 18, Math.PI * 1.3), sh); hood.position.set(0, .78, -.04); hood.rotation.set(Math.PI / 2 + .3, 0, Math.PI * .85); g.add(hood); outline(hood, 1.08);
    box(.24, .1, .04, o.trim || '#ffffff', 0, .46, .19, g);
    for (const s of [-1, 1]) cyl(.012, .012, .14, '#ffffff', s * .05, .66, .2, g);
    const cuff = new T.Mesh(new T.CylinderGeometry(.2, .2, .05, 20), M(o.trim || '#ffffff')); cuff.position.y = .38; g.add(cuff);
  } else if (f === 'stripes') {
    for (const y of [.43, .52, .61, .7]) { const r = y > .66 ? .17 : .205; const st = new T.Mesh(new T.TorusGeometry(r, .022, 6, 24), M(o.trim || '#ffffff')); st.rotation.x = Math.PI / 2; st.position.y = y; st.scale.set(1, .9, 1); g.add(st); }
    for (const a of arms) for (const y of [-.06, -.14]) { const st = new T.Mesh(new T.TorusGeometry(.062, .015, 6, 14), M(o.trim || '#ffffff')); st.rotation.x = Math.PI / 2; st.position.y = y; a.add(st); }
  } else if (f === 'chef') {
    for (const s of [-1, 1]) for (const y of [.46, .56, .66]) { const b = new T.Mesh(CLUMP, M('#3a2a20')); b.scale.setScalar(.022); b.position.set(s * .06, y, .2); g.add(b); }
    const sc = new T.Mesh(new T.ConeGeometry(.08, .14, 8), M('#e8413a')); sc.position.set(0, .7, .18); sc.rotation.x = Math.PI; g.add(sc);
    const kn = new T.Mesh(new T.TorusGeometry(.13, .035, 8, 18), M('#e8413a')); kn.position.y = .77; kn.rotation.x = Math.PI / 2; g.add(kn);
  } else if (f === 'vest') {
    for (const s of [-1, 1]) { const v = box(.13, .32, .05, o.vest, s * .075, .56, .17, g); v.rotation.y = s * .25; }
    for (const y of [.48, .56]) { const b = new T.Mesh(CLUMP, M('#ffd84a')); b.scale.setScalar(.02); b.position.set(0, y, .21); g.add(b); }
    for (const s of [-1, 1]) { const bw = new T.Mesh(CLUMP, M('#e8413a')); bw.scale.set(.05, .035, .025); bw.position.set(s * .045, .73, .19); bw.rotation.z = s * .5; g.add(bw); }
  }
}
function makePerson(o) {
  // Q 版比例：大頭、短手短腳
  const g = new T.Group();
  const legs = [], arms = [];
  for (const s of [-1, 1]) {
    const p = new T.Group(); p.position.set(s * .1, .32, 0); g.add(p);
    const leg = new T.Mesh(new T.CapsuleGeometry(.075, .14, 4, 8), M(o.pants)); leg.position.y = -.13; p.add(leg);
    const shoe = new T.Mesh(new T.SphereGeometry(.1, 10, 8), M(o.shoe || '#5a3a2a')); shoe.scale.set(1, .6, 1.35); shoe.position.set(0, -.26, .03); p.add(shoe); legs.push(p);
    const a = new T.Group(); a.position.set(s * .23, .7, 0); a.rotation.z = s * .15; g.add(a);
    const arm = new T.Mesh(new T.CapsuleGeometry(.06, .14, 4, 8), M(o.shirt)); arm.position.y = -.1; a.add(arm);
    const h = new T.Mesh(new T.SphereGeometry(.07, 10, 8), M(o.skin)); h.position.y = -.24; a.add(h); arms.push(a);
  }
  const body = new T.Mesh(new T.CapsuleGeometry(.2, .14, 6, 14), M(o.shirt)); body.position.y = .55; body.scale.set(1, 1, .9); g.add(body);
  addOutfit(g, o, arms);
  if (o.apron) { const ap = new T.Mesh(new T.SphereGeometry(.19, 12, 10, 0, Math.PI * 2, Math.PI * .3, Math.PI * .5), M(o.apron)); ap.position.set(0, .52, .03); ap.scale.set(1, 1.1, 1); g.add(ap); }
  const head = new T.Mesh(new T.SphereGeometry(.34, 22, 16), M(o.skin)); head.position.y = 1.08; head.scale.set(1.05, .95, 1); g.add(head);
  const hm = o.hm != null ? o.hm : HAIR_MODE;
  let hair;
  if (hm) hair = addHairV(g, o, hm);
  else { hair = new T.Mesh(new T.SphereGeometry(.385, 28, 18, 0, Math.PI * 2, 0, Math.PI * .55), hairMat(o.hair)); hair.position.set(0, 1.1, -.04); hair.rotation.x = -.5; hair.scale.set(1.08, 1.06, 1.06); g.add(hair); addHair(g, o); }
  if (o.pony && hm) {} else if (o.pony && false) { // 馬尾：從髮圈垂下來的兩束
    for (const [dx, w, ln] of [[-.03, .11, 1], [.04, .09, .85]]) {
      const pts = [[0, 1.16, -.38], [0, 1.1, -.46], [0, 1.0, -.5], [0, .9, -.49], [0, .8, -.45]].slice(0, ln < 1 ? 4 : 5).map(([x, y, z], i) => new T.Vector3(x + dx * i * .5, y, z));
      const k = 'pony' + dx; if (!STRAND_GEO[k]) STRAND_GEO[k] = [strandGeo(pts, w, 0, 2.2), strandGeo(pts, w, .014, 2.2)];
      const m = new T.Mesh(STRAND_GEO[k][0], dx < 0 ? hairMatFor(o) : solidHair('#' + new T.Color(o.hair).multiplyScalar(.86).getHexString())); g.add(m);
      const ol = new T.Mesh(STRAND_GEO[k][1], OUTLINE_MAT); ol.userData.ol = true; m.add(ol);
    }
    const tie = new T.Mesh(new T.TorusGeometry(.06, .025, 6, 12), M('#ff5a8a')); tie.position.set(0, 1.15, -.4); tie.rotation.x = .6; g.add(tie);
  } else if (o.pony && !hm) {
    lock(g, hairMatFor(o), .5, .15, Math.PI, 1.0, .55, .25, 0, .42); lock(g, hairMatFor(o), .4, .11, Math.PI + .25, 1.05, .45, .2, .2, .42);
    const tie = new T.Mesh(new T.TorusGeometry(.06, .025, 6, 12), M('#ff5a8a')); tie.position.set(0, 1.2, -.33); tie.rotation.x = .3; g.add(tie);
  }
  if (o.buns) for (const s of [-1, 1]) { const bn = new T.Mesh(new T.SphereGeometry(.13, 16, 12), hairMatFor(o)); if (hm) { bn.scale.setScalar(1.15); bn.position.set(s * .3, 1.47, -.06); } else bn.position.set(s * .26, 1.36, -.05); g.add(bn); }
  if (o.hat) { cyl(.25, .3, .24, o.hat, 0, 1.47, -.03, g); const top = new T.Mesh(new T.SphereGeometry(.24, 14, 10), M(o.hat)); top.position.set(0, 1.64, -.03); top.scale.set(1.25, .75, 1.25); g.add(top); }
  if (o.cap) { const cp = new T.Mesh(new T.SphereGeometry(.44, 22, 12, 0, Math.PI * 2, 0, Math.PI * .42), M(o.cap)); cp.position.set(0, 1.1, -.03); cp.rotation.x = -.2; if (hm) cp.scale.setScalar(1.05); g.add(cp); outline(cp, 1.03); const brim = new T.Mesh(new T.CylinderGeometry(.24, .24, .035, 16, 1, false, -Math.PI / 2, Math.PI), M(o.cap)); brim.position.set(0, 1.33, .33); brim.rotation.x = .12; g.add(brim); }
  for (const s of [-1, 1]) {
    const e = new T.Mesh(EYE_GEO, M('#2a1a10')); e.position.set(s * .12, 1.05, .312); e.scale.set(.85, 1.2, .5); g.add(e);
    const hi = new T.Mesh(HI_GEO, HI_MAT); hi.position.set(s * .12 + .02, 1.085, .34); g.add(hi);
    const hi2 = new T.Mesh(HI_GEO, HI_MAT); hi2.scale.setScalar(.5); hi2.position.set(s * .12 - .015, 1.03, .34); g.add(hi2);
    const bl = new T.Mesh(BLUSH_GEO, BLUSH_MAT); bl.position.set(s * .2, .97, .26); bl.scale.set(1.1, .6, .4); g.add(bl);
  }
  for (const s of [-1, 1]) { const ear = new T.Mesh(new T.SphereGeometry(.07, 10, 8), M(o.skin)); ear.position.set(s * .345, 1.04, 0); ear.scale.set(.6, 1, .8); outline(ear, 1.12); g.add(ear); }
  const nose = new T.Mesh(new T.SphereGeometry(.025, 8, 6), M(o.skin)); nose.position.set(0, 1.0, .335); g.add(nose);
  const collar = new T.Mesh(new T.TorusGeometry(.13, .035, 8, 18), M(o.collar || '#ffffff')); collar.position.set(0, .76, 0); collar.rotation.x = Math.PI / 2; g.add(collar);
  outline(head, 1.045); if (!hm) outline(hair, 1.035); outline(body, 1.07);
  legs.forEach(l => l.children.slice().forEach(m => outline(m, 1.12))); arms.forEach(a => a.children.slice().forEach(m => outline(m, 1.13)));
  const mouth = new T.Mesh(MOUTH_GEO, M('#8a3a2a')); mouth.position.set(0, .97, .325); mouth.rotation.z = Math.PI; g.add(mouth);
  const shadow = new T.Mesh(new T.CircleGeometry(.35, 16), new T.MeshBasicMaterial({ color: '#000', transparent: true, opacity: .15, depthWrite: false }));
  shadow.rotation.x = -Math.PI / 2; shadow.position.y = .02; g.add(shadow);
  g.traverse(m => { if (m.isMesh && m !== shadow && m.material !== BLUSH_MAT && !m.userData.ol && !m.userData.noShadow) m.castShadow = true; });
  return { g, legs, arms, phase: Math.random() * 6, carry: [] };
}
function animPerson(p, moving, dt, carrying, sitting) {
  if (moving) p.phase += dt * 11;
  const sw = moving ? Math.sin(p.phase) * .6 : 0;
  if (sitting) { p.legs[0].rotation.x = p.legs[1].rotation.x = -1.5; }
  else { p.legs[0].rotation.x = sw; p.legs[1].rotation.x = -sw; }
  const armC = carrying ? -1.25 : null;
  p.arms[0].rotation.x = armC !== null ? armC : -sw * .8;
  p.arms[1].rotation.x = armC !== null ? armC : sw * .8;
  p.g.position.y = moving ? Math.abs(Math.sin(p.phase)) * .05 : 0;
}
function faceTo(p, dx, dz, dt) {
  if (Math.abs(dx) + Math.abs(dz) < 1e-4) return;
  const target = Math.atan2(dx, dz); let d = target - p.g.rotation.y;
  while (d > Math.PI) d -= Math.PI * 2; while (d < -Math.PI) d += Math.PI * 2;
  p.g.rotation.y += d * Math.min(1, dt * 14);
}
function carryPos(i, type) { // 手上第 i 個的位置（本地座標）
  return new T.Vector3(0, .66 + i * (ITEM_H[type] || .3), .5);
}

// ---------------- 玩家 ----------------
const player = makePerson({ outfit: 'dress', dots: '#ffffff', trim: '#ffffff', style: 'long', tuft: true, collar: '#ffcf3a', shirt: '#6ec6ff', pants: '#3a4a7a', skin: '#ffe0c2', hair: '#e8742a', pony: true, apron: '#ffffff', shoe: '#ff6b8a' });
player.g.position.set(0, 0, 3); scene.add(player.g);
player.trays = [];
// 背上的鈔票堆
const backStack = new T.InstancedMesh(GEO.bill, BILL_MAT, 60);
backStack.castShadow = true; player.g.add(backStack);
{ const m4 = new T.Matrix4(); for (let i = 0; i < 60; i++) { m4.makeTranslation(0, .45 + i * .062, -.44); backStack.setMatrixAt(i, m4); } }
function updateBackStack() { backStack.count = S.money <= 0 ? 0 : Math.min(60, Math.ceil(Math.sqrt(S.money) * 1.6)); }

// ---------------- 浮動文字 / 飛行物 ----------------
const floats = [];
function floatText(txt, pos, color) {
  const c = document.createElement('canvas'); c.width = 160; c.height = 64; const g = c.getContext('2d');
  g.font = '900 44px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineWidth = 8; g.strokeStyle = '#fff'; g.strokeText(txt, 80, 34); g.fillStyle = color || '#2f9a3a'; g.fillText(txt, 80, 34);
  const sp = new T.Sprite(new T.SpriteMaterial({ map: canvasTex(c), depthTest: false, transparent: true }));
  sp.scale.set(1.4, .56, 1); sp.position.copy(pos); sp.renderOrder = 10; scene.add(sp); floats.push({ sp, t: 0 });
}
const flyers = [];
function fly(obj, from, toFn, dur, done, arc, delay) {
  cancelFly(obj); scene.add(obj); obj.position.copy(from);
  const f = { obj, from: from.clone(), toFn, t: -(delay || 0) / (dur || .3), dur: dur || .3, done, arc: arc == null ? 1 : arc };
  obj.userData.fl = f; flyers.push(f);
}
function cancelFly(obj) { const f = obj.userData.fl; if (!f) return; const i = flyers.indexOf(f); if (i >= 0) flyers.splice(i, 1); obj.userData.fl = null; }
function worldOf(obj, local) { return obj.localToWorld(local.clone()); }

// ---------------- 物件 ----------------
const stations = {}; // food -> station
const tables = [];
const piles = [];
const staff = [];
const customers = [];
let counter = null; // 一樓櫃台
const counters = []; // 每一層的櫃台
const shelf = { burger: [], drink: [], fries: [], ice: [] };
const SHELF_X = { burger: -1.3, drink: -.5, fries: .3, ice: 1.1, pizza: -1.3, donut: -.3, coffee: .7 };
const ctrOf = fl => counters.find(c => c.floor === fl) || null;
const SHELF_MAX = 24;

function makePile(x, y, z) { const p = { x, y, z, amount: 0, meshes: [] }; piles.push(p); return p; }
function addToPile(p, n) { p.amount += n; refreshPile(p); }
function refreshPile(p) {
  const want = p.amount <= 0 ? 0 : Math.min(18, Math.ceil(p.amount / 4));
  while (p.meshes.length < want) {
    const i = p.meshes.length, m = makeItem('bill');
    m.position.set(p.x + ((i % 2) - .5) * .46, p.y + Math.floor(i / 2) * .062, p.z); scene.add(m); p.meshes.push(m);
  }
  while (p.meshes.length > want) scene.remove(p.meshes.pop());
}

function iconSprite(type, y, parent, x, z, s) {
  const c = document.createElement('canvas'); c.width = c.height = 128; const g = c.getContext('2d');
  g.beginPath(); g.arc(64, 64, 58, 0, 7); g.fillStyle = '#fff'; g.fill(); g.lineWidth = 6; g.strokeStyle = '#4a2a14'; g.stroke();
  icon(g, type, 64, 66, 84);
  const sp = new T.Sprite(new T.SpriteMaterial({ map: canvasTex(c), transparent: true })); sp.scale.set(s || .9, s || .9, 1); sp.position.set(x || 0, y, z || 0); parent.add(sp); return sp;
}

function buildStation(u) {
  const g = new T.Group(); g.position.set(u.x, 0, u.z); scene.add(g);
  const f = u.food;
  const col = { burger: '#7a7a85', drink: '#3a7bd5', fries: '#e0b030', ice: '#f29ec8', pizza: '#8a8a95', donut: '#f6c0da', coffee: '#7a5a48' }[f];
  box(1.6, .9, 1.4, col, 0, .45, -.1, g);
  box(1.7, .08, 1.5, '#d8dde5', 0, .94, -.1, g);
  if (f === 'burger') {
    box(1.0, .05, .6, '#222', -.0, 1.0, -.45, g);
    for (const x of [-.25, .2]) { const p = cyl(.16, .16, .05, '#6b3519', x, 1.05, -.45, g); }
    box(1.6, .9, .2, '#e8413a', 0, 1.4, -.75, g);
    box(1.2, .2, .9, '#9aa0aa', 0, 2.2, -.4, g);
  } else if (f === 'drink') {
    box(1.4, 1.1, .5, '#2d63b3', 0, 1.5, -.55, g);
    for (const x of [-.4, 0, .4]) { box(.12, .2, .14, '#ddd', x, 1.1, -.25, g); }
    for (const [x, c] of [[-.4, '#ff5a4a'], [0, '#ffb02a'], [.4, '#6bd04a']]) box(.3, .3, .05, c, x, 1.65, -.29, g);
  } else if (f === 'fries') {
    box(1.3, .1, .7, '#999', 0, 1.0, -.45, g);
    box(.5, .08, .5, '#ffd84a', -.3, 1.06, -.45, g); box(.5, .08, .5, '#ffd84a', .3, 1.06, -.45, g);
    box(.06, .5, .06, '#555', -.3, 1.3, -.2, g); box(.06, .5, .06, '#555', .3, 1.3, -.2, g);
  } else if (f === 'pizza') {
    box(1.4, .8, .7, '#c9643a', 0, 1.35, -.45, g); box(.9, .35, .05, '#2a1a10', 0, 1.3, -.09, g, false); box(.8, .25, .02, '#ff8a2a', 0, 1.3, -.06, g, false);
    cyl(.18, .22, .7, '#a04a2a', .4, 2.1, -.55, g);
  } else if (f === 'donut') {
    box(1.3, .5, .7, '#ff9ac8', 0, 1.2, -.45, g); const d = new T.Mesh(new T.TorusGeometry(.3, .13, 10, 20), M('#ff8fc0')); d.position.set(0, 1.85, -.45); d.castShadow = true; g.add(d);
  } else if (f === 'coffee') {
    box(1.3, 1.1, .6, '#5a3a2a', 0, 1.5, -.5, g); box(.5, .12, .3, '#c0c4cc', 0, 1.6, -.1, g); box(.3, .3, .05, '#ffd84a', -.35, 1.75, -.19, g, false);
  } else if (f === 'ice') {
    box(1.2, 1.0, .6, '#ffd1e6', 0, 1.45, -.5, g);
    const s = new T.Mesh(new T.ConeGeometry(.3, .5, 12), M('#ffffff')); s.position.set(0, 2.2, -.5); s.castShadow = true; g.add(s);
  }
  iconSprite(f, 3.0, g, 0, -.3, 1.0);
  const st = { food: f, g, x: u.x, z: u.z, floor: floorOf(u.x), items: [], timer: 0, max: 8, pick: new T.Vector3(u.x, 0, u.z + 1.5) };
  stations[f] = st;
  addObst(u.x - .85, u.x + .85, u.z - .85, u.z + .65);
  return st;
}
function stationSlot(st, i) { const col = i % 2, row = Math.floor(i / 2); return new T.Vector3(st.x + (col ? .35 : -.35), .98 + row * ITEM_H[st.food], st.z + .3); }

function buildCounter(u) {
  const ox = u.x;
  const g = new T.Group(); g.position.set(ox, 0, -3); scene.add(g);
  box(5.2, 1.0, 1.0, '#c96f3a', 0, .5, 0, g);
  box(5.4, .1, 1.2, '#fff1de', 0, 1.02, 0, g);
  for (let i = 0; i < 5; i++) box(.9, .5, .02, i % 2 ? '#ffcf3a' : '#e8562a', -2 + i, .5, .51, g, false);
  const reg = new T.Group(); reg.position.set(2.1, 1.07, -.1); g.add(reg);
  box(.6, .25, .45, '#5b6a80', 0, .12, 0, reg); box(.45, .32, .06, '#2d3a4d', 0, .45, -.1, reg); box(.36, .22, .02, '#7fe0a0', 0, .45, -.06, reg, false);
  const fl = floorOf(ox);
  const c = { g, ox, floor: fl, pile: makePile(ox - 2.2, 1.08, -3), queue: [], shelf: fl === 1 ? shelf : { pizza: [], donut: [], coffee: [] }, spawnT: 1 };
  counters.push(c); if (fl === 1) counter = c;
  addObst(ox - 2.7, ox + 2.7, -3.6, -2.4);
}
function buildTable(u) {
  const g = new T.Group(); g.position.set(u.x, 0, u.z); scene.add(g);
  box(1.7, .08, 1.0, '#fff3dc', 0, .78, 0, g); box(1.1, .02, .5, '#e8413a', 0, .83, 0, g, false);
  cyl(.06, .08, .76, '#8a5a32', 0, .38, 0, g); box(.8, .05, .5, '#8a5a32', 0, .03, 0, g);
  if (u.x > 7.5 && u.x < 40) { cyl(.04, .04, 2.2, '#dddddd', 0, 1.1, 0, g); const um = new T.Mesh(new T.ConeGeometry(.75, .35, 8), M(u.x > 12 ? '#4fb0ff' : '#ff6b4a')); um.position.y = 2.4; um.castShadow = true; g.add(um); }
  const seats = [];
  for (const s of [-1, 1]) {
    const ch = new T.Group(); ch.position.set(0, 0, s * .9); g.add(ch);
    box(.55, .08, .5, '#e8413a', 0, .46, 0, ch); box(.55, .55, .08, '#e8413a', 0, .75, s * .25, ch);
    for (const [a, b] of [[-.22, -.2], [.22, -.2], [-.22, .2], [.22, .2]]) box(.05, .44, .05, '#8a5a32', a, .22, b, ch);
    seats.push({ x: u.x, z: u.z + s * .9, face: -s, cust: null, dirty: false, tray: null, plate: new T.Vector3(u.x, .82, u.z + s * .28) });
  }
  const tfl = floorOf(u.x), tox = tfl === 2 ? OX : 0;
  const aisle = tfl === 2 ? (u.x < OX ? OX - 2.4 : OX + 2.4) : u.x < 7.5 ? (u.x < 0 ? -2.4 : 2.4) : 11.5;
  const t = { g, x: u.x, z: u.z, floor: tfl, seats, aisle, pile: makePile(u.x + ((u.x - tox) < 0 || (tfl === 1 && u.x > 12) ? -.55 : .55), .84, u.z), id: u.id };
  t.pile.tx = u.x; t.pile.tz = u.z;
  tables.push(t);
  addObst(u.x - .85, u.x + .85, u.z - .5, u.z + .5);
  return t;
}
let upgStand = null;
function buildUpgrade(u) {
  const g = new T.Group(); g.position.set(u.x + .5, 0, u.z); g.rotation.y = -Math.PI / 2; scene.add(g);
  box(1.6, .8, .8, '#6b8fd8', 0, .4, 0, g); box(1.7, .07, .9, '#fff1de', 0, .82, 0, g);
  box(.6, .4, .05, '#2d3a4d', 0, 1.1, -.1, g); box(.5, .3, .02, '#ffcf3a', 0, 1.1, -.07, g, false);
  iconSprite('up', 2.0, g, 0, 0, .9);
  addObst(u.x + .1, u.x + .9, u.z - .8, u.z + .8);
  upgStand = new T.Vector3(u.x - .8, 0, u.z);
  const ring = new T.Mesh(new T.RingGeometry(.6, .78, 32), new T.MeshBasicMaterial({ color: '#ffffff', transparent: true, opacity: .9 }));
  ring.rotation.x = -Math.PI / 2; ring.position.set(upgStand.x, .03, upgStand.z); scene.add(ring);
  const c = document.createElement('canvas'); c.width = c.height = 128; icon(c.getContext('2d'), 'up', 64, 64, 80);
  const ic = new T.Mesh(new T.PlaneGeometry(.8, .8), new T.MeshBasicMaterial({ map: canvasTex(c), transparent: true }));
  ic.rotation.order = 'YXZ'; ic.rotation.set(-Math.PI / 2, CAM_YAW, 0); ic.position.set(upgStand.x, .035, upgStand.z); scene.add(ic);
}
const trashes = [];
function makeTrash(x, z) {
  const t = new T.Group(); t.position.set(x, 0, z); scene.add(t);
  cyl(.42, .36, .95, '#3f9a4a', 0, .48, 0, t); cyl(.46, .46, .08, '#2f7a38', 0, .98, 0, t);
  iconSprite('tray', 1.8, t, 0, 0, .75);
  addObst(x - .45, x + .45, z - .45, z + .45); trashes.push(t); return t;
}
const trash = makeTrash(-6.6, -4.6);
const trashOf = fl => trashes.find(t => floorOf(t.position.x) === fl) || trash;

const STAFF_LOOK = {
  cashier: { outfit: 'dress', trim: '#ffffff', style: 'bob', shirt: '#ff8fb8', pants: '#5a4a6a', skin: '#ffe0c2', hair: '#3a2010', apron: '#ffffff', buns: true },
  runner: { outfit: 'chef', style: 'fluffy', shirt: '#ffffff', pants: '#5a4a3a', skin: '#f0c49a', hair: '#2a1a10', hat: '#ffffff' },
  cleaner: { outfit: 'overall', style: 'fluffy', shirt: '#6bd04a', pants: '#3a6ad8', skin: '#ffe0c2', hair: '#8a4a20', cap: '#3f9a4a' },
};
const STAFF_DESC = { cashier: '收銀員會站在收銀機，幫你把櫃台上的餐賣給客人', runner: '送餐員會把機器做好的餐端到櫃台', cleaner: '清潔員會收髒盤子，拿去丟垃圾桶' };
function setBadge(s, key) { // 員工頭上的小圖示：在等什麼
  if (s.badgeKey === key) return; s.badgeKey = key;
  if (!s.badge) {
    const c = document.createElement('canvas'); c.width = c.height = 128;
    s.badge = new T.Sprite(new T.SpriteMaterial({ map: canvasTex(c), transparent: true, depthTest: false })); s.badge.renderOrder = 4; s.badge.scale.set(.8, .8, 1); s.badge.position.y = 2.25; s.p.g.add(s.badge); s.badgeC = c;
  }
  s.badge.visible = !!key; if (!key) return;
  const g = s.badgeC.getContext('2d'); g.clearRect(0, 0, 128, 128);
  g.beginPath(); g.arc(64, 64, 54, 0, 7); g.fillStyle = '#fff'; g.fill(); g.lineWidth = 6; g.strokeStyle = '#4a2a14'; g.stroke();
  const [k, f] = key.split(':');
  if (k === 'need') { icon(g, f, 62, 66, 72); g.beginPath(); g.arc(100, 26, 20, 0, 7); g.fillStyle = '#e8413a'; g.fill(); g.lineWidth = 4; g.strokeStyle = '#fff'; g.stroke(); g.fillStyle = '#fff'; g.font = '900 30px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('!', 100, 28); }
  else icon(g, k, 64, 66, 76);
  s.badge.material.map.needsUpdate = true;
}
function buildStaff(u) {
  const p = makePerson(STAFF_LOOK[u.role]); p.g.position.set(u.x, 0, u.z); scene.add(p.g);
  const s = { role: u.role, p, carry: [], trays: [], path: [], state: 'idle', wait: 0, target: null, home: new T.Vector3(u.x, 0, u.z), floor: floorOf(u.x) };
  staff.push(s); return s;
}
function doExpand() {
  terrace.visible = true; fence.visible = false; rightWallMesh.visible = false;
  rightWallObst.z0 = rightWallObst.z1 = -99;
  addObst(7.5, 15.8, -2.8, -2.5); addObst(15.5, 15.8, -2.8, 10.8); addObst(7.5, 9.9, 10.5, 10.8); addObst(13.1, 15.8, 10.5, 10.8);
}

// ---------------- 電扶梯和二樓 ----------------
const escTex = [];
function stepTex() { const c = document.createElement('canvas'); c.width = 64; c.height = 32; const g = c.getContext('2d'); g.fillStyle = '#8f99a8'; g.fillRect(0, 0, 64, 32); g.fillStyle = '#5b6575'; for (let i = 0; i < 4; i++) g.fillRect(i * 16, 0, 4, 32); g.fillStyle = '#ffcf3a'; g.fillRect(0, 0, 64, 3); g.fillRect(0, 29, 64, 3); return c; }
function labelSprite(txt, x, y, z, parent) {
  const c = document.createElement('canvas'); c.width = 256; c.height = 96; const g = c.getContext('2d');
  rr(g, 6, 6, 244, 84, 30); g.fillStyle = '#3fb34f'; g.fill(); g.lineWidth = 8; g.strokeStyle = '#fff'; g.stroke();
  g.fillStyle = '#fff'; g.font = '900 46px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, 128, 50);
  const sp = new T.Sprite(new T.SpriteMaterial({ map: canvasTex(c), transparent: true })); sp.scale.set(1.8, .675, 1); sp.position.set(x, y, z); (parent || scene).add(sp); return sp;
}
function escalator(x0, y0, x1, y1, z, up) { // 從 (x0,y0) 斜斜到 (x1,y1)
  const L = Math.hypot(x1 - x0, y1 - y0), ang = Math.atan2(y1 - y0, x1 - x0);
  const g = new T.Group(); g.position.set((x0 + x1) / 2, (y0 + y1) / 2, z); g.rotation.z = ang; scene.add(g);
  box(L, .5, 1.2, '#b8c0cc', 0, -.3, 0, g);
  const tx = canvasTex(stepTex(), [L / .5, 1]); tx.userData = { dir: up ? 1 : -1 }; escTex.push(tx);
  box(L, .04, .95, new T.MeshStandardMaterial({ roughness: .6, map: tx }), 0, -.03, 0, g, false);
  for (const sd of [-1, 1]) { box(L, .75, .08, '#dfe8f2', 0, .3, sd * .56, g); box(L + .3, .08, .12, '#2a2f38', 0, .7, sd * .56, g); }
  return g;
}
function buildEsc() {
  leftDoorMesh.visible = false; leftDoorObst.z0 = leftDoorObst.z1 = -99;
  floor(-12, -7.5, -4.2, 1.2, canvasTex(checkerCanvas(), [2.25, 2.7]));
  wall(-12.3, -12, -4.5, 1.5, .9, '#ffe8c9'); wall(-12.3, -7.5, -4.5, -4.2, .9, '#ffe8c9'); wall(-12.3, -7.5, 1.2, 1.5, .9, '#ffe8c9');
  escalator(-8.6, 0, -11.7, 2.5, -2.3, true); escalator(-8.6, 0, -11.7, 2.5, -.9, false);
  box(1.6, .3, 3.4, '#f2e2c8', -11.8, 2.7, -1.6, scene); box(.3, 2.6, .3, '#d8c8b0', -12.1, 1.3, -3.4, scene); box(.3, 2.6, .3, '#d8c8b0', -12.1, 1.3, .2, scene);
  labelSprite('上二樓', -8.9, 2.6, -2.3); labelSprite('下樓', -8.9, 2.6, -.9).scale.multiplyScalar(.7);
  addObst(-12, -8.7, -2.95, -.25);
  build2F();
}
function build2F() {
  const sky = new T.Mesh(new T.PlaneGeometry(90, 90), new T.MeshBasicMaterial({ color: '#bfe6ff' })); sky.rotation.x = -Math.PI / 2; sky.position.set(OX, -.012, 0); scene.add(sky);
  const cm = new T.MeshBasicMaterial({ color: '#ffffff', transparent: true, opacity: .9 });
  for (let i = 0; i < 18; i++) {
    const a = i * 2.4, r = 13 + (i * 7 % 11);
    const cl = new T.Group(); cl.position.set(OX + Math.cos(a) * r, -.008, Math.sin(a) * r * .9); scene.add(cl);
    for (let k = 0; k < 3; k++) { const m = new T.Mesh(new T.CircleGeometry(1 + (k % 2) * .6, 20), cm); m.rotation.x = -Math.PI / 2; m.position.set((k - 1) * 1.3, 0, (k % 2) * .3); cl.add(m); }
  }
  floor(OX - 7.5, OX + 7.5, -10.5, -3.5, canvasTex(checkerCanvas(), [7.5, 3.5]));
  floor(OX - 7.5, OX + 7.5, -3.5, 10.5, canvasTex(woodCanvas(), [4, 4]));
  box(15, 0.03, 0.12, '#3a8ad8', OX, 0.015, -3.55, scene, false);
  wall(OX - 7.8, OX + 7.8, -11, -10.5, 2.4, '#e4efff'); box(15.6, 0.3, 0.6, '#3a8ad8', OX, 2.5, -10.75, scene);
  poster('pizza', OX - 5); poster('donut', OX - 1.7); poster('coffee', OX + 1.7);
  wall(OX - 7.8, OX - 7.5, -10.5, 10.8, .9, '#e4efff'); wall(OX + 7.5, OX + 7.8, -10.5, 10.8, .9, '#e4efff'); wall(OX - 7.8, OX + 7.8, 10.5, 10.8, .9, '#e4efff');
  // 電扶梯口：上來的（後面）和下去的（前面）
  box(1.3, .02, 2.6, '#3a4048', OX - 6.85, .006, -1.6, scene, false);
  for (const [z, up] of [[-2.3, true], [-.9, false]]) { const tx = canvasTex(stepTex(), [2.6, 1]); tx.userData = { dir: up ? 1 : -1 }; escTex.push(tx); const m = new T.Mesh(new T.PlaneGeometry(1.3, .95), new T.MeshBasicMaterial({ map: tx })); m.rotation.x = -Math.PI / 2; m.position.set(OX - 6.85, .012, z); scene.add(m); }
  for (const z of [-2.95, -1.6, -.25]) { box(1.3, .8, .08, '#d6e8f5', OX - 6.85, .4, z, scene); box(1.4, .07, .12, '#2a2f38', OX - 6.85, .84, z, scene); }
  labelSprite('下樓', OX - 6.6, 2.2, -.9);
  addObst(OX - 7.5, OX - 6.2, -3.0, -1.55); addObst(OX - 7.5, OX - 6.2, -.3, -.2);
  makeTrash(OX - 6.6, -4.6);
  plant(OX + 6.9, 2.6); plant(OX - 6.9, 9.8);
}
function snapCam() { const pp = player.g.position; camLook.set(pp.x, 0, pp.z - .5); }
function startRide(dir) {
  const V = (x, y, z) => new T.Vector3(x, y, z), pos = player.g.position;
  if (dir === 'up') player.ride = { t: 0, dur: 1.3, a: V(-8.5, 0, -2.3), b: V(-11.6, 2.5, -2.3), then: () => { pos.set(OX - 7.4, -1.6, -2.3); snapCam(); player.ride = { t: 0, dur: .8, a: V(OX - 7.4, -1.6, -2.3), b: V(OX - 5.5, 0, -2.3) }; if (!S.saw2F) { S.saw2F = 1; toast('歡迎來到二樓！'); } } };
  else player.ride = { t: 0, dur: .8, a: V(OX - 6.3, 0, -.9), b: V(OX - 7.4, -1.6, -.9), then: () => { pos.set(-11.6, 2.5, -.9); snapCam(); player.ride = { t: 0, dur: 1.3, a: V(-11.6, 2.5, -.9), b: V(-8.2, 0, -.9) }; } };
}

function buildUnlock(u, instant) {
  if (u.kind === 'station') buildStation(u);
  else if (u.kind === 'counter') buildCounter(u);
  else if (u.kind === 'esc') buildEsc();
  else if (u.kind === 'table') buildTable(u);
  else if (u.kind === 'staff') buildStaff(u);
  else if (u.kind === 'upgrade') buildUpgrade(u);
  else if (u.kind === 'expand') doExpand();
  if (!instant) {
    sBuild(); if (u.kind === 'staff') toast(STAFF_DESC[u.role], 3200); else toast(u.label + ' 蓋好了！');
    floatText('完成!', new T.Vector3(u.x, 2.5, u.z), '#ff8a1a');
  }
}

// ---------------- 解鎖格子 ----------------
const pads = {};
function padCanvas(u, paid) {
  const c = u._c || (u._c = document.createElement('canvas')); c.width = c.height = 256; const g = c.getContext('2d');
  g.clearRect(0, 0, 256, 256);
  rr(g, 10, 10, 236, 236, 34); g.fillStyle = 'rgba(95,60,38,.88)'; g.fill();
  const frac = paid / u.cost;
  if (frac > 0) { g.save(); rr(g, 10, 10, 236, 236, 34); g.clip(); g.fillStyle = 'rgba(80,200,90,.9)'; g.fillRect(10, 246 - 236 * frac, 236, 236 * frac); g.restore(); }
  rr(g, 10, 10, 236, 236, 34); g.lineWidth = 14; g.strokeStyle = '#fff'; g.stroke();
  const ic = u.kind === 'station' ? u.food : u.kind === 'counter' ? 'register' : u.kind === 'table' ? 'table' : u.kind === 'staff' ? 'person' : u.kind === 'upgrade' ? 'up' : u.kind === 'esc' ? 'esc' : 'expand';
  icon(g, ic, 96, 92, 100);
  g.fillStyle = '#fff'; g.font = '900 30px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
  g.fillText(u.label, 128, 166);
  icon(g, 'bill', 80, 212, 48);
  g.font = '900 40px sans-serif'; g.textAlign = 'left'; g.fillText(String(Math.ceil(u.cost - paid)), 112, 212);
  // 小鎖
  g.save(); g.translate(186, 84); g.fillStyle = '#fff'; rr(g, -18, -6, 36, 30, 6); g.fill(); g.lineWidth = 7; g.strokeStyle = '#fff'; g.beginPath(); g.arc(0, -8, 11, Math.PI, 0); g.stroke(); g.fillStyle = 'rgba(95,60,38,1)'; g.beginPath(); g.arc(0, 8, 4, 0, 7); g.fill(); g.restore();
  return c;
}
function makePad(u) {
  const c = padCanvas(u, 0), tex = canvasTex(c);
  const m = new T.Mesh(new T.PlaneGeometry(2, 2), new T.MeshBasicMaterial({ map: tex, transparent: true, depthWrite: false }));
  m.rotation.order = 'YXZ'; m.rotation.set(-Math.PI / 2, CAM_YAW, 0); m.position.set(u.x, .04, u.z);
  scene.add(m);
  pads[u.id] = { u, m, tex, paid: 0, shown: 0, flyT: 0 };
}
function refreshPads() {
  for (const u of UNLOCKS) {
    if (has(u.id) || pads[u.id]) continue;
    if (u.need.every(has)) makePad(u);
  }
}
function finishPad(id) {
  const p = pads[id]; scene.remove(p.m); p.tex.dispose(); delete pads[id];
  S.bought.push(id); buildUnlock(p.u, false); refreshPads(); save();
}

// ---------------- 客人 ----------------
const CUST_LOOKS = [
  { outfit: 'hoodie', style: 'spiky', shirt: '#ff6b4a', pants: '#3a5a9a', skin: '#ffe0c2', hair: '#2a1a10', cap: '#3a7bd5' },
  { outfit: 'dress', dots: '#ffe08a', trim: '#ffe08a', style: 'long', shirt: '#9a6bff', pants: '#3a3a4a', skin: '#e8b48a', hair: '#e8c040', pony: true },
  { outfit: 'stripes', style: 'curly', shirt: '#4ac2b0', pants: '#5a3a2a', skin: '#c98a5a', hair: '#1a1010' },
  { outfit: 'dress', trim: '#e8413a', style: 'bob', shirt: '#ffb02a', pants: '#2a4a2a', skin: '#ffe0c2', hair: '#8a3a1a', buns: true },
  { outfit: 'jumper', dress: '#4a7ad8', dots: '#ffffff', style: 'long', shirt: '#ff8fb8', pants: '#4a4a6a', skin: '#f5c9a0', hair: '#5a3010' },
  { outfit: 'stripes', trim: '#1a3a7a', style: 'spiky', shirt: '#6b9aff', pants: '#2a2a2a', skin: '#8a5a3a', hair: '#1a1010' },
  { outfit: 'vest', vest: '#6a4a8a', style: 'curly', shirt: '#ffffff', pants: '#c04040', skin: '#ffe0c2', hair: '#c0c0c0', shoe: '#c04040' },
];
function bubbleTex(c, need, mood) {
  const g = c.getContext('2d'); g.clearRect(0, 0, c.width, c.height);
  const types = Object.keys(need).filter(k => need[k] > 0);
  if (!types.length) return;
  const w = 20 + types.length * 110 + 84;
  const x0 = (c.width - w) / 2;
  rr(g, x0, 6, w, 96, 30); g.fillStyle = '#fff'; g.fill(); g.lineWidth = 6; g.strokeStyle = '#4a2a14'; g.stroke();
  g.beginPath(); g.moveTo(c.width / 2 - 14, 100); g.lineTo(c.width / 2, 124); g.lineTo(c.width / 2 + 14, 100); g.fillStyle = '#fff'; g.fill(); g.stroke();
  g.fillStyle = '#fff'; g.fillRect(c.width / 2 - 12, 96, 24, 6);
  icon(g, 'face' + (mood == null ? 2 : mood), x0 + 50, 54, 64);
  types.forEach((t, i) => {
    const x = x0 + 104 + i * 110;
    icon(g, t, x + 32, 54, 64);
    g.font = '900 40px sans-serif'; g.textAlign = 'left'; g.textBaseline = 'middle'; g.lineWidth = 6; g.strokeStyle = '#fff'; g.strokeText(need[t], x + 66, 58); g.fillStyle = '#4a2a14'; g.fillText(need[t], x + 66, 58);
  });
}
function spawnCustomer(ctr) {
  const types = Object.keys(stations).filter(f => stations[f].floor === ctr.floor);
  if (!types.length) return;
  const f2 = ctr.floor === 2, flTables = tables.filter(t => t.floor === ctr.floor);
  const p = makePerson(CUST_LOOKS[(Math.random() * CUST_LOOKS.length) | 0]);
  const fromTerrace = !f2 && has('expand') && Math.random() < .4;
  const sx = fromTerrace ? 11.5 : 0;
  if (f2) p.g.position.set(OX - 7.4, -1.6, -2.3); else p.g.position.set(sx + rnd(-.5, .5), 0, 15);
  scene.add(p.g);
  const maxN = Math.min(5, 1 + Math.floor(flTables.length / 2));
  const n = 1 + Math.floor(Math.random() * maxN);
  const need = {};
  for (let i = 0; i < n; i++) { const t = types[(Math.random() * types.length) | 0]; need[t] = (need[t] || 0) + 1; }
  const bc = document.createElement('canvas'); bc.width = 512; bc.height = 128;
  bubbleTex(bc, need, 2);
  const bt = canvasTex(bc);
  const bubble = new T.Sprite(new T.SpriteMaterial({ map: bt, transparent: true, depthTest: false })); bubble.scale.set(3, .75, 1); bubble.position.y = 2.1; bubble.renderOrder = 5; bubble.visible = false; p.g.add(bubble);
  const c = { p, need, items: n, bubble, bc, bt, state: 'enter', path: [], speed: rnd(2.6, 3.2), seat: null, t: 0, carry: [], fromTerrace, wait: 0, mood: 2, patience: 22 + n * 6, ctr, f2 };
  c.path = f2 ? [new T.Vector3(OX - 5.5, 0, -2.3), new T.Vector3(OX - 3.2, 0, -1.4)] : fromTerrace ? [new T.Vector3(11.5, 0, 9.5), new T.Vector3(8.5, 0, -1.2), new T.Vector3(3, 0, -1.2)] : [new T.Vector3(0, 0, 9.5)];
  ctr.queue.push(c); customers.push(c);
  c.path.push(queueSpot(ctr.queue.length - 1, ctr));
}
function queueSpot(i, ctr) {
  // 從櫃台前往下排，第 6 個以後往右彎
  const ox = ctr ? ctr.ox : 0;
  if (i < 6) return new T.Vector3(ox, 0, -1.9 + i * 1.1);
  return new T.Vector3(ox + (i - 5) * 1.1, 0, -1.9 + 5 * 1.1);
}
function freeSeat(fl) {
  const opts = [];
  for (const t of tables) if (t.floor === (fl || 1)) for (const s of t.seats) if (!s.cust && !s.dirty) opts.push([t, s]);
  return opts.length ? opts[(Math.random() * opts.length) | 0] : null;
}
function moveAlong(ent, speed, dt) { // ent.p.g, ent.path
  const pos = ent.p.g.position;
  if (!ent.path.length) return false;
  const tgt = ent.path[0]; const dx = tgt.x - pos.x, dz = tgt.z - pos.z; const d = Math.hypot(dx, dz);
  const step = speed * dt;
  if (d <= step) { pos.x = tgt.x; pos.z = tgt.z; ent.path.shift(); }
  else { pos.x += dx / d * step; pos.z += dz / d * step; }
  faceTo(ent.p, dx, dz, dt);
  return true;
}

// 路線：跨過櫃台時繞旁邊
function route(from, to) {
  const pts = [];
  const kA = from.z < -3.5, kB = to.z < -3.5, rox = floorOf(to.x) === 2 ? OX : 0;
  if (kA !== kB) {
    const gx = rox + ((from.x + to.x) / 2 - rox > 0 ? 3.4 : -3.4);
    if (kA) { pts.push(new T.Vector3(gx, 0, -4.4), new T.Vector3(gx, 0, -1.8)); }
    else { pts.push(new T.Vector3(gx, 0, -1.8), new T.Vector3(gx, 0, -4.4)); }
  }
  const tA = from.x > 7.5 && from.x < 40, tB = to.x > 7.5 && to.x < 40;
  if (tA !== tB) pts.push(new T.Vector3(tA ? 8.5 : 6.4, 0, -1.2), new T.Vector3(tA ? 6.4 : 8.5, 0, -1.2));
  pts.push(new T.Vector3(to.x, 0, to.z));
  return pts;
}
function tableApproach(t, s) { return new T.Vector3(t.aisle, 0, s.z); }

// ---------------- 輸入 ----------------
const joy = { on: false, id: null, ox: 0, oy: 0, dx: 0, dy: 0 };
const keys = {};
const joyEl = $('joy'), joyKnob = joyEl.firstElementChild;
canvas.addEventListener('pointerdown', e => {
  if (joy.on) return; joy.on = true; joy.id = e.pointerId; joy.ox = e.clientX; joy.oy = e.clientY; joy.dx = joy.dy = 0;
  joyEl.style.display = 'block'; joyEl.style.left = e.clientX + 'px'; joyEl.style.top = e.clientY + 'px'; joyKnob.style.transform = '';
  try { canvas.setPointerCapture(e.pointerId); } catch (_) { }
  if (AC && AC.state === 'suspended') AC.resume();
});
canvas.addEventListener('pointermove', e => {
  if (!joy.on || e.pointerId !== joy.id) return;
  let dx = e.clientX - joy.ox, dy = e.clientY - joy.oy; const d = Math.hypot(dx, dy), R = 50;
  if (d > R) { dx = dx / d * R; dy = dy / d * R; }
  joy.dx = dx / R; joy.dy = dy / R; joyKnob.style.transform = `translate(${dx}px,${dy}px)`;
});
const joyEnd = e => { if (e.pointerId !== joy.id) return; joy.on = false; joy.dx = joy.dy = 0; joyEl.style.display = 'none'; };
canvas.addEventListener('pointerup', joyEnd); canvas.addEventListener('pointercancel', joyEnd);
addEventListener('keydown', e => { keys[e.key.toLowerCase()] = true; });
addEventListener('keyup', e => { keys[e.key.toLowerCase()] = false; });
// 畫面上的「往上」= 遠離攝影機
const scrUp = new T.Vector3(-camDir.x, 0, -camDir.z).normalize();
const scrRight = new T.Vector3(-scrUp.z, 0, scrUp.x);

// ---------------- 介面 ----------------
let toastTimer = 0;
function toast(t, ms) { const el = $('toast'); el.textContent = t; el.classList.add('on'); clearTimeout(toastTimer); toastTimer = setTimeout(() => el.classList.remove('on'), ms || 1600); }
let shownMoney = -1;
function updateMoney() { if (shownMoney !== S.money) { shownMoney = S.money; $('money').textContent = Math.floor(S.money); updateBackStack(); } }
let popOpen = false;
function upgCost(u) { const l = S.upg[u.id]; return l < u.costs.length ? u.costs[l] : null; }
function renderPop() {
  const rows = $('popRows'); rows.innerHTML = '';
  for (const u of UPGRADES) {
    if (u.need && !has(u.need)) continue;
    const cost = upgCost(u);
    const row = document.createElement('div'); row.className = 'row';
    row.appendChild(iconCanvas(u.icon === 'hands' ? 'hands' : u.icon, 88, 88));
    const d = document.createElement('div'); d.innerHTML = `<b>${u.name} <span>Lv.${S.upg[u.id] + 1}</span></b><span>${u.desc}</span>`; row.appendChild(d);
    const b = document.createElement('button');
    if (cost == null) { b.textContent = '滿級'; b.disabled = true; }
    else { b.appendChild(iconCanvas('bill', 44, 32)); b.appendChild(document.createTextNode(cost)); b.disabled = S.money < cost; }
    b.onclick = e => { e.stopPropagation(); const c = upgCost(u); if (c == null || S.money < c) return; S.money -= c; S.upg[u.id]++; sBuild(); toast(u.name + ' 升級！'); save(); renderPop(); };
    row.appendChild(b); rows.appendChild(row);
  }
}
$('pop').addEventListener('pointerdown', e => e.stopPropagation());
let popMoney = -1;

// ---------------- 遊戲迴圈 ----------------
let spawnT = 1, pickT = 0, dropT = 0, serveT = 0, trayT = 0, binT = 0;
const tmpV = new T.Vector3();
function nearXZ(a, x, z, r) { const dx = a.x - x, dz = a.z - z; return dx * dx + dz * dz < r * r; }

function collide(pos, r) {
  for (const o of OBST) {
    const cx = clamp(pos.x, o.x0, o.x1), cz = clamp(pos.z, o.z0, o.z1);
    const dx = pos.x - cx, dz = pos.z - cz, d2 = dx * dx + dz * dz;
    if (d2 < r * r) {
      if (d2 > 1e-8) { const d = Math.sqrt(d2); pos.x = cx + dx / d * r; pos.z = cz + dz / d * r; }
      else { // 在盒子裡面：往最近的邊推出去
        const l = pos.x - o.x0, rr_ = o.x1 - pos.x, t = pos.z - o.z0, b = o.z1 - pos.z, m = Math.min(l, rr_, t, b);
        if (m === l) pos.x = o.x0 - r; else if (m === rr_) pos.x = o.x1 + r; else if (m === t) pos.z = o.z0 - r; else pos.z = o.z1 + r;
      }
    }
  }
  if (pos.x > 40) { pos.x = clamp(pos.x, OX - 7.2, OX + 7.2); pos.z = clamp(pos.z, -10.2, 10.2); }
  else { pos.x = clamp(pos.x, has('esc') ? -12 : -7.2, has('expand') ? 15.2 : 7.2); pos.z = clamp(pos.z, -10.2, 16); }
}

function takeFromStation(st, who, cap) { // who: {p, carry}
  if (!st.items.length || who.carry.length >= cap) return false;
  if (who.trays && who.trays.length) return false;
  if (who.carry.length && who.carry[0].userData.type !== st.food && who === player) { /* 可以混拿 */ }
  const it = st.items.pop();
  const from = new T.Vector3(); it.getWorldPosition(from); scene.remove(it);
  const idx = who.carry.length; who.carry.push(it);
  const type = st.food;
  fly(it, from, () => worldOf(who.p.g, carryPos(idx, type)), .22, () => { who.p.g.add(it); it.position.copy(carryPos(who.carry.indexOf(it), type)); it.rotation.set(0, 0, 0); });
  sPop(); return true;
}
function restack(who) { who.carry.forEach((it, i) => { if (it.parent === who.p.g) it.position.copy(carryPos(i, it.userData.type)); }); }
function dropToShelf(who, ctr) {
  ctr = ctr || counter; const shelf = ctr.shelf;
  // 先放最上面的
  for (let i = who.carry.length - 1; i >= 0; i--) {
    const it = who.carry[i]; const t = it.userData.type;
    if (!shelf[t] || shelf[t].length >= SHELF_MAX) continue;
    who.carry.splice(i, 1);
    const from = new T.Vector3(); it.getWorldPosition(from); cancelFly(it); if (it.parent) it.parent.remove(it);
    const idx = shelf[t].length; shelf[t].push(it);
    const to = new T.Vector3(ctr.ox + SHELF_X[t] + (idx % 2 ? .18 : -.18), 1.08 + Math.floor(idx / 4) * ITEM_H[t], -3 + (idx % 4 < 2 ? -.2 : .2));
    fly(it, from, () => to, .22, () => { it.position.copy(to); scene.add(it); });
    restack(who); sPop(); return true;
  }
  return false;
}
function serveOne(ctr) {
  ctr = ctr || counter; const shelf = ctr.shelf;
  const c = ctr.queue[0];
  if (!c || c.state !== 'queue') return false;
  for (const t in c.need) {
    let it = null, from = new T.Vector3();
    if (c.need[t] > 0 && shelf[t].length) { it = shelf[t].pop(); it.getWorldPosition(from); cancelFly(it); scene.remove(it); }
    else if (c.need[t] > 0 && player.atRegister === ctr) {
      const k = player.carry.map(x => x.userData.type).lastIndexOf(t);
      if (k >= 0 && player.carry[k].parent === player.g) { it = player.carry.splice(k, 1)[0]; it.getWorldPosition(from); cancelFly(it); player.g.remove(it); restack(player); }
    }
    if (it) {
      c.need[t]--; const idx = c.carry.length; c.carry.push(it);
      fly(it, from, () => worldOf(c.p.g, carryPos(idx, t)), .25, () => { c.p.g.add(it); it.position.copy(carryPos(idx, t)); });
      const pay = priceOf(t);
      addToPile(ctr.pile, pay);
      bubbleTex(c.bc, c.need, c.mood); c.bt.needsUpdate = true;
      sPop();
      if (Object.values(c.need).every(v => v <= 0)) orderDone(c);
      return true;
    }
  }
  return false;
}
function orderDone(c) {
  const ctr = c.ctr;
  ctr.queue.shift(); c.bubble.visible = false; S.served++;
  ctr.queue.forEach((q, i) => { q.path = [queueSpot(i, ctr)]; if (q.state === 'queue') q.state = 'enter'; });
  const fs = freeSeat(ctr.floor);
  const pos = c.p.g.position;
  if (fs) {
    const [t, s] = fs; s.cust = c; c.seat = s; c.table = t; c.state = 'toSeat';
    const app = tableApproach(t, s);
    c.path = [];
    if (t.x > 7.5) c.path.push(new T.Vector3(3, 0, -1.2), new T.Vector3(6.4, 0, -1.2), new T.Vector3(8.5, 0, -1.2), new T.Vector3(11.5, 0, -1.2));
    c.path.push(app, new T.Vector3(s.x, 0, s.z));
  } else {
    c.state = 'leave';
    c.path = c.f2 ? [new T.Vector3(OX - 1.2, 0, -1.4), new T.Vector3(OX - 3.4, 0, -1.2), new T.Vector3(OX - 5.6, 0, -.9), new T.Vector3(OX - 7.4, 0, -.9)]
      : [new T.Vector3(pos.x + 1.2, 0, pos.z), new T.Vector3(1.2, 0, 9.5), new T.Vector3(1.2, 0, 16)];
    floatText('外帶', pos.clone().setY(2.4), '#ff8a1a');
    if (c.mood === 2) addToPile(ctr.pile, c.items);
  }
}

function updateCustomers(dt) {
  for (const ctr of counters) {
    const seatsTotal = tables.reduce((a, t) => a + (t.floor === ctr.floor ? t.seats.length : 0), 0);
    ctr.spawnT -= dt;
    if (ctr.spawnT <= 0) {
      const interval = Math.max(1.4, 5.5 - seatsTotal * .22);
      ctr.spawnT = interval * rnd(.8, 1.2);
      if (ctr.queue.length < 8) spawnCustomer(ctr);
    }
  }
  for (let i = customers.length - 1; i >= 0; i--) {
    const c = customers[i]; const pos = c.p.g.position;
    let moving = false;
    if (c.state === 'enter' || c.state === 'queue') {
      c.wait += dt;
      const m = c.wait < c.patience ? 2 : c.wait < c.patience * 2 ? 1 : 0;
      if (m !== c.mood) { c.mood = m; bubbleTex(c.bc, c.need, m); c.bt.needsUpdate = true; if (m === 0) S.sawSad = (S.sawSad || 0) + 1; }
    }
    if (c.state === 'enter') {
      moving = moveAlong(c, c.speed, dt);
      if (!c.path.length) { c.state = 'queue'; faceTo(c.p, 0, -1, 1); }
    } else if (c.state === 'queue') {
      faceTo(c.p, 0, -1, dt);
      { const sp = queueSpot(c.ctr.queue.indexOf(c), c.ctr), dx = sp.x - pos.x, dz = sp.z - pos.z, d = Math.hypot(dx, dz); if (d > .04) { const k = Math.min(d, 2.5 * dt) / d; pos.x += dx * k; pos.z += dz * k; } }
      c.bubble.visible = c.ctr.queue.indexOf(c) < 3;
    } else if (c.state === 'toSeat') {
      moving = moveAlong(c, c.speed, dt);
      if (!c.path.length) {
        c.state = 'eat'; c.t = rnd(4, 6.5);
        c.p.g.rotation.y = c.seat.face > 0 ? 0 : Math.PI;
        pos.y = 0;
        // 食物放到桌上
        c.carry.forEach((it, k) => { const w = new T.Vector3(); it.getWorldPosition(w); c.p.g.remove(it); scene.add(it); it.position.set(c.seat.plate.x - .4 + k * .2, .82, c.seat.plate.z); it.rotation.set(0, 0, 0); });
      }
    } else if (c.state === 'eat') {
      c.t -= dt;
      // 吃東西：食物慢慢變小
      if (c.carry.length && Math.random() < dt * 1.2) { const it = c.carry.pop(); scene.remove(it); }
      if (c.t <= 0) {
        c.carry.forEach(it => scene.remove(it)); const n = c.eaten || 0;
        const s = c.seat; s.cust = null; s.dirty = true;
        const tr = makeItem('tray'); tr.position.copy(s.plate); scene.add(tr); s.tray = tr;
        const tip = Math.max(1, Math.round(c.items * 1.5 * (1 + .2 * S.upg.price) * TIP_MUL[c.mood]));
        addToPile(c.table.pile, tip);
        floatText('+' + tip, pos.clone().setY(2.2), MOOD_COL[c.mood]);
        c.state = 'leave';
        if (c.f2) c.path = [tableApproach(c.table, s), new T.Vector3(c.table.aisle, 0, -1.0), new T.Vector3(OX - 5.6, 0, -.9), new T.Vector3(OX - 7.4, 0, -.9)];
        else {
          const ex = c.table.x > 7.5 ? 11.5 : (c.table.x < 0 ? -1.2 : 1.2);
          c.path = [tableApproach(c.table, s), new T.Vector3(ex, 0, 9.5), new T.Vector3(ex, 0, 16)];
          if (c.table.x > 7.5) c.path[1].x = 11.5;
        }
      }
    } else if (c.state === 'leave') {
      moving = moveAlong(c, c.speed, dt);
      if (!c.path.length) { scene.remove(c.p.g); c.bt.dispose(); customers.splice(i, 1); continue; }
    }
    animPerson(c.p, moving, dt, c.carry.length > 0 && c.state !== 'eat', c.state === 'eat');
    if (c.state === 'eat') c.p.g.position.y = .2;
    if (c.f2 && pos.x < OX - 6.2) pos.y = -(OX - 6.2 - pos.x) * 1.4; // 搭電扶梯上來／下去
  }
}

function updateStations(dt) {
  for (const f in stations) {
    const st = stations[f];
    if (st.items.length >= st.max) { st.timer = 0; continue; }
    st.timer += dt;
    if (st.timer >= cookTime(f)) {
      st.timer = 0; const it = makeItem(f); const to = stationSlot(st, st.items.length);
      it.position.copy(to); it.scale.setScalar(.01); scene.add(it); st.items.push(it); it.userData.grow = 0;
    }
    for (const it of st.items) if (it.userData.grow != null && it.userData.grow < 1) { it.userData.grow = Math.min(1, it.userData.grow + dt * 5); it.scale.setScalar(it.userData.grow); }
  }
}

function collectPiles(pos, r) {
  for (const p of piles) {
    if (p.amount <= 0) continue;
    if (p.tx != null ? (Math.abs(pos.x - p.tx) > 2.5 || Math.abs(pos.z - p.tz) > 2.0) : !nearXZ(pos, p.x, p.z, r)) continue;
    const amt = p.amount; p.amount = 0;
    const n = Math.min(6, p.meshes.length);
    for (let k = 0; k < n; k++) {
      const m = p.meshes.pop(); const from = m.position.clone(); scene.remove(m);
      fly(m, from, () => worldOf(player.g, new T.Vector3(0, 1, -.44)), .25, () => { scene.remove(m); sCoin(); }, 1, k * .04);
    }
    refreshPile(p);
    S.money += amt; S.collected++;
    floatText('+' + amt, new T.Vector3(p.x, 2.2, p.z));
    sCoin();
  }
}

function updatePlayer(dt) {
  let mx = joy.dx, my = joy.dy;
  if (keys['w'] || keys['arrowup']) my = -1; if (keys['s'] || keys['arrowdown']) my = 1;
  if (keys['a'] || keys['arrowleft']) mx = -1; if (keys['d'] || keys['arrowright']) mx = 1;
  const mag = Math.min(1, Math.hypot(mx, my));
  const pos = player.g.position;
  let moving = false;
  if (player.ride) { // 搭電扶梯中
    const r = player.ride; r.t += dt; const k = Math.min(1, r.t / r.dur);
    animPerson(player, false, dt, player.carry.length > 0 || player.trays.length > 0, false);
    pos.lerpVectors(r.a, r.b, k); faceTo(player, r.b.x - r.a.x, r.b.z - r.a.z, 1);
    if (k >= 1) { player.ride = null; pos.y = 0; if (r.then) r.then(); }
    player.atRegister = null; return;
  }
  if (mag > .12) {
    const wx = scrRight.x * mx - scrUp.x * my, wz = scrRight.z * mx - scrUp.z * my; const wl = Math.hypot(wx, wz);
    const sp = walkSpeed() * Math.min(1, mag * 1.3);
    pos.x += wx / wl * sp * dt; pos.z += wz / wl * sp * dt;
    faceTo(player, wx, wz, dt); moving = true;
    if (!S.moved) { S.moved = true; }
  }
  collide(pos, .35);
  animPerson(player, moving, dt, player.carry.length > 0 || player.trays.length > 0, false);
  if (has('esc')) {
    if (pos.x < -8.2 && pos.x > -9.2 && Math.abs(pos.z + 2.3) < .6) { startRide('up'); return; }
    if (pos.x > 40 && pos.x < OX - 6.2 && Math.abs(pos.z + .9) < .6) { startRide('down'); return; }
  }

  // 拿食物
  pickT -= dt;
  if (pickT <= 0) {
    for (const f in stations) { const st = stations[f]; if (nearXZ(pos, st.pick.x, st.pick.z, 1.5) && takeFromStation(st, player, carryCap())) { pickT = .1; break; } }
  }
  // 櫃台
  const atCounter = counters.find(c => pos.z < -3.5 && pos.z > -5.4 && Math.abs(pos.x - c.ox) < 2.8) || null;
  dropT -= dt;
  if (atCounter && dropT <= 0 && player.carry.length) { if (dropToShelf(player, atCounter)) dropT = .08; }
  // 收銀
  player.atRegister = atCounter;
  // 收盤子
  trayT -= dt;
  if (trayT <= 0 && !player.carry.length && player.trays.length < carryCap()) {
    for (const t of tables) {
      if (Math.abs(pos.x - t.x) > 2.5 || Math.abs(pos.z - t.z) > 2.0) continue;
      const s = t.seats.find(s => s.dirty);
      if (s) { takeTray(s, player); trayT = .12; break; }
    }
  }
  binT -= dt;
  const trash = trashOf(floorOf(pos.x));
  if (binT <= 0 && nearXZ(pos, trash.position.x, trash.position.z, 1.4)) {
    if (player.trays.length) { binTray(player); binT = .1; }
    else if (player.carry.length) { const it = player.carry.pop(); const from = new T.Vector3(); it.getWorldPosition(from); cancelFly(it); player.g.remove(it); fly(it, from, () => new T.Vector3(trash.position.x, 1.1, trash.position.z), .22, () => scene.remove(it), 1.2); sPop(); binT = .1; }
  }
  // 撿錢
  collectPiles(pos, 1.5);
  // 付錢蓋東西
  for (const id in pads) {
    const pd = pads[id];
    if (!nearXZ(pos, pd.u.x, pd.u.z, 1.05)) continue;
    if (S.money < .05) { S.money = 0; continue; }
    const rate = Math.max(pd.u.cost / 1.4, 12);
    let amt = Math.min(S.money, pd.u.cost - pd.paid, rate * dt);
    pd.paid += amt; S.money -= amt;
    if (pd.u.cost - pd.paid < .05) { S.money = Math.max(0, Math.round(S.money)); finishPad(id); break; }
    pd.flyT -= dt;
    if (pd.flyT <= 0) {
      pd.flyT = .07; const b = makeItem('bill');
      fly(b, worldOf(player.g, new T.Vector3(0, .9 + Math.random() * .5, -.44)), () => new T.Vector3(pd.u.x, .1, pd.u.z), .2, () => scene.remove(b), 1.5); sCoin();
    }
    if (Math.abs(pd.paid - pd.shown) >= 1) { pd.shown = pd.paid; padCanvas(pd.u, pd.paid); pd.tex.needsUpdate = true; }
  }
  // 升級台
  const atUpg = upgStand && nearXZ(pos, upgStand.x, upgStand.z, .9);
  if (atUpg && !popOpen) { popOpen = true; $('pop').style.display = 'block'; renderPop(); popMoney = S.money; }
  else if (!atUpg && popOpen) { popOpen = false; $('pop').style.display = 'none'; }
  if (popOpen && Math.floor(popMoney) !== Math.floor(S.money)) { popMoney = S.money; renderPop(); }
}
function trayPos(i) { return new T.Vector3(0, .66 + i * .08, .5); }
function takeTray(s, who) {
  const tr = s.tray; s.tray = null; s.dirty = false;
  const from = tr.position.clone(); scene.remove(tr);
  const idx = who.trays.length; who.trays.push(tr);
  fly(tr, from, () => worldOf(who.p.g, trayPos(idx)), .22, () => { who.p.g.add(tr); tr.position.copy(trayPos(who.trays.indexOf(tr))); tr.rotation.set(0, 0, 0); });
  sPop();
}
function binTray(who) {
  const tr = who.trays.pop(); const from = new T.Vector3(); tr.getWorldPosition(from); cancelFly(tr); if (tr.parent) tr.parent.remove(tr);
  const trash = trashOf(floorOf(from.x));
  fly(tr, from, () => new T.Vector3(trash.position.x, 1.1, trash.position.z), .22, () => scene.remove(tr), 1.2);
  if (who === player) S.trashed++;
  sPop();
}
player.p = player.g; // 讓 takeFromStation 用同一種寫法
const playerWho = player; playerWho.p = player;

// ---------------- 員工 AI ----------------
function updateStaff(dt) {
  for (const s of staff) {
    const pos = s.p.g.position; let moving = false;
    const go = target => { s.path = route(pos, target); };
    if (s.role === 'cashier') {
      if (s.state === 'idle') { const ctr = ctrOf(s.floor); if (ctr) { go(new T.Vector3(ctr.ox + 1.35, 0, -4.3)); s.state = 'walk'; } }
      if (s.state === 'walk') { moving = moveAlong(s, staffSpeed(), dt); if (!s.path.length) s.state = 'work'; }
      if (s.state === 'work') {
        faceTo(s.p, 0, 1, dt);
        const ctr = ctrOf(s.floor); if (ctr && !nearXZ(pos, ctr.ox + 1.35, -4.3, .35)) s.state = 'idle'; // 不在收銀機後面就走回去
      }
    } else if (s.role === 'runner') {
      if (s.state === 'idle') {
        s.wait -= dt;
        if (s.wait <= 0) {
          // 先補客人在等、檯面最缺的餐；拿的量不超過檯面放得下的（算進別的送餐員手上的）
          let best = null, bs = 0, broom = 0;
          const ctr = ctrOf(s.floor);
          if (ctr) for (const f in stations) {
            const st = stations[f]; if (st.floor !== s.floor || !st.items.length) continue;
            const inHands = staff.reduce((a, r) => a + (r !== s && r.role === 'runner' && r.floor === s.floor ? r.carry.filter(it => it.userData.type === f).length + (r.state === 'toStation' && r.target === st ? (r.limit || 0) : 0) : 0), 0);
            const have = ctr.shelf[f].length + inHands, room = SHELF_MAX - have;
            if (room <= 0) continue;
            let want = 0; ctr.queue.forEach(q => { want += q.need[f] || 0; });
            const front = ctr.queue[0] && ctr.queue[0].need[f] > 0 && !ctr.shelf[f].length;
            const sc = (front ? 300 : 0) + (want > have ? 100 + want - have : 0) + Math.min(st.items.length, room) + (SHELF_MAX - have) * .1;
            if (sc > bs) { bs = sc; best = st; broom = room; }
          }
          if (best) { s.target = best; s.limit = Math.min(staffCap(), broom); go(new T.Vector3(best.pick.x + (staff.indexOf(s) % 2 ? .5 : -.5), 0, best.pick.z)); s.state = 'toStation'; }
          else s.wait = .5;
        }
      } else if (s.state === 'toStation') {
        moving = moveAlong(s, staffSpeed(), dt);
        if (!s.path.length) { s.state = 'pick'; s.wait = 1.0; }
      } else if (s.state === 'pick') {
        s.wait -= dt; s.pickT = (s.pickT || 0) - dt;
        if (s.pickT <= 0) { if (takeFromStation(s.target, s, s.limit || staffCap())) s.pickT = .18; }
        if (s.carry.length >= (s.limit || staffCap()) || (s.wait <= 0 && s.carry.length) || (s.wait <= -1)) {
          if (s.carry.length) { go(new T.Vector3(ctrOf(s.floor).ox + (staff.filter(r => r.role === 'runner' && r.floor === s.floor).indexOf(s) % 2 ? -.9 : -1.8), 0, -4.3)); s.state = 'toCounter'; } else s.state = 'idle';
        }
      } else if (s.state === 'toCounter') {
        moving = moveAlong(s, staffSpeed(), dt);
        if (!s.path.length) s.state = 'drop';
      } else if (s.state === 'drop') {
        faceTo(s.p, 0, 1, dt);
        s.dropT = (s.dropT || 0) - dt;
        if (s.dropT <= 0) { s.dropT = .12; if (dropToShelf(s, ctrOf(s.floor))) s.stuckT = 0; else if (s.carry.length) s.stuckT = (s.stuckT || 0) + .12; }
        if (!s.carry.length) { s.state = 'idle'; s.wait = .2; s.stuckT = 0; }
        else if (s.stuckT > 1.5) { const tb = trashOf(s.floor).position; go(new T.Vector3(tb.x, 0, tb.z + 1)); s.state = 'toTrash'; s.stuckT = 0; } // 檯面滿了放不下：丟掉再去忙別的
      } else if (s.state === 'toTrash') {
        moving = moveAlong(s, staffSpeed(), dt);
        if (!s.path.length) s.state = 'toss';
      } else if (s.state === 'toss') {
        s.dropT = (s.dropT || 0) - dt;
        if (s.dropT <= 0 && s.carry.length) { s.dropT = .1; const it = s.carry.pop(); const from = new T.Vector3(); it.getWorldPosition(from); cancelFly(it); if (it.parent) it.parent.remove(it); const tb = trashOf(s.floor).position; fly(it, from, () => new T.Vector3(tb.x, 1.1, tb.z), .22, () => scene.remove(it), 1.2); sPop(); }
        if (!s.carry.length) { s.state = 'idle'; s.wait = .2; }
      }
    } else if (s.role === 'cleaner') {
      if (s.state === 'idle') {
        s.wait -= dt;
        if (s.wait <= 0) {
          let best = null, bd = 1e9;
          for (const t of tables) if (t.floor === s.floor) for (const st of t.seats) if (st.dirty && !st.claim) { const d = Math.hypot(t.x - pos.x, t.z - pos.z); if (d < bd) { bd = d; best = [t, st]; } }
          if (best && s.trays.length < staffCap()) { const [t, st] = best; st.claim = s; s.target = best; go(tableApproach(t, st)); s.state = 'toTable'; }
          else if (s.trays.length) { const tb = trashOf(s.floor).position; go(new T.Vector3(tb.x, 0, tb.z + 1)); s.state = 'toBin'; }
          else { s.wait = .5; if (!nearXZ(pos, s.home.x, s.home.z, .3) && !s.path.length) { go(s.home); s.state = 'home'; } }
        }
      } else if (s.state === 'home') { moving = moveAlong(s, staffSpeed(), dt); if (!s.path.length) s.state = 'idle'; else { s.wait -= dt; if (s.wait <= -.5) { s.state = 'idle'; s.wait = 0; } } }
      else if (s.state === 'toTable') {
        moving = moveAlong(s, staffSpeed(), dt);
        if (!s.path.length) {
          const [t, st] = s.target; st.claim = null;
          if (st.dirty && st.tray) takeTray(st, s);
          s.state = 'idle'; s.wait = .15;
        }
      } else if (s.state === 'toBin') {
        moving = moveAlong(s, staffSpeed(), dt);
        if (!s.path.length) s.state = 'bin';
      } else if (s.state === 'bin') {
        s.binT = (s.binT || 0) - dt;
        if (s.binT <= 0 && s.trays.length) { binTray(s); s.binT = .12; }
        if (!s.trays.length) { s.state = 'idle'; s.wait = .2; }
      }
    }
    if (s.role === 'cleaner' && s.state === 'home' && s.wait > 0) s.wait = 0;
    animPerson(s.p, moving, dt, s.carry.length > 0 || s.trays.length > 0, false);
    // 在做事：收銀員按收銀機、揮手
    if (s.act > 0) { s.act -= dt; const k = s.act * 26; s.p.arms[1].rotation.x = -2.5 + Math.sin(k) * .5; s.p.arms[0].rotation.x = -1.1 + Math.cos(k) * .35; s.p.g.position.y = Math.abs(Math.sin(k * .5)) * .06; }
    // 沒事做的時候頭上顯示在等什麼
    let badge = null;
    if (s.role === 'cashier' && s.state === 'work') {
      const ctr = ctrOf(s.floor), q = ctr && ctr.queue[0];
      if (!q || q.state !== 'queue') badge = 'clock';
      else { const miss = Object.keys(q.need).find(k => q.need[k] > 0 && !ctr.shelf[k].length); if (miss) badge = 'need:' + miss; }
    } else if (s.role === 'runner' && s.state === 'idle') {
      const ctr = ctrOf(s.floor), fs = Object.keys(stations).filter(f => stations[f].floor === s.floor);
      badge = ctr && fs.length && fs.every(f => ctr.shelf[f].length >= SHELF_MAX - 2) ? 'full' : 'clock';
    } else if (s.role === 'cleaner' && (s.state === 'idle' || s.state === 'home') && !s.trays.length && !tables.some(t => t.floor === s.floor && t.seats.some(x => x.dirty))) badge = 'sparkle';
    s.badgeT = badge ? (s.badgeT || 0) + dt : 0;
    setBadge(s, s.badgeT > .6 ? badge : null);
  }
}

// ---------------- 人跟人不要疊在一起 ----------------
const PERSON_R = .38;
function separate() {
  const ents = player.ride ? [] : [{ pos: player.g.position, w: .15 }];
  for (const c of customers) if (c.state !== 'eat' && !(c.state === 'toSeat' && !c.path.length)) ents.push({ pos: c.p.g.position, w: c.state === 'queue' ? .6 : 1, c });
  for (const s of staff) ents.push({ pos: s.p.g.position, w: s.state === 'work' ? 0 : .8, s }); // 收銀員站定工作時推不動
  const min = PERSON_R * 2;
  for (let i = 0; i < ents.length; i++) for (let j = i + 1; j < ents.length; j++) {
    const a = ents[i], b = ents[j];
    let dx = b.pos.x - a.pos.x, dz = b.pos.z - a.pos.z; const d2 = dx * dx + dz * dz;
    if (d2 >= min * min) continue;
    let d = Math.sqrt(d2); if (d < 1e-4) { dx = Math.random() - .5; dz = Math.random() - .5; d = Math.hypot(dx, dz); }
    const push = (min - d) * .5, tw = a.w + b.w; if (tw <= 0) continue;
    const ax = dx / d * push * 2 * a.w / tw, az = dz / d * push * 2 * a.w / tw, bx = dx / d * push * 2 * b.w / tw, bz = dz / d * push * 2 * b.w / tw;
    a.pos.x -= ax; a.pos.z -= az; b.pos.x += bx; b.pos.z += bz;
  }
  // 走路中的人照原本規劃的路線走（不會卡牆）；站著的人才推出桌子機器
  for (const e of ents) { const who = e.c || e.s; if (who && !who.path.length) collideNpc(e.pos); }
  if (!player.ride) collide(player.g.position, .35);
}
function collideNpc(pos) { // 只把被推進桌子、機器裡的人推出來，不夾住範圍
  for (const o of OBST) {
    const cx = clamp(pos.x, o.x0, o.x1), cz = clamp(pos.z, o.z0, o.z1);
    const dx = pos.x - cx, dz = pos.z - cz, d2 = dx * dx + dz * dz, r = .3;
    if (d2 < r * r && d2 > 1e-8) { const d = Math.sqrt(d2); pos.x = cx + dx / d * r; pos.z = cz + dz / d * r; }
  }
}

// ---------------- 提示與導引箭頭 ----------------
const guide = new T.Group(); scene.add(guide);
{
  const mat = new T.MeshStandardMaterial({ color: '#4fd6ff', emissive: '#1a6a90', roughness: .5 });
  const cone = new T.Mesh(new T.ConeGeometry(.42, .55, 16), mat); cone.rotation.x = Math.PI; cone.position.y = 0; guide.add(cone);
  const stem = new T.Mesh(new T.CylinderGeometry(.18, .18, .5, 12), mat); stem.position.y = .5; guide.add(stem);
}
const footArrow = new T.Mesh(new T.ShapeGeometry((() => { const s = new T.Shape(); s.moveTo(0, .55); s.lineTo(.35, .05); s.lineTo(.13, .05); s.lineTo(.13, -.3); s.lineTo(-.13, -.3); s.lineTo(-.13, .05); s.lineTo(-.35, .05); s.closePath(); return s; })()),
  new T.MeshBasicMaterial({ color: '#4fd6ff', transparent: true, opacity: .85, depthWrite: false }));
footArrow.rotation.order = 'YXZ'; scene.add(footArrow);
let guideTarget = null, gt = 0;
function updateGuide(dt) {
  gt += dt;
  let tgt = null;
  const pfl = floorOf(player.g.position.x); let otherFloor = 0;
  if (player.trays.length && (S.trashed < 3)) tgt = trashOf(pfl).position;
  else if (counter && S.served < 2 && player.carry.length) tgt = new T.Vector3(0, 0, -4.4);
  else if (counter && S.served < 2 && !player.carry.length && stations.burger && !shelf.burger.length) tgt = stations.burger.pick;
  else {
    for (const u of UNLOCKS) if (pads[u.id]) { tgt = new T.Vector3(u.x, 0, u.z); break; }
    if (tgt && floorOf(tgt.x) !== pfl) { otherFloor = floorOf(tgt.x); tgt = pfl === 1 ? new T.Vector3(-8.7, 0, -2.3) : new T.Vector3(OX - 6.6, 0, -.9); }
  }
  guideTarget = tgt;
  guide.visible = !!tgt;
  if (tgt) { guide.position.set(tgt.x, 1.6 + Math.sin(gt * 5) * .2, tgt.z); guide.rotation.y += dt * 2; }
  const pos = player.g.position;
  if (tgt && Math.hypot(tgt.x - pos.x, tgt.z - pos.z) > 3) {
    footArrow.visible = true; const a = Math.atan2(tgt.x - pos.x, tgt.z - pos.z);
    footArrow.rotation.set(-Math.PI / 2, a + Math.PI, 0);
    footArrow.position.set(pos.x + Math.sin(a) * 1.1, .05, pos.z + Math.cos(a) * 1.1);
  } else footArrow.visible = false;
  // 提示文字
  let h = '';
  if (!S.moved) h = '拖曳畫面走路';
  else if (!has('grill')) h = '站上格子付錢，蓋一台漢堡烤爐';
  else if (!has('counter')) h = '再蓋一個櫃台，客人就會上門';
  else if (S.served < 3) {
    if (player.carry.length) h = '把漢堡拿到櫃台後面放好';
    else if (shelf.burger.length && player.atRegister) h = '站在這裡，客人就會來買';
    else if (shelf.burger.length) h = '站到櫃台後面賣給客人';
    else h = '走到烤爐前面拿漢堡';
  }
  else if ((S.sawSad || 0) > 0 && (S.sawSad || 0) < 4 && counter.queue.some(q => q.mood === 0)) h = '客人等太久了，小費會變少！快一點出餐';
  else if (counter.pile.amount > 0 && S.collected < 3) h = '走到櫃台旁邊把錢撿起來';
  else if (tables.some(t => t.seats.some(s => s.dirty)) && S.trashed < 3) h = player.trays.length ? '把髒盤子丟進垃圾桶' : '客人吃完了，去收髒盤子';
  else if (otherFloor) h = otherFloor === 2 ? '搭電扶梯上二樓吧！' : '搭電扶梯回一樓';
  else if (player.carry.length >= carryCap() && player.atRegister === counter && counter.queue[0] && !player.carry.some(it => counter.queue[0].need[it.userData.type] > 0) && !Object.keys(counter.queue[0].need).some(k => counter.queue[0].need[k] > 0 && shelf[k].length)) h = '客人要別的東西！多的可以丟垃圾桶';
  const el = $('hint'); if (el.textContent !== h) el.textContent = h; el.style.opacity = h ? 1 : 0;
}

// ---------------- 啟動 ----------------
for (const id of S.bought) { const u = UNLOCKS.find(x => x.id === id); if (u) buildUnlock(u, true); }
refreshPads();
updateMoney();

function resize() {
  const w = innerWidth, h = innerHeight; renderer.setSize(w, h, false);
  camera.aspect = w / h; camera.fov = w < h ? 44 : 34; camDist = w < h ? 18 : 17; camera.updateProjectionMatrix();
}
addEventListener('resize', resize); resize();

const camPos = new T.Vector3(), camLook = new T.Vector3().copy(player.g.position);
let last = performance.now();
function frame(now) {
  requestAnimationFrame(frame);
  let dt = Math.min(.05, (now - last) / 1000); last = now;
  step(dt);
  renderer.render(scene, camera);
}
function step(dt) {
  updatePlayer(dt);
  updateStations(dt);
  updateCustomers(dt);
  updateStaff(dt);
  separate();
  // 收銀
  for (const ctr of counters) {
    ctr.serveT = (ctr.serveT || 0) - dt;
    const manned = player.atRegister === ctr || staff.some(s => s.role === 'cashier' && s.state === 'work' && s.floor === ctr.floor);
    if (manned && ctr.serveT <= 0 && serveOne(ctr)) {
      ctr.serveT = player.atRegister === ctr ? .18 : .3;
      if (player.atRegister !== ctr) { const cs = staff.find(s => s.role === 'cashier' && s.floor === ctr.floor && s.state === 'work'); if (cs) { cs.act = .45; beep(1500, .05, 'sine', .03); } }
    }
  }
  for (const tx of escTex) tx.offset.x -= dt * .9 * tx.userData.dir;
  // 飛行物
  for (let i = flyers.length - 1; i >= 0; i--) {
    const f = flyers[i]; f.t += dt / f.dur; const k = clamp(f.t, 0, 1);
    const to = f.toFn(); f.obj.position.lerpVectors(f.from, to, k); f.obj.position.y += Math.sin(k * Math.PI) * f.arc;
    if (k >= 1) { flyers.splice(i, 1); f.obj.userData.fl = null; scene.remove(f.obj); if (f.done) f.done(); }
  }
  for (let i = floats.length - 1; i >= 0; i--) {
    const f = floats[i]; f.t += dt; f.sp.position.y += dt * 1.2; f.sp.material.opacity = 1 - Math.max(0, f.t - .6) / .4;
    if (f.t > 1) { scene.remove(f.sp); f.sp.material.map.dispose(); f.sp.material.dispose(); floats.splice(i, 1); }
  }
  updateGuide(dt);
  updateMoney();
  // 攝影機
  const pp = player.g.position;
  camLook.lerp(tmpV.set(pp.x, 0, pp.z - .5), Math.min(1, dt * 6));
  camPos.copy(camLook).addScaledVector(camDir, camDist);
  camera.position.copy(camPos); camera.lookAt(camLook);
  sun.position.set(camLook.x - 6, 14, camLook.z + 8); sun.target.position.copy(camLook);
}
window.__setHair = m => { HAIR_MODE = m; };
window.__game = { piles, trash, trashes, counters, OX, floorOf, route, UPGRADES, upgCost, get upgStand() { return upgStand; }, S, step, player, stations, shelf, counter: () => counter, customers, tables, staff, pads, finishPad, UNLOCKS };
requestAnimationFrame(frame);
