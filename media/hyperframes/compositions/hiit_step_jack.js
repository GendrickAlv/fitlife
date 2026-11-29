// Apertura sin salto (step jack) · vista frontal. Un pie da un paso lateral
// mientras los dos brazos suben sobre la cabeza; luego el pie regresa y los
// brazos bajan. La segunda repetición se hace hacia el otro lado. Siempre hay
// un pie apoyado en el suelo, sin impacto.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const CX = 270;
  const ANKLE_Y = FLOOR - 18;
  const CYCLE = 2;
  const STEP_OUT = 70;
  const SHIFT = 28;

  window.FITLIFE_EXERCISE = {
    id: 'hiit_step_jack',
    camera: [60, 30, 420, 420],
    duration: 8,
    cycle: CYCLE,
    posterTime: 1.0,
    contacts: [],
    pose(t) {
      const side = Math.floor(t / CYCLE + 1e-9) % 2 === 0 ? 1 : -1; // lado que da el paso
      const k = R.rep(R.phase(t, CYCLE), 0.1, 0.35, 0.15);
      const pelvis = R.v(CX + side * SHIFT * k, ANKLE_Y - 6 - (163.4 - 8 * k));
      const chest = R.v(pelvis.x, pelvis.y - R.L.torso);
      const neck = R.v(pelvis.x, chest.y - R.L.neck);
      const head = R.v(pelvis.x, neck.y - R.L.headR - 4);
      const armA = R.rad(R.lerp(10, 164, k));
      const build = (sgn) => {
        const hip = R.v(pelvis.x + sgn * 16, pelvis.y + 6);
        const stepping = sgn === side;
        const ankle = stepping
          ? R.v(CX + sgn * (16 + STEP_OUT * k), ANKLE_Y - 14 * Math.sin(Math.PI * k))
          : R.v(CX + sgn * 16, ANKLE_Y);
        const knee = R.ik(hip, ankle, R.L.thigh, R.L.shin, -sgn);
        const shoulder = R.v(chest.x + sgn * 34, chest.y + 8);
        const adir = R.v(sgn * Math.sin(armA), Math.cos(armA));
        const elbow = R.add(shoulder, R.mul(adir, R.L.upperArm));
        const wrist = R.add(elbow, R.mul(adir, R.L.forearm));
        return {
          leg: { hip, knee, ankle, toe: R.add(ankle, R.v(sgn * 9, 12)) },
          arm: { shoulder, elbow, wrist },
        };
      };
      return {
        view: 'front',
        scene: R.floor(FLOOR),
        pelvis, chest, neck, head,
        left: build(-1),
        right: build(1),
      };
    },
  };
})();
