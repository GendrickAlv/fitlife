// Press de hombros con mancuernas · vista lateral, sentado con la espalda
// apoyada. Los codos parten por debajo de las muñecas, con las mancuernas a la
// altura de los hombros; se empuja hasta extender los brazos y se baja
// despacio. Las mancuernas se ven de extremo (eje hacia el espectador).
(function () {
  const R = window.FitLifeRig;
  const C = R.C;
  const FLOOR = 440;
  const CYCLE = 3.6;
  const hip = R.v(250, 340);
  const LEAN = 8; // grados hacia atrás, apoyado en el respaldo
  const u = R.v(-Math.sin(R.rad(LEAN)), -Math.cos(R.rad(LEAN)));
  const back = R.v(-Math.cos(R.rad(LEAN)), Math.sin(R.rad(LEAN)));
  const shoulder = R.add(hip, R.mul(u, R.L.torso));
  const neck = R.add(shoulder, R.mul(u, R.L.neck));
  const head = R.add(neck, R.mul(u, R.L.headR + 4));
  const kneeP = R.add(hip, R.v(R.L.thigh, 0));
  const ankleP = R.add(kneeP, R.v(0, R.L.shin));

  const WB = R.v(shoulder.x + 22, shoulder.y + 2);
  const WT = R.v(shoulder.x + 10, shoulder.y - 119);

  function leg(dx) {
    const o = R.v(dx, 0);
    return {
      hip: R.add(hip, o), knee: R.add(kneeP, o), ankle: R.add(ankleP, o),
      heel: R.add(ankleP, R.v(dx - 10, 8)), toe: R.add(ankleP, R.v(dx + 30, 12)),
    };
  }

  function arm(k, dx) {
    const s = R.add(shoulder, R.v(dx, 0));
    // La muñeca sube casi en vertical; el pequeño arco hacia delante mantiene
    // el antebrazo cerca de la vertical sin estirar ningún hueso.
    const w = R.add(R.lerpV(WB, WT, k), R.v(dx + 22 * Math.sin(Math.PI * k), 0));
    const elbow = R.ik(s, w, R.L.upperArm, R.L.forearm, 1);
    const hand = R.add(w, R.mul(R.norm(R.sub(w, elbow)), 8));
    return { shoulder: s, elbow, wrist: w, hand };
  }

  // Banco: asiento plano y respaldo inclinado detrás de la espalda.
  const seatTop = hip.y + 23;
  const padA = R.add(R.add(hip, R.mul(back, 31)), R.mul(u, -14));
  const padB = R.add(R.add(hip, R.mul(back, 31)), R.mul(u, 124));
  const scene =
    R.floor(FLOOR) +
    R.capsule(R.v(hip.x - 40, seatTop + 8), R.v(hip.x - 40, FLOOR), 9, C.equipmentLight) +
    R.capsule(R.v(hip.x + 38, seatTop + 8), R.v(hip.x + 38, FLOOR), 9, C.equipmentLight) +
    R.capsule(R.add(padA, R.mul(back, 4)), R.v(padA.x + 4, seatTop + 8), 7, C.equipmentLight) +
    R.capsule(R.v(hip.x - 52, seatTop), R.v(hip.x + 52, seatTop), 16, C.equipment) +
    R.capsule(padA, padB, 14, C.equipment);

  window.FITLIFE_EXERCISE = {
    id: 'strength_dumbbell_shoulder_press',
    camera: [100, 56, 390, 390],
    duration: 7.2,
    cycle: CYCLE,
    posterTime: 1.55,
    contacts: [['near.leg.hip'], ['near.leg.ankle'], ['near.leg.toe'], ['near.arm.shoulder']],
    pose(t) {
      const k = R.rep(R.phase(t, CYCLE), 0.1, 0.33, 0.14);
      const near = arm(k, 0);
      const far = arm(k, -6);
      return {
        view: 'side',
        facing: 1,
        scene,
        hip, shoulder, neck, head,
        near: { arm: near, leg: leg(0) },
        far: { arm: far, leg: leg(-7) },
        middle: R.dumbbellEnd(far.hand, true),
        front: R.dumbbellEnd(near.hand, false),
      };
    },
  };
})();
