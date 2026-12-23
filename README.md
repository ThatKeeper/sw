<img src="assets/icono/icono-192.png" width="96" alt="">

# Deadwood Gospel

Metroidvania de acción, western gótico y pixel art. JavaScript y canvas, sin dependencias ni compilación.

Seis hombres hicieron un pacto: «O salíamos todos, o no salía ninguno». A cinco los enterraron juntos. A ti, aparte. Seis años después sales de la sexta tumba y todo el valle cree que los vendiste.

## Jugar

Abre `index.html` en Chrome, Edge o Firefox, con doble clic. No hace falta servidor. Se juega con teclado y ratón, con mando o en el móvil.
En la portada: nueva partida o continuar, tres ranuras, capítulos ya alcanzados, el **Modo Oleadas** (la demo original), opciones, créditos y salir.

| Tecla | Acción |
|---|---|
| A D, Espacio, S | Moverse, saltar, bajar de una plataforma |
| Shift | Dash en 8 direcciones |
| Clic izquierdo | Disparar |
| R, E, clic derecho | Abrir o cerrar el arma, expulsar o accionar la palanca, cargar una bala |
| Clic derecho, arma cerrada | El truco de cada arma, cuando lo encuentras: rebote, tres ráfagas, abanico, barreno |
| F | Culatazo: devuelve balas y ejecuta a los rendidos |
| V | Ojo Muerto: marca con el ratón y vuelve a pulsar para disparar |
| G, C | Petaca (te frena mientras bebes; se rellena al descansar o comprando), lazo |
| Q | Mantener: menú radial de armas, con el mundo casi parado. Toque corto: arma anterior |
| 1 a 4, rueda | Revólver, escopeta, carabina, fusil |
| E | Hablar, abrir, leer, descansar |
| M, J, K, N, I, Esc | Mapa de papel, cuaderno, libreta de encargos, expedientes, bandolera y alforja, pausa |

### En el móvil

Hace falta servir la carpeta por **https** (cualquier alojamiento de archivos estáticos vale) y abrirla en el teléfono, tumbado. Desde ahí se instala: en Android, menú del navegador, «Instalar»; en iPhone, Compartir, «Añadir a pantalla de inicio». Instalado, ocupa toda la pantalla y funciona sin conexión (unos 33 MB).

- El pulgar izquierdo anda: la palanca nace donde lo apoyas.
- **Disparo** tira al más cercano, a la pared en la que te apoyas o hacia abajo si caes empujando abajo. Si arrastras desde el botón, apuntas tú. También se puede tocar el blanco.
- De **Salto** a **Dash** y al revés se resbala sin levantar el dedo.
- **Recarga** hace siempre el paso que toca, con su franja dorada. **Arma**: un toque, la anterior; mantener, la rueda.
- En Opciones, Táctil: tamaño, opacidad, zurdos y vibración. El modo de pruebas se abre tocando seis veces el título.

## Modo asistido
En Opciones, Asistido. Viene apagado; se enciende y se retoca cuando quieras, también desde la pausa. No cambia la historia ni los finales.

- **El ritmo**: velocidad del juego (100 a 50 %) y de los enemigos (100 a 55 %), un dash más o sin límite, parar el tiempo para apuntar el dash, saltos sin límite.
- **Los golpes**: daño que recibes (100 a 20 %), daño de las trampas, salud de los enemigos (100 a 25 %), levantarse al caer (una, tres o todas las veces) e invencible.
- **Las armas**: bala fina con más margen o siempre, devolver balas con más margen, el arma busca al enemigo.
- **El viaje**: petaca sin fondo y mapa completo.

## Mañas del cuerpo

El dash y las armas se combinan. No hay que desbloquear nada, salvo tener el arma; la alforja apunta las que ya has hecho.

| Maña | Cómo |
|---|---|
| Inercia | Salta antes de que acabe el dash: conservas la carrera, y otro dash la aumenta |
| Rasante | Dash en diagonal contra el suelo y salto: el *wavedash* |
| Coz | Dispara a la pared que tienes al lado, en el aire: te lanza al lado contrario |
| Plomada | Cayendo, escopeta hacia abajo: bajas a plomo y revientas el suelo |
| Las demás | Derrape, rebote, estampida, pisotón, embestida, pogo, honda, contramarcha, palanca, acopio y barreno: están en la alforja |

Todas las teclas y botones del mando se cambian en Opciones, Controles.

La partida se guarda sola al cambiar de sala y al descansar, en el almacenamiento del navegador. En Opciones hay vídeo, sonido, táctil, controles, juego, modo asistido y accesibilidad; se guardan al momento.

## Assets

Sprites, fondos, música, sonidos, voces y tipografías están en [`assets/`](assets/LEEME.md) y se pueden sustituir.

## Modo de pruebas

Teclea seis seises (`666666`) en la portada. Desde entonces, **F2** abre el panel en cualquier momento: trampas, viajar a cualquier sala o jefe, dar objetos, poner enemigos, banderas y encargos, escuchar todos los sonidos, cajas de colisión y oleadas. Trabaja en su propia ranura: no toca tus partidas.

## Probar

Las de lógica solo necesitan Node:

```bash
for t in revolver globales alcance assets offline; do node tests/$t.test.js; done
```

Las de navegador necesitan Playwright con Chromium:

```bash
node tests/navegador/sistemas.js
```
```bash
node tests/navegador/interfaz.js
```
```bash
node tests/navegador/novedades.js
```
```bash
node tests/navegador/confines.js
```
```bash
node tests/navegador/recorrido.js 0
```
```bash
node tests/navegador/prologo.js
```
```bash
node tests/navegador/jefes.js
```
```bash
node tests/navegador/trucos.js
```
```bash
node tests/navegador/movimiento.js
```
```bash
node tests/navegador/movil.js
```
```bash
node tests/navegador/asistido.js
```
```bash
node tests/navegador/instalado.js
```
```bash
node tests/navegador/bot.js boss cuervo
```

## Documentos

[Auditoría](docs/AUDITORIA.md) · [Arquitectura](docs/ARQUITECTURA.md) · [Interfaz](docs/INTERFAZ.md) · [Contenido](docs/CONTENIDO.md) · [Lore](docs/LORE.md) · [Estado y problemas conocidos](docs/ESTADO.md) · [Versiones](versiones/HISTORIAL.md)
