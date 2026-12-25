// 多人對戰。所有連線資料都放在 room 的 presence（絕對狀態，掉封包也不會錯）：
//   每人只寫自己的狀態。開槍的人累計「對某人造成的總傷害」，被打的人自己扣血、宣告陣亡。
{
const { $, V, rnd, clamp, store, scene, room, cam, look, beam, burst, sfx, buzz, tone, say, hud, drawGuns, show, reset, home, prepare, backdrop, along, recenter, GUNS } = game.kit, S = game.S, T = THREE;
const COLORS = [0xff4a2f, 0x22b8a7, 0xffd130, 0x8a2ad0, 0xff5fa2, 0x9adf2f, 0xff8a1f, 0x3f8cff], css = c => '#' + c.toString(16).padStart(6, '0');
const GOAL = 8, TIME = 180, R = 6, MAX = 8, SPEED = 2.5, DMG = [7, 7, 70];
const WALLS = [{ x: 0, z: 0, r: .65 }, ...[.6, 2.2, 3.7, 5.3].map(a => ({ x: Math.cos(a) * 3.1, z: Math.sin(a) * 3.1, r: .5 }))];
// 面對面：真的走動、真的掩體，目標是對方手機的閃光燈。房號小於 5000 是面對面，其餘是虛擬場地。
const isFace = c => +c < 5000, AIM = .06, OUT = 6;
let face = false, lamp = null, eye = null, found = new Map();
const beats = new Map(), ownBeat = BEACON.timeline(), still = new T.Quaternion(), q0 = new T.Quaternion();
const HITBOX = [[0, .24, 1], [-.42, .3], [-.8, .28], [-1.15, .22]]; // 高度、半徑、是否頭部

const arena = new T.Group(); arena.visible = false; scene.add(arena);
{
  const mat = MODELS.toon();
  WALLS.forEach((w, i) => { const g = MODELS.mesh(MODELS.merge([[MODELS.tube(w.r, w.r, 2, 22), i ? 0xffd130 : 0xff8a1f], [MODELS.tube(w.r * 1.12, w.r * 1.12, .2, 22), 0x8a2ad0, [0, .95, 0]], [MODELS.tube(w.r * 1.12, w.r * 1.12, .2, 22), 0x8a2ad0, [0, -.95, 0]], [MODELS.tube(w.r * 1.03, w.r * 1.03, .26, 22), 0xfffaf0]]), mat, .03); g.position.set(w.x, -.38, w.z); arena.add(g); });
  const parts = []; for (let i = 0; i < 40; i++) { const a = i / 40 * Math.PI * 2; parts.push([MODELS.box(.55, .06, .14), i % 2 ? 0xfffaf0 : 0xff4a2f, [Math.cos(a) * R, -1.36, Math.sin(a) * R], [0, -a + Math.PI / 2, 0]]); }
  arena.add(MODELS.mesh(MODELS.merge(parts), mat, .02));
}

const me = { x: 0, z: 0, vx: 0, vz: 0 }, rivals = new Map(), stick = { x: 0, y: 0, id: null };
let ns = null, nsFailed = false, net = null, myId = '', code = '', st, seen, fin = 0, phase = 'lobby', left = 0, cd = 0, down = 0, safe = 0, calmT = 0, sendT = 0, offT = 0, result = false, keys = {};
const fresh = m => ({ m, k: 0, d: 0, by: '', s: 0, dealt: {} });
st = fresh(0); seen = {};
Promise.resolve(window.siteRoom || window.claude?.use?.('room')).then(r => { ns = r; nsFailed = !r; }, () => { nsFailed = true; });
const num = (v, lo, hi, d = 0) => Number.isFinite(v) ? clamp(v, lo, hi) : d;
const facing = () => Math.atan2(me.x, me.z); // 面向場中央
const name = () => ($('nick').value.trim() || '玩家').slice(0, 8);

/* ---------- 連線 ---------- */
// 把別人的 presence 轉成安全的數值；格式不對的欄位用預設值
function read(p) {
  const d = p.presence || {}, pos = Array.isArray(d.p) ? d.p : [];
  return { id: p.peer, name: String(d.n || '玩家').slice(0, 8), c: num(d.c, 0, 7) | 0, m: num(d.m, 0, 1e6) | 0, ph: d.ph === 'play' || d.ph === 'end' ? d.ph : 'lobby', x: num(pos[0], -R, R), z: num(pos[1], -R, R), a: num(d.a, -99, 99), e: num(d.e, -1.6, 1.6), hp: num(d.hp, 0, 100), k: num(d.k, 0, 999) | 0, d: num(d.d, 0, 9999) | 0, by: String(d.by || ''), s: num(d.s, 0, 1e7) | 0, g: num(d.g, 0, 2) | 0, safe: !!d.i, t: num(d.t, 0, TIME), dm: Array.isArray(d.dm) ? d.dm : [], f: d.f };
}
const others = () => net ? net.peers().filter(p => p.peer !== myId && p.presence && p.presence.n !== undefined).map(read) : [];
let color = 0;
const site = !!window.siteRoom, newCode = real => String(Math.floor(real ? rnd(1000, 5000) : rnd(5000, 10000)));
function send() {
  if (!net) return; fwd.set(0, 0, -1).applyQuaternion(cam.quaternion); const f = v => Math.round(v * 100) / 100;
  net.presence({ n: name(), c: color, m: st.m, ph: phase, p: [f(me.x), f(me.z)], a: f(Math.atan2(-fwd.x, -fwd.z)), e: f(Math.asin(clamp(fwd.y, -1, 1))), hp: Math.ceil(S.hp), k: st.k, d: st.d, by: st.by, s: st.s, g: S.gun, i: safe > 0 || cd > 0 ? 1 : 0, t: Math.round(left), dm: Object.entries(st.dealt), f: lamp ? lamp.wire() : 0 }).catch(() => {});
}
const fwd = V(), v0 = V(), v1 = V();
const wait = ms => new Promise(r => setTimeout(r, ms));
let joining = false;
async function enter(c, bots, made) {
  if (joining) return; joining = true; note(bots ? '' : '連線中…'); store.set('nick', $('nick').value.trim());
  try {
    const ready = await prepare(true, bots ? 'bots' : 'vs' + c); if (!ready) { note('再按一次就開始。'); return; }
    const real = !bots && isFace(c);
    if (real) {
      if (!ready.cam) { note('面對面對戰要用相機。' + ready.text); return; }
      if (!canFlash()) { note('這個瀏覽器不能控制閃光燈，對手會看不到你的手機。請把 iPhone 更新到最新的 iOS，用 Safari 開啟；Android 請用 Chrome。'); return; }
    }
    let n;
    if (bots) n = practice();
    else {
      for (let i = 0; i < 80 && !ns && !nsFailed; i++) await wait(100);
      if (!ns) { note('這裡無法連線。請登入 claude.ai，並確認頁面擁有者有把遊戲分享給你的帳號。'); return; }
      try { for (let i = 0; ; i++) try { n = await ns.join('arfps-' + c, { fresh: made, onTrouble: () => { const t = '找到房裡的人但連不上，請其中一方換成 Wi‑Fi 或行動網路再試'; S.mode === 'play' ? say('有人連不上', t) : note(t + '。'); } }); break; } catch (e) { if (e.code !== 'taken' || i > 9) throw e; c = newCode(real); } } catch (e) { note(e.code === 'full' ? `房間滿了，最多 ${MAX} 人。` : site ? '連不上伺服器，請檢查網路後再試一次。' : e.code === 'limit_reached' ? '目前房間太多，請稍後再試。' : e.code === 'upstream_error' ? '連線逾時，請再試一次。' : '你的帳號不能加入，請頁面擁有者把遊戲分享給你。'); return; }
      await wait(900); // 等其他人的狀態送達
      if (n.peers().filter(p => p.presence?.n !== undefined && !p.sameTab).length >= MAX) { n.leave().catch(() => {}); note(`房間滿了，最多 ${MAX} 人。`); return; }
      n.onPeers(() => {}, () => { if (net === n) lost(); });
    }
    net = n; code = c; face = real; document.body.classList.toggle('face', face); if (face) startEye(); if (!bots) try { location.replace('#r' + c); } catch {}
     myId = n.peers().find(p => p.sameTab)?.peer || ''; rivals.forEach(drop); st = fresh(0); seen = {}; fin = 0; phase = 'lobby'; result = false;
    const used = others().map(o => o.c); color = [0, 1, 2, 3, 4, 5, 6, 7].find(i => !used.includes(i)) ?? 0;
    reset(); S.vs = true; document.body.classList.add('vs'); backdrop(); $('msg').classList.remove('on');
    send(); lobby(); note(ready.text); if (bots) go();
  } finally { joining = false; }
}
function lost() { leave(); S.vs = false; open(); note('連線中斷了，請重新加入房間。'); }
function leave() {
  stopEye(); face = false; document.body.classList.remove('face');
  net?.leave?.().catch?.(() => {}); net = null; rivals.forEach(drop); arena.visible = false; document.body.classList.remove('vs'); phase = 'lobby'; stopStick();
  room.position.set(0, 0, 0); S.down = false; $('feed').textContent = ''; try { if (location.hash) location.replace('#'); } catch {}
}

/* ---------- 面對面：閃光燈與相機 ---------- */
const track = () => game.kit.stream()?.getVideoTracks()[0];
function canFlash() { const l = BEACON.torch(track, () => false), ok = l.able(); l.stop(); return ok; }
function startEye() { stopEye(); lamp = BEACON.torch(track, () => face && phase === 'play' && !document.hidden && down <= 0); lamp.size = game.kit.VIDEO; eye = BEACON.watcher($('cam')); }
function stopEye() { lamp?.stop(); lamp = eye = null; beats.clear(); found = new Map(); $('lock').hidden = true; $('faceTip').textContent = ''; }
function seek() {
  const now = performance.now(), foes = new Map(), who = new Set();
  for (const o of others()) { who.add(o.id); let b = beats.get(o.id); if (!b) beats.set(o.id, b = BEACON.timeline()); BEACON.hear(b, o.f, now); if (rivals.has(o.id) && !rivals.get(o.id).dead) foes.set(o.id, b); }
  for (const id of beats.keys()) if (!who.has(id)) beats.delete(id);
  ownBeat.off = 0; ownBeat.now = now; ownBeat.on = lamp.on; ownBeat.times = lamp.times;
  eye.look(now, look.motion ? look.q : still, ownBeat, foes); found = eye.found(now);
  // 把離準星最近的對手標出來
  let t = null; for (const f of found.values()) if (rivals.has(f.id) && (!t || Math.hypot(f.p.x, f.p.y) < Math.hypot(t.p.x, t.p.y))) t = f;
  const el = $('lock'); el.hidden = !t;
  if (t) { const v = $('cam'), k = Math.max(innerWidth / v.videoWidth, innerHeight / v.videoHeight), r = rivals.get(t.id); el.style.transform = `translate(${innerWidth / 2 + t.p.x * k}px,${innerHeight / 2 + t.p.y * k}px)`; el.style.setProperty('--c', r.css); el.children[1].textContent = r.name; el.children[2].firstElementChild.style.transform = `scaleX(${r.hp / 100})`; }
  const tip = down > 0 ? '你的燈已熄滅，先躲到掩體後面' : lamp.bad ? '閃光燈打不開，對手看不到你。手機太熱或電量低時會這樣' : t ? '' : eye.maybe() ? '看到閃光，辨識中…' : '把準星對準對手手機的閃光燈';
  if ($('faceTip').textContent !== tip) $('faceTip').textContent = tip;
}
function spotted(dir, assist) { // 子彈方向和亮點方向的夾角
  const d = v0.copy(dir).applyQuaternion(q0.copy(cam.quaternion).invert()), out = [], f = eye.focal(), x = d.x / -d.z, y = d.y / -d.z;
  for (const t of found.values()) { const r = rivals.get(t.id); if (!r || r.dead || r.safe) continue; const a = Math.hypot(t.p.x / f - x, -t.p.y / f - y); if (a < AIM + assist * .3) out.push({ t: 4, rival: r, head: a < .018 }); }
  return out;
}

/* ---------- 大廳與結算 ---------- */
const note = t => $('rNote').textContent = t || '';
function open() { show('lobby'); $('join').hidden = false; $('inroom').hidden = true; }
function lobby() { show('lobby'); $('join').hidden = true; $('inroom').hidden = false; listKey = ''; list(); }
let listKey = '';
function table() { return [{ id: myId, name: name(), c: color, k: st.k, d: st.d, m: st.m, me: true }, ...others()].sort((a, b) => b.k - a.k || a.d - b.d || (a.id < b.id ? -1 : 1)); }
function list() {
  const rows = table(), key = JSON.stringify(rows.map(r => [r.id, r.name, r.c, r.k, r.d, r.m])) + result + phase; if (key === listKey) return; listKey = key;
  const inGame = rows.filter(r => r.m === st.m && st.m), top = inGame[0], tie = inGame[1] && inGame[1].k === top.k && inGame[1].d === top.d;
  $('rTitle').textContent = !result ? (net?.bots ? '練習' : '房號') : tie && (top.me || inGame[1].me) ? '平手！' : top?.me ? '你贏了！' : `${top?.name} 獲勝`;
  $('rCode').innerHTML = ''; if (!net?.bots) { if (result) $('rCode').textContent = '房號 ' + code; else { const b = document.createElement('b'); b.textContent = code; $('rCode').append(b, site ? '把連結傳給朋友，點開就能加入' : '請朋友開啟同一個遊戲連結，輸入這個房號'); } }
  $('rList').replaceChildren(...rows.map(r => { const li = document.createElement('li'), i = document.createElement('i'), s = document.createElement('span'), b = document.createElement('b'); i.style.background = css(COLORS[r.c]); s.textContent = r.name + (r.me ? '（你）' : ''); b.textContent = result && r.m === st.m ? r.k + ' 分' : ''; li.append(i, s, b); return li; }));
  $('faceHow').hidden = !face; $('bShare').hidden = !site || !!net?.bots; $('bGo').disabled = rows.length < 2; $('bGo').textContent = rows.length < 2 ? '等待朋友加入…' : result ? '再來一場' : `開始對戰（${rows.length} 人）`;
}
const go = () => { if (net && others().length) match(Math.max(st.m, ...others().map(o => o.m)) + 1, TIME); };

/* ---------- 對戰流程 ---------- */
function match(m, t) {
  const again = m === st.m; if (!again) { st = fresh(m); seen = {}; $('feed').textContent = ''; }
  phase = 'play'; result = false; left = t; arena.visible = !face; stopStick(); eye?.reset();
  reset(); S.vs = true; S.rest = 1e9; S.giftT = 1e9; drawGuns(); show('play'); respawn(); cd = again ? 0 : 3; $('msg').classList.remove('on'); send();
}
function respawn() {
  if (face) { me.x = me.z = me.vx = me.vz = down = 0; S.down = false; S.hp = 100; safe = 3; S.ammo = GUNS.map(g => g.mag); S.load = 0; return hud(); }
  const foe = others().filter(o => o.m === st.m && o.ph === 'play'); let best = -1;
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2 + (color * .4), x = Math.cos(a) * 5, z = Math.sin(a) * 5, d = Math.min(9, ...foe.map(o => Math.hypot(o.x - x, o.z - z))) + rnd(.6); if (d > best) { best = d; me.x = x; me.z = z; } }
  me.vx = me.vz = 0; down = 0; S.down = false; S.hp = 100; safe = 2; S.ammo = GUNS.map(g => g.mag); S.load = 0; look.face = facing(); look.need = true; look.drag.x = look.face; look.drag.y = 0; hud();
}
function finish() { fin = st.m; phase = 'end'; result = true; $('lock').hidden = true; S.firing = false; S.down = false; rivals.forEach(drop); arena.visible = false; send(); const w = table().filter(r => r.m === st.m)[0]; w?.me ? sfx.wave() : sfx.end(); lobby(); }
function feed(a, b) { const p = document.createElement('p'); p.textContent = `${a} 擊倒 ${b}`; $('feed').prepend(p); while ($('feed').children.length > 3) $('feed').lastChild.remove(); setTimeout(() => p.remove(), 4000); }
function hurt(n, r) {
  if (down > 0 || safe > 0 || cd > 0) return; S.hp = Math.max(0, S.hp - n); S.hurt = 1; S.shake = Math.max(S.shake, .12); calmT = 0; r.warn = 1.6; sfx.hurt(); buzz(40);
  if (S.hp <= 0) { st.d++; st.by = r.id; down = face ? OUT : 3; S.down = true; S.firing = false; S.shake = .4; feed(r.name, name()); say('被擊倒了', `${r.name} 得分，${face ? `快回到掩體，${OUT} 秒後復活` : '3 秒後重生'}`); buzz([80, 40, 80]); send(); }
  hud();
}

