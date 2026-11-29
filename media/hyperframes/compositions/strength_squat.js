// Sentadilla sin carga · vista lateral. Los pies quedan planos y fijos; la
// cadera baja hacia atrás, las rodillas avanzan sobre los pies y el tronco se
// inclina para mantener el peso sobre el medio del pie. Los brazos se elevan
// al frente como contrapeso.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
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
    id: 'strength_squat',
    camera: [80, 70, 390, 390],
    duration: 6,
    cycle: 3,
    posterTime: 1.55,
    contacts: [['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.12, 0.4, 0.08);
      const hip = R.lerpV(HIP_TOP, HIP_BOTTOM, k);
      const lean = R.lerp(4, 44, k); // grados desde la vertical, hacia delante
      const u = R.v(Math.sin(R.rad(lean)), -Math.cos(R.rad(lean)));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26 + 4, u.y * 26));
      const armAngle = R.lerp(84, 2, k); // 90 = colgando, 0 = al frente
      const arm = (dx) => {
        const s = R.add(shoulder, R.v(dx, 0));
        const elbow = R.polar(s, armAngle, R.L.upperArm);
        const wrist = R.polar(elbow, armAngle, R.L.forearm);
        return { shoulder: s, elbow, wrist, hand: R.polar(wrist, armAngle, 8) };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        near: { arm: arm(0), leg: leg(hip, 0) },
        far: { arm: arm(-6), leg: leg(hip, -7) },
      };
    },
  };
})();
