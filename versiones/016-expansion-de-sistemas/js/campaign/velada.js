// LA VELADA. Lo que se hace junto al fuego además de dormir: preparar algo para la salida, escuchar la noche y pensar en lo que ya saben de ti.
// La preparación dura hasta el próximo descanso (S.prep). Nada de esto se compra: es tiempo, y tiempo hay.
const Velada = {
  PREPARA: {
    tizne: ['Tiznarse la cara', 'ojo', 'Ceniza en la cara y trapos en las espuelas. Tienes que estar más cerca para que te vean, y tus caídas y golpes se oyen menos.'],
    cafe:  ['Café de puchero', 'petaca', 'Negro y con posos. Sales con el Ojo Muerto lleno y aguantas el doble colgado de una pared.'],
    cuero: ['Engrasar el cuero', 'bota', 'Las caídas largas no te clavan al suelo, y el primer golpe de cada sala duele la mitad.'],
    balas: ['Marcar las balas', 'cartucho', 'Una cruz en la punta. El primer tiro que acierte en cada sala pega el doble.'],
  },
  usada: null, golpe: null,
  es(k) { return Game.camp && !Trial.on && Camp.S && Camp.S.prep === k; },
  elige(k) { Camp.S.prep = k; if (k === 'cafe') Eye.v = Math.max(Eye.v, Eye.max); Camp.set('velada'); Camp.save(); UI.say(this.PREPARA[k][0]); if (Menus.tab === 'velada' && Game.mode === 'menu') Menus.render(true); },
  suma(e, o) { if (!this.es('balas') || o.melee || o.blast || this.usada === Camp.room || e.kind === 'dummy') return 1; this.usada = Camp.room; VFX.word('La marcada', e.x, e.y - e.h - 8); return 2; },
  hiere(n) { if (!this.es('cuero') || this.golpe === Camp.room) return n; this.golpe = Camp.room; return Math.ceil(n / 2); },
  // Lo que se oye en la noche: una pared que aún respira, en una sala que ya pisaste
  oye() { const L = []; for (const id in Camp.S.seen) { const r = ROOMS[id]; if (!r || r.arena || !r.ops) continue; const n = new Set(); for (const o of Rooms.parse(r.ops)) if (o[0] === 'K' && !Camp.has('roto:' + id + ':' + +o[1] + '_' + +o[2])) n.add(o[1] + o[2]); if (n.size) L.push([r, n.size]); } return L; },
  SABEN: { dash: 'Esquivas al primer parpadeo. Algunos ya esperan un poco más antes de soltar el golpe.', salto: 'Saltas mucho. Te apuntan más arriba.', culata: 'Vas a la culata. Guardan las distancias y barren el suelo.', quieto: 'Te quedas plantado. Te lo tiran encima.', recarga: 'Saben cuándo tienes el arma abierta. Es entonces cuando vienen.', lejos: 'Peleas de lejos. Los que mandan acortan.', cerca: 'Te pegas a ellos. Los que mandan cortan en corto.' },
  view() {
    const S = Camp.S, L = this.oye(), a = L.length ? L[(Math.floor(S.time / 60) + S.deaths) % L.length] : null, know = Object.keys(this.SABEN).filter(k => (this.ayer || {})[k] > 1.2).slice(0, 2), M = Object.keys(S.mem || {});
    return [el('p', 'ctx', 'Elige una cosa. Dura hasta que vuelvas a sentarte junto a una vela.'), el('div', 'acts velada', ...Object.entries(this.PREPARA).map(([k, [n, ic, txt]]) => { const b = Kit.btn(S.prep === k ? 'main' : 'side', n, () => this.elige(k), { icon: ic }); b.title = txt; b.dataset.id = k; b.setAttribute('aria-pressed', S.prep === k); return el('div', 'vela', b, el('p', '', txt)); })),
      el('h3', '', 'Escuchar la noche'), el('p', '', a ? `El viento entra por donde no debe en ${Pueblo.name(a[0])}. Hay ${a[1] === 1 ? 'una pared floja' : a[1] + ' paredes flojas'} que nadie ha tirado.` : 'Nada que no hayas oído ya. Por donde has pasado, las paredes están enteras o están abiertas.'),
      el('h3', '', 'Lo que ya saben de ti'), ...(know.length ? know.map(k => el('p', '', this.SABEN[k])) : [el('p', '', 'De momento, que no te quedas en la tumba. Es bastante.')]), M.length ? el('p', '', `Alguien se te escapó en ${M.map(z => ZONES[z] || z).join(' y ')}. Habrá corrido a contarlo.`) : null].filter(Boolean);
  },
};
Menus.v_velada = () => Velada.view();
