// Elevaciones laterales con mancuernas · vista frontal. De pie, los brazos
// suben hacia los lados con los codos ligeramente flexionados hasta la altura
// de los hombros y bajan despacio. Las mancuernas se ven de extremo porque su
// eje apunta hacia el espectador.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const CX = 270;
  const LEG = R.L.thigh + R.L.shin;
  const LEG_A = R.rad(3);

  window.FITLIFE_EXERCISE = {
    id: 'strength_dumbbell_lateral_raise',
    camera: [78, 64, 384, 384],
    duration: 7,
    cycle: 3.5,
    posterTime: 1.9,
    contacts: [],
    pose(t) {
      const k = R.rep(R.phase(t, 3.5), 0.1, 0.38, 0.12);
      const ankleY = FLOOR - 18;
      const pelvis = R.v(CX, ankleY - LEG * Math.cos(LEG_A) - 6);
      const chest = R.v(CX, pelvis.y - R.L.torso);
      const neck = R.v(CX, chest.y - R.L.neck);
      const head = R.v(CX, neck.y - R.L.headR - 4);
      const upA = R.rad(R.lerp(9, 90, k));
      const foreA = R.rad(R.lerp(1, 80, k));
      const hands = [];
      const build = (sgn) => {
        const hip = R.v(CX + sgn * 16, pelvis.y + 6);
        const dir = R.v(sgn * Math.sin(LEG_A), Math.cos(LEG_A));
        const knee = R.add(hip, R.mul(dir, R.L.thigh));
        const ankle = R.add(knee, R.mul(dir, R.L.shin));
        const shoulder = R.v(CX + sgn * 34, chest.y + 8);
        const elbow = R.add(shoulder, R.v(sgn * Math.sin(upA) * R.L.upperArm, Math.cos(upA) * R.L.upperArm));
        const fd = R.v(sgn * Math.sin(foreA), Math.cos(foreA));
        const wrist = R.add(elbow, R.mul(fd, R.L.forearm));
        hands.push(R.add(wrist, R.mul(fd, 8)));
        return {
          leg: { hip, knee, ankle, toe: R.add(ankle, R.v(sgn * 9, 12)) },
          arm: { shoulder, elbow, wrist },
        };
      };
      const left = build(-1);
      const right = build(1);
      return {
        view: 'front',
        scene: R.floor(FLOOR),
        pelvis, chest, neck, head,
        left, right,
        front: R.dumbbellEnd(hands[0]) + R.dumbbellEnd(hands[1]),
      };
    },
  };
})();
