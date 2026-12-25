{
const $ = id => document.getElementById(id), T = THREE, V = (x = 0, y = 0, z = 0) => new T.Vector3(x, y, z);
const rnd = (a = 1, b) => b === undefined ? Math.random() * a : a + Math.random() * (b - a), clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const store = { get(k, d) { try { return JSON.parse(localStorage.getItem('arfps.' + k)) ?? d; } catch { return d; } }, set(k, v) { try { localStorage.setItem('arfps.' + k, JSON.stringify(v)); } catch {} } };
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;

/* ---------- 平衡數值 ---------- */
const GUNS = [
  { name: '衝鋒', dmg: 11, rate: .105, mag: 32, reload: 1.1, pellets: 1, spread: .008, kick: .022, assist: .10 },
  { name: '霰彈', dmg: 12, rate: .75, mag: 6, reload: 1.5, pellets: 9, spread: .055, kick: .085, assist: .05, wave: 2 },
  { name: '軌道', dmg: 130, rate: 1.0, mag: 4, reload: 1.7, pellets: 1, spread: 0, kick: .1, assist: .12, pierce: true, wave: 4 },
];
const FOES = {
  eye:   { hp: 34, r: .36, crit: .17, pts: 100, col: 0x22b8a7, near: [3, 4.6], speed: 1.6, fire: 3.4 },
  bat:   { hp: 16, r: .27, crit: .1, pts: 120, col: 0xff5fa2, near: [0, 0], speed: 1.9, bite: 10 },
  jelly: { hp: 60, r: .4, crit: .16, pts: 150, col: 0x9adf2f, near: [2.6, 4], speed: 1.1, fire: 4.2 },
  mini:  { hp: 14, r: .24, crit: .1, pts: 50, col: 0x9adf2f, near: [0, 0], speed: 1.0, bite: 6, model: 'jelly', scale: .55 },
  shell: { hp: 130, r: .46, crit: .2, pts: 300, col: 0xff8a1f, near: [3.2, 4.4], speed: .9, fire: 4 },
  boss:  { hp: 1100, r: 1, crit: .36, pts: 3000, col: 0x8a2ad0, near: [5.6, 6], speed: 1.6, fire: 3 },
};

/* ---------- 場景 ---------- */
const gl = new T.WebGLRenderer({ canvas: $('gl'), alpha: true, antialias: true });
gl.setPixelRatio(Math.min(devicePixelRatio, 2));
const scene = new T.Scene(), cam = new T.PerspectiveCamera(62, 1, .05, 60);
scene.add(cam, new T.HemisphereLight(0xffffff, 0x8877aa, 1.5));
const sun = new T.DirectionalLight(0xffffff, 2.2); sun.position.set(-2, 4, 3); cam.add(sun, sun.target); sun.target.position.set(0, 0, -3);

const room = new T.Group(); // 沒有相機時的替代背景
{
  const grid = new T.GridHelper(30, 30, 0xff8a1f, 0x7d4f98); grid.position.y = -1.5;
  const p = []; for (let i = 0; i < 260; i++) { const v = V(rnd(-1, 1), rnd(-.1, 1), rnd(-1, 1)).normalize().multiplyScalar(22); p.push(v.x, v.y, v.z); }
  const g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(p, 3));
  room.add(grid, new T.Points(g, new T.PointsMaterial({ color: 0xffd130, size: .16 }))); room.visible = false; scene.add(room);
}
const rig = new T.Group(); rig.scale.setScalar(.62); cam.add(rig);
MODELS.guns.forEach(g => { g.visible = false; rig.add(g); });
const flash = new T.Mesh(new T.CircleGeometry(.075, 9), new T.MeshBasicMaterial({ color: 0xffd130 })); flash.position.set(0, .02, -.27); flash.visible = false; rig.add(flash);

/* 粒子：一個 InstancedMesh */
const MAXP = 240, dots = new T.InstancedMesh(MODELS.ball(1, 8), new T.MeshBasicMaterial(), MAXP), bits = [];
dots.frustumCulled = false; scene.add(dots);
{ const c = new T.Color(1, 1, 1), z = new T.Matrix4().makeScale(0, 0, 0); for (let i = 0; i < MAXP; i++) { dots.setMatrixAt(i, z); dots.setColorAt(i, c); bits.push({ life: 0, p: V(), v: V(), s: 0, max: 1 }); } }
let bitAt = 0;
function burst(pos, col, n, speed = 2.6, size = .06) {
  const c = new T.Color(col);
  for (let i = 0; i < n; i++) {
    const b = bits[bitAt]; b.p.copy(pos); b.v.set(rnd(-1, 1), rnd(-.6, 1.2), rnd(-1, 1)).multiplyScalar(speed); b.s = size * rnd(.5, 1.3); b.life = b.max = rnd(.35, .75);
    dots.setColorAt(bitAt, c); bitAt = (bitAt + 1) % MAXP;
  }
  dots.instanceColor.needsUpdate = true;
}
const beams = Array.from({ length: 12 }, () => { const m = new T.Mesh(new T.CylinderGeometry(1, 1, 1, 6, 1, true).rotateX(Math.PI / 2), new T.MeshBasicMaterial({ transparent: true, depthWrite: false })); m.visible = false; m.life = 0; scene.add(m); return m; });
let beamAt = 0;
function beam(a, b, col, w, life) { const m = beams[beamAt++ % beams.length]; m.position.lerpVectors(a, b, .5); m.lookAt(b); m.scale.set(w, w, a.distanceTo(b)); m.w = w; m.material.color.set(col); m.life = m.max = life; m.visible = true; }

