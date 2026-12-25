// 獨立網站用的連線層：玩家的手機直接互連（WebRTC），PeerJS 公用伺服器只負責牽線。
// 有人的網路不能直連時，改由公用 MQTT 伺服器轉送（和遊戲屋其他線上遊戲相同）。
// 介面和 claude.ai 的 room 相同：join(房號) -> { peers, presence, connected, onPeers, leave }
// 每個房號有 8 個座位（PeerJS id：alienar-房號-座位）。進房時坐第一個空位，再撥號給其他座位，彼此全部互連。
{
const SEATS = 8, QUIET = 5000, GIVE_UP = 45000, OPTIONS = window.peerOptions || {}, BROKERS = window.relayUrls || ['wss://broker.emqx.io:8084/mqtt', 'wss://broker.hivemq.com:8884/mqtt'];
window.siteRoom = window.claude ? null : {
  join(name, { fresh, onTrouble } = {}) {
    const code = name.slice(-4), uid = crypto.randomUUID().slice(0, 13), seatId = i => `alienar-${code}-${i}`;
    let peer, seat = -1, mine = {}, seq = 0, over = false, joined = false, online = false, lostAt = 0, tries = 0, retry;
    const conns = new Map(), people = new Map(), ends = []; // conns：連線 -> 狀態；people：玩家 uid -> 最新狀態
    const isOpen = c => c.open && c.dataChannel?.readyState === 'open';
    const topic = `playpage/alienar/${code}`, relays = []; let relayAt = 0;
    const relayOn = () => relays.some(r => r.connected);
    const relay = m => { const s = JSON.stringify(m); if (s.length < 4096) relays.forEach(r => { if (r.connected) r.publish(topic, s, { qos: 0 }); }); };
    const links = () => [...conns.keys()].filter(isOpen);

    return new Promise((ok, fail) => {
      const stop = err => { if (over) return; over = true; clearTimeout(retry); clearInterval(tick); document.removeEventListener('visibilitychange', wake); removeEventListener('online', wake); removeEventListener('pagehide', byeAll); bye(); byeRelay(); setTimeout(() => { peer?.destroy(); relays.forEach(r => r.end(true)); }, 150); if (!joined) fail(err); else if (err) ends.forEach(f => f(err)); };
      const bye = () => links().forEach(c => { try { c.send({ u: uid, bye: 1 }); } catch {} }), byeRelay = () => relay({ u: uid, bye: 1 }), byeAll = () => { bye(); byeRelay(); };
      const say = c => { try { if (c.dataChannel.bufferedAmount < 32768) c.send({ u: uid, q: seq, p: mine }); } catch {} };
      const api = {
        peers: () => { const now = Date.now(); return [{ peer: uid, sameTab: true, presence: mine }, ...[...people].filter(([, v]) => now - v.at < QUIET).map(([id, v]) => ({ peer: id, sameTab: false, presence: v.p }))]; },
        async presence(patch) { mine = { ...mine, ...patch }; seq++; links().forEach(say);
          // 所有人都有直連時只留心跳；有人連不上時提高到每秒 10 次
          const now = Date.now(), need = [...people.values()].some(v => now - v.at < QUIET && now - v.direct > 1500); if (now - relayAt >= (need ? 95 : 1800)) { relayAt = now; relay({ u: uid, q: seq, p: mine }); } },
        connected: () => online || relayOn() || links().length > 0, onPeers(_, onError) { if (onError) ends.push(onError); return () => {}; }, async leave() { stop(); },
      };
      const ready = () => { if (!joined && !over) { joined = true; ok(api); } };

      function hear(d, direct) {
        if (over || !d || typeof d !== 'object' || typeof d.u !== 'string' || d.u.length > 40 || d.u === uid) return;
        if (d.bye) return people.delete(d.u);
        if (!d.p || typeof d.p !== 'object' || !Number.isFinite(d.q)) return; const now = Date.now(), old = people.get(d.u);
        if (old) { old.at = now; if (direct) old.direct = now; if (d.q > old.q) { old.q = d.q; old.p = d.p; } }
        else if (people.size < 16) { people.set(d.u, { q: d.q, p: d.p, at: now, direct: direct ? now : 0 }); relayAt = 0; }
      }
      if (window.mqtt) for (const u of BROKERS) try {
        const r = mqtt.connect(u, { clientId: 'aar_' + uid, clean: true, connectTimeout: 6000, reconnectPeriod: 2500, keepalive: 20 }); relays.push(r);
        r.on('connect', () => { r.subscribe(topic); if (seq) relay({ u: uid, q: seq, p: mine }); if (failed) setTimeout(ready, 1500); });
        r.on('message', (_, b) => { if (b.length <= 4096) try { hear(JSON.parse(b.toString()), false); } catch {} }); r.on('error', () => {});
      } catch {}
      let failed = false; // 牽線伺服器連不上：只靠轉送也能玩
      const noSignal = () => { failed = true; if (relayOn()) return ready(); setTimeout(() => { if (!joined && !relayOn()) stop({ code: 'upstream_error' }); }, 6000); };

      function hold(c, toSeat) {
        const info = { seat: toSeat, born: Date.now(), at: 0 }; conns.set(c, info);
        c.on('open', () => { info.at = Date.now(); if (seq) say(c); settle(); });
        c.on('data', d => {
          info.at = Date.now(); hear(d, true);
        });
        const end = () => { if (!conns.delete(c)) return; settle(); if (info.at && !over && toSeat !== null) again.set(toSeat, { n: 0, next: Date.now() + 1500 }); };
        c.on('close', end); c.on('error', end);
      }
      const again = new Map(); // 斷線後要重撥的座位
      const dial = i => { if (i !== seat && ![...conns.values()].some(v => v.seat === i)) hold(peer.connect(seatId(i), { reliable: false, serialization: 'json' }), i); };
      const waiting = () => [...conns].filter(([c, v]) => v.seat !== null && !isOpen(c));
      const settle = () => { if (online && !waiting().length) ready(); };

      function sit(i) {
        if (over) return; if (i >= SEATS) return stop({ code: 'full' });
        const p = peer = new Peer(seatId(i), { debug: 0, ...OPTIONS }), slow = setTimeout(() => { if (p === peer && !online && !joined) noSignal(); }, 9000);
        p.on('open', () => { if (p !== peer || over) return p.destroy(); clearTimeout(slow); const first = seat !== i; seat = i; online = true; tries = 0; lostAt = 0; if (first) for (let j = 0; j < SEATS; j++) dial(j); setTimeout(ready, 4500); settle(); });
        p.on('connection', c => { if (p === peer && !over) hold(c, null); else c.close(); });
        p.on('disconnected', () => { if (p !== peer || over) return; online = false; later(); });
        p.on('error', e => {
          if (p !== peer || over) return;
          if (e.type === 'unavailable-id') { clearTimeout(slow); peer = null; p.destroy(); return fresh && !joined ? stop({ code: 'taken' }) : sit(i + 1); }
          if (e.type === 'peer-unavailable') { const j = +(/-(\d)$/.exec(String(e.message).trim())?.[1] ?? -1); for (const [c, v] of conns) if (v.seat === j && !isOpen(c)) { conns.delete(c); c.close(); } return settle(); }
          if (e.type === 'browser-incompatible') return noSignal();
          if (!joined && ['network', 'server-error', 'socket-error', 'socket-closed'].includes(e.type)) { clearTimeout(slow); if (!failed) noSignal(); }
        });
      }
      // 牽線伺服器斷了不影響已經連上的玩家，只要慢慢重連
      function later() { lostAt ||= Date.now(); clearTimeout(retry); retry = setTimeout(rejoin, Math.min(8000, 500 * 2 ** tries++)); }
      function rejoin() { if (over || online) return; if (!peer || peer.destroyed) { seat = -1; sit(0); } else if (peer.disconnected) peer.reconnect(); later(); }
      const wake = () => { if (document.visibilityState === 'visible' && !over && joined) { tries = 0; lostAt = online ? 0 : Date.now(); if (!online) rejoin(); } };
      document.addEventListener('visibilitychange', wake); addEventListener('online', wake); addEventListener('pagehide', byeAll);

      const tick = setInterval(() => {
        const now = Date.now(); if (document.visibilityState !== 'visible') return;
        for (const [c, v] of conns) {
          if (!isOpen(c) && now - v.born > 12000) { conns.delete(c); c.close(); if (v.seat !== null && !v.at && !relayOn()) onTrouble?.(); settle(); } // 找得到人但連不上，多半是網路擋住
          else if (v.at && now - v.at > 15000) c.close();
        }
        if (online) for (const [i, a] of again) if (now > a.next) { if (a.n++ > 6 || [...conns.values()].some(v => v.seat === i)) again.delete(i); else { a.next = now + 4000; dial(i); } }
        for (const [id, v] of people) if (now - v.at > 120000) people.delete(id);
        if (relayOn() && lostAt) lostAt = now;
        if (joined && lostAt && !links().length && now - lostAt > GIVE_UP) stop({ code: 'upstream_error' });
      }, 1000);
      sit(0);
    });
  },
};
}
