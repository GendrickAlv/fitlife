/*
 * Poses paramétricas para las fichas del catálogo. El rig original sigue
 * pintando la figura y las zonas musculares de cada ficha.
 */
(function () {
  'use strict';

  const R = window.FitLifeRig;
  const { L, C, v, add, sub, polar } = R;
  const exercises = Object.create(null);
  const floorY = 440;
  const standing = [46, 45, 420, 420];
  const ground = [36, 137, 468, 468];
  const seated = [35, 87, 470, 470];
  const wide = [10, 26, 520, 520];
  const ankleY = floorY - 17;

  const at = (x, y, bend, tip) => ({ x, y, bend, tip });

  function unitAt(origin, point) {
    const direction = sub(point, origin);
    return R.len(direction) < 0.01 ? v(0, 1) : R.norm(direction);
  }

  function segments(origin, spec, length1, length2, defaultBend) {
    if (Array.isArray(spec)) {
      const middle = polar(origin, spec[0], length1);
      return [middle, polar(middle, spec[1], length2), spec[2]];
    }
    const direction = unitAt(origin, spec);
    const distance = R.len(sub(spec, origin));
    const reach = Math.min(length1 + length2 - 0.01, Math.max(Math.abs(length1 - length2) + 0.01, distance));
    const endpoint = reach === distance ? v(spec.x, spec.y) : add(origin, R.mul(direction, reach));
    const middle = R.ik(origin, endpoint, length1, length2, spec.bend ?? defaultBend);
    return [middle, endpoint, spec.tip];
  }

  function arm(shoulder, spec, bend = 1) {
    const [elbow, wrist, angle] = segments(shoulder, spec, L.upperArm, L.forearm, bend);
    const hand = angle == null
        ? add(wrist, R.mul(unitAt(elbow, wrist), 8))
        : polar(wrist, angle, 13);
    return { shoulder, elbow, wrist, hand };
  }

  function leg(hip, spec, bend, foot) {
    const [knee, ankle, angle] = segments(hip, spec, L.thigh, L.shin, bend);
    const toeAngle = angle ?? foot;
    const pivot = polar(ankle, toeAngle + 90, 8);
    return {
      hip, knee, ankle,
      toe: polar(pivot, toeAngle, 24),
      heel: polar(pivot, toeAngle + 180, 10),
    };
  }

  function offset(spec, x, y) {
    return Array.isArray(spec) ? spec : { ...spec, x: spec.x + x, y: spec.y + y };
  }

  function environment({ noFloor = false, mat = null } = {}) {
    if (noFloor) return '';
    const line = R.floor(floorY);
    return mat ? line + R.mat(mat[0], mat[1], floorY) : line;
  }

  function side({
    x = 270, y = 265, torso = -90, facing = 1,
    arms = [[90, 82]], legs = [at(x + 8, ankleY, -1)],
    spine = 0, neckAngle = torso, headAngle = neckAngle, headOffset = [0, 0],
    shrug = 0, scene, props, noFloor, mat,
  } = {}) {
    const hip = v(x, y);
    const shoulder = polar(hip, torso, L.torso);
    const neck = polar(shoulder, neckAngle, L.neck);
    const head = add(polar(neck, headAngle, L.headR + 4), v(...headOffset));
    const near = {
      arm: arm(add(shoulder, v(0, -shrug)), arms[0]),
      leg: leg(hip, legs[0], -1, facing === 1 ? 0 : 180),
    };
    const far = {
      arm: arm(add(shoulder, v(-7, 1 - shrug)), arms[1] ?? offset(arms[0], -7, 1)),
      leg: leg(add(hip, v(-7, 2)), legs[1] ?? offset(legs[0], -7, 0), -1, facing === 1 ? 0 : 180),
    };
    const pose = { view: 'side', facing, hip, shoulder, neck, head, near, far, spineBend: spine };
    return { ...pose, scene: scene ?? environment({ noFloor, mat }), ...props?.(pose) };
  }

  function front({
    x = 270, y = 265, torso = -90, arms = [[105, 99], [75, 81]],
    legs = [at(x - 29, ankleY, 1, 170), at(x + 29, ankleY, -1, 10)],
    shoulderWidth = 35, hipWidth = 17, twist = 0, shrug = 0, headOffset = [0, 0],
    neckAngle = torso, headAngle = neckAngle, scene, props, noFloor, mat,
  } = {}) {
    const pelvis = v(x, y);
    const chest = polar(pelvis, torso, L.torso);
    const neck = polar(chest, neckAngle, L.neck);
    const head = add(polar(neck, headAngle, L.headR + 4), v(...headOffset));
    const member = (sign, index) => {
      const shoulder = add(polar(chest, torso + sign * 90, shoulderWidth), v(twist, -shrug));
      const hip = polar(pelvis, torso + sign * 90, hipWidth);
      return {
        arm: arm(shoulder, arms[index], -sign),
        leg: leg(hip, legs[index], -sign, sign > 0 ? 10 : 170),
      };
    };
    const pose = { view: 'front', pelvis, chest, neck, head, left: member(-1, 0), right: member(1, 1) };
    return { ...pose, scene: scene ?? environment({ noFloor, mat }), ...props?.(pose) };
  }

  function define(id, pose, {
    cycle = 3.2, repeats = 1, camera = standing, poster = 0.52, contacts = [],
  } = {}) {
    if (exercises[id]) throw new Error('Demostración duplicada: ' + id);
    exercises[id] = {
      id, cycle, duration: cycle * repeats, camera, posterTime: cycle * poster, contacts,
      pose(t) {
        const p = R.phase(t, cycle);
        return pose(R.rep(p, 0.12, 0.41, 0.13), p);
      },
    };
  }

  // Interpola por tramos con velocidad cero en la transición entre apoyos.
  function keyframes(p, frames) {
    const i = frames.findIndex(([time]) => time > p);
    if (i <= 0) return frames[i === 0 ? 0 : frames.length - 1].slice(1);
    const [start, ...a] = frames[i - 1];
    const [end, ...b] = frames[i];
    const k = R.smooth((p - start) / (end - start));
    return a.map((value, j) => R.lerp(value, b[j], k));
  }

  const line = (x1, y1, x2, y2, width = 6, color = C.equipmentLight) =>
      R.capsule(v(x1, y1), v(x2, y2), width, color);
  const target = (joint, x, y, bend, tip) => at(joint.x + x, joint.y + y, bend, tip);

  function seat(x, y, start, end, back = null) {
    return R.bench(x + start, x + end, y, floorY) +
      (back == null ? '' : line(x + back, y, x + back, y - 87, 13));
  }

  function wall(x, bottom = floorY) {
    return line(x, 106, x, bottom, 10);
  }

  function weights(pose, style = 'dumbbells') {
    const [a, b] = pose.view === 'front'
        ? [pose.left.arm, pose.right.arm] : [pose.near.arm, pose.far.arm];
    if (style === 'bar') {
      if (pose.view === 'side') return R.barbellEnd(a.hand);
      return R.capsule(v(a.hand.x - 35, a.hand.y), v(b.hand.x + 35, b.hand.y), 6, C.equipment) +
        line(a.hand.x - 29, a.hand.y - 20, a.hand.x - 29, a.hand.y + 20, 12, C.equipment) +
        line(b.hand.x + 29, b.hand.y - 20, b.hand.x + 29, b.hand.y + 20, 12, C.equipment);
    }
    if (style === 'single') return R.dumbbellEnd(a.hand);
    if (pose.view === 'side') return R.dumbbellEnd(b.hand, true) + R.dumbbellEnd(a.hand);
    return R.dumbbellSide(a.hand, v(1, 0)) + R.dumbbellSide(b.hand, v(1, 0));
  }

  window.FitLifeMotions = {
    R, exercises, at, target, side, front, define, keyframes,
    floorY, ankleY, standing, ground, seated, wide, line, seat, wall, weights,
  };
})();
