// Press de banca con barra · vista lateral. La espalda queda apoyada en el
// banco y los pies en el suelo. La barra (vista de extremo, como un disco) baja
// en vertical hasta el pecho y se empuja de vuelta con los brazos extendidos.
// Los soportes de la barra no se dibujan.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const BENCH_TOP = 368;
  const SHOULDER = R.v(205, 337);
  const HIP = R.v(305, 337);
  const ANKLE = R.v(378, FLOOR - 20);
  const W_TOP = R.v(222, 222);
  const W_BOTTOM = R.v(240, 309);

  function leg(dx) {
    const o = R.v(dx, 0);
    const h = R.add(HIP, o);
    const a = R.add(ANKLE, o);
    return {
      hip: h,
      knee: R.ik(h, a, R.L.thigh, R.L.shin, -1),
      ankle: a,
      heel: R.add(a, R.v(-10, 8)),
      toe: R.add(a, R.v(30, 12)),
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_barbell_bench_press',
    camera: [105, 150, 330, 330],
    duration: 8,
    cycle: 4,
    posterTime: 2.2,
    contacts: [['near.arm.shoulder'], ['near.leg.hip'], ['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 4), 0.1, 0.4, 0.1);
      const w = R.lerpV(W_TOP, W_BOTTOM, k);
      const arm = (dx) => {
        const s = R.add(SHOULDER, R.v(dx, 0));
        const wr = R.add(w, R.v(dx, 0));
        return { shoulder: s, elbow: R.ik(s, wr, R.L.upperArm, R.L.forearm, +1), wrist: wr, hand: wr };
      };
      const neck = R.add(SHOULDER, R.v(-14, 0));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.bench(135, 335, BENCH_TOP, FLOOR),
        hip: HIP,
        shoulder: SHOULDER,
        neck,
        head: R.add(neck, R.v(-26, 2)),
        near: { arm: arm(0), leg: leg(0) },
        far: { arm: arm(-7), leg: leg(-7) },
        middle: R.barbellEnd(R.add(w, R.v(-7, 0)), true),
        front: R.barbellEnd(w, false),
      };
    },
  };
})();
