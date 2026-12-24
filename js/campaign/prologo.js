// EL PRÓLOGO: la noche del 24 de junio de 1871. Se juega con la bandera "prologo" puesta, que elige la variante viva
// de las tres salas del Escondite (r.pro). Al acabar se borra todo rastro mecánico y empieza la historia, seis años después.
const Prologo = {
  begin() { const S = Camp.S; S.flags.prologo = true; S.room = 'escondite'; S.rest = { room: 'escondite', id: 'pro' }; Camp.room = null; Camp.load('escondite', { x: 40 * T, y: 15 * T }); Camp.trans = { out: false, t: 0.6 }; Cine.play('robo', () => { UI.place('El Escondite', '24 de junio de 1871, de noche'); Camp.save(); Game.later(3.4, () => UI.say(Touch.on ? 'El pulgar izquierdo anda. Toca el aviso para hablar' : Keys.text('{KeyA} y {KeyD} para andar. {KeyE} para hablar'))); }); },
  // Los guardias llegan: en cuanto cae el último, no quedan balas para tantos
  taken() { if (!Camp.one('prologo')) return; Camp.say([{ who: 'p_cuervo' }, '@p_grillo|¡Hay más! ¡Hay muchos más!', 'Juntos. Espalda con espalda.', '@p_ruelas|Alguien ha dado la dirección, ¿no? Digo yo. Esto no lo encuentra uno paseando.', '*Nadie contesta. Nadie mira a nadie. Es la última vez que no lo hacen.', '>Abel, tengo que decirte una cosa.', 'Luego.'], () => Cine.play('horca', () => this.wake())); },
  wake() {
    const S = Camp.S, F = S.flags, keep = ['pro_carreta', 'pro_grillo', 'pro_luna', 'pro_prieto', 'pro_ruelas', 'pro_cuervo'].filter(k => F[k]), slot = Camp.slot, fresh = Camp.blank(); for (const k of keep) fresh.flags[k] = true; for (const k in F) if (k.startsWith('mana:')) fresh.flags[k] = true; fresh.flags.m_prologo = true; fresh.time = S.time; fresh.easy = S.easy; fresh.deaths = S.deaths; fresh.uid = S.uid; for (const id of ['escondite', 'cuadra', 'vereda']) delete fresh.seen[id];
    Camp.dead = {}; Camp.S = fresh; Camp.slot = slot; Camp.room = null; Game.player = new Player(0, 0); Camp.gear(true); Game.player.hp = Camp.maxHp; Missions.sync && Missions.sync(); Camp.load('seis', { x: 31 * T, y: 22 * T }); Camp.trans = { out: false, t: 0.8 }; Camp.say('prologo');
  },
  skip() { if (Camp.one('prologo')) { if (Talk.live) Talk.live = false; Game.setMode('play'); this.wake(); } },
};
(EXTRAS.vereda ||= []).push({ cond: 'prologo&pro_carreta', foe: 'guarda 9 15' }); (EXTRAS.cuadra ||= []).push({ cond: 'prologo&pro_carreta', foe: 'guarda 21 15;guarda 14 15' });
(EXTRAS.cuadra ||= []).push({ cond: 'prologo&!pro_carreta', foe: 'dummy 20 15' });
