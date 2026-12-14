# Testes do gabarito (ferramenta do autor, fica fora do zip das releases).
# Roda em QUALQUER tag de aula: cada teste verifica se o recurso já existe naquele
# ponto do curso e, se não existir, é marcado como "pulado" (não falha).
#
#   Godot_console.exe --headless --fixed-fps 60 --path . --script res://tools/testes/comportamento.gd
#
# Saída: linhas "[teste] ok|FALHA|pulado  nome" e, no fim, "[teste] RESUMO ok=N falhas=N pulados=N".
# O runner (rodar.ps1) também falha a tag se aparecer qualquer ERROR no console.
extends SceneTree

const MAPA := "res://Scenes/World/mapa_1.tscn"

var _ok := 0
var _falhas := 0
var _pulados := 0
var mapa: Node3D
var player: CharacterBody3D


func _initialize() -> void:
	await _smoke_cena_principal()

	var testes := [
		"cai_e_para_no_chao", "anda_para_os_lados", "pulo_alcanca_altura", "z_fica_travado",
		"modelo_vira_para_a_direcao", "animacoes_por_estado", "camera_segue", "camera_respeita_limites",
		"diamante_coletado", "espinho_renasce_no_checkpoint", "invencibilidade", "queda_no_buraco",
		"mola_lanca_alto", "fase_pulo_do_buraco", "fase_mola_ate_plataforma_alta", "plataforma_movel_carrega", "hud_mostra_valores", "game_over_sem_vidas",
		"chegada_da_vitoria", "pause_congela", "opcoes_salvam", "settings_carrega", "remap_troca_tecla",
	]
	for nome in testes:
		await _novo_mapa()
		_gm_reset()
		await call("t_" + nome)
	_limpar()

	print("[teste] RESUMO ok=%d falhas=%d pulados=%d" % [_ok, _falhas, _pulados])
	quit(1 if _falhas > 0 else 0)


# ======================================================================
# Testes
# ======================================================================

func _smoke_cena_principal() -> void:
	var caminho: String = ProjectSettings.get_setting("application/run/main_scene")
	var cena: Node = load(caminho).instantiate()
	root.add_child(cena)
	await _frames(120)
	_checar("smoke: cena principal roda 2 s (%s)" % caminho.get_file(), is_instance_valid(cena))
	cena.free()
	await process_frame


func t_cai_e_para_no_chao() -> void:
	if not _tem_script(player) or player.get("Gravity") == null:
		return _pular("cai_e_para_no_chao (Player sem gravidade)")
	player.global_position = _spawn() + Vector3(0, 3, 0)
	await _fisica(90)
	_checar("cai e para no chão (y=%.2f)" % player.global_position.y,
		player.is_on_floor() and absf(player.global_position.y - _spawn().y) < 0.05)


func t_anda_para_os_lados() -> void:
	if not _tem_acao("move_right"):
		return _pular("anda_para_os_lados (sem InputMap)")
	await _assentar()
	var x0 := player.global_position.x
	_apertar("move_right")
	await _fisica(30)
	_soltar("move_right")
	var dx := player.global_position.x - x0
	_apertar("move_left")
	await _fisica(30)
	_soltar("move_left")
	var volta := player.global_position.x - x0
	_checar("anda para a direita e volta (dx=%.2f, volta=%.2f)" % [dx, volta], dx > 1.5 and absf(volta) < 0.3)


func t_pulo_alcanca_altura() -> void:
	if not _tem_acao("jump"):
		return _pular("pulo_alcanca_altura (sem InputMap)")
	await _assentar()
	var y0 := player.global_position.y
	var pico := y0
	_apertar("jump")
	for i in 70:
		await physics_frame
		pico = maxf(pico, player.global_position.y)
	_soltar("jump")
	var h := pico - y0
	_checar("pulo sobe entre 3,0 e 3,5 m (%.2f)" % h, h > 3.0 and h < 3.5)


