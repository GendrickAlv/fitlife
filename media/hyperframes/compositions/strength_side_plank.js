// Plancha lateral · vista lateral (el cuerpo se ve de perfil, como una linea).
// Entrada: desde tumbado de lado el hombro pasa sobre el codo apoyado y la
// cadera sube hasta alinear cabeza, cadera y pies; el brazo libre sube al
// techo. Se mantiene quieto y se vuelve a bajar. Codo, antebrazo y pies no se
// mueven. Limitacion 2D: el antebrazo apoyado se dibuja en el plano de la
// imagen, aunque en la realidad queda perpendicular al cuerpo.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const ELBOW = R.v(170, 429);
  const WRIST = R.v(ELBOW.x - R.L.forearm, 429);
  const LINE = R.rad(13.6);
  const ANKLE = R.v(ELBOW.x + 256.6, 429);

  function phaseS(t) {
    if (t < 0.4) return 0;
    if (t < 2.4) return R.smooth((t - 0.4) / 2);
    if (t < 5.6) return 1;
    if (t < 7.6) return 1 - R.smooth((t - 5.6) / 2);
    return 0;
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_side_plank',
    camera: [95, 185, 370, 370],
    duration: 8,
    cycle: 8,
    posterTime: 4,
    contacts: [['near.arm.elbow'], ['near.arm.wrist'], ['near.leg.ankle'], ['near.leg.toe'], ['far.leg.ankle']],
    pose(t) {
      const s = phaseS(t);
      const a = R.rad(R.lerp(-14, -90, s));
      const shoulder = R.polar(ELBOW, (a * 180) / Math.PI, R.L.upperArm);
      const ang = R.lerp(0, LINE, s);
      const u = R.v(Math.cos(ang), Math.sin(ang));
      const hip = R.add(shoulder, R.mul(u, R.L.torso));
      const neck = R.sub(shoulder, R.mul(u, R.L.neck));
      const head = R.sub(neck, R.mul(u, R.L.headR + 4));
      const leg = (dx) => {
        const h = R.add(hip, R.v(dx, 0));
        const an = R.add(ANKLE, R.v(dx, 0));
        return { hip: h, knee: R.ik(h, an, R.L.thigh, R.L.shin, -1), ankle: an, heel: an, toe: R.add(an, R.v(24, 4)) };
      };
      const freeAng = R.lerp(8, -90, s);
      const fs = R.add(shoulder, R.v(-7, 0));
      const fe = R.polar(fs, freeAng, R.L.upperArm);
      const fw = R.polar(fe, freeAng, R.L.forearm);
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(60, 480, FLOOR),
        hip,
        shoulder,
        neck,
        head,
        near: {
          arm: { shoulder, elbow: ELBOW, wrist: WRIST, hand: R.add(WRIST, R.v(-8, 0)) },
          leg: leg(0),
        },
        far: {
          arm: { shoulder: fs, elbow: fe, wrist: fw, hand: R.polar(fw, freeAng, 8) },
          leg: leg(-7),
        },
      };
    },
  };
})();
