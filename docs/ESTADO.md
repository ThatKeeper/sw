# Estado del contenido

«Probado» significa que lo ha comprobado una prueba automática o una captura revisada. **Ninguna persona ha jugado todavía la campaña de principio a fin.**

| Implementado y probado | Implementado parcialmente | Diseñado, no implementado | Planeado para futuras expansiones |
|---|---|---|---|
| Tres regiones conectadas: 96 salas, 215 objetos (puertas y palancas incluidas) y el final, alcanzables y con camino de vuelta | Duración: hay contenido para unas 4 h y media según el cálculo de abajo, sin medir con jugadores | Jinete Rosaura como aliada o enemiga: solo aparece y habla | Línea Muerta: Andén Cero y su compuerta cerrada, señalada en el mapa |
| Cuatro armas con recarga manual propia, doce mejoras y el Temple | Dificultad: ajustada con un bot, no con jugadores | Los otros tres ahorcados: Jonás, Caín y Madre Coyote | Territorio Rojo: La Linde Roja y su compuerta cerrada, señalada en el mapa |
| Ojo Muerto, ejecuciones, devolución de balas, 28 habilidades | Ritmo de compra de almas y plata: calculado, no jugado | | Mando y pantalla táctil |
| 18 enemigos, élites con nombre y cuatro jefes con fases, uno de ellos opcional | Sonido, música y voces: suenan sin errores y con volúmenes medidos, pero nadie ha juzgado la mezcla de oído | | |
| Misión principal y 20 secundarias, cinco asentamientos, dos finales | | | |
| Portada, opciones, menú radial, mapa, diario, equipo, expedientes, tiendas, mejoras, viaje, pausa | | | |
| Guardado, tres ranuras, partidas dañadas o de versiones anteriores, muerte y regreso | | | |
| Modo Oleadas original | | | |

## Qué comprueba cada prueba
| Prueba | Alcance |
|---|---|
| `alcance` | Simula los saltos con la física real y recorre la progresión en orden. No incluye enemigos |
| `navegador/recorrido` | Completa la campaña por sus reglas con dos políticas de respuesta (100 % y final Amanecer; 95 % y final Vigilia). Salta entre salas y no recibe daño: **no equivale a jugarla** |
| `navegador/bot` | Entradas al azar en las 96 salas, sin errores ni entidades fuera de la sala; combate contra los cuatro jefes y ocho de las 17 emboscadas con los controles reales |
| `navegador/confines` | Partidas anteriores, compuertas de tres palancas, cerraduras, enemigos nuevos, embargo de armas, Temple |
| `navegador/novedades` | Portada, opciones, assets, expedientes, encargos, partidas de la 004, menú radial, animaciones del revólver, voces y los 715 botones del modo de pruebas |
| `assets` | Que existan todos los archivos y estén al día con el código |
| `navegador/sistemas` | Guardado, partidas dañadas, muerte, oleadas, mecha, plataformas espectrales, recarga de las cuatro armas |

## Duración: estimación
Hay 96 salas, 241 enemigos fijos, 17 emboscadas con 118 más, 4 jefes y unas 10.500 palabras de texto.

| Parte | Minutos, explorándolo casi todo |
|---|---|
| Recorrer y explorar, con vueltas atrás | 80 a 100 |
| Combate normal, contando los que reaparecen | 60 a 75 |
| Jefes, con varios intentos | 30 a 45 |
| Diálogos y papeles | 45 a 65 |
| Menús, tiendas y mapa | 15 a 20 |
| **Total** | **unas 3 h 50 min a 5 h 5 min** |

La historia sola debería quedarse en unas 3 horas. Son cálculos, no mediciones: hace falta que alguien la juegue con el reloj del menú Equipo para confirmarlo.

## Problemas conocidos
1. **Dificultad de los jefes sin validar.** Un bot con puntería casi perfecta y solo el revólver tarda unos 20 s con Cuervo y cerca de un minuto con los otros tres, y nunca muere. Una persona tardará más, pero puede hacer falta subirlos o bajarlos.
2. Al entrar en una sala nueva puede notarse un tirón, disimulado por el fundido.
3. El guardado vive en el navegador: borrar sus datos borra las partidas. No hay exportación.
4. Solo se ha probado en Chromium. Firefox y Safari están sin comprobar.
5. Las letras de los menús son pequeñas en pantallas de 1920×1080 o más.
6. Solo teclado y ratón.
7. La economía sin cofres está calculada (la plata y las almas que daban ahora las dan los enemigos), no jugada.
8. Algunas plataformas que antes llevaban a un cofre ahora solo son camino o altura para combatir.
