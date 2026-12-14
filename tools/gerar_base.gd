# Gerador do projeto base v2 (ferramenta do autor, fica fora do zip das releases).
# Uso, na pasta do projeto:
#   Godot_console.exe --headless --path . --script res://tools/gerar_base.gd -- textura
#   Godot_console.exe --headless --path . --import
#   Godot_console.exe --headless --path . --script res://tools/gerar_base.gd -- cenas
# Gera tudo de forma reproduzível: rode de novo sempre que mudar algo aqui.
extends SceneTree

const KK := "res://Assets/KayKit/"
const PF := KK + "Plataforma/"

# Animações do manequim: nome no curso <- (arquivo, animação original, loop)
const ANIMS := {
	"idle": ["General", "Idle_A", true],
	"walk": ["MovementBasic", "Walking_A", true],
	"run": ["MovementBasic", "Running_A", true],
	"jump": ["MovementBasic", "Jump_Start", false],
	"fall": ["MovementBasic", "Jump_Idle", true],
	"land": ["MovementBasic", "Jump_Land", false],
	"hurt": ["General", "Hit_A", false],
	"death": ["General", "Death_A", false],
	"victory": ["Simulation", "Cheering", true],
}

# Cenas de objetos: nome -> [arquivo glTF, tipo]
#   "solido": StaticBody3D com colisão em caixa (terreno extra)
#   "visual": só o modelo (os alunos adicionam Area3D/script nas aulas)
const PROPS := {
	"plataforma_4x2": ["platform_4x2x1_blue", "solido"],
	"plataforma_6x2": ["platform_6x2x1_blue", "solido"],
	"diamante": ["diamond_yellow", "visual"],
	"coracao": ["heart_yellow", "visual"],
	"estrela": ["star_yellow", "visual"],
	"espinhos": ["spikeblock_up_red", "visual"],
	"espinhos_chao": ["floor_spikes_trap_2x2x1_red", "visual"],
	"serra": ["saw_trap_red", "visual"],
	"mola": ["spring_pad_green", "visual"],
	"plataforma_movel": ["platform_4x2x1_green", "visual"],
	"bandeira": ["flag_A_green", "visual"],
	"botao": ["button_base_green", "visual"],
	"barreira": ["barrier_2x1x2_green", "visual"],
	"chegada": ["signage_finish", "visual"],
	"pilar": ["pillar_2x2x8", "visual"],
	"pilar_baixo": ["pillar_2x2x4", "visual"],
	"estrutura_a": ["structure_A", "visual"],
	"estrutura_b": ["structure_B", "visual"],
	"estrutura_c": ["structure_C", "visual"],
}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if "textura" in args:
		_textura()
	elif "cenas" in args:
		_cenas()
	else:
		printerr("Use -- textura  ou  -- cenas")
	quit()


# ---------------- passo 1: textura laranja do jogador ----------------

func _textura() -> void:
	var man: Node = load(KK + "Personagem/Mannequin_Medium.glb").instantiate()
	var mi: MeshInstance3D = man.find_children("*", "MeshInstance3D", true, false)[0]
	var mat: StandardMaterial3D = mi.mesh.surface_get_material(0)
	print("[textura] material do manequim: '", mat.resource_name, "'")
	var img: Image = mat.albedo_texture.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var trocados := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			# só os tons azuis (o corpo) viram laranja; cinzas e brancos ficam
			if c.s > 0.25 and c.h > 0.45 and c.h < 0.75:
				img.set_pixel(x, y, Color.from_hsv(0.07, c.s, minf(c.v * 1.08, 1.0), c.a))
				trocados += 1
	img.save_png(KK + "Personagem/mannequin_texture_laranja.png")
	print("[textura] ", trocados, " pixels recoloridos -> mannequin_texture_laranja.png")
	man.free()


# ---------------- passo 2: cenas ----------------

func _cenas() -> void:
	_material_jogador()
	_biblioteca_animacoes()
	_mesh_library()
	for nome in PROPS:
		_prop(nome, PROPS[nome][0], PROPS[nome][1])
	_jogador()
	_mapa()
	print("[cenas] pronto")


