// Jumping jack · vista frontal. Brazos y piernas se separan y se juntan con un
// salto bajo; los pies solo dejan el suelo durante la transición.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const CX = 270;
  const LEG = R.L.thigh + R.L.shin;
  const HOP = 12;

  // Fase de un salto (1,5 s): cerrado → abrir → abierto → cerrar → cerrado.
  function state(t) {
    const p = R.phase(t, 1.5);
    const seg = (a, b) => (p - a) / (b - a);
    if (p < 0.08) return { open: 0, hop: 0 };
    if (p < 0.4) { const k = seg(0.08, 0.4); return { open: R.smooth(k), hop: Math.sin(Math.PI * k) }; }
    if (p < 0.56) return { open: 1, hop: 0 };
    if (p < 0.9) { const k = seg(0.56, 0.9); return { open: 1 - R.smooth(k), hop: Math.sin(Math.PI * k) }; }
    return { open: 0, hop: 0 };
  }

  window.FITLIFE_EXERCISE = {
    id: 'hiit_jumping_jack',
    camera: [60, 24, 420, 420],
    duration: 6,
    cycle: 1.5,
    posterTime: 0.65,
    contacts: [],
    pose(t) {
      const s = state(t);
      const legA = R.rad(R.lerp(3, 19, s.open));
      const armA = R.rad(R.lerp(10, 164, s.open));
      const lift = HOP * s.hop;
      const ankleY = FLOOR - 18 - lift;
      const pelvis = R.v(CX, ankleY - LEG * Math.cos(legA) - 6);
      const chest = R.v(CX, pelvis.y - R.L.torso);
      const neck = R.v(CX, chest.y - R.L.neck);
      const head = R.v(CX, neck.y - R.L.headR - 4);
      const side = (sgn) => {
        const hip = R.v(CX + sgn * 16, pelvis.y + 6);
        const dir = R.v(sgn * Math.sin(legA), Math.cos(legA));
        const knee = R.add(hip, R.mul(dir, R.L.thigh));
        const ankle = R.add(knee, R.mul(dir, R.L.shin));
        const shoulder = R.v(CX + sgn * 34, chest.y + 8);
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
        left: side(-1),
        right: side(1),
      };
    },
  };
})();