/* 裂縫 */
const riftShape = r => { const s = new T.Shape(); for (let i = 0; i < 18; i++) { const a = i / 18 * Math.PI * 2, q = r * (i % 2 ? .72 : 1); s[i ? 'lineTo' : 'moveTo'](Math.cos(a) * q, Math.sin(a) * q); } return new T.ShapeGeometry(s); };
const riftGeo = [riftShape(1), riftShape(.86), riftShape(.66)], riftMat = [0x1c1226, 0xffd130, 0x1c1226].map(color => new T.MeshBasicMaterial({ color }));
function rift(pos, size) { const g = new T.Group(); riftGeo.forEach((x, i) => { const m = new T.Mesh(x, riftMat[i]); m.position.z = i * .015; g.add(m); }); g.position.copy(pos).multiplyScalar(1.06); g.lookAt(0, 0, 0); g.size = size; g.t = 0; scene.add(g); rifts.push(g); }

/* ---------- 聲音 ---------- */
let ac, master, muted = store.get('mute', false), noiseBuf;
function audioOn() {
  try {
    if (!ac) { ac = new (window.AudioContext || window.webkitAudioContext)(); master = ac.createGain(); master.connect(ac.destination); noiseBuf = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    master.gain.value = muted ? 0 : .5; ac.resume();
  } catch {}
}
function tone(f0, f1, dur, type = 'square', vol = .2, delay = 0) {
  if (!ac || muted) return; const t = ac.currentTime + delay, o = ac.createOscillator(), g = ac.createGain();
  o.type = type; o.frequency.setValueAtTime(f0, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t + dur);
  g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur); o.connect(g).connect(master); o.start(t); o.stop(t + dur);
}
function noise(dur, freq, vol = .3) {
  if (!ac || muted) return; const t = ac.currentTime, s = ac.createBufferSource(), f = ac.createBiquadFilter(), g = ac.createGain();
  s.buffer = noiseBuf; f.type = 'lowpass'; f.frequency.setValueAtTime(freq, t); f.frequency.exponentialRampToValueAtTime(120, t + dur);
  g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur); s.connect(f).connect(g).connect(master); s.start(t, rnd(.5), dur);
}
const sfx = {
  shot: [() => { tone(760, 180, .09, 'square', .13); noise(.06, 5000, .22); }, () => { noise(.3, 3200, .7); tone(180, 45, .22, 'sawtooth', .3); }, () => { tone(1500, 90, .4, 'sawtooth', .22); tone(2200, 300, .25, 'sine', .2); noise(.2, 6000, .2); }],
  hit: () => tone(420, 260, .05, 'triangle', .2), crit: () => { tone(1250, 1700, .08, 'triangle', .28); }, clank: () => tone(1900, 1500, .05, 'square', .06),
  kill: () => { tone(300, 900, .1, 'square', .13); noise(.18, 1600, .35); }, hurt: () => { tone(150, 50, .3, 'sawtooth', .4); noise(.2, 700, .4); },
  spit: () => tone(280, 520, .14, 'sine', .22), rift: () => tone(90, 420, .35, 'sawtooth', .09), dry: () => tone(200, 160, .04, 'square', .1),
  load: () => { tone(500, 620, .05, 'square', .1); tone(700, 950, .06, 'square', .12, .09); }, wave: () => [392, 523, 659, 784].forEach((f, i) => tone(f, f, .16, 'square', .12, i * .1)),
  good: () => [660, 880, 1175].forEach((f, i) => tone(f, f, .1, 'triangle', .22, i * .07)), end: () => [392, 330, 262, 196].forEach((f, i) => tone(f, f * .97, .26, 'square', .14, i * .2)),
};
const buzz = p => { try { navigator.vibrate?.(p); } catch {} };

/* ---------- 看的方向：陀螺儀，或手指拖曳 ---------- */
const look = { motion: false, q: new T.Quaternion(), yaw: 0, face: 0, drag: { x: 0, y: 0 }, need: true };
const Y = V(0, 1, 0), Z = V(0, 0, 1), tilt = new T.Quaternion(-Math.SQRT1_2, 0, 0, Math.SQRT1_2), e0 = new T.Euler(), q0 = new T.Quaternion(), q1 = new T.Quaternion(), fwd = V();
addEventListener('deviceorientation', e => {
  if (e.beta === null || e.gamma === null) return;
  const d = Math.PI / 180, turn = (screen.orientation?.angle ?? window.orientation ?? 0) * d;
  e0.set(e.beta * d, (e.alpha || 0) * d, -e.gamma * d, 'YXZ');
  look.q.setFromEuler(e0).multiply(tilt).multiply(q0.setFromAxisAngle(Z, -turn));
  if (!look.motion) { look.motion = true; look.need = true; }
});
function recenter() {
  if (S.vs) look.face = game.vs.facing();
  look.drag.x = look.face; look.drag.y = 0;
  if (look.motion) { fwd.set(0, 0, -1).applyQuaternion(look.q); if (Math.hypot(fwd.x, fwd.z) < .25) fwd.set(0, 1, 0).applyQuaternion(look.q); look.yaw = look.face - Math.atan2(-fwd.x, -fwd.z); }
  look.need = false;
}
function aim(dt) {
  if (S.mode === 'menu') { cam.quaternion.identity(); return; }
  if (look.motion) {
    if (look.need) recenter();
    q1.setFromAxisAngle(Y, look.yaw).multiply(look.q);
    cam.quaternion.slerp(q1, 1 - Math.exp(-dt * 38)); // 去手震，延遲約一到兩格
  } else cam.quaternion.setFromEuler(e0.set(look.drag.y, look.drag.x, 0, 'YXZ'));
}