/* ---------- 對手 ---------- */
function rival(o) {
  let r = rivals.get(o.id); if (r && r.c !== o.c) { drop(r); r = null; }
  if (!r) {
    const g = MODELS.make('fighter', COLORS[o.c]), cv = document.createElement('canvas'); cv.width = 256; cv.height = 80; const tx = new T.CanvasTexture(cv); tx.colorSpace = T.SRGBColorSpace;
    const tag = new T.Sprite(new T.SpriteMaterial({ map: tx, depthTest: true, transparent: true })); tag.scale.set(.74, .23, 1); tag.position.y = .68; scene.add(g, tag);
    r = { id: o.id, c: o.c, css: css(COLORS[o.c]), g, tag, cv, tx, wx: o.x, wz: o.z, a: o.a, pos: V(), s: o.s, d: o.d, warn: 0, spot: 0, flash: 0, t: rnd(9), walk: 0, label: '' }; rivals.set(o.id, r);
  }
  return r;
}
function drop(r) { scene.remove(r.g, r.tag); r.g.mat.dispose(); r.tx.dispose(); r.tag.material.dispose(); rivals.delete(r.id); }
function paint(r) { const k = r.name + '|' + r.hp; if (k === r.label) return; r.label = k; const x = r.cv.getContext('2d'); x.clearRect(0, 0, 256, 80); x.font = '900 34px "Noto Sans TC",sans-serif'; x.textAlign = 'center'; x.lineWidth = 9; x.lineJoin = 'round'; x.strokeStyle = '#1c1226'; x.strokeText(r.name, 128, 36); x.fillStyle = '#fffaf0'; x.fillText(r.name, 128, 36); x.fillStyle = '#1c1226'; x.fillRect(38, 50, 180, 22); x.fillStyle = r.css; x.fillRect(43, 55, 170 * r.hp / 100, 12); r.tx.needsUpdate = true; }
const blocked = (from, dir, dist) => { let t = dist; for (const w of WALLS) { const h = wall(from, dir, w); if (h !== null && h < t) t = h; } return t; };
function wall(o, d, w) { const x = o.x - w.x, z = o.z - w.z, a = d.x * d.x + d.z * d.z, b = x * d.x + z * d.z, c = x * x + z * z - w.r * w.r, q = b * b - a * c; if (a < 1e-6 || q < 0) return null; const t = (-b - Math.sqrt(q)) / a, y = d.y * t; return t > 0 && y < .72 && y > -1.4 ? t : null; }

