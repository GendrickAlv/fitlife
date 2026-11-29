// Gato-vaca · vista lateral en cuadrupedia. Manos y rodillas quedan fijas; la
// columna alterna entre extensión (vaca: abdomen hacia el suelo, mirada al
// frente) y flexión (gato: espalda redondeada, cabeza hacia el pecho).
(function () {
  const R = window.FitLifeRig;
  const FLOOR = 440;
  const WRIST = R.v(338, FLOOR - 10);
  const shoulder = R.v(338, WRIST.y - (R.L.upperArm + R.L.forearm) + 2);
  const KNEE = R.v(244, FLOOR - 11);
  const hip = R.v(244, KNEE.y - R.L.thigh);
  const ANKLE = R.v(KNEE.x - R.L.shin, FLOOR - 9);

  function state(t) {
    // 4 s por ciclo: neutro → vaca → neutro → gato → neutro, con pausas.
    const p = R.phase(t, 4);
    const ease = (a, b) => R.smooth(Math.min(1, Math.max(0, (p - a) / (b - a))));
    if (p < 0.5) return ease(0.0, 0.18) - ease(0.32, 0.5); // vaca = +1
    return -(ease(0.5, 0.68) - ease(0.82, 1.0)); // gato = −1
  }

  window.FITLIFE_EXERCISE = {
    id: 'yoga_cat_cow',
    camera: [88, 156, 340, 340],
    duration: 8,
    cycle: 4,
    posterTime: 1.0,
    contacts: [['near.arm.wrist'], ['near.leg.knee'], ['near.leg.ankle']],
    pose(t) {
      const s = state(t);
      const bend = s > 0 ? 26 * s : 30 * s; // + hunde el abdomen, − arquea
      const u = R.norm(R.sub(shoulder, hip));
      const neck = R.add(shoulder, R.mul(u, 12));
      const headAngle = s > 0 ? R.lerp(-12, -38, s) : R.lerp(-12, 52, -s);
      const head = R.polar(neck, headAngle, R.L.headR + 10);
      const arm = (dx) => {
        const sh = R.add(shoulder, R.v(dx, 0));
        const w = R.add(WRIST, R.v(dx, 0));
        return {
          shoulder: sh,
          elbow: R.ik(sh, w, R.L.upperArm, R.L.forearm, -1),
          wrist: w,
          hand: R.add(w, R.v(14, 3)),
        };
      };
      const leg = (dx) => ({
        hip: R.add(hip, R.v(dx, 0)),
        knee: R.add(KNEE, R.v(dx, 0)),
        ankle: R.add(ANKLE, R.v(dx, 0)),
        heel: R.add(ANKLE, R.v(dx, 0)),
        toe: R.add(ANKLE, R.v(dx - 26, 2)),
      });
      return {
        view: 'side',
        facing: 1,
        scene: R.floor(FLOOR),
        hip, shoulder, neck, head,
        spineBend: bend,
        near: { arm: arm(0), leg: leg(0) },
        far: { arm: arm(-7), leg: leg(-7) },
      };
    },
  };
})();