/* ---------- 狀態 ---------- */
const S = { mode: 'menu' }, foes = [], shots = [], rifts = [], gifts = [];
let best = store.get('best', 0); $('best').textContent = best.toLocaleString();
function reset() {
  for (const l of [foes, shots, rifts, gifts]) { l.forEach(o => scene.remove(o.g || o)); l.length = 0; }
  Object.assign(S, { t: 0, hp: 100, score: 0, combo: 0, comboT: 0, wave: 0, queue: [], spawnT: 0, rest: 1.2, kills: 0, fired: 0, hit: 0, gun: 0, ammo: GUNS.map(g => g.mag), cool: 0, load: 0, kick: 0, rage: 0, firing: false, shake: 0, hurt: 0, boss: null, giftT: 14 });
  drawGuns(); hud();
}
const dirOf = (a, e, r, v = V()) => v.set(-Math.sin(a) * Math.cos(e) * r, Math.sin(e) * r, -Math.cos(a) * Math.cos(e) * r);

function spawn(kind, at) {
  const c = FOES[kind], g = MODELS.make(c.model || kind), k = 1 + Math.max(0, S.wave - 5) * .07;
  const span = kind === 'boss' ? .3 : [0, .55, .9, 1.7][S.wave] ?? Math.PI;
  const f = { kind, c, g, hp: c.hp * k, max: c.hp * k, t: 0, seed: rnd(100), a: at ? at.a + rnd(-.25, .25) : rnd(-span, span), e: at ? at.e + rnd(-.1, .15) : kind === 'boss' ? .12 : rnd(-.12, .5), r: at ? at.r : kind === 'boss' ? 8 : rnd(5.5, 7.5), goal: rnd(...c.near), pos: V(), fire: (c.fire || 0) * rnd(.6, 1), flash: 0, dirn: Math.random() < .5 ? -1 : 1, scale: c.scale || 1, born: at ? .5 : 0 };
  // 前幾波的位置以玩家目前面向為中心，新手不必到處找
  if (!at && S.wave < 4) { fwd.set(0, 0, -1).applyQuaternion(cam.quaternion); f.a += Math.atan2(-fwd.x, -fwd.z); }
  dirOf(f.a, f.e, f.r, f.pos); g.scale.setScalar(.001); g.position.copy(f.pos); scene.add(g); foes.push(f);
  if (!at) { rift(f.pos, kind === 'boss' ? 1.9 : .75); sfx.rift(); }
  if (kind === 'boss') { S.boss = f; $('boss').classList.add('on'); }
  return f;
}
function spit(f, da = 0, de = 0, speed = 2.7) {
  const g = new T.Group(), m = MODELS.mesh(spit.geo ||= MODELS.merge([[MODELS.ball(.12, 14), 0xff4a2f], [MODELS.ball(.06, 10), 0xffd130, [0, 0, .08], [0,0,0], [1,1,1], 1]]), spit.mat ||= MODELS.toon(), .022);
  g.add(m); g.position.copy(f.pos); const aimAt = V(da, de, 0).applyQuaternion(f.g.quaternion), v = aimAt.sub(f.pos).normalize().multiplyScalar(speed + Math.min(S.wave, 14) * .08);
  scene.add(g); shots.push({ g, v, t: 0 }); sfx.spit(); f.squash = 1;
}
function nextWave() {
  S.wave++; const w = S.wave, q = [];
  const add = (k, n) => { for (let i = 0; i < n; i++) q.push(k); };
  if (w % 5 === 0) { add('boss', 1); add('bat', 2 + w / 5); }
  else { add('eye', 3 + Math.floor(w * .8)); if (w > 1) add('bat', 1 + Math.floor(w * .7)); if (w > 2) add('jelly', Math.floor(w / 2)); if (w > 3) add('shell', Math.floor((w - 1) / 3)); }
  if (w % 5) q.sort(() => Math.random() - .5);
  S.queue = q; S.spawnT = 1.2;
  const got = GUNS.findIndex(g => g.wave === w);
  if (got > 0) { S.gun = got; S.load = 0; }
  drawGuns(); say(w % 5 ? `第 ${w} 波` : '魔王來了', got > 0 ? `拿到${GUNS[got].name}槍，點右下角可換槍` : w === 1 ? '把準星對準外星人，按住開火' : w === 3 ? '小心，牠們會從旁邊和背後出現' : w % 5 === 0 ? '打中間的大眼睛' : ''); sfx.wave();
}

