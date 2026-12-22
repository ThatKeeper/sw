// LO QUE SE RECOGE. Solo hay tres cosas en el mundo y cada una sirve para algo:
//   relicarios  (14) un cofre por prueba superada; dentro, siempre una mejora permanente (vida, petaca u ojo). Nunca calderilla.
//   papeles     (24) seis expedientes de cuatro páginas. Cada uno cuenta una historia entera y, al cerrarlo, deja una ventaja propia.
//   encargos         lo que te pide alguien. No aparece en el mundo hasta que te lo ha pedido.
// La plata y las almas se ganan peleando y cumpliendo encargos.
const EXPEDIENTES = {
  sexto:   { name: 'El sexto', docs: ['d_lapida', 'd_soga', 'd_extraccion', 'd_sala6'], perk: 'Nada que perder', txt: 'Con el arma vacía, el culatazo hace el doble de daño.', end: 'Ya no hace falta que nadie te diga quién ató la cuerda.' },
  valle:   { name: 'El valle vendido', docs: ['d_acequia', 'd_casona', 'd_presa', 'd_quebrada'], perk: 'Palabra de los Ortega', txt: 'Todas las tiendas te rebajan una cuarta parte.', end: 'Cuarenta pesos, tres empleos, once casas y una cruz de palo.' },
  turno:   { name: 'El turno que no terminó', docs: ['d_ascensor', 'd_calderas', 'd_barracones', 'd_criptaveta'], perk: 'Uno más de la cuadrilla', txt: 'Haces un 30 % más de daño a mineros, excavadores, condenados y sujetos de la Estación.', end: 'Ciento trece. Ahora podrías pasar lista tú.' },
  debajo:  { name: 'Lo que duerme debajo', docs: ['d_raices', 'd_estacion2', 'd_pozohondo', 'd_raiz'], perk: 'Parpadeo', txt: 'El Ojo Muerto guarda 40 almas más.', end: 'Raíz, vaso, fondo, pestaña. Siempre fue la misma cosa.' },
  eclipse: { name: 'El eclipse de fray Luján', docs: ['d_capilla', 'd_claustro', 'd_observatorio', 'd_sacristia'], perk: 'Extremaunción', txt: 'Cada trago de la petaca cura 25 más.', end: 'Quiso que el ojo no se abriera. Perdió la cabeza en ello, y no es una manera de hablar.' },
  cuentas: { name: 'Las cuentas de don Evaristo', docs: ['d_oficinas2', 'd_caja', 'd_biblioteca2', 'd_tesoro'], perk: 'Dividendo', txt: 'Los muertos sueltan un 40 % más de plata.', end: 'Mil doscientos pesos por un mediodía. Y todavía le pareció caro.' },
};
const PAGE_OF = {}; for (const k in EXPEDIENTES) EXPEDIENTES[k].docs.forEach(d => { PAGE_OF[d] = k; });
for (const d in DOCS) if (!PAGE_OF[d]) throw new Error('Papel sin expediente: ' + d);
// Los objetos de encargo esperan a que alguien los pida
for (const [p, f] of [['b_dibujo', 'sabe_lucia'], ['q_nombre', 'sabe_brigida'], ['q_confesion', 'q_velas'], ['q_marca', 'sabe_casilda'], ['q_bill', 'sabe_revisor'], ['q_rem', 'sabe_angela'], ['q_relo', 'sabe_eusebio']]) for (const id in SPOTS) if (id.startsWith(p)) SPOTS[id].when = f;
const DOC_ROOM = {}, RELICS = {}; for (const r of Object.values(ROOMS)) for (const o of Rooms.parse(r.obj)) { if (o[0] === 'doc') DOC_ROOM[o[1]] = r.id; if (o[0] === 'chest') RELICS[o[1]] = r.id; }
const Exped = {
  got(k) { return EXPEDIENTES[k].docs.filter(d => Camp.S.docs.includes(d)).length; },
  done(k) { return !!Camp.S && this.got(k) === EXPEDIENTES[k].docs.length; },
  // Al leer un papel: cuenta páginas y, con la última, entrega la ventaja
  read(id) { const k = PAGE_OF[id], E = EXPEDIENTES[k], n = this.got(k); if (n < E.docs.length) return UI.news('Expediente', E.name, `Página ${n} de ${E.docs.length}`); UI.news('Expediente cerrado', E.name, `${E.perk}. ${E.txt}`); Sfx.play('mision'); if (Object.keys(EXPEDIENTES).every(q => this.done(q))) Camp.set('expedientes_todos'); },
};
