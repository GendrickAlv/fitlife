// Puente de gluteos · vista lateral. Cabeza, hombros, manos y pies quedan
// fijos en el suelo; la cadera sube hasta alinear hombros, cadera y rodillas
// y baja despacio. La rodilla se calcula con cinematica inversa desde el pie.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const SHOULDER = R.v(160, 412);
  const ANKLE = R.v(338, FLOOR - 20);
  const WRIST = R.v(274, FLOOR - 12);
  const TOP = R.rad(24);

  function leg(hip, dx) {
    const o = R.v(dx, 0);
    const h = R.add(hip, o);
    const a = R.add(ANKLE, o);
    return {
      hip: h,
      knee: R.ik(h, a, R.L.thigh, R.L.shin, -1),
      ankle: a,
      heel: R.add(a, R.v(-10, 8)),
      toe: R.add(a, R.v(30, 12)),
    };
  }

  function arm(dx) {
    const s = R.add(SHOULDER, R.v(dx, 0));
    const w = R.add(WRIST, R.v(dx, 0));
    return { shoulder: s, elbow: R.ik(s, w, R.L.upperArm, R.L.forearm, -1), wrist: w, hand: R.add(w, R.v(14, 2)) };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_glute_bridge',
    camera: [80, 229, 310, 310],
    duration: 7,
    cycle: 3.5,
    posterTime: 2.0,
    contacts: [['near.arm.shoulder'], ['near.arm.wrist'], ['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.5), 0.1, 0.4, 0.15);
      const th = R.lerp(0, TOP, k);
      const hip = R.add(SHOULDER, R.v(Math.cos(th) * R.L.torso, -Math.sin(th) * R.L.torso));
      const neck = R.add(SHOULDER, R.v(-14, 0));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(85, 395, FLOOR),
        hip,
        shoulder: SHOULDER,
        neck,
        head: R.add(neck, R.v(-26, 2)),
        near: { arm: arm(0), leg: leg(hip, 0) },
        far: { arm: arm(-7), leg: leg(hip, -7) },
      };
    },
  };
})();