/* ---------- 開火 ---------- */
const ro = V(), rd = V(), muzzle = V(), tmp = V(), tmp2 = V();
function along(p, dir) { const t = p.dot(dir); return t < 0 ? null : { t, d: Math.sqrt(Math.max(0, p.lengthSq() - t * t)) }; }
function shoot() {
  const G = GUNS[S.gun];
  if (S.cool > 0 || S.load > 0) return;
  if (S.ammo[S.gun] <= 0) { reload(); return; }
  S.ammo[S.gun]--; S.cool = G.rate * (S.rage > 0 ? .55 : 1); S.kick = Math.min(.14, S.kick + G.kick); S.fired++; flash.visible = true; flash.rotation.z = rnd(6); flash.t = .045;
  sfx.shot[S.gun](); buzz(S.gun ? 28 : 9); flash.getWorldPosition(muzzle);
  let any = false, crit = false;
  if (S.vs) game.vs.fired(S.gun);
  for (let i = 0; i < G.pellets; i++) {
    const a = rnd(6.283), s = G.spread * Math.sqrt(Math.random());
    rd.set(Math.cos(a) * s, Math.sin(a) * s, -1).normalize().applyQuaternion(cam.quaternion);
    const hits = S.vs ? game.vs.cast(rd, G.assist) : [];
    for (const f of foes) { if (f.dead || f.born < .35) continue; const h = along(f.pos, rd); if (h && h.d < f.c.r + G.assist) hits.push({ ...h, f }); }
    for (const s of shots) { const h = along(s.g.position, rd); if (h && h.d < .16 + G.assist) hits.push({ ...h, s }); }
    for (const p of gifts) { const h = along(p.g.position, rd); if (h && h.d < .25 + G.assist) hits.push({ ...h, p }); }
    hits.sort((x, y) => x.t - y.t);
    let end = 14;
    for (const h of G.pierce ? hits : hits.slice(0, 1)) {
      any = true; if (!G.pierce) end = h.t; tmp.copy(rd).multiplyScalar(h.t);
      if (h.wall) { any = false; end = h.t; burst(tmp, 0xffd130, 2, 1.4, .035); break; } else if (h.rival) crit = game.vs.hit(h, S.gun, tmp) || crit; else if (h.s) popShot(h.s); else if (h.p) take(h.p); else crit = damage(h.f, G.dmg, h.d < h.f.c.crit + G.assist * .3, tmp) || crit;
    }
    if (G.pellets === 1 || i % 2 === 0) beam(muzzle, tmp2.copy(rd).multiplyScalar(end), [0xffd130, 0xff8a1f, 0x9a5cff][S.gun], [.012, .009, .05][S.gun], [.06, .07, .3][S.gun]);
  }
  if (any) { S.hit++; crossT = .12; $('cross').className = crit ? 'crit' : 'on'; }
  if (S.ammo[S.gun] <= 0) reload();
  hud();
}
function reload() { const G = GUNS[S.gun]; if (S.load > 0 || S.ammo[S.gun] === G.mag) return; S.load = G.reload; S.cool = 0; sfx.dry(); hud(); }
function swap(i) { if (i === S.gun) return; S.gun = i; S.load = 0; S.cool = .2; S.kick = .12; sfx.load(); drawGuns(); if (!S.ammo[i]) reload(); hud(); }
function damage(f, n, crit, at) {
  const shut = f.kind === 'shell' && f.g.open < .5;
  if (shut) { n *= .15; crit = false; } else if (crit) n *= 2;
  f.hp -= n; f.flash = .09; f.squash = .6; burst(at, shut ? 0xffd130 : f.c.col, crit ? 7 : 3, 1.8, .045);
  if (shut) sfx.clank(); else crit ? sfx.crit() : sfx.hit();
  if (f.hp <= 0) die(f, crit);
  return crit;
}
function die(f, crit) {
  if (f.dead) return; f.dead = true; scene.remove(f.g); f.g.mat.dispose(); S.kills++; S.combo++; S.comboT = 3.2;
  const mult = Math.min(5, 1 + Math.floor(S.combo / 4)), pts = Math.round(f.c.pts * mult * (crit ? 1.5 : 1)); S.score += pts;
  pop(f.pos, (crit ? '爆擊 ' : '') + '+' + pts, crit); burst(f.pos, f.c.col, f.kind === 'boss' ? 90 : 20, f.kind === 'boss' ? 5 : 3, f.kind === 'boss' ? .16 : .085); burst(f.pos, 0xfffaf0, 6, 2.2, .06); sfx.kill();
  if (f.kind === 'jelly') for (let i = 0; i < 2; i++) spawn('mini', f);
  if (f.kind === 'boss') { S.boss = null; $('boss').classList.remove('on'); S.shake = .5; S.queue = []; shots.slice().forEach(popShot); foes.slice().forEach(o => o.dead || die(o)); buzz([60, 40, 120]); }
}
function popShot(s) { scene.remove(s.g); const i = shots.indexOf(s); if (i < 0) return; shots.splice(i, 1); burst(s.g.position, 0xff4a2f, 8, 1.8, .05); S.score += 10; sfx.hit(); }
function gift() { const kind = S.hp < 60 || Math.random() < .5 ? 'heart' : 'bolt'; const g = MODELS.make(kind); g.scale.setScalar(.62); fwd.set(0, 0, -1).applyQuaternion(cam.quaternion); gifts.push({ kind, g, t: 0, a: Math.atan2(-fwd.x, -fwd.z) + .9, dir: -1 }); scene.add(g); }
function take(p) {
  const i = gifts.indexOf(p); if (i < 0) return; gifts.splice(i, 1); scene.remove(p.g); burst(p.g.position, p.kind === 'heart' ? 0xff4a2f : 0xffd130, 16); sfx.good();
  if (p.kind === 'heart') { S.hp = Math.min(100, S.hp + 25); pop(p.g.position, '體力 +25', 1); } else { S.rage = 8; pop(p.g.position, '連射加速', 1); }
}
function hurt(n, from) {
  if (S.mode !== 'play') return;
  S.hp = Math.max(0, S.hp - n); S.hurt = 1; S.shake = Math.max(S.shake, .22); S.combo = 0; sfx.hurt(); buzz([50, 30, 50]); hud();
  if (S.hp <= 0) over();
}

