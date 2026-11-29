// Sentadilla con salto · vista lateral. Baja a una sentadilla con los brazos
// atrás, extiende caderas, rodillas y tobillos para despegar con los brazos
// al frente y arriba, y aterriza flexionando las rodillas para amortiguar
// antes de volver a la posición de pie.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const ANK = R.v(276, FLOOR - 20); // tobillo con el pie plano
  const REL_TOP = R.v(-6, -158); // cadera respecto al tobillo, de pie
  const REL_BOT = R.v(-84, -68); // cadera respecto al tobillo, abajo
  const JUMP = 32;
  const CYCLE = 3;
  const T_TAKEOFF = 1.42;
  const T_LAND = 2.1;

  // Interpolación por tramos con suavizado entre fotogramas clave.
  function keys(table, t) {
    if (t <= table[0][0]) return table[0][1];
    for (let i = 1; i < table.length; i += 1) {
      if (t <= table[i][0]) {
        const [t0, v0] = table[i - 1];
        const [t1, v1] = table[i];
        return R.lerp(v0, v1, R.smooth((t - t0) / (t1 - t0)));
      }
    }
    return table[table.length - 1][1];
  }

  const K = [[0, 0], [0.3, 0], [1.0, 1], [1.15, 1], [1.42, 0], [1.9, 0], [2.35, 0.9], [3, 0]];
  const DELTA = [[0, 0], [1.15, 0], [1.42, 38], [1.75, 40], [2.05, 12], [2.2, 0], [3, 0]];
  const ARM = [[0, 88], [0.3, 88], [1.0, 130], [1.15, 132], [1.75, -35], [2.1, 25], [2.4, 45], [3, 88]];

  const rot = (x, y, deg) => {
    const a = R.rad(deg);
    return R.v(x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a));
  };

  window.FITLIFE_EXERCISE = {
    id: 'hiit_squat_jump',
    camera: [50, 0, 452, 452],
    duration: 6,
    cycle: CYCLE,
    posterTime: 1.75,
    contacts: [],
    pose(t) {
      const c = ((t % CYCLE) + CYCLE) % CYCLE;
      const k = keys(K, c);
      const delta = keys(DELTA, c);
      let hgt = 0;
      if (c > T_TAKEOFF && c < T_LAND) {
        const u = (c - T_TAKEOFF) / (T_LAND - T_TAKEOFF);
        hgt = JUMP * 4 * u * (1 - u);
      }
      const armAngle = keys(ARM, c);
      const toeNear = R.v(ANK.x + 30, FLOOR - 8 - hgt);
      const ankleNear = R.sub(toeNear, rot(30, 12, delta));
      const hip = R.add(ankleNear, R.lerpV(REL_TOP, REL_BOT, k));
      const lean = R.lerp(4, 44, k);
      const u = R.v(Math.sin(R.rad(lean)), -Math.cos(R.rad(lean)));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26 + 4, u.y * 26));
      const leg = (dx) => {
        const h = R.add(hip, R.v(dx, 0));
        const toe = R.add(toeNear, R.v(dx, 0));
        const ankle = R.add(ankleNear, R.v(dx, 0));
        return {
          hip: h,
          knee: R.ik(h, ankle, R.L.thigh, R.L.shin, -1),
          ankle,
          heel: R.add(toe, rot(-40, -4, delta)),
          toe,
        };
      };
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
        near: { arm: arm(0), leg: leg(0) },
        far: { arm: arm(-6), leg: leg(-7) },
      };
    },
  };
})();
