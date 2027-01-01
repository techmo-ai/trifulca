# Reglas para personas e IAs

## Forma de trabajo
1. Antes de empezar, actualizar `main` y mirar los pull requests abiertos para no pisar el trabajo de otro.
2. Cada tarea va en su propia rama: `nombre/tarea`, por ejemplo `ana/moto`. Nunca se sube directo a `main`.
3. Cambios chicos: una tarea por pull request.
4. El pull request dice, en español simple: qué cambió, por qué, cómo probarlo y quién lo pidió.
5. Correr `godot --headless --fixed-fps 60 --path . -s tests/humo.gd`, `godot --headless --fixed-fps 60 --path . -s tests/mapas.gd`, `godot --headless --fixed-fps 60 --path . -s tests/campana.gd`, `godot --headless --fixed-fps 60 --path . -s tests/poderes.gd`, `godot --headless --fixed-fps 60 --path . -s tests/granja.gd`, `godot --headless --fixed-fps 60 --path . -s tests/cajas.gd`, `godot --headless --fixed-fps 60 --path . -s tests/colgadas.gd`, `godot --headless --path . -s tests/red.gd` y `godot --headless --path . -s tests/red_campana.gd`, `godot --headless --path . -s tests/red_poderes.gd`, `godot --headless --path . -s tests/red_granja.gd`, `godot --headless --fixed-fps 60 --path . -s tests/costado.gd`, `godot --headless --fixed-fps 60 --path . -s tests/risas.gd`, `godot --headless --fixed-fps 60 --path . -s tests/sorpresa.gd`, `godot --headless --fixed-fps 60 --path . -s tests/robot.gd`, `godot --headless --fixed-fps 75 --path . -s tests/suave.gd`, `godot --headless --path . -s tests/red_costado.gd` y `godot --headless --path . -s tests/red_robot.gd` antes de subir. Si falla, se arregla el juego, no se borra la prueba.
6. Otra persona lo prueba y lo aprueba antes de unirlo.
7. Al unirlo a `main`, GitHub prueba el juego y publica solo el ejecutable en Releases, "Última versión".
8. Con una rama abierta más de un día, traer `main` a la rama para no quedar desactualizado.

## Reglas del juego
- Prioridad: fluidez y combate dinámico. Piso de 30 FPS en la notebook Celeron, ideal 60.
- Presupuesto: hasta 60 órdenes de dibujo 3D en la vista general (`tests/dibujos.gd`). Hoy el mapa más pesado (Base militar) tiene 59 sin sombras; las sombras suman hasta 37.
- Medir antes y después de optimizar, y escribir ambos números en el pull request.
- Geometría quieta: unirla por zonas con `Util.unir`, para dibujar poco y descartar lo que no se ve.
- Trabajo pesado (IA, búsquedas): repartirlo en el tiempo, no hacerlo en cada cuadro.
- Lo lejano se simplifica: menos detalle y menos actualizaciones.
- La respuesta al control va primero: una animación nunca frena moverse, atacar o rodar.
- Calidad (`Partida.CALIDADES`): mínima, baja, media y alta. Solo la alta tiene sombras del sol, que cuestan más de la mitad del cuadro. La automática baja un escalón si no llega a 50 FPS. Un solo sol. Lámparas: sin sombra, hasta 8 por zona del mapa. Reutilizar materiales con `Util.material`.
- No crear nodos durante el combate: usar reservas, como en `efectos.gd`.
- Nombre, mapas, personajes, sonidos y arte son originales o con licencia libre. No copiar los de otros juegos.
- No subir contraseñas ni claves.