function sync(dt) {
  const all = others(), live = new Set();
  if (phase !== 'play') { const on = all.filter(o => o.ph === 'play' && o.m > fin && o.m >= st.m).sort((a, b) => b.m - a.m)[0]; if (on && !document.hidden) match(on.m, on.t || TIME); else if (S.mode === 'lobby') list(); return; }
  if (all.some(o => o.m === st.m && (o.ph === 'end' || o.k >= GOAL)) || st.k >= GOAL || left <= 0) return finish();
  const newer = all.find(o => o.ph === 'play' && o.m > st.m); if (newer) return match(newer.m, newer.t || TIME);
  for (const o of all) {
    if (o.m !== st.m || o.ph !== 'play') continue; live.add(o.id); const r = rival(o); r.name = o.name; r.hp = o.hp; r.safe = o.safe; r.k = o.k;
    // 收到的傷害：累計值的差
    const tot = num(o.dm.find(e => Array.isArray(e) && e[0] === myId)?.[1], 0, 1e6), was = seen[o.id] || 0; if (tot > was) { seen[o.id] = tot; hurt(Math.min(150, tot - was), r); }
    // 陣亡通知
    if (o.d > r.d) { r.d = o.d; const mine = o.by === myId; if (mine) { st.k++; S.score = st.k; sfx.kill(); buzz(60); say('擊倒 ' + o.name, `${st.k} / ${GOAL}`); hud(); send(); } feed(mine ? name() : rivals.get(o.by)?.name || '有人', o.name); if (!face) burst(r.pos, COLORS[r.c], 30, 3.4, .09); else if (mine) burst(fwd.set(0, 0, -4).applyQuaternion(cam.quaternion), COLORS[r.c], 30, 3.4, .09); }
    if (o.s < r.s) r.s = o.s;
    const dead = o.hp <= 0; if (dead !== r.dead) { r.dead = dead; if (!dead) { r.wx = o.x; r.wz = o.z; } }
    // 平滑移動，距離太大就直接到位
    const jump = Math.hypot(o.x - r.wx, o.z - r.wz) > 2.5, k = jump ? 1 : 1 - Math.exp(-dt * 11), px = r.wx, pz = r.wz;
    r.wx += (o.x - r.wx) * k; r.wz += (o.z - r.wz) * k; let da = o.a - r.a; da = Math.atan2(Math.sin(da), Math.cos(da)); r.a += da * k; r.e = o.e;
    r.pos.set(r.wx - me.x, 0, r.wz - me.z); r.t += dt; r.walk += (Math.min(1, Math.hypot(r.wx - px, r.wz - pz) / dt / 2) * .7 - r.walk) * Math.min(1, dt * 10);
    r.g.visible = r.tag.visible = !dead && !(r.safe && Math.sin(r.t * 22) < -.3); r.g.position.copy(r.pos); r.g.position.y = Math.abs(Math.sin(r.t * 11)) * r.walk * .06; r.g.rotation.set(0, r.a + Math.PI, 0); r.g.walk(r.t, r.walk);
    r.flash -= dt; r.g.mat.emissive.setHex(r.flash > 0 ? 0xffffff : 0); r.g.mat.emissiveIntensity = .75; r.warn -= dt; r.spot -= dt; r.tag.position.set(r.pos.x, .68, r.pos.z); paint(r); if (face) r.g.visible = r.tag.visible = false;
    if (o.s > r.s) { // 對手開槍
      const n = Math.min(3, o.s - r.s); r.s = o.s; r.spot = 2; const vol = face ? .5 : clamp(1.2 - r.pos.length() / 10, .25, 1);
      v0.set(-Math.sin(o.a) * Math.cos(o.e), Math.sin(o.e), -Math.cos(o.a) * Math.cos(o.e)); const from = { x: r.wx, z: r.wz }, len = blocked(from, v0, 14);
      if (!face) for (let i = 0; i < n; i++) { v1.set(rnd(-.03, .03), rnd(-.03, .03), rnd(-.03, .03)).add(v0); beam(V(r.pos.x - Math.sin(o.a) * .6 + Math.cos(o.a) * .24, -.36, r.pos.z - Math.cos(o.a) * .6 - Math.sin(o.a) * .24), V(r.pos.x, 0, r.pos.z).addScaledVector(v1, len), [0xffd130, 0xff8a1f, 0x9a5cff][o.g], [.014, .014, .05][o.g], [.08, .09, .3][o.g]); }
      tone([500, 160, 1300][o.g], 80, [.08, .2, .3][o.g], 'sawtooth', .1 * vol);
    }
  }
  for (const r of [...rivals.values()]) if (!live.has(r.id)) drop(r);
  for (const r of rivals.values()) if (r.pos.length() < 3.2) r.spot = Math.max(r.spot, .2);
}

