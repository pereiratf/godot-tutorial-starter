# Capturas da fase em pontos fixos (ferramenta do autor). Precisa de janela, sem --headless:
#   Godot_console.exe --path . --script res://tools/testes/captura.gd -- 2 24 48 70
# Salva tools/capturas/gabarito_x<N>.png com o jogador parado em cada X (a câmera segue sozinha).
extends SceneTree


func _initialize() -> void:
	var xs := []
	for a in OS.get_cmdline_user_args():
		if a.is_valid_float():
			xs.append(float(a))
	if xs.is_empty():
		xs = [2.0, 24.0, 48.0, 70.0]
	DirAccess.make_dir_recursive_absolute("res://tools/capturas")

	var mapa: Node3D = load("res://Scenes/World/mapa_1.tscn").instantiate()
	root.add_child(mapa)
	current_scene = mapa
	var p: CharacterBody3D = mapa.get_node("Player")
	var cam: Camera3D = mapa.get_node("Camera3D")
	for x in xs:
		p.global_position = Vector3(x, 8, 0)
		p.velocity = Vector3.ZERO
		if cam.get("Target") != null:
			cam.position = Vector3(x, 3, 18)
		for i in 90:
			await physics_frame
		await process_frame
		var arq := "res://tools/capturas/gabarito_x%d.png" % int(x)
		root.get_viewport().get_texture().get_image().save_png(arq)
		print("[captura] ", ProjectSettings.globalize_path(arq))
	quit()
