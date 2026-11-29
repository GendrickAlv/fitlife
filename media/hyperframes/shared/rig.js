/*
 * FitLife · rig vectorial 2D para demostraciones de ejercicios.
 *
 * Figura humana plana y neutral, sin rasgos faciales ni volumen. Cada
 * ejercicio define `window.FITLIFE_EXERCISE` con una función `pose(t)` que
 * devuelve las articulaciones en coordenadas del lienzo para el segundo `t`.
 * El dibujo depende solo de `t` (protocolo `hf-seek` de HyperFrames), así que
 * cada fotograma es determinista y el clip se puede volver a renderizar igual.
 *
 * Las zonas musculares se leen de `window.FITLIFE_MUSCLES`, que el script de
 * build genera a partir de `assets/exercises/catalog.json`: la ficha y el clip
 * comparten la misma fuente de verdad.
 */
(function () {
  'use strict';

  const C = {
    background: '#F6F8F4',
    floor: '#DCE2DB',
    figure: '#CFD7D3',
    figureFar: '#AFB9B4',
    outline: '#737C75',
    equipment: '#515B65',
    equipmentLight: '#8D969E',
    primary: '#8A5132',
    secondaryFill: '#EBCDB8',
    secondaryStripe: '#A8663F',
    region: '#3B6960',
  };

  const L = {
    headR: 22,
    neck: 14,
    torso: 100,
    upperArm: 62,
    forearm: 58,
    thigh: 84,
    shin: 80,
    foot: 30,
  };

  const W = {
    torso: 46,
    upperArm: 22,
    forearm: 18,
    thigh: 30,
    shin: 22,
    foot: 13,
    hand: 9,
  };

  // ---------- Geometría ----------
  const v = (x, y) => ({ x, y });
  const add = (a, b) => v(a.x + b.x, a.y + b.y);
  const sub = (a, b) => v(a.x - b.x, a.y - b.y);
  const mul = (a, k) => v(a.x * k, a.y * k);
  const len = (a) => Math.hypot(a.x, a.y);
  const norm = (a) => {
    const l = len(a) || 1;
    return v(a.x / l, a.y / l);
  };
  const lerp = (a, b, k) => a + (b - a) * k;
  const lerpV = (a, b, k) => v(lerp(a.x, b.x, k), lerp(a.y, b.y, k));
  const rad = (deg) => (deg * Math.PI) / 180;
  /** Punto a `length` desde `from` con ángulo en grados (0 = derecha, 90 = abajo). */
  const polar = (from, deg, length) =>
    v(from.x + Math.cos(rad(deg)) * length, from.y + Math.sin(rad(deg)) * length);

  /**
   * Cinemática inversa de dos huesos. Devuelve la articulación intermedia
   * (codo o rodilla) entre `a` y el objetivo `b`. `bend` = +1 o -1 elige el
   * lado hacia el que se dobla. Si el objetivo queda fuera de alcance, el
   * miembro se estira en esa dirección sin romperse.
   */
  function ik(a, b, l1, l2, bend) {
    const d = sub(b, a);
    const dist = Math.min(len(d), l1 + l2 - 0.001);
    const dir = norm(d);
    const cos = (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist);
    const angle = Math.acos(Math.max(-1, Math.min(1, cos)));
    const base = Math.atan2(dir.y, dir.x) + bend * angle;
    return v(a.x + Math.cos(base) * l1, a.y + Math.sin(base) * l1);
  }

  // ---------- Tiempo ----------
  const smooth = (k) => k * k * (3 - 2 * k);
  /**
   * Fase 0→1→0 de una repetición con pausas. `p` es 0..1 dentro del ciclo.
   * Partes: pausa arriba, bajada, pausa abajo, subida (fracciones del ciclo).
   */
  function rep(p, hold0 = 0.12, down = 0.38, hold1 = 0.1) {
    const up = 1 - hold0 - down - hold1;
    if (p < hold0) return 0;
    if (p < hold0 + down) return smooth((p - hold0) / down);
    if (p < hold0 + down + hold1) return 1;
    return 1 - smooth((p - hold0 - down - hold1) / up);
  }
  /** Fase dentro de un ciclo de `cycle` segundos. */
  const phase = (t, cycle) => (((t % cycle) + cycle) % cycle) / cycle;

  // ---------- Zonas musculares ----------
  // Para cada vista: segmento, rango a lo largo del hueso (0 = proximal),
  // desplazamiento hacia la cara anterior (+) o posterior (−) y grosor.
  const SIDE_ZONES = {
    chest: { seg: 'torso', from: 0.52, to: 0.9, off: 12, w: 18 },
    abs: { seg: 'torso', from: 0.12, to: 0.55, off: 14, w: 13 },
    obliques: { seg: 'torso', from: 0.18, to: 0.52, off: 2, w: 18 },
    lats: { seg: 'torso', from: 0.42, to: 0.82, off: -9, w: 20 },
    upper_back: { seg: 'torso', from: 0.74, to: 0.96, off: -12, w: 16 },
    lower_back: { seg: 'torso', from: 0.08, to: 0.38, off: -14, w: 13 },
    anterior_deltoid: { seg: 'upperArm', from: -0.02, to: 0.3, off: 5, w: 15 },
    lateral_deltoid: { seg: 'upperArm', from: -0.04, to: 0.28, off: 0, w: 18 },
    posterior_deltoid: { seg: 'upperArm', from: -0.02, to: 0.3, off: -5, w: 15 },
    biceps: { seg: 'upperArm', from: 0.3, to: 0.86, off: 5, w: 11 },
    triceps: { seg: 'upperArm', from: 0.26, to: 0.86, off: -5, w: 11 },
    forearms: { seg: 'forearm', from: 0.1, to: 0.62, off: 0, w: 13 },
    glutes: { seg: 'thigh', from: -0.12, to: 0.26, off: -9, w: 19 },
    hip_flexors: { seg: 'thigh', from: -0.06, to: 0.2, off: 9, w: 12 },
    quadriceps: { seg: 'thigh', from: 0.22, to: 0.86, off: 7, w: 15 },
    hamstrings: { seg: 'thigh', from: 0.3, to: 0.88, off: -7, w: 14 },
    adductors: { seg: 'thigh', from: 0.16, to: 0.62, off: 0, w: 10 },
    calves: { seg: 'shin', from: 0.1, to: 0.52, off: -6, w: 13 },
  };

  // En vista frontal solo se marcan zonas visibles desde delante.
  const FRONT_ZONES = {
    chest: { seg: 'torso', from: 0.66, to: 0.9, lateral: 13, w: 20, pair: true },
    abs: { seg: 'torso', from: 0.12, to: 0.56, lateral: 0, w: 18 },
    obliques: { seg: 'torso', from: 0.16, to: 0.5, lateral: 19, w: 9, pair: true },
    anterior_deltoid: { seg: 'upperArm', from: -0.04, to: 0.26, lateral: 0, w: 17 },
    lateral_deltoid: { seg: 'upperArm', from: -0.04, to: 0.28, lateral: 0, w: 19 },
    biceps: { seg: 'upperArm', from: 0.32, to: 0.86, lateral: 0, w: 12 },
    forearms: { seg: 'forearm', from: 0.1, to: 0.62, lateral: 0, w: 13 },
    hip_flexors: { seg: 'thigh', from: -0.04, to: 0.18, lateral: 0, w: 16 },
    quadriceps: { seg: 'thigh', from: 0.2, to: 0.86, lateral: 0, w: 17 },
    adductors: { seg: 'thigh', from: 0.12, to: 0.6, lateral: -9, w: 9 },
  };

  function zoneStyle(kind) {
    if (kind === 'primary') return { stroke: C.primary, extra: '' };
    return { stroke: 'url(#fl-secondary)', extra: '' };
  }

  // ---------- Dibujo SVG ----------
  const r1 = (n) => Math.round(n * 10) / 10;
  const P = (p) => `${r1(p.x)} ${r1(p.y)}`;

  function capsule(a, b, width, color, extra = '') {
    return `<line x1="${r1(a.x)}" y1="${r1(a.y)}" x2="${r1(b.x)}" y2="${r1(b.y)}" stroke="${color}" stroke-width="${width}" stroke-linecap="round" ${extra}/>`;
  }

  function torsoPath(hip, shoulder, bendOffset, width, color, extra = '') {
    const mid = lerpV(hip, shoulder, 0.5);
    const d = norm(sub(shoulder, hip));
    const n = v(-d.y, d.x);
    const c = add(mid, mul(n, bendOffset || 0));
    return `<path d="M ${P(hip)} Q ${P(c)} ${P(shoulder)}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linecap="round" ${extra}/>`;
  }

  /** Punto a lo largo de la curva cuadrática del tronco. */
  function torsoPoint(hip, shoulder, bendOffset, k) {
    const mid = lerpV(hip, shoulder, 0.5);
    const d = norm(sub(shoulder, hip));
    const n = v(-d.y, d.x);
    const c = add(mid, mul(n, bendOffset || 0));
    const a = lerpV(hip, c, k);
    const b = lerpV(c, shoulder, k);
    return lerpV(a, b, k);
  }

  /**
   * Normal anterior de un segmento en vista lateral. `facing` = +1 si la
   * figura mira a la derecha. El tronco va de cadera a hombro; los miembros,
   * de proximal a distal.
   */
  function anteriorNormal(a, b, seg, facing) {
    const d = norm(sub(b, a));
    if (seg === 'torso') return mul(v(-d.y, d.x), facing);
    return mul(v(d.y, -d.x), facing);
  }

  function sideZone(zone, kind, a, b, facing, bend) {
    const k0 = Math.max(-0.15, zone.from);
    const k1 = Math.min(1.05, zone.to);
    let p0;
    let p1;
    if (zone.seg === 'torso' && bend) {
      p0 = torsoPoint(a, b, bend, Math.max(0, k0));
      p1 = torsoPoint(a, b, bend, Math.min(1, k1));
    } else {
      p0 = lerpV(a, b, k0);
      p1 = lerpV(a, b, k1);
    }
    const n = anteriorNormal(a, b, zone.seg, facing);
    const o = mul(n, zone.off);
    const s = zoneStyle(kind);
    return capsule(add(p0, o), add(p1, o), zone.w, s.stroke);
  }

  function muscleSets() {
    const m = window.FITLIFE_MUSCLES || {};
    return {
      primary: new Set(m.primary || []),
      secondary: new Set(m.secondary || []),
      regions: new Set(m.regions || []),
    };
  }

  function zonesFor(seg, sets, table) {
    const out = [];
    for (const [id, zone] of Object.entries(table)) {
      if (zone.seg !== seg) continue;
      if (sets.primary.has(id)) out.push([zone, 'primary', id]);
      else if (sets.secondary.has(id)) out.push([zone, 'secondary', id]);
    }
    // Secundarios primero, para que el principal quede encima si se solapan.
    out.sort((x, y) => (x[1] === y[1] ? 0 : x[1] === 'secondary' ? -1 : 1));
    return out;
  }

  /**
   * Dibuja un lado del cuerpo en vista lateral.
   * j: { hip, shoulder, elbow, wrist, knee, ankle, toe, heel? } de ese lado.
   */
  function sideLimbs(j, color, sets, facing, which) {
    let s = '';
    const segs = which === 'leg'
      ? [['thigh', j.hip, j.knee, W.thigh], ['shin', j.knee, j.ankle, W.shin]]
      : [['upperArm', j.shoulder, j.elbow, W.upperArm], ['forearm', j.elbow, j.wrist, W.forearm]];
    for (const [seg, a, b, w] of segs) {
      s += capsule(a, b, w, color);
      for (const [zone, kind] of zonesFor(seg, sets, SIDE_ZONES)) {
        s += sideZone(zone, kind, a, b, facing);
      }
    }
    if (which === 'leg') {
      s += capsule(j.heel || j.ankle, j.toe, W.foot, color);
    } else {
      const hand = j.hand || add(j.wrist, mul(norm(sub(j.wrist, j.elbow)), 8));
      s += capsule(j.wrist, hand, W.hand + 4, color);
    }
    return s;
  }

  function regionBand(hip, shoulder, bend) {
    // Zona de movilidad (no muscular): trazo discontinuo a lo largo del tronco.
    const d = norm(sub(shoulder, hip));
    const back = v(d.y, -d.x);
    const pts = [];
    for (let i = 0; i <= 10; i += 1) {
      pts.push(add(torsoPoint(hip, shoulder, bend, 0.05 + i * 0.09), mul(back, 0)));
    }
    const dStr = 'M ' + pts.map(P).join(' L ');
    return `<path d="${dStr}" fill="none" stroke="${C.region}" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 10"/>`;
  }

  /** Figura completa en vista lateral. */
  function drawSide(pose) {
    const sets = muscleSets();
    const f = pose.facing || 1;
    let s = '';
    s += pose.back || '';
    // Lado lejano (detrás del tronco).
    s += sideLimbs(pose.far.leg, C.figureFar, { primary: new Set(), secondary: new Set() }, f, 'leg');
    s += sideLimbs(pose.far.arm, C.figureFar, { primary: new Set(), secondary: new Set() }, f, 'arm');
    s += pose.middle || '';
    // Tronco, cuello y cabeza.
    const hip = pose.hip;
    const sh = pose.shoulder;
    s += torsoPath(hip, sh, pose.spineBend || 0, W.torso, C.figure);
    for (const [zone, kind] of zonesFor('torso', sets, SIDE_ZONES)) {
      s += sideZone(zone, kind, hip, sh, f, pose.spineBend || 0);
    }
    if (sets.regions.has('spine') && !sets.primary.size) s += regionBand(hip, sh, pose.spineBend || 0);
    s += capsule(sh, pose.neck, 16, C.figure);
    s += `<circle cx="${r1(pose.head.x)}" cy="${r1(pose.head.y)}" r="${L.headR}" fill="${C.figure}"/>`;
    // Lado cercano.
    s += sideLimbs(pose.near.leg, C.figure, sets, f, 'leg');
    s += pose.beforeNearArm || '';
    s += sideLimbs(pose.near.arm, C.figure, sets, f, 'arm');
    s += pose.front || '';
    return s;
  }

  /** Figura completa en vista frontal (simétrica o no). */
  function drawFront(pose) {
    const sets = muscleSets();
    let s = pose.back || '';
    const segFront = (seg, a, b, w, mirror) => {
      let out = capsule(a, b, w, C.figure);
      for (const [zone, kind] of zonesFor(seg, sets, FRONT_ZONES)) {
        const d = norm(sub(b, a));
        const n = v(-d.y, d.x);
        const side = mirror ? -1 : 1;
        const o = mul(n, (zone.lateral || 0) * side * (seg === 'thigh' ? 1 : 1));
        const p0 = add(lerpV(a, b, zone.from), o);
        const p1 = add(lerpV(a, b, zone.to), o);
        out += capsule(p0, p1, zone.w, zoneStyle(kind).stroke);
      }
      return out;
    };
    for (const side of ['left', 'right']) {
      const leg = pose[side].leg;
      const mirror = side === 'right';
      s += segFront('thigh', leg.hip, leg.knee, W.thigh + 2, mirror);
      s += segFront('shin', leg.knee, leg.ankle, W.shin, mirror);
      s += capsule(leg.ankle, leg.toe, W.foot + 2, C.figure);
    }
    // Pelvis y tronco.
    s += capsule(pose.left.leg.hip, pose.right.leg.hip, 34, C.figure);
    s += capsule(pose.pelvis, pose.chest, 62, C.figure);
    for (const [zone, kind] of zonesFor('torso', sets, FRONT_ZONES)) {
      const d = norm(sub(pose.chest, pose.pelvis));
      const n = v(-d.y, d.x);
      const lat = zone.pair ? [zone.lateral, -zone.lateral] : [0];
      for (const l of lat) {
        const o = mul(n, l);
        s += capsule(
          add(lerpV(pose.pelvis, pose.chest, zone.from), o),
          add(lerpV(pose.pelvis, pose.chest, zone.to), o),
          zone.w,
          zoneStyle(kind).stroke,
        );
      }
    }
    s += capsule(pose.chest, pose.neck, 16, C.figure);
    s += `<circle cx="${r1(pose.head.x)}" cy="${r1(pose.head.y)}" r="${L.headR}" fill="${C.figure}"/>`;
    for (const side of ['left', 'right']) {
      const arm = pose[side].arm;
      const mirror = side === 'right';
      s += segFront('upperArm', arm.shoulder, arm.elbow, W.upperArm, mirror);
      s += segFront('forearm', arm.elbow, arm.wrist, W.forearm, mirror);
      const hand = add(arm.wrist, mul(norm(sub(arm.wrist, arm.elbow)), 8));
      s += capsule(arm.wrist, hand, W.hand + 4, C.figure);
    }
    s += pose.front || '';
    return s;
  }

  function defs() {
    return `<defs>
      <pattern id="fl-secondary" patternUnits="userSpaceOnUse" width="7" height="7" patternTransform="rotate(45)">
        <rect width="7" height="7" fill="${C.secondaryFill}"/>
        <rect width="2.6" height="7" fill="${C.secondaryStripe}"/>
      </pattern>
    </defs>`;
  }

  function floor(y, x0 = 40, x1 = 500) {
    return capsule(v(x0, y), v(x1, y), 6, C.floor);
  }


  // ---------- Equipamiento (planos, sin brillos) ----------
  const f1 = (n) => (Math.round(n * 10) / 10).toFixed(1);
  /** Mancuerna vista de frente (eje hacia el espectador). */
  function dumbbellEnd(p, far = false) {
    const fill = far ? C.equipmentLight : C.equipment;
    return `<circle cx="${f1(p.x)}" cy="${f1(p.y)}" r="17" fill="${fill}"/><circle cx="${f1(p.x)}" cy="${f1(p.y)}" r="6" fill="${C.background}"/>`;
  }
  /** Mancuerna vista de lado: mango a lo largo de `dir` con dos discos. */
  function dumbbellSide(p, dir, far = false) {
    const fill = far ? C.equipmentLight : C.equipment;
    const d = norm(dir);
    const a = add(p, mul(d, -20));
    const b = add(p, mul(d, 20));
    const n = v(-d.y, d.x);
    const plate = (c) => capsule(add(c, mul(n, -13)), add(c, mul(n, 13)), 11, fill);
    return capsule(a, b, 6, fill) + plate(a) + plate(b);
  }
  /** Barra con discos vista de lado (el disco de frente). */
  function barbellEnd(p, far = false) {
    const fill = far ? C.equipmentLight : C.equipment;
    return `<circle cx="${f1(p.x)}" cy="${f1(p.y)}" r="30" fill="${fill}"/><circle cx="${f1(p.x)}" cy="${f1(p.y)}" r="5" fill="${C.background}"/>`;
  }
  /** Banco plano: tablero de x0 a x1 a la altura `top`, con patas al suelo. */
  function bench(x0, x1, top, floorY) {
    return capsule(v(x0 + 14, top + 8), v(x0 + 14, floorY), 9, C.equipmentLight) +
      capsule(v(x1 - 14, top + 8), v(x1 - 14, floorY), 9, C.equipmentLight) +
      capsule(v(x0, top), v(x1, top), 16, C.equipment);
  }
  /** Cajón o escalón rectangular. */
  function box(x, y, w, h) {
    return `<rect x="${f1(x)}" y="${f1(y)}" width="${f1(w)}" height="${f1(h)}" rx="6" fill="${C.equipment}"/>`;
  }
  /** Esterilla fina sobre el suelo. */
  function mat(x0, x1, floorY) {
    return capsule(v(x0, floorY - 4), v(x1, floorY - 4), 7, C.equipmentLight);
  }

  function render(t) {
    const ex = window.FITLIFE_EXERCISE;
    const svg = document.getElementById('stage');
    if (!ex || !svg) return;
    const pose = ex.pose(t);
    const body = pose.view === 'front' ? drawFront(pose) : drawSide(pose);
    // Cámara: encuadre cuadrado por ejercicio para que la figura ocupe el clip.
    const cam = ex.camera || [0, 0, 540, 540];
    svg.setAttribute('viewBox', cam.join(' '));
    svg.innerHTML = defs() + `<rect x="${cam[0]}" y="${cam[1]}" width="${cam[2]}" height="${cam[3]}" fill="${C.background}"/>` + (pose.scene || '') + body;
  }

  window.FitLifeRig = {
    C, L, W, v, add, sub, mul, len, norm, lerp, lerpV, polar, ik, rad,
    smooth, rep, phase, capsule, floor, render,
    dumbbellEnd, dumbbellSide, barbellEnd, bench, box, mat,
  };

  window.addEventListener('hf-seek', (e) => render(e.detail.time));
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => render(0));
  } else {
    render(0);
  }
})();