func t_z_fica_travado() -> void:
	if not _tem_acao("jump"):
		return _pular("z_fica_travado (sem InputMap)")
	await _assentar()
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var max_z := 0.0
	for i in 600:  # 10 s de input aleatório
		if i % 15 == 0:
			for a in ["move_left", "move_right", "jump"]:
				if rng.randf() < 0.4: _apertar(a)
				else: _soltar(a)
		await physics_frame
		max_z = maxf(max_z, absf(player.global_position.z))
	for a in ["move_left", "move_right", "jump"]:
		_soltar(a)
	_checar("Z fica em 0 com 10 s de input aleatório (max %.4f)" % max_z, max_z < 0.001)


func t_modelo_vira_para_a_direcao() -> void:
	if not _tem_acao("move_left"):
		return _pular("modelo_vira_para_a_direcao")
	var visual: Node3D = player.get_node("Visual")
	await _assentar()
	_apertar("move_left")
	await _fisica(10)
	_soltar("move_left")
	var esq := visual.rotation_degrees.y
	_apertar("move_right")
	await _fisica(10)
	_soltar("move_right")
	var dir := visual.rotation_degrees.y
	if is_equal_approx(esq, dir):
		return _pular("modelo_vira_para_a_direcao (ainda não implementado)")
	_checar("modelo vira: esquerda %.0f°, direita %.0f°" % [esq, dir],
		is_equal_approx(esq, -90.0) and is_equal_approx(dir, 90.0))


func t_animacoes_por_estado() -> void:
	var ap: AnimationPlayer = player.get_node("Visual/AnimationPlayer")
	if not _tem_acao("move_right"):
		return _pular("animacoes_por_estado")
	await _assentar()
	_apertar("move_right")
	await _fisica(10)
	var correndo := ap.current_animation
	_soltar("move_right")
	if correndo == "idle":
		return _pular("animacoes_por_estado (ainda não implementado)")
	_apertar("jump")
	await _fisica(5)
	var subindo := ap.current_animation
	_soltar("jump")
	await _fisica(40)  # passa do ápice (~0,58 s)
	var caindo := ap.current_animation
	await _fisica(60)
	var parado := ap.current_animation
	_checar("animações: run=%s jump=%s fall=%s idle=%s" % [correndo, subindo, caindo, parado],
		correndo == "run" and subindo == "jump" and caindo == "fall" and parado == "idle")


func t_camera_segue() -> void:
	var cam: Camera3D = mapa.get_node("Camera3D")
	if not _tem_script(cam):
		return _pular("camera_segue (Camera3D sem script)")
	player.global_position = Vector3(30, 1, 0)
	await _fisica(120)
	_checar("câmera segue o jogador (cam.x=%.1f, player.x=%.1f)" % [cam.global_position.x, player.global_position.x],
		absf(cam.global_position.x - player.global_position.x) < 0.5)


func t_camera_respeita_limites() -> void:
	var cam: Camera3D = mapa.get_node("Camera3D")
	if not _tem_script(cam) or cam.get("LimitLeft") == null:
		return _pular("camera_respeita_limites")
	await _assentar()
	await _fisica(120)
	var esq: float = cam.get("LimitLeft")
	_checar("câmera não passa do limite esquerdo (%.1f >= %.1f)" % [cam.global_position.x, esq],
		cam.global_position.x >= esq - 0.01)


func t_diamante_coletado() -> void:
	var diamantes := _com_script("Diamond.cs")
	if diamantes.is_empty():
		return _pular("diamante_coletado (sem Diamond.cs)")
	var d: Node3D = diamantes[0]
	var score0 = _gm_get("Score")
	player.global_position = d.global_position + Vector3(0, 2, 0)
	await _fisica(60)
	var ok := not is_instance_valid(d)
	var texto := "diamante some ao ser tocado"
	if score0 != null:
		texto += " e soma 1 (%d -> %d)" % [score0, _gm_get("Score")]
		ok = ok and _gm_get("Score") == score0 + 1
	_checar(texto, ok)


