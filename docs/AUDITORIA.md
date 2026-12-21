# Auditoría del proyecto de partida (versión 002)

## Estado
Una demo técnica muy cuidada: una sola arena (Seis Tumbas), un personaje, un revólver con recarga manual, tres enemigos (saqueador, ahorcado, coloso), oleadas, muñecos de práctica, cuatro habilidades y efectos de cómic. Sin mapa, historia, PNJ, guardado de partida ni jefes.

**El Deadeye no existía.** El encargo lo daba por hecho, pero en el código no había nada parecido. Se ha creado desde cero con el nombre «Ojo Muerto».

## Arquitectura encontrada
Scripts clásicos con ámbito global, cargados en orden desde `index.html` (por eso abre con doble clic). Paso fijo de 1/120 s, separado del dibujo. Arte generado por código y horneado en sprites; música y efectos sintetizados. Pruebas de Node para el revólver.

## Reutilizado sin sustituir
Física y colisiones, control del jugador, revólver, culatazo y devolución de balas, efectos de cómic, luz, paleta, HUD del tambor, consola de pruebas, arena original (es la primera sala de la campaña) y modo Oleadas.

## Problemas que había que resolver
- El mundo era una única rejilla fija, sin salas ni persistencia.
- El jugador estaba atado a una sola arma.
- Los enemigos solo conocían un tipo de terreno y no tenían telegráficos variados.
- El fondo se dibujaba para una sola arena.

## Trabajo necesario
Salas por datos, estado persistente, cuatro armas con una interfaz común, Ojo Muerto, bestiario, jefes, diálogos, misiones, mapa, tiendas, mejoras, arte por bioma, temas musicales y pruebas de progresión.

## Riesgos y respuesta
| Riesgo | Respuesta |
|---|---|
| Dejar al jugador atrapado | `tests/alcance.test.js` simula saltos con la física real y exige camino de vuelta |
| Romper el modo original | La arena no se ha rehecho y las oleadas tienen prueba propia |
| Choque de nombres globales | `tests/globales.test.js` |
| Memoria, por hornear 53 salas | Se conservan cuatro salas horneadas como máximo |
| Partidas dañadas | `Camp.check` sanea todo lo que se lee |
