// Sentadilla goblet · vista lateral. La mancuerna se sostiene vertical contra
// el pecho con las dos manos y los codos hacia abajo. Los pies quedan planos y
// fijos; la cadera baja atrás y abajo mientras el pecho se mantiene erguido y
// la mancuerna actúa de contrapeso.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const CYCLE = 3.5;
  const ANKLE = R.v(276, FLOOR - 20);
  const HIP_TOP = R.v(270, ANKLE.y - (R.L.shin + R.L.thigh) + 3);
  const HIP_BOTTOM = R.v(192, 352);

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

  window.FITLIFE_EXERCISE = {
    id: 'strength_goblet_squat',
    camera: [80, 70, 390, 390],
    duration: 7,
    cycle: CYCLE,
    posterTime: 1.7,
    contacts: [['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, CYCLE), 0.1, 0.4, 0.1);
      const hip = R.lerpV(HIP_TOP, HIP_BOTTOM, k);
      const lean = R.lerp(4, 32, k);
      const u = R.v(Math.sin(R.rad(lean)), -Math.cos(R.rad(lean)));
      const n = R.v(Math.cos(R.rad(lean)), Math.sin(R.rad(lean))); // hacia delante del tronco
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26 + 4, u.y * 26));
      const center = R.add(R.add(hip, R.mul(u, 84)), R.mul(n, 38));
      const grip = R.add(center, R.mul(u, 16));
      const arm = (dx) => {
        const s = R.add(shoulder, R.v(dx, 0));
        const target = R.add(grip, R.v(dx * 0.5, 0));
        const elbow = R.ik(s, target, R.L.upperArm, R.L.forearm, 1);
        return { shoulder: s, elbow, wrist: target, hand: R.add(target, R.mul(R.norm(R.sub(target, elbow)), 8)) };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        near: { arm: arm(0), leg: leg(hip, 0) },
        far: { arm: arm(-6), leg: leg(hip, -7) },
        front: R.dumbbellSide(center, u, false),
      };
    },
  };
})();
