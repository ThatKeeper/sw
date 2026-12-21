// Todos los valores de "sensación" están aquí para poder ajustarlos sin tocar la lógica.
// Distancias en píxeles del juego, tiempos en segundos.
const CFG = {
  gravity: 980,
  maxFall: 460,
  player: {
    w: 10, h: 25, hp: 100,
    run: 168, accel: 1700, airAccel: 1150, friction: 1500, overspeedDecay: 330,
    jump: 372, jumpCut: 0.45, coyote: 0.1, jumpBuffer: 0.13,
    dashSpeed: 440, dashTime: 0.15, dashKeep: 0.62, dashInv: 0.2, dashCharges: 2, dashRegen: 0.85,
    hurtInv: 0.75, airRecoil: 78,
  },
  gun: {
    latchMin: 0.04,    // tiempo mínimo entre liberar el seguro y que el tambor salga
    swing: 0.09,       // giro del tambor al abrir o cerrar
    eject: 0.11,
    fireDelay: 0.19,
    fanDelay: 0.085,   // abanicado (técnica desbloqueable)
    // Ritmo de carga. Antes de seatMin la bala se cae; dentro de la ventana entra "fina".
    seatMin: [0.17, 0.115],     // [novato, manos de pistolero]
    seatWindow: [0.13, 0.16],
    fumble: 0.24,
    buffer: 0.18,
  },
  dmg: { live: 15, fine: 25, head: 1.6, whip: 12, whipOpen: 22, barrel: 70, parry: 40 },
};
