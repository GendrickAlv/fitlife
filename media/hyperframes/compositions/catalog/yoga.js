/* Variantes de yoga. La fase central sostiene la postura antes de volver. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, ground, wide, ankleY, keyframes } = M;
  const { v, L, lerp, polar } = R;
  const mat = [69, 474];

  define('yoga_mountain', (_, p) => {
    const breath = 0.5 - 0.5 * Math.cos(2 * Math.PI * p);
    return front({
      y: 260, shrug: 3 * breath,
      arms: [[103 + 4 * breath, 95], [77 - 4 * breath, 85]],
    });
  }, { cycle: 4.5, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('yoga_warrior_one', (k) => side({
    x: lerp(240, 258, k), y: lerp(309, 333, k), torso: -89,
    arms: [[lerp(82, -82, k), lerp(81, -87, k)]],
    legs: [at(347, ankleY, -1, 0), at(114, ankleY, -1, 0)], mat,
  }), { camera: wide, cycle: 4.5, contacts: [['near.leg.ankle'], ['far.leg.ankle']] });

  const footing = [at(162, ankleY, 1, 161), at(366, ankleY, -1, 14)];
  define('yoga_warrior_two', (k) => front({
    x: lerp(262, 313, k), y: lerp(325, 335, k), torso: -90, legs: footing,
    arms: [[lerp(128, 176, k), lerp(137, 177, k)], [lerp(51, 4, k), lerp(41, 3, k)]],
    headAngle: -71, mat,
  }), { camera: wide, cycle: 4.5, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('yoga_side_angle', (k) => front({
    x: 301, y: 335, torso: lerp(-90, -43, k), legs: footing,
    arms: [[lerp(180, -93, k), lerp(173, -55, k)], at(lerp(426, 349, k), lerp(235, 379, k), -1)],
    headAngle: lerp(-85, -60, k), mat,
  }), { camera: wide, cycle: 4.5, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('yoga_tree', (_, p) => {
    const [rightLift, leftLift] = keyframes(p, [
      [0, 0, 0], [0.09, 0, 0], [0.22, 1, 0], [0.38, 1, 0], [0.49, 0, 0],
      [0.56, 0, 0], [0.69, 0, 1], [0.85, 0, 1], [0.96, 0, 0], [1, 0, 0],
    ]);
    const x = 270 + 16 * (leftLift - rightLift);
    const reach = rightLift + leftLift;
    return front({
      x, y: 260,
      legs: [
        at(lerp(238, 296, leftLift), ankleY - 72 * leftLift, 1, lerp(173, 90, leftLift)),
        at(lerp(302, 244, rightLift), ankleY - 72 * rightLift, -1, lerp(7, 90, rightLift)),
      ],
      arms: [[lerp(100, -111, reach), lerp(97, -66, reach)],
        [lerp(80, -69, reach), lerp(83, -114, reach)]],
    });
  }, { camera: wide, cycle: 8.4, poster: 0.26 });

  define('yoga_triangle', (k) => {
    const torso = lerp(-90, -26, k);
    const hipWidth = 17;
    const left = at(152, ankleY, 1, 163);
    const right = at(388, ankleY, -1, 2);
    // Intersección de los alcances de ambas piernas con los pies fijos.
    const rootFromLeft = R.sub(left, polar(v(0, 0), torso - 90, hipWidth));
    const rootFromRight = R.sub(right, polar(v(0, 0), torso + 90, hipWidth));
    const reach = L.thigh + L.shin - 0.25;
    const pelvis = R.ik(rootFromLeft, rootFromRight, reach, reach, -1);
    const chest = polar(pelvis, torso, L.torso);
    const shoulder = polar(chest, torso + 90, 35);
    return front({
      x: pelvis.x, y: pelvis.y, torso, hipWidth, legs: [left, right],
      arms: [[lerp(-178, -92, k), lerp(-178, -92, k)],
        at(lerp(shoulder.x + 119, 372, k), lerp(shoulder.y, 405, k), 1, 83)],
      headAngle: lerp(-90, -58, k), mat,
    });
  }, { camera: wide, cycle: 4.4, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('yoga_wide_leg_forward_bend_twist', (_, p) => {
    const [x, y, body, twist] = keyframes(p, [
      [0, 244, 308, 49, 0], [0.25, 236, 311, 34, 0.7],
      [0.52, 233, 309, 29, 1], [0.7, 233, 309, 29, 1], [1, 244, 308, 49, 0],
    ]);
    return side({
      x, y, torso: body, neckAngle: lerp(41, 8, twist),
      arms: [[lerp(59, -94, twist), lerp(62, -96, twist)], at(349, 419, -1)],
      legs: [at(171, ankleY, -1), at(327, ankleY, 1)], mat,
    });
  }, { camera: wide, cycle: 4.7, contacts: [['near.leg.ankle'], ['far.leg.ankle'], ['far.arm.wrist']] });

  define('yoga_low_lunge', (k) => side({
    x: 268, y: 351, torso: lerp(-77, -96, k), neckAngle: -94,
    legs: [at(343, ankleY, -1), [133, 171, 172]],
    arms: [[lerp(79, -91, k), lerp(69, -95, k)]], mat,
  }), { camera: wide, cycle: 4.3, contacts: [['near.leg.ankle'], ['far.leg.knee']] });

  define('yoga_bridge', (k) => {
    const shoulder = v(180, 398);
    const angle = lerp(8, -29, k);
    const hip = polar(shoulder, angle, L.torso);
    return side({
      x: hip.x, y: hip.y, torso: angle + 180, neckAngle: 174, headAngle: 177, facing: -1,
      arms: [at(256, 427, 1)], legs: [at(364, ankleY, -1)], mat,
    });
  }, { camera: ground, cycle: 4.4, contacts: [['shoulder'], ['near.leg.ankle'], ['near.arm.wrist']] });

  define('yoga_supine_twist', (k) => {
    const x = 250;
    const y = 408;
    return side({
      x, y, torso: 181, neckAngle: 197, headAngle: lerp(174, 211, k), facing: -1,
      arms: [at(116, 423, 1), at(92, 425, 1)],
      legs: [[lerp(-78, -5, k), lerp(-5, 160, k), 26], [lerp(-75, -8, k), lerp(-3, 157, k), 39]],
      mat,
    });
  }, { camera: ground, cycle: 4.4, contacts: [['hip'], ['shoulder']] });

  define('yoga_savasana', (_, p) => {
    const breath = 0.5 - 0.5 * Math.cos(2 * Math.PI * p);
    return side({
      x: 258, y: 412, torso: 180 - 1.8 * breath, spine: -6 * breath, neckAngle: 167,
      facing: -1, legs: [[1, 0, -56]], arms: [at(241, 426, 1, 7)], mat,
    });
  }, { camera: ground, cycle: 4.5, contacts: [['near.leg.ankle'], ['near.arm.wrist']] });

  define('yoga_crescent_moon_side_stretch', (k) => front({
    y: 268, torso: -90 - 27 * k,
    arms: [[113, 80], [lerp(-85, -133, k), lerp(-92, -146, k)]],
    legs: [at(239, ankleY, 1, 172), at(301, ankleY, -1, 8)],
  }), { camera: wide, cycle: 4.5, contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('yoga_palm_tree', (k) => front({
    y: lerp(266, 249, k), arms: [[lerp(-110, -76, k), -60], [lerp(-70, -104, k), -111]],
    legs: [at(241, ankleY - 18 * k, 1, 171 - 61 * k), at(299, ankleY - 18 * k, -1, 9 + 61 * k)],
  }), { camera: [4, -13, 532, 532], cycle: 4.1 });
})();
