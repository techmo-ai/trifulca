# Reglas para personas e IAs

## Forma de trabajo
1. Antes de empezar, actualizar `main` y mirar los pull requests abiertos para no pisar el trabajo de otro.
2. Cada tarea va en su propia rama: `nombre/tarea`, por ejemplo `ana/moto`. Nunca se sube directo a `main`.
3. Cambios chicos: una tarea por pull request.
4. El pull request dice, en español simple: qué cambió, por qué, cómo probarlo y quién lo pidió.
5. Correr `godot --headless --fixed-fps 60 --path . -s tests/humo.gd` y `godot --headless --path . -s tests/red.gd` antes de subir. Si falla, se arregla el juego, no se borra la prueba.
6. Otra persona lo prueba y lo aprueba antes de unirlo.
7. Al unirlo a `main`, GitHub prueba el juego y publica solo el ejecutable en Releases, "Última versión".
8. Con una rama abierta más de un día, traer `main` a la rama para no quedar desactualizado.

## Reglas del juego
- Prioridad: fluidez y combate dinámico. Piso de 30 FPS en la notebook Celeron, ideal 60.
- Presupuesto: hasta 60 órdenes de dibujo 3D en la vista general (`tests/dibujos.gd`). Hoy son 35.
- Medir antes y después de optimizar, y escribir ambos números en el pull request.
- Geometría quieta: unirla por zonas con `Util.unir`, para dibujar poco y descartar lo que no se ve.
- Trabajo pesado (IA, búsquedas): repartirlo en el tiempo, no hacerlo en cada cuadro.
- Lo lejano se simplifica: menos detalle y menos actualizaciones.
- La respuesta al control va primero: una animación nunca frena moverse, atacar o rodar.
- Sin sombras dinámicas ni luces extra. Reutilizar materiales con `Util.material`.
- No crear nodos durante el combate: usar reservas, como en `efectos.gd`.
- Nombre, mapas, personajes, sonidos y arte son originales o con licencia libre. No copiar los de otros juegos.
- No subir contraseñas ni claves.

## Dónde está cada cosa
| Archivo en `scripts/` | Qué contiene |
|---|---|
| `arranque.gd` | Actualización automática al abrir |
| `armas.gd` | Daño, cadencia y alcance |
| `peleador.gd` | Movimiento, vida y ataques |
| `jugador.gd` | Teclado, mouse y cámara |
| `bot.gd` | Bots |
| `auto.gd` | Auto |
| `mapa.gd` | Mapa y puntos de aparición |
| `partida.gd` | Reglas, kills y rondas |
| `hud.gd` | Textos en pantalla |
| `red.gd` | Online: servidor, clientes y predicción |
| `efectos.gd` | Trazas e impactos |
| `sonidos.gd` | Sonidos y volumen; los `.wav` salen de `tools/sonidos.py` |
| `prueba.gd` | Prueba de rendimiento |

`peleador.gd` no lee el teclado: recibe órdenes. Mantenerlo así, porque el online usa lo mismo.

## Online
- El servidor decide vida, kills, auto y posiciones. El cliente nunca aplica daño.
- Lo que cambia el movimiento va en `Peleador.paso`, para que servidor y cliente calculen lo mismo.
- Si cambia el formato de los mensajes, subir `PROTOCOLO` en `red.gd`.