/* ---------- 每格 ---------- */
function update(dt) {
  if (!net) return; net.bots?.(dt); sendT -= dt;
  if (phase === 'play') {
    S.t += dt; left -= dt; safe = Math.max(0, safe - dt); S.cool = Math.max(0, S.cool - dt); calmT += dt;
    if (cd > 0) { const b = Math.ceil(cd); cd -= dt; if (cd <= 0) { say('開打！', `先拿 ${GOAL} 分獲勝，${face ? '躲在牆或家具後就打不到' : '可躲在柱子後'}`); sfx.good(); safe = 1; } else if (Math.ceil(cd) !== b || cd > 2.95) { say(String(Math.ceil(cd)), face ? '拿好手機，不要遮住背面的閃光燈' : '左手移動，轉動手機瞄準'); tone(440, 440, .1, 'square', .15); } }
    if (S.load > 0 && (S.load -= dt) <= 0) { S.load = 0; S.ammo[S.gun] = GUNS[S.gun].mag; sfx.load(); hud(); }
    if (down > 0) { if ((down -= dt) <= 0) { respawn(); send(); } }
    else {
      if (calmT > 4 && S.hp < 100) { S.hp = Math.min(100, S.hp + dt * 14); hud(); }
      if (!face) move(dt); if (S.firing && cd <= 0 && S.mode === 'play') game.shoot();
    }
    const l = Math.max(0, Math.ceil(left)), tt = table().filter(r => r.m === st.m), rank = tt.findIndex(r => r.me) + 1; $('vsTime').textContent = `${l / 60 | 0}:${String(l % 60).padStart(2, '0')}`; $('vsRank').textContent = `第 ${rank} 名，共 ${tt.length} 人`; S.score = st.k;
  }
  sync(dt); if (face && phase === 'play') seek(); arena.position.set(-me.x, 0, -me.z); room.position.set(-me.x, 0, -me.z);
  if (sendT <= 0) { sendT = phase === 'play' ? 1 / 15 : .5; send(); }
  if (net?.connected && !net.connected()) { if ((offT += dt) > 2.5) { offT = -4; S.mode === 'lobby' ? note('連線不穩，重新連線中…') : say('連線不穩', '重新連線中'); } } else { if (offT > 2.5 || offT < 0) note(''); offT = 0; }
}
function move(dt) {
  fwd.set(0, 0, -1).applyQuaternion(cam.quaternion); if (Math.hypot(fwd.x, fwd.z) < .2) fwd.set(0, 1, 0).applyQuaternion(cam.quaternion); const a = Math.atan2(-fwd.x, -fwd.z);
  let sx = stick.x + (keys.d ? 1 : 0) - (keys.a ? 1 : 0), sy = stick.y + (keys.s ? 1 : 0) - (keys.w ? 1 : 0); const l = Math.hypot(sx, sy); if (l > 1) { sx /= l; sy /= l; } if (S.mode !== 'play' || cd > 0) sx = sy = 0;
  const tx = (Math.cos(a) * sx + Math.sin(a) * sy) * SPEED, tz = (-Math.sin(a) * sx + Math.cos(a) * sy) * SPEED, k = 1 - Math.exp(-dt * 12);
  me.vx += (tx - me.vx) * k; me.vz += (tz - me.vz) * k; me.x += me.vx * dt; me.z += me.vz * dt; confine(me);
}
function confine(p) { for (const w of WALLS) { const x = p.x - w.x, z = p.z - w.z, d = Math.hypot(x, z) || .01, m = w.r + .32; if (d < m) { p.x = w.x + x / d * m; p.z = w.z + z / d * m; } } const d = Math.hypot(p.x, p.z); if (d > R - .3) { p.x *= (R - .3) / d; p.z *= (R - .3) / d; } }

