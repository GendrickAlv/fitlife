// Rodillas altas · vista lateral. Trote en el sitio: cada rodilla sube hasta
// la altura de la cadera con el muslo casi horizontal mientras el otro pie
// apoya sobre la punta; los brazos se balancean en oposición a las piernas.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const CYCLE = 1.6; // un ciclo = una zancada de cada pierna
  const A0 = R.v(258, FLOOR - 20); // tobillo de apoyo
  const HIP_X = 262;
  const LEAN = 3;

  const rot = (x, y, deg) => {
    const a = R.rad(deg);
    return R.v(x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a));
  };

  function leg(hip, dx, q) {
    let ankle = R.add(A0, R.v(dx, 0));
    let delta = 0;
    if (q < 0.5) {
      const u = q / 0.5;
      const s = Math.sin(Math.PI * u);
      ankle = R.add(ankle, R.v(86 * s - 28 * Math.sin(2 * Math.PI * u), -66 * s));
      delta = 30 * s;
    }
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel: R.add(ankle, rot(-10, 8, delta)),
      toe: R.add(ankle, rot(30, 12, delta)),
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'hiit_high_knees',
    camera: [100, 76, 380, 380],
    duration: 6.4,
    cycle: CYCLE,
    posterTime: 0.4,
    contacts: [],
    pose(t) {
      const p = R.phase(t, CYCLE);
      const bob = 5 * (0.5 - 0.5 * Math.cos(4 * Math.PI * p));
      const hip = R.v(HIP_X, 264 - bob);
      const u = R.v(Math.sin(R.rad(LEAN)), -Math.cos(R.rad(LEAN)));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26 + 3, u.y * 26));
      const swing = Math.sin(2 * Math.PI * p);
      const arm = (dx, sgn) => {
        const s = R.add(shoulder, R.v(dx, 0));
        const a1 = 90 + sgn * 38 * swing;
        const elbow = R.polar(s, a1, R.L.upperArm);
        const wrist = R.polar(elbow, a1 - 88, R.L.forearm);
        return { shoulder: s, elbow, wrist, hand: R.polar(wrist, a1 - 88, 8) };
      };
      const hipN = hip;
      const hipF = R.add(hip, R.v(-7, 0));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        near: { arm: arm(0, 1), leg: leg(hipN, 0, p) },
        far: { arm: arm(-6, -1), leg: leg(hipF, -7, (p + 0.5) % 1) },
      };
    },
  };
})();
