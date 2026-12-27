# Informe de la migración

De la web (JavaScript, Canvas 2D y WebGL 2) a Godot 4.7.2 con GDScript. La versión web sigue intacta y publicada.

## Inventario: qué había y qué hay
| Contenido | Web | Godot |
|---|---|---|
| Salas, con su geometría original | 163 | 163 |
| Objetos de sala | 343 | 343 |
| Jefes, en versión normal y brava | 14 | 14 |
| Cinemáticas | 14 | 14 |
| Portadas según el avance | 11 | 11 |
| Misión principal, prólogo y encargos | 29 | 29 |
| Expedientes, papeles y relicarios | 8, 40 y 42 | 8, 40 y 42 |
| Mañas de movimiento y armas | 22 | 22 |
| Ayudas del modo asistido | 15 | 15 |
| Votos de «Otra vida» | 12 | 12 |
| Salas de maña | 8 | 8 |
| Juegos de cantina | 11 | 11 |
| Muescas, guiños y señales del cielo | 50, 18 y 12 | 50, 18 y 12 |
| Temas musicales, efectos y voces de enemigo | 55, 101 y 36 | 55, 101 y 36 |

## Qué se ha migrado, y cómo
| Sistema | Cómo |
|---|---|
| Movimiento, armas, recarga manual, combate, enemigos, IA, jefes, misiones, diálogo, cantina, muescas | Traducido del original regla a regla. Se comprueba jugando la misma partida en las dos versiones, con el mismo azar, y comparando la posición y la vida de todos en cada paso |
| Dibujo por código de figuras, armas y decorado | Traducido sobre un lienzo propio que usa el dibujo de Godot |
| Composición: luces con sombra, rebote, niebla, rayos de sol, reflejos, materiales, agua, posproceso | 17 sombreadores GLSL reescritos en el lenguaje de Godot |
| Clima, partículas, estelas, huellas, destrozos, viento, anomalías de Estación Siete | Traducidos. Mismos límites y mismas reservas |
| Interfaz | Motor propio que lee las reglas de la web y coloca paneles, pestañas y tablas en cualquier tamaño |
| Música y efectos | Los que la web sintetizaba al vuelo se han grabado a 672 archivos MP3. La mezcla, las capas y el eco usan los buses de Godot |
| Guardado | Rehecho sobre `user://`, con suma de comprobación y cinco copias |

## Qué se ha adaptado, y por qué
| Antes | Ahora | Motivo |
|---|---|---|
| Cuenta en línea con Postgres | Punto de enganche apagado (`scripts/save/nube.gd`) | Pedía un servidor propio y la nube debía ser opcional |
| Sonido sintetizado en el momento | Grabado | Godot no tiene Web Audio. Las 36 voces y los 101 efectos conservan sus variantes |
| Instalar como aplicación web, compartir, atrás del navegador | Equivalentes del sistema | No existen fuera del navegador |
| Animaciones de pantalla en CSS | Mismas curvas, calculadas en Godot | |

## Qué se ha añadido
Inglés completo; opciones de ventana, monitor, sincronización y tipo de pantalla completa; dibujos de botones según el mando; tres disposiciones táctiles que se colocan a mano; copias de seguridad visibles en «Cargar partida»; guardar desde la pausa; pausa automática al pasar a segundo plano; márgenes para muescas de pantalla.

## Problemas encontrados
| Problema | Solución |
|---|---|
| JavaScript y GDScript no tratan igual `NaN`, el cero, el orden de los objetos ni los índices fuera de rango | `scripts/core/js.gd` reúne esas reglas y el traductor las usa donde hacen falta |
| Godot 4.7.2 corrompe su memoria al cerrarse con tantos guiones enlazados entre sí | El juego termina su proceso de golpe. No se pierde nada: cada guardado ya está cerrado en disco |
| El dibujo de interfaz y figuras costaba el doble de lo que debía | Tiras agrupadas y bloques que solo se rehacen si cambian: de 12 a 7 ms en la sala más cargada, en el procesador de las pruebas |
| Los botones propios de Godot (Guardar, Copias, Colocar) no respondían | Corregido. Las pruebas pulsan ahora los botones de verdad |
| Los fallos al guardar pasaban en silencio | Se avisa en pantalla y se reintenta |
| En tabletas 4:3 se pisaban el menú con el cartel y el descanso con sus botones | Recolocados |
| Android quedaba en negro mientras se preparaban las tablas | El dibujo de arranque aguanta hasta que hay algo que enseñar |
| **Fallo que ya estaba en la web**: abrir el mapa dentro de una sala de maña da error (`js/ui/mapa.js`, línea 16) | Arreglado en Godot. En la web sigue, porque no se ha tocado |