/* 給 game.js 的掛鉤 */
function cast(dir, assist) {
  if (face) return spotted(dir, assist);
  const out = [], stop = blocked(me, dir, 99); if (stop < 99) out.push({ t: stop, wall: true });
  for (const r of rivals.values()) { if (r.dead || r.safe) continue; let hit = null; for (const [y, rad, head] of HITBOX) { const h = along(v0.set(r.pos.x, y, r.pos.z), dir); if (h && h.d < rad + assist * .6 && (!hit || (head && h.d < rad))) hit = { t: h.t, rival: r, head: !!head && h.d < rad }; } if (hit) out.push(hit); }
  return out;
}
function hit(h, gun, at) { const n = Math.round(DMG[gun] * (h.head ? 1.6 : 1)); st.dealt[h.rival.id] = (st.dealt[h.rival.id] || 0) + n; h.rival.flash = .09; burst(at, COLORS[h.rival.c], h.head ? 7 : 3, 1.8, .045); h.head ? sfx.crit() : sfx.hit(); return h.head; }
game.vs = { update, cast, hit, facing, leave, fired: () => { st.s++; safe = 0; }, marks: () => { if (face) return { warn: [], seen: [], walls: [] }; const l = [...rivals.values()].filter(r => !r.dead); return { warn: l.filter(r => r.warn > 0).map(r => r.pos), seen: l.filter(r => r.spot > 0), walls: WALLS.map(w => ({ x: w.x - me.x, z: w.z - me.z, r: w.r })) }; },
  away(h) { if (!net) return; if (h) { stopStick(); $('lock').hidden = true; if (phase === 'play') { phase = 'lobby'; rivals.forEach(drop); } send(); } else if (S.mode === 'pause' && phase === 'lobby') lobby(); }, // 切到背景就離場，回來自動回到對戰
  get debug() { return { me, st, rivals, phase, left, others, net, go, myId, lamp, eye, found, setLeft: v => left = v }; } };

