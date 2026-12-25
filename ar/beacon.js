// 面對面對戰的「看見對方手機」：每支手機的閃光燈照隨機節奏明滅，並把節奏傳給房裡的人；
// 開槍的手機在相機畫面裡找明滅節奏相符的亮點。光被牆或家具擋住就看不到，自然打不到。
// 相機畫面只在這支手機上分析，不會傳出去。
{
const T = THREE, HOLD = [200, 330, 520]; // 每次亮或暗的毫秒數，長短差得多才不會和一般閃燈混淆；最快每秒 2.5 閃，低於光敏感的 3 閃
const LIT = 225, CELL = 8, SPAN = 3000, LAG = [-250, 400], FADE = 700;
const wait = ms => new Promise(r => setTimeout(r, ms));

/* ---------- 閃光燈 ---------- */
// track()：目前的相機軌；應該閃的時候 want() 回傳 true
function torch(track, want) {
  const me = { times: [], on: false, bad: false, over: false }; let fails = 0;
  const has = t => { try { const c = t.getCapabilities?.().torch; return Array.isArray(c) ? c.includes(true) : !!c; } catch { return false; } };
  async function set(on) {
    const t = track(); if (!t || t.readyState !== 'live') return false;
    // 連同解析度一起給，避免只給 torch 時相機換回預設解析度
    try { await Promise.race([t.applyConstraints({ ...me.size, advanced: [{ torch: on }] }), wait(1500).then(() => { throw 0; })]); } catch { if (++fails > 4) me.bad = true; return false; }
    fails = 0; me.bad = false; if (on !== me.on) { me.on = on; me.times.push(Math.round(performance.now())); if (me.times.length > 12) me.times.shift(); } return true;
  }
  me.able = () => has(track() || {});
  me.wire = () => [Math.round(performance.now()), me.on ? 1 : 0, ...me.times];
  me.stop = () => { me.over = true; };
  (async () => { while (!me.over) { const go = want(); if (go || me.on) await set(go && !me.on); await wait(go ? HOLD[Math.floor(Math.random() * 3)] : 60); } if (me.on) await set(false); })();
  return me;
}

/* ---------- 對方的節奏（換算成自己的時鐘） ---------- */
function timeline() { return { now: -1, off: Infinity, times: [], on: false, lag: null, lagAt: 0 }; }
function hear(tl, wire, at) {
  if (!Array.isArray(wire) || wire.length > 16 || !wire.every(Number.isFinite) || wire[0] === tl.now) return;
  if (wire[0] < tl.now) Object.assign(tl, timeline());
  // 取延遲最小的一次當時鐘差，慢慢放寬以免時鐘漂移
  tl.off = Math.min(tl.off + (tl.now < 0 ? 0 : (wire[0] - tl.now) * .001), at - wire[0]); tl.now = wire[0]; tl.on = !!wire[1]; tl.times = wire.slice(2);
}

/* ---------- 找亮點 ---------- */
// 回傳相對畫面中心的位置（像素）。太大片的亮區（窗戶、天花板燈）不算。
function blobs(px, w, h) {
  const cw = Math.floor(w / CELL), ch = Math.floor(h / CELL), hot = new Uint8Array(cw * ch), sum = new Float32Array(cw * ch * 3), out = [];
  for (let y = 0; y < ch * CELL; y++) for (let x = 0, i = y * w * 4; x < cw * CELL; x++, i += 4) {
    const l = (px[i] * 77 + px[i + 1] * 150 + px[i + 2] * 29) >> 8; if (l < LIT) continue;
    const c = (y >> 3) * cw + (x >> 3); hot[c] = 1; sum[c * 3]++; sum[c * 3 + 1] += x; sum[c * 3 + 2] += y;
  }
  const stack = [];
  for (let s = 0; s < hot.length; s++) if (hot[s]) {
    let n = 0, sx = 0, sy = 0, cells = 0; hot[s] = 0; stack.push(s);
    while (stack.length) { const c = stack.pop(), x = c % cw, y = (c / cw) | 0; cells++; n += sum[c * 3]; sx += sum[c * 3 + 1]; sy += sum[c * 3 + 2];
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { const X = x + dx, Y = y + dy, k = Y * cw + X; if (X >= 0 && Y >= 0 && X < cw && Y < ch && hot[k]) { hot[k] = 0; stack.push(k); } } }
    if (cells <= cw * ch * .12) out.push({ x: sx / n - w / 2, y: sy / n - h / 2, n });
  }
  return out.sort((a, b) => b.n - a.n).slice(0, 14);
}

/* ---------- 比對節奏 ---------- */
// 某個延遲下，亮點的明滅和節奏有多吻合（0 到 1）；資料不夠時回傳 null
function agree(seen, tl, lag, need) {
  const { times: tg, on: last } = tl, n = tg.length; let k = 0, on = 0, off = 0, a = 0, b = 0, first = -1, end = -1;
  for (const s of seen) {
    const t = s.t - tl.off - lag; if (t > tl.now || !n || t < tg[0]) continue; while (k < n - 1 && tg[k + 1] <= t) k++;
    if (t - tg[k] < 45 || (k < n - 1 && tg[k + 1] - t < 45)) continue; // 正在切換的瞬間不算
    if (first < 0) first = k; end = k; if ((n - 1 - k) % 2 ? !last : last) { on++; a += s.lit; } else { off++; b += s.lit; }
  }
  return on < 4 || off < 4 || end - first < need ? null : (a / on + 1 - b / off) / 2;
}
// 明滅長短固定的是燈飾，不是玩家
function regular(seen) {
  const runs = [[], []]; let from = null, n = 0;
  for (let i = 1; i < seen.length; i++) if (seen[i].lit !== seen[i - 1].lit) { if (from !== null) { runs[seen[i - 1].lit].push(seen[i].t - from); n++; } from = seen[i].t; }
  return n > 3 && runs.every(r => Math.max(...r) - Math.min(...r) < 85);
}
function best(seen, tl, from, to, need) { let r = null; for (let l = from; l <= to; l += 30) { const v = agree(seen, tl, l, need); if (v !== null && (!r || v > r.v)) r = { v, lag: l }; } return r; }

/* ---------- 相機端 ---------- */
function watcher(video) {
  const cv = document.createElement('canvas'), x = cv.getContext('2d', { willReadFrequently: true }), tracks = [], past = [], inv = new T.Quaternion(), v = new T.Vector3();
  let stamp = -1, judged = 0, f = 1000, half = 190, unit = 1;
  const local = (d, q) => { v.copy(d).applyQuaternion(inv.copy(q).invert()); return v.z > -.05 ? null : { x: v.x / -v.z * f, y: -v.y / -v.z * f }; };
  const w = {
    tracks, focal: () => f, reset() { tracks.length = past.length = 0; },
    // q：手機方向；own：自己的節奏；foes：Map(id -> 節奏)
    look(now, q, own, foes) {
      past.push({ t: now, q: q.clone() }); while (past.length > 2 && past[1].t < now - 60) past.shift(); // 相機畫面比陀螺儀晚約 60 毫秒
      if (video.readyState < 2 || video.currentTime === stamp || !video.videoWidth) return; stamp = video.currentTime;
      const vw = video.videoWidth, vh = video.videoHeight, long = Math.max(vw, vh), side = Math.min(vw, vh, Math.round(long * .3)), size = Math.min(384, side);
      if (cv.width !== size) cv.width = cv.height = size; unit = side / size; f = long * .78; half = side / 2 - 6;
      x.drawImage(video, (vw - side) / 2, (vh - side) / 2, side, side, 0, 0, size, size);
      w.feed(now, blobs(x.getImageData(0, 0, size, size).data, size, size).map(b => ({ x: b.x * unit, y: b.y * unit })), past[0].q, own, foes);
    },
    feed(now, spots, q, own, foes) {
      const free = new Set(spots), pairs = [], took = new Map();
      for (const t of tracks) {
        const p = t.p = local(t.dir, q); if (!p) continue;
        // 暗的時間越久，對方可能走得越遠，搜尋範圍跟著放大
        const gate = Math.min(130, 32 + (now - t.lit) * .22) * f / 1000;
        for (const s of spots) { const d = Math.hypot(s.x - p.x, s.y - p.y); if (d < gate) pairs.push([d, t, s]); }
      }
      pairs.sort((a, b) => a[0] - b[0]); for (const [, t, s] of pairs) if (!took.has(t) && free.has(s)) { took.set(t, s); free.delete(s); } // 最近的先配對，常亮的燈才不會被旁邊的閃光搶走
      for (const t of tracks) {
        const p = t.p, hit = took.get(t); if (!p) continue;
        if (hit) { t.lit = now; t.p = { x: hit.x, y: hit.y }; t.dir.set(hit.x / f, -hit.y / f, -1).normalize().applyQuaternion(q); }
        if (hit || Math.max(Math.abs(p.x), Math.abs(p.y)) < half) t.seen.push({ t: now, lit: hit ? 1 : 0 });
        while (t.seen.length && t.seen[0].t < now - SPAN) t.seen.shift();
      }
      for (let i = tracks.length; i--;) if (now - tracks[i].lit > 1500) tracks.splice(i, 1);
      for (const s of free) if (tracks.length < 16) tracks.push({ dir: new T.Vector3(s.x / f, -s.y / f, -1).normalize().applyQuaternion(q), p: { x: s.x, y: s.y }, lit: now, seen: [{ t: now, lit: 1 }], id: null, score: 0 });
      if (now - judged > 110) { judged = now; w.judge(now, own, foes); }
    },
    judge(now, own, foes) {
      for (const t of tracks) {
        const mine = best(t.seen, own, 0, 300, 2); let top = null; // 自己的閃光照到反光的東西，節奏會和自己相同
        for (const [id, tl] of foes) {
          const known = tl.lag !== null && now - tl.lagAt < 8000, r = known ? best(t.seen, tl, tl.lag - 60, tl.lag + 60, 3) : best(t.seen, tl, ...LAG, 5);
          if (r && (!top || r.v > top.v)) top = { ...r, id, tl, long: !known }; // 延遲只從長一點的比對學，避免越跟越偏
        }
        if (top && top.v >= (t.id === top.id ? .88 : .94) && (t.id === top.id || !regular(t.seen)) && !(mine && mine.v > top.v - .08)) { t.id = top.id; t.score = top.v; if (top.v > .97 && top.long) { top.tl.lag = top.lag; top.tl.lagAt = now; } }
        else { t.id = null; t.score = 0; }
      }
    },
    // 目前看得到的對手：最近一次該亮的時候真的有亮
    found(now) { const m = new Map(); for (const t of tracks) if (t.id && t.p && now - t.lit < FADE && !(m.get(t.id)?.score > t.score)) m.set(t.id, t); return m; },
    // 準星附近有還沒認出來、但正在明滅的亮點
    maybe: () => tracks.some(t => !t.id && t.p && Math.hypot(t.p.x, t.p.y) < f * .12 && t.seen.some(s => !s.lit) && t.seen.filter(s => s.lit).length > 3),
  };
  return w;
}
window.BEACON = { torch, timeline, hear, watcher, blobs };
}
