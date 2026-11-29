// Pechadas · vista lateral. Puntas de los pies y manos fijas en el suelo;
// el cuerpo baja como una plancha rígida que pivota sobre los pies y los
// codos se doblan hacia atrás.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const TOE = R.v(150, FLOOR - 4);
  const BODY = R.L.shin + R.L.thigh + R.L.torso;
  const ARM = R.L.upperArm + R.L.forearm;
  const TOP = R.rad(22);
  const BOTTOM = R.rad(7.5);

  function body(theta) {
    const u = R.v(Math.cos(theta), -Math.sin(theta));
    const footDir = R.v(Math.sin(theta), Math.cos(theta));
    const ankle = R.sub(TOE, R.mul(footDir, R.L.foot - 4));
    const knee = R.add(ankle, R.mul(u, R.L.shin));
    const hip = R.add(knee, R.mul(u, R.L.thigh));
    const shoulder = R.add(hip, R.mul(u, R.L.torso));
    return { u, ankle, knee, hip, shoulder };
  }

  // Muñeca fija bajo el hombro en la posición alta (brazos casi extendidos).
  const top = body(TOP);
  const WRIST = R.v(top.shoulder.x + 4, top.shoulder.y + ARM - 2);

  function side(b, dx) {
    const o = R.v(dx, 0);
    const shoulder = R.add(b.shoulder, o);
    const wrist = R.add(WRIST, o);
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
        ankle: R.add(b.ankle, o),
        heel: R.add(R.add(b.ankle, o), R.mul(b.u, -6)),
        toe: R.add(TOE, o),
      },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_push_up',
    camera: [100, 176, 380, 380],
    duration: 6,
    cycle: 3,
    posterTime: 1.6,
    contacts: [['near.arm.wrist'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.12, 0.4, 0.08);
      const b = body(R.lerp(TOP, BOTTOM, k));
      const neck = R.add(b.shoulder, R.mul(b.u, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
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
