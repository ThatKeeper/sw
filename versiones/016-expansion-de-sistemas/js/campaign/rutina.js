// RUTINAS. Los vecinos no son postes: dan sus vueltas, descansan de noche, se arriman cuando llueve y se esconden si oyen un tiro.
// Cambia dónde están dentro de la sala, nunca lo que dicen ni si están: un encargo no se queda sin su gente. Los dos vecinos sin encargo
// bajan a la cantina por la noche (NPC.at, abajo), que es donde baja todo el mundo.
const Rutina = {
  QUIETOS: new Set(['pianista', 'tahur', 'doctor', 'esperador', 'velas', 'sombra', 'campanero', 'jinete', 'coyote', 'coyote2', 'noctambulo']), // su sitio es parte de lo que son
  list: [], susto_: 0,
  entra() { this.list = []; for (const o of World.objs) if (o.k === 'npc' && !o.off && NPC[o.id] && !/^p_/.test(o.id)) { o.casa = o.x; o.ritmo = 0; o.pausa = rnd(1, 6); if (!this.QUIETOS.has(o.id)) this.list.push(o); } },
  get radio() { const f = Cielo.phase; return !Cielo.out && !Camp.room.inside ? 26 : Cielo.wet ? 8 : { dia: 38, tarde: 26, alba: 20, noche: 9 }[f]; },
  tick(dt) {
    const p = Game.player; for (const o of this.list) {
      const near = Math.abs(p.x - o.x) < 58 && Math.abs(p.y - o.y) < 30; o.anda = 0;
      if (o.dentro > 0) { if ((o.dentro -= dt) <= 0) { o.off = false; o.x = o.puerta; o.susto = 0; VFX.word('¿Ya?', o.x, o.y - 44); } continue; }
      if (o.susto > 0) { o.susto -= dt; const D = o.huye; if (D && Math.abs(D.x - o.x) > 6) { const s = Math.sign(D.x - o.x), nx = o.x + s * 120 * dt; if (this.libre(o, nx, true)) { o.x = nx; o.anda = 2; o.mira = s; } else o.huye = null; } else if (D) { o.off = true; o.puerta = D.x; o.dentro = rnd(7, 11); if (Camp.near === o) Camp.near = null; Sfx.place(o.x, o.y, () => Sfx.play('swing')); } continue; }
      if (near) { o.meta = null; o.pausa = rnd(1.5, 4); continue; } if (o.meta === null || o.meta === undefined) { if ((o.pausa -= dt) > 0) continue; o.meta = o.casa + rnd(-1, 1) * this.radio; if (Math.abs(o.x - o.casa) > this.radio + 20) o.meta = o.casa; }
      const d = o.meta - o.x, s = Math.sign(d); if (Math.abs(d) < 2 || !this.libre(o, o.x + s * 3)) { o.meta = null; o.pausa = rnd(2.5, 8) * (Cielo.phase === 'noche' ? 2 : 1); continue; } o.x += s * (NPC[o.id].look.dog ? 46 : 21) * dt; o.mira = s; o.anda = 1;
    }
  },
  libre(o, x, prisa) { const r = Math.floor(o.y / T), c = Math.floor((x + Math.sign(x - o.x) * 7) / T); return !SOLID[World.at(c, r - 1)] && !SOLID[World.at(c, r - 2)] && (SOLID[World.at(c, r)] || World.isPlat(c, r)) && !World.gas.some(g => x > g.x0 && x < g.x1) && (prisa || !World.objs.some(q => q !== o && (q.k === 'npc' && !q.off || q.k === 'rest') && Math.abs(q.x - x) < 16 && Math.abs(q.x - x) < Math.abs(q.x - o.x))); },
  // Un tiro en el pueblo: el que tiene puerta cerca se mete, el que no se encoge
  susto(x, y) { if (!Camp.room || !this.list.length) return; for (const o of this.list) { if (o.dentro > 0 || Math.abs(o.x - x) > 260 || Math.abs(o.y - y) > 90) continue; const first = !(o.susto > 0); o.susto = 3.5; if (!first) continue; const D = Camp.room.town && World.objs.filter(q => q.k === 'door' && Math.abs(q.y - o.y) < 4 && Math.abs(q.x - o.x) < 330).sort((a, b) => Math.abs(a.x - o.x) - Math.abs(b.x - o.x))[0]; o.huye = D || null; if (Math.random() < 0.4) VFX.word(D ? '¡Adentro!' : '¡Ay!', o.x, o.y - 44); } },
  // Para el dibujo: [fotograma, hacia dónde mira, cuánto se encoge]
  pose(o, t, p) { const near = Math.abs(p.x - o.x) < 70; return [Math.floor(t * (o.anda ? 5 * o.anda : 1.6) + (o.casa || o.x)) % 2, o.anda ? o.mira : near ? (p.x > o.x ? 1 : -1) : o.mira || (o.id.length % 2 ? 1 : -1), o.susto > 0 && !o.anda ? 0.16 : 0]; },
};
for (const [id, c] of [['vecino1', 10], ['vecina2', 14]]) { NPC[id].at = { ...NPC[id].at, ultima: '!noche|fin_alba|fin_vigilia' }; (EXTRAS.cantina ||= []).push({ cond: 'noche&m_prologo&!fin_alba&!fin_vigilia', obj: `npc ${id} ${c} 15` }); }
