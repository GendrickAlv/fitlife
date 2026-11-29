// Jalón al pecho · vista lateral, máquina esquemática. La barra baja por
// delante de la cara hasta la parte alta del pecho; el cable pasa por la
// polea y eleva la pila de peso la misma distancia que baja la barra.
(function () {
  const R = window.FitLifeRig;
  const C = R.C;
  const FLOOR = 440;
  const SEAT_Y = 352;
  const hip = R.v(236, SEAT_Y - 14);
  const knee = R.v(hip.x + R.L.thigh, hip.y + 2);
  const ankle = R.polar(knee, 97, R.L.shin);
  const LEAN = 12; // grados hacia atrás
  const u = R.v(-Math.sin(R.rad(LEAN)), -Math.cos(R.rad(LEAN)));
  const shoulder = R.add(hip, R.mul(u, R.L.torso));
  const neck = R.add(shoulder, R.mul(u, R.L.neck));
  const head = R.add(neck, R.mul(u, R.L.headR + 4));
  const WRIST_TOP = R.add(shoulder, R.v(22, -114));
  const WRIST_BOTTOM = R.add(shoulder, R.v(40, 10));
  const PULLEY = R.v(WRIST_TOP.x + 4, 52);
  const POST_X = 452;

  function machine(wrist) {
    const drop = wrist.y - WRIST_TOP.y;
    const stackTop = 352 - drop * 0.6;
    const bar = R.add(wrist, R.v(4, -2));
    let s = '';
    // Estructura: poste, travesaño, asiento y almohadilla de muslos.
    s += R.capsule(R.v(POST_X, 40), R.v(POST_X, FLOOR), 12, C.equipmentLight);
    s += R.capsule(R.v(PULLEY.x, 36), R.v(POST_X, 36), 10, C.equipmentLight);
    s += R.capsule(R.v(hip.x, SEAT_Y + 8), R.v(hip.x, FLOOR), 10, C.equipmentLight);
    s += R.capsule(R.v(hip.x - 42, SEAT_Y), R.v(hip.x + 40, SEAT_Y), 14, C.equipment);
    s += R.capsule(R.v(knee.x - 6, knee.y - 26), R.v(knee.x + 22, knee.y - 26), 18, C.equipment);
    s += R.capsule(R.v(knee.x + 30, knee.y - 26), R.v(POST_X - 6, knee.y - 26), 6, C.equipmentLight);
    // Pila de peso que sube cuando la barra baja.
    s += `<rect x="${POST_X - 52}" y="${stackTop.toFixed(1)}" width="36" height="58" rx="5" fill="${C.equipment}"/>`;
    // Cable: barra → polea → travesaño → pila.
    s += `<path d="M ${bar.x.toFixed(1)} ${bar.y.toFixed(1)} L ${PULLEY.x} ${PULLEY.y + 12} M ${PULLEY.x + 12} ${PULLEY.y} L ${POST_X - 34} ${PULLEY.y} L ${POST_X - 34} ${stackTop.toFixed(1)}" stroke="${C.outline}" stroke-width="3" fill="none"/>`;
    s += `<circle cx="${PULLEY.x}" cy="${PULLEY.y}" r="12" fill="${C.equipmentLight}"/>`;
    return s;
  }

  function arm(wrist, dx) {
    const s = R.add(shoulder, R.v(dx, 0));
    const w = R.add(wrist, R.v(dx, 0));
    const elbow = R.ik(s, w, R.L.upperArm, R.L.forearm, +1);
    return { shoulder: s, elbow, wrist: w, hand: R.add(w, R.mul(R.norm(R.sub(w, elbow)), 8)) };
  }

  const leg = (dx) => ({
    hip: R.add(hip, R.v(dx, 0)), knee: R.add(knee, R.v(dx, 0)), ankle: R.add(ankle, R.v(dx, 0)),
    heel: R.add(ankle, R.v(dx - 10, 8)), toe: R.add(ankle, R.v(dx + 30, 12)),
  });

  window.FITLIFE_EXERCISE = {
    id: 'strength_lat_pulldown',
    camera: [30, 16, 450, 450],
    duration: 6,
    cycle: 3,
    posterTime: 1.55,
    contacts: [['near.arm.shoulder'], ['near.leg.toe']],
    pose(t) {
      const k = R.rep(R.phase(t, 3), 0.12, 0.38, 0.1);
      const wrist = R.lerpV(WRIST_TOP, WRIST_BOTTOM, k);
      const near = arm(wrist, 0);
      const bar = R.add(near.wrist, R.v(4, -2));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + machine(wrist),
        hip, shoulder, neck, head,
        near: { arm: near, leg: leg(0) },
        far: { arm: arm(wrist, -6), leg: leg(-6) },
        front: `<circle cx="${bar.x.toFixed(1)}" cy="${bar.y.toFixed(1)}" r="8" fill="${C.equipment}"/>`,
      };
    },
  };
})();
