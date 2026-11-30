/* Movilidad articular y estiramientos del catálogo. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, ground, seated, wide, ankleY, seat, wall, keyframes } = M;
  const { v, L, lerp, polar } = R;
  const mat = [66, 478];
  const feet = [at(226, ankleY, 1, 170), at(314, ankleY, -1, 10)];
  const chairProps = () => ({ back: seat(270, 366, -54, 54) + R.box(228, 251, 84, 110) });
  const chairOptions = { camera: seated, cycle: 4.1, contacts: [['left.leg.ankle'], ['right.leg.ankle']] };
  const chair = (spec) => front({ y: 343, legs: feet, props: chairProps, ...spec });
  const rest = [at(236, 361, 1), at(304, 361, -1)];

  define('mobility_neck_rotation', (_, p) => {
    const turn = Math.sin(2 * Math.PI * p);
    return chair({
      arms: rest,
      headOffset: [4 * turn, 0],
      props: (p) => ({
        ...chairProps(),
        // El indicador de orientación recorre la cara a altura constante.
        front: `<circle cx="${p.head.x + 15 * turn}" cy="${p.head.y + 2}" r="3.8" fill="${R.C.region}"/>`,
      }),
    });
  }, chairOptions);
  define('mobility_neck_side_stretch', (k) => chair({
    arms: [at(218, 364, 1), at(303, 354, -1)],
    neckAngle: -90 + 14 * k, headAngle: -84 + 30 * k,
  }), chairOptions);

  define('mobility_seated_thoracic_rotation', (_, p) => {
    const turn = Math.sin(2 * Math.PI * p);
    return chair({
      torso: -90 + 12 * turn, twist: 14 * turn, shoulderWidth: 35 - 11 * Math.abs(turn),
      arms: [at(298 + 20 * turn, 266, 1), at(241 + 20 * turn, 267, -1)],
      headAngle: -90 + 18 * turn,
    });
  }, chairOptions);

  define('mobility_seated_chest_stretch', (k) => chair({
    arms: [[lerp(140, 173, k), lerp(134, 182, k)], [lerp(40, 7, k), lerp(46, -2, k)]],
    torso: -90, shrug: 2 * k,
  }), chairOptions);

  define('mobility_standing_chest_stretch', (k) => side({
    x: lerp(272, 298, k), y: 284, torso: lerp(-83, -96, k),
    arms: [at(378, 162, 1, -85), [82, 68]],
    legs: [at(331, ankleY, -1), at(220, ankleY, 1)],
    props: () => ({ back: wall(394) }),
  }), { camera: seated, cycle: 4.3, contacts: [['near.arm.wrist'], ['near.leg.ankle'], ['far.leg.ankle']] });

  define('mobility_overhead_triceps_stretch', (k) => front({
    y: 265, arms: [[lerp(-107, -87, k), lerp(-52, 55, k)], at(lerp(332, 241, k), lerp(248, 118, k), -1)],
  }), { camera: wide, cycle: 4.5 });

  define('mobility_shoulder_series_iytw', (_, p) => {
    const [a, b] = keyframes(p, [
      [0, 267, 268], [0.25, 226, 236], [0.5, 179, 178],
      [0.75, 143, 267], [1, 267, 268],
    ]);
    return front({
      y: 309, arms: [[a, b], [540 - a, 540 - b]],
      legs: [[100, 91], [80, 89]], noFloor: true, neckAngle: -91,
      props: () => ({ back: R.box(196, 36, 148, 468) }),
    });
  }, { camera: [0, 0, 540, 540], cycle: 4.8, poster: 0.5 });

  const sideChair = () => ({ back: seat(211, 358, -44, 56, -39) });
  define('mobility_seated_ankle_pumps', (k) => side({
    x: 211, y: 336, legs: [[8, 4, lerp(-45, 45, k)], at(260, ankleY, -1)],
    arms: [at(257, 343, 1)], props: sideChair,
  }), { camera: seated, contacts: [['far.leg.ankle'], ['near.leg.ankle']] });

  define('mobility_wall_calf_stretch', (k) => side({
    x: lerp(265, 280, k), y: 300, torso: lerp(-77, -57, k),
    legs: [at(330, ankleY, -1), at(176, ankleY, 1)],
    arms: [at(399, 246, 1, -90)],
    props: () => ({ back: wall(411) }),
  }), { camera: seated, cycle: 4.2, contacts: [['near.arm.wrist'], ['near.leg.ankle'], ['far.leg.ankle']] });

  define('mobility_seated_hip_march', (_, p) => {
    const s = Math.sin(2 * Math.PI * p);
    const ankle = (lift, offset) => at(282 + offset + 29 * Math.max(0, lift), ankleY - 56 * Math.max(0, lift), -1);
    return side({
      x: 211, y: 336, legs: [ankle(s, 0), ankle(-s, -15)],
      arms: [at(229, 357, 1)], props: sideChair,
    });
  }, { camera: seated, cycle: 2.6, repeats: 2 });

  function hipStretch(k, crossed) {
    return side({
      x: 252, y: 408, torso: 180, facing: -1, headAngle: 179,
      arms: [at(lerp(253, crossed ? 272 : 300, k), lerp(396, 326, k), -1), [152, 20]],
      legs: [
        [lerp(-55, crossed ? -113 : -88, k), lerp(52, crossed ? 4 : 41, k), 32],
        crossed ? at(364, ankleY, -1) : at(278 + 26 * k, 344 + 16 * k, 1, 172),
      ],
      mat,
    });
  }
  define('mobility_supine_90_90_hip_stretch', (k) => hipStretch(k, false), { camera: ground, cycle: 4.1, contacts: [['hip'], ['shoulder']] });
  define('mobility_leg_crossover_stretch', (k) => hipStretch(k, true), { camera: ground, cycle: 4.4, contacts: [['hip'], ['far.leg.ankle']] });

  define('mobility_butterfly_stretch', (k) => front({
    y: lerp(398, 409, k), torso: -90 + 2 * k, legs: [at(263, 420, 1, 159), at(278, 420, -1, 21)],
    arms: [at(256, 411, 1), at(284, 411, -1)], mat,
  }), { camera: ground, cycle: 4.3, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('mobility_side_lying_quad_stretch', (k) => {
    const h = v(244, 404);
    const upper = lerp(-2, -11, k);
    const shin = lerp(-2, -148, k);
    const nearFoot = polar(polar(h, upper, L.thigh), shin, L.shin);
    return side({
      x: h.x, y: h.y, torso: 184, headAngle: 167, facing: -1,
      arms: [at(lerp(235, nearFoot.x, k), lerp(409, nearFoot.y, k), -1), at(116, 408, 1)],
      legs: [[upper, shin, lerp(4, -152, k)], [0, 1, 0]], mat,
    });
  }, { camera: ground, cycle: 4.3, contacts: [['far.leg.ankle']] });

  define('mobility_lat_stretch_90', (k) => side({
    x: lerp(233, 217, k), y: lerp(261, 278, k), torso: lerp(-49, -3, k),
    legs: [at(221, ankleY, -1)], arms: [at(394, 252, 1, -54)],
    props: () => ({ back: wall(406) }),
  }), { camera: seated, cycle: 4.5, contacts: [['near.arm.wrist'], ['near.leg.ankle']] });
})();
