// Postura de la cobra · vista lateral. Boca abajo, con la pelvis, las piernas
// y los empeines apoyados; las manos quedan fijas junto al pecho y, al
// empujar, el pecho se eleva arqueando la columna mientras la cadera sigue en
// el suelo. Se mantiene y se baja con control.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const HIP = R.v(250, MAT_TOP - 23.5);
  const WRIST = R.v(HIP.x + 78, MAT_TOP - 8.5);
  const TOP_DEG = 44;

  // Piernas estiradas y planas hacia atrás: cadera, rodilla, tobillo y pie apoyados.
  const KNEE = R.add(HIP, R.v(-Math.sqrt(R.L.thigh * R.L.thigh - 64), 8));
  const ANKLE = R.add(KNEE, R.v(-Math.sqrt(R.L.shin * R.L.shin - 20), 4.5));
  const TOE = R.add(ANKLE, R.v(-25.7, 4.5));

  function state(t) {
    const seg = (a, b) => Math.min(1, Math.max(0, (t - a) / (b - a)));
    return R.smooth(seg(0.5, 2.8)) - R.smooth(seg(5.2, 7.5));
  }

  function build(k, dx) {
    const o = R.v(dx, 0);
    const hip = R.add(HIP, o);
    const shoulder = R.add(hip, R.polar(R.v(0, 0), -TOP_DEG * k, R.L.torso));
    const wrist = R.add(WRIST, o);
    return {
      hip,
      shoulder,
      arm: {
        shoulder,
        elbow: R.ik(shoulder, wrist, R.L.upperArm, R.L.forearm, +1),
        wrist,
        hand: R.add(wrist, R.v(14, 2)),
      },
      leg: {
        hip,
        knee: R.add(KNEE, o),
        ankle: R.add(ANKLE, o),
        heel: R.add(ANKLE, o),
        toe: R.add(TOE, o),
      },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'yoga_cobra',
    camera: [25, 175, 400, 400],
    duration: 8,
    cycle: 8,
    posterTime: 4,
    contacts: [['near.leg.hip'], ['near.leg.knee'], ['near.leg.ankle'], ['near.leg.toe'], ['near.arm.wrist']],
    pose(t) {
      const k = state(t);
      const n = build(k, 0);
      const f = build(k, -7);
      const headA = R.lerp(-4, -50, k);
      const neck = R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(40, 420, FLOOR),
        hip: n.hip,
        shoulder: n.shoulder,
        neck,
        head: R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck + R.L.headR + 4)),
        spineBend: 14 * k,
        near: { arm: n.arm, leg: n.leg },
        far: { arm: f.arm, leg: f.leg },
      };
    },
  };
})();
