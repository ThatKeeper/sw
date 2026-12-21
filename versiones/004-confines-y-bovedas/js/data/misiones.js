// Misiones. El progreso se deduce de las banderas: la etapa actual es la primera sin cumplir. No hay estado aparte que pueda desajustarse.
// steps: [texto, sala objetivo, condición cumplida]. reward usa Camp.give.
const MISSIONS = [
  { id: 'historia', main: true, title: 'El sexto hombre', from: 'Seis Tumbas', start: '', steps: [
    ['Averigua quién te enterró. Habla con el sepulturero.', 'seis', 'sabe_cipriano|q_colgados'], ['Busca a la sheriff Barragán en Última Agua.', 'ultima', 'q_colgados|w_recortada|jefe_cuervo'], ['Consigue la recortada en la Mina Vieja de San Telmo.', 'santelmo', 'w_recortada'],
    ['Asalta el campamento de los Colgados y baja la pasarela.', 'campamento', 'f_puente'], ['Encuentra a Abel Cuervo en el Patíbulo.', 'patibulo', 'jefe_cuervo'], ['El ascensor de la mina va por contrapeso de agua. Baja por el Arroyo Seco y abre las tres compuertas del Valle Hundido.', 'arroyo', '#t_comp>=3'], ['Suelta el agua en la Presa Ventura.', 'presa', 'f_presa'], ['Abre la Boca de la Mina con la llave de Cuervo.', 'boca', 'f_boca'],
    ['Baja y busca supervivientes. Dicen que hay luz en Campo Candil.', 'candil', 'sabe_brigida|h_lazo|h_mascara'], ['Consigue una soga en Las Vetas.', 'vetas', 'h_lazo'], ['Consigue una máscara en Los Barracones.', 'barracones', 'h_mascara'],
    ['Cruza la Estación Siete y abre su compuerta.', 'estacion7', 'f_estacion'], ['Abre la compuerta de la veta en la Cámara de Extracción.', 'extraccion', 'f_veta'], ['La Antesala exige una ficha de salida. Se guardan en la Caja Fuerte de Villa Ventura, bajo el Pozo Hondo: rompe los tres sellos.', 'villa', '#t_sello>=3|k_ficha'], ['Coge la ficha de salida en la Caja Fuerte.', 'caja', 'k_ficha'], ['Ficha en la Antesala de la Veta.', 'criptaveta', 'f_ficha'], ['Baja al Estómago y termina el turno.', 'estomago', 'jefe_horror'],
    ['Sube por el montacargas de los monjes, más allá de la Raíz Profunda.', 'montacargas', 'sabe_clara|w_fusil'], ['Consigue el fusil del osario.', 'osario', 'w_fusil'], ['Tañe la campana ciega, en lo alto del campanario.', 'campanario', 'f_campana'], ['Lee el sexto nombre, bajo el Pozo de las Ánimas.', 'sala6', 'f_nombre'],
    ['La nave no se abre fuera de hora. Pon en marcha los tres relojes de la Hora Parada, más allá de las Criptas y las Ánimas.', 'observatorio', '#t_hora>=3'], ['Mueve la aguja en la Cúpula.', 'cupula', 'f_hora'], ['Abre la nave de Santa Vela.', 'scriptorium', 'f_nave'], ['Enfréntate a El Custodio.', 'nave', 'jefe_custodio'], ['Decide qué hacer con el nudo.', 'nave', 'f_final']] },
  { id: 'salcedo', title: 'Los hermanos Salcedo', from: 'Sheriff Barragán', start: 'q_salcedo', steps: [['Encuentra a Tuco Salcedo en el Cañón Rojo.', 'canon', 'q_salcedo1'], ['Encuentra a Nacho Salcedo en los túneles de contrabando.', 'tuneles', 'q_salcedo2'], ['Cuéntaselo a Barragán.', 'ultima', 'q_salcedo_fin']], reward: ['plata:200', 'almas:10'] },
  { id: 'pozo', title: 'Lo que pasó en el pozo', from: 'Remedios', start: 'q_pozo_a', steps: [['Busca a Tomás en la cisterna, bajo la plaza.', 'cisterna', 'q_pozo'], ['Dile a Remedios lo que has visto. O no.', 'cantina', 'q_pozo_fin']], reward: ['vida'] },
  { id: 'caravana', title: 'Un día de retraso', from: 'Elías', start: 'q_caravana|sabe_baltasar', steps: [['Encuentra a Elías al fondo del Cañón Rojo.', 'caravana', 'q_caravana'], ['Defiende la caravana.', 'caravana', 'amb_caravana'], ['Habla con Elías.', 'caravana', 'q_caravana_fin'], ['Cuéntaselo a Baltasar en Última Agua.', 'ultima', 'm_caravana_fin2']], reward: ['plata:120', 'pieza'] },
  { id: 'dibujos', title: 'Dibujos al viento', from: 'Lucía', start: 'sabe_lucia|#b_dibujo>=1', count: ['b_dibujo', 6], steps: [['Recoge los seis dibujos. El viento los deja donde ha llorado alguien.', '', '#b_dibujo>=6'], ['Llévaselos a Lucía.', 'ultima', 'm_dibujos_fin']], reward: ['ojo', 'almas:30'] },
  { id: 'campana', title: 'Tres toques', from: 'Cipriano', start: 'q_campana', steps: [['Dispara a la campana de Seis Tumbas y aguanta tres toques.', 'seis', 'q_campana_ok'], ['Habla con Cipriano.', '', 'm_campana_fin']], reward: ['plata:150', 'vida'] },
  { id: 'nombres', title: 'Los nombres del turno', from: 'Brígida', start: '#q_nombre>=1', count: ['q_nombre', 6], steps: [['Encuentra las seis chapas de fichar en Las Entrañas.', '', '#q_nombre>=6'], ['Llévaselas a Brígida.', 'candil', 'm_nombres_fin']], reward: ['petaca', 'almas:25'] },
  { id: 'cuadernos', title: 'Letra pequeña', from: 'Octavio Reuel', start: 'sabe_octavio|q_cuadernos', steps: [['Recupera los cuadernos en la Cámara de Extracción.', 'extraccion', 'q_cuadernos'], ['Decide qué hacer con ellos delante de Reuel.', 'candil', 'q_cuadernos_fin']], reward: ['almas:40', 'ojo'] },
  { id: 'mecha', title: 'Mecha corta', from: 'Chispa', start: 'sabe_chispa', steps: [['Pídele una mecha a Chispa y llévala a la Trituradora antes de que se consuma.', 'trituradora', 'q_mecha_ok'], ['Vuelve con Chispa.', 'candil', 'm_mecha_fin']], reward: ['pieza', 'plata:90'] },
  { id: 'canario', title: 'Lunes', from: 'Hilario', start: 'q_canario_a', steps: [['Encuentra la jaula en el Pozo Hondo.', 'pozohondo', 'q_jaula'], ['Lleva la jaula al canario, en la Galería Inundada.', 'inundada', 'q_canario'], ['Vuelve con Hilario.', 'candil', 'm_canario_fin']], reward: ['vida', 'almas:15'] },
  { id: 'caza', title: 'Cabezas con nombre', from: 'Fausto', start: 'q_caza', steps: [['El Coloso de San Telmo.', 'santelmo', 'elite_coloso'], ['Soga Medina, en Las Vetas.', 'vetas', 'elite_soga'], ['El Capataz Ruiz, en Los Barracones.', 'barracones', 'elite_capataz'], ['Un Heraldo, en la Sala de los Seis Nombres.', 'sala6', 'elite_heraldo'], ['Cobra lo de Fausto.', 'candil', 'm_caza_fin']], reward: ['plata:260', 'pieza'] },
  { id: 'confesiones', title: 'Lo que no dijeron', from: 'Doña Virtudes', start: 'q_velas|#q_confesion>=1', count: ['q_confesion', 3], steps: [['Escucha al muerto del Cementerio de la Frontera.', 'cementerio', 'q_confesion1'], ['Escucha al muerto de las Criptas de los Fundadores.', 'criptas', 'q_confesion2'], ['Escucha al muerto de la Capilla Hundida.', 'capilla', 'q_confesion3'], ['Vuelve con doña Virtudes, en la ermita.', 'ermita', 'm_confesiones_fin']], reward: ['petaca', 'almas:20'] },
  { id: 'duelo', title: 'Uno a uno', from: 'Un cartel en el Bosque Seco', start: 'q_duelo', steps: [['Gana el duelo de los muertos.', 'bosque', 'q_duelo']], reward: ['almas:20'] },
];
const Missions = {
  state: {},
  step(m) { if (!Camp.has(m.start)) return -1; for (let i = 0; i < m.steps.length; i++) if (!Camp.has(m.steps[i][2])) { if (m.main) { if (m.steps.slice(i + 1).some(s => /jefe_/.test(s[2]) && Camp.has(s[2]))) continue; } return i; } return m.steps.length; },
  done(m) { return Camp.one('m_' + m.id); },
  text(m) { const i = this.step(m), s = m.steps[Math.min(i, m.steps.length - 1)]; return s[0] + (m.count && i === 0 ? ` (${Camp.count(m.count[0])} de ${m.count[1]})` : ''); },
  sync() { this.state = {}; for (const m of MISSIONS) this.state[m.id] = this.step(m); },
  check() { // tras cada bandera: anuncia novedades y paga lo cumplido
    if (this.busy) return; this.busy = true;
    for (const m of MISSIONS) {
      const i = this.step(m), old = this.state[m.id]; if (i === old && !(i === m.steps.length && !this.done(m))) continue; this.state[m.id] = i;
      if (i === m.steps.length && !this.done(m)) { Camp.S.flags['m_' + m.id] = true; Camp.dirty = true; const got = (m.reward || []).map(r => Camp.give(r, 'mision_' + m.id + '_' + r.split(':')[0])[0]).join(', '); if (!m.main) { Sfx.play('mision'); UI.news('Encargo cumplido', m.title, got); } }
      else if (i >= 0 && i < m.steps.length && old !== undefined) UI.news(old < 0 ? (m.main ? 'Historia' : 'Encargo nuevo') : m.main ? 'Historia' : m.title, old < 0 ? m.title : this.text(m), old < 0 ? this.text(m) : '');
    }
    this.busy = false;
  },
  // Salas marcadas en el mapa: {sala: principal?}
  goals() { const g = {}; for (const m of MISSIONS) { const i = this.step(m); if (i < 0 || i >= m.steps.length || this.done(m)) continue; const r = m.steps[i][1]; if (r) g[r] = g[r] || m.main ? !!(g[r] || m.main) : false; } return g; },
};