/* ---------- 練習用電腦對手（走同一套資料格式） ---------- */
function practice() {
  const mine = { peer: 'me', sameTab: true, presence: {} }, bots = [['阿綠', 1], ['小黃', 2]].map(([n, c], i) => ({ peer: 'bot' + i, presence: { n, c, m: 0, ph: 'lobby', p: [0, 5], a: 0, e: 0, hp: 100, k: 0, d: 0, by: '', s: 0, g: 0, t: TIME, dm: [['me', 0]] }, x: 0, z: 5, hp: 100, took: 0, dead: 0, goalT: 0, gx: 0, gz: 0, cool: 1 }));
  return {
    peers: () => [mine, ...bots], presence: async p => { mine.presence = { ...mine.presence, ...p }; }, connected: () => true, leave: async () => {},
    bots(dt) {
      const u = mine.presence;
      bots.forEach((b, i) => {
        const p = b.presence; if (u.ph !== 'play') { p.ph = u.ph || 'lobby'; return; }
        if (p.m !== u.m) { Object.assign(p, { m: u.m, k: 0, d: 0, by: '', dm: [['me', 0]] }); b.took = 0; b.hp = 100; b.dead = 0; b.cool = 5; b.seenD = 0; b.x = [4, -4][i]; b.z = [-3, -3][i]; } p.ph = 'play';
        if (u.d > (b.seenD || 0)) { b.seenD = u.d; if (u.by === b.peer) p.k++; }
        const tot = (u.dm || []).find(e => e[0] === b.peer)?.[1] || 0; if (tot > b.took) { if (!b.dead) b.hp -= tot - b.took; b.took = tot; if (b.hp <= 0 && !b.dead) { b.dead = 3; p.d++; p.by = 'me'; } }
        if (b.dead) { if ((b.dead -= dt) <= 0) { b.dead = 0; b.hp = 100; const a = rnd(6.28); b.x = Math.cos(a) * 5; b.z = Math.sin(a) * 5; b.cool = 1.5; } }
        else {
          if ((b.goalT -= dt) <= 0) { b.goalT = rnd(.8, 2.4); const a = rnd(6.28), r = rnd(2, 5.4); b.gx = Math.cos(a) * r; b.gz = Math.sin(a) * r; }
          const dx = b.gx - b.x, dz = b.gz - b.z, d = Math.hypot(dx, dz); if (d > .2) { b.x += dx / d * 1.5 * dt; b.z += dz / d * 1.5 * dt; } confine(b);
          const ex = me.x - b.x, ez = me.z - b.z, dist = Math.hypot(ex, ez), a = Math.atan2(-ex, -ez); p.a = a; p.e = -.03; b.cool -= dt;
          const clear = blocked(b, v1.set(ex / dist, 0, ez / dist), dist) >= dist - .01;
          if (clear && b.cool <= 0 && u.hp > 0 && !u.i) { p.s++; b.burst = (b.burst || 0) + 1; b.cool = b.burst % 5 ? .16 : rnd(1, 2); if (Math.random() < clamp(.62 - dist * .06 - Math.hypot(me.vx, me.vz) * .08, .1, .6)) p.dm = [['me', p.dm[0][1] + 7]]; }
        }
        p.hp = Math.max(0, Math.ceil(b.hp)); p.p = [b.x, b.z]; p.t = left;
      });
    },
  };
}

