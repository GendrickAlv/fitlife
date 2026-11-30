/* Sentadillas, bisagras, trabajo de piernas y abdomen. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, target, ground, seated, wide, ankleY, floorY, line, seat, weights } = M;
  const { v, L, lerp, polar, C } = R;
  const shoe = [['near.leg.ankle']];
  const loaded = (style) => (p) => ({ front: weights(p, style) });

  function hinge(k, { deadlift = false, singleLeg = false } = {}) {
    const torso = lerp(-88, deadlift ? -31 : -18, k);
    const x = lerp(266, 203, k);
    const y = lerp(265, deadlift ? 341 : 287, k);
    const sh = polar(v(x, y), torso, L.torso);
    const legs = [at(276, ankleY, -1)];
    if (singleLeg) legs.push([lerp(97, 181, k), lerp(87, 179, k), lerp(-12, 155, k)]);
    return side({
      x, y, torso, legs, neckAngle: torso,
      arms: singleLeg
        ? [[lerp(68, -5, k), lerp(59, 10, k)]]
        : deadlift
          ? [at(275, lerp(283, 407, k), 1)]
          : [target(sh, lerp(13, -7, k), lerp(114, 105, k), 1)],
      props: singleLeg ? null : loaded('bar'),
    });
  }
  define('strength_barbell_deadlift', (k) => hinge(k, { deadlift: true }), { camera: seated, contacts: shoe });
  define('strength_barbell_romanian_deadlift', (k) => hinge(k), { camera: seated, contacts: shoe });
  define('strength_single_leg_romanian_deadlift', (k) => hinge(k, { singleLeg: true }), { camera: [-31, 12, 561, 561], contacts: shoe });

  function squat(k, load) {
    const x = lerp(275, 209, k);
    const y = lerp(264, 348, k);
    const torso = lerp(-87, load === 'back' ? -55 : -68, k);
    const sh = polar(v(x, y), torso, L.torso);
    return side({
      x, y, torso, legs: [at(281, ankleY, -1)],
      arms: [load === 'back' ? target(sh, -17, 2, -1) : target(sh, 22, 8, 1)],
      props: loaded(load === 'back' ? 'bar' : 'dumbbells'),
    });
  }
  define('strength_barbell_back_squat', (k) => squat(k, 'back'), { contacts: shoe });
  define('strength_dumbbell_front_squat', (k) => squat(k, 'front'), { contacts: shoe });

  function split(k, options = {}) {
    const { elevated = false, reverse = false, load = null } = options;
    const step = reverse ? Math.min(1, k * 2) : 1;
    const x = lerp(267, 258, k);
    const y = lerp(elevated ? 278 : 294, 359, k);
    const rear = elevated
        ? at(155, 358, 1, 76)
        : at(lerp(281, 181, step), ankleY - (reverse ? 23 * Math.sin(Math.PI * step) : 0), 1, 38);
    const torso = -87;
    const sh = polar(v(x, y), torso, L.torso);
    const arms = load === 'bar' ? [target(sh, -19, 2, -1)] : [[85, 88]];
    return side({
      x, y, torso, arms, legs: [at(334, ankleY, -1), rear],
      props: (p) => ({
        back: elevated ? R.bench(74, 170, 368, floorY) : '',
        front: load ? weights(p, load) : '',
      }),
    });
  }
  define('strength_bulgarian_split_squat', (k) => split(k, { elevated: true, load: 'dumbbells' }), { camera: seated, contacts: [...shoe, ['far.leg.ankle']] });
  define('strength_barbell_reverse_lunge', (k) => split(k, { reverse: true, load: 'bar' }), { camera: seated, contacts: shoe });
  define('calisthenics_split_squat', (k) => split(k), { contacts: [...shoe, ['far.leg.ankle']] });

  define('strength_lateral_lunge', (k) => front({
    x: lerp(251, 319, k), y: lerp(267, 328, k),
    torso: lerp(-90, -100, k),
    arms: [[lerp(105, 124, k), lerp(94, 39, k)], [lerp(75, 54, k), lerp(83, 144, k)]],
    legs: [at(237, ankleY, 1, 170), at(lerp(295, 369, k), ankleY - 21 * Math.sin(k * Math.PI), -1, 10)],
  }), { camera: wide, contacts: [['left.leg.ankle']] });

  define('strength_step_up', (k) => {
    const lead = at(344, 337, -1);
    const step = Math.max(0, (k - 0.28) / 0.72);
    return side({
      x: lerp(259, 337, k), y: lerp(271, 182, k), torso: lerp(-77, -90, k),
      legs: [lead, at(lerp(227, 362, step), lerp(ankleY, 337, step) - 38 * Math.sin(step * Math.PI), 1)],
      props: (p) => ({ back: R.box(312, 352, 134, 88), front: weights(p) }),
    });
  }, { camera: wide, contacts: shoe });

  define('strength_leg_press', (k) => side({
    x: 201, y: 350, torso: -139, neckAngle: -122,
    arms: [at(220, 355, 1)], legs: [at(lerp(302, 348, k), lerp(310, 280, k), -1, -55)],
    props: (p) => {
      const foot = p.near.leg.ankle;
      return {
        back: line(96, 282, 204, 368, 17, C.equipment) + line(186, 362, 186, floorY, 10) +
          line(236, 383, 429, 264, 8) + line(252, 396, 447, 278, 5) +
          line(foot.x + 17, foot.y + 31, foot.x + 2, foot.y - 27, 13, C.equipment),
      };
    },
  }), { camera: seated, cycle: 3.5 });

  define('strength_seated_leg_curl', (k) => side({
    x: 206, y: 331, legs: [[9, lerp(17, 115, k), lerp(0, 74, k)]],
    arms: [at(243, 348, 1)],
    props: (p) => ({
      back: seat(206, 353, -41, 85, -28) + R.box(152, 351, 45, 81) +
        line(291, 363, p.near.leg.ankle.x, p.near.leg.ankle.y, 8),
      front: R.dumbbellEnd(polar(p.near.leg.ankle, -47, 15)),
    }),
  }), { camera: seated });

  define('strength_elevated_glute_bridge', (k) => {
    const sh = v(191, 338);
    const angle = lerp(33, 4, k);
    const h = polar(sh, angle, L.torso);
    return side({
      x: h.x, y: h.y, torso: angle + 180, neckAngle: -144,
      arms: [at(h.x + 10, h.y - 25, -1)], legs: [at(383, ankleY, -1)],
      props: (p) => ({
        back: R.bench(88, 228, 358, floorY),
        front: R.dumbbellSide(p.near.arm.hand, v(1, 0)),
      }),
    });
  }, { camera: ground, contacts: [...shoe, ['shoulder']] });

  function hipSide(k, adduction) {
    return side({
      x: 250, y: 398, torso: 187, neckAngle: 167, facing: -1,
      arms: [at(153, 394, 1), at(114, 397, 1)],
      legs: adduction
        ? [[-1 - 18 * k, -1 - 18 * k, -7], at(323, ankleY - 3, -1)]
        : [[-3 - 33 * k, -2 - 30 * k, -7], [3, 2, 0]],
      mat: [81, 468],
    });
  }
  define('strength_side_lying_hip_abduction', (k) => hipSide(k, false), { camera: ground });
  define('strength_side_lying_hip_adduction', (k) => hipSide(k, true), { camera: ground, contacts: [['far.leg.ankle']] });

  define('strength_sit_to_stand', (k) => side({
    x: lerp(264, 199, k), y: lerp(264, 341, k), torso: lerp(-88, -67, k),
    arms: [[lerp(86, 9, k), lerp(88, 9, k)]], legs: [at(276, ankleY, -1)],
    props: () => ({ back: seat(186, 365, -47, 47, -42) }),
  }), { camera: seated, contacts: shoe });

  define('strength_farmers_carry', (_, p) => {
    const s = Math.sin(2 * Math.PI * p);
    const c = Math.cos(2 * Math.PI * p);
    return side({
      x: 270, y: 267 - 5 * Math.abs(s), arms: [[88 + 4 * s, 88], [90 - 4 * s, 88]],
      legs: [
        at(270 + 57 * c, ankleY - 24 * Math.max(0, s), -1, -14 * s),
        at(270 - 57 * c, ankleY - 24 * Math.max(0, -s), -1, 14 * s),
      ], props: loaded(),
    });
  }, { camera: wide, cycle: 1.5, repeats: 2 });

  define('strength_side_plank_knees', (k) => {
    const x = lerp(268, 251, k);
    const y = lerp(373, 337, k);
    return side({
      x, y, torso: lerp(205, 187, k), facing: -1,
      arms: [at(111, 426, -1, 180), [24, 9]], legs: [at(335, 423, 1, 9)],
      mat: [77, 422],
    });
  }, { camera: ground, contacts: [['near.arm.wrist'], ['near.leg.ankle']], cycle: 4.2 });

  define('strength_reverse_crunch', (k) => side({
    x: lerp(246, 236, k), y: lerp(413, 395, k),
    torso: lerp(180, 165, k), neckAngle: 180, arms: [[91, 3]],
    legs: [[lerp(-61, -129, k), lerp(11, -29, k), 20]], mat: [63, 477],
  }), { camera: ground });
  define('strength_bicycle_crunch', (_, p) => {
    const turn = Math.sin(2 * Math.PI * p);
    const near = (turn + 1) / 2;
    const far = 1 - near;
    const hip = v(246, 409);
    const torso = 201 + 18 * turn ** 2;
    const shoulder = polar(hip, torso, L.torso);
    const head = polar(shoulder, 187, L.neck + L.headR + 4);
    const pedal = (bend) => [lerp(-8, -125, bend), lerp(-8, 12, bend), 17];
    return side({
      x: hip.x, y: hip.y, torso, neckAngle: 187, headAngle: 187, facing: -1,
      arms: [at(head.x + 18 - 10 * far, head.y - 2 - 9 * far, -1),
        at(head.x + 10 + 10 * near, head.y + 3 + 8 * near, 1)],
      legs: [pedal(near), pedal(far)],
      mat: [63, 477],
    });
  }, { camera: ground, cycle: 2.6, repeats: 2, poster: 0.25, contacts: [['hip']] });

  define('strength_russian_twist', (_, p) => {
    const rotation = Math.sin(2 * Math.PI * p);
    return front({
      y: 401, torso: -90 + 9 * rotation, twist: 14 * rotation,
      legs: [[206, 39, 0], [334, 141, 180]],
      arms: [at(270 + 71 * rotation - 7, 346, -1), at(270 + 71 * rotation + 7, 346, 1)],
      mat: [99, 441],
    });
  }, { camera: ground, cycle: 3.3 });

  define('strength_barbell_rollout', (k) => {
    const x = lerp(204, 245, k);
    const y = lerp(347, 373, k);
    const torso = lerp(-68, -10, k);
    return side({
      x, y, torso, arms: [at(lerp(319, 452, k), 410, 1, 0)],
      legs: [at(125, 422, -1, 180)],
      mat: [78, 465],
      props: (p) => ({ front: R.barbellEnd(v(p.near.arm.hand.x, 410)) }),
    });
  }, { camera: seated, contacts: shoe, cycle: 3.6 });
})();
