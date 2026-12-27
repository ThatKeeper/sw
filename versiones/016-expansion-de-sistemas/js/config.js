// Todos los valores de "sensación" están aquí para poder ajustarlos sin tocar la lógica.
// Distancias en píxeles del juego, tiempos en segundos.
const CFG = {
  gravity: 980,
  maxFall: 460,
  player: {
    w: 10, h: 25, hp: 100,
    run: 168, accel: 1700, airAccel: 1150, friction: 1500, overspeedDecay: 330,
    jump: 372, jumpCut: 0.45, coyote: 0.1, jumpBuffer: 0.13,
    dashSpeed: 400, dashTime: 0.15, dashKeep: 0.55, dashInv: 0.2, dashCharges: 1, dashMax: 2, // dashMax: con la segunda espuela o con el modo asistido
    dashRegen: 0.85, dashGround: 1.4, dashAir: 0.6, // segundos por carga, y cuánto corre ese reloj en el suelo y en el aire
    hurtInv: 0.75, airRecoil: 78, dashBuffer: 0.12,
  },
  // MAÑAS (js/manas.js). flow y wave: lo que suma cada salto de dash y cada rasante; cap: tope de velocidad; grace: margen en el suelo sin perderla
  moves: {
    flow: 34, wave: 62, waveJump: 0.68, refund: 0.35, cap: 540, show: 300, grace: 0.12, late: 0.07, window: 0.13,
    airDrag: 130, landDrag: 640,                 // cuánto se gasta la inercia empujando en su dirección
    slide: 235, slideDrag: 230,
    grip: 62, gripSlip: 230, gripTime: 1.5,      // agarre a una pared: velocidad al empezar, al cansarse, y cuánto aguantan las botas
    apoyo: 205, apoyoIn: 95, apoyoUp: 292,       // salto desde la pared: hacia fuera, trepando y hacia arriba (siempre menos que la coz)
    hardFall: 176, hardTime: 0.2, buffer: 0.16,  // caída que se nota, lo que cuesta encajarla y margen de las pulsaciones adelantadas
    wall: 13, kick: 235, kickUp: 312, fade: [1, 0.7, 0.4, 0], // la misma pared, sin tocar suelo ni otra pared, cede cada vez menos
    diveAt: 45, diveV: 660, diveMax: 900,
    nudge: 5, step: 7,                           // píxeles que se perdonan al rozar una esquina por debajo o por el lado
  },
  gun: {
    latchMin: 0.04,    // tiempo mínimo entre liberar el seguro y que el tambor salga
    swing: 0.09,       // giro del tambor al abrir o cerrar
    eject: 0.11,
    fireDelay: 0.19,
    draw: 0.46,        // giro al desenfundar (solo visual: disparar lo corta)
    fanDelay: 0.085,   // abanicado (técnica desbloqueable)
    // Ritmo de carga. Antes de seatMin la bala se cae; dentro de la ventana entra "fina".
    seatMin: [0.17, 0.115],     // [novato, manos de pistolero]
    seatWindow: [0.13, 0.16],
    slack: 0, sure: false,      // modo asistido: margen extra y "siempre fina" (js/asistido.js)
    fumble: 0.24,
    buffer: 0.18,
  },
  dmg: { live: 15, fine: 25, head: 1.6, whip: 12, whipOpen: 22, barrel: 70, parry: 40, exec: 90 },
  // Ojo Muerto: el mundo se frena y cada clic marca un blanco; al soltar, el arma los cobra todos
  eye: { max: 100, min: 20, drain: 17, world: 0.22, hero: 0.5, step: 0.08, bonus: 1.35,
    gain: { kill: 8, head: 7, parry: 15, fine: 1, exec: 16, dodge: 4 } },
  lasso: { range: 210, pull: 430, cd: 0.35 },
  flask: { heal: 45, time: 0.95, gulp: 0.55, pour: 0.6, base: 2, slow: 0.2 }, // time: gesto completo; gulp: fracción en la que se traga; pour: lo que tarda en subir la salud
  soul: { arena: 2, camp: 0, iman: 1 }, parryHeal: 2, bossHeal: 50,
  exec: { at: 0.3, time: 2.4, heal: 4 },      // fracción de vida para quedar rendido, y cuánto dura
  gas: 13, ooze: 14, spikes: 12,                // daño por segundo / por contacto
  radial: 0.1, silver: 1.75, souls: 1.5, // plata y almas que sueltan los enemigos en la campaña
                                   // velocidad del mundo con el menú de armas abierto
  sense: 235,                                   // distancia a la que un enemigo te detecta
};

// ARSENAL. Cada arma tiene su propia clase (revolver.js, weapons.js); aquí solo viven sus números.
const WEAPON = {
  revolver:  { name: 'Revólver', short: 'Revólver', cap: 6, live: 15, fine: 25, head: 1.6, pellets: 1, spread: 0, range: 640, air: 78, shake: 2.4, push: 1, reach: 33 },
  carabina:  { name: 'Carabina de repetición', short: 'Carabina', cap: 8, live: 14, fine: 23, head: 1.7, pellets: 1, spread: 0.012, range: 780, air: 50, shake: 2, push: 1.1, reach: 50,
    lever: 0.46, window: [0.1, 0.25] },
  recortada: { name: 'Escopeta recortada', short: 'Recortada', cap: 2, live: 9, fine: 12, head: 1.2, pellets: 7, spread: 0.2, range: 190, air: 250, shake: 6, push: 2.4, reach: 30, fireDelay: 0.16, swing: 0.1, stop: 95 },
  fusil:     { name: 'Fusil de cerrojo', short: 'Fusil', cap: 5, live: 50, fine: 78, head: 2, pellets: 1, spread: 0, range: 1200, air: 110, shake: 5, push: 2, reach: 58, pierce: true, fireDelay: 0.12, window: [0.13, 0.31], clip: 0.85 },
};
const WEAPON_ORDER = ['revolver', 'recortada', 'carabina', 'fusil']; // teclas 1 a 4 y sectores del menú radial