/* ---------- 操作 ---------- */
const knob = $('stick').firstElementChild;
function stopStick() { stick.x = stick.y = 0; stick.id = null; keys = {}; knob.style.transform = ''; }
const slide = e => { const b = $('stick').getBoundingClientRect(), m = b.width / 2 - 12; let x = (e.clientX - b.left - b.width / 2) / m, y = (e.clientY - b.top - b.height / 2) / m; const l = Math.hypot(x, y); if (l > 1) { x /= l; y /= l; } stick.x = l < .15 ? 0 : x; stick.y = l < .15 ? 0 : y; knob.style.transform = `translate(${x * m * .7}px,${y * m * .7}px)`; };
$('stick').addEventListener('pointerdown', e => { e.preventDefault(); stick.id = e.pointerId; try { $('stick').setPointerCapture(e.pointerId); } catch {} slide(e); });
$('stick').addEventListener('pointermove', e => { if (e.pointerId === stick.id) slide(e); });
for (const n of ['pointerup', 'pointercancel', 'lostpointercapture']) $('stick').addEventListener(n, e => { if (e.pointerId === stick.id) stopStick(); });
addEventListener('keydown', e => { if (S.vs && S.mode === 'play' && 'wasd'.includes(e.key) && e.key) keys[e.key] = 1; }); addEventListener('keyup', e => { delete keys[e.key]; });

