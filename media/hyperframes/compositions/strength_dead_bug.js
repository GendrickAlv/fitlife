// Bicho muerto · vista lateral. Espalda apoyada, brazos hacia el techo y
// rodillas sobre la cadera. Se baja un brazo hacia atras y la pierna contraria
// se estira sin que la espalda se despegue; se vuelve al centro y se alterna.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const SHOULDER = R.v(170, 412);
  const HIP = R.v(270, 412);

  function arm(dx, k) {
    const s = R.add(SHOULDER, R.v(dx, 0));
    const ang = R.lerp(-90, -155, k);
    const elbow = R.polar(s, ang, R.L.upperArm);
    const wrist = R.polar(elbow, ang, R.L.forearm);
    return { shoulder: s, elbow, wrist, hand: R.polar(wrist, ang, 8) };
  }

  function leg(dx, k) {
    const h = R.add(HIP, R.v(dx, 0));
    const ta = R.lerp(-88, -8, k);
    const sa = R.lerp(0, -8, k);
    const knee = R.polar(h, ta, R.L.thigh);
    const ankle = R.polar(knee, sa, R.L.shin);
    return { hip: h, knee, ankle, heel: ankle, toe: R.polar(ankle, sa - 80, 24) };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_dead_bug',
    camera: [35, 152, 420, 420],
    duration: 6,
    cycle: 6,
    posterTime: 1.6,
    contacts: [['near.arm.shoulder'], ['near.leg.hip'], ['far.arm.shoulder'], ['far.leg.hip']],
    pose(t) {
      const p = R.phase(t, 6);
      const kA = p < 0.5 ? R.rep(p * 2, 0.12, 0.38, 0.1) : 0; // brazo cercano + pierna lejana
      const kB = p >= 0.5 ? R.rep((p - 0.5) * 2, 0.12, 0.38, 0.1) : 0; // brazo lejano + pierna cercana
      const neck = R.add(SHOULDER, R.v(-14, 0));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(30, 440, FLOOR),
        hip: HIP,
        shoulder: SHOULDER,
        neck,
        head: R.add(neck, R.v(-26, 2)),
        near: { arm: arm(0, kA), leg: leg(0, kB) },
        far: { arm: arm(-7, kB), leg: leg(-7, kA) },
      };
    },
  };
})();
