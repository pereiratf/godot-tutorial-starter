# Capturas das telas de interface (ferramenta do autor). Precisa de janela, sem --headless:
#   Godot_console.exe --path . --script res://tools/testes/captura_telas.gd
# Salva tools/capturas/tela_*.png
extends SceneTree


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://tools/capturas")
	for nome in ["main_menu", "options", "game_over", "vitoria"]:
		var caminho := "res://Scenes/UI/%s.tscn" % nome
		if not ResourceLoader.exists(caminho):
			continue
		var tela: Node = load(caminho).instantiate()
		root.add_child(tela)
		await _salvar("tela_" + nome)
		tela.free()

	# Fase com HUD e, se existir, o menu de pausa aberto
	var mapa: Node3D = load("res://Scenes/World/mapa_1.tscn").instantiate()
	root.add_child(mapa)
	current_scene = mapa
	mapa.get_node("Player").global_position = Vector3(10, 4, 0)
	await _salvar("tela_jogo_hud")
	var pause := mapa.find_child("PauseMenu", true, false)
	if pause:
		var e := InputEventAction.new()
		e.action = "pause"
		e.pressed = true
		Input.parse_input_event(e)
		await _salvar("tela_pausa")
		paused = false
	quit()


func _salvar(nome: String) -> void:
	for i in 40:
		await process_frame
	var arq := "res://tools/capturas/%s.png" % nome
	root.get_viewport().get_texture().get_image().save_png(arq)
	print("[captura] ", ProjectSettings.globalize_path(arq))