## Dónde está cada cosa
| Archivo en `scripts/` | Qué contiene |
|---|---|
| `arranque.gd` | Actualización automática al abrir |
| `armas.gd` | Daño, cadencia, alcance y slot de cada arma (1 melee, 2 pistola, 3 arma grande) |
| `sangre.gd` | Gotas y manchas, en dos MultiMesh |
| `objetos.gd` | Armas, botiquines y chalecos en el piso, y las cajas que caen del cielo (calidad, qué traen, cada cuánto) |
| `misiles.gd` | Misiles y granadas: vuelo, enganche, rebote y explosión |
| `modelo.gd` | Formas de personajes y armas, piezas unidas y borde negro |
| `cuerpo.gd` | Esqueleto y aspecto de los 12 personajes (nombres en `Partida.PERSONAJES`) |
| `animaciones.gd` | Poses y ciclos de caminar y correr |
| `poderes.gd` | Los tres poderes de la Ciudad: datos, movimiento, ataques y poses. Duran hasta morir |
| `animal.gd`, `elevador.gd` | Vacas y chanchos (vehículos que pasean solos) y la plataforma que sube y baja |
| `peleador.gd` | Movimiento, vida, slots, caídas, estados de pelea y causas de muerte (`M`) |
| `jugador.gd` | Teclado, mouse y cámara |
| `costado.gd`, `mapas/de_costado.gd` | Modo de costado: varios jugadores por PC (`Partida.extras`), sus teclas, la cámara compartida y las fichas. Sus mapas van al final de `Mapa.LISTA`, desde `DE_COSTADO`, con todo en z = 0 |
| `risas.gd` | Muertes graciosas, frases, bailes y premios del final |
| `sorpresa.gd` | Rondas sorpresa y lluvia de animales |
| `gigante.gd`, `parte_gigante.gd` | El robot gigante: cómo camina, sus ataques, las partes que se rompen y quién lo maneja. Su mapa es `mapas/ciudad_robot.gd` (`Mapa.ROBOT`), donde las personas vuelan con la mochila cohete sin nafta y disparando (`Mapa.mochila_libre`, `Partida.dar_mochila`, `Cohete.armada`) |
| `bot.gd` | Bots y niveles de dificultad |
| `barco.gd`, `moto_agua.gd`, `agua.gdshader` | Lo que navega (`flota` en `auto.gd`) y el dibujo del agua (`Mapa.agua`) |
| `chofer.gd` | Cómo usan los vehículos los bots |
| `auto.gd` | Vehículo base: autos, choques entre vehículos, empujones, ruedas que se pinchan y restos quemados |
| `bici.gd`, `helicoptero.gd` | Los otros vehículos. Se ponen en `Mapa.vehiculos` |
| `chapa.gd` | Formas de los vehículos y del paracaídas |
| `mapa.gd` | Herramientas para armar mapas: pisos, muros con huecos, rampas, escaleras, lámparas |
| `mapas/` | Un archivo por mapa. Para sumar uno: crear el archivo, agregarlo a `Mapa.LISTA` y correr `tests/mapas.gd` |
| `pieza.gd`, `rompibles.gd` | Lo que se rompe, cae, explota o quema: resistencia de cada material y su simulación |
| `rutas.gd` | Caminos de los bots, que se calculan al publicar (`tools/hornear.gd`) o, si no están, de a poco al cargar el mapa |
| `partida.gd` | Reglas, equipos, kills y rondas |
| `hud.gd` | Textos en pantalla, vida, chaleco y avisos |
| `menu.gd` | Menú: partida, personajes, online, opciones y controles |
| `red.gd` | Online: servidor, clientes y predicción |
| `encuentro.gd`, `buzon.gd` | Entrar desde otra casa con un código: averigua la dirección (STUN), la pasa cifrada por un buzón público (MQTT) y las dos PCs se mandan paquetes a la vez |
| `puerta.gd` | Arma y lee los códigos; además pide al router que abra el puerto (UPnP), por si ayuda |
| `efectos.gd` | Trazas, impactos, polvo, humo y explosión |
| `sonidos.gd` | Sonidos y volumen; los `.wav` salen de `tools/sonidos.py` y la música de `tools/musica.py` |
| `campana.gd` | Campaña: lista de misiones y premios, héroes, enemigos, puntos de control y lo que se manda a los clientes |
| `mision.gd`, `misiones/` | Guion de cada misión, escrito con `await`. Corre solo en el servidor |
| `enemigos.gd`, `disfraces.gd` | Datos y aspecto de enemigos y jefes |
| `maquina.gd`, `camion.gd`, `buggy.gd` | Cosas que se destruyen por vida (`Mapa.maquinas`), el camión jefe y el vehículo en que dispara el que maneja |
| `conos.gd` | Lo que ven los guardias, dibujado en el piso (`Campana.estado.sigilo`) |
| `jefe.gd`, `marcas.gd` | Cómo pelean los jefes y los círculos que avisan sus ataques |
| `relato.gd` | Objetivo, diálogos, títulos, franjas de cine y vida de los jefes |
| `prueba.gd` | Prueba de rendimiento |

Disparar caminando lento es una prueba: `CORRE_Y_DISPARA := true` en `peleador.gd` vuelve a permitir correr y disparar.

`peleador.gd` no lee el teclado: recibe órdenes. Mantenerlo así, porque el online usa lo mismo.

`taller/` tiene la escena para previsualizar personajes y armas; no va en el juego publicado.

## Campaña
- Mapa y guion de cada misión: agregarlos a `Campana.MISIONES`. Los mapas se recorren hacia -z y se numeran desde `Campana.DESDE`.
- `Campana.estado` es lo que sigue siendo cierto (objetivo, jefes, puertas); `Campana.emitir` es lo que pasa una vez (un diálogo, una marca).
- Los lugares 0 a 2 son los héroes; del 3 al 13, los enemigos. En la partida común se usan solo los primeros 10.
- Todo ataque fuerte de un jefe avisa antes (`aviso`) y se puede esquivar.

## Online
- Los estados que uno empieza (golpe, patada, tackle) se predicen en el cliente. Los que impone otro (caer, ser agarrado, morir) van por `Peleador.imponer`, solo en el servidor.
- El servidor decide vida, kills, auto y posiciones. El cliente nunca aplica daño.
- Lo que cambia el movimiento va en `Peleador.paso`, para que servidor y cliente calculen lo mismo.
- Los tiros se juzgan donde el tirador veía al rival (`Red.posicion_vista`), con hasta 0,4 s de retroceso.
- El número de cada pieza rompible es su orden en `Mapa.piezas`: tiene que ser igual en todas las PCs, sin azar.
- La foto del estado tiene que entrar en un paquete de 1392 bytes: va apretada con `Red._apretar`.
- Si cambia el formato de los mensajes, subir `PROTOCOLO` en `red.gd`.
- Un vehículo cerrado recibe todo el daño de quien lo maneja (`Peleador.adentro`). Los pasajeros (`Auto.asientos`) se ven, disparan y les pueden dar; entre los que comparten vehículo no se lastiman. En línea lo mueve el servidor; el cliente lo interpola.
