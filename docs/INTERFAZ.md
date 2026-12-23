# Interfaz

Las pantallas son HTML con texturas dibujadas por el juego; el indicador de la partida es pixel art en el lienzo. No hay dependencias nuevas ni imágenes nuevas: iconos, papel, madera, cuero, retratos y fotografías los genera el código al arrancar, a partir de los sprites que ya existían.

## Piezas

| Archivo | Qué hace |
|---|---|
| `css/base.css` | Colores, letras, botones, controles, fichas, sellos |
| `css/pantallas.css` | Disposición de cada pantalla |
| `css/hud.css` | Guía de recarga, avisos y rótulos de la partida |
| `js/ui/iconos.js` | `Icons`: iconos en rejilla, con tonos |
| `js/ui/materiales.js` | `Materials`: texturas, retratos, vistas de lugares, grabados |
| `js/ui/kit.js` | `Kit` (componentes) y `Nav` (foco con teclado y mando) |
| `js/ui/sonidos.js` | Sonidos propios de la interfaz, volúmenes por canal y rótulos de sonido |
| `js/ui/controles.js` | `ACTIONS`, `Keys`, `Pad`, `Aid` (ayuda al apuntar) |
| `js/ui/ajustes.js` | `Opts`: tabla de opciones, guardado y reasignación |
| `js/asistido.js` | `Asist`: filas de la pestaña Asistido y lo que cada una cambia en el juego |
| `js/ui/cuadernos.js` | `Books`: cuaderno, encargos, expedientes, alforja |
| `js/ui/mapa.js` | `Chart`: mapa en papel y tinta. Se arrastra, se acerca con la rueda y Sexto anota al margen |
| `js/ui/bandolera.js` | `Bando`: las armas colgadas de la bandolera, con sus cartuchos y su truco |
| `js/ui/fogata.js`, `cartel.js` | Descanso, cartel de la portada |
| `js/art/portadas.js` | `Covers`: fondos de la portada según la partida |
| `js/portada.js` | `Title` (vistas de la portada) y `Acts` (capítulos) |
| `js/campaign/menus.js` | `Menus`: abre, cierra, recuerda selección y filtro, y dibuja `v_<pestaña>` |
| `js/campaign/cronica.js` | `Chron`: qué sabe el jugador y qué no ha leído |
| `js/data/archivo.js` | Textos de fichas, apuntes y encargos |
| `js/art/hud.js` | Salud, dash, petacas, arma, estados, reloj del Ojo Muerto, retícula, señales del mundo |

## De dónde salen los datos

Nada se copia. Una ficha, un apunte o un encargo es una condición sobre `Camp.S.flags` (la misma sintaxis que salas y diálogos), así que descubrir algo jugando lo escribe en todas partes a la vez.

- `Chron.sync()` corre con cada guardado y anota en `S.log` cuándo se descubrió cada cosa. `S.read` guarda lo leído y `S.track` el encargo que se sigue. Son los únicos campos nuevos de la partida; una partida anterior los crea al cargarse, sin avisos en cadena.
- Estados de un expediente: Desconocido (no aparece, o aparece sin nombre si es una investigación), Descubierto, Investigado en parte y Completo. Lo que falta se ve tachado, con el número de líneas pero sin el texto.
- Las habilidades, mejoras, precios y armas se leen de sus tablas de siempre.
- El mapa usa `Rooms.exits` y `S.seen`. Las fotografías de lugares leen la propia sala.

## Convenciones

| Color | Significa |
|---|---|
| Rojo | Peligro, o lo que estás haciendo ahora |
| Bronce | Elegido, progreso |
| Oliva | Cumplido, a favor |
| Hueso | Lo que hay que leer |
| Morado | Almas y Ojo Muerto |
| Gris | No disponible |

| Letra | Uso |
|---|---|
| Rye | Títulos y botones |
| IM Fell English | Texto corrido |
| Special Elite | Expedientes |
| Kalam | Lo que escribe el protagonista |
| Playfair Display | Cabeceras de documento |
| Zilla Slab | Cifras y teclas |

- Un material por pantalla: cuaderno de cuero, carpeta, libreta de encargos con garabatos y fotos pegadas, bandolera, mapa de papel sobre madera, caja de hierro en las opciones. El pergamino solo aparece donde hay papel de verdad.
- El elemento llamativo es el cartel de la portada, que cambia con la vista y enseña la última partida. El resto se mantiene callado.
- El Ojo Muerto es un reloj de bolsillo parado a mediodía: tapa cerrada sin almas suficientes, esfera morada que se llena y aguja roja mientras se gasta.
- Nada de lo que se ve es un botón si no hace algo. Lo que no se puede pulsar dice por qué.
- Todo va en `rem`; `--ui` es el tamaño de los textos, `--px` un píxel del juego y `--hp` uno del indicador.

## Añadir cosas

- **Una opción**: una fila en `Opts.LIST` y una línea en `Opts.apply()`. El control, el guardado y «Opciones de fábrica» salen solos.
- **Una acción reasignable**: una fila en `ACTIONS`. El resto del juego sigue preguntando por el código original; en los textos se escribe `{KeyR}`.
- **Una ficha o un apunte**: una entrada en `FICHAS` o `APUNTES`. `tests/navegador/interfaz.js` comprueba que sus relaciones e imágenes existan.
- **Una pestaña**: un método `v_nombre` en `Menus`.
- **Un componente**: `Kit`, con sonido y foco incluidos.
- En `file://` un lienzo que contiene una imagen no se puede leer (`getImageData`): los efectos se hacen con mezclas.

## Configuración

`seis-tumbas-opciones` guarda opciones y teclas; `seis-tumbas-actos`, los actos alcanzados. Las claves anteriores no han cambiado.
Con «reducir movimiento» en el sistema, el juego arranca con las animaciones de menú y la sacudida apagadas.

## Decisiones y límites

- Ningún encargo puede fracasar para siempre: las reglas del juego no lo contemplan, así que no hay estado «Fallido».
- Un capítulo solo se ofrece cuando se ha llegado a él en alguna partida. Empieza en una ranura vacía con lo imprescindible de los actos anteriores y sin las decisiones opcionales.
- La sincronización vertical la pone el navegador. La opción de fotogramas solo puede limitarlos a la baja.
- «Cerrar el juego» depende del navegador: si no deja cerrar la pestaña, el juego lo dice.
- El mando se ha probado simulado, no con uno físico.
- **Táctil** (`js/ui/tactil.js`, `css/tactil.css`): los botones se colocan y se aciertan por distancia, no como elementos HTML, para que un dedo pueda resbalar de uno a otro. `PLACE` dice dónde va cada uno, en unidades desde la esquina. Pulsan las mismas acciones que el teclado (`Input`), así que una mecánica nueva funciona sin tocar nada aquí. `Keys.label` cambia los nombres de las teclas por los de los botones; los carteles que enseñan controles tienen texto propio en `Touch.SIGNS`.
- Los sonidos de la interfaz no se han exportado a `assets/`: se sintetizan siempre.
