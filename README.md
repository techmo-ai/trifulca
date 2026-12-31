# Trifulca

Juego original de combate 3D en tercera persona: rápido, para 2 a 10 peleadores entre personas y bots, sueltos o por equipos, y pensado para PCs modestas. Hecho con **Godot 4.6** (renderizador Compatibility).

## Estado
Un modo **de costado**, como un juego de peleas en 2D (F2 → De costado), con tres mapas propios (Dos torres, Dulcería y Terminal) y hasta 3 personas en la misma PC, con teclado o joystick, solas o en línea con otras PCs. Y diecisiete mapas en 3D con partes que se rompen (Granja, con vacas y chanchos que se montan y un choclo que te agranda; Puente ácido, angosto y con cargas para tirarle al de abajo; Oficinas, dos torres separadas por un vacío mortal, con departamento, claraboyas, ascensor y un cartel para cruzar; Refinería, con una balsa sobre el ácido; Andamios, alrededor de un mate gigante; Molino; Ciudad, con torres para hamacarse y tres poderes para encontrar: el Boleador, el Colibrí y el Mamut; Obra, con excavadoras, demoledoras y aplanadoras que se manejan; Circuito, una pista con motos de 200 km/h, tribunas y tiempo de vuelta; Archipiélago, casi todo agua, Salar, enorme y pensado para pelear en auto, Base militar, Azoteas, Planta química, Puerto, Depósito y Patio), 12 personajes, pelea cuerpo a cuerpo con combos por arma, bordes que se trepan, 12 armas en 3 slots (con lanzallamas), fuego que se apaga rodando, chalecos antibalas, autos que chocan entre sí y quedan quemados, bicicletas, helicópteros con paracaídas, pasajeros que disparan (3 en la bici, 4 en el auto y 5 en el helicóptero), nado y buceo, motos de agua, lanchas y yates con cubierta para caminar, bots que manejan, música propia en cada mapa zoom x2 y x4 en la mira de todas las armas (ruedita o Z), joystick con botones a gusto para jugar y para todo el menú (F2 → Opciones → Se juega con), y online básico. Hasta 10 peleadores entre personas y bots, sueltos o en equipos azul y rojo.

**Contra el robot** (F2 → Partida → Modo): entre todos hay que bajar a El Tostatrón, un robot más alto que los edificios de la Ciudad. Lo mueve la máquina, o una persona por turnos. En las partidas comunes hay **rondas sorpresa** y **lluvia de animales**, que se pueden apagar en la misma página.

**Campaña** para 3 (también 2, o solo con bots compañeros): menú **F2 → Campaña**. Son 11 misiones, con jefes, escenas y música. El gancho, las armas especiales y los vehículos están desde el principio.

En esa misma página se elige la **dificultad de la campaña** (fácil, normal o difícil; va aparte de la de los bots) y está el botón **Jugarla online con amigos**, que abre la partida y muestra tu código. Los enemigos salen por lugares fijos con una marca roja, que avisa dos segundos antes. Agachado (Ctrl) detrás de un parapeto no te pegan y, si pasan unos segundos sin golpes, te vas curando.

## Abrirlo
1. Descargar Godot 4.6 desde godotengine.org (gratis, no se instala).
2. Importar `project.godot` y presionar F5 en el editor.

Prueba de humo: `godot --path . -s tests/humo.gd`

## Actualizaciones
`Trifulca.exe` busca la última versión al abrirse y descarga solo lo que cambia (menos de 1 MB por ahora). Hay que volver a bajar el `.exe` únicamente si cambia la versión de Godot. Requiere que las descargas de este repositorio sean públicas.

## Jugar online
1. Todos con la misma versión del juego.
2. Quien hace de servidor abre el menú (**F2**), elige **Crear una partida en esta PC** y permite el juego en el firewall de Windows.
3. Los demás presionan **F2**, escriben el código o la dirección que muestra el servidor y eligen **Unirme a esa partida**.

- **Misma casa:** usar la dirección que empieza con 192.168 o 10.
- **Casas distintas:** usar el código de 10 letras de quien crea la partida. Cada PC tiene el suyo y no cambia nunca; después de entrar una vez queda un botón «Entrar a la partida de…». No hay que tocar el router. Las dos PCs averiguan su dirección con un servidor STUN público y se la pasan, cifrada con el código, por un servidor MQTT público; la partida va directo entre ellas. Con algunas conexiones muy cerradas no alcanza: probar que la cree otra persona del grupo o usar una red privada como Tailscale.
- **Solo servidor, sin jugar en esa PC:** `Trifulca.exe --headless -- --servidor`

## Etapas
1. Prueba de rendimiento
2. Movimiento y cámara
3. Online básico
4. Combate
5. Armas y mapas
6. Moto y helicóptero
7. Pulido

Para colaborar, ver [AGENTS.md](AGENTS.md).
