// 卡通造型：每個角色的零件合併成一個帶頂點色的幾何體，再加一層外擴的墨線。
const MODELS = (() => {
  const T = THREE, INK = 0x1c1226;
  const ramp = new T.DataTexture(new Uint8Array([120,120,120,255, 200,200,200,255, 255,255,255,255]), 3, 1);
  ramp.minFilter = ramp.magFilter = T.NearestFilter; ramp.needsUpdate = true;

  const ball = (r, d = 20) => new T.SphereGeometry(r, d, Math.round(d * .7));
  const box = (x, y, z) => new T.BoxGeometry(x, y, z);
  const cone = (r, h, s = 10) => new T.ConeGeometry(r, h, s);
  const tube = (a, b, h, s = 14) => new T.CylinderGeometry(a, b, h, s);

  // part: [geometry, color, [x,y,z], [rx,ry,rz], [sx,sy,sz], 不要墨線]
  function merge(parts) {
    const P = [], N = [], C = [], O = [], I = [];
    for (const [g, color, p = [0,0,0], r = [0,0,0], s = [1,1,1], flat] of parts) {
      g.applyMatrix4(new T.Matrix4().compose(new T.Vector3(...p), new T.Quaternion().setFromEuler(new T.Euler(...r)), new T.Vector3(...s)));
      const pos = g.attributes.position, nor = g.attributes.normal, c = new T.Color(color), base = P.length / 3, sum = {};
      const key = i => [pos.getX(i), pos.getY(i), pos.getZ(i)].map(v => Math.round(v * 2000)).join();
      for (let i = 0; i < pos.count; i++) { const k = key(i), a = sum[k] ||= [0,0,0]; a[0] += nor.getX(i); a[1] += nor.getY(i); a[2] += nor.getZ(i); }
      for (let i = 0; i < pos.count; i++) {
        P.push(pos.getX(i), pos.getY(i), pos.getZ(i)); N.push(nor.getX(i), nor.getY(i), nor.getZ(i)); C.push(c.r, c.g, c.b);
        const a = sum[key(i)], l = flat ? Infinity : Math.hypot(...a) || 1; O.push(a[0] / l, a[1] / l, a[2] / l);
      }
      const ix = g.index; for (let i = 0; i < (ix ? ix.count : pos.count); i++) I.push(base + (ix ? ix.getX(i) : i));
    }
    const m = new T.BufferGeometry(), f = a => new T.Float32BufferAttribute(a, 3);
    m.setAttribute('position', f(P)); m.setAttribute('normal', f(N)); m.setAttribute('color', f(C)); m.setAttribute('hull', f(O)); m.setIndex(I);
    return m;
  }
  const lines = {};
  function line(w) {
    if (lines[w]) return lines[w];
    const m = new T.MeshBasicMaterial({ color: INK, side: T.BackSide });
    m.onBeforeCompile = s => { s.vertexShader = 'attribute vec3 hull;\n' + s.vertexShader.replace('#include <begin_vertex>', `vec3 transformed = position + hull * ${w.toFixed(4)};`); };
    m.customProgramCacheKey = () => 'line' + w;
    return lines[w] = m;
  }
  function mesh(geo, mat, w = .025) { const m = new T.Mesh(geo, mat); m.add(new T.Mesh(geo, line(w))); return m; }
  const toon = () => new T.MeshToonMaterial({ vertexColors: true, gradientMap: ramp });

  // 眼睛朝 +Z（永遠看著玩家）
  const eye = (r, x, y, z, iris = 0x1c1226, lid) => [
    [ball(r), 0xfffaf0, [x, y, z], [0,0,0], [1,1,.6]],
    [ball(r * .55, 14), iris, [x, y, z + r * .42], [0,0,0], [1,1,.5], 1],
    [ball(r * .17, 8), 0xffffff, [x + r * .2, y + r * .24, z + r * .7], [0,0,0], [1,1,.4], 1],
    ...(lid ? [[box(r * 2.1, r * .34, r * .5), lid, [x, y + r * .82, z + r * .3], [.2,0,x > 0 ? .3 : x < 0 ? -.3 : 0]]] : [])];
  const G = {};
  const geo = (k, f) => G[k] ||= merge(f());

  const build = {
    eye(m) {
      const g = new T.Group();
      g.add(mesh(geo('eye', () => [
        [ball(.34, 24), 0x22b8a7], ...eye(.22, 0, .03, .22, 0xff4a2f),
        [tube(.02, .03, .2, 8), 0x22b8a7, [-.14, .38, 0], [0,0,.35]], [ball(.065, 10), 0xffd130, [-.19, .5, 0]],
        [tube(.02, .03, .2, 8), 0x22b8a7, [.14, .38, 0], [0,0,-.35]], [ball(.065, 10), 0xffd130, [.19, .5, 0]],
        [cone(.09, .26), 0x178c80, [-.17, -.33, 0], [Math.PI,0,-.25]], [cone(.09, .32), 0x178c80, [0, -.4, 0], [Math.PI,0,0]], [cone(.09, .26), 0x178c80, [.17, -.33, 0], [Math.PI,0,.25]],
      ]), m));
      return g;
    },
    bat(m) {
      const g = new T.Group();
      g.add(mesh(geo('bat', () => [
        [ball(.21, 18), 0xff5fa2], ...eye(.085, -.085, .05, .15, INK, 0xc93277), ...eye(.085, .085, .05, .15, INK, 0xc93277),
        [cone(.07, .2), 0xc93277, [-.13, .23, 0], [0,0,.4]], [cone(.07, .2), 0xc93277, [.13, .23, 0], [0,0,-.4]],
        [cone(.026, .08, 6), 0xffffff, [-.05, -.1, .19], [Math.PI,0,0]], [cone(.026, .08, 6), 0xffffff, [.05, -.1, .19], [Math.PI,0,0]],
      ]), m));
      const wing = () => geo('wing', () => [[cone(.17, .42, 4), 0x8a2ad0, [.22, 0, 0], [0,0,-Math.PI / 2], [1,1,.2]], [cone(.1, .26, 4), 0x8a2ad0, [.2, -.11, 0], [0,0,-2.2], [1,1,.2]]]);
      const a = mesh(wing(), m), b = mesh(wing(), m), l = new T.Group(), r = new T.Group();
      l.position.x = -.14; l.rotation.y = Math.PI; r.position.x = .14; l.add(a); r.add(b); g.add(l, r);
      g.anim = t => { a.rotation.z = b.rotation.z = Math.sin(t * 22) * .7; };
      return g;
    },
    jelly(m) {
      const g = new T.Group();
      g.add(mesh(geo('jelly', () => [
        [ball(.36, 24), 0x9adf2f, [0,0,0], [0,0,0], [1,.86,1]], [ball(.2, 14), 0x9adf2f, [-.24, -.2, .05]], [ball(.18, 14), 0x9adf2f, [.25, -.2, .02]], [ball(.17, 14), 0x9adf2f, [.02, -.25, .1]],
        ...eye(.1, -.13, .08, .29), ...eye(.13, .12, .11, .27), [ball(.09, 12), 0x5a1030, [0, -.09, .32], [0,0,0], [1.3,.7,.4], 1],
      ]), m));
      return g;
    },
    shell(m) {
      const g = new T.Group();
      g.add(mesh(geo('shellIn', () => [[ball(.3, 20), 0xffc9a0], ...eye(.2, 0, 0, .2, 0x8a2ad0)]), m));
      const half = () => geo('shellTop', () => [
        [new T.SphereGeometry(.42, 20, 8, 0, Math.PI * 2, 0, Math.PI / 2), 0xff8a1f], [tube(.44, .44, .07, 20), 0xc95a08, [0, .02, 0]],
        [cone(.09, .22), 0xfffaf0, [0, .48, 0]], [cone(.07, .18), 0xfffaf0, [-.27, .36, .05], [0,0,.7]], [cone(.07, .18), 0xfffaf0, [.27, .36, .05], [0,0,-.7]]]);
      const up = new T.Group(), dn = new T.Group(), a = mesh(half(), m), b = mesh(half(), m);
      a.position.z = b.position.z = .3; up.position.z = dn.position.z = -.3; b.rotation.z = Math.PI; up.add(a); dn.add(b); g.add(up, dn);
      g.open = 0; g.anim = () => { up.rotation.x = -g.open * .6; dn.rotation.x = g.open * .45; };
      return g;
    },
    boss(m) {
      const g = new T.Group();
      g.add(mesh(geo('boss', () => [
        [ball(.8, 30), 0x8a2ad0, [0, .25, 0], [0,0,0], [1,1.1,.95]], [ball(.62, 24), 0x8a2ad0, [0, -.4, 0]],
        ...eye(.4, 0, .22, .6, 0xff4a2f, 0x5b1690), ...eye(.14, -.52, .62, .5), ...eye(.14, .52, .62, .5),
        [ball(.2, 16), 0x3a0a28, [0, -.38, .55], [0,0,0], [1.6,.8,.5], 1],
        ...[-.2, -.07, .07, .2].map(x => [cone(.05, .14, 6), 0xffffff, [x, -.31, .66], [Math.PI,0,0]]),
        [cone(.12, .34), 0xffd130, [-.3, 1.13, 0], [0,0,.3]], [cone(.14, .46), 0xffd130, [0, 1.27, 0]], [cone(.12, .34), 0xffd130, [.3, 1.13, 0], [0,0,-.3]],
        [tube(.5, .54, .13, 18), 0xffd130, [0, 1, 0]],
      ]), m, .04));
      const arms = [];
      for (let i = 0; i < 6; i++) {
        const a = i / 5 * Math.PI - Math.PI, root = new T.Group(); let p = root;
        root.position.set(Math.cos(a) * .5, -.62, .1 - Math.sin(a) * .15); root.rotation.z = Math.cos(a) * .9;
        const segs = [root];
        for (let j = 0; j < 4; j++) {
          const r = .17 - j * .035, s = mesh(geo('arm' + j, () => [[ball(r, 14), 0x8a2ad0, [0, -.1, 0], [0,0,0], [1,1.45,1]], [ball(r * .5, 8), 0xff9ad0, [0, -.1, r * .8], [0,0,0], [1,1,.5], 1]]), m, .04);
          const n = new T.Group(); n.position.y = j ? -.22 : 0; n.add(s); p.add(n); segs.push(n); p = n;
        }
        arms.push(segs); g.add(root);
      }
      g.anim = t => arms.forEach((s, i) => { for (let j = 1; j < s.length; j++) { s[j].rotation.z = Math.sin(t * 2.2 + i * 1.3 - j * .8) * .32; s[j].rotation.x = Math.cos(t * 1.7 + i - j * .6) * .2; } });
      return g;
    },
    heart(m) {
      const g = new T.Group();
      g.add(mesh(geo('heart', () => [[ball(.13, 14), 0xff4a2f, [-.09, .06, 0]], [ball(.13, 14), 0xff4a2f, [.09, .06, 0]], [cone(.2, .28, 16), 0xff4a2f, [0, -.11, 0], [Math.PI,0,0], [1,1,.62]]]), m));
      return g;
    },
    bolt(m) {
      const g = new T.Group();
      g.add(mesh(geo('bolt', () => [[cone(.12, .34, 4), 0xffd130, [.03, .14, 0], [0,0,-.25], [1,1,.5]], [cone(.12, .34, 4), 0xffd130, [-.03, -.14, 0], [Math.PI,0,-.25], [1,1,.5]]]), m));
      return g;
    },
  };

  // 對戰角色：y=0 是眼睛高度，面向 +Z
  build.fighter = (m, col = 0xff4a2f) => {
    const g = new T.Group(), dark = new T.Color(col).multiplyScalar(.55).getHex();
    g.add(mesh(geo('fighter' + col, () => [
      [ball(.25, 22), col, [0, 0, 0]], [ball(.2, 20), 0x1c1226, [0, .01, .1], [0,0,0], [1,.72,.85], 1], [ball(.035, 8), 0xffffff, [.07, .06, .26], [0,0,0], [1,1,.4], 1],
      [tube(.02, .02, .16, 8), dark, [0, .31, 0]], [ball(.05, 10), 0xffd130, [0, .41, 0]],
      [tube(.2, .27, .5, 18), col, [0, -.52, 0]], [box(.3, .2, .06), 0xfffaf0, [0, -.45, .22]], [tube(.28, .28, .08, 18), dark, [0, -.78, 0]], [box(.32, .4, .16), dark, [0, -.48, -.25]],
      [ball(.11, 12), col, [-.3, -.36, 0]], [ball(.11, 12), col, [.3, -.36, 0]], [tube(.06, .07, .3, 10), dark, [.29, -.46, .15], [1.1,0,0]], [tube(.06, .07, .34, 10), dark, [-.2, -.46, .2], [1.2,0,.5]],
    ]), m, .022));
    const gun = mesh(geo('fgun', () => [[box(.1, .12, .34), 0xffd130, [.24, -.4, .4]], [tube(.03, .03, .2, 10), 0x5b5568, [.24, -.38, .64], [Math.PI / 2,0,0]]]), m, .018);
    const leg = () => mesh(geo('leg' + col, () => [[tube(.1, .09, .42, 12), dark, [0, -.21, 0]], [box(.17, .12, .27), 0xfffaf0, [0, -.44, .05]]]), m, .02), l = leg(), r = leg();
    l.position.set(-.13, -.84, 0); r.position.set(.13, -.84, 0); g.add(gun, l, r);
    g.walk = (t, k) => { l.rotation.x = Math.sin(t * 11) * k; r.rotation.x = -Math.sin(t * 11) * k; };
    return g;
  };

  const hand = [[ball(.034, 12), 0xffc9a0, [0, -.05, .09], [0,0,0], [1,1.1,1.2]], [tube(.034, .045, .16, 12), 0xff4a2f, [.012, -.1, .17], [.9,0,0]]];
  const guns = [
    () => [[box(.062, .075, .2), 0xffd130], [box(.05, .02, .16), 0x1c1226, [0, .046, 0]], [tube(.019, .019, .12), 0x5b5568, [0, .008, -.15], [Math.PI / 2,0,0]], [tube(.027, .027, .03), 0xff4a2f, [0, .008, -.2], [Math.PI / 2,0,0]], [box(.034, .11, .045), 0x5b5568, [0, -.08, -.03], [.15,0,0]], ...hand],
    () => [[tube(.028, .028, .3), 0x5b5568, [-.027, .012, -.07], [Math.PI / 2,0,0]], [tube(.028, .028, .3), 0x5b5568, [.027, .012, -.07], [Math.PI / 2,0,0]], [box(.1, .06, .1), 0xff8a1f, [0, -.035, -.1]], [box(.09, .085, .13), 0xc95a08, [0, -.005, .08]], ...hand],
    () => [[box(.06, .07, .2), 0xfffaf0, [0, 0, .02]], [box(.018, .035, .26), 0x8a2ad0, [-.024, .012, -.16]], [box(.018, .035, .26), 0x8a2ad0, [.024, .012, -.16]], [ball(.036, 14), 0x22b8a7, [0, .05, 0]], [tube(.034, .034, .02), 0x22b8a7, [0, .012, -.1], [Math.PI / 2,0,0]], [tube(.034, .034, .02), 0x22b8a7, [0, .012, -.19], [Math.PI / 2,0,0]], ...hand],
  ].map(f => { const m = toon(), g = mesh(merge(f()), m, .004); return g; });

  return { make(k, col) { const mat = toon(), g = build[k](mat, col); g.mat = mat; return g; }, guns, toon, line, merge, mesh, ball, tube, box };
})();