$('nick').value = store.get('nick', '') || '玩家' + (10 + Math.floor(rnd(90)));
$('bVs').onclick = () => { open(); note(''); };
$('bMake').onclick = () => enter(newCode(true), false, true);
$('bFar').onclick = () => enter(newCode(false), false, true);
$('bJoin').onclick = () => { const c = $('code').value.trim(); /^\d{4}$/.test(c) ? enter(c) : note('房號是 4 位數字。'); };
$('code').addEventListener('keydown', e => { if (e.key === 'Enter') $('bJoin').click(); }); $('nick').addEventListener('keydown', e => { if (e.key === 'Enter') e.target.blur(); });
$('bShare').hidden = !site;
$('bShare').onclick = async () => { // 手機跳出分享選單，其他裝置複製連結
  const url = location.origin + location.pathname + '#r' + code;
  try { if (navigator.share && matchMedia('(pointer:coarse)').matches) return await navigator.share({ title: document.title, text: `來跟我對戰！房號 ${code}`, url }); await navigator.clipboard.writeText(url); note('連結已複製，貼給朋友吧。'); } catch (e) { if (e.name !== 'AbortError') note('請把這個連結傳給朋友：' + url); }
};
addEventListener('hashchange', () => { const c = location.hash.match(/^#r(\d{4})$/)?.[1]; if (c && !net && (S.mode === 'menu' || S.mode === 'lobby')) { open(); $('code').value = c; note(`按「加入」進入房間 ${c}。`); } });
$('bBots').onclick = () => enter('', true); $('bGo').onclick = go; $('bOut').onclick = home;
{ // 從帶房號的連結，或允許權限後重新載入回來
  let back = ''; try { back = sessionStorage.getItem('arfps.resume') || ''; if (back !== '1') sessionStorage.removeItem('arfps.resume'); } catch {}
  const c = back.match(/^vs(\d{4})$/)?.[1] || location.hash.match(/^#r(\d{4})$/)?.[1];
  if (c) { open(); $('code').value = c; note(back ? '權限已開啟，按「加入」進入房間。' : `按「加入」進入房間 ${c}。`); } else if (back === 'bots') { open(); note('權限已開啟，再按一次「先跟電腦練習」。'); }
}
}