func _material_jogador() -> void:
	var man: Node = load(KK + "Personagem/Mannequin_Medium.glb").instantiate()
	var mi: MeshInstance3D = man.find_children("*", "MeshInstance3D", true, false)[0]
	var mat: StandardMaterial3D = mi.mesh.surface_get_material(0).duplicate()
	mat.albedo_texture = load(KK + "Personagem/mannequin_texture_laranja.png")
	_salvar(mat, KK + "Personagem/manequim_laranja.tres")
	man.free()


func _biblioteca_animacoes() -> void:
	var lib := AnimationLibrary.new()
	var fontes := {}
	for nome in ANIMS:
		var arquivo: String = ANIMS[nome][0]
		if not fontes.has(arquivo):
			fontes[arquivo] = load(KK + "Animacoes/Rig_Medium_%s.glb" % arquivo).instantiate()
		var ap: AnimationPlayer = fontes[arquivo].find_children("*", "AnimationPlayer", true, false)[0]
		var anim: Animation = ap.get_animation(ANIMS[nome][1]).duplicate(true)
		anim.loop_mode = Animation.LOOP_LINEAR if ANIMS[nome][2] else Animation.LOOP_NONE
		lib.add_animation(nome, anim)
	for n in fontes.values():
		n.free()
	_salvar(lib, KK + "Animacoes/manequim.res")
	print("[cenas] animações: ", lib.get_animation_list())


func _mesh_library() -> void:
	# Cena-fonte (para a Aula 3.1 mostrar "Exportar como MeshLibrary") + a MeshLibrary pronta
	var fonte := Node3D.new()
	fonte.name = "TerrenoFonte"
	var lib := MeshLibrary.new()
	var itens := [["bloco", "platform_1x1x1_blue"], ["bloco_decorado", "platform_decorative_1x1x1_blue"]]
	for i in itens.size():
		var mesh := _mesh(PF + itens[i][1] + ".gltf")
		var forma := BoxShape3D.new()
		forma.size = Vector3.ONE
		var t := Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0))
		lib.create_item(i)
		lib.set_item_name(i, itens[i][0])
		lib.set_item_mesh(i, mesh)
		lib.set_item_shapes(i, [forma, t])

		var mi := MeshInstance3D.new()
		mi.name = itens[i][0]
		mi.mesh = mesh
		mi.position = Vector3(i * 2, 0, 0)
		fonte.add_child(mi)
		mi.owner = fonte
		var corpo := StaticBody3D.new()
		corpo.name = "StaticBody3D"
		mi.add_child(corpo)
		corpo.owner = fonte
		var cs := CollisionShape3D.new()
		cs.name = "CollisionShape3D"
		cs.shape = forma
		cs.transform = t
		corpo.add_child(cs)
		cs.owner = fonte
	_salvar(lib, "res://Scenes/World/terreno.meshlib")
	_salvar_cena(fonte, "res://Scenes/World/terreno_fonte.tscn")


func _prop(nome: String, arquivo: String, tipo: String) -> void:
	var cena: PackedScene = load(PF + arquivo + ".gltf")
	var modelo: Node3D = cena.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	modelo.name = "Modelo"
	var caixa := _aabb(modelo)
	# pivô padronizado: base no chão (Y = 0), centro em X e Z
	modelo.position = Vector3(-caixa.get_center().x, -caixa.position.y, -caixa.get_center().z)

	var raiz: Node3D
	if tipo == "solido":
		raiz = StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.name = "CollisionShape3D"
		var forma := BoxShape3D.new()
		forma.size = caixa.size
		cs.shape = forma
		cs.position = Vector3(0, caixa.size.y / 2.0, 0)
		raiz.add_child(cs)
		cs.owner = raiz
	else:
		raiz = Node3D.new()
	raiz.name = nome.to_pascal_case()
	raiz.add_child(modelo)
	modelo.owner = raiz
	_salvar_cena(raiz, "res://Scenes/Props/%s.tscn" % nome)
	print("[cenas] %-17s %s  tamanho (%.2f, %.2f, %.2f)" % [nome, arquivo, caixa.size.x, caixa.size.y, caixa.size.z])


