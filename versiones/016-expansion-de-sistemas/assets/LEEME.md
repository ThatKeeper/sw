# Assets

Todo lo que el juego toca y pinta desde archivo está aquí. Para cambiar algo, sustituye el archivo con el mismo nombre.

| Carpeta | Qué hay | Al sustituir |
|---|---|---|
| `sprites/personajes`, `sprites/enemigos`, `sprites/jefes` | Una hoja PNG por personaje o enemigo, con todos sus cuadros | Respeta la posición de cada cuadro: están en `indice.js` |
| `sprites/objetos` | Cofres, papeles, puertas, carteles, armas del menú | Igual |
| `fondos/<ambiente>-0, 1, 2.png` | Las tres capas de profundidad de cada ambiente, de la más lejana a la más cercana | Basta con cambiar el PNG |
| `musica/<tema>-calma.mp3`, `-combate.mp3` | Un bucle por lugar y estado | Cambia el MP3 y, si dura otra cosa, su `bucle` (segundos) en `indice/musica.json` e `indice.js` |
| `sonidos/efectos`, `sonidos/enemigos`, `sonidos/voces` | Efectos, cinco gritos por enemigo en dos tomas, y las cinco vocales de cada personaje (una cada 0,25 s) | Ejecuta después `node herramientas/empaquetar-assets.js` |
| `icono` | El icono del juego en varios tamaños y el original | Cambia los PNG |
| `fuentes` | Las tipografías y sus licencias | Se declaran en `fuentes.css` |

`sonidos/paquete.js`, `indice.js`, `indice/`, `generado.json` y `firma.txt` los escriben las herramientas. El paquete existe porque, al abrir el juego con doble clic, el navegador no deja leer sonidos sueltos.

Si cambias un sprite o un fondo y juegas con doble clic, ejecuta también `node herramientas/empaquetar-assets.js`: rehace `dibujos.js`, la copia que se usa en ese caso.

`node herramientas/exportar-assets.js` vuelve a grabar todo desde el código **sin pisar lo que hayas cambiado a mano** (`--todo` sí lo pisa). También admite partes: `sprites`, `fondos`, `musica`, `sonidos`.

Si un archivo falta, el juego lo genera al vuelo. Se siguen dibujando siempre por código: el terreno de las salas y su mobiliario, los brazos y el arma en la mano, los efectos (disparos, humo, luz) y el panel del arma.
