# Arquitectura

Scripts clásicos en orden de dependencia, sin módulos ni compilación. Cada archivo publica pocos nombres globales y ninguno se repite.

| Capa | Archivos | Qué hace |
|---|---|---|
| Datos | `js/data/*`, `js/config.js` | Salas, biomas, textos, gente, misiones, mejoras, ajustes |
| Reglas | `world`, `rooms`, `revolver`, `weapons`, `manas`, `soltura`, `contra`, `sentidos`, `trastorno`, `player`, `enemies`, `foes`, `foes-confines`, `foes-linea`, `bosses`, `boss-ventura`, `boss-seis`, `especiales`, `game` | Simulación a 1/120 s, sin dibujar |
| Campaña | `js/campaign/*` | `Camp` (estado, salas, guardado), `Eye` (Ojo Muerto), `Talk` y `Folk` (diálogos), `Menus` |
| Arte | `js/art/*`, `render.js` | Sprites horneados, decorado, objetos, luz, HUD |
| Motor visual | `js/gfx/*` | Luz, sombras, materiales, posproceso, partículas, destrucción y ambiente. Ver [GRAFICOS.md](GRAFICOS.md) |
| Sonido | `audio.js`, `audio-campana.js` | Efectos, temas y ambientes sintetizados: el taller del que salen los archivos de `assets/`. Los arreglos por lugar están en `ARREGLOS` y `ROOM_THEME` |
| Assets | `assets.js`, `assets/` | Carga hojas, música y sonidos grabados; si falta algo, se genera al vuelo |
| Voces | `voces.js`, `data/voces.js` | Garganta sintetizada: enemigos y personajes, con su tipografía |
| Interfaz | `js/ui/*`, `ui.js`, `portada.js`, `campaign/menus.js`, `campaign/cronica.js`, `css/*`, `index.html` | Todo lo que se lee y se pulsa. Ver [INTERFAZ.md](INTERFAZ.md) |
| Pruebas a mano | `secreto.js` | Panel de F2. Sus ganchos son `step`, `after` y `draw` |

## Regla central: todo lo que el mundo recuerda es una bandera
`Camp.S.flags` guarda llaves, decisiones, cofres y jefes. Salas, misiones y diálogos son condiciones sobre ellas:
`a&!b|c` (y, no, o) y `#q_nombre>=6` (cuántas banderas empiezan así). Las misiones no tienen estado propio: su etapa es la primera sin cumplir, así que no pueden desajustarse.

## Salas
Cada sala ocupa celdas de 32×18 casillas en un mapa común; las conexiones salen de la vecindad. El suelo de la celda `n` está en la fila `18n+15`.

- `ex: 'L0 R1 U0 D2'`: lados abiertos y en qué celda.
- `ops`: geometría. Con rectángulo `c0 r0 c1 r1`: `R` roca, `A` aire, `X` cajas, `K` pared agrietada, `O` lodo, `W` tablones, `Z` sello. Con tramo `c0 r c1`: `P` plataforma, `E` plataforma espectral, `S` pinchos. Además `H c r` gancho del lazo, `B c r` barril, `G bandera c0 r0 c1 r1` compuerta, `V c ancho techo suelo periodo fase` prensa, `N` gas.
- `obj`: `tipo id columna fila argumentos` (`rest`, `chest`, `item`, `doc`, `npc`, `door`, `lever`, `lock`, `spot`, `sign`). `foes`: `tipo columna fila [élite]`.
- `amb`: emboscada con oleadas. `boss`: jefe. `town`: asentamiento.

- Una compuerta también acepta un recuento: `G #t_comp>=3 …` se abre con la tercera palanca.

## Los Confines y las Bóvedas
`salas-confines.js` añade 43 salas a las tres regiones. Sus textos, gente y encargos están en `confines.js` y `bovedas.js`, que se cargan los últimos y solo amplían las tablas. `Camp.check` abre a las partidas anteriores las cerraduras nuevas que ya habían dejado atrás.

## El prólogo
El Escondite, La Cuadra y la Vereda existen dos veces: la sala normal, en ruinas, y su variante `pro`, viva. `Rooms.live` elige según la bandera `prologo`. Caer en la emboscada no cuenta como muerte: `Prologo` crea la partida limpia, guarda lo hablado (`pro_*`) y despierta a Sexto en la tumba.

