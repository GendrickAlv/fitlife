/* Demostraciones de fuerza que comparten banco, tracción o equipo. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, target, seated, wide, ankleY, floorY, line, seat, weights } = M;
  const { v, L, lerp, polar, C } = R;

  const loaded = (kind = 'dumbbells') => (p) => ({ front: weights(p, kind) });
  const benchOptions = { camera: seated, contacts: [['near.leg.ankle']] };

  function bench(k, { incline = false, movement = 'press', weight = 'dumbbells' } = {}) {
    const x = incline ? 289 : 281;
    const y = 314;
    const spine = incline ? -146 : 180;
    const sh = polar(v(x, y), spine, L.torso);
    const positions = {
      press: target(sh, lerp(16, 3, k), lerp(-32, -118, k), 1),
      close: target(sh, lerp(39, 21, k), lerp(-26, -115, k), 1),
      pullover: [lerp(-84, -167, k), lerp(-101, -182, k)],
      extension: [-91, lerp(-95, -202, k)],
    };
    const base = incline
        ? line(x - 115, y - 57, x + 25, y + 17, 16, C.equipment) + line(x + 7, y + 13, x + 7, floorY, 11)
        : R.bench(106, 319, y + 23, floorY);
    return side({
      x, y, torso: spine, neckAngle: incline ? -152 : 178,
      arms: [positions[movement]], legs: [at(363, ankleY, -1)],
      props: (p) => ({ back: base, front: weights(p, weight) }),
    });
  }
  define('strength_dumbbell_bench_press', (k) => bench(k), benchOptions);
  define('strength_incline_dumbbell_press', (k) => bench(k, { incline: true }), benchOptions);
  define('strength_dumbbell_pullover', (k) => bench(k, { movement: 'pullover', weight: 'single' }), benchOptions);
  define('strength_close_grip_bench_press', (k) => bench(k, { movement: 'close', weight: 'bar' }), benchOptions);
  define('strength_lying_barbell_triceps_extension', (k) => bench(k, { movement: 'extension', weight: 'bar' }), benchOptions);

  // La planta permite ver el arco lateral de ambas mancuernas.
  define('strength_dumbbell_chest_fly', (k) => front({
    x: 270, y: 290, noFloor: true,
    arms: [[lerp(205, 265, k), lerp(176, 328, k)], [lerp(-25, -85, k), lerp(4, -148, k)]],
    legs: [[100, 72], [80, 108]],
    props: (p) => ({
      back: R.box(220, 104, 100, 330),
      front: weights(p),
    }),
  }), { camera: wide });

  define('strength_machine_chest_press', (k) => side({
    x: 206, y: 330, arms: [at(lerp(242, 323, k), 230, 1)],
    legs: [at(264, ankleY, -1)],
    props: (p) => ({
      back: seat(206, 354, -43, 42, -30) + line(390, 186, 390, floorY, 11) + line(171, 192, 390, 186, 7),
      beforeNearArm: line(390, 186, p.near.arm.hand.x, p.near.arm.hand.y, 4),
      front: line(p.near.arm.hand.x, p.near.arm.hand.y - 12, p.near.arm.hand.x, p.near.arm.hand.y + 12, 7, C.equipment),
    }),
  }), { camera: seated, contacts: [['near.leg.ankle']] });

  define('strength_seated_cable_row', (k) => side({
    x: 174, y: 348, torso: lerp(-79, -90, k), legs: [at(306, 412, -1, -12)],
    arms: [at(lerp(299, 218, k), lerp(269, 308, k), 1)],
    props: (p) => ({
      back: seat(174, 370, -49, 128) + line(418, 276, 418, 442, 10) + R.box(390, 322, 47, 84) + line(298, 423, 317, 395, 9),
      beforeNearArm: line(418, 286, p.near.arm.hand.x, p.near.arm.hand.y, 3),
    }),
  }), { camera: seated, contacts: [['near.leg.ankle']] });

  define('strength_barbell_bent_over_row', (k) => {
    const sh = polar(v(230, 287), -37, 100);
    return side({
      x: 230, y: 287, torso: -37, legs: [at(270, ankleY, -1)],
      arms: [target(sh, lerp(8, -48, k), lerp(117, 36, k), 1)],
      props: loaded('bar'),
    });
  }, { camera: seated, contacts: [['near.leg.ankle']] });

  function pull(k, spacing, band = false) {
    const left = 270 - spacing;
    const right = 270 + spacing;
    const armReach = L.upperArm + L.forearm - 2;
    const hanging = 102 + L.torso + Math.sqrt(armReach ** 2 - (spacing - 35) ** 2);
    const y = lerp(hanging, 214, k);
    return front({
      y, arms: [at(left, 102, -1, -90), at(right, 102, 1, -90)],
      legs: [[103, 15], [77, 165]],
      props: (p) => ({
        back: line(113, 99, 427, 99, 10, C.equipment) +
          line(113, 99, 113, floorY, 9) + line(427, 99, 427, floorY, 9) +
          (band ? line(266, 101, p.left.leg.knee.x - 4, p.left.leg.knee.y + 7, 4, C.region) : ''),
        front: band ? line(274, 101, p.left.leg.knee.x + 4, p.left.leg.knee.y + 7, 4, C.region) : '',
      }),
    });
  }
  const pullOptions = { camera: wide, contacts: [['left.arm.wrist'], ['right.arm.wrist']] };
  define('strength_pull_up', (k) => pull(k, 76), pullOptions);
  define('strength_chin_up', (k) => pull(k, 40), pullOptions);
  define('calisthenics_assisted_pull_up', (k) => pull(k, 66, true), pullOptions);

  define('strength_incline_reverse_fly', (k) => front({
    y: 294, torso: -86, arms: [
      [lerp(115, 177, k), lerp(106, 177, k)],
      [lerp(65, 3, k), lerp(74, 3, k)],
    ],
    legs: [at(245, ankleY, 1), at(312, ankleY, -1)],
    props: (p) => ({
      back: line(263, 229, 263, 319, 83) + line(264, 315, 264, 438, 8, C.equipment),
      front: weights(p),
    }),
  }), { camera: wide, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('strength_band_high_row', (k) => side({
    y: 268, torso: -90, legs: [at(277, ankleY, -1)],
    arms: [at(lerp(388, 296, k), lerp(166, 164, k), 1)],
    props: (p) => ({
      back: line(439, 128, 439, floorY, 9),
      beforeNearArm: line(439, 156, p.near.arm.hand.x, p.near.arm.hand.y, 5, C.region),
    }),
  }), { contacts: [['near.leg.ankle']] });

  define('strength_dumbbell_shrug', (k) => front({
    shrug: 14 * k, arms: [[93, 94], [87, 86]], props: loaded(),
  }), { contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('strength_superman', (k) => side({
    x: 233, y: 411, torso: lerp(-1, -16, k), neckAngle: lerp(-6, -15, k),
    arms: [[lerp(0, -9, k), lerp(1, -7, k)]],
    legs: [[lerp(178, 190, k), lerp(178, 191, k), 175]],
    mat: [62, 473],
  }), { camera: [3, 139, 537, 537], contacts: [['hip']] });

  define('strength_barbell_shoulder_press', (k) => front({
    y: 331, arms: [
      at(213, lerp(223, 114, k), 1, 0),
      at(327, lerp(223, 114, k), -1, 180),
    ],
    legs: [at(209, ankleY, 1, 170), at(331, ankleY, -1, 10)],
    props: (p) => ({ back: seat(270, 357, -51, 51) + R.box(240, 234, 60, 106), front: weights(p, 'bar') }),
  }), { camera: seated, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('strength_dumbbell_front_raise', (k) => side({
    arms: [[lerp(81, -6, k), lerp(83, 3, k)]], props: loaded(),
  }), { camera: seated, contacts: [['near.leg.ankle']] });

  define('strength_barbell_curl', (k) => side({
    arms: [[89, lerp(78, -68, k)]], props: loaded('bar'),
  }), { contacts: [['near.leg.ankle']] });

  define('strength_dumbbell_triceps_extension', (k) => side({
    y: 274, arms: [[-91, lerp(-90, -207, k)]],
    props: loaded('single'),
  }), { camera: wide, contacts: [['near.leg.ankle']] });

  define('strength_dumbbell_triceps_kickback', (k) => side({
    x: 230, y: 284, torso: -36, legs: [at(267, ankleY, -1)],
    arms: [[151, lerp(79, 151, k)], [80, 110]],
    props: loaded('single'),
  }), { camera: seated, contacts: [['near.leg.ankle']] });

  define('strength_wrist_curl', (k) => side({
    x: 198, y: 332, torso: -69, legs: [at(279, ankleY, -1)],
    arms: [at(311, 335, 1, lerp(48, -46, k)), at(256, 319, 1)],
    props: (p) => ({ back: seat(198, 355, -37, 49), front: weights(p, 'single') }),
  }), { camera: seated, contacts: [['near.arm.wrist'], ['near.leg.ankle']] });

  define('strength_bench_dip', (k) => side({
    x: 274, y: lerp(311, 374, k), torso: -80,
    arms: [at(239, 316, 1, 180)], legs: [at(384, ankleY, -1)],
    props: () => ({ back: R.bench(126, 253, 321, floorY) }),
  }), { camera: seated, contacts: [['near.arm.wrist'], ['near.leg.ankle']] });

  define('calisthenics_inverted_row', (k) => {
    const torso = lerp(202, 226, k);
    const hip = polar(v(384, ankleY), torso, 162.7);
    return side({
      x: hip.x, y: hip.y, torso, facing: -1,
      arms: [at(151, 236, -1, 180)], legs: [at(384, ankleY, -1, 22)],
      props: () => ({ back: line(107, 232, 196, 232, 8, C.equipment) + line(107, 232, 107, floorY, 8) }),
    });
  }, { camera: seated, contacts: [['near.arm.wrist'], ['near.leg.ankle']] });
})();
