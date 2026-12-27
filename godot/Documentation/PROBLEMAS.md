# Si algo va mal

| Pasa esto | Prueba esto |
|---|---|
| Windows: «no se encuentra el paquete de datos» | El `.pck` tiene que estar junto al `.exe` con el mismo nombre |
| Pantalla negra o cierre al abrir | Actualiza el controlador de la tarjeta gráfica. Hace falta OpenGL 3.3. Sin él: `DeadwoodGospel.exe --rendering-driver opengl3_angle` |
| Va a tirones | Opciones > Gráficos > perfil Bajo o Medio, y deja activado el ajuste automático. En portátiles, elige la tarjeta dedicada |
| No reconoce el mando | Conéctalo con el juego abierto y pulsa un botón. Con Steam, prueba a desactivar Steam Input |
| El personaje anda solo | Opciones > Controles > Zona muerta del mando |
| La partida no aparece | Cargar partida > Copias. Hay cinco por ranura |
| «No se ha podido guardar» | Disco lleno o carpeta sin permiso de escritura. El juego lo sigue intentando |
| Android no deja instalar | Permite apps desconocidas para el gestor de archivos. Si ya estaba instalada con otra firma, desinstálala antes: eso borra sus partidas |
| Sale en otro idioma | Opciones > Juego > Idioma |
| Godot: «Identifier not declared» al abrir el proyecto | Falta la importación: `godot --headless --path Godot_Project --import` |
| Godot: el AAB no sale | Proyecto > Instalar plantilla de compilación de Android, y mira que el JDK sea 17 o posterior |

El registro del juego está en la carpeta de las partidas, en `logs/godot.log`.
