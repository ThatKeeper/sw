# Versión 002: Rediseño visual: western gótico en pixel art con efectos de cómic

- Fecha: 2026-12-21 11:27
- Anterior: 001-demo-tecnica

- Arte a doble densidad con escalado limpio; el encuadre no cambia
- Personajes, escenario, luces, efectos y HUD nuevos, cada uno en su módulo de js/art/
- Dos registros visuales: exploración sepia y combate rojo
- Tipografías incluidas en assets/fonts: ya no depende de internet
- Mecánicas intactas: simulación idéntica a la 001 con la misma semilla
- Nueva prueba tests/globales.test.js

## Archivos nuevos

- `js/art/actors.js`
- `js/art/characters.js`
- `js/art/comic.js`
- `js/art/hud.js`
- `js/art/light.js`
- `js/art/palette.js`
- `js/art/pixel.js`
- `js/art/scenery.js`
- `js/art/view.js`
- `assets/fonts/LICENCIA.txt`
- `assets/fonts/im-fell-english.woff2`
- `assets/fonts/rye.woff2`
- `tests/globales.test.js`

## Archivos modificados

- `index.html`
- `js/enemies.js`
- `js/game.js`
- `js/player.js`
- `js/render.js`
- `js/ui.js`
- `js/world.js`
