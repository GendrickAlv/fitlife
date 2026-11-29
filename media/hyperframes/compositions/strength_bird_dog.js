// Perro de caza · vista lateral en cuatro apoyos. Se extiende un brazo al
// frente y la pierna contraria hacia atrás, en línea con el tronco, y se
// vuelve al inicio con control; la segunda repetición cambia de lado. Los
// apoyos que no se mueven (mano y rodilla del lado que no se extiende) quedan
// fijos sobre la colchoneta.
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const MAT_TOP = FLOOR - 7.5;
  const SH = R.v(345, MAT_TOP - 8.5 - 114);
  const WRIST0 = R.v(SH.x, MAT_TOP - 8.5);
  const HIP_DY = MAT_TOP - 11 - R.L.thigh - SH.y;
  const HIP = R.v(SH.x - Math.sqrt(R.L.torso * R.L.torso - HIP_DY * HIP_DY), SH.y + HIP_DY);
  const KNEE0 = R.v(HIP.x, MAT_TOP - 11);
  const ANKLE0 = R.v(KNEE0.x - R.L.shin, KNEE0.y);
  const deg = (a) => (a * Math.PI) / 180;

  const SHIN_DEG = Math.atan2(ANKLE0.y - HIP.y, ANKLE0.x - HIP.x) * 180 / Math.PI;
  const SHIN_D = Math.hypot(ANKLE0.x - HIP.x, ANKLE0.y - HIP.y);

  function arm(e, dx) {
    const o = R.v(dx, 0);
    const sh = R.add(SH, o);
    const ang = R.lerp(90, -8, e);
    const d = R.lerp(114, 119.8, e);
    const wrist = R.add(sh, R.polar(R.v(0, 0), ang, d));
    return {
      shoulder: sh,
      elbow: R.ik(sh, wrist, R.L.upperArm, R.L.forearm, +1),
      wrist,
      hand: R.add(wrist, R.polar(R.v(0, 0), ang * 0.2, 14)),
    };
  }

  function leg(e, dx) {
    const o = R.v(dx, 0);
    const hip = R.add(HIP, o);
    const ang = R.lerp(SHIN_DEG, 178, e);
    const d = R.lerp(SHIN_D, 163.9, e);
    const ankle = R.add(hip, R.polar(R.v(0, 0), ang, d));
    const foot = R.lerp(168.7, 96, e);
    return {
      hip,
      knee: R.ik(hip, ankle, R.L.thigh, R.L.shin, -1),
      ankle,
      heel: ankle,
      toe: R.add(ankle, R.polar(R.v(0, 0), foot, 26)),
    };
  }

  window.FITLIFE_EXERCISE = {
    id: 'strength_bird_dog',
    camera: [32, 135, 465, 465],
    duration: 8,
    cycle: 8,
    posterTime: 2.6,
    contacts: [],
    pose(t) {
      const q = R.phase(t, 8);
      const first = q < 0.5;
      const e = R.rep(first ? q * 2 : (q - 0.5) * 2, 0.08, 0.34, 0.3);
      // Repetición 1: brazo cercano + pierna lejana. Repetición 2: al revés.
      const nearArm = first ? e : 0;
      const farLeg = first ? e : 0;
      const farArm = first ? 0 : e;
      const nearLeg = first ? 0 : e;
      const headA = R.lerp(-4, -12, e);
      const neck = R.add(SH, R.polar(R.v(0, 0), headA, R.L.neck));
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR) + R.mat(60, 500, FLOOR),
        hip: HIP,
        shoulder: SH,
        neck,
        head: R.add(SH, R.polar(R.v(0, 0), headA, R.L.neck + R.L.headR + 4)),
        near: { arm: arm(nearArm, 0), leg: leg(nearLeg, 0) },
        far: { arm: arm(farArm, -7), leg: leg(farLeg, -7) },
      };
    },
  };
})();
