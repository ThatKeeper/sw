# Arquitectura

Godot 4.7.2 estable, GDScript, renderizador **Compatibility** (OpenGL 3.3 / OpenGL ES 3.0).

## Decisiones, y por qué
| Decisión | Motivo |
|---|---|
| Compatibility en todas las plataformas | Es 2D con composición propia en sombreadores. Funciona en más teléfonos y ordenadores antiguos, y así solo hay una imagen que verificar |
| Un traductor de JavaScript a GDScript (`Migration_Tools/js2gd`) en vez de reescribir a mano | Son unas 41.000 líneas ya ajustadas. Traduciéndolas se conservan cada tiempo, ventana y constante, y se puede comparar la partida con la web fotograma a fotograma |
| Las capas que tocaban el navegador, a mano | Dibujo, luces, sonido, interfaz, entrada y guardado usan lo propio de Godot |
| Física propia, no `CharacterBody2D` | El movimiento es la parte más ajustada del juego. Otro motor de colisiones cambiaría la inercia, los bordes y las mañas |
| La simulación va a 120 pasos por segundo, aparte de los fotogramas | Es como funciona la web. El juego se comporta igual a 30, 60 o 144 Hz |
| Las salas son datos, no escenas | Se escriben en un lenguaje de una línea por pieza (`data/salas`). 163 escenas a mano perderían las conexiones deducidas entre vecinas |
| Una escena raíz y sistemas en clases con nombre, sin autoloads | El estado común vive en variables estáticas de clase (`Juego`, `Campana`, `Mundo`), como en el original. `Principal` es el único nodo que marca el orden |

## Carpetas de `Godot_Project`
| Carpeta | Qué hay |
|---|---|
| `scenes/principal.tscn` | La escena que se ejecuta. Su guion es `scripts/core/principal.gd` |
| `scripts/core` | Bucle, entrada, idioma, pantalla, asistido, y `js.gd`, con las reglas de JavaScript de las que dependen algunos cálculos |
| `scripts/player`, `movement`, `weapons`, `combat` | Forastero, mañas, recarga manual de cada arma, golpes y contraataques |
| `scripts/enemies`, `ai` | Enemigos, 14 jefes (`enemies/jefes`), sentidos, memoria y hábitos |
| `scripts/world` | Salas, cielo, encuadre, pueblo, rutinas, mecanismos, prólogo |
| `scripts/graphics`, `shaders` | Composición, luces, clima, partículas, materiales, destrozos y perfiles |
| `scripts/art` | El dibujo por código: figuras, armas, decorado, portadas |
| `scripts/audio` | Orquesta por capas, efectos y voces |
| `scripts/ui` y `ui/dom` | Pantallas. `ui/dom` coloca los paneles con las reglas de `data/interfaz/estilos.json`; por eso las pantallas se reorganizan según el tamaño |
| `scripts/save` | Guardado, copias y nube opcional |
| `scripts/systems` | Campaña, crónica, cinemáticas, diálogo, menús, cantina, revancha, muescas |
| `data` | Historia, misiones, salas, ajustes y estilos |
| `localization` | Textos ES/EN de Godot |
| `tests` | Pruebas. No se exportan |

## Un fotograma
`Principal._process` → entrada → pasos fijos de `Juego.step(1/120)` → `Pintor.frame` (sala, figuras, luces, clima en un lienzo a resolución de juego) → sombreador de composición → interfaz a resolución de pantalla.

## Qué se edita y dónde
**El código traducido no se corrige en `Godot_Project`**: la siguiente traducción lo pisaría. Hay dos caminos.

1. **Seguir con la web como origen.** Se cambia en `js/` o `css/` y se vuelve a traducir. Los arreglos solo de Godot van en `Migration_Tools/js2gd/config.js` (parches) o en `encima/<Clase>.gd` (clases escritas a mano).
2. **Dejar Godot como único origen.** Se edita `Godot_Project` directamente y no se vuelve a usar el traductor. No hay que cambiar nada más.

```bash
node Migration_Tools/js2gd/traduce.js
```
```bash
node Migration_Tools/css2json.js
```

## Idiomas
El texto en español es la clave. `scripts/core/idioma.gd` busca la frase exacta, luego plantillas con huecos («%s de 6 balas») y luego trozos separados. Se añade o corrige en `Migration_Tools/idiomas/en.tsv` y se genera con `node Migration_Tools/textos_csv.js`.

## Guardado
`user://datos/`: un archivo por dato, con formato y suma de comprobación. Se escribe aparte y se cambia de golpe. Cada partida conserva cinco copias; si la última está rota se recupera la más reciente que sirva y el juego lo avisa. `Almacen.migra` convierte formatos anteriores.
