// Postura del niño · vista lateral. Entrada desde cuatro apoyos: la cadera se
// sienta hacia los talones, el torso se pliega sobre los muslos, la frente baja
// a la colchoneta y los brazos se estiran al frente. Se mantiene y se regresa
// a cuatro apoyos. Rodillas, espinillas y empeines quedan fijos.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const KNEE = R.v(235, MAT_TOP - 11);
  const ANKLE = R.v(KNEE.x - R.L.shin, KNEE.y);
  const TOE = R.v(ANKLE.x - 25, MAT_TOP - 6.5);

  // Inicio (cuatro apoyos).
  const HIP0_ANG = -90;
  const S0 = R.v(0, 0);
  S0.y = MAT_TOP - 8.5 - 114;
  const H0 = R.v(KNEE.x, KNEE.y - R.L.thigh);
  S0.x = H0.x + Math.sqrt(R.L.torso * R.L.torso - Math.pow(H0.y - S0.y, 2));
  const W0 = R.v(S0.x, MAT_TOP - 8.5);
  const PHI0 = Math.atan2(S0.y - H0.y, S0.x - H0.x) * 180 / Math.PI;
  // Final (postura del niño): la cadera descansa casi sobre el talón.
  const HIP1_DY = -35;
  const HIP1_ANG = Math.atan2(HIP1_DY, -Math.sqrt(R.L.thigh * R.L.thigh - HIP1_DY * HIP1_DY)) * 180 / Math.PI; // ≈ -155°
  const PHI1 = 12;

  function state(t) {
    const seg = (a, b) => Math.min(1, Math.max(0, (t - a) / (b - a)));
    return R.smooth(seg(0.5, 2.7)) - R.smooth(seg(5.5, 7.5));
  }

  function build(k, dx) {
    const o = R.v(dx, 0);
    const hip = R.add(R.add(KNEE, R.polar(R.v(0, 0), R.lerp(HIP0_ANG, HIP1_ANG, k), R.L.thigh)), o);
    const phi = R.lerp(PHI0, PHI1, k);
    const shoulder = R.add(hip, R.polar(R.v(0, 0), phi, R.L.torso));
    const S1x = shoulder.x;
    const wrist = R.v(R.lerp(W0.x + dx, S1x + 117 * k + (1 - k) * 0, k), MAT_TOP - 8.5);
    const knee = R.add(KNEE, o);
    const ankle = R.add(ANKLE, o);
    return {
      hip,
      shoulder,
      arm: {
        shoulder,
        elbow: R.ik(shoulder, wrist, R.L.upperArm, R.L.forearm, +1),
        wrist,
        hand: R.add(wrist, R.v(14, 1)),
      },
      leg: { hip, knee, ankle, heel: ankle, toe: R.add(TOE, o) },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'yoga_child_pose',
    camera: [88, 205, 310, 310],
    duration: 8,
    cycle: 8,
    posterTime: 4,
    contacts: [['near.leg.knee'], ['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = state(t);
      const n = build(k, 0);
      const f = build(k, -7);
      const headA = R.lerp(-10, 4, k);
      const neck = R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(80, 440, FLOOR),
        hip: n.hip,
        shoulder: n.shoulder,
        neck,
        head: R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck + R.L.headR + 4)),
        near: { arm: n.arm, leg: n.leg },
        far: { arm: f.arm, leg: f.leg },
      };
    },
  };
})();