/* ---------- 每格更新 ---------- */
function update(dt) {
  S.t += dt; S.cool = Math.max(0, S.cool - dt); S.rage = Math.max(0, S.rage - dt);
  if (S.comboT > 0 && (S.comboT -= dt) <= 0) { S.combo = 0; hud(); }
  if (S.load > 0 && (S.load -= dt) <= 0) { S.load = 0; S.ammo[S.gun] = GUNS[S.gun].mag; sfx.load(); hud(); }
  if (S.firing) shoot();

  if (S.rest > 0) { if ((S.rest -= dt) <= 0) nextWave(); }
  else if (S.queue.length) { if ((S.spawnT -= dt) <= 0 && foes.length < Math.min(8, 3 + S.wave * .6)) { spawn(S.queue.shift()); S.spawnT = Math.max(.55, 1.7 - S.wave * .1); } }
  else if (!foes.length) { S.rest = 2.6; S.hp = Math.min(100, S.hp + 15); if (S.wave) { say('清空！', '體力 +15'); sfx.good(); } S.ammo = GUNS.map(g => g.mag); S.load = 0; hud(); }
  if ((S.giftT -= dt) <= 0) { S.giftT = rnd(16, 24); gift(); }

  for (const f of foes) {
    if (f.dead) continue; const c = f.c; f.t += dt; f.born = Math.min(1, f.born + dt * 1.8);
    if (f.r > f.goal) f.r = Math.max(f.goal, f.r - c.speed * dt * (f.born < 1 ? .3 : 1));
    if (c.bite) { f.a += Math.sin(f.t * 3 + f.seed) * dt * .55 * Math.min(1, f.r / 3); f.e += (0 - f.e) * dt * .35 + Math.cos(f.t * 4 + f.seed) * dt * .3; if (f.r < .85) { hurt(c.bite); f.dead = true; scene.remove(f.g); burst(f.pos, c.col, 14); continue; } }
    else {
      f.a += f.dirn * dt * (f.kind === 'boss' ? .07 : .13) * (1 + Math.sin(f.t + f.seed)); if (Math.random() < dt * .15) f.dirn *= -1; f.e = clamp(f.e + Math.cos(f.t * 1.4 + f.seed) * dt * .07, -.25, .65);
      const rageK = f.kind === 'boss' && f.hp < f.max * .5 ? 1.7 : 1;
      if (f.kind === 'shell') { const ph = (f.t + f.seed) % 4.6; f.g.open += ((ph > 2.3 ? 1 : 0) - f.g.open) * Math.min(1, dt * 9); f.fire -= dt; if (ph > 3 && f.fire <= 0) { f.fire = 4; [-.5, 0, .5].forEach(x => spit(f, x)); } }
      else if ((f.fire -= dt * rageK) <= 0 && f.r <= f.goal + .6) {
        f.fire = c.fire * rnd(.8, 1.3) * (S.wave === 1 ? 1.5 : 1);
        if (f.kind === 'boss') { f.n = (f.n || 0) + 1; for (let i = -2; i <= 2; i++) spit(f, i * .55, Math.abs(i) * .15, 2.4); if (f.n % 3 === 0 && foes.length < 6) spawn('bat', f); } else spit(f);
      }
    }
    dirOf(f.a, f.e, f.r, f.pos); f.pos.y += Math.sin(f.t * 2.4 + f.seed) * .07;
    f.flash -= dt; f.squash = Math.max(0, (f.squash || 0) - dt * 5); pose(f, f.t + f.seed);
  }
  for (let i = foes.length; i--;) if (foes[i].dead) foes.splice(i, 1);
  for (let i = shots.length; i--;) { const s = shots[i]; s.t += dt; s.g.position.addScaledVector(s.v, dt); s.g.lookAt(0, 0, 0); s.g.scale.setScalar(1 + Math.sin(s.t * 18) * .12); const d = s.g.position.length(); if (d < .5 || s.t > 9) { scene.remove(s.g); shots.splice(i, 1); if (d < .5) hurt(8); } }
  for (let i = gifts.length; i--;) { const p = gifts[i]; p.t += dt; dirOf(p.a + p.dir * p.t * .22, .22 + Math.sin(p.t * 2) * .06, 2.8, p.g.position); p.g.lookAt(0, 0, 0); p.g.rotateY(Math.sin(p.t * 3) * .6); if (p.t > 9) { scene.remove(p.g); gifts.splice(i, 1); } }
}
function pose(f, t) {
  const q = f.squash || 0, b = Math.max(.001, f.born < 1 ? 1 - Math.pow(1 - f.born, 3) * Math.cos(f.born * 9) : 1) * f.scale;
  f.g.position.copy(f.pos); f.g.lookAt(0, 0, 0); f.g.rotateZ(Math.sin(t * 1.7) * .12); f.g.anim?.(t);
  f.g.scale.set(b * (1 + q * .16 + Math.sin(t * 5) * .025), b * (1 - q * .16 - Math.sin(t * 5) * .025), b);
  f.g.mat.emissive.setHex(f.flash > 0 ? 0xffffff : 0); f.g.mat.emissiveIntensity = .75;
}
let crossT = 0;
function fx(dt) {
  const M = fx.m ||= new T.Matrix4(); 
  for (let i = 0; i < MAXP; i++) { const b = bits[i]; if (b.life <= 0) continue; b.life -= dt; b.v.y -= 5 * dt; b.p.addScaledVector(b.v, dt); const s = Math.max(0, b.life / b.max) * b.s; M.makeScale(s, s, s).setPosition(b.p); dots.setMatrixAt(i, M); }
  dots.instanceMatrix.needsUpdate = true;
  for (const m of beams) if (m.visible) { m.life -= dt; const k = Math.max(0, m.life / m.max); m.material.opacity = k; m.scale.x = m.scale.y = m.w * k; if (!k) m.visible = false; }
  for (let i = rifts.length; i--;) { const r = rifts[i]; r.t += dt; const s = Math.sin(Math.min(1, r.t / 1.5) * Math.PI) * r.size; r.scale.setScalar(Math.max(.001, s)); r.children.forEach((c, j) => c.rotation.z = r.t * (j % 2 ? -2 : 1.6)); if (r.t > 1.5) { scene.remove(r); rifts.splice(i, 1); } }
  S.kick *= Math.exp(-dt * 13); S.hurt = Math.max(0, S.hurt - dt * 2.2); S.shake *= Math.exp(-dt * 7);
  const G = GUNS[S.gun], dip = S.load > 0 ? Math.sin(clamp(1 - S.load / G.reload, 0, 1) * Math.PI) : 0;
  rig.position.set(Math.sin(S.t * 1.6) * .003, -.172 - dip * .1 + S.kick * .06, -.42 + S.kick * .7); rig.rotation.set(.2 + S.kick * 2 - dip * .9, 0, dip * .5);
  if (flash.visible && (flash.t -= dt) <= 0) flash.visible = false;
  if (crossT > 0 && (crossT -= dt) <= 0) $('cross').className = '';
  $('cross').style.setProperty('--g', 8 + G.spread * 380 + S.kick * 150 + 'px');
  $('hurt').style.opacity = Math.max(S.hurt, S.hp < 30 ? .35 + Math.sin(S.t * 6) * .15 : 0);
  if (!calm && S.shake > .005) { cam.rotateZ(rnd(-1, 1) * S.shake * .08); cam.rotateX(rnd(-1, 1) * S.shake * .05); }
}

