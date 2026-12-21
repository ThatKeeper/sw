// LAS BÓVEDAS DE VENTURA: descenso opcional bajo Las Turbinas, abierto al acabar con El Turno.
// Papeles, gente, encargos y guiones. Las salas están en salas-confines.js y el jefe en js/boss-ventura.js.
Object.assign(SIGNS, {
  s_descenso: ['*BÓVEDAS PARTICULARES DE D. EVARISTO VENTURA. Solo accionistas.', { if: 'jefe_horror', then: ['*La trampilla del suelo está abierta. Los contrapesos eran ciento trece y ya no pesan.'], else: ['*Una trampilla en el suelo, trabada por un contrapeso enorme. El cartel lo explica: «Sujeta por el Turno». Mientras el Turno siga en su puesto, no se moverá.'] }],
});
Object.assign(DOCS, {
  d_descenso: ['Reparto de dividendos', 'entranas', 'Accionista mayor: E. Ventura. Accionista segundo: E. Ventura. Accionista tercero, por si acaso: E. Ventura.', 'Dividendo por muerto y día: 2 centavos. Días transcurridos: uno. El contable ha escrito al lado, muy pequeño: «y lo que queda».'],
  d_recibidor: ['Libro de visitas', 'entranas', '«Una casa preciosa.» «Una casa preciosa.» «Una casa preciosa.» Trescientas firmas distintas y una sola letra.', 'La última visita ha escrito otra cosa: «¿Por qué no hay ventanas?». Al lado consta el importe de la multa.'],
  d_comedor: ['Menú de la junta anual', 'entranas', 'Entrante, sopa. Segundo, sopa. Postre, el informe de resultados.', 'Nota del servicio: «Los señores accionistas llevan seis años sentados. No comen, pero tampoco se levantan. Retirar las servilletas con pinzas».'],
  d_biblioteca: ['Contrato tipo', 'entranas', 'Cláusula 1: el empleado trabajará hasta el fin del día. Cláusula 2: el día lo mide la Compañía.', 'Cláusula 9, bajo una mancha de café: «Si el empleado muere, la vacante la cubrirá el empleado».'],
  d_biblioteca2: ['Contrato de la Compañía con nadie', 'entranas', 'La Compañía Ventura cede a «lo que hay debajo» un peso de carne al mes. Recibe a cambio que no suba.', 'Lo que hay debajo firmó. No es una firma: es una quemadura con forma de ojo. El notario pidió el traslado ese mismo día.'],
  d_invernadero: ['Cuaderno de jardinería', 'entranas', 'He puesto un naranjo donde la veta asoma. Ha dado fruto en una semana. La naranja tenía pulso.', 'Don Evaristo quiere un jardín para la señora. La señora no ha bajado a verlo. Yo tampoco volvería, pero vivo aquí.'],
  d_capillaprivada: ['Carta de Mercedes a su marido', 'entranas', 'Evaristo: me preguntas qué me falta. Me falta el pozo de mi pueblo, que era de todos. Lo cerraste para regalármelo.', 'He tirado el anillo a la veta. No por rabia. Es que quería ver algo tuyo caer sin que lo recogieras.'],
  d_baile: ['Carné de baile', 'entranas', 'Vals: ocupado. Vals: ocupado. Vals: ocupado. No hay más piezas. La orquesta no se sabe otra.', 'Al final, a lápiz: «Me duelen los pies desde agosto. Por favor, que alguien se equivoque de compás».'],
  d_elevador: ['Límite de carga', 'entranas', 'Máximo, 40 lingotes o 6 personas. En caso de duda, bajen los lingotes.', 'Con un clavo: «Íbamos seis. Había un lingote».'],
  d_vetamadre: ['Última página de un geólogo', 'entranas', 'No es un filón. Los filones no se apartan cuando los tocas. Lo que llevamos veinte años picando es la costra.', 'He pegado el oído. Hay dos ruidos: uno muy grande, que duerme, y uno pequeño, que cuenta dinero.'],
  d_antedespacho: ['Orden del día', 'entranas', '1. Ruegos. 2. Preguntas. 3. Se deniegan ambos.', '4. Don Evaristo bajó a comprobar un ruido. El ruido era él, que ya estaba abajo. No conviene que se conozcan.'],
  d_tesoro: ['Testamento de don Evaristo', 'entranas', 'Lego todo lo que tengo a mí mismo. Si yo faltara, a mí mismo.', 'No hay testigos. En su lugar, un espejo clavado a la página, y en el espejo el despacho vacío.'],
});
Object.assign(SPOTS, {
  q_anillo: { label: 'Coger el anillo', script: 'anillo', art: 'brillo' },
  q_contratos: { label: 'Abrir la última caja', script: 'contratos', art: 'brillo' },
});
Object.assign(SCRIPTS, {
  anillo: pickUp('*Un anillo de oro, abollado, medio hundido en la veta. Por dentro pone: «Mercedes: todo lo mío es tuyo».', '*La veta ha crecido alrededor sin llegar a tocarlo. Es lo único de aquí abajo que no ha querido.'),
  contratos: [{ do: () => { Camp.set('q_contratos'); Sfx.play('gate'); } }, '*La última caja no guarda oro. Guarda papel: miles de contratos, atados por pueblos con cinta verde.', '*Está el de Ramiro, el de Juanito y el de Gabriel Ortega. Está el de Octavio Reuel. Está el de ciento trece hombres en una sola hoja.', '*Y al fondo, en un sobre aparte, uno con el nombre rascado. Verdugo eventual. Pago: una hija.', { ask: [
    ['Quemarlos todos', [{ do: 'contratos_quemados' }, '*Arden sin humo. Cada hoja hace, al prender, el ruido de alguien que se sienta después de un día muy largo.', '*El tuyo es el último. Tarda un poco más que los otros.', { do: 'm_contratos_fin' }]],
    ['Quemar los ajenos y guardar el tuyo', [{ do: 'contratos_guardado' }, '*Arden todos menos uno. Lo doblas en cuatro y te lo metes bajo la camisa, donde la soga dejó sitio.', '*Hay cosas que uno firmó. Conviene acordarse de cuáles.', { do: 'm_contratos_fin' }]]] }],
  ventura_intro: [{ who: 'ventura' }, '*Detrás del escritorio hay un hombre inmenso. Tiene una caja fuerte donde los demás tienen el vientre. Está contando.', 'Siéntese. No, ahí no, que está vendida.', '>Evaristo Ventura.', 'Propietario. Bajé a comprobar un ruido y resultó que era una oportunidad. ¿Viene por lo del Turno? Ciento trece empleados. ¿Sabe lo que cuesta despedir a ciento trece empleados? Nada. Por eso me ofende tanto.', { ask: [
    ['Le compró una niña a un padre', ['Le vendí un milagro a un cliente. Pagó con su nombre, que no usaba. Si no quedó satisfecho, haberlo puesto por escrito.']],
    ['El día se acaba, don Evaristo', ['El día es mío. Tengo el recibo.', 'Si se acaba, vence todo. Todos los sueldos, todos los años, todos los muertos, de golpe. ¿Usted ha visto alguna vez una factura así?']]] }, 'Voy a embargarle las armas. Una por una. Si le quito la que lleva en la mano, saque otra; si no tiene otra, haber ahorrado.'],
  ventura_fin: [{ who: 'ventura' }, '*La puerta de la caja se queda abierta. Dentro no hay nada. Una estantería y una moneda de cuarenta que no es suya.', 'No puede ser. Lo contaba todos los días. Lo contaba...', '>Todos los días era el mismo día.', '*Ventura mete la mano en el hueco, hasta el hombro, buscando. Sigue buscando cuando ya no queda brazo.', '*Detrás del despacho, un cerrojo que nunca se había movido se mueve.'],
});
Object.assign(NPC, {
  crisanto: { name: 'Crisanto, mayordomo', look: { coat: 'negro', hat: 'nada', beard: 1, thin: 1 }, say: [
    ['m_contratos', ['He abierto todas las puertas. Todas. Luego me he sentado en un sillón de los buenos. No sabía que rechinaban.']],
    ['jefe_ventura&!cris_libre', ['He oído el golpe. Le confieso que he seguido puliendo la cuchara. Es la costumbre.', '>Ya no tiene a quién servir.', 'No. ¿Verdad? Qué cosa tan rara de llevar en los hombros. Tenga, esto era de las propinas. Seis años de propinas de gente que no se iba.', { give: 'plata:120' }, { do: 'cris_libre' }]],
    ['!sabe_crisanto', ['¿A quién anuncio?', '>A nadie.', 'Excelente. Es el nombre que más se repite en el libro. El señor recibe al fondo, por el Montacargas de Caudales. La señora no recibe: está en la capilla, por la biblioteca y el invernadero.', 'Un consejo, si me lo permite. Los papeles del señor persiguen a las visitas. Si uno le alcanza, el arma que lleve en la mano deja de ser suya un ratito. Las otras, no.', { do: 'sabe_crisanto' }]],
    ['', ['Al comedor, derecho. No se siente a la mesa. Luego se ofenden y se levantan todos.']]] },
  mercedes: { name: 'Mercedes de Ventura', look: { coat: 'verde', skirt: 1, hair: 'mono', prop: 'vela' }, say: [
    ['m_anillo&jefe_ventura', ['He notado que ya no estaba. Fue como cuando deja de sonar algo que llevabas años sin oír.', 'Voy a subir a ver un pozo. Me han dicho que vuelve a ser de todos.']],
    ['m_anillo', [{ if: 'anillo_ortega', then: ['Casilda Ortega. Pagará el agua de dos inviernos. Dígale que no es caridad: es el cambio.'], else: ['Lo llevo colgado, no puesto. Hay una diferencia y me ha costado treinta años encontrarla.'] }]],
    ['q_anillo', ['Eso lo tiré yo. Lo tiré muy lejos.', '*Lo coge con dos dedos, como se coge una avispa muerta.', 'Lo recogió la veta y no lo quiso. Hasta ella tiene mejor gusto. ¿Qué hace una con esto?', { ask: [
      ['Véndalo y pague el agua de los Ortega', [{ do: 'anillo_ortega' }, 'Los cuarenta pesos. Sí. Yo servía el café mientras Fermín firmaba. Le puse dos terrones. Me pareció que con eso ya ayudaba.', { do: 'm_anillo_fin' }]],
      ['Quédeselo, para acordarse', [{ do: 'anillo_mercedes' }, 'Para acordarme. No de él. De la que dijo que sí.', { do: 'm_anillo_fin' }]]] }]],
    ['!sabe_mercedes', ['Si viene a rezar, hay sitio. Si viene a cobrar, la puerta por la que ha entrado sirve también al revés.', '>¿Es usted su mujer?', 'Soy la primera cosa que compró. Fui barata: un pozo y una promesa. Aquí abajo la capilla es mía; es la única habitación que no tiene caja.', 'Tiré el anillo a la Veta Madre, más abajo del montacargas. Desde entonces él cuenta más despacio, como si le faltara un número. Me gustaría volver a verlo. Una vez. Para estar segura.', { do: 'sabe_mercedes' }]],
    ['', ['La Veta Madre, al fondo del montacargas. Brilla mucho todo lo demás. Lo que no brille, eso es.']]] },
  contable: { name: 'Anselmo Prieto, contable', look: { coat: 'gris', hat: 'nada', glasses: 1, thin: 1, beard: 1 }, say: [
    ['m_contratos', ['He hecho la suma final. Da cero. Nunca me había dado cero. Es precioso, es redondo.']],
    ['jefe_ventura', ['La última caja está detrás de su despacho. Yo no tengo llave. Usted, por lo visto, tampoco la ha necesitado.']],
    ['!sabe_contable', ['Chist. Si pierdo la cuenta tengo que empezar desde agosto.', '>¿Qué cuenta?', 'Lo que se debe. A todos. Si el día terminara, vencería entero. Por eso el señor pagó a un cura para que no terminara. El cura creía que salvaba el mundo. Puede que también. En contabilidad lo llamamos «coste compartido».', 'Los contratos están en la última caja, detrás del despacho. Mientras existan, arriba nadie se muere del todo: siguen en plantilla.', 'El señor lleva la caja en el cuerpo. Es dura por fuera. Pero después de cada esfuerzo la abre para comprobar que sigue lleno. Ahí. Yo no le he dicho nada.', { do: 'sabe_contable' }]],
    ['', ['Cuando la abre, cuenta hasta dos y pico y la cierra. Llevo años cronometrándolo. Uno tiene que tener algo.']]] },
});
NPC.abuelo.say.unshift(['m_contratos&!abuelo_papel', ['*Don Fermín tiene la mano abierta sobre la mesa. La mira.', 'Se me ha ido la tinta de los dedos. Seis años lavándome y se ha ido hoy, sola.', { if: 'contratos_guardado', then: ['Usted se ha guardado uno. No me diga cuál. Yo también lo habría hecho.'], else: ['Los ha quemado todos. El mío también. Gracias. No me lo merecía, y gracias.'] }, { do: 'abuelo_papel' }]]);
MISSIONS.push(
  { id: 'anillo', title: 'La primera compra', from: 'Mercedes de Ventura', start: 'sabe_mercedes|q_anillo', steps: [['Encuentra el anillo en la Veta Madre, al fondo del montacargas.', 'vetamadre', 'q_anillo'], ['Llévaselo a Mercedes, en su capilla.', 'capillaprivada', 'm_anillo_fin']], reward: ['vida', 'almas:60'] },
  { id: 'contratos', title: 'Coste compartido', from: 'El contable', start: 'sabe_crisanto|sabe_contable|jefe_ventura', steps: [['Baja por las bóvedas hasta el despacho de don Evaristo y haz que rinda cuentas.', 'despacho', 'jefe_ventura'], ['Abre la última caja, detrás del despacho, y decide qué hacer con los contratos.', 'tesoro', 'm_contratos_fin']], reward: ['pieza', 'almas:80'] },
);
Object.assign(ELITES, { pareja: { name: 'La pareja de baile', hp: 1.6, plata: 110, almas: 18 } });
