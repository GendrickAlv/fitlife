/* Patrones de paso, pedaleo y máquinas de cardio. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, wide, seated, ankleY, floorY, line } = M;
  const { v, C, lerp, polar } = R;

  function locomotion(p, { run = false, hill = false } = {}) {
    const stride = run ? 94 : hill ? 71 : 79;
    const slope = hill ? 49 : 0;
    const rise = (x) => slope * (x - 270) / 416;
    const footAngle = hill ? -9 : 4;
    const gait = (q) => {
      const t = q % 1;
      const support = run ? 0.44 : 0.56;
      if (t < support) {
        const x = 270 + stride / 2 - stride * (t / support);
        return at(x, ankleY - rise(x), -1, footAngle);
      }
      const swing = (t - support) / (1 - support);
      const x = 270 - stride / 2 + stride * R.smooth(swing);
      return at(x, ankleY - rise(x) - (run ? 65 : hill ? 37 : 25) * Math.sin(Math.PI * swing),
        -1, footAngle + 20 * Math.sin(2 * Math.PI * swing));
    };
    const arm = Math.sin(2 * Math.PI * (p + 0.16));
    let background = line(62, floorY + slope / 2, 478, floorY - slope / 2, 6, C.floor);
    // La cámara acompaña al caminante. Cada ciclo avanza un número entero
    // de marcas para que el terreno también cierre al repetirse.
    const pitch = 52;
    const scroll = (run ? 4 : hill ? 2 : 3) * pitch;
    for (let i = 0; i < 8; i += 1) {
      const x = 62 + ((i * pitch - p * scroll + 416) % 416);
      const y = floorY - rise(x);
      background += line(x, y + 11, Math.min(x + 20, 478), y + 8, 3, C.floor);
    }
    return side({
      y: (hill || run ? 274 : 267) -
        (run ? 13 : 5) * Math.abs(Math.sin(2 * Math.PI * p)),
      torso: hill ? -77 : run ? -78 : -86, scene: background,
      arms: [[82 + 31 * arm, (run ? 14 : 69) + 48 * arm],
        [82 - 31 * arm, (run ? 14 : 69) - 48 * arm]],
      legs: [gait(p), gait((p + 0.5) % 1)],
    });
  }
  define('cardio_walking', (_, p) => locomotion(p), { camera: wide, cycle: 1.25, repeats: 3, poster: .28 });
  define('cardio_running', (_, p) => locomotion(p, { run: true }), { camera: wide, cycle: 0.88, repeats: 4, poster: .22 });
  define('cardio_hiking', (_, p) => locomotion(p, { hill: true }), { camera: wide, cycle: 1.6, repeats: 2, poster: .3 });

  define('cardio_cycling_outdoor', (_, p) => {
    const axle = v(267, 361);
    const back = v(138, 369);
    const front = v(396, 369);
    const radius = 68;
    const spin = 360 * p;
    const pedal = polar(axle, spin, 42);
    const rearPedal = polar(axle, spin + 180, 42);
    const wheel = (center) => {
      const circle = `<circle cx="${center.x}" cy="${center.y}" r="${radius}" fill="none" stroke="${C.equipment}" stroke-width="8"/>`;
      let spokes = '';
      for (let degrees = 0; degrees < 360; degrees += 60) {
        spokes += R.capsule(center, polar(center, degrees + spin, radius - 4), 3, C.equipmentLight);
      }
      return circle + spokes;
    };
    const frame = wheel(back) + wheel(front) +
      line(138, 369, 218, 300, 7) + line(218, 300, 342, 300, 8) +
      line(138, 369, 267, 361, 7) + line(218, 300, 267, 361, 8) +
      line(267, 361, 342, 300, 7) + line(342, 300, 396, 369, 9) +
      line(342, 300, 356, 250, 8) + line(354, 250, 382, 249, 8, C.equipment) +
      line(202, 303, 242, 303, 9, C.equipment) +
      R.capsule(pedal, rearPedal, 5, C.equipmentLight);
    return side({
      x: 221, y: 284, torso: -43, neckAngle: -47, headAngle: -64,
      arms: [at(367, 251, 1)],
      legs: [at(pedal.x, pedal.y, -1, 8), at(rearPedal.x, rearPedal.y, -1, 9)],
      props: () => ({ back: frame }),
    });
  }, { camera: wide, cycle: 1.35, repeats: 3, contacts: [['near.arm.wrist']] });

  define('cardio_elliptical', (_, p) => {
    const angle = p * 2 * Math.PI;
    const s = Math.sin(angle);
    const c = Math.cos(angle);
    const pedal = (phase) => v(265 + 62 * phase, 389 - 15 * Math.abs(c) - 10 * phase);
    const a = pedal(s);
    const b = pedal(-s);
    const rightHand = v(365 - 44 * s, 214 + 20 * s);
    const leftHand = v(365 + 44 * s, 214 - 20 * s);
    return side({
      x: 254, y: 242 - 3 * c, torso: -78,
      legs: [at(a.x, a.y, -1), at(b.x, b.y, -1)],
      arms: [at(rightHand.x, rightHand.y, 1), at(leftHand.x, leftHand.y, -1)],
      props: () => ({
        back: R.box(122, 413, 300, 23) + R.dumbbellEnd(v(368, 396), true) +
          line(367, 403, 375, 244, 10, C.equipment) +
          R.capsule(a, rightHand, 6, C.equipmentLight) +
          R.capsule(b, leftHand, 6, C.equipmentLight) +
          line(a.x - 14, a.y + 14, a.x + 21, a.y + 14, 8, C.equipment) +
          line(b.x - 14, b.y + 14, b.x + 21, b.y + 14, 8, C.equipmentLight),
      }),
    });
  }, { camera: wide, cycle: 1.9, repeats: 2 });

  define('cardio_rowing_machine', (k) => {
    const x = lerp(289, 199, k);
    const y = 338;
    const handleX = lerp(392, x + 46, k);
    const handleY = lerp(265, 296, k);
    return side({
      x, y, torso: lerp(-63, -102, k), arms: [at(handleX, handleY, 1)],
      legs: [at(339, 402, -1, -53)],
      props: (p) => ({
        back: line(115, 374, 369, 374, 10, C.equipment) + line(125, 373, 125, floorY, 10) +
          line(364, 375, 364, floorY, 9) + line(337, 417, 360, 377, 11, C.equipment) +
          line(x - 26, 361, x + 20, 361, 12, C.equipment) + R.box(380, 324, 54, 63) +
          line(386, 335, p.near.arm.hand.x, p.near.arm.hand.y, 3),
      }),
    });
  }, { camera: seated, cycle: 2.45, repeats: 2, contacts: [['near.leg.ankle']] });

  define('cardio_stair_climber', (_, p) => {
    const phase = Math.sin(p * 2 * Math.PI);
    const a = v(274 + 25 * phase, 385 - 32 * phase);
    const b = v(266 - 25 * phase, 385 + 32 * phase);
    return side({
      x: 260, y: 257 - 4 * Math.abs(phase), torso: -85,
      arms: [at(350, 222, 1), [95, 82]],
      legs: [at(a.x, a.y, -1), at(b.x, b.y, -1)],
      props: () => ({
        back: R.box(146, 423, 260, 15) + line(365, 427, 365, 224, 9) + line(340, 225, 390, 225, 7, C.equipment) +
          line(a.x - 16, a.y + 16, a.x + 39, a.y + 16, 8, C.equipment) +
          line(b.x - 16, b.y + 16, b.x + 39, b.y + 16, 8, C.equipmentLight),
      }),
    });
  }, { camera: wide, cycle: 1.7, repeats: 2 });

  define('cardio_jump_rope', (_, p) => {
    const angle = p * Math.PI * 2;
    const jump = Math.pow(Math.max(0, Math.sin(angle + .2)), 1.4) * 36;
    return front({
      y: 270 - jump, arms: [[97, 153], [83, 27]],
      legs: [at(246, ankleY - jump, 1, 170), at(294, ankleY - jump, -1, 10)],
      props: (f) => {
        const a = f.left.arm.hand;
        const b = f.right.arm.hand;
        const ropeY = lerp(-84, 533, (1 + Math.cos(angle)) / 2);
        const rope = `<path d="M${a.x},${a.y} Q270,${ropeY} ${b.x},${b.y}" stroke="${C.equipment}" stroke-width="4" fill="none"/>`;
        return Math.sin(angle) < 0 ? { back: rope } : { front: rope };
      },
    });
  }, { camera: wide, cycle: 1.15, repeats: 3, poster: .2 });

  define('cardio_swimming', (_, p) => {
    const phase = p * 2 * Math.PI;
    const kick = Math.sin(phase * 2);
    const wave = Math.sin(phase);
    const surface = 314;
    // Dos trazos horizontales identifican el agua sin tapar las zonas.
    const water = `<rect x="10" y="${surface}" width="520" height="235" fill="#E0EEF5"/>` +
      line(13, surface, 527, surface, 3, '#9ABACB');
    const stroke = (local) => {
      const [a, b] = M.keyframes(local, [
        [0, 8, 4], [.21, 62, 123], [.48, 144, 161],
        [.73, 245, 328], [1, 368, 364],
      ]);
      return [a, b];
    };
    return side({
      x: 228, y: 333, torso: -2, neckAngle: -8 + 4 * wave,
      headAngle: 6 + 16 * Math.max(0, wave), noFloor: true, scene: water,
      legs: [[180 + 13 * kick, 180 + 10 * kick, 181 + 10 * kick],
        [180 - 13 * kick, 180 - 10 * kick, 181 - 10 * kick]],
      arms: [stroke(p), stroke((p + .5) % 1)],
    });
  }, { camera: [0, 37, 540, 540], cycle: 2.05, repeats: 2, poster: .73 });
})();