func t_espinho_renasce_no_checkpoint() -> void:
	var espinhos := _com_script("Spikes.cs")
	if espinhos.is_empty():
		return _pular("espinho_renasce_no_checkpoint (sem Spikes.cs)")
	var checkpoints := _com_script("Checkpoint.cs")
	var texto_cp := ""
	if not checkpoints.is_empty():
		var c: Node3D = checkpoints[0]
		player.global_position = c.global_position + Vector3(0, 0.2, 0)
		await _fisica(10)
		var rp: Vector3 = player.get("RespawnPosition")
		texto_cp = "checkpoint guardado: %s; " % rp.snappedf(0.01)
		if rp.distance_to(c.global_position) > 1.0:
			return _checar("tocar na bandeira muda o RespawnPosition (%s)" % rp, false)
	var alvo: Vector3 = player.get("RespawnPosition")
	var vidas0 = _gm_get("Lives")
	var e: Node3D = espinhos[0]
	player.global_position = e.global_position + Vector3(0, 1.6, 0)  # cai sobre as pontas
	await _fisica(15)
	var texto := texto_cp + "espinho faz renascer em %s (está em %s)" % [alvo.snappedf(0.01), player.global_position.snappedf(0.01)]
	var ok := player.global_position.distance_to(alvo) < 0.6
	if vidas0 != null:
		texto += ", vidas %d -> %d" % [vidas0, _gm_get("Lives")]
		ok = ok and _gm_get("Lives") == vidas0 - 1
	_checar(texto, ok)


func t_invencibilidade() -> void:
	var espinhos := _com_script("Spikes.cs")
	if espinhos.is_empty() or player.get("IsInvincible") == null:
		return _pular("invencibilidade")
	player.call("TakeDamage")
	var inv1: bool = player.get("IsInvincible")
	var pos := player.global_position
	player.call("TakeDamage")  # segundo dano logo em seguida: deve ser ignorado
	var ignorado := player.global_position.is_equal_approx(pos)
	await _fisica(120)
	var inv2: bool = player.get("IsInvincible")
	_checar("invencível logo após o dano e volta ao normal depois", inv1 and ignorado and not inv2)


func t_queda_no_buraco() -> void:
	if _com_script("KillZone.cs").is_empty():
		return _pular("queda_no_buraco (sem KillZone.cs)")
	player.global_position = Vector3(13.5, 1, 0)  # sobre o primeiro buraco
	await _fisica(120)
	_checar("cair no buraco faz renascer (y=%.2f)" % player.global_position.y, player.global_position.y > -1.0)


func t_mola_lanca_alto() -> void:
	var molas := _com_script("SpringPad.cs")
	if molas.is_empty():
		return _pular("mola_lanca_alto (sem SpringPad.cs)")
	var m: Node3D = molas[0]
	player.global_position = m.global_position + Vector3(0, 1.5, 0)
	var pico := -INF
	for i in 120:
		await physics_frame
		pico = maxf(pico, player.global_position.y - m.global_position.y)
	_checar("mola lança acima de 6 m (%.2f)" % pico, pico > 6.0)


# Level design: pular o 1º buraco (degrau x=10..12 -> chão x>=15) segurando "direita" não bate em nada
func t_fase_pulo_do_buraco() -> void:
	if not _tem_acao("jump"):
		return _pular("fase_pulo_do_buraco")
	player.global_position = Vector3(11.5, 2, 0)
	await _fisica(10)
	_apertar("move_right")
	await _fisica(6)
	_apertar("jump")
	await _fisica(100)
	_soltar("jump")
	_soltar("move_right")
	var p := player.global_position
	_checar("pulo do 1º buraco chega do outro lado (x=%.1f, y=%.1f)" % [p.x, p.y], p.x > 15.5 and p.y > -0.1 and player.is_on_floor())


# Level design: mola + "direita" segurada desde o início pousa em cima da plataforma alta (topo y=7)
func t_fase_mola_ate_plataforma_alta() -> void:
	var molas := _com_script("SpringPad.cs")
	if molas.is_empty():
		return _pular("fase_mola_ate_plataforma_alta")
	var m: Node3D = molas[molas.size() - 1]  # a mola da plataforma alta (a última)
	player.global_position = m.global_position + Vector3(-1.2, 0.05, 0)  # no chão, à esquerda da mola
	await _fisica(5)
	_apertar("move_right")  # anda até a mola e continua segurando
	for i in 120:
		await physics_frame
		if player.global_position.x > 53.0:  # passou do meio da plataforma: solta
			_soltar("move_right")
	_soltar("move_right")
	var p := player.global_position
	_checar("mola leva ao topo da plataforma alta (x=%.1f, y=%.2f)" % [p.x, p.y], absf(p.y - 7.0) < 0.1 and player.is_on_floor())


