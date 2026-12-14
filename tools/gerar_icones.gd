# Gera os ícones 2D do HUD a partir dos modelos 3D do KayKit (ferramenta do autor).
# Precisa de janela (renderização real), então NÃO use --headless:
#   Godot_console.exe --path . --script res://tools/gerar_icones.gd
# Saída: Assets/UI/icone_coracao.png e Assets/UI/icone_diamante.png (128x128, fundo transparente)
extends SceneTree

const TAMANHO := 128
const ICONES := {
	"res://Assets/UI/icone_coracao.png": "res://Assets/KayKit/Plataforma/heart_yellow.gltf",
	"res://Assets/UI/icone_diamante.png": "res://Assets/KayKit/Plataforma/diamond_yellow.gltf",
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://Assets/UI")

	var vp := SubViewport.new()
	vp.size = Vector2i(TAMANHO * 2, TAMANHO * 2)  # renderiza em 2x e reduz: bordas mais suaves
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-35, 25, 0)
	sol.light_energy = 1.1
	vp.add_child(sol)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(cam)

	for saida in ICONES:
		var modelo: Node3D = load(ICONES[saida]).instantiate()
		modelo.rotation_degrees = Vector3(0, 20, 0)  # leve giro: mostra o volume sem perder a silhueta
		vp.add_child(modelo)
		await process_frame

		var caixa := _aabb(modelo)
		var centro := caixa.get_center()
		cam.size = maxf(caixa.size.x, caixa.size.y) * 1.08
		cam.position = centro + Vector3(0, 0, 10)
		cam.look_at(centro)

		for i in 10:
			await process_frame
		var img := vp.get_texture().get_image()
		img.resize(TAMANHO, TAMANHO, Image.INTERPOLATE_LANCZOS)
		img.save_png(saida)
		print("[icones] ", ProjectSettings.globalize_path(saida))
		modelo.queue_free()
		await process_frame

	quit()


func _aabb(raiz: Node3D) -> AABB:
	var total := AABB()
	var primeiro := true
	for mi in raiz.find_children("*", "MeshInstance3D", true, false):
		var caixa: AABB = mi.global_transform * mi.get_aabb()
		total = caixa if primeiro else total.merge(caixa)
		primeiro = false
	return total
