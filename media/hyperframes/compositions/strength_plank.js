// Plancha frontal · vista lateral, apoyada en antebrazos. Entrada desde las
// rodillas: los pies se alejan hacia atrás y la cadera sube hasta formar una
// línea recta de cabeza a talones; se mantiene sin movimiento y se vuelve a
// las rodillas. Los antebrazos y los codos no se mueven en todo el clip.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const FOOT = 26;
  const BODY = R.L.shin + R.L.thigh + R.L.torso;
  const TOE_Y = MAT_TOP - 6.5;

  // Antebrazo plano sobre la colchoneta y codo bajo el hombro.
  const ELBOW = R.v(380, MAT_TOP - 9);
  const WRIST = R.add(ELBOW, R.v(R.L.forearm, 0));
  const SHOULDER = R.add(ELBOW, R.v(4, -Math.sqrt(R.L.upperArm * R.L.upperArm - 16)));

  // Plancha: ángulo del cuerpo para que el hombro quede a la altura del codo + brazo.
  let lo = R.rad(2);
  let hi = R.rad(40);
  for (let i = 0; i < 60; i += 1) {
    const th = (lo + hi) / 2;
    const y = TOE_Y - FOOT * Math.cos(th) - BODY * Math.sin(th);
    if (y > SHOULDER.y) lo = th; else hi = th;
  }
  const TH = (lo + hi) / 2;
  const U1 = R.v(Math.cos(TH), -Math.sin(TH));
  const ANKLE1_REL = R.v(-Math.sin(TH) * FOOT, -Math.cos(TH) * FOOT); // tobillo respecto a la punta
  const TOE1 = R.v(SHOULDER.x - BODY * U1.x - ANKLE1_REL.x, TOE_Y);

  // Posición de rodillas: cadera sobre la rodilla y espinilla sobre la colchoneta.
  const KNEE0_Y = MAT_TOP - 11;
  const HIP0_DY = KNEE0_Y - R.L.thigh - SHOULDER.y;
  const HIP0_DX = -Math.sqrt(R.L.torso * R.L.torso - HIP0_DY * HIP0_DY);
  const PHI0 = Math.atan2(HIP0_DY, HIP0_DX) + 2 * Math.PI;
  const PHI1 = Math.PI - TH;
  const HIP0 = R.add(SHOULDER, R.v(HIP0_DX, HIP0_DY));
  const ANKLE0 = R.v(HIP0.x - R.L.shin, KNEE0_Y);
  const TOE0 = R.v(ANKLE0.x - 25, TOE_Y);
  const FA0 = Math.atan2(ANKLE0.y - TOE0.y, ANKLE0.x - TOE0.x);
  const FA1 = Math.atan2(ANKLE1_REL.y, ANKLE1_REL.x);

  // 8 s: reposo (0,6) · subida (2) · mantener (2,8) · bajada (2) · reposo (0,6)
  function state(t) {
    const seg = (a, b) => Math.min(1, Math.max(0, (t - a) / (b - a)));
    return R.smooth(seg(0.6, 2.6)) - R.smooth(seg(5.4, 7.4));
  }

  function side(k, dx) {
    const o = R.v(dx, 0);
    const shoulder = R.add(SHOULDER, o);
    const phi = R.lerp(PHI0, PHI1, k);
    const hip = R.add(shoulder, R.polar(R.v(0, 0), (phi * 180) / Math.PI, R.L.torso));
    const toe = R.v(R.lerp(TOE0.x, TOE1.x, k) + dx, TOE_Y);
    const fa = R.lerp(FA0, FA1, k);
    const ankle = R.add(toe, R.v(Math.cos(fa) * FOOT, Math.sin(fa) * FOOT));
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      toe,
      shoulder,
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_plank',
    camera: [62, 185, 420, 420],
    duration: 8,
    cycle: 8,
    posterTime: 4,
    contacts: [['near.arm.elbow'], ['near.arm.wrist']],
    pose(t) {
      const k = state(t);
      const mk = (dx) => {
        const s = side(k, dx);
        const o = R.v(dx, 0);
        return {
          s,
          arm: {
            shoulder: s.shoulder,
            elbow: R.add(ELBOW, o),
            wrist: R.add(WRIST, o),
            hand: R.add(R.add(WRIST, o), R.v(14, 0)),
          },
          leg: { hip: s.hip, knee: s.knee, ankle: s.ankle, heel: s.ankle, toe: s.toe },
        };
      };
      const n = mk(0);
      const f = mk(-7);
      const u = R.norm(R.sub(n.s.shoulder, n.s.hip));
      const neck = R.add(n.s.shoulder, R.mul(u, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(60, 500, FLOOR),
        hip: n.s.hip,
        shoulder: n.s.shoulder,
        neck,
        head: R.add(neck, R.mul(u, R.L.headR + 4)),
        near: { arm: n.arm, leg: n.leg },
        far: { arm: f.arm, leg: f.leg },
      };
    },
  };
})();