func _jogador() -> void:
	var p := CharacterBody3D.new()
	p.name = "Player"
	p.axis_lock_linear_z = true
	p.collision_layer = 2
	p.collision_mask = 1

	var cs := CollisionShape3D.new()
	cs.name = "CollisionShape3D"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.3
	cs.shape = cap
	cs.position = Vector3(0, 0.65, 0)
	p.add_child(cs)
	cs.owner = p

	var visual := Node3D.new()
	visual.name = "Visual"
	visual.scale = Vector3.ONE * 0.6
	visual.rotation_degrees = Vector3(0, 90, 0)
	p.add_child(visual)
	visual.owner = p

	var man: Node3D = load(KK + "Personagem/Mannequin_Medium.glb").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	man.name = "Manequim"
	visual.add_child(man)
	man.owner = p

	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	visual.add_child(ap)
	ap.owner = p
	ap.root_node = NodePath("../Manequim")
	ap.add_animation_library("", load(KK + "Animacoes/manequim.res"))
	ap.autoplay = "idle"
	_salvar_cena(p, "res://Scenes/Player/player.tscn")


# Fase: uma coluna por X. Altura do chão em blocos (0 = superfície em Y=0); -1 = buraco.
func _alturas() -> Dictionary:
	var h := {}
	for x in range(-4, 0): h[x] = 7        # parede da esquerda
	for x in range(0, 8): h[x] = 0         # área inicial (Módulo 02)
	h[8] = 1; h[9] = 1                     # degrau de 1 bloco
	for x in range(10, 13): h[x] = 2       # degrau de 2
	h[13] = -1; h[14] = -1                 # buraco de 2 (abismo: desafio de respawn)
	for x in range(15, 24): h[x] = 0       # (plataforma em x=20: o arco do pulo do buraco pousa nela)
	for x in range(24, 30): h[x] = -1      # vão de 6, com 2 blocos flutuantes no meio (pedras)
	for x in range(30, 42): h[x] = 1       # (patamar opcional em x=37)
	for x in range(42, 44): h[x] = 3       # paredão de 2 acima
	for x in range(44, 56): h[x] = 0       # área da mola / plataforma alta
	for x in range(56, 63): h[x] = -1      # vão de 7: só com a plataforma móvel (Módulo 04)
	for x in range(63, 80): h[x] = 0       # reta final
	for x in range(80, 84): h[x] = 7       # parede da direita
	return h


