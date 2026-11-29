// Pechadas con rodillas apoyadas · vista lateral. Rodillas y manos fijas sobre
// la colchoneta; el cuerpo baja en una sola línea de cabeza a rodillas
// pivotando sobre ellas, y las piernas quedan elevadas por detrás.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const KNEE = R.v(170, MAT_TOP - 11);
  const WRIST = R.v(0, MAT_TOP - 8.5);
  const LINE = R.L.thigh + R.L.torso;

  function body(theta) {
    const u = R.v(Math.cos(theta), -Math.sin(theta));
    const hip = R.add(KNEE, R.mul(u, R.L.thigh));
    const shoulder = R.add(hip, R.mul(u, R.L.torso));
    return { u, hip, shoulder };
  }

  // Posición alta: brazos casi extendidos (hombro a 115 px de la muñeca).
  const TOP = Math.asin((KNEE.y - (WRIST.y - 114.5)) / LINE);
  WRIST.x = body(TOP).shoulder.x + 5;
  const BOTTOM = (function () {
    for (let a = TOP; a > R.rad(4); a -= 0.0005) {
      const b = body(a);
      if (Math.hypot(b.shoulder.x - WRIST.x, b.shoulder.y - WRIST.y) <= 64) return a;
    }
    return TOP;
  })();

  // Las piernas descansan sobre las rodillas y los pies cuelgan elevados.
  const ANKLE_OFF = R.polar(R.v(0, 0), 205, R.L.shin);

  function side(b, dx) {
    const o = R.v(dx, 0);
    const shoulder = R.add(b.shoulder, o);
    const wrist = R.add(WRIST, o);
    const knee = R.add(KNEE, o);
    const ankle = R.add(knee, ANKLE_OFF);
    return {
      arm: {
        shoulder,
        elbow: R.ik(shoulder, wrist, R.L.upperArm, R.L.forearm, +1),
        wrist,
        hand: R.add(wrist, R.v(14, 2)),
      },
      leg: {
        hip: R.add(b.hip, o),
        knee,
        ankle,
        heel: ankle,
        toe: R.add(ankle, R.polar(R.v(0, 0), 115, 24)),
      },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'calisthenics_knee_push_up',
    camera: [KNEE.x - 135, 175, 380, 380],
    duration: 7.2,
    cycle: 3.6,
    posterTime: 1.9,
    contacts: [['near.arm.wrist'], ['near.leg.knee']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.6), 0.12, 0.4, 0.08);
      const b = body(R.lerp(TOP, BOTTOM, k));
      const neck = R.add(b.shoulder, R.mul(b.u, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(KNEE.x - 150, WRIST.x + 110, FLOOR),
        hip: b.hip,
        shoulder: b.shoulder,
        neck,
        head: R.add(neck, R.mul(b.u, R.L.headR + 4)),
        near: side(b, 0),
        far: side(b, -7),
      };
    },
  };
})();
