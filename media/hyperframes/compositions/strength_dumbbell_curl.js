// Curl con mancuerna · vista lateral. El brazo queda pegado al costado y solo
// el antebrazo gira alrededor del codo. La mancuerna se ve de frente (eje
// hacia el espectador), como ocurre con el agarre supino.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const ankle = R.v(262, FLOOR - 20);
  const knee = R.v(264, ankle.y - R.L.shin);
  const hip = R.v(262, knee.y - R.L.thigh);
  const shoulder = R.v(266, hip.y - R.L.torso);
  const neck = R.v(268, shoulder.y - R.L.neck);
  const head = R.v(270, neck.y - R.L.headR - 4);

  function dumbbell(p, far) {
    const C = R.C;
    const fill = far ? C.equipmentLight : C.equipment;
    return `<circle cx="${p.x.toFixed(1)}" cy="${p.y.toFixed(1)}" r="17" fill="${fill}"/>` +
      `<circle cx="${p.x.toFixed(1)}" cy="${p.y.toFixed(1)}" r="6" fill="${C.background}"/>`;
  }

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

  window.FITLIFE_EXERCISE = {
    id: 'strength_dumbbell_curl',
    camera: [90, 70, 390, 390],
    duration: 6,
    cycle: 3,
    posterTime: 1.55,
    contacts: [['near.arm.elbow'], ['near.leg.toe'], ['near.arm.shoulder']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.1, 0.4, 0.1);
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
        middle: dumbbell(far.hand, true),
        front: dumbbell(near.hand, false),
      };
    },
  };
})();
