// Perro boca abajo · vista lateral. Entrada desde cuatro apoyos con los dedos
// de los pies metidos: la cadera sube y se aleja hacia atrás, las piernas y los
// brazos se estiran y los talones bajan hacia la colchoneta, formando una V
// invertida. Manos y puntas de los pies quedan fijas en todo el clip.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const FOOT = 26;
  const TOE = R.v(170, MAT_TOP - 6.5);
  const FOOT_END = R.v(24, 10); // pie plano: de tobillo a punta (hacia delante)

  // Inicio: cuatro apoyos con los dedos de los pies metidos (pie vertical).
  const ANKLE0 = R.v(TOE.x, TOE.y - FOOT);
  const KNEE0 = R.v(TOE.x + Math.sqrt(R.L.shin * R.L.shin - Math.pow(MAT_TOP - 11 - ANKLE0.y, 2)), MAT_TOP - 11);
  const HIP0 = R.v(KNEE0.x, KNEE0.y - R.L.thigh);
  const SH_Y0 = MAT_TOP - 8.5 - 114;
  const SH0 = R.v(HIP0.x + Math.sqrt(R.L.torso * R.L.torso - Math.pow(HIP0.y - SH_Y0, 2)), SH_Y0);
  const WRIST = R.v(SH0.x, MAT_TOP - 8.5);

  // Final: brazos y piernas casi rectos; cadera en el vértice de la V.
  const ANKLE1 = R.sub(TOE, FOOT_END);
  const ARM1 = 119.8;
  const LEG1 = 163.4;
  const WH = ARM1 + R.L.torso - 0.2; // distancia muñeca–cadera (hombro alineado)
  function circles(c0, r0, c1, r1) {
    const d = Math.hypot(c1.x - c0.x, c1.y - c0.y);
    const a = (r0 * r0 - r1 * r1 + d * d) / (2 * d);
    const h = Math.sqrt(Math.max(0, r0 * r0 - a * a));
    const ux = (c1.x - c0.x) / d;
    const uy = (c1.y - c0.y) / d;
    const mx = c0.x + ux * a;
    const my = c0.y + uy * a;
    const p1 = R.v(mx - uy * h, my + ux * h);
    const p2 = R.v(mx + uy * h, my - ux * h);
    return p1.y < p2.y ? p1 : p2; // la solución más alta
  }
  const HIP1 = circles(WRIST, WH, ANKLE1, LEG1);

  function state(t) {
    const seg = (a, b) => Math.min(1, Math.max(0, (t - a) / (b - a)));
    return R.smooth(seg(0.5, 3.0)) - R.smooth(seg(5.2, 7.5));
  }

  function build(k, dx) {
    const o = R.v(dx, 0);
    const hip = R.add(R.lerpV(HIP0, HIP1, k), o);
    const wrist = R.add(WRIST, o);
    const shoulder = circles(hip, R.L.torso, wrist, R.lerp(114, ARM1, k));
    const toe = R.add(TOE, o);
    const fa = R.lerp(90, (Math.atan2(FOOT_END.y, FOOT_END.x) * 180) / Math.PI, k);
    const ankle = R.sub(toe, R.polar(R.v(0, 0), fa, FOOT));
    return {
      hip,
      shoulder,
      arm: {
        shoulder,
        elbow: R.ik(shoulder, wrist, R.L.upperArm, R.L.forearm, +1),
        wrist,
        hand: R.add(wrist, R.v(14, 2)),
      },
      leg: { hip, knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1), ankle, heel: ankle, toe },
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'yoga_downward_dog',
    camera: [105, 165, 310, 310],
    duration: 8,
    cycle: 8,
    posterTime: 4.2,
    contacts: [['near.arm.wrist'], ['near.leg.toe']],
    pose(t) {
      const k = state(t);
      const n = build(k, 0);
      const f = build(k, -7);
      const headA = R.lerp(-10, 95, k);
      const neck = R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(100, 420, FLOOR),
        hip: n.hip,
        shoulder: n.shoulder,
        neck,
        head: R.add(n.shoulder, R.polar(R.v(0, 0), headA, R.L.neck + R.L.headR + 4)),
        near: { arm: n.arm, leg: n.leg },
        far: { arm: f.arm, leg: f.leg },
      };
    },
  };
})();