## Añadir contenido
- **Sala:** un objeto en `js/data/salas-*.js`. **Región:** además, una clave en `ZONES` y sus biomas.
- **Enemigo:** ficha en `KINDS`, comportamiento en `foes.js` y dibujo en `bestiario.js`.
- **Misión:** una entrada en `MISSIONS` y sus líneas en `gente.js`.
- **Arma:** ficha en `WEAPON`, clase con la interfaz de `Revolver`, `makeGun` y dibujo en `armas.js`.
- **Jefe:** ficha en `KINDS` (`might` es cuánto más duelen sus golpes), textos en `BOSSES` y una lista de movimientos por fase en `boss-seis.js`; los movimientos (`shot`, `fan`, `dash`, `wave`…) son comunes. Dibujo en `js/art/jefes-seis.js`.
- **Cinemática:** una entrada en `CINES` (`campaign/cine.js`): planos con duración, texto y una función `art(g, t, u)`. `ROOM_CINE` la lanza al entrar en una sala.
- **Portada:** una entrada en `Covers.LIST` (`js/art/portadas.js`): sala, encuadre, música, aire y la condición `when`.
- **Truco de arma:** `Special.LIST` y `Special.fire` en `especiales.js`; se aprende con el objeto `a_<arma>`.

`docs/CONTENIDO.md` lo escribe `herramientas/generar-contenido.js`: vuelve a ejecutarlo si cambian los datos.

Tras tocar salas, ejecuta `node tests/alcance.test.js`: comprueba que todo se alcanza en algún orden y que siempre hay vuelta. `tests/entradas.test.js` mira que nadie se caiga al entrar: las puertas por encima del suelo de la sala llevan repisa y tablones (`Rooms.ledge`), y en un pozo con dos puertas a la misma altura, una pasarela entera.

## Rendimiento
Cada sala se hornea al entrar y se guardan las cuatro últimas. Las listas de efectos, proyectiles y charcos se vacían al cambiar de sala. Partículas, trozos y luces salen de reservas de tamaño fijo, y lo que queda fuera de la pantalla no se dibuja. Si faltan fotogramas, `Gfx.measure` va soltando lo más caro.

## Modo asistido
`js/asistido.js` (`Asist`) guarda los valores y el resto del juego le pregunta: `wound` (daño que recibes, con las trampas aparte), `bite` (tus golpes), `slow` (enemigos y sus balas), `speed` (el bucle entero), `dash`, `lives`, `rise`, `hold` (el tiempo parado del dash). Apagado, todo devuelve el valor neutro. La recarga solo conoce `CFG.gun.slack` y `CFG.gun.sure`, para que las armas sigan probándose sin navegador. Una ayuda nueva es una fila en `Asist.LIST` y una pregunta donde haga falta.

## Otra vuelta, revancha y salas de maña
- `js/campaign/otravida.js`: `VOTOS`, `RASGOS`, `ECOS` y `Otra`. El resto del juego le pregunta (`dmg`, `pay`, `souls`, `speed`, `sense`…) y sin votos todo devuelve el valor neutro. `Otra.KEEP` dice qué banderas pasan de vuelta. «antes:x» es la bandera x de la vuelta anterior.
- `js/campaign/prueba.js` (`Trial`) guarda la partida entera, monta una prueba y la devuelve intacta al salir. La usan `revancha.js` y `caras.js`. `js/bravos.js` son las versiones mejoradas.
- Tras tocar una sala de `CARAS`: `node tests/navegador/salas.js buscar cara_x 40 1` busca otro camino y lo guarda en `salas.json`.

## Cielo, pueblo, mesa, muescas y guiños
- `cielo.js`: la hora y el tiempo se leen como banderas (`noche`, `lluvia`…), así que valen en cualquier condición. `SENALES` y `TIEMPO` añaden señales y frases.
- `pueblo.js`: una fila de `VECINDAD` es una bandera, un sitio y un dibujo.
- `cantina.js`: cada juego de `JUEGOS` tiene `start`, `acts`, `draw` y, si se mueve solo, `step`. Acaba llamando a `M.end(veces, texto)`.
- `logros.js`: una fila de `MUESCAS` por logro; `Logros.did(suceso)` cuenta y `Logros.look()` reparte. `Perfil` (en `js/cuenta.js`) guarda lo que es de la persona y no de una partida.
- `guinos.js`: una fila de `GUINOS` y su dibujo en `Guinos.draw`.

