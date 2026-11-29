// Bicicleta estática · vista lateral. La cadera queda en el sillín, las manos
// en el manillar y los pies siguen el círculo de los pedales; las rodillas se
// resuelven con cinemática inversa, sin deslizar.
(function () {
  const R = window.FitLifeRig;
  const C = R.C;
  const FLOOR = 440;
  const hip = R.v(236, 300);
  const CRANK = R.v(298, 392);
  const RADIUS = 34;
  const LEAN = 24;
  const u = R.v(Math.sin(R.rad(LEAN)), -Math.cos(R.rad(LEAN)));
  const shoulder = R.add(hip, R.mul(u, R.L.torso));
  const neck = R.add(shoulder, R.mul(u, R.L.neck));
  const head = R.add(neck, R.v(u.x * 26 + 6, u.y * 26));
  const BAR = R.v(352, 248);

  function frame(near) {
    let s = '';
    s += `<circle cx="384" cy="372" r="40" fill="${C.equipmentLight}"/>`;
    s += R.capsule(R.v(214, FLOOR - 4), R.v(410, FLOOR - 4), 12, C.equipment);
    s += R.capsule(R.v(hip.x + 6, 316), CRANK, 12, C.equipment);
    s += R.capsule(CRANK, R.v(BAR.x - 14, BAR.y + 22), 12, C.equipment);
    s += R.capsule(R.v(CRANK.x - 30, FLOOR - 4), CRANK, 10, C.equipment);
    s += R.capsule(R.v(hip.x - 18, 310), R.v(hip.x + 22, 310), 12, C.equipment);
    s += R.capsule(R.v(BAR.x - 14, BAR.y + 22), R.v(BAR.x + 2, BAR.y), 9, C.equipment);
    return s;
  }

  function crankArm(p, far) {
    return R.capsule(CRANK, p, 7, far ? C.equipmentLight : C.equipment) +
      `<circle cx="${CRANK.x}" cy="${CRANK.y}" r="9" fill="${C.equipment}"/>`;
  }

  function leg(pedal, dx) {
    const o = R.v(dx, 0);
    const h = R.add(hip, o);
    const ankle = R.add(pedal, R.v(-8, -6));
    return {
      hip: h,
      knee: R.ik(h, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel: R.add(ankle, R.v(-8, 4)),
      toe: R.add(ankle, R.v(24, 8)),
    };
  }

  function arm(dx) {
    const s = R.add(shoulder, R.v(dx, 0));
    const w = R.add(BAR, R.v(dx - 4, 0));
    return { shoulder: s, elbow: R.ik(s, w, R.L.upperArm, R.L.forearm, 1), wrist: w, hand: R.add(w, R.v(8, 2)) };
  }

  window.FITLIFE_EXERCISE = {
    id: 'cardio_stationary_bike',
    camera: [130, 110, 340, 340],
    duration: 6,
    cycle: 1.5,
    posterTime: 0.75,
    contacts: [['near.leg.hip'], ['near.arm.wrist']],
    pose(t) {
      const a = 2 * Math.PI * R.phase(t, 1.5);
      const p1 = R.v(CRANK.x + Math.cos(a) * RADIUS, CRANK.y + Math.sin(a) * RADIUS);
      const p2 = R.v(CRANK.x - Math.cos(a) * RADIUS, CRANK.y - Math.sin(a) * RADIUS);
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + frame(),
        hip, shoulder, neck, head,
        near: { arm: arm(0), leg: leg(p1, 0) },
        far: { arm: arm(-6), leg: leg(p2, -6) },
        middle: crankArm(p2, true),
        beforeNearArm: crankArm(p1, false),
      };
    },
  };
})();
