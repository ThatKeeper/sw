# Estado del contenido

«Probado» significa que lo ha comprobado una prueba automática o una captura revisada. **Ninguna persona ha jugado todavía la campaña de principio a fin.**

| Implementado y probado | Falta por comprobar con personas |
|---|---|
| Campaña cerrada: prólogo, cinco actos, jefe final y dos finales. Las 163 salas y 343 objetos son alcanzables y con camino de vuelta | Duración real |
| Siete regiones con paleta y música propias, y áreas que piden volver con habilidades nuevas | Dificultad: ajustada con un bot, no con jugadores |
| 14 jefes: 8 de historia, 3 opcionales, 2 secretos y el final | Ritmo de compra: calculado, no jugado |
| 14 cinemáticas dibujadas por el juego y 11 portadas según el avance | Mezcla de sonido, voces y música: suena sin errores, nadie la ha juzgado de oído |
| Petaca que frena, se corta con un golpe y se rellena descansando o comprando | Mando: probado con uno simulado |
| Clic derecho propio para cada arma y una moneda secreta | Firefox y Safari |
| Misión principal, prólogo y 27 encargos; ocho expedientes, 40 papeles y 42 relicarios | |
| Mapa de papel, bandolera de armas y libreta de encargos | |
| Quince mañas de movimiento y armas, con sus poses, y sin que ninguna deje a nadie encerrado: la pausa devuelve a la última vela | Si se sienten bien en las manos |
| Modo asistido: quince ayudas por separado, medidas una a una; apagado, el juego no cambia | Si las cantidades son las que cada persona necesita |
| Versión para móvil: controles táctiles, menús, instalación y juego sin conexión, en cinco teléfonos y tabletas emulados | Teléfonos de verdad: tacto, fluidez, sonido en iPhone |
| Otra vuelta con doce votos, muertos con rasgos y jefes bravos | Si los votos están equilibrados entre sí |
| Revancha: sueltos, seguidos y cuatro tandas bravas, con los 14 jefes en sus dos versiones | Si el Panteón entero es superable por una persona: nadie lo ha terminado |
| Ocho salas de maña, cada una con un camino encontrado por ordenador y repetido con la física real | Si los tiempos de oro son razonables |
| Horas, cinco tiempos y doce señales; el pueblo que crece en doce pasos | |
| Once juegos de cantina: jugados a ciegas todos acaban y ninguno regala plata | Si son divertidos |
| 50 muescas, cronómetro con parciales, 18 guiños, ocho pañuelos | No se ha ganado cada muesca jugando: se han probado las reglas y unas cuantas |
| Cuentas: registro, entrada, recuperación con seis palabras y partidas en la nube, contra un Postgres local | La base Neon de verdad: conectada, sin comprobar aún que se guarde una cuenta |
| Motor visual con cuatro perfiles y 23 controles, cada uno con efecto medido en la imagen | Fluidez con una tarjeta gráfica de verdad: aquí solo hay dibujo por software |
| Guardado, tres ranuras, partidas de versiones anteriores, capítulos, Modo Oleadas | |