## Cuentas
`api/cuenta.js` y `api/partidas.js` son funciones de Vercel; lo común está en `api/_lib`. Contraseña y palabras se guardan con scrypt; la sesión, como huella en una cookie que el código de la página no puede leer. Sin `DATABASE_URL` contestan 503 y el juego oculta el registro.

## Movimiento y móvil
`js/manas.js` (`Feats`) guarda las combinaciones de dash, salto y armas; el jugador y las armas solo le avisan de lo que pasa. Sus números están en `CFG.moves`. La carrera ganada se conserva encima de la velocidad normal y se gasta sola. Hay un dash (`dashCharges`), dos con la segunda espuela o con el modo asistido (`dashMax`); en el aire se recupera más despacio que en el suelo.

El móvil es el mismo juego con `js/ui/tactil.js` delante. `manifest.webmanifest` y `sw.js` lo hacen instalable: `sw.js` lleva la lista de archivos y su huella, así que **tras tocar `index.html`, `css`, `js` o `assets` hay que pasar `node herramientas/generar-offline.js`**; si no, los teléfonos seguirían con la versión anterior y `tests/offline.test.js` falla. Solo se registra en https (o con `?sw` en local).

## Expansión: cuerpo, sentidos y mundo
Ningún sistema de estos tiene bucle propio: se cuelgan de `player`, `enemies`, `game`, `Camp` o `Render`.

| Archivo | Nombre | Qué hace |
|---|---|---|
| `soltura.js` | `Soltura` | Agarre a la pared, salto de apoyo, caída pesada, rozamiento del suelo y órdenes guardadas unas centésimas |
| `contra.js` | `Contra` | Parar golpes, devolver, balas contra balas, rebotes, partes del cuerpo, combinaciones de armas y choque con la pared |
| `sentidos.js` | `PERSONA`, `Sentidos`, `Habitos`, `Memoria` | Carácter de cada enemigo, vista, oído y rastro; lo que los jefes aprenden de ti (`Camp.S.mem`) |
| `trastorno.js` | `Trastorno` | Zonas donde cambian el peso y el paso |
| `orquesta.js` | `Orquesta` | Eco por sitio, capas de tensión, silencios y lejanías, sobre `Sfx` y `Assets` |
| `campaign/mecanismos.js` | `ARTES`, `Artes` | Montacargas, grúas, vagonetas, puentes y alarmas. Una línea en `ARTES` pone uno en una sala |
| `campaign/rutina.js` | `Rutina` | Vueltas de los vecinos y huida a cubierto |
| `campaign/encuadre.js` | `Encuadre`, `Retrato` | Cámara según lo que pasa y caras del diálogo |
| `campaign/velada.js` | `Velada` | Preparativos de la fogata (`Camp.S.prep`), hasta el siguiente descanso |
| `data/sucesos.js` | `SUCESOS` | Rastros permanentes de lo que hiciste. Una entrada: sala, sitio, condición y texto |
| `gfx/porte.js` | `Porte` | Inercia del cuerpo, armas a la espalda y postura |
| `gfx/huellas.js` | `Huellas`, `Secretos` | Pisadas, que también siguen los enemigos, y señales de las paredes flojas |

Lo que rompes se guarda en `Camp.S.rotos`. En los pueblos se repone al descansar.

## Assets grabados
`herramientas/exportar-assets.js` abre el juego con los assets apagados, recorre poses, objetos y sonidos y los graba. `Sprites.get`, `Scenery.item`, `Things.put2`, `Decor.back`, `Sfx.play`, `Sfx.foe` y `Sfx.talk` piden primero el archivo y solo si no está lo generan.
**Si cambias el dibujo o el sonido en el código, vuelve a exportar**: `tests/assets.test.js` compara la huella del código con la de la última exportación y falla si se ha quedado vieja.

## Nombre
El juego se llama Deadwood Gospel. «Seis Tumbas» es solo el pueblo donde empieza, y `seis-tumbas-*` se conserva como clave de guardado para no perder las partidas anteriores.

## Lo que se recoge
`js/data/expedientes.js` manda. Un `doc` tiene que pertenecer a un expediente (si no, el juego no arranca). Un `chest` solo lleva `vida`, `petaca` u `ojo`. Un `spot` de encargo lleva `when` y no aparece hasta que alguien lo pide.
