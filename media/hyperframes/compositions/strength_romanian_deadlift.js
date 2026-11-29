// Peso muerto rumano con mancuernas · vista lateral. Pies planos y rodillas
// con una flexion ligera y constante: el movimiento es una bisagra de cadera.
// La cadera viaja hacia atras, el torso se inclina con la espalda recta y las
// mancuernas bajan pegadas a muslos y espinillas; se vuelve a subir empujando
// la cadera hacia delante.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const ANKLE = R.v(262, FLOOR - 20);
  const KNEE = R.add(ANKLE, R.v(8, -79.6));
  const W_TOP = R.v(294, 270);
  const W_BOTTOM = R.v(302, 355);

  window.FITLIFE_EXERCISE = {
    id: 'strength_romanian_deadlift',
    camera: [90, 85, 370, 370],
    duration: 7,
    cycle: 3.5,
    posterTime: 1.9,
    contacts: [['near.leg.ankle'], ['near.leg.toe'], ['near.leg.knee']],
    pose(t) {
      const k = R.rep(R.phase(t, 3.5), 0.12, 0.4, 0.1);
      const psi = R.rad(R.lerp(6, 38, k));
      const lam = R.rad(R.lerp(4, 70, k));
      const hip = R.add(KNEE, R.v(-Math.sin(psi) * R.L.thigh, -Math.cos(psi) * R.L.thigh));
      const u = R.v(Math.sin(lam), -Math.cos(lam));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26, u.y * 26 + 4));
      const w0 = R.lerpV(W_TOP, W_BOTTOM, k);
      const dv = R.sub(w0, shoulder);
      const dl = R.len(dv);
      const w = dl > 117 ? R.add(shoulder, R.mul(dv, 117 / dl)) : w0;
      const side = (dx) => {
        const o = R.v(dx, 0);
        const sh = R.add(shoulder, o);
        const wr = R.add(w, o);
        const a = R.add(ANKLE, o);
        return {
          arm: { shoulder: sh, elbow: R.ik(sh, wr, R.L.upperArm, R.L.forearm, +1), wrist: wr, hand: wr },
          leg: {
            hip: R.add(hip, o),
            knee: R.add(KNEE, o),
            ankle: a,
            heel: R.add(a, R.v(-10, 8)),
            toe: R.add(a, R.v(30, 12)),
          },
        };
      };
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip,
        shoulder,
        neck,
        head,
        near: side(0),
        far: side(-7),
        middle: R.dumbbellEnd(R.add(w, R.v(-7, 0)), true),
        front: R.dumbbellEnd(w, false),
      };
    },
  };
})();
