/* Calistenia y secuencias de intervalos. */
(function () {
  'use strict';
  const M = window.FitLifeMotions;
  const { R, define, side, front, at, keyframes, ground, seated, wide, ankleY, wall } = M;
  const { v, L, lerp, polar } = R;
  const mat = [70, 481];

  define('calisthenics_wall_push_up', (k) => side({
    x: lerp(255, 275, k), y: lerp(274, 283, k), torso: lerp(-84, -63, k),
    legs: [at(251, ankleY, -1)],
    arms: [at(376, 213, 1, -60)],
    props: () => ({ back: wall(390) }),
  }), { camera: seated, contacts: [['near.arm.wrist'], ['near.leg.ankle']] });

  const plankAnkle = v(113, 410);
  const armSupportY = 422;
  const highPlankAngle = -23.5;
  const lowPlankAngle = -6;
  const plankHip = (angle) => polar(plankAnkle, angle, L.thigh + L.shin - 0.5);
  const highPlank = plankHip(highPlankAngle);
  const lowPlank = plankHip(lowPlankAngle);
  const highShoulder = polar(highPlank, highPlankAngle, L.torso);

  function plank(k, { stagger = false, lifted = false, tap = false, dog = false, p = 0 } = {}) {
    const angle = tap ? highPlankAngle : lerp(highPlankAngle, lowPlankAngle, k);
    const hip = plankHip(angle);
    const dogPose = [205, 276, 29];
    const highPose = [highPlank.x, highPlank.y, highPlankAngle];
    const lowPose = [lowPlank.x, lowPlank.y, lowPlankAngle];
    const [x, y, torso] = dog
      ? keyframes(p, [[0, ...dogPose], [0.28, ...highPose], [0.52, ...lowPose], [0.68, ...highPose], [1, ...dogPose]])
      : [hip.x, hip.y, angle];
    const shoulder = polar(v(x, y), torso, L.torso);
    const turn = Math.sin(2 * Math.PI * p);
    const nearX = highShoulder.x + (stagger ? 18 : 5);
    const farX = highShoulder.x - (stagger ? 17 : 4);
    const tapArm = (handX, amount, offset) => {
      const lift = Math.max(0, amount) ** 2;
      return at(lerp(handX, shoulder.x + offset, lift),
        lerp(armSupportY, shoulder.y + 13, lift), 1, lerp(10, -90, lift));
    };
    const arms = tap
      ? [tapArm(nearX, turn, -5), tapArm(farX, -turn, 2)]
      : [at(nearX, armSupportY, 1, 10), at(farX, armSupportY, 1, 10)];
    return side({
      x, y, torso, arms,
      legs: [at(plankAnkle.x, plankAnkle.y, -1, 69),
        at(plankAnkle.x - 6, plankAnkle.y - (lifted ? 30 : 1), -1, 68)],
      mat,
    });
  }
  const handsAndFeet = [['near.arm.wrist'], ['near.leg.ankle']];
  define('calisthenics_staggered_push_up', (k) => plank(k, { stagger: true }), { camera: ground, contacts: handsAndFeet });
  define('calisthenics_push_up_single_leg_raise', (k) => plank(k, { lifted: true }), { camera: ground, contacts: handsAndFeet });
  define('calisthenics_plank_tap', (k, p) => plank(k, { tap: true, p }), { camera: ground, contacts: [['near.leg.ankle']] });
  define('calisthenics_lateral_plank_walk', (_, p) => {
    const [travel, near, far, nearLift, farLift] = keyframes(p, [
      [0, -19, -19, -19, 0, 0], [0.11, -13, -19, 0, 0, 19], [0.22, 0, -19, 19, 0, 0],
      [0.33, 12, 0, 19, 19, 0], [0.44, 19, 19, 19, 0, 0], [0.52, 19, 19, 19, 0, 0],
      [0.63, 12, 0, 19, 19, 0], [0.74, 0, -19, 19, 0, 0],
      [0.85, -13, -19, 0, 0, 19], [0.96, -19, -19, -19, 0, 0], [1, -19, -19, -19, 0, 0],
    ]);
    return side({
      x: highPlank.x + 0.75 * travel, y: highPlank.y, torso: highPlankAngle,
      arms: [at(highShoulder.x + near, armSupportY - nearLift, 1, 10),
        at(highShoulder.x - 6 + far, armSupportY - farLift, 1, 10)],
      legs: [at(plankAnkle.x + 10 + near, plankAnkle.y - nearLift, -1, 69),
        at(plankAnkle.x + 3 + far, plankAnkle.y - farLift, -1, 68)],
      mat,
    });
  }, { camera: ground, cycle: 4.4, poster: 0.22 });
  define('calisthenics_downward_dog_to_push_up', (k, p) => plank(k, { dog: true, p }), { camera: [30, 100, 480, 480], contacts: handsAndFeet });

  define('calisthenics_inchworm', (_, p) => {
    const [x, y, torso, wristX, wristY, ankleX] = keyframes(p, [
      [0, 188, 266, -91, 207, 274, 192],
      [0.2, 185, 300, 35, 277, 423, 192],
      [0.37, 209, 336, -7, 353, 423, 192],
      [0.53, 251, 356, -8, 396, 423, 102],
      [0.67, 245, 285, 35, 386, 423, 252],
      [0.8, 279, 282, -76, 313, 282, 272],
      [0.91, 230, 267, -89, 241, 274, 226],
      [1, 188, 266, -91, 207, 274, 192],
    ]);
    return side({
      x, y, torso, arms: [at(wristX, wristY, 1), at(wristX - 23, wristY, -1)],
      legs: [at(ankleX, ankleY, -1), at(ankleX + 20, ankleY - 3, 1)], mat,
    });
  }, { camera: wide, cycle: 4.8 });

  define('calisthenics_bear_crawl', (_, p) => {
    const reach = Math.cos(p * 2 * Math.PI);
    const swing = Math.sin(p * 2 * Math.PI);
    return side({
      x: 228 + 12 * reach, y: 332 + 2 * swing, torso: -3,
      arms: [at(347 + 30 * reach, 423 - 22 * Math.max(0, swing), 1),
        at(346 - 30 * reach, 423 - 22 * Math.max(0, -swing), -1)],
      legs: [at(175 - 30 * reach, 422 - 20 * Math.max(0, -swing), -1),
        at(174 + 30 * reach, 422 - 20 * Math.max(0, swing), -1)],
    });
  }, { camera: ground, cycle: 2.1, repeats: 2 });

  define('calisthenics_single_leg_squat', (k) => side({
    x: lerp(273, 204, k), y: lerp(264, 348, k), torso: lerp(-87, -58, k),
    arms: [[lerp(70, 4, k), lerp(65, -4, k)]],
    legs: [at(276, ankleY, -1), [lerp(31, 0, k), lerp(40, 4, k), -10]],
  }), { camera: seated, contacts: [['near.leg.ankle']] });

  define('calisthenics_sumo_squat', (k) => front({
    y: lerp(283, 348, k),
    legs: [at(176, ankleY, 1, 156), at(364, ankleY, -1, 24)],
    arms: [at(267, 249 + 49 * k, 1), at(273, 249 + 49 * k, -1)],
  }), { contacts: [['left.leg.ankle'], ['right.leg.ankle']] });

  define('calisthenics_squat_to_calf_raise', (_, p) => {
    const [x, y, drop, rise] = keyframes(p, [
      [0, 270, 265, 0, 0], [0.31, 207, 350, 1, 0],
      [0.59, 270, 265, 0, 0], [0.78, 282, 239, 0, 1], [1, 270, 265, 0, 0],
    ]);
    return side({
      x, y, torso: lerp(-90, -55, drop), arms: [[lerp(80, 7, drop), lerp(84, 7, drop)]],
      legs: [at(276 + 14 * rise, ankleY - 26 * rise, -1, 64 * rise)],
    });
  }, { camera: wide, cycle: 3.5 });

  function burpee(p, step) {
    const [x, y, tilt, waist, wristX, wristY, footX, lift] = keyframes(p, [
      [0, 250, 266, -88, 0, 272, 281, 255, 0],
      [0.21, 231, 352, -41, 1, 322, 422, 255, 0],
      [0.4, 233, 357, -7, 1, 379, 422, 106, 0],
      [0.55, 232, 357, -7, 1, 379, 422, 106, 0],
      [0.68, 231, 352, -42, 1, 322, 422, 254, 0],
      [0.76, 242, 302, -72, 0.3, 340, 316, 255, 0],
      [0.87, 249, step ? 266 : 230, -90, 0, step ? 273 : 301, step ? 275 : 47, 255, step ? 0 : 36],
      [1, 250, 266, -88, 0, 272, 281, 255, 0],
    ]);
    const stride = step ? 35 * Math.sin(p * 4 * Math.PI) * waist : 0;
    return side({
      x, y, torso: tilt, mat,
      arms: [at(wristX, wristY, 1), at(wristX - 12, wristY + 1, -1)],
      legs: [at(footX + stride, ankleY - lift, -1), at(footX - stride + 10, ankleY - lift - 10 * waist, -1)],
    });
  }
  define('hiit_burpee', (_, p) => burpee(p, false), { camera: [-8, -38, 556, 556], cycle: 3.4, poster: 0.44 });
  define('hiit_step_back_burpee', (_, p) => burpee(p, true), { camera: wide, cycle: 4, poster: 0.47 });

  define('hiit_march_in_place', (_, p) => {
    const s = Math.sin(p * 2 * Math.PI);
    const liftingLeg = (q) => at(275 + 73 * Math.max(q, 0), ankleY - 79 * Math.max(q, 0), -1, 8);
    return side({
      y: 264 + 3 * Math.abs(s), arms: [[84 + 27 * s, 56 + 23 * s], [84 - 27 * s, 56 - 23 * s]],
      legs: [liftingLeg(s), liftingLeg(-s)],
    });
  }, { cycle: 1.8, repeats: 2, poster: 0.25 });

  function skater(p, airborne) {
    const balance = Math.cos(2 * Math.PI * p);
    const jump = airborne ? 31 * Math.abs(Math.sin(2 * Math.PI * p)) : 0;
    const x = 270 + 78 * balance;
    const y = 314 - jump;
    const swing = Math.sin(2 * Math.PI * p);
    return front({
      x, y, torso: -90 + 16 * balance,
      arms: [[103 + 37 * balance, 11], [77 + 37 * balance, 168]],
      legs: [
        at(x - 35 + 72 * Math.max(0, balance), ankleY - jump - 35 * Math.max(0, balance), 1, 170 + 30 * swing),
        at(x + 35 - 72 * Math.max(0, -balance), ankleY - jump - 35 * Math.max(0, -balance), -1, 10 + 30 * swing),
      ],
    });
  }
  define('hiit_skater_jump', (_, p) => skater(p, true), { camera: wide, cycle: 2.2, repeats: 2 });
  define('hiit_skater_step', (_, p) => skater(p, false), { camera: wide, cycle: 2.7, poster: 0.43 });

  define('hiit_jump_lunge', (_, p) => {
    const split = 78 * Math.cos(2 * Math.PI * p);
    const lift = 67 * Math.abs(Math.sin(2 * Math.PI * p));
    return side({
      y: 329 - lift, torso: -86, arms: [[79, 25 + split * 0.45], [75, 25 - split * 0.45]],
      legs: [at(270 + split, ankleY - lift * .87, -1, 13 - split / 6),
        at(270 - split, ankleY - lift * .87, -1, 13 + split / 6)],
    });
  }, { camera: wide, cycle: 2.1, repeats: 2 });

  define('hiit_side_shuffle', (_, p) => {
    const shift = 82 * Math.sin(2 * Math.PI * p);
    const stride = 38 * Math.sin(6 * Math.PI * p);
    const lift = 14 * Math.sin(6 * Math.PI * p);
    return front({
      x: 270 + shift, y: 310, arms: [[106, 20], [74, 160]],
      legs: [at(211 + shift + stride, ankleY - Math.max(0, lift), 1, 169),
        at(329 + shift - stride, ankleY + Math.min(0, lift), -1, 11)],
    });
  }, { camera: wide, cycle: 3.2 });

  function jump(p, star) {
    const [jumpHeight, squat] = keyframes(p, [
      [0, 0, 0], [0.2, 0, 1], [0.45, 69, 0],
      [0.66, 0, 0.9], [0.85, 0, 0], [1, 0, 0],
    ]);
    const reach = jumpHeight / 69;
    const spread = 31 + (star ? 77 * reach : 7 * reach);
    return front({
      y: 269 + 62 * squat - jumpHeight,
      arms: [
        [lerp(106, star ? 221 : 256, reach), lerp(103, star ? 220 : 255, reach)],
        [lerp(74, star ? -41 : -76, reach), lerp(77, star ? -40 : -75, reach)],
      ],
      legs: [at(270 - spread, ankleY - jumpHeight - 9 * reach, 1, 170),
        at(270 + spread, ankleY - jumpHeight - 9 * reach, -1, 10)],
    });
  }
  define('hiit_star_jack', (_, p) => jump(p, true), { camera: [-10, -38, 560, 560], cycle: 2, repeats: 2, poster: 0.45 });
  define('hiit_jump_and_reach', (_, p) => jump(p, false), { camera: [-10, -38, 560, 560], cycle: 2, repeats: 2, poster: 0.45 });

  define('hiit_forward_linear_jump', (_, p) => {
    const [x, crouch, lift, arm] = keyframes(p, [
      [0, 207, 0, 0, 85], [0.11, 207, 1, 0, 123],
      [0.245, 267, 0, 61, -32], [0.38, 328, 0, 0, 62],
      [0.44, 328, 0.85, 0, 82], [0.54, 328, 0, 0, 85],
      [0.64, 328, 1, 0, 55], [0.765, 267, 0, 56, 116],
      [0.89, 207, 0, 0, 94], [0.94, 207, 0.76, 0, 85], [1, 207, 0, 0, 85],
    ]);
    return side({
      x, y: 265 + 57 * crouch - lift, torso: -86 + 30 * crouch, arms: [[arm, arm + 8]],
      legs: [at(x + 5, ankleY - lift, -1), at(x - 6, ankleY - lift, -1)],
    });
  }, { camera: wide, cycle: 3.8, poster: 0.245 });
})();
