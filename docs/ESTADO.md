# Estado del contenido

«Probado» significa que lo ha comprobado una prueba automática o una captura revisada. **Ninguna persona ha jugado todavía la campaña de principio a fin.**

| Implementado y probado | Implementado parcialmente | Diseñado, no implementado | Planeado para futuras expansiones |
|---|---|---|---|
| Tres regiones conectadas: 53 salas, 217 objetos y el final, alcanzables y con camino de vuelta | Duración: la historia, las misiones y la exploración están completas, pero es probable que no lleguen a 5 h (ver abajo) | Jinete Rosaura como aliada o enemiga: solo aparece y habla | Línea Muerta: Andén Cero y su compuerta cerrada, señalada en el mapa |
| Cuatro armas con recarga manual propia; ocho mejoras | Dificultad: ajustada con un bot, no con jugadores | Los otros tres ahorcados: Jonás, Caín y Madre Coyote | Territorio Rojo: La Linde Roja y su compuerta cerrada, señalada en el mapa |
| Ojo Muerto, ejecuciones, devolución de balas, 21 habilidades | Ritmo de compra de almas y plata: calculado, no jugado | | Mando y pantalla táctil |
| 15 enemigos, élites con nombre y tres jefes con fases | Sonido y música: suenan sin errores, pero nadie ha juzgado la mezcla de oído | | |
| Misión principal y 12 secundarias, tres asentamientos, dos finales | | | |
| Mapa, diario, equipo, papeles, tiendas, mejoras, viaje, pausa | | | |
| Guardado, tres ranuras, partidas dañadas, muerte y regreso | | | |
| Modo Oleadas original | | | |

## Qué comprueba cada prueba
| Prueba | Alcance |
|---|---|
| `alcance` | Simula los saltos con la física real y recorre la progresión en orden. No incluye enemigos |
| `navegador/recorrido` | Completa la campaña por sus reglas con dos políticas de respuesta (100 % y final Amanecer; 95 % y final Vigilia). Salta entre salas y no recibe daño: **no equivale a jugarla** |
| `navegador/bot` | Entradas al azar en las 53 salas, sin errores ni entidades fuera de la sala, y combate contra los tres jefes con los controles reales |
| `navegador/sistemas` | Guardado, partidas dañadas, muerte, oleadas, mecha, plataformas espectrales, recarga de las cuatro armas |

Mediciones en el contenedor de pruebas, a 1280×720 y sin tarjeta gráfica: unos 6-7 ms de dibujo por fotograma y 0,2 ms de simulación; entrar en una sala nueva cuesta entre 150 y 240 ms.

## Duración: estimación
El objetivo eran unas 5 horas. Con 53 salas, 134 enemigos fijos, 9 emboscadas, 3 jefes y unas 6.700 palabras de texto, mi estimación es de **2,5 a 3,5 horas** para una primera partida que lo explore casi todo, y entre 1,5 y 2 para la historia sola. No está medida con jugadores. Llegar a 5 horas sin relleno pide más contenido: lo natural son unas 15-20 salas y tres o cuatro misiones largas más.

## Problemas conocidos
1. **Dificultad de los jefes sin validar.** Un bot con puntería casi perfecta y solo el revólver tarda unos 20 s con Cuervo y 60 s con los otros dos, y nunca muere. Una persona tardará más, pero puede hacer falta subirlos o bajarlos.
2. Al entrar en una sala nueva puede notarse un tirón, disimulado por el fundido.
3. El guardado vive en el navegador: borrar sus datos borra las partidas. No hay exportación.
4. Solo se ha probado en Chromium. Firefox y Safari están sin comprobar.
5. Las letras de los menús son pequeñas en pantallas de 1920×1080 o más.
6. Solo teclado y ratón.