/* ---------- 介面 ---------- */
function drawGuns() { $('guns').innerHTML = GUNS.map((g, i) => `<button data-i="${i}" class="${i === S.gun ? 'on' : ''}" ${!S.vs && (g.wave || 0) > S.wave ? 'disabled' : ''}>${g.name}</button>`).join(''); if (!S.vs && S.wave < 2) $('guns').innerHTML = ''; MODELS.guns.forEach((g, i) => g.visible = i === S.gun); }
function hud() {
  $('score').textContent = S.score.toLocaleString(); $('hpBar').style.transform = `scaleX(${S.hp / 100})`; $('hpTxt').textContent = Math.ceil(S.hp);
  const m = Math.min(5, 1 + Math.floor(S.combo / 4)); $('combo').textContent = S.combo > 1 ? `連擊 ${S.combo}${m > 1 ? `　×${m}` : ''}` : '';
  $('ammo').textContent = S.load > 0 ? '…' : S.ammo[S.gun]; $('bReload').className = S.ammo[S.gun] <= GUNS[S.gun].mag * .25 ? 'low' : '';
}
let msgT; function say(a, b = '') { const m = $('msg'); m.textContent = a; if (b) { const s = document.createElement('small'); s.textContent = b; m.append(s); } m.classList.add('on'); clearTimeout(msgT); msgT = setTimeout(() => m.classList.remove('on'), 2300); }
const pops = Array.from({ length: 8 }, () => $('pops').appendChild(document.createElement('span'))); let popAt = 0;
function pop(p, text, crit) {
  tmp.copy(p).project(cam); if (tmp.z > 1) return; const el = pops[popAt++ % 8], x = (tmp.x + 1) / 2 * innerWidth, y = (1 - tmp.y) / 2 * innerHeight; el.textContent = text; el.className = crit ? 'c' : '';
  el.animate([{ opacity: 1, transform: `translate(${x}px,${y}px) translate(-50%,-50%) scale(.5)` }, { opacity: 1, transform: `translate(${x}px,${y - 26}px) translate(-50%,-50%) scale(1.1)`, offset: .25 }, { opacity: 0, transform: `translate(${x}px,${y - 70}px) translate(-50%,-50%) scale(1)` }], { duration: 850, easing: 'ease-out' });
}
const arrows = Array.from({ length: 5 }, () => $('arrows').appendChild(document.createElement('b'))), rc = $('radar').getContext('2d');
function pointers() {
  let n = 0; const inv = q0.copy(cam.quaternion).invert(), th = Math.tan(cam.fov * Math.PI / 360), rx = Math.min(innerWidth * .38, 260), ry = Math.min(innerHeight * .24, 200);
  const vs = S.vs ? game.vs.marks() : null, list = vs ? vs.warn : [...shots.map(s => s.g.position), ...foes.map(f => f.pos)];
  for (const p of list) { if (n >= 5) break; tmp.copy(p).applyQuaternion(inv); const off = tmp.z > -.05 || Math.abs(tmp.x / -tmp.z) > th * cam.aspect * 1.05 || Math.abs(tmp.y / -tmp.z) > th * 1.05; if (!off) continue; const a = tmp.z > 0 ? Math.atan2(-tmp.y * .3, tmp.x) : Math.atan2(-tmp.y, tmp.x), el = arrows[n++]; el.style.display = ''; el.style.transform = `translate(${Math.cos(a) * rx}px,${Math.sin(a) * ry}px) rotate(${a}rad)`; }
  for (; n < 5; n++) arrows[n].style.display = 'none';
  // 雷達：上方永遠是目前面向
  fwd.set(0, 0, -1).applyQuaternion(cam.quaternion); const yaw = Math.atan2(-fwd.x, -fwd.z), R = 92, h = Math.atan(th * cam.aspect);
  rc.clearRect(0, 0, 184, 184); rc.fillStyle = '#1c1226'; rc.beginPath(); rc.arc(R, R, 90, 0, 7); rc.fill();
  rc.fillStyle = '#5a4470'; rc.beginPath(); rc.moveTo(R, R); rc.arc(R, R, 82, -Math.PI / 2 - h, -Math.PI / 2 + h); rc.fill();
  const dot = (p, col, s) => { const a = Math.atan2(-p.x, -p.z) - yaw, r = Math.min(1, Math.hypot(p.x, p.z) / 7.5) * 78; rc.fillStyle = col; rc.beginPath(); rc.arc(R - Math.sin(a) * r, R - Math.cos(a) * r, s, 0, 7); rc.fill(); };
  shots.forEach(s => dot(s.g.position, '#ff4a2f', 5)); gifts.forEach(p => dot(p.g.position, '#fffaf0', 7)); foes.forEach(f => dot(f.pos, '#ffd130', f.kind === 'boss' ? 14 : 9));
  if (vs) { vs.walls.forEach(p => dot(p, '#8a7699', p.r * 14)); vs.seen.forEach(p => dot(p.pos, p.css, 10)); }
  rc.fillStyle = '#fffaf0'; rc.beginPath(); rc.moveTo(R, R - 11); rc.lineTo(R + 8, R + 8); rc.lineTo(R - 8, R + 8); rc.fill();
  if (S.boss) $('bossBar').style.transform = `scaleX(${Math.max(0, S.boss.hp / S.boss.max)})`;
}

