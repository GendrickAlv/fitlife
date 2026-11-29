// Escaladores · vista lateral en plancha alta. Las manos quedan fijas bajo los
// hombros y el tronco no se mueve; una rodilla sube hacia el pecho mientras el
// pie de la otra pierna sigue apoyado, y después se alternan. Ritmo suave para
// la demostración: una pierna cada 1,6 s.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const FOOT = 26;
  const WRIST = R.v(430, MAT_TOP - 8.5);
  const SHOULDER = R.add(WRIST, R.v(-6, -115));
  // Cadera algo elevada (plancha alta) para que la rodilla pase sin tocar el suelo.
  const HIP_DY = 334 - SHOULDER.y;
  const HIP = R.add(SHOULDER, R.v(-Math.sqrt(R.L.torso * R.L.torso - HIP_DY * HIP_DY), HIP_DY));
  const FOOT_VEC = R.v(9.7, 24.1);
  const ANKLE_BACK = R.v(HIP.x - Math.sqrt(161 * 161 - Math.pow(MAT_TOP - 6.5 - FOOT_VEC.y - HIP.y, 2)), MAT_TOP - 6.5 - FOOT_VEC.y);
  const ANKLE_FRONT = R.add(HIP, R.v(9, 58));

  // Una pierna: e = 0 pie atrás apoyado, e = 1 rodilla al pecho.
  function leg(e, dx) {
    const o = R.v(dx, 0);
    const hip = R.add(HIP, o);
    const ankle = R.add(R.add(R.lerpV(ANKLE_BACK, ANKLE_FRONT, e), R.v(0, -6 * Math.sin(Math.PI * e))), o);
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel: ankle,
      toe: R.add(ankle, FOOT_VEC),
    };
  }

  function arm(dx) {
    const o = R.v(dx, 0);
    const sh = R.add(SHOULDER, o);
    const w = R.add(WRIST, o);
    return {
      shoulder: sh,
      elbow: R.ik(sh, w, R.L.upperArm, R.L.forearm, +1),
      wrist: w,
      hand: R.add(w, R.v(14, 2)),
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'hiit_mountain_climber',
    camera: [135, 165, 370, 370],
    duration: 6.4,
    cycle: 3.2,
    posterTime: 0.8,
    contacts: [['near.arm.wrist'], ['far.arm.wrist']],
    pose(t) {
      const p = R.phase(t, 3.2);
      const half = p < 0.5 ? p * 2 : (p - 0.5) * 2;
      const e = R.rep(half, 0.06, 0.4, 0.12);
      const eNear = p < 0.5 ? e : 0;
      const eFar = p < 0.5 ? 0 : e;
      const u = R.norm(R.sub(SHOULDER, HIP));
      const neck = R.add(SHOULDER, R.mul(u, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(120, 520, FLOOR),
        hip: HIP,
        shoulder: SHOULDER,
        neck,
        head: R.add(neck, R.mul(u, R.L.headR + 4)),
        near: { arm: arm(0), leg: leg(eNear, 0) },
        far: { arm: arm(-7), leg: leg(eFar, -7) },
      };
    },
  };
})();
