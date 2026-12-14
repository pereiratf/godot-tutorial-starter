# Verificação do projeto base v2 (ferramenta do autor).
#   Godot_console.exe --headless --path . --script res://tools/verificar_base.gd
#   Godot_console.exe --path . --script res://tools/verificar_base.gd -- captura   (salva PNGs em tools/capturas/)
extends SceneTree

var _falhas := 0


func _initialize() -> void:
	var mapa: Node3D = load("res://Scenes/World/mapa_1.tscn").instantiate()
	root.add_child(mapa)
	await process_frame

	var p: CharacterBody3D = mapa.get_node("Player")
	_checar("Player é CharacterBody3D com Z travado", p.axis_lock_linear_z)
	var ap: AnimationPlayer = p.get_node("Visual/AnimationPlayer")
	for nome in ["idle", "run", "fall", "victory"]:
		_checar("animação '%s' em loop" % nome, ap.get_animation(nome).loop_mode == Animation.LOOP_LINEAR)
	for nome in ["jump", "land", "hurt", "death"]:
		_checar("animação '%s' sem loop" % nome, ap.get_animation(nome).loop_mode == Animation.LOOP_NONE)
	_checar("autoplay = idle", ap.current_animation == "idle")

	var mi: MeshInstance3D = p.find_children("*", "MeshInstance3D", true, false)[0]
	var mat := mi.mesh.surface_get_material(0)
	_checar("material do manequim é o laranja", mat.resource_path.ends_with("manequim_laranja.tres"))

	var gm: GridMap = mapa.get_node("Terreno")
	_checar("GridMap tem células (%d)" % gm.get_used_cells().size(), gm.get_used_cells().size() > 300)

	# Há chão logo abaixo do SpawnPoint (o Player não tem script: quem o faz cair são os alunos)
	await physics_frame
	var spawn: Vector3 = mapa.get_node("SpawnPoint").global_position
	var q := PhysicsRayQueryParameters3D.create(spawn + Vector3.UP, spawn + Vector3.DOWN * 3, 1)
	var hit := mapa.get_world_3d().direct_space_state.intersect_ray(q)
	_checar("chão sob o SpawnPoint", not hit.is_empty() and absf(hit.position.y - spawn.y) < 0.01)
	_checar("Player nasce no SpawnPoint", p.global_position.is_equal_approx(spawn))

	if "captura" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute("res://tools/capturas")
		ap.play("run")
		await _shot("res://tools/capturas/mapa_1_camera_inicial.png")
		var cam: Camera3D = mapa.get_node("Camera3D")
		for x in [24, 48, 70]:
			cam.position = Vector3(x, 3, 18)
			p.position = Vector3(x - 4, 1 if x == 48 else 0, 0)
			await _shot("res://tools/capturas/mapa_1_x%d.png" % x)
		cam.position = Vector3(40, 6, 75)
		await _shot("res://tools/capturas/mapa_1_visao_geral.png")

	print("[verificar] %s (%d falha(s))" % ["OK" if _falhas == 0 else "FALHOU", _falhas])
	quit(1 if _falhas > 0 else 0)


func _checar(texto: String, ok: bool) -> void:
	print("[verificar] ", "ok   " if ok else "FALHA ", texto)
	if not ok:
		_falhas += 1


func _shot(caminho: String) -> void:
	for i in 12:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(caminho)
	print("[verificar] captura: ", ProjectSettings.globalize_path(caminho))
