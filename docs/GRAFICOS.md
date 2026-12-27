# Motor visual

El juego sigue dibujando con Canvas 2D. Si la tarjeta gráfica lo permite, `Compo` recoge esas mismas capas, las ilumina con WebGL 2 y devuelve la imagen al lienzo; la interfaz se pinta encima, como siempre. Con el perfil **Bajo** no se crea ni una textura.

## Quién hace qué (`js/gfx/`)
| Archivo | Global | Trabajo |
|---|---|---|
| `perfiles.js` | `Gfx` | Perfiles, valores efectivos, color de cada región, foco de las escenas y ajuste automático |
| `materia.js` | `Materia` | De qué está hecho cada tipo de suelo: brillo, aspereza, metal, translucidez. Rejilla de tapas para sombras y charcos |
| `luces.js` | `Luces` | Junta las luces de la pantalla, se queda con las más importantes y calcula sus sombras |
| `sombreadores.js` | `Sombreadores` | El GLSL |
| `compositor.js` | `Compo` | Texturas, pasadas, ondas de choque, y vuelta al 2D si algo falla |
| `particulas.js` | `Motas` | Reserva de 640 partículas con choque: astillas, chispas, polvo, cristal, gotas, humo y ceniza |
| `combate.js` | `Impactos`, `Tiron`, `Estelas` | Marcas y restos por material, tirón de la cámara por arma, estelas |
| `destrozos.js` | `Destrozos` | Cacharros que se rompen y trozos con física |
| `ambiente.js` | `Ambiente` | Viento, plantas, bichos, ceniza y primer plano |
| `clima.js` | `Clima` | Lluvia, arena, niebla, ceniza, viento, charcos y relámpagos, con cambios graduales. Las reglas del tiempo siguen en `Cielo` |
| `entorno.js` | `Entorno` | Faroles, sogas, telas y verjas que se mueven; polvo por superficie; lo que pasa cerca de una explosión |
| `impacto.js` | `Impacto` | Cuánto se para la imagen en cada golpe y los fotogramas de impacto |
| `anomalias.js` | `Anomalias` | Lo que no encaja en la Estación Siete y cerca de la veta |

## Un fotograma
`Render.frame` dibuja cuatro capas y las sube: `B` fondo, `D` decorado y objetos, `A` personajes, `F` lo que brilla por sí mismo (balas, fuego, viñetas). `Compo.frame` hace: luz y sombras → rebote → niebla → composición con relieve, materiales y oclusión → agua y reflejos → resplandor → rayos → tono, color, desenfoque y viñeta.

## Técnicas de 3D, en 2D
| Técnica | Aquí |
|---|---|
| Mapa de normales y aspereza | Se deducen del dibujo en el sombreador; la aspereza sale de la tabla de `Materia`. No hay texturas nuevas que mantener |
| Sombras suaves | Un mapa polar de distancias por luz, trazado sobre la rejilla del mapa; se reutiliza mientras la luz no se mueve |
| Iluminación global | El mapa de luz, multiplicado por el color de lo iluminado y difuminado a baja resolución |
| Oclusión ambiental | Cercanía a las paredes de la rejilla y a la silueta de los personajes |
| Dispersión en piel y tela | La luz que llega por detrás del dibujo tiñe los bordes de los personajes |
| Reflejos | La escena vista del revés, con ondas, en agua, charcos de lluvia y suelos pulidos |
| Profundidad de campo | Desenfoque por capa, no por píxel. En combate está apagada |
| Tonos | Curva ACES mezclada con el color original para no perder la paleta |

## Reglas
- Nada de `js/gfx/` cambia la partida. La destrucción es de atrezo: no toca `World.grid`, no choca con nadie y no da premios. Las paredes y cajas que sí cuentan siguen en `World` y `Camp`.
- El tirón y la sacudida mueven la imagen, no la mira.
- El azar de lo visual es `vr`, no el de las reglas.
- `Clima.viento` manda sobre todo lo que se mueve con aire. Tiene signo: negativo sopla hacia la izquierda.
- Una anomalía no explica nada, no ocurre en combate y nunca toca posiciones, choques ni relojes. Solo salen en las salas de `Anomalias.SALA`.
- La parada (`Game.freeze`) pasa siempre por `Impacto.parada`, que pone tope y reparte un cupo para que una racha no trabe la partida. Lo que se pulsa mientras tanto se guarda.
- Los fotogramas de impacto no salen seguidos, ni con movimiento reducido.
- Cada opción debe cambiar la imagen: lo mide `tests/navegador/graficos.js`.
- `Compo.fail` apaga lo avanzado y el juego sigue en 2D. Si se pierde la tarjeta gráfica y vuelve, se rehace solo.

## Qué cuesta y cómo se ahorra
Medido sin tarjeta gráfica, que sirve para comparar entre sí y no como fluidez real. El código propio ronda los 3 ms por fotograma; lo caro son los sombreadores.
- Relieve y rincones de las paredes (`muros`) y su sombra al sol (`tapasol`) se calculan una vez por sala, a cuatro puntos por casilla.
- Cada luz tantea tres puntos de su sombra: solo la penumbra hace la cuenta entera.
- La composición no calcula el fondo ni el decorado que quedan tapados.
- El agua se dibuja solo alrededor de las charcas.
- Los sombreadores se encargan todos a la vez, para no compilar a mitad de partida.
- Las sombras de cajas y barriles solo se rehacen cuando algo se mueve (`Destrozos.ver`); un farol quieto conserva las suyas.
- Péndulos, telas y anomalías solo se calculan cerca de la pantalla, y si el equipo va justo `Gfx.now` baja su nivel.
- Las líneas de tensión se pintan en memoria 24 veces por segundo, y el cielo comparte cálculo entre regiones.

## Añadir
- **Una luz**: `Luces.spark(x, y, radio, color, fuerza, segundos)` si es un instante; dentro de `Luces.gather` si es fija.
- **Un material**: fila en `Materia.FISICO` y su respuesta al disparo en `Impactos`.
- **El tiempo de una sala**: fila en `Clima.SALA`, o en `Clima.REGION` si es de toda la zona. Para un momento suelto, `Clima.evento({ viento: 3 }, segundos)`.
- **Algo que cuelga**: `Decor.cuelga('soga' | 'bandera', x, y, …)` al pintar la sala. Un farol colgante es `Decor.lamp(…, 'lantern', techo)`.
- **Una anomalía**: fila en `Anomalias.SALA` para que la sala sea rara; `Anomalias.evento('hueco' | 'onda', x, y, segundos, fuerza)` para una puntual; `Anomalias.provoca(nombre)` para un suceso.
- **Un foco**: `cono: Luces.cono(ángulo, mitad)` al añadir la luz.
- **Una opción**: clave en los cuatro `Gfx.PERFILES`, fila en `Opts.LIST` y caso en la prueba.

## Doble clic
Con `file://` el navegador no deja que la tarjeta gráfica lea los PNG sueltos. Por eso existe `assets/dibujos.js`, los mismos dibujos empaquetados: solo se carga así, y no se publica. Tras cambiar un dibujo, `node herramientas/empaquetar-assets.js`.