/* ---------- 開始畫面的外星人 ---------- */
const cast = [['boss', 0, -.25, -5.2, 1.05], ['eye', -.62, .5, -3.7, 1], ['bat', .72, .62, -3.6, 1.25], ['jelly', .72, -.72, -3.4, .8], ['shell', -.74, -.72, -3.5, .8]].map(([k, x, y, z, s]) => { const g = MODELS.make(k); g.home = V(x, y, z); g.k = s; scene.add(g); return g; });
function menuPose(t) {
  const port = cam.aspect < 1;
  cast.forEach((g, i) => { g.visible = S.mode === 'menu'; if (!g.visible) return; const h = g.home; g.position.set(h.x * (port ? clamp(cam.aspect / .46, .9, 1.5) : 1.5) + (port ? 0 : 1.5), h.y * (port ? .82 : .8) + (port ? .3 : 0) + Math.sin(t * 1.6 + i * 2) * .06, h.z); g.scale.setScalar(g.k * (port ? 1 : 1.15)); g.lookAt(0, 0, 0); g.rotateZ(Math.sin(t * 1.3 + i) * .1); if (g.open !== undefined) g.open = .5 + Math.sin(t * 1.2) * .5; g.anim?.(t); });
  rig.visible = S.mode !== 'menu' && S.mode !== 'lobby' && !S.down; dots.visible = S.mode !== 'menu';
}

/* ---------- 流程 ---------- */
const show = m => { S.mode = m; document.body.classList.toggle('menu', m === 'menu'); $('hud').hidden = m === 'lobby'; $('pause').hidden = m !== 'pause'; $('over').hidden = m !== 'over'; $('lobby').hidden = m !== 'lobby'; S.firing = false; $('bFire').classList.remove('on'); };
const VIDEO = { facingMode: { ideal: 'environment' }, width: { ideal: 1280 }, height: { ideal: 720 } };
let stream, camOn = false, blocked = false, lock, perms = null, granted = false;
Promise.resolve(window.claude?.use?.('permissions')).then(async p => { if (!p) return; perms = p; try { blocked = await p.state('camera') === 'unavailable'; granted = await p.state('camera') === 'granted' && await p.state('motion') === 'granted'; } catch {} }).catch(() => {});
try { if (sessionStorage.getItem('arfps.resume') === '1') { sessionStorage.removeItem('arfps.resume'); $('tip').textContent = '權限已開啟，再按一次就開始。'; } } catch {}

async function openCam() {
  if (blocked) return '這個 App 內不能用相機，請用手機的 Safari 或 Chrome 開啟連結';
  if (!navigator.mediaDevices?.getUserMedia) return '這個瀏覽器不能用相機，請改用 Safari 或 Chrome 開啟';
  try {
    stream = await navigator.mediaDevices.getUserMedia({ audio: false, video: VIDEO });
    $('cam').srcObject = stream; await $('cam').play().catch(() => {}); camOn = true; return '';
  } catch (e) { camOn = false; return e.name === 'NotFoundError' ? '找不到相機，先用虛擬場景玩' : '沒有相機權限，先用虛擬場景玩。要開 AR 請到瀏覽器設定允許相機'; }
}
function closeCam() { stream?.getTracks().forEach(t => t.stop()); stream = null; camOn = false; }
const wait = ms => new Promise(r => setTimeout(r, ms));
let busy = false;
// 取得相機與方向權限。回傳 null 表示要使用者再按一次；否則回傳提示文字。
async function prepare(useCam, resume = '1') {
  if (busy) return null; busy = true; audioOn();
  try {
    if (useCam && perms && !granted && !blocked) { // 內嵌頁面：允許後會自動重新載入
      try { sessionStorage.setItem('arfps.resume', resume); } catch {}
      try { await Promise.race([perms.request(['camera', 'motion']), wait(60000)]); } catch {}
      granted = true; await wait(400); try { sessionStorage.removeItem('arfps.resume'); } catch {}
      if (window.DeviceOrientationEvent?.requestPermission) { $('tip').textContent = '再按一次就開始。'; return null; } // iOS 的方向權限需要一次新的點擊
    }
    const DM = window.DeviceMotionEvent, DO = window.DeviceOrientationEvent, ask = DO?.requestPermission ? DO : DM?.requestPermission ? DM : null;
    const mp = ask ? ask.requestPermission().catch(() => 'denied') : null; // iOS 必須在點擊當下呼叫
    $('bStart').textContent = '準備中…';
    await mp; const err = !useCam ? '' : stream?.active ? '' : await openCam();
    try { lock = await navigator.wakeLock?.request('screen'); } catch {}
    for (let i = 0; i < 10 && !look.motion; i++) await wait(100);
    return { cam: !err, text: [err, look.motion ? '' : '讀不到手機方向，請用手指拖曳畫面轉動視角'].filter(Boolean).join('。') };
  } finally { busy = false; $('bStart').textContent = '開啟相機，開始'; }
}
async function start(useCam) { const r = await prepare(useCam); if (!r) return; begin(); if (r.text) say(r.cam ? '拖曳瞄準' : '虛擬場景', r.text); }
function backdrop() { document.body.classList.toggle('live', camOn); document.body.classList.toggle('nocam', !camOn); room.visible = !camOn; }
function begin() { S.vs = false; look.face = 0; backdrop(); look.need = true; look.drag.x = look.drag.y = 0; reset(); show('play'); if (look.motion) cam.quaternion.copy(look.q); }
function home() { if (S.vs) game.vs.leave(); S.vs = S.down = false; closeCam(); reset(); show('menu'); document.body.classList.remove('live', 'nocam'); room.visible = false; $('boss').classList.remove('on'); try { lock?.release(); } catch {} }
function over() {
  show('over'); sfx.end(); $('boss').classList.remove('on'); const rec = S.score > best; if (rec) { best = S.score; store.set('best', best); $('best').textContent = best.toLocaleString(); }
  $('oTitle').textContent = rec ? '新紀錄！' : '你家淪陷了'; $('oScore').textContent = S.score.toLocaleString(); $('oWave').textContent = `第 ${S.wave} 波`; $('oKill').textContent = S.kills; $('oAcc').textContent = Math.round(S.hit / Math.max(1, S.fired) * 100) + '%';
}
const pause = () => { if (S.mode === 'play') show('pause'); };
$('bStart').onclick = () => start(true); $('bNoCam').onclick = () => start(false);
$('bPause').onclick = pause; $('bCenter').onclick = recenter; $('bQuit').onclick = $('bHome').onclick = home;
$('bResume').onclick = async () => { audioOn(); if (camOn && !stream?.active) await openCam(); $('cam').play().catch(() => {}); show('play'); };
$('bAgain').onclick = () => { audioOn(); begin(); };
const muteTxt = () => $('bMute').textContent = '聲音：' + (muted ? '關' : '開'); muteTxt();
$('bMute').onclick = () => { muted = !muted; store.set('mute', muted); audioOn(); muteTxt(); };
document.addEventListener('visibilitychange', () => { if (document.hidden) pause(); if (S.vs) game.vs.away(document.hidden); });

