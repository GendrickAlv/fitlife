// Zancada hacia adelante · vista lateral. Desde la posición de pie, una pierna
// da un paso largo; el pie delantero queda plano y el pie trasero se apoya en
// la punta con el talón elevado. La cadera baja con el torso erguido hasta que
// el muslo delantero queda casi paralelo al suelo y luego se empuja de vuelta.
// La segunda repetición se hace con la otra pierna.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const X0 = 214; // x del tobillo en la posición inicial
  const ANK_Y = FLOOR - 20;
  const STEP = 200; // distancia que avanza el pie delantero
  const HIP_Y0 = ANK_Y - 160;
  const HIP_FWD = 117; // desplazamiento de la cadera hacia delante abajo
  const HIP_DROP = 72;
  const LEAN = 3;
  const CYCLE = 3.5;

  const rot = (x, y, deg) => {
    const a = R.rad(deg);
    return R.v(x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a));
  };

  function frontLeg(hip, dx, s) {
    const fp = Math.min(1, s / 0.72);
    const e = R.smooth(fp);
    const ankle = R.v(X0 + dx + STEP * e, ANK_Y - 42 * Math.sin(Math.PI * fp));
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel: R.add(ankle, R.v(-10, 8)),
      toe: R.add(ankle, R.v(30, 12)),
    };
  }

  function rearLeg(hip, dx, s) {
    const toe = R.v(X0 + dx + 30, FLOOR - 8);
    const d = 60 * R.smooth(s);
    const ankle = R.add(toe, rot(-30, -12, d));
    const heel = R.add(toe, rot(-40, -4, d));
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel,
      toe,
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_lunge',
    camera: [120, 52, 400, 400],
    duration: 7,
    cycle: CYCLE,
    posterTime: 1.65,
    contacts: [],
    pose(t) {
      const rep = Math.floor(t / CYCLE + 1e-9) % 2; // 0: pierna cercana al frente, 1: la lejana
      const s = R.rep(R.phase(t, CYCLE), 0.08, 0.32, 0.15);
      const e = R.smooth(s);
      const hip = R.v(X0 + HIP_FWD * e, HIP_Y0 + HIP_DROP * e);
      const u = R.v(Math.sin(R.rad(LEAN)), -Math.cos(R.rad(LEAN)));
      const shoulder = R.add(hip, R.mul(u, R.L.torso));
      const neck = R.add(shoulder, R.mul(u, R.L.neck));
      const head = R.add(neck, R.v(u.x * 26 + 3, u.y * 26));
      const armAngle = R.lerp(90, 82, e);
      const arm = (dx) => {
        const sh = R.add(shoulder, R.v(dx, 0));
        const elbow = R.polar(sh, armAngle, R.L.upperArm);
        const wrist = R.polar(elbow, armAngle, R.L.forearm);
        return { shoulder: sh, elbow, wrist, hand: R.polar(wrist, armAngle, 8) };
      };
      const hipN = hip;
      const hipF = R.add(hip, R.v(-7, 0));
      const near = rep === 0 ? frontLeg(hipN, 0, s) : rearLeg(hipN, 0, s);
      const far = rep === 0 ? rearLeg(hipF, -7, s) : frontLeg(hipF, -7, s);
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        near: { arm: arm(0), leg: near },
        far: { arm: arm(-6), leg: far },
      };
    },
  };
})();
