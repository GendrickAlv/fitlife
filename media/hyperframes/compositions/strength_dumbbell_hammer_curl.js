// Curl martillo con mancuernas · vista lateral. El brazo queda pegado al
// costado y solo el antebrazo gira alrededor del codo. El agarre es neutro:
// la mancuerna se ve de lado, con el mango perpendicular al antebrazo.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const ankle = R.v(262, FLOOR - 20);
  const knee = R.v(264, ankle.y - R.L.shin);
  const hip = R.v(262, knee.y - R.L.thigh);
  const shoulder = R.v(266, hip.y - R.L.torso);
  const neck = R.v(268, shoulder.y - R.L.neck);
  const head = R.v(270, neck.y - R.L.headR - 4);

  function arm(angle, dx) {
    const s = R.add(shoulder, R.v(dx, 0));
    const elbow = R.polar(s, 87, R.L.upperArm);
    const wrist = R.polar(elbow, angle, R.L.forearm);
    const hand = R.polar(wrist, angle, 8);
    return { shoulder: s, elbow, wrist, hand };
  }

  function leg(dx) {
    const o = R.v(dx, 0);
    return {
      hip: R.add(hip, o), knee: R.add(knee, o), ankle: R.add(ankle, o),
      heel: R.add(ankle, R.v(dx - 10, 8)), toe: R.add(ankle, R.v(dx + 30, 12)),
    };
  }

  const handle = (angle) => R.v(Math.cos(R.rad(angle + 90)), Math.sin(R.rad(angle + 90)));

  window.FITLIFE_EXERCISE = {
    id: 'strength_dumbbell_hammer_curl',
    camera: [90, 70, 390, 390],
    duration: 7,
    cycle: 3.5,
    posterTime: 1.8,
    contacts: [['near.arm.elbow'], ['near.leg.toe'], ['near.arm.shoulder']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.5), 0.1, 0.4, 0.1);
      const angle = R.lerp(84, -52, k);
      const near = arm(angle, 0);
      const far = arm(angle, -6);
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        near: { arm: near, leg: leg(0) },
        far: { arm: far, leg: leg(-6) },
        middle: R.dumbbellSide(far.hand, handle(angle), true),
        front: R.dumbbellSide(near.hand, handle(angle), false),
      };
    },
  };
})();
