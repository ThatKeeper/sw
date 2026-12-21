# Seis tumbas

Metroidvania de acción, western gótico y pixel art. JavaScript y canvas, sin dependencias ni compilación.

## Jugar

Abre `index.html` en Chrome, Edge o Firefox, con doble clic. No hace falta servidor. Se juega con teclado y ratón.
En la portada hay tres ranuras de campaña y el **Modo Oleadas**, que es la demo original.

| Tecla | Acción |
|---|---|
| A D, Espacio, S | Moverse, saltar, bajar de una plataforma |
| Shift | Dash en 8 direcciones |
| Clic izquierdo | Disparar |
| R, E, clic derecho (o Q) | Abrir o cerrar el arma, expulsar o accionar la palanca, cargar una bala |
| F | Culatazo: devuelve balas y ejecuta a los rendidos |
| V | Ojo Muerto: marca con el ratón y vuelve a pulsar para disparar |
| G, C | Petaca, lazo |
| 1 a 4, rueda | Cambiar de arma |
| E | Hablar, abrir, leer, descansar |
| M, J, I, Esc | Mapa, diario, equipo, pausa |

La partida se guarda sola al cambiar de sala y al descansar, en el almacenamiento del navegador. En la pausa hay volumen, sacudida y «Menos daño recibido».

## Probar

Las de lógica solo necesitan Node:

```bash
for t in revolver globales alcance; do node tests/$t.test.js; done
```

Las de navegador necesitan Playwright con Chromium:

```bash
node tests/navegador/sistemas.js
```
```bash
node tests/navegador/confines.js
```
```bash
node tests/navegador/recorrido.js 0
```
```bash
node tests/navegador/bot.js boss cuervo
```

## Documentos

[Auditoría](docs/AUDITORIA.md) · [Arquitectura](docs/ARQUITECTURA.md) · [Contenido](docs/CONTENIDO.md) · [Lore](docs/LORE.md) · [Estado y problemas conocidos](docs/ESTADO.md) · [Versiones](versiones/HISTORIAL.md)
