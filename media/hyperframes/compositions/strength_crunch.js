// Abdominales cortos · vista lateral. Cadera, zona lumbar y pies quedan en el
// suelo; solo la parte alta del tronco se enrolla unos centimetros, con las
// manos junto a la cabeza. La curva del tronco mantiene la zona lumbar apoyada.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const HIP = R.v(270, 412);
  const ANKLE = R.v(350, FLOOR - 20);

  function leg(dx) {
    const o = R.v(dx, 0);
    const h = R.add(HIP, o);
    const a = R.add(ANKLE, o);
    return {
      hip: h,
      knee: R.ik(h, a, R.L.thigh, R.L.shin, -1),
      ankle: a,
      heel: R.add(a, R.v(-10, 8)),
      toe: R.add(a, R.v(30, 12)),
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_crunch',
    camera: [75, 190, 340, 340],
    duration: 6,
    cycle: 3,
    posterTime: 1.7,
    contacts: [['near.leg.hip'], ['near.leg.ankle'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.15, 0.4, 0.1);
      const a = R.rad(20 * k);
      const chord = R.L.torso;
      const shoulder = R.add(HIP, R.v(-Math.cos(a) * chord, -Math.sin(a) * chord));
      const headAng = 180 + 36 * k;
      const neck = R.polar(shoulder, headAng, R.L.neck);
      const head = R.polar(neck, headAng, R.L.headR + 4);
      const arm = (dx) => {
        const s = R.add(shoulder, R.v(dx, 0));
        const w = R.add(head, R.v(10 + dx, -6));
        return { shoulder: s, elbow: R.ik(s, w, R.L.upperArm, R.L.forearm, +1), wrist: w };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(85, 400, FLOOR),
        hip: HIP,
        shoulder,
        neck,
        head,
        spineBend: -30 * k,
        near: { arm: arm(0), leg: leg(0) },
        far: { arm: arm(-6), leg: leg(-7) },
      };
    },
  };
})();