const hold = on => e => { e.preventDefault(); if (on && S.mode !== 'play') return; S.firing = on; $('bFire').classList.toggle('on', on); if (on) { try { $('bFire').setPointerCapture(e.pointerId); } catch {} } };
$('bFire').addEventListener('pointerdown', hold(true)); for (const n of ['pointerup', 'pointercancel', 'lostpointercapture']) $('bFire').addEventListener(n, hold(false));
$('bReload').addEventListener('pointerdown', () => S.mode === 'play' && reload());
$('guns').addEventListener('pointerdown', e => { const b = e.target.closest('button'); if (b && S.mode === 'play') swap(+b.dataset.i); });
// 畫面其他地方：有陀螺儀時按住即開火，沒有時拖曳轉視角
const drag = new Map();
$('look').addEventListener('pointerdown', e => { if (S.mode !== 'play') return; if (look.motion) { S.firing = true; } else { drag.set(e.pointerId, [e.clientX, e.clientY]); } try { $('look').setPointerCapture(e.pointerId); } catch {} });
$('look').addEventListener('pointermove', e => { const p = drag.get(e.pointerId); if (!p) return; const k = 1.5 * cam.fov * Math.PI / 180 / innerHeight; look.drag.x += (e.clientX - p[0]) * k; look.drag.y = clamp(look.drag.y + (e.clientY - p[1]) * k, -1.4, 1.4); p[0] = e.clientX; p[1] = e.clientY; });
for (const n of ['pointerup', 'pointercancel']) $('look').addEventListener(n, e => { drag.delete(e.pointerId); if (look.motion) S.firing = false; });
addEventListener('keydown', e => { if (S.mode !== 'play') return; if (e.code === 'Space') { e.preventDefault(); S.firing = true; } else if (e.key === 'r') reload(); else if (e.key === 'Escape') pause(); else if (GUNS[e.key - 1] && (S.vs || (GUNS[e.key - 1].wave || 0) <= S.wave)) swap(e.key - 1); });
addEventListener('keyup', e => { if (e.code === 'Space') S.firing = false; });
for (const n of ['contextmenu', 'gesturestart', 'dblclick']) document.addEventListener(n, e => e.preventDefault());

function size() { const w = innerWidth, h = innerHeight; gl.setSize(w, h, false); cam.aspect = w / h; cam.fov = w < h ? 62 : 44; cam.updateProjectionMatrix(); }
addEventListener('resize', size); size();
let last = performance.now();
function frame(dt) { aim(dt); if (S.vs) game.vs.update(dt); else if (S.mode === 'play') { update(dt); if (S.mode === 'play') { hudT = (hudT + 1) % 6; if (!hudT) hud(); } } fx(S.mode === 'pause' ? 0 : dt); menuPose(performance.now() / 1000); if (S.mode !== 'menu') pointers(); gl.render(scene, cam); }
let hudT = 0;
reset(); show('menu');
const loop = now => { const dt = Math.min(.05, (now - last) / 1000); last = now; if (!game.hold) frame(dt); requestAnimationFrame(loop); };
const game = window.game = { kit: { $, V, rnd, clamp, store, scene, room, cam, look, beam, burst, sfx, buzz, tone, say, hud, drawGuns, show, reset, home, prepare, backdrop, along, recenter, GUNS, pops, VIDEO, stream: () => stream }, S, foes, shots, gifts, rifts, look, cam, frame, spawn, shoot, nextWave, hold: false };
requestAnimationFrame(loop);
}