## Qué comprueba cada prueba
| Prueba | Alcance |
|---|---|
| `entradas` | Por cada puerta lateral se entra corriendo y hay suelo; el rebote del revólver, detrás de Cuervo; a la vereda no se sube sin el lazo |
| `alcance` | Simula los saltos con la física real y recorre la progresión en orden. No incluye enemigos |
| `globales`, `revolver`, `assets` | Nombres sin repetir; recarga del revólver; archivos presentes y al día con el código |
| `navegador/recorrido` | Completa la campaña por sus reglas con dos políticas de respuesta, una por cada final. Salta entre salas y no recibe daño: **no equivale a jugarla** |
| `navegador/prologo` | Cinemática inicial, los cinco, la carreta, la captura, el despertar, la vuelta al escondite, todas las cinemáticas, los dos finales y las portadas |
| `navegador/jefes` | Cada jefe durante un minuto simulado: arranca, cambia de fase, hace daño, no se sale y cae |
| `navegador/trucos` | Petaca, los cuatro clics derechos, la moneda y la tienda |
| `navegador/movimiento` | Las veintidós mañas: velocidades, distancias, daño y que el salto normal no ha cambiado |
| `navegador/movil` | Cada control con toques reales de varios dedos, las cuatro recargas y que todo cabe en cinco pantallas |
| `navegador/asistido` | Cada ayuda, encendida y apagada: daño, trampas, salud, velocidades, dash, saltos, levantarse, recarga, puntería, petaca, mapa y partidas con el antiguo «Recibir menos daño» |
| `navegador/instalado`, `offline` | Se instala, abre sin red ni servidor, y la lista de archivos guardados está al día |
| `navegador/bot` | Entradas al azar en las 163 salas; combate con los controles reales contra cada jefe |
| `navegador/confines` | Partidas anteriores, compuertas de tres palancas, cerraduras, embargo de armas, Temple |
| `navegador/interfaz` | Portada, capítulos, opciones, teclas, mando simulado, expedientes, todos los botones de los cuadernos y seis tamaños de ventana |
| `navegador/novedades` | Portada, assets, expedientes, encargos, partidas antiguas, menú radial, voces y el modo de pruebas |
| `navegador/graficos` | Los cuatro perfiles, que cada opción cambie la imagen, que romper cacharros no toque el mapa, reservas en un tiroteo largo, ajuste automático y pérdida de la tarjeta gráfica. `GRAFICOS=2` delante de cualquier otra prueba la repite con el perfil Alto |
| `navegador/revancha` | Los 14 jefes en versión normal y brava, todos seguidos, caer a mitad, dejarlo y volver a la portada |
| `navegador/expansion` | Sentidos, mecanismos, rutinas del pueblo, cámara de diálogo, orquesta, trastornos, secretos, velada, sucesos y lo roto que sigue roto. El sonido se comprueba por sus valores, no de oído |
| `navegador/salas` | Repite el camino guardado de cada sala de maña y comprueba que entra en el tiempo de oro. Con `buscar` encuentra uno nuevo si cambias la sala |
| `navegador/vuelta` | Qué se conserva y qué no, cada voto, los rasgos, las horas y el tiempo en todas las salas con cielo, las señales, el pueblo, los once juegos, los guiños, las muescas y el cronómetro |
| `api`, `navegador/cuentas` | Registro, entrada, límite de intentos, recuperación, conflictos entre equipos y borrar la cuenta, contra un Postgres que arranca la propia prueba |
| `navegador/sistemas` | Guardado, partidas dañadas, muerte, oleadas, plataformas espectrales, recarga de las cuatro armas |

## Duración: estimación
Hay 163 salas (417 pantallas), 399 enemigos fijos, 24 emboscadas con 187 más, 14 jefes y unas 25.000 palabras de texto.

| Parte | Horas, explorándolo casi todo |
|---|---|
| Recorrer y explorar, con vueltas atrás | 2,5 a 3,5 |
| Combate normal, contando los que reaparecen | 1,5 a 2 |
| Jefes, con varios intentos | 1,5 a 2,5 |
| Diálogos, papeles y cinemáticas | 1,5 a 2 |
| Menús, tiendas y mapa | 0,5 |
| **Total** | **unas 7,5 a 10,5 h** |

La historia sola debería quedarse entre 5 y 7 horas. Son cálculos, no mediciones.
**El objetivo de 50 horas de historia no se cumple.** Llegar ahí pediría entre siete y diez veces más contenido, o repetirlo; se ha preferido no rellenar con recados ni enemigos con más vida.

## Dificultad: referencia
Un bot con puntería casi perfecta, solo el revólver y tres mejoras de vida gana a los jefes de los primeros actos en 20 a 55 s, y pierde casi siempre contra Rosaura, el Maquinista, Sujeto Cero, el Falsario y el Traidor. Una persona llega a ellos con más vida, cuatro armas y sus trucos.

## Problemas conocidos
1. Al entrar en una sala nueva puede notarse un tirón, disimulado por el fundido.
2. Sin cuenta, el guardado vive en el navegador: borrar sus datos borra las partidas. No hay exportación.
3. Un lector de pantalla lee los menús, no la partida, que es un lienzo. En el móvil, los botones tapan parte del lado derecho; se pueden encoger y aclarar en Opciones.
4. La fluidez en teléfonos no está medida en uno real. En la máquina de pruebas, sin tarjeta gráfica, el código propio gasta unos 2 ms por fotograma; lo demás es copiar imágenes, que en un teléfono hace la gráfica.
5. Los perfiles Medio, Alto y Ultra no están medidos en una tarjeta gráfica de verdad. Sin ella van a unos 8 fotogramas por segundo, y por eso de fábrica se elige Bajo.
6. `navegador/interfaz` puede fallar en «la tecla nueva abre el tambor» si la máquina va cargada: con `GRAFICOS=2` y sin tarjeta gráfica, o con otras pruebas a la vez. No le dan tiempo sus esperas. A solas pasa.
7. Las cajas de atrezo no sostienen a nadie. Van más oscuras que las que sí, pero alguien puede intentar subirse.
8. La música por capas, el eco y los silencios no se han escuchado: las pruebas solo miran sus valores.
9. Los aldeanos andan por su planta y entran por puertas cercanas. No suben escaleras ni cambian de sala paso a paso.
10. Las zonas de trastorno cambian el peso y el paso, pero no guardan premios propios.
