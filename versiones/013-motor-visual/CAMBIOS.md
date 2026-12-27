# Versión 013: Motor visual: luz, sombras, materiales, posproceso, destrucción y ambiente

- Fecha: 2026-12-27 14:52
- Anterior: 012-un-dash

- Nueve módulos en js/gfx/ que componen con WebGL 2 lo que ya dibujaba el juego
- Cuatro perfiles y un control por efecto en Opciones, Gráficos
- Impactos por material, tirón por arma, estelas y cacharros que se rompen
- Vuelta al dibujo de siempre si el equipo no puede

## Archivos nuevos

- `js/gfx/ambiente.js`
- `js/gfx/combate.js`
- `js/gfx/compositor.js`
- `js/gfx/destrozos.js`
- `js/gfx/luces.js`
- `js/gfx/materia.js`
- `js/gfx/particulas.js`
- `js/gfx/perfiles.js`
- `js/gfx/sombreadores.js`
- `assets/dibujos.js`
- `tests/navegador/graficos.js`

## Archivos modificados

- `index.html`
- `sw.js`
- `css/pantallas.css`
- `js/art/actors.js`
- `js/art/comic.js`
- `js/art/light.js`
- `js/assets.js`
- `js/campaign/camp.js`
- `js/game.js`
- `js/render.js`
- `js/ui/ajustes.js`
- `js/world.js`
- `assets/LEEME.md`
- `tests/assets.test.js`
- `tests/navegador/comun.js`
- `herramientas/empaquetar-assets.js`
- `herramientas/exportar-assets.js`
