// Remo con mancuerna a una mano · vista lateral. La mano y la rodilla de un
// lado se apoyan en el banco (lado lejano), el pie contrario queda en el
// suelo y el torso se mantiene estable. El brazo cercano lleva la mancuerna
// desde la extension completa hasta el costado, con el codo hacia la cadera.
// Se muestra un solo lado; se repite con el otro.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const BENCH_TOP = 368;
  const HIP = R.v(258, 265);
  const TORSO = R.v(Math.cos(R.rad(-12)), Math.sin(R.rad(-12)));
  const SHOULDER = R.add(HIP, R.mul(TORSO, R.L.torso));
  const NEAR_ANKLE = R.v(210, FLOOR - 20);
  const SUPPORT_WRIST = R.v(SHOULDER.x + 38, 350);
  const KNEE_FAR = R.v(HIP.x - 7, 349);
  const W_DOWN = R.v(SHOULDER.x, SHOULDER.y + 112);
  const W_UP = R.v(SHOULDER.x - 52, SHOULDER.y + 38);

  function dumbbell(p, far) {
    return R.dumbbellSide(p, R.v(1, 0), far);
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_dumbbell_row',
    camera: [125, 150, 320, 320],
    duration: 7,
    cycle: 3.5,
    posterTime: 1.9,
    contacts: [['far.arm.wrist'], ['far.leg.knee'], ['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.5), 0.1, 0.4, 0.1);
      const w = R.lerpV(W_DOWN, W_UP, k);
      const nearShoulder = SHOULDER;
      const farShoulder = R.add(SHOULDER, R.v(-7, 0));
      const nearArm = {
        shoulder: nearShoulder,
        elbow: R.ik(nearShoulder, w, R.L.upperArm, R.L.forearm, +1),
        wrist: w,
        hand: R.add(w, R.v(4, 0)),
      };
      const sw = R.add(SUPPORT_WRIST, R.v(-7, 0));
      const farArm = {
        shoulder: farShoulder,
        elbow: R.ik(farShoulder, sw, R.L.upperArm, R.L.forearm, +1),
        wrist: sw,
        hand: R.add(sw, R.v(2, 6)),
      };
      const nearLeg = {
        hip: HIP,
        knee: R.ik(HIP, NEAR_ANKLE, R.L.thigh, R.L.shin, -1),
        ankle: NEAR_ANKLE,
        heel: R.add(NEAR_ANKLE, R.v(-10, 8)),
        toe: R.add(NEAR_ANKLE, R.v(30, 12)),
      };
      const fh = R.add(HIP, R.v(-7, 0));
      const fankle = R.add(KNEE_FAR, R.v(-R.L.shin, 0));
      const farLeg = { hip: fh, knee: KNEE_FAR, ankle: fankle, heel: fankle, toe: R.add(fankle, R.v(-22, 10)) };
      const neck = R.add(SHOULDER, R.mul(TORSO, R.L.neck));
      const head = R.add(neck, R.v(TORSO.x * 26, TORSO.y * 26 + 5));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.bench(240, 425, BENCH_TOP, FLOOR),
        hip: HIP,
        shoulder: SHOULDER,
        neck,
        head,
        near: { arm: nearArm, leg: nearLeg },
        far: { arm: farArm, leg: farLeg },
        front: dumbbell(w, false),
      };
    },
  };
})();