func _mapa() -> void:
	var raiz := Node3D.new()
	raiz.name = "Mapa1"

	# Ambiente: céu sem "chão marrom" no horizonte
	var ceu := ProceduralSkyMaterial.new()
	ceu.ground_horizon_color = ceu.sky_horizon_color
	ceu.ground_bottom_color = Color(0.55, 0.65, 0.78)
	var sky := Sky.new()
	sky.sky_material = ceu
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	# Névoa por profundidade: o que está longe (fundo) clareia e não se confunde com o terreno jogável
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color(0.72, 0.8, 0.9)
	env.fog_density = 1.0
	env.fog_depth_begin = 21.0
	env.fog_depth_end = 55.0
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	_add(raiz, raiz, we)

	var sol := DirectionalLight3D.new()
	sol.name = "Sol"
	sol.shadow_enabled = true
	sol.rotation_degrees = Vector3(-50, -30, 0)
	_add(raiz, raiz, sol)

	# Terreno
	var gm := GridMap.new()
	gm.name = "Terreno"
	gm.mesh_library = load("res://Scenes/World/terreno.meshlib")
	gm.cell_size = Vector3.ONE
	gm.cell_center_y = false
	gm.collision_layer = 1
	_add(raiz, raiz, gm)
	var alt := _alturas()
	for x in alt:
		var h: int = alt[x]
		if h < 0:
			continue
		for y in range(-4, h):
			var item := 1 if (y == h - 1 and h >= 3 and x % 2 == 0) else 0
			gm.set_cell_item(Vector3i(x, y, 0), item)
	# Pedras flutuantes no meio do vão de 6 (só o bloco, sem nada embaixo)
	for x in [26, 27]:
		gm.set_cell_item(Vector3i(x, 0, 0), 0)

	# Plataformas flutuantes (cenas instanciadas)
	var plats := Node3D.new()
	plats.name = "Plataformas"
	_add(raiz, raiz, plats)
	# Alturas pensadas para um pulo de ~3,3 m e cápsula de 1,3 m: dá para passar por baixo sem bater
	_instancia(raiz, plats, "plataforma_4x2", Vector3(37, 3, 0))
	_instancia(raiz, plats, "plataforma_4x2", Vector3(20, 2, 0))
	_instancia(raiz, plats, "plataforma_6x2", Vector3(52.5, 6, 0))

	# Cenário de fundo (só visual, Z negativo): torres de blocos sem colisão + pilares
	var cen := Node3D.new()
	cen.name = "Cenario"
	_add(raiz, raiz, cen)
	var fundo := GridMap.new()
	fundo.name = "TorresDoFundo"
	fundo.mesh_library = gm.mesh_library
	fundo.cell_size = Vector3.ONE
	fundo.cell_center_y = false
	fundo.collision_layer = 0
	fundo.collision_mask = 0
	_add(raiz, cen, fundo)
	var x0 := -10
	var k := 0
	while x0 < 95:
		var largura := 2 + k % 3
		var altura := 2 + (k * 5) % 7
		var z := -12 - (k * 3) % 9
		for dx in largura:
			for y in range(-6, altura):
				var item := 1 if (y == altura - 1 and dx == 0) else 0
				fundo.set_cell_item(Vector3i(x0 + dx, y, z), item)
		x0 += largura + 3 + (k * 7) % 4
		k += 1
	for f in [["pilar", Vector3(6, -4, -5)], ["pilar_baixo", Vector3(36, -4, -5)], ["pilar", Vector3(66, -4, -5)]]:
		_instancia(raiz, cen, f[0], f[1])

	var spawn := Marker3D.new()
	spawn.name = "SpawnPoint"
	spawn.position = Vector3(2, 0, 0)
	_add(raiz, raiz, spawn)

	var jogador: Node3D = load("res://Scenes/Player/player.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	jogador.position = spawn.position
	_add(raiz, raiz, jogador)

	# Câmera fixa enquadrando a área inicial (a câmera que segue vem na Aula 3.2)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.fov = 35
	cam.position = Vector3(8, 2.5, 18)
	cam.current = true
	_add(raiz, raiz, cam)

	_salvar_cena(raiz, "res://Scenes/World/mapa_1.tscn")


# ---------------- utilitários ----------------

func _add(owner_node: Node, pai: Node, filho: Node) -> void:
	pai.add_child(filho)
	filho.owner = owner_node


func _instancia(raiz: Node, pai: Node, prop: String, pos: Vector3) -> void:
	var n: Node3D = load("res://Scenes/Props/%s.tscn" % prop).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	n.position = pos
	var base := prop.to_pascal_case()
	var i := 1
	while pai.has_node(NodePath(base + str(i))):
		i += 1
	n.name = base + str(i)
	_add(raiz, pai, n)


func _mesh(caminho: String) -> Mesh:
	var n: Node = load(caminho).instantiate()
	var m: Mesh = n.find_children("*", "MeshInstance3D", true, false)[0].mesh
	n.free()
	return m


func _aabb(raiz: Node3D) -> AABB:
	var caixa := AABB()
	var primeiro := true
	for mi in raiz.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var n: Node = mi
		while n != raiz:
			t = (n as Node3D).transform * t
			n = n.get_parent()
		var a: AABB = t * mi.get_aabb()
		caixa = a if primeiro else caixa.merge(a)
		primeiro = false
	return caixa


func _salvar(res: Resource, caminho: String) -> void:
	DirAccess.make_dir_recursive_absolute(caminho.get_base_dir())
	var err := ResourceSaver.save(res, caminho)
	if err != OK:
		printerr("[erro] salvar ", caminho, ": ", err)


func _salvar_cena(raiz: Node, caminho: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(raiz)
	if err != OK:
		printerr("[erro] empacotar ", caminho, ": ", err)
	_salvar(ps, caminho)
	raiz.free()
