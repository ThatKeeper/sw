// Documentos y letreros. Cada documento: [título, zona, párrafos...]. El orden en el diario es el de este archivo.
const DOCS = {
  // --- Polvo de Sangre ---
  d_lapida: ['Seis lápidas', 'polvo', 'Cinco nombres y una piedra lisa. Alguien ha rascado el sexto con una navaja, a conciencia, hasta dejar la piedra hundida.', 'Debajo, con otra letra: «Este no. Este que responda».'],
  d_soga: ['Cuerda de cáñamo, usada', 'polvo', 'La soga todavía tiene el nudo. En el cáñamo hay hebras de pelo gris y, prendida de una de ellas, una etiqueta de intendencia:', '«Lote 6. Seis varas. Entregar al sacerdote».'],
  d_raices: ['Informe del agrimensor', 'polvo', 'No son raíces de árbol. No hay árbol. Suben de abajo y se estrechan hacia arriba, como si lo de abajo fuera la copa.', 'Recomiendo no cavar. El señor Ventura recomienda cavar más deprisa.'],
  // --- Las Entrañas ---
  d_ascensor: ['Hoja de turnos', 'entranas', 'Turno 6, 7 de agosto de 1871. Bajan: 113. Suben: —', 'En la casilla de observaciones, con letra muy cuidada: «El turno no ha terminado. Descontar media jornada por retraso».'],
  d_estacion2: ['Cuaderno de la Estación, II', 'entranas', 'La veta no es un mineral. Es un vaso sanguíneo. Llevamos veintidós años sacándole sangre a algo que dormía.', 'Don Evaristo pregunta si duerme mucho o poco. Le digo que cada vez menos. Pregunta si eso afecta al precio.'],
  d_extraccion: ['Carta de Evaristo Ventura', 'entranas', 'Padre Luján: me dice usted que para dormirlo otra vez hace falta parar el sol. Yo le digo que eso tiene un coste.', '«Seis hombres que ya deban la vida, ahorcados a la vez, al mediodía, por mano de uno de ellos.» Muy bien. Tengo a cinco. El sexto me lo ha vendido él mismo.', 'Pide a cambio que curemos a su hija. Prométaselo.'],
  d_barracones: ['Bajo un colchón', 'entranas', 'El capataz Ulloa bajó a por nosotros cuando todos subían. Dijo que no se iba sin el turno entero.', 'Y no se ha ido. Le oímos pasar lista. Contestamos, porque si no contestas, baja a buscarte.'],
  d_pozohondo: ['Placa de sondeo', 'entranas', 'PROFUNDIDAD: 1.113 varas. TEMPERATURA: la de un cuerpo.', '«No perforar más. El fondo ha parpadeado.»'],
  d_criptaveta: ['Oración del minero', 'entranas', 'Señor del turno, que no se acabe la mecha. Señor del turno, que no se caiga el techo.', 'Señor del turno, somos ciento trece y una sola boca. Danos de comer o danos el nombre.'],
  d_raiz: ['Lo que hay al fondo', 'entranas', 'No es una raíz. Es una pestaña.'],
  // --- Tierra Consagrada ---
  d_capilla: ['Sermón del 6 de agosto de 1871', 'consagrada', '«Mañana Dios cerrará un ojo. No tengáis miedo: es para que otro no lo abra.»', '«Harán falta seis pecadores y un verdugo. El verdugo será uno de los seis, porque la culpa pesa más que la cuerda, y yo necesito que pese.»'],
  d_sala6: ['Papel del trato', 'consagrada', '«Yo, el sexto, digo dónde duermen los otros cinco: Abel Cuervo, Rosaura Medina, Jonás y Caín Pike, y la que llaman Madre Coyote.»', '«Pongo yo la soga. A cambio, mi hija vive.»', 'La firma está rascada con una navaja. El trazo de rascar es el mismo que el de firmar.'],
  d_claustro: ['Capítulo del monasterio', 'consagrada', 'El padre Luján ha pedido que le quitemos la cabeza. Dice que con ella duda. Hemos votado. Ha salido que sí.', 'En su lugar pondremos la campana de la veta. Así, si alguna vez quiere despertarse, lo oiremos todos.'],
};
const SIGNS = {
  s_glosa: ['*Un libro encadenado al atril, abierto por una glosa al margen.', 'Si se rompe el cerrojo: sale el sol, los muertos se acuestan, y Aquello empieza a despertar. Años, quizá.', 'Si se guarda el cerrojo: nadie muere, nadie duerme, y hará falta alguien de guardia. Para siempre.', 'No hay tercera opción. He mirado.'],
  s_mover: ['*{KeyA} y {KeyD} para andar, {Space} para saltar. {ShiftLeft} es el dash: hacia donde pulses, incluso en el aire.'],
  s_disparo: ['*{Mouse0} dispara. {KeyF} golpea con el arma. Si golpeas una bala enemiga en el momento justo, se la devuelves.'],
  s_recarga: ['*{KeyR} abre el tambor. {KeyE} tira los casquillos. {Mouse2} mete una bala. {KeyR} cierra.', '*Cuando la aguja cruza la franja dorada, la bala entra fina: pega más y atraviesa.'],
  s_plataforma: ['*{KeyS} te deja caer de una plataforma. Los barriles revientan. La campana llama.'],
  s_ojo: ['*OJO MUERTO. Con {KeyV} el mundo se frena. Dispara sobre cada blanco y vuelve a pulsar {KeyV}: el arma los cobra todos.', '*El ojo se llena matando, acertando a la cabeza, devolviendo balas y ejecutando.', '*{KeyG} bebe de la petaca. Si un enemigo cae de rodillas, {KeyF} lo ejecuta.'],
  s_cruce: ['*AL ESTE, Última Agua. AL SUR, nada bueno. ARRIBA, la horca. {KeyM} abre el mapa y {KeyJ} el cuaderno.'],
  s_pozo: ['*«Se ruega no tirar monedas. Alguien las devuelve.»'],
  s_canon: ['*CAÑÓN ROJO. Al este, el campamento de los Colgados. Al fondo, la caravana y el Patíbulo. La grieta baja más de lo que parece.'],
  s_cardenal: ['*Puerta Cardenal. El cerrojo está del otro lado.'],
  s_eco: ['*Una reja en el suelo. El aire que sube huele a pólvora vieja y a carburo. Se abre desde abajo.'],
  s_puente: ['*La pasarela del Patíbulo está recogida. Los Colgados la manejan desde su campamento, al norte.'],
  s_ascensor: ['*ASCENSOR DE LA COMPAÑÍA. Capacidad: 12 hombres. Alguien ha escrito encima: «o uno de los de ahora».'],
  s_anden: ['*Andén Cero, al este. El raíl está limpio y brillante. Nadie recuerda haberlo limpiado.'],
  s_linea: ['*LA LÍNEA MUERTA. La verja no tiene cerradura ni bisagras: todavía no ha decidido ser puerta.', '*[Región futura: esta zona no forma parte de esta entrega.]'],
  s_pozo_maestro: ['*Pozo Maestro. Los garfios del techo sostenían las jaulas. Con una buena soga podrían sostenerte a ti.'],
  s_lazo: ['*Los garfios suben hasta la segunda galería. {KeyC} lanza el lazo.'],
  s_gas: ['*PELIGRO: GAS DE VETA. Máscara obligatoria. Las máscaras las guarda el capataz, en los Barracones.'],
  s_extraccion: ['*Compuerta de la veta. Se abre desde la sala de mando, sobre la plataforma este.'],
  s_veta: ['*La reja respira. Se abre cuando se abre la compuerta de Extracción, en la Estación Siete.'],
  s_catacumbas: ['*Hacia el norte, el camposanto. Hacia el este, los huesos. Las plataformas de luz solo aguantan mientras las mira un ojo muerto ({KeyV}).'],
  s_sello: ['*Una tapia de sillería, maciza. Entre las juntas se cuela luz. Haría falta algo que atravesara la piedra.'],
  s_camposanto: ['*Camposanto Alto. Al este, la ermita. Al oeste, el bosque y la Puerta Cardenal.'],
  s_claustro: ['*Claustro de Santa Vela. Al este, el scriptorium y la nave. Arriba, la campana ciega.'],
  s_rojo: ['*TERRITORIO ROJO. Más allá no hay sombra, ni siquiera la tuya.', '*[Región futura: esta zona no forma parte de esta entrega.]'],
};
const LEVERS = { f_puente: 'La pasarela del Patíbulo ha bajado', f_eco: 'Lejos, una reja del suelo se ha abierto', f_estacion: 'La compuerta del este está abierta', f_veta: 'La veta late más fuerte: dos rejas se han abierto', f_cardenal: 'La Puerta Cardenal está abierta: hay atajo al cementerio' };