func t_plataforma_movel_carrega() -> void:
	var corpos := mapa.find_children("*", "AnimatableBody3D", true, false)
	var plat: AnimatableBody3D = corpos[0] if not corpos.is_empty() else null
	if plat == null:
		return _pular("plataforma_movel_carrega (sem AnimatableBody3D)")
	player.global_position = plat.global_position + Vector3(0, 1.2, 0)
	await _fisica(30)
	var dx_inicial := player.global_position.x - plat.global_position.x
	var no_chao := 0
	for i in 240:
		await physics_frame
		if player.is_on_floor():
			no_chao += 1
	var dx_final := player.global_position.x - plat.global_position.x
	_checar("plataforma móvel carrega o jogador (no chão %d/240, desvio %.3f)" % [no_chao, dx_final - dx_inicial],
		no_chao > 230 and absf(dx_final - dx_inicial) < 0.05)


func t_hud_mostra_valores() -> void:
	var hud := mapa.find_child("Hud", true, false)
	if hud == null or _gm_get("Score") == null:
		return _pular("hud_mostra_valores")
	_gm_call("AddScore", [2])
	await process_frame
	var textos := []
	for l in hud.find_children("*", "Label", true, false):
		textos.append(l.text)
	var junto := " ".join(textos)
	_checar("HUD mostra vidas (%d) e diamantes (%d): %s" % [_gm_get("Lives"), _gm_get("Score"), textos],
		str(_gm_get("Lives")) in junto and str(_gm_get("Score")) in junto)


func t_game_over_sem_vidas() -> void:
	if _gm_get("Lives") == null or not ResourceLoader.exists("res://Scenes/UI/game_over.tscn"):
		return _pular("game_over_sem_vidas")
	for i in 3:
		player.set("IsInvincible", false)
		player.call("TakeDamage")
		await _fisica(2)
	await _fisica(180)
	var atual := current_scene
	_checar("sem vidas vai para o game over (%s)" % (atual.scene_file_path if atual else "nada"),
		atual != null and atual.scene_file_path.ends_with("game_over.tscn"))


func t_chegada_da_vitoria() -> void:
	var chegadas := _com_script("Goal.cs")
	if chegadas.is_empty():
		return _pular("chegada_da_vitoria (sem Goal.cs)")
	var g: Node3D = chegadas[0]
	player.global_position = g.global_position + Vector3(0, 0.5, 0)
	await _fisica(240)
	var atual := current_scene
	_checar("chegada leva à tela de vitória (%s)" % (atual.scene_file_path if atual else "nada"),
		atual != null and atual.scene_file_path.ends_with("vitoria.tscn"))


func t_pause_congela() -> void:
	var pause := mapa.find_child("PauseMenu", true, false)
	if pause == null:
		return _pular("pause_congela (sem PauseMenu)")
	player.global_position = _spawn() + Vector3(0, 3, 0)
	_tecla(KEY_ESCAPE)
	await _fisica(30)
	var y_pausado := player.global_position.y
	var visivel: bool = pause.visible
	_tecla(KEY_ESCAPE)
	await _fisica(60)
	_checar("Esc pausa (jogador parado no ar, menu visível) e despausa",
		visivel and y_pausado > _spawn().y + 2.9 and player.global_position.y < _spawn().y + 0.1 and not paused)


func t_opcoes_salvam() -> void:
	if not ResourceLoader.exists("res://Scenes/UI/options.tscn"):
		return _pular("opcoes_salvam")
	var tela: Node = load("res://Scenes/UI/options.tscn").instantiate()
	root.add_child(tela)
	await process_frame
	tela.call("OnMasterVolumeChanged", 0.5)
	var cfg := ConfigFile.new()
	var err := cfg.load("user://settings.cfg")
	var db: float = cfg.get_value("audio", "master_db", 999.0)
	_checar("opções gravam settings.cfg (volume %.1f dB)" % db, err == OK and absf(db - linear_to_db(0.5)) < 0.1)
	tela.call("OnMasterVolumeChanged", 1.0)
	tela.free()


