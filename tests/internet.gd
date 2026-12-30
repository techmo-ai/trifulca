extends SceneTree
# ¿Contestan los servidores públicos con que se encuentran dos PCs (Encuentro)? Necesita internet: no frena la publicación.
#   godot --headless --path . -s tests/internet.gd
func _initialize() -> void:
	var m: Partida = load("res://main.tscn").instantiate()
	root.add_child(m)
	await physics_frame
	var e := m.red.encuentro
	var visto := await e.medir(7791)
	print("%s  esta PC se ve desde internet (v4 %s, v6 %s, cerrada %s)" % ["OK   " if visto.v4 else "FALLA", not visto.v4.is_empty(), not visto.v6.is_empty(), visto.cerrada])
	var mal := int(visto.v4.is_empty())
	var tema := "trifulca/prueba" + Crypto.new().generate_random_bytes(6).hex_encode()
	for n in Encuentro.NOMBRES.buzon:
		var ip: String = await e._resolver(n[0], IP.TYPE_IPV4)
		var b := Buzon.new(ip, n[1], tema)
		var vuelta := [false]
		b.llego.connect(func(t, d): vuelta[0] = t == tema and d == PackedByteArray([1, 2, 3]))
		var t := 0.0
		var manda := 0.0
		while t < 10.0 and not vuelta[0]:
			await process_frame
			b.paso(1.0 / 60)
			t += 1.0 / 60
			manda -= 1.0 / 60
			if b.listo and manda <= 0.0:
				manda = 1.0
				b.publicar(tema, PackedByteArray([1, 2, 3]))
		print("%s  %s ida y vuelta (%.1f s)" % ["OK   " if vuelta[0] else "FALLA", n[0], t])
		mal += int(not vuelta[0])
		b.cerrar()
	quit(mal)
