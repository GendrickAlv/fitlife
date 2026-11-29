// Estiramiento de flexores de cadera en rodilla · vista lateral. Rodilla
// trasera y pie delantero quedan fijos; la cadera avanza despacio con el
// tronco erguido, se mantiene y vuelve. Es una postura mantenida: no hay
// movimiento durante la pausa.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const KNEE = R.v(214, FLOOR - 11);
  const ANKLE_BACK = R.v(KNEE.x - R.L.shin, FLOOR - 9);
  const ANKLE_FRONT = R.v(338, FLOOR - 20);

  function shift(t) {
    // 8 s: avanzar (0,4–2,0), mantener (2,0–5,6), volver (5,6–7,2).
    const k = (a, b) => R.smooth(Math.min(1, Math.max(0, (t - a) / (b - a))));
    return k(0.4, 2.0) - k(5.6, 7.2);
  }

  window.FITLIFE_EXERCISE = {
    id: 'mobility_kneeling_hip_flexor_stretch',
    camera: [70, 140, 340, 340],
    duration: 8,
    cycle: 8,
    posterTime: 3.6,
    contacts: [['near.leg.knee'], ['near.leg.ankle'], ['far.leg.ankle']],
    pose(t) {
      const s = shift(t);
      const phi = R.rad(R.lerp(2, 24, s));
      const hip = R.v(KNEE.x + Math.sin(phi) * R.L.thigh, KNEE.y - Math.cos(phi) * R.L.thigh);
      const tilt = R.rad(R.lerp(0, -4, s));
      const u = R.v(Math.sin(tilt), -Math.cos(tilt));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(4, -(R.L.headR + 4)));
      const frontKnee = R.ik(hip, ANKLE_FRONT, R.L.thigh, R.L.shin, -1);
      const arm = (dx) => {
        const sh = R.add(shoulder, R.v(dx, 0));
        const w = R.add(R.lerpV(hip, frontKnee, 0.62), R.v(dx, -16));
        return { shoulder: sh, elbow: R.ik(sh, w, R.L.upperArm, R.L.forearm, -1), wrist: w };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(90, 400, FLOOR),
        hip, shoulder, neck, head,
        near: {
          arm: arm(0),
          leg: { hip, knee: KNEE, ankle: ANKLE_BACK, heel: ANKLE_BACK, toe: R.add(ANKLE_BACK, R.v(-24, 2)) },
        },
        far: {
          arm: arm(-6),
          leg: {
            hip: R.add(hip, R.v(-6, 0)),
            knee: R.ik(R.add(hip, R.v(-6, 0)), ANKLE_FRONT, R.L.thigh, R.L.shin, -1),
            ankle: ANKLE_FRONT,
            heel: R.add(ANKLE_FRONT, R.v(-10, 8)),
            toe: R.add(ANKLE_FRONT, R.v(30, 12)),
          },
        },
      };
    },
  };
})();