func t_settings_carrega() -> void:
	var s := root.get_node_or_null("Settings")
	if s == null:
		return _pular("settings_carrega (sem autoload Settings)")
	var bus := AudioServer.get_bus_index("Master")
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	var original: float = cfg.get_value("audio", "master_db", 0.0)
	cfg.set_value("audio", "master_db", -12.0)
	cfg.save("user://settings.cfg")
	AudioServer.set_bus_volume_db(bus, 0.0)
	s.call("Load")
	var lido := AudioServer.get_bus_volume_db(bus)
	cfg.set_value("audio", "master_db", original)
	cfg.save("user://settings.cfg")
	AudioServer.set_bus_volume_db(bus, original)
	_checar("Settings aplica o volume salvo (%.1f dB)" % lido, absf(lido + 12.0) < 0.01)


func t_remap_troca_tecla() -> void:
	if not ResourceLoader.exists("res://Scenes/UI/RemapButton.cs"):
		return _pular("remap_troca_tecla")
	var tela: Node = load("res://Scenes/UI/options.tscn").instantiate()
	root.add_child(tela)
	await process_frame
	var botoes := tela.find_children("*", "Button", true, false).filter(func(b): return b.get("Action") == "jump")
	if botoes.is_empty():
		tela.free()
		return _checar("options.tscn tem RemapButton de 'jump'", false)
	var b: Button = botoes[0]
	var antes := InputMap.action_get_events("jump")
	b.emit_signal("pressed")
	_tecla(KEY_K)
	await process_frame
	var depois := InputMap.action_get_events("jump")
	_checar("remap troca a tecla do pulo para K (%s)" % b.text,
		depois.size() == 1 and depois[0] is InputEventKey and (depois[0] as InputEventKey).physical_keycode == KEY_K)
	InputMap.action_erase_events("jump")
	for e in antes:
		InputMap.action_add_event("jump", e)
	tela.free()


# ======================================================================
# Utilitários
# ======================================================================

func _novo_mapa() -> void:
	_limpar()
	paused = false
	mapa = load(MAPA).instantiate()
	root.add_child(mapa)
	current_scene = mapa
	player = mapa.get_node("Player")
	await process_frame


func _limpar() -> void:
	for n in root.get_children():
		if n.scene_file_path != "" and not _eh_autoload(n):
			n.free()
	for a in ["move_left", "move_right", "jump"]:
		if InputMap.has_action(a):
			Input.action_release(a)


func _eh_autoload(n: Node) -> bool:
	return ProjectSettings.has_setting("autoload/" + n.name)


func _assentar() -> void:
	player.global_position = _spawn()
	player.velocity = Vector3.ZERO
	await _fisica(10)


func _spawn() -> Vector3:
	return mapa.get_node("SpawnPoint").global_position


func _fisica(n: int) -> void:
	for i in n:
		await physics_frame


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _apertar(acao: String) -> void:
	var e := InputEventAction.new()
	e.action = acao
	e.pressed = true
	Input.parse_input_event(e)


func _soltar(acao: String) -> void:
	var e := InputEventAction.new()
	e.action = acao
	e.pressed = false
	Input.parse_input_event(e)


func _tecla(codigo: Key) -> void:
	for apertada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertada
		Input.parse_input_event(e)


func _tem_acao(acao: String) -> bool:
	return InputMap.has_action(acao) and _tem_script(player)


func _tem_script(n: Node) -> bool:
	return n != null and n.get_script() != null


func _com_script(arquivo: String) -> Array:
	var r := []
	for n in mapa.find_children("*", "", true, false):
		var s: Script = n.get_script()
		if s and s.resource_path.ends_with("/" + arquivo):
			r.append(n)
	return r


func _gm() -> Node:
	return root.get_node_or_null("GameManager")


func _gm_get(prop: String):
	return _gm().get(prop) if _gm() else null


func _gm_call(metodo: String, args: Array = []) -> void:
	if _gm():
		_gm().callv(metodo, args)


func _gm_reset() -> void:
	if _gm() and _gm().has_method("Reset"):
		_gm().call("Reset")


func _checar(texto: String, ok: bool) -> void:
	print("[teste] ", "ok     " if ok else "FALHA  ", texto)
	if ok: _ok += 1
	else: _falhas += 1


func _pular(texto: String) -> void:
	print("[teste] pulado ", texto)
	_pulados += 1