## Pruebas y resultados
| Prueba | Qué hace | Resultado |
|---|---|---|
| `partidas` | 73 partidas jugadas a la vez en la web y en Godot, con el mismo azar: 40 salas, 14 jefes, 18 salas con todo el equipo y las oleadas. Se compara posición, velocidad, vida y munición de todos | 73 de 73 idénticas |
| `recorre` | Entra en cada sala con tres estados de campaña (nueva, a medias y completa) y compara lo que aparece y cada diálogo con la web | 489 de 489 idénticas |
| `paseo` | Recorre 87 pantallas de menú y compara sus textos con la web | 86 de 87. La otra es el mapa en una sala de maña, que en la web falla |
| `campana` | La campaña entera por sus reglas, hasta cada final | 100 % completada, 6 pases y 3.053 bajas: las mismas cifras que la web |
| `prologo` | Prólogo, captura, despertar, 14 cinemáticas, dos finales, 11 portadas | Bien |
| `revolver` | Las mismas pruebas de recarga que la web | Bien |
| `guarda` | Guardar, copias, archivos rotos, recuperación, formatos antiguos | Bien |
| `toca`, `pulsa` | Táctil con varios dedos, segundo plano, teclado, mando y botones | Bien |
| `idiomas` | Busca frases sin traducir en salas, menús y diálogos | Solo quedan nombres propios |
| `compila` | Los 242 guiones | Sin errores |
| Android 11, emulado | Arranque, portada, partida nueva, andar, disparar, guardar, segundo plano y volver | Bien. 19 sombreadores sin errores en OpenGL ES 3.1 |

Se lanzan así, desde `Godot_Project`:
```bash
godot --headless --audio-driver Dummy -s tests/campana.gd -- 0
```

## Qué no se ha podido verificar
| Qué | Por qué | Qué hace falta |
|---|---|---|
| El ejecutable y el instalador de Windows | Aquí no hay Windows | Abrirlos en un equipo con Windows 10 u 11 |
| IPA y proyecto de iOS | Solo se compila en un Mac | Un Mac, Xcode y tu Team ID |
| Android en un teléfono | Solo se ha usado un emulador sin aceleración, en Intel y a menos de un fotograma por segundo | Instalar el APK. Mirar fluidez, temperatura y muescas |
| macOS | No hay Mac | Abrirlo en uno |
| Fluidez con tarjeta gráfica | Aquí se dibuja por software | Probarlo en un equipo normal, y ajustar los perfiles si hace falta |
| Mandos reales | Solo simulados | Uno de cada marca |
| Mezcla de sonido | Comprobada por valores, no de oído | Alguien que escuche |
| La campaña jugada por una persona de principio a fin | Las pruebas saltan de sala en sala y no reciben daño | Jugarla |

## Pendiente
- Crear tu clave de Android y firmar el AAB; decidir el identificador definitivo antes de publicar.
- Poner el Team ID y compilar en el Mac.
- Certificados de firma para Windows y macOS, si se quiere evitar los avisos.
- Conectar un servicio de nube, si interesa. El juego no lo necesita.
- La traducción al inglés no la ha revisado una persona nativa.

## Limitación conocida
El emulador de Android en modo `swiftshader` antiguo no enlaza ningún sombreador propio de Godot, ni el más simple, y la pantalla queda negra. Con `-gpu swangle_indirect` o con la GPU del equipo funciona.
