// LO QUE SE RECOGE. Solo hay tres cosas en el mundo y cada una sirve para algo:
//   relicarios       un cofre por prueba superada; dentro, siempre una mejora permanente (vida, petaca u ojo). Nunca calderilla.
//   papeles          expedientes de cuatro páginas. Cada uno cuenta una historia entera y, al cerrarlo, deja una ventaja propia.
//   encargos         lo que te pide alguien. No aparece en el mundo hasta que te lo ha pedido.
// La plata y las almas se ganan peleando y cumpliendo encargos.
const EXPEDIENTES = {
  sexto:   { name: 'El sexto', docs: ['d_lapida', 'd_soga', 'd_extraccion', 'd_sala6'], perk: 'Nada que perder', txt: 'Con el arma vacía, el culatazo hace el doble de daño.', end: 'Alguien presupuestó siete sogas. Alguien compró zapatos de niña. Nadie juntó las dos hojas.' },
  valle:   { name: 'El valle vendido', docs: ['d_acequia', 'd_casona', 'd_presa', 'd_quebrada'], perk: 'Palabra de los Ortega', txt: 'Todas las tiendas te rebajan una cuarta parte.', end: 'Cuarenta pesos, tres empleos, once casas y una cruz de palo.' },
  turno:   { name: 'El turno que no terminó', docs: ['d_ascensor', 'd_calderas', 'd_barracones', 'd_criptaveta'], perk: 'Uno más de la cuadrilla', txt: 'Haces un 30 % más de daño a mineros, excavadores, condenados y sujetos de la Estación.', end: 'Ciento trece. Ahora podrías pasar lista tú.' },
  debajo:  { name: 'La veta', docs: ['d_raices', 'd_estacion2', 'd_pozohondo', 'd_raiz'], perk: 'Pulso de piedra', txt: 'El Ojo Muerto guarda 40 almas más.', end: 'Una piedra que no suelta lo que toca. Lo demás lo pusieron los hombres.' },
  eclipse: { name: 'Las cuentas de Santa Vela', docs: ['d_capilla', 'd_claustro', 'd_observatorio', 'd_sacristia'], perk: 'Extremaunción', txt: 'Cada trago de la petaca cura 25 más.', end: 'Un tejado nuevo, un libro menos y dos campanas de las que solo una cuelga donde debe.' },
  cuentas: { name: 'Las cuentas de don Evaristo', docs: ['d_oficinas2', 'd_caja', 'd_biblioteca2', 'd_tesoro'], perk: 'Dividendo', txt: 'Los muertos sueltan un 40 % más de plata.', end: 'Un turno que no acaba, una deuda que no muere y una firma que sale siempre igual.' },
  pacto:   { name: 'O salíamos todos', docs: ['d_pacto', 'd_ruelas', 'd_prieto', 'd_grillo'], perk: 'Seis en uno', txt: 'La sexta bala de cada tambor hace un 60 % más de daño.', end: 'Uno se reía, otro sumaba, otro tallaba caballos. Ninguno vendió a nadie.' },
  firma:   { name: 'Doce pesos', docs: ['d_contrato', 'd_firma1', 'd_doce', 'd_reloj'], perk: 'Letra pequeña', txt: 'Los tiros especiales del botón derecho se recuperan un 40 % antes.', end: 'Enterrado el 28 de junio. Firmado el 3 de julio. Pagado el 4.' },
  apuntar: { name: 'Los sin apuntar', docs: ['d_sujeto', 'd_silencio', 'd_carbon', 'd_orden'], perk: 'No consta', txt: 'Tras un trago de petaca, nada te hiere durante un segundo.', end: 'Una madre, un fraile, un chiste y una firma de ayer. A ninguno lo echó en falta un libro.' },
  linde:   { name: 'La plaza de la carreta', docs: ['d_viuda', 'd_pike', 'd_lucia', 'd_coyote'], perk: 'Tejado azul', txt: 'Los descansos te dejan con 25 de salud de más, hasta que te hieren.', end: 'Había un sitio y dos niñas. Ningún papel sabe qué hacer con eso.' },
};
const PAGE_OF = {}; for (const k in EXPEDIENTES) EXPEDIENTES[k].docs.forEach(d => { PAGE_OF[d] = k; });
for (const d in DOCS) if (!PAGE_OF[d]) throw new Error('Papel sin expediente: ' + d);
// Los objetos de encargo esperan a que alguien los pida
for (const [p, f] of [['b_dibujo', 'sabe_nela'], ['q_nombre', 'sabe_brigida'], ['q_confesion', 'q_velas'], ['q_marca', 'sabe_casilda'], ['q_bill', 'sabe_revisor'], ['q_rem', 'sabe_angela'], ['q_relo', 'sabe_eusebio']]) for (const id in SPOTS) if (id.startsWith(p)) SPOTS[id].when = f;
const DOC_ROOM = {}, RELICS = {}; for (const r of Object.values(ROOMS)) for (const o of Rooms.parse(r.obj)) { if (o[0] === 'doc') DOC_ROOM[o[1]] = r.id; if (o[0] === 'chest') RELICS[o[1]] = r.id; }
const Exped = {
  got(k) { return EXPEDIENTES[k].docs.filter(d => Camp.S.docs.includes(d)).length; },
  done(k) { return !!Camp.S && this.got(k) === EXPEDIENTES[k].docs.length; },
  // Al leer un papel: cuenta páginas y, con la última, entrega la ventaja
  read(id) { const k = PAGE_OF[id], E = EXPEDIENTES[k], n = this.got(k); if (n < E.docs.length) return UI.news('Expediente', E.name, `Página ${n} de ${E.docs.length}`); UI.news('Expediente cerrado', E.name, `${E.perk}. ${E.txt}`); Sfx.play('mision'); if (Object.keys(EXPEDIENTES).every(q => this.done(q))) Camp.set('expedientes_todos'); },
};
