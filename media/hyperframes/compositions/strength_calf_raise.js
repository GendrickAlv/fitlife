// Elevacion de talones · vista lateral. El antepie queda fijo en el suelo; el
// pie pivota sobre las puntas y el cuerpo sube con las rodillas rectas. Una
// mano se apoya en la pared como ayuda de equilibrio.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const TOE = R.v(292, FLOOR - 8);
  const ANKLE_REL = R.v(-32, -12);
  const HEEL_REL = R.v(-42, -4);
  const WALL_X = 372;
  const WRIST = R.v(362, 205);

  function rot(p, d) {
    return R.v(p.x * Math.cos(d) - p.y * Math.sin(d), p.x * Math.sin(d) + p.y * Math.cos(d));
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_calf_raise',
    camera: [85, 55, 400, 400],
    duration: 6,
    cycle: 3,
    posterTime: 1.6,
    contacts: [['near.leg.toe'], ['near.arm.wrist']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.12, 0.38, 0.12);
      const d = R.rad(45 * k);
      const ankle = R.add(TOE, rot(ANKLE_REL, d));
      const heel = R.add(TOE, rot(HEEL_REL, d));
      const hip = R.v(ankle.x + 1.5, ankle.y - 163);
      const shoulder = R.add(hip, R.v(0, -R.L.torso));
      const neck = R.add(shoulder, R.v(1, -R.L.neck));
      const head = R.add(neck, R.v(2, -R.L.headR - 4));
      const side = (dx) => {
        const o = R.v(dx, 0);
        const h = R.add(hip, o);
        const an = R.add(ankle, o);
        const sh = R.add(shoulder, o);
        return {
          arm: { shoulder: sh, elbow: R.ik(sh, WRIST, R.L.upperArm, R.L.forearm, +1), wrist: WRIST, hand: R.add(WRIST, R.v(8, 0)) },
          leg: { hip: h, knee: R.ik(h, an, R.L.thigh, R.L.shin, -1), ankle: an, heel: R.add(heel, o), toe: R.add(TOE, o) },
        };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.capsule(R.v(WALL_X, 0), R.v(WALL_X, FLOOR), 10, R.C.floor),
        hip,
        shoulder,
        neck,
        head,
        near: side(0),
        far: side(-7),
      };
    },
  };
})();
