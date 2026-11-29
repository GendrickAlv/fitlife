// Pechadas inclinadas · vista lateral. Las manos se apoyan en un banco firme;
// los pies quedan fijos en el suelo y el cuerpo baja como una tabla rígida
// que pivota sobre las puntas, con los codos doblándose hacia atrás.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const BODY = R.L.shin + R.L.thigh + R.L.torso;
  const FOOT = 26;
  const BENCH_TOP = 350; // eje del tablero; la superficie queda 8 px más arriba
  const WRIST = R.v(366, BENCH_TOP - 8 - 8.5);
  const TOE = R.v(0, FLOOR - 8);

  function body(theta) {
    const u = R.v(Math.cos(theta), -Math.sin(theta));
    const footDir = R.v(Math.sin(theta), Math.cos(theta));
    const ankle = R.sub(TOE, R.mul(footDir, FOOT));
    const knee = R.add(ankle, R.mul(u, R.L.shin));
    const hip = R.add(knee, R.mul(u, R.L.thigh));
    const shoulder = R.add(hip, R.mul(u, R.L.torso));
    return { u, ankle, knee, hip, shoulder };
  }

  // Ángulo de la tabla en la posición alta: brazos casi extendidos.
  function solveTop() {
    let lo = R.rad(20);
    let hi = R.rad(75);
    for (let i = 0; i < 60; i += 1) {
      const mid = (lo + hi) / 2;
      const b = body(mid);
      if (WRIST.y - b.shoulder.y > 113) hi = mid; else lo = mid;
    }
    return (lo + hi) / 2;
  }
  // Se coloca la punta del pie para que el hombro quede 26 px detrás de la muñeca.
  TOE.x = 0;
  const TOP = solveTop();
  TOE.x = WRIST.x - 26 - body(TOP).shoulder.x;
  const topShoulder = body(TOP).shoulder;
  // Posición baja: el pecho se acerca al banco.
  function solveBottom() {
    // Primer ángulo, bajando desde arriba, en que el hombro queda a 66 px de la muñeca.
    for (let a = TOP; a > R.rad(10); a -= 0.0005) {
      const b = body(a);
      if (Math.hypot(b.shoulder.x - WRIST.x, b.shoulder.y - WRIST.y) <= 66) return a;
    }
    return TOP;
  }
  const BOTTOM = solveBottom();

  function side(b, dx) {
    const o = R.v(dx, 0);
    const shoulder = R.add(b.shoulder, o);
    const wrist = R.add(WRIST, o);
    const ankle = R.add(b.ankle, o);
    return {
      arm: {
        shoulder,
        elbow: R.ik(shoulder, wrist, R.L.upperArm, R.L.forearm, +1),
        wrist,
        hand: R.add(wrist, R.v(14, 2)),
      },
      leg: {
        hip: R.add(b.hip, o),
        knee: R.add(b.knee, o),
        ankle,
        heel: R.add(ankle, R.mul(b.u, -6)),
        toe: R.add(TOE, o),
      },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'calisthenics_incline_push_up',
    camera: [TOE.x - 50, 140, 372, 372],
    duration: 7.2,
    cycle: 3.6,
    posterTime: 1.9,
    contacts: [['near.arm.wrist'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.6), 0.12, 0.4, 0.08);
      const b = body(R.lerp(TOP, BOTTOM, k));
      const neck = R.add(b.shoulder, R.mul(b.u, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.bench(WRIST.x - 22, WRIST.x + 96, BENCH_TOP, FLOOR),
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
