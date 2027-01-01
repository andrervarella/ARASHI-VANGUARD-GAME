extends Node2D
# Fase genérica montada a partir de src/levels.gd: cenário, chão, plataformas, inimigos,
# dicas do tutorial, diálogos, chefe com arena, hub (Vila) com portais e Tetsu.

var level_id := "ferreiros"
var D: Dictionary
var GY := 900.0
var player: CharacterBody2D
var luke: Node2D
var hud: Control
var dlg: CanvasLayer
var cam: Camera2D
var frozen := false
var boss: Node
var arena_x0 := 0.0
var arena_x1 := 0.0
var _arena_on := false
var _boss_done := false
var _events_done := {}
var _prompts_done := {}
var _shake := 0.0
var _bg: Sprite2D
var _bg_layer: CanvasLayer
var _ui: CanvasLayer
var _toast: Label
var _banner: Label
var _interact_lbl: Label
var _interactables: Array = []   # {rect, prompt, cb}
var _safe_x := 0.0
var _luke_free := false
var _arena_walls: Array = []
var _pause: Control
var _dead := false
var _dica_arr := false
var _dica_arr_t := 0.0
var _dica_luke := false

func _ready() -> void:
	var LV = load("res://src/levels.gd")
	D = LV.L[level_id]
	GY = LV.GY
	_build_bg()
	_build_world()
	# jogador
	player = load("res://src/player.gd").new()
	player.level = self
	var start_x: float = D["inicio"]
	var cp: Dictionary = Game.data.get("cp", {})
	if cp.get("fase", "") == level_id:
		start_x = _chao_perto(float(cp["x"]))   # jogo salvo antigo: o altar pode ter mudado de lugar
	if Game.em_desafio():
		start_x = float(D["arena"][0]) + 270.0   # direto na arena
		_carm_done = true
	player.position = Vector2(start_x, GY - 2.0)
	add_child(player)
	player.died.connect(_on_player_died)
	if cp.get("fase", "") == level_id:
		player.invuln = 2.0   # recomeço na lanterna: dois segundos de respiro
	if Game.em_desafio() and int(Game.desafio["hp"]) > 0:
		player.hp = mini(Game.hp_max(), int(Game.desafio["hp"]) + 5)   # um respiro entre um demônio e outro
	_safe_x = start_x
	# eventos antes do ponto de partida já contam como vistos
	for e in D["events"]:
		if float(e[0]) < start_x - 100.0 and start_x != float(D["inicio"]):
			_events_done[e[1]] = true
	for p in D["prompts"]:
		if float(p[0]) < start_x - 100.0:
			_prompts_done[p[1]] = true
	# Luke
	_luke_free = D.get("luke_inicio", false) or (level_id == "ferreiros" and Game.seen("luke_salvo"))
	if _luke_free:
		_spawn_luke(Vector2(start_x - (120.0 if ground_at(start_x - 120.0) < 5000.0 else 40.0), GY))
	# câmera
	cam = Camera2D.new()
	cam.zoom = Vector2(1.2, 1.2)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	cam.limit_left = 0
	cam.limit_right = int(D["largura"])
	cam.limit_bottom = int(GY + 125.0)
	cam.limit_top = int(GY - 2400.0)
	cam.position = Vector2(0, -95)
	player.add_child(cam)
	cam.make_current()
	# interface
	_ui = CanvasLayer.new()
	_ui.layer = 10
	add_child(_ui)
	hud = load("res://src/hud.gd").new()
	hud.player = player
	_ui.add_child(hud)
	player.ctl = hud
	hud.pause_requested.connect(_toggle_pause)
	hud.power_cycle_requested.connect(_cycle_power)
	_toast = Game.label("", 22, Color(1, 0.92, 0.75))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_ui.add_child(_toast)
	_banner = Game.label("", 24, Color(1, 0.97, 0.9))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.modulate.a = 0.0
	_ui.add_child(_banner)
	_interact_lbl = Game.label("", 18, Color(1, 0.9, 0.6))
	_interact_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_lbl.visible = false
	add_child(_interact_lbl)
	_interact_lbl.z_index = 30
	_interact_lbl.scale = Vector2(1.0, 1.0)
	dlg = load("res://src/dialogue.gd").new()
	add_child(dlg)
	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()
	_build_vignette()
	_build_foreground()
	aplica_brilho()
	if D.has("luz") and not ("--sem-luz" in OS.get_cmdline_user_args()):   # luz HD-2D leve, USO PONTUAL (docs/LUZ_HD2D_PONTUAL.md)
		var lz: Node2D = load("res://src/luz_hd2d.gd").new()
		lz.name = "LuzHd2d"
		add_child(lz)
		lz.setup(self, D["luz"])
	if D.get("memoria", false):
		_build_memory_filter()
	Game.music(D["musica"], -9.0)
	Game.ambience(D.get("amb", ""), -20.0)
	if D.has("chefe") and not Game.data["vencidos"].has(D["chefe"]):
		_spawn_boss()
	elif D.has("chefe"):
		arena_x0 = D["arena"][0]
		arena_x1 = D["arena"][1]

# ---------------- construção ----------------
func _build_bg() -> void:
	_bg_layer = CanvasLayer.new()
	_bg_layer.layer = -10
	add_child(_bg_layer)
	_bg = Sprite2D.new()
	var p := "res://assets/bg/%s.png" % D["bg"]
	if not ResourceLoader.exists(p):
		p = "res://assets/bg/ferreiros.png"
	_bg.texture = load(p)
	_bg.centered = false
	# fundo um pouco mais escuro que os personagens: eles saltam da tela (leitura)
	_bg.modulate = Color(0.82, 0.8, 0.85)
	_bg_layer.add_child(_bg)
	var mv := ShaderMaterial.new()
	mv.shader = load("res://src/ceu_vivo.gdshader")
	_bg.material = mv
	var PM = load("res://src/plano_meio.gd")
	if PM.tem(level_id) and not OS.get_cmdline_user_args().has("--sem-meio"):
		_meio = PM.new()
		add_child(_meio)
		_meio.setup(self)
	_luzes = load("res://src/luzes.gd").new()
	add_child(_luzes)
	aplica_efeitos()

# (v0.44) plano do meio, luz dos poderes e arena que muda
var _meio: Node2D
var _luzes: Node2D
var _viva: Node2D
func luz(quem: Node2D, cor: Color, raio := 260.0, energia := 0.8, dur := 0.6, desl := Vector2(0, -80)) -> void:
	if _luzes:
		_luzes.acende(quem, cor, raio, energia, dur, desl)

func aplica_efeitos() -> void:
	# onde já há luz de fogo (luz_hd2d), ela cuida das chamas pintadas
	(_bg.material as ShaderMaterial).set_shader_parameter("pulso", 0.0 if D.has("luz") or Game.leve() else 0.16)
	if Game.leve() and _luzes:
		_luzes.apaga()

func _ve_arena() -> void:
	if boss == null or not is_instance_valid(boss) or _viva != null or not _arena_on:
		return
	var f = boss.get("phase")
	if f == null or int(f) < 2 or boss.get("dead") or boss.get("finalizando") == true:
		return
	var AV = load("res://src/arena_viva.gd")
	if not AV.T.has(D.get("chefe", "")):
		return
	_viva = AV.new()
	add_child(_viva)
	_viva.setup(self, D["chefe"])

# (v0.42) correção de cor sutil por fase (campo "cor" em levels.gd): [alto da tela, chão]. Fica abaixo dos botões e textos.
var _cor_mat: ShaderMaterial
func _build_cor(l: CanvasLayer) -> void:
	if not D.has("cor"):
		return
	var cr := ColorRect.new()
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cor_mat = ShaderMaterial.new()
	_cor_mat.shader = load("res://src/cor_fase.gdshader")
	_cor_mat.set_shader_parameter("alto", D["cor"][0])
	_cor_mat.set_shader_parameter("baixo", D["cor"][1])
	cr.material = _cor_mat
	l.add_child(cr)

# a cor acompanha a situação: aperta na luta com o chefe e alivia na vitória
func _muda_cor(alto: Color, baixo: Color, dur: float) -> void:
	if _cor_mat == null:
		return
	var a0: Color = _cor_mat.get_shader_parameter("alto")
	var b0: Color = _cor_mat.get_shader_parameter("baixo")
	create_tween().tween_method(func(k: float):
		_cor_mat.set_shader_parameter("alto", a0.lerp(alto, k))
		_cor_mat.set_shader_parameter("baixo", b0.lerp(baixo, k)), 0.0, 1.0, dur)

# (v0.43) leitura no celular: o mundo (Ren, inimigos, chão) clareia mais que o fundo pintado
func aplica_brilho() -> void:
	var b: float = Game.BRILHOS[Game.brilho]
	modulate = Color(b, b, b)
	var f := 1.0 + (b - 1.0) * 0.55
	_bg.modulate = Color(0.82 * f, 0.8 * f, 0.85 * f)
	if _cela_mirror:
		_cela_mirror.modulate = _bg.modulate

func _build_vignette() -> void:
	var l := CanvasLayer.new()
	l.layer = 1
	add_child(l)
	_build_cor(l)
	var tr := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.45)
	gt.fill_to = Vector2(1.05, 1.05)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, 0.36))   # (v0.43) era 0,55: no sol as bordas viravam um borrão
	gt.gradient = g
	tr.texture = gt
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	l.add_child(tr)
	# partículas de clima presas à câmera
	var pt := CPUParticles2D.new()
	pt.amount = 60
	pt.lifetime = 4.0
	pt.preprocess = 4.0
	pt.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pt.emission_rect_extents = Vector2(1300, 20)
	pt.z_index = 25
	match D.get("particulas", ""):
		"brasas":
			pt.position = Vector2(0, 700)
			pt.direction = Vector2(0.2, -1)
			pt.gravity = Vector2(20, -40)
			pt.initial_velocity_min = 60
			pt.initial_velocity_max = 160
			pt.scale_amount_min = 3
			pt.scale_amount_max = 7
			pt.color = Color(1, 0.55, 0.15, 0.85)
		"petalas":
			pt.position = Vector2(0, -700)
			pt.direction = Vector2(0.5, 1)
			pt.gravity = Vector2(25, 40)
			pt.initial_velocity_min = 40
			pt.initial_velocity_max = 90
			pt.angular_velocity_min = -90
			pt.angular_velocity_max = 90
			pt.scale_amount_min = 5
			pt.scale_amount_max = 9
			pt.color = Color(0.85, 0.1, 0.2, 0.85)
		"incenso":
			pt.amount = 24
			pt.position = Vector2(0, 600)
			pt.direction = Vector2(0, -1)
			pt.gravity = Vector2(10, -20)
			pt.initial_velocity_min = 20
			pt.initial_velocity_max = 50
			pt.scale_amount_min = 18
			pt.scale_amount_max = 40
			pt.color = Color(0.6, 0.35, 0.75, 0.10)
		"nevoa_violeta":
			# a névoa da apatia rasteja pelo chão do mosteiro
			pt.amount = 30
			pt.position = Vector2(0, 820)
			pt.direction = Vector2(1, -0.15)
			pt.gravity = Vector2(14, -6)
			pt.initial_velocity_min = 10
			pt.initial_velocity_max = 30
			pt.scale_amount_min = 30
			pt.scale_amount_max = 60
			pt.color = Color(0.55, 0.4, 0.8, 0.08)
		"chuva":
			pt.amount = 140
			pt.lifetime = 1.2
			pt.preprocess = 1.2
			pt.position = Vector2(0, -700)
			pt.direction = Vector2(-0.15, 1)
			pt.spread = 2
			pt.initial_velocity_min = 1100
			pt.initial_velocity_max = 1300
			pt.scale_amount_min = 2
			pt.scale_amount_max = 3
			pt.color = Color(0.7, 0.75, 0.9, 0.35)
		_:
			pt.emitting = false
	cam.add_child(pt)

func _static_rect(x: float, y: float, w: float, h: float, layer_bits: int, one_way := false) -> StaticBody2D:
	var sb := StaticBody2D.new()
	sb.collision_layer = layer_bits
	sb.collision_mask = 0
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(w, h)
	cs.shape = rs
	cs.position = Vector2(x + w / 2.0, y + h / 2.0)
	cs.one_way_collision = one_way
	sb.add_child(cs)
	add_child(sb)
	return sb

func _build_world() -> void:
	for g in D["ground"]:
		_static_rect(g[0], GY, g[1] - g[0], 800.0, 1)
	for p in D["plats"]:
		_static_rect(p[0], GY - p[1], p[2], 22.0, 4, true)
	for b in D["blocks"]:
		_static_rect(b[0], GY - b[1], b[2], b[3], 1)
	# paredes das bordas
	_static_rect(-100.0, GY - 3000.0, 100.0, 4000.0, 1)
	_static_rect(D["largura"], GY - 3000.0, 100.0, 4000.0, 1)
	for b in D["breakables"]:
		if Game.seen("quebrado_%s_%s" % [level_id, b[4]]):
			continue
		var br = load("res://src/breakable.gd").new()
		br.kind = b[3]
		br.id = b[4]
		br.size = Vector2(b[1], b[2])
		br.position = Vector2(b[0], GY - (float(b[5]) if b.size() > 5 else 0.0))
		br.level = self
		br.broken.connect(_on_broken)
		add_child(br)

	# arranjos feitos à mão, sorteados a cada visita (variação controlada; chefe nunca varia)
	var foes: Array = D["foes"]
	var arr: Array = D.get("arranjos", [])
	if not arr.is_empty():
		var ua := OS.get_cmdline_user_args()
		var ix := randi() % arr.size()
		if ua.has("--arranjo"):
			ix = int(ua[ua.find("--arranjo") + 1]) % arr.size()
		foes = arr[ix]
	var liberta: bool = D.has("chefe") and Game.data["vencidos"].has(D["chefe"])
	if Game.em_desafio():
		foes = []
	var k := 0
	for f in foes:
		k += 1
		# a zona de emboscada começa vazia: os inimigos dela chegam juntos
		var in_amb := false
		for a in D.get("emboscadas", []):
			if not liberta and float(f[1]) > a["x0"] and float(f[1]) < a["x1"]:
				in_amb = true
		if in_amb:
			continue
		# o mundo reage: sem o demônio, metade das tropas se dispersou
		if liberta and k % 2 == 0:
			continue
		var y: float = GY - (float(f[2]) if f.size() > 2 else 0.0) - 2.0
		var e = spawn_enemy(f[0], f[1], y, f[3] if f.size() > 3 else "")
		if liberta:
			e.hp = maxi(1, e.hp - 1)
			e.hp_max = e.hp
	for pk in D["pickups"]:
		spawn_pickup(pk[2], Vector2(pk[0], GY - pk[1] - 50.0))
	for a in D.get("altares", []):
		_add_altar(a)
	# terras 3 e 4: névoa e sinos (Wu), baús da cobiça (Kairen), aliado artesão
	if D.has("nevoas") or D.has("baus") or D.has("aliado") or D.has("espelhos") or D.has("lanternas") or D.has("estandartes"):
		terra = load("res://src/terra.gd").new()
		add_child(terra)
		terra.setup(self)
	if D.has("brinca") and not Game.em_desafio():
		brinca = load("res://src/brinca.gd").new()
		add_child(brinca)
		brinca.setup(self)
	# hub
	for n in D.get("npcs", []):
		if n[0] == "tetsu" and Game.seen("tetsu_morte"):
			# v0.18.3: o túmulo fica ao lado da forja, na ponta do acampamento, fora do caminho das portas
			_add_tumulo(float(D.get("tumulo_x", n[1])))
		else:
			_add_npc(n[0], n[1])
	if D.get("hub", false):
		_spawn_refugees()
		_poe_conquistas()
	if D.has("fogueira"):
		_setup_fogueira(D["fogueira"])
	for d in D.get("portas", []):
		_add_door(d)
	if level_id == "ferreiros" and not Game.seen("luke_salvo"):
		_setup_prologue()
	if D.get("escolha", false):
		_setup_escolha()
	if level_id == "masmorra":
		_setup_masmorra()

var _luke_caged := Vector2.ZERO
var terra: Node2D = null
var brinca: Node2D = null   # (v0.43) a brincadeira própria da fase

# névoa da apatia criada em luta (Wu, monge do sino)
func add_fog(x0: float, x1: float, life: float) -> void:
	if terra == null:
		terra = load("res://src/terra.gd").new()
		add_child(terra)
		terra.setup(self)
	terra.add_fog(x0, x1, life)

func spawn_enemy(kind: String, x: float, y: float, variant := "") -> Node:
	var e = load("res://src/enemy.gd").new()
	e.kind = kind
	e.variant = variant
	e.level = self
	e.position = Vector2(x, y)
	add_child(e)
	Game.ajustar_vida(e)
	return e

func spawn_pickup(kind: String, pos: Vector2) -> void:
	if kind == "vida":
		var key := "frag_%s_%d" % [level_id, int(pos.x)]
		if Game.seen(key):
			return
	var p = load("res://src/pickup.gd").new()
	p.kind = kind
	p.level = self
	p.position = pos
	add_child(p)

func _spawn_luke(pos: Vector2) -> void:
	luke = load("res://src/luke.gd").new()
	luke.level = self
	luke.position = pos
	luke.target = player
	add_child(luke)

func _spawn_boss() -> void:
	arena_x0 = D["arena"][0]
	arena_x1 = D["arena"][1]
	if Game.data["vencidos"].has(D["chefe"]) or Game.seen(String(D["chefe"]) + "_vencido"):
		return
	var scr := "res://src/boss_%s.gd" % D["chefe"]
	boss = load(scr).new()
	boss.level = self
	boss.facing = -1
	boss.position = Vector2(arena_x1 - 320.0, GY - 2.0)
	add_child(boss)
	Game.ajustar_vida(boss)
	boss.defeated.connect(_on_boss_defeated)

# altura em que um bicho pequeno pisa: chão ou o topo dos blocos apoiados nele (999xx = abismo)
func piso_em(x: float) -> float:
	var y := ground_at(x)
	if y > 5000.0:
		return y
	for b in D["blocks"]:
		if x >= b[0] and x <= b[0] + b[2] and float(b[1]) - float(b[3]) < 10.0 and float(b[1]) <= 170.0:
			y = minf(y, GY - float(b[1]))
	return y

func ground_at(x: float) -> float:
	for g in D["ground"]:
		if x >= g[0] and x <= g[1]:
			return GY
	return 99999.0

# ---------------- hub ----------------
func _add_npc(who: String, x: float) -> void:
	var n := Node2D.new()
	n.position = Vector2(x, GY)
	add_child(n)
	var p := "res://assets/sprites/%s/%s.json" % [who, who]
	if FileAccess.file_exists(p):
		var s = load("res://src/actor_sprite.gd").new()
		s.setup(who)
		n.add_child(s)
		s.play_anim("idle")
		s.set_facing(1)
	_interactables.append({"rect": Rect2(x - 120, GY - 200, 240, 200), "prompt": "ESPADA: falar", "cb": _talk_tetsu, "pos": Vector2(x, GY - 190)})

var _refugees: Array = []   # [x, textura, flip]
func _spawn_refugees() -> void:
	var R: Dictionary = load("res://src/levels.gd").RESGATE
	var lst: Array = Game.data.get("resgatados", [])
	var xs := [400.0, 530.0, 660.0, 1120.0, 1250.0, 1380.0, 4880.0, 5010.0, 280.0]
	var i := 0
	for key in lst:
		if i >= xs.size():
			break
		var parts := String(key).split(":")
		var info: Dictionary = R.get(parts[0], {})
		var falas: Array = info.get("falas", [])
		var idx := int(parts[1].replace("jaula_", "")) - 1
		var fala: String = falas[idx] if idx >= 0 and idx < falas.size() else "Obrigado, ferreiro."
		var x: float = xs[i]
		# no refúgio eles estão em paz: poses paradas (não correndo)
		var pk := prisoner_kind(String(key))
		if pk != "":
			var v := _villager(pk, Vector2(x, GY + 2.0), -1 if i % 3 == 0 else 1, "idle")
			if i % 3 == 1:
				# alguns andam devagar pelo acampamento
				var tw := create_tween().set_loops()
				tw.tween_callback(func(): v.play_anim("walk", true, 0.8); v.set_facing(1))
				tw.tween_property(v, "position:x", x + 70.0, 2.2)
				tw.tween_callback(func(): v.play_anim("idle"))
				tw.tween_interval(1.5)
				tw.tween_callback(func(): v.play_anim("walk", true, 0.8); v.set_facing(-1))
				tw.tween_property(v, "position:x", x, 2.2)
				tw.tween_callback(func(): v.play_anim("idle"))
				tw.tween_interval(1.5)
		_interactables.append({"rect": Rect2(x - 70, GY - 170, 140, 170), "prompt": "ESPADA: ouvir", "cb": func(): _ouve(String(key), fala), "pos": Vector2(x, GY - 170)})
		i += 1
	if lst.size() > 0 and int(Game.data.get("refugio_visto", 0)) < lst.size():
		Game.data["refugio_visto"] = lst.size()
		call_deferred("banner", tr("O Refúgio cresce: %d almas libertas.") % lst.size())

# (v0.43) primeiro ele conta a própria história; depois comenta o que o jogador andou fazendo
func _ouve(key: String, fala: String) -> void:
	if not Game.seen("ouviu_" + key):
		Game.mark("ouviu_" + key)
		Game.save()
		banner(fala)
		return
	for c in load("res://src/levels.gd").COMENTARIOS:
		if Game.seen("coment_" + c[0]) or not _vale(c[0]):
			continue
		Game.mark("coment_" + c[0])
		Game.save()
		banner(c[1])
		return
	banner(fala)

func _vale(cond: String) -> bool:
	var p := cond.split(":")
	match p[0]:
		"finais": return int(Game.data.get("finais_perfeitos", 0)) >= int(p[1])
		"fraq": return (Game.data.get("fraquezas", []) as Array).size() >= int(p[1])
		"fam": return Game.familia_ativa(p[1])
		"item": return Game.has_item(p[1])
		"quedas": return int(Game.data.get("quedas", 0)) >= int(p[1])
		"venc": return Game.data["vencidos"].size() >= int(p[1])
	return false

# (v0.43) cada demônio vencido deixa uma coisa da terra dele no Refúgio
func _poe_conquistas() -> void:
	var C: Dictionary = load("res://src/levels.gd").CONQUISTADO
	for b in Game.data["vencidos"]:
		if not C.has(b):
			continue
		var c: Array = C[b]
		_trofeus.append(c)
		var x := float(c[1])
		_interactables.append({"rect": Rect2(x - 70, GY - 200, 140, 200), "prompt": "ESPADA: olhar", "cb": func(): banner(c[3]), "pos": Vector2(x, GY - float(c[2]) - 24.0)})

var _trofeus: Array = []
func _draw_trofeus() -> void:
	for c in _trofeus:
		var t := prop(c[0])
		if t == null:
			continue
		var h := float(c[2])
		var w := h * t.get_width() / float(t.get_height())
		_shadow(Vector2(c[1], GY), w * 0.8)
		draw_texture_rect(t, Rect2(float(c[1]) - w * 0.5, GY - h + 4.0, w, h), false, Color(0.9, 0.87, 0.88))

# ---------------- v0.43: a última noite (fogueira, carinho no Luke) ----------------
var _carinhos := 0
var _sentado := false
func _setup_fogueira(x: float) -> void:
	_interactables.append({"rect": Rect2(x - 170, GY - 200, 340, 200), "prompt": "ESPADA: sentar com o Luke", "cb": func(): _senta(x), "pos": Vector2(x, GY - 190)})

func _senta(x: float) -> void:
	if _sentado:
		return
	_sentado = true
	_interactables.clear()
	frozen = true
	player.locked = true
	hud.release_all()
	hud.show_controls = false
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(x - 95.0, GY - 2.0)
	player.facing = 1
	player.spr.set_facing(1)
	player.pose("crouch")
	luke.target = null
	luke.spr.play_anim("run", true, 1.0)
	luke.spr.set_facing(-1)
	var tw := create_tween()
	tw.tween_property(luke, "global_position", Vector2(x - 38.0, GY), 0.7)
	await tw.finished
	luke.spr.play_anim("idle")
	await _fala_sentado("vigilia_1")
	await _carinho()
	await _fala_sentado("vigilia_2")
	await _carinho()
	await _fala_sentado("vigilia_3")
	Game.stop_music()
	await get_tree().create_timer(1.6).timeout
	Game.advance("vigilia")

func _fala_sentado(id: String) -> void:
	await say(id)
	frozen = true
	player.locked = true
	hud.show_controls = false
	player.pose("crouch")

# espera um toque (ou 6 s): o Luke encosta, e o fogo sobe um pouco
func _carinho() -> void:
	banner("ESPADA: fazer carinho no Luke")
	hud.show_controls = true
	var t := 0.0
	while t < 6.0 and not hud.attack_pressed:
		await get_tree().process_frame
		t += get_process_delta_time()
	hud.show_controls = false
	_carinhos += 1
	Game.sfx("bark", -12.0)
	Game.vibra(30)
	var y0 := luke.position.y
	var tw := create_tween()
	for i in range(3):
		tw.tween_property(luke, "position:y", y0 - 8.0, 0.09)
		tw.tween_property(luke, "position:y", y0, 0.11)
	for i in range(3):
		load("res://src/fx.gd").spawn(self, "text", luke.global_position + Vector2(-20.0 + i * 20.0, -70.0 - i * 10.0), {"txt": "♥", "col": Color(1, 0.5, 0.55), "life": 1.1 + i * 0.2})
	await get_tree().create_timer(1.3).timeout

func _draw_fogueira(x: float) -> void:
	var FS = load("res://src/fxsprite.gd")
	var t := Time.get_ticks_msec() * 0.001
	draw_circle(Vector2(x, GY - 30.0), 170.0 + 6.0 * sin(t * 7.0), Color(1, 0.55, 0.2, 0.05))
	draw_circle(Vector2(x, GY - 30.0), 100.0 + 5.0 * sin(t * 9.0), Color(1, 0.6, 0.25, 0.08))
	for l in [[-34.0, -3.0, 30.0, -12.0], [34.0, -3.0, -28.0, -12.0], [-24.0, -1.0, 26.0, -3.0]]:
		draw_line(Vector2(x + l[0], GY + l[1]), Vector2(x + l[2], GY + l[3]), Color(0.10, 0.05, 0.03), 13.0)
		draw_line(Vector2(x + l[0], GY + l[1] - 1.0), Vector2(x + l[2], GY + l[3] - 1.0), Color(0.36, 0.2, 0.11), 8.0)
	var m: Array = FS.SHEETS["onda_brasa"]
	for i in range(3):
		var n := (int(t * 11.0) + i * 3) % int(m[3])
		FS.draw_sheet(self, "onda_brasa", Rect2((n % int(m[2])) * m[0], (n / int(m[2])) * m[1], m[0], m[1]), Vector2(x - 12.0 + i * 12.0, GY - 8.0), 1.7 - absf(i - 1) * 0.5, false)

func _talk_tetsu() -> void:
	var v: Array = Game.data["vencidos"]
	var id := "tetsu_1"
	if not Game.seen("tetsu_1"):
		id = "tetsu_1"
	elif v.has("xui") and not Game.seen("tetsu_3"):
		id = "tetsu_3"
	elif v.has("wu") and not Game.seen("tetsu_wu"):
		id = "tetsu_wu"
	elif v.has("kairen") and not Game.seen("tetsu_kairen"):
		id = "tetsu_kairen"
	elif v.has("xui") and v.size() < 4:
		id = "tetsu_r3"
	elif v.has("xui"):
		id = "tetsu_3"
	elif v.has("baku"):
		id = "tetsu_2" if not Game.seen("tetsu_2") else "tetsu_r2"
	else:
		id = "tetsu_r1"
	# já ouviu o essencial? então o mestre conta uma lenda ("perguntar mais")
	if Game.seen(id) and id != "tetsu_1":
		var n := int(Game.data.get("lenda", 0))
		Game.data["lenda"] = n + 1
		id = "tetsu_lenda_%d" % (n % 3 + 1)
	Game.mark(id)
	Game.save()
	say(id)

func _add_door(d: Array) -> void:
	var x: float = d[0]
	_doors.append(d)
	_interactables.append({"rect": Rect2(x - 110, GY - 300, 220, 300), "prompt": "ESPADA: entrar", "cb": func(): _enter_door(d), "pos": Vector2(x, GY - 250)})

var _doors: Array = []

func _door_state(d: Array) -> String:
	var target: String = d[1]
	if target == "":
		return "breve"
	var boss_of := {"torii": "baku", "palacio": "xui", "mosteiro": "wu", "porto": "kairen", "laminas": "mei", "zafir": "shuyin", "luaroxa": "seiran", "fortaleza": "shin"}
	if Game.data["vencidos"].has(boss_of.get(target, "")) or (target == "fortaleza" and Game.seen("shin_vencido")):
		return "vencido"
	if target == "fortaleza" and Game.data["vencidos"].size() < 7:
		return "selado"
	if target == "torii" and not Game.seen("tetsu_1"):
		return "selado"
	if target == "palacio" and not Game.data["vencidos"].has("baku"):
		return "selado"
	# terras 3 e 4 (ordem livre entre elas): abrem depois de Baku e Xui
	if target in ["laminas", "zafir", "luaroxa"] and not Game.seen("tetsu_morte"):
		return "selado"
	if target in ["mosteiro", "porto"] and not (Game.data["vencidos"].has("baku") and Game.data["vencidos"].has("xui")):
		return "selado"
	return "aberto"

func _enter_door(d: Array) -> void:
	match _door_state(d):
		"breve": toast(tr("%s — em breve.") % tr(d[2]))
		"selado":
			if d[1] == "torii":
				toast("Fale primeiro com o mestre Tetsu.")
			elif d[1] in ["laminas", "zafir", "luaroxa"]:
				toast("Este caminho ainda está selado. Liberte primeiro as terras de Wu e Kairen.")
			elif d[1] == "fortaleza":
				toast("A fortaleza só se abre para quem carrega os sete selos.")
			elif d[1] in ["mosteiro", "porto"]:
				toast("Este caminho ainda está selado. Liberte primeiro as terras de Baku e Xui.")
			else:
				toast("Este caminho ainda está selado. Derrote Baku primeiro.")
		"vencido":
			Game.sfx("ui_ok")
			frozen = true
			Game.data["cp"] = {}
			Game.save()
			toast(tr("Revisitando %s...") % tr(d[2]))
			Game.goto("level", d[1])
		"aberto":
			Game.sfx("ui_ok")
			frozen = true
			Game.data["cp"] = {}
			Game.data["etapa"] = d[1]
			Game.save()
			Game.goto("level", d[1])

func try_interact() -> bool:
	var it = _near_interactable()
	if it == null or not player.is_on_floor():
		return false
	it["cb"].call()
	return true

func _near_interactable() -> Variant:
	if player == null:
		return null
	var best: Variant = null
	var perto := 1e9
	for it in _interactables:
		if it["rect"].has_point(player.global_position + Vector2(0, -10)):
			if it.has("altar") and _inimigo_perto(it["pos"].x):
				continue   # (v0.43) com inimigo na lanterna, ESPADA é golpe; descanso só depois
			var d := absf(it["rect"].get_center().x - player.global_position.x)
			if d < perto:
				perto = d
				best = it
	return best

func _inimigo_perto(x: float) -> bool:
	for f in get_tree().get_nodes_in_group("foes"):
		if is_instance_valid(f) and not f.get("dead") and (f != boss or _arena_on) and absf(f.global_position.x - x) < 380.0:
			return true
	return false

# ---------------- desenho do mundo ----------------
var _tx := {}
func prop(name: String) -> Texture2D:
	if not _tx.has(name):
		var p := "res://assets/props/%s.png" % name
		_tx[name] = load(p) if ResourceLoader.exists(p) else null
	return _tx[name]

func _draw_ground_tex(g: Array, t: Texture2D) -> void:
	# a textura já vem espelhada (emenda sem costura); repete sem cortes
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var x: float = g[0]
	while x < g[1]:
		var w := minf(tw, g[1] - x)
		draw_texture_rect_region(t, Rect2(x, GY - 3.0, w, th), Rect2(fmod(x, tw) * 0.0, 0, w, th), D.get("tom_chao", Color.WHITE))
		x += w
	# bordas de penhasco nos dois lados do trecho
	for side in [0, 1]:
		var ex: float = g[0] if side == 0 else g[1]
		var dir := -1.0 if side == 0 else 1.0
		if (side == 0 and g[0] <= 0.0) or (side == 1 and g[1] >= float(D["largura"])):
			continue
		var pts := PackedVector2Array([Vector2(ex, GY - 6), Vector2(ex + dir * 10, GY + 30), Vector2(ex + dir * 4, GY + 70), Vector2(ex + dir * 16, GY + 120), Vector2(ex + dir * 8, GY + 200), Vector2(ex - dir * 30, GY + 200), Vector2(ex - dir * 30, GY - 6)])
		draw_colored_polygon(pts, D["chao"].darkened(0.35))
		draw_polyline(PackedVector2Array([Vector2(ex, GY - 6), Vector2(ex + dir * 10, GY + 30), Vector2(ex + dir * 4, GY + 70), Vector2(ex + dir * 16, GY + 120), Vector2(ex + dir * 8, GY + 200)]), D["borda"].darkened(0.2), 4.0)

# (v0.43) abismo entre trechos de chão: preto de verdade logo abaixo do piso, com a beirada acesa.
# Antes o chão pintado do fundo aparecia dentro do buraco e ele parecia piso. No Porto é água.
func _draw_pits() -> void:
	var gs: Array = D["ground"]
	var tt := Time.get_ticks_msec() * 0.001
	var agua: bool = level_id == "porto"
	for i in range(gs.size() - 1):
		var x0: float = gs[i][1]
		var x1: float = gs[i + 1][0]
		var w := x1 - x0
		if agua:
			draw_rect(Rect2(x0, GY - 4.0, w, 40.0), Color(0.01, 0.03, 0.05, 0.72))
			draw_rect(Rect2(x0, GY + 30.0, w, 400.0), Color(0.03, 0.10, 0.14))
			for k in range(5):
				draw_rect(Rect2(x0, GY + 62.0 + k * 34.0, w, 400.0), Color(0.0, 0.02, 0.04, 0.32))
			var pts := PackedVector2Array()
			var x := x0
			while x <= x1:
				pts.append(Vector2(x, GY + 31.0 + sin(x * 0.045 + tt * 2.0) * 4.0))
				x += 14.0
			pts.append(Vector2(x1, GY + 31.0))
			draw_polyline(pts, Color(0.6, 0.85, 0.95, 0.75), 3.5)
			for k in range(int(w / 60.0)):
				var rx := x0 + fmod(k * 97.0 + tt * (10.0 + k % 3 * 7.0), w - 40.0)
				draw_line(Vector2(rx, GY + 56.0 + (k % 4) * 22.0), Vector2(rx + 34.0, GY + 56.0 + (k % 4) * 22.0), Color(0.45, 0.7, 0.8, 0.28), 2.0)
			continue
		for k in range(12):
			draw_rect(Rect2(x0, GY - 5.0 + k * 22.0, w, 22.0), Color(0.015, 0.005, 0.02, clampf(0.74 + k * 0.07, 0.0, 1.0)))
		draw_rect(Rect2(x0, GY + 259.0, w, 500.0), Color(0.015, 0.005, 0.02))
		for k in range(5):
			var fx := x0 + fmod(k * 53.0 + tt * 18.0, w)
			draw_circle(Vector2(fx, GY + 120.0 + sin(tt + k) * 8.0), 34.0, Color(0.6, 0.55, 0.7, 0.07))
		# pedrinhas soltas caindo da borda
		draw_rect(Rect2(x0 + 6, GY + 10 + fmod(tt * 60.0, 120.0), 5, 5), Color(0.3, 0.25, 0.25, 0.6))

func _draw() -> void:
	var top: Color = D["borda"]
	var fill: Color = D["chao"]
	var gt := prop("chao_" + D.get("chao_de", level_id))
	_draw_pits()
	_draw_decor()
	for g in D["ground"]:
		var r := Rect2(g[0], GY, g[1] - g[0], 800.0)
		draw_rect(r, fill)
		if gt:
			_draw_ground_fog(g)
			_draw_ground_tex(g, gt)
			draw_rect(Rect2(g[0], GY - 6.0 + gt.get_height(), g[1] - g[0], 800.0), fill.darkened(0.3))
			continue
		draw_rect(Rect2(g[0], GY, g[1] - g[0], 16.0), top)
		draw_rect(Rect2(g[0], GY + 16.0, g[1] - g[0], 6.0), top.darkened(0.45))
		var x: float = g[0]
		var i := 0
		while x < g[1]:
			var w := 70.0 + float((i * 37) % 50)
			draw_line(Vector2(x, GY + 22), Vector2(x, GY + 70), fill.darkened(0.4), 3.0)
			draw_rect(Rect2(x + 6, GY + 26, w - 12, 40), fill.lightened(0.05))
			draw_line(Vector2(x + 30, GY + 90), Vector2(x + 30, GY + 150), fill.darkened(0.35), 3.0)
			x += w
			i += 1
		# borda do abismo
		draw_rect(Rect2(g[0], GY, 6, 800), top.darkened(0.6))
		draw_rect(Rect2(g[1] - 6, GY, 6, 800), top.darkened(0.6))
	var pt := prop("plataforma_jade" if level_id == "palacio" else "plataforma")
	for p in D["plats"]:
		var r := Rect2(p[0], GY - p[1], p[2], 22.0)
		if pt:
			draw_texture_rect(pt, Rect2(r.position - Vector2(6, 2), Vector2(r.size.x + 12, pt.get_height() * (r.size.x + 12) / pt.get_width())), false)
			continue
		draw_rect(r, Color(0.33, 0.19, 0.11))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 5)), Color(0.55, 0.35, 0.2))
		draw_rect(Rect2(r.position + Vector2(0, 17), Vector2(r.size.x, 5)), Color(0.15, 0.08, 0.05))
		for k in range(int(r.size.x / 60.0)):
			draw_line(r.position + Vector2(30 + k * 60, 5), r.position + Vector2(30 + k * 60, 17), Color(0.2, 0.11, 0.07), 2.0)
		draw_line(r.position + Vector2(8, 22), r.position + Vector2(8, 60), Color(0.45, 0.35, 0.25), 3.0)
		draw_line(r.position + Vector2(r.size.x - 8, 22), r.position + Vector2(r.size.x - 8, 60), Color(0.45, 0.35, 0.25), 3.0)
	_draw_trofeus()
	if D.has("fogueira"):
		_draw_fogueira(D["fogueira"])
	_draw_rachas()
	_draw_actor_shadows()
	for rf in _refugees:
		var tx: Texture2D = rf[1]
		if tx:
			var hh := 135.0
			var ww := tx.get_width() * 135.0 / float(tx.get_height())
			_shadow(Vector2(rf[0], GY), ww * 0.8)
			draw_texture_rect(tx, Rect2(rf[0] - ww / 2.0, GY - hh + 2.0, ww, hh), false)
	for b in D["blocks"]:
		_draw_block(Rect2(b[0], GY - b[1], b[2], b[3]), b[4])
	var at := prop("altar")
	if at:
		for x in _altares:
			# lanterna de pedra na escala do Ren (~150 px), apoiada no chão
			var ah := 172.0
			var aw := ah * float(at.get_width()) / float(at.get_height())
			_shadow(Vector2(x, GY), aw * 0.9)
			draw_texture_rect(at, Rect2(x - aw / 2.0, GY - ah + 3.0, aw, ah), false)
			draw_circle(Vector2(x, GY - ah * 0.5), 46.0 + 4.0 * sin(Time.get_ticks_msec() * 0.003), Color(1, 0.7, 0.3, 0.08))
	for d in _doors:
		_draw_door(d)
	if D.has("portao_x"):
		var gx: float = D["portao_x"]
		var gtx := prop("portao_aberto" if _gate_open and prop("portao_aberto") else "portao")
		var glow := _gate_glow
		if gtx:
			# (v0.33) portão japonês com muro dos dois lados até sumir atrás das barracas; nada de corte reto
			var ph := 460.0
			var pw := ph * gtx.get_width() / float(gtx.get_height())
			var mw := pw * 40.0 / gtx.get_width()
			var my := ph * 104.0 / gtx.get_height()
			for lado in [-1, 1]:
				for q in range(5):
					var src := Rect2(1, 104, 40, gtx.get_height() - 113)
					var mx: float = gx + lado * (pw * 0.5 + mw * (q + 0.5)) - lado * 4.0 * (q + 1)
					draw_texture_rect_region(gtx, Rect2(mx - mw * 0.5, GY - ph + 8 + my, mw * (1.0 if (q % 2 == 0) == (lado > 0) else -1.0), ph * src.size.y / gtx.get_height()), src)
			draw_texture_rect(gtx, Rect2(gx - pw * 0.5, GY - ph + 8, pw, ph), false)
		else:
			draw_rect(Rect2(gx - 260, GY - 560, 520, 560), Color(0.12, 0.1, 0.1))
			draw_circle(Vector2(gx, GY - 300), 120.0, Color(0.5, 0.35, 0.15))
		if glow > 0.0:
			# brilho só no vão do portão, não na arte inteira
			draw_circle(Vector2(gx, GY - 160), 150.0 * glow, Color(1, 0.7, 0.4, 0.10 * glow))
			draw_rect(Rect2(gx - 112, GY - 250, 224, 250), Color(1, 0.7, 0.35, 0.05 * glow))
	if level_id == "ferreiros":
		_draw_fence()
	_draw_ghosts()
	_draw_amb_walls()
	_draw_luke_ferido()

# fachadas, barracas e lanternas: plano do meio, um pouco mais escuras para não confundir com o caminho
func _draw_decor() -> void:
	for d in D.get("decor", []):
		var t := prop(d[0])
		if t == null:
			continue
		var h := float(d[2])
		var w := h * float(t.get_width()) / float(t.get_height())
		var x := float(d[1])
		_shadow(Vector2(x, GY), w * 0.8)
		var bal := balanco(x)
		if absf(bal) > 0.01:
			# o que é leve balança com a pancada (o pé fica no chão)
			var am: float = {"casa": 0.004, "forja": 0.004, "santuario_quebrado": 0.006}.get(d[0], 0.035)
			draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-bal * am, 1), Vector2(x, GY + 4.0)))
			draw_texture_rect(t, Rect2(-w / 2.0, -h, w, h), false, Color(0.78, 0.74, 0.78))
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect(t, Rect2(x - w / 2.0, GY - h + 4.0, w, h), false, Color(0.78, 0.74, 0.78))

func _shadow(c: Vector2, w: float, a_ := 0.38) -> void:
	var pts := PackedVector2Array()
	for i in range(18):
		var a := TAU * i / 18.0
		pts.append(c + Vector2(cos(a) * w * 0.5, sin(a) * 7.0))
	draw_colored_polygon(pts, Color(0, 0, 0, a_))

# sombra sob quem está no chão (Ren, Luke, inimigos)
func _draw_actor_shadows() -> void:
	var list: Array = []
	if player:
		list.append([player, 70.0])
	if luke and is_instance_valid(luke):
		list.append([luke, 52.0])
	for f in get_tree().get_nodes_in_group("foes"):
		if not f.get("dead") and (f.get("uses_gravity") or not f.get("is_boss")):
			list.append([f, float(f.get("w")) * 1.4])   # (v0.42) o espírito que flutua também marca o chão
	for q in get_tree().get_nodes_in_group("queda"):
		list.append([q, 90.0 * q.modulate.a])
	for it in list:
		var n: Node2D = it[0]
		var p := n.global_position
		# acha o chão logo abaixo (chão principal ou plataforma)
		var fy := GY
		for pl in D["plats"]:
			var py := GY - float(pl[1])
			if p.x >= pl[0] and p.x <= pl[0] + pl[2] and p.y <= py + 4.0 and py - p.y < 260.0:
				fy = py
				break
		var on_ground := false
		for g in D["ground"]:
			if p.x >= g[0] and p.x <= g[1]:
				on_ground = true
		if fy == GY and not on_ground:
			continue
		var h := clampf(fy - p.y, 0.0, 260.0)
		var k := 1.0 - h / 300.0
		# (v0.42) no ar a sombra encolhe e clareia; no pouso ela abre por um instante e assenta
		var ag := Time.get_ticks_msec()
		if h > 24.0:
			n.set_meta("_no_ar", true)
		elif h < 6.0 and n.has_meta("_no_ar"):
			n.remove_meta("_no_ar")
			n.set_meta("_pouso", ag)
		var pq := 1.0 - clampf(float(ag - int(n.get_meta("_pouso", -9999))) / 140.0, 0.0, 1.0)
		_shadow(Vector2(p.x, fy + 1.0), float(it[1]) * k * (1.0 + 0.28 * pq), 0.38 * (0.35 + 0.65 * k))

# faixa de névoa no pé do cenário: o fundo pintado "desce" até o piso
func _draw_ground_fog(g: Array) -> void:
	var c: Color = D.get("nevoa_chao", Color(0.18, 0.08, 0.14))
	var top := Color(c.r, c.g, c.b, 0.0)
	var mid := Color(c.r, c.g, c.b, 0.3)
	var pts := PackedVector2Array([Vector2(g[0], GY - 70.0), Vector2(g[1], GY - 70.0), Vector2(g[1], GY - 4.0), Vector2(g[0], GY - 4.0)])
	draw_polygon(pts, PackedColorArray([top, top, mid, mid]))

func _draw_block(r: Rect2, style: String) -> void:
	# (v0.21) obstáculo próprio de cada lugar: bloco_<fase>.png (sem pedra de floresta dentro de palácio)
	var tex_name: String = {"caixas": "caixa", "viga": "telhado", "pedra": "pedra", "mesa": "mesa"}.get(style, style)
	var t := prop(tex_name) if tex_name != "" else null
	if t:
		# sombra de contato: tudo assenta no chão
		_shadow(Vector2(r.get_center().x, r.end.y), r.size.x * 0.62)
		if style == "caixas":
			# pilhas de caixas lado a lado, sem esticar a arte
			var asp := float(t.get_width()) / float(t.get_height())
			var n := maxi(1, int(round(r.size.x / (r.size.y * asp))))
			var cw := r.size.x / n
			for i in range(n):
				draw_texture_rect(t, Rect2(r.position.x + i * cw, r.position.y + 2.0, cw, r.size.y + 2.0), false)
		elif style == "viga":
			var tl := prop("toldo")
			if tl:
				# toldo em chamas sustentado por dois postes até o chão; passa-se agachado por baixo
				draw_texture_rect(tl, Rect2(r.position.x - 40, r.end.y - 67.5, r.size.x + 80, 180), false)
			else:
				draw_texture_rect(t, Rect2(r.position.x - 30, r.position.y - 40, r.size.x + 60, r.size.y + 60), false)
		elif style == "pedra":
			draw_texture_rect(t, Rect2(r.position.x - 8, r.position.y - 6, r.size.x + 16, r.size.y + 10), false)
		else:
			draw_texture_rect(t, Rect2(r.position.x - 6, r.position.y - 8, r.size.x + 12, r.size.y + 12), false)
		return
	match style:
		"caixas":
			var n := int(r.size.x / 60.0)
			for i in range(n):
				var cr := Rect2(r.position.x + i * 60.0, r.position.y, 60.0, r.size.y)
				draw_rect(cr, Color(0.36, 0.22, 0.13))
				draw_rect(cr, Color(0.12, 0.07, 0.05), false, 3.0)
				draw_line(cr.position, cr.end, Color(0.22, 0.13, 0.08), 4.0)
		"viga":
			# telhado desabado: telhas escuras em fileiras e viga em brasa embaixo
			draw_rect(r, Color(0.10, 0.07, 0.07))
			var rows := int((r.size.y - 50.0) / 34.0)
			for i in range(rows):
				var y := r.position.y + i * 34.0
				var off := 0.0 if i % 2 == 0 else 22.0
				var x := r.position.x - off
				while x < r.end.x:
					var tx0 := maxf(x, r.position.x)
					var tx1 := minf(x + 44.0, r.end.x)
					draw_rect(Rect2(tx0, y + 2, tx1 - tx0 - 3, 30), Color(0.20, 0.17, 0.19))
					draw_rect(Rect2(tx0, y + 2, tx1 - tx0 - 3, 6), Color(0.30, 0.26, 0.28))
					x += 44.0
			draw_rect(Rect2(r.position.x - 10, r.end.y - 50.0, r.size.x + 20, 40.0), Color(0.28, 0.14, 0.07))
			draw_rect(Rect2(r.position.x - 10, r.end.y - 50.0, r.size.x + 20, 8.0), Color(0.45, 0.25, 0.12))
			var glow := 0.5 + 0.3 * sin(Time.get_ticks_msec() * 0.006)
			draw_rect(Rect2(r.position.x, r.end.y - 14.0, r.size.x, 14.0), Color(1, 0.45, 0.1, glow))
			for i in range(int(r.size.x / 40.0)):
				var fx := r.position.x + 20.0 + i * 40.0
				var fh := 16.0 + 10.0 * sin(Time.get_ticks_msec() * 0.01 + i)
				draw_colored_polygon(PackedVector2Array([Vector2(fx - 10, r.end.y), Vector2(fx, r.end.y + fh), Vector2(fx + 10, r.end.y)]), Color(1, 0.6, 0.15, 0.85))
		"pedra":
			draw_rect(r, Color(0.24, 0.22, 0.25))
			draw_rect(Rect2(r.position, Vector2(r.size.x, 10)), Color(0.3, 0.42, 0.28))
			draw_rect(r, Color(0.1, 0.09, 0.11), false, 4.0)
			draw_line(r.position + Vector2(r.size.x * 0.4, 10), r.position + Vector2(r.size.x * 0.55, r.size.y), Color(0.12, 0.11, 0.13), 3.0)
		"mesa":
			draw_rect(Rect2(r.position + Vector2(10, 20), Vector2(r.size.x - 20, r.size.y - 20)), Color(0.25, 0.08, 0.08))
			draw_rect(Rect2(r.position, Vector2(r.size.x, 26)), Color(0.55, 0.42, 0.15))
			draw_rect(Rect2(r.position + Vector2(-6, 18), Vector2(r.size.x + 12, 30)), Color(0.5, 0.06, 0.1))
			for i in range(3):
				draw_circle(r.position + Vector2(30 + i * (r.size.x - 60) / 2.0, -10), 14, [Color(0.85, 0.3, 0.2), Color(0.9, 0.7, 0.2), Color(0.45, 0.7, 0.25)][i])
		_:
			draw_rect(r, Color(0.2, 0.2, 0.2))

func _draw_door(d: Array) -> void:
	var x: float = d[0]
	var st := _door_state(d)
	var red := Color(0.72, 0.08, 0.1) if st == "aberto" else (Color(0.35, 0.3, 0.3) if st == "breve" else Color(0.45, 0.35, 0.15))
	var h := 300.0
	var tt := prop("torii")
	if tt:
		var mod := Color(1, 1, 1) if st == "aberto" else (Color(0.45, 0.42, 0.45) if st in ["breve", "selado"] else Color(0.85, 0.75, 0.55))
		# torii em escala real: ~2,4× a altura do Ren
		draw_texture_rect(tt, Rect2(x - 206, GY - 360, 412, 360), false, mod)
		if st == "aberto":
			var g2 := 0.18 + 0.12 * sin(Time.get_ticks_msec() * 0.004)
			draw_rect(Rect2(x - 106, GY - 220, 212, 220), Color(0.9, 0.2, 0.25, g2))
		_door_label(d, x, h, st)
		return
	draw_rect(Rect2(x - 100, GY - h, 22, h), red)
	draw_rect(Rect2(x + 78, GY - h, 22, h), red)
	draw_rect(Rect2(x - 130, GY - h - 30, 260, 26), red)
	draw_rect(Rect2(x - 115, GY - h + 30, 230, 18), red.darkened(0.2))
	draw_rect(Rect2(x - 140, GY - h - 38, 280, 10), Color(0.1, 0.05, 0.05))
	if st == "aberto":
		var g := 0.25 + 0.15 * sin(Time.get_ticks_msec() * 0.004)
		draw_rect(Rect2(x - 78, GY - h + 48, 156, h - 48), Color(0.9, 0.2, 0.25, g))
	elif st == "breve":
		draw_line(Vector2(x - 78, GY - h + 60), Vector2(x + 78, GY - 20), Color(0.5, 0.5, 0.5, 0.8), 4.0)
		draw_line(Vector2(x + 78, GY - h + 60), Vector2(x - 78, GY - 20), Color(0.5, 0.5, 0.5, 0.8), 4.0)
	_door_label(d, x, h, st)

func _door_label(d: Array, x: float, h: float, st: String) -> void:
	var font := Game.FONT_SERIF
	var col := Color(1, 0.9, 0.7) if st == "aberto" else Color(0.75, 0.72, 0.7)
	draw_string_outline(font, Vector2(x - 160, GY - 196), tr(d[2]), HORIZONTAL_ALIGNMENT_CENTER, 320, 26, 8, Color(0, 0, 0, 0.9))
	draw_string(font, Vector2(x - 160, GY - 196), tr(d[2]), HORIZONTAL_ALIGNMENT_CENTER, 320, 26, col)
	var sub: String = tr(d[3]) + ("  ✓" if st == "vencido" else (tr("  (em breve)") if st == "breve" else (tr("  (selado)") if st == "selado" else "")))
	draw_string_outline(font, Vector2(x - 160, GY - 166), sub, HORIZONTAL_ALIGNMENT_CENTER, 320, 20, 6, Color(0, 0, 0, 0.9))
	draw_string(font, Vector2(x - 160, GY - 166), sub, HORIZONTAL_ALIGNMENT_CENTER, 320, 20, col.darkened(0.1))

# ---------------- ciclo ----------------
var _rec_log: FileAccess = null
func _gravar_log() -> void:
	# (comercial) registra por quadro: estado do chefe, posições na tela, ki do Ren
	if _rec_log == null:
		var args := OS.get_cmdline_user_args()
		_rec_log = FileAccess.open(args[args.find("--log") + 1], FileAccess.WRITE)
	var ct := get_viewport().get_canvas_transform()
	var vs := get_viewport().get_visible_rect().size
	var bs := "-"
	var bx := -1.0
	if is_instance_valid(boss):
		bs = str(boss.get("state"))
		bx = (ct * boss.global_position).x / vs.x
	var px := (ct * player.global_position).x / vs.x if is_instance_valid(player) else -1.0
	_rec_log.store_line("%d %s %.3f %.3f %.1f %s" % [Engine.get_process_frames(), bs, bx, px, player.ki if is_instance_valid(player) else 0.0, player.state if is_instance_valid(player) else "-"])
	if is_instance_valid(player):
		if player.ki < 45.0:
			player.ki = 100.0
		player.hp = maxi(player.hp, 6)

func _process(dt: float) -> void:
	if OS.get_cmdline_user_args().has("--log"):
		_gravar_log()
	if _escolha_t > 0.0:
		_process_escolha(dt)
	_update_bg()
	_ve_arena()
	_sync_cela()
	queue_redraw()
	for r in _rachas:
		r["t"] += dt
	if not _rachas.is_empty() and _rachas[0]["t"] > 5.0:
		_rachas.pop_front()
	for q in _sacudidas:
		q[3] += dt
	if not _sacudidas.is_empty() and _sacudidas[0][3] > 2.2:
		_sacudidas.pop_front()
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - 40.0 * dt)
		cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	else:
		cam.offset = Vector2.ZERO
	_update_tension(dt)
	if player == null or frozen or _dead:
		_interact_lbl.visible = false
		return
	var px := player.global_position.x
	if not _dica_arr and player.pode_arrancar() and not D.get("hub", false):
		_dica_arr_t += dt
		if _dica_arr_t > 9.0:
			_dica_arr = true
			if not Game.seen("dica_arranque"):
				Game.mark("dica_arranque")
				banner("ARRANQUE (botão do corredor): dispara para a frente, no chão ou no ar. Pule e arranque para ir mais longe.")
	if _dica_arr and not _dica_luke and luke and player.pode_arrancar() and not D.get("hub", false):
		_dica_arr_t += dt
		if _dica_arr_t > 26.0:
			_dica_luke = true
			if not Game.seen("dica_luke"):
				Game.mark("dica_luke")
				banner("LUKE (botão com o rosto dele): busca um item solto ou distrai os inimigos por perto.")
	_check_ambush(px)
	if player.is_on_floor() and ground_at(px) < 5000.0:
		_safe_x = px
	if player.global_position.y > GY + 600.0:
		_fell()
	for p in D["prompts"]:
		if not _prompts_done.has(p[1]) and px >= p[0]:
			_prompts_done[p[1]] = true
			banner(p[1])
	for e in D["events"]:
		if not _events_done.has(e[1]) and px >= e[0]:
			_events_done[e[1]] = true
			_event(e[1])
			return
	if D.has("chefe") and boss and not _arena_on and px > arena_x0 + 260.0:
		_start_arena()
	elif D.has("chefe") and boss == null and not _arena_on and px > arena_x0 + 260.0:
		_arena_on = true
		_leave_free_land()
	var it = _near_interactable()
	_interact_lbl.visible = it != null
	if it:
		_interact_lbl.text = it["prompt"]
		_interact_lbl.reset_size()
		_interact_lbl.position = it["pos"] - Vector2(_interact_lbl.size.x * 0.5, 0)

func _update_bg() -> void:
	if _bg == null or _bg.texture == null:
		return
	var vs := get_viewport().get_visible_rect().size
	var ts := _bg.texture.get_size()
	var cx := cam.get_screen_center_position().x if cam else 0.0
	var f := clampf(cx / maxf(1.0, float(D["largura"])), 0.0, 1.0)
	if D.has("bg_chao"):
		# o chão pintado no fundo fica exatamente na linha do chão jogável (mesmo ambiente)
		var gy_screen: float = (get_viewport().get_canvas_transform() * Vector2(0, GY)).y
		var fr: float = D["bg_chao"]
		var s2 := maxf(vs.x * 1.12 / ts.x, (gy_screen + 4.0) / (ts.y * fr))
		_bg.scale = Vector2(s2, s2)
		_bg.position = Vector2(-(ts.x * s2 - vs.x) * f, gy_screen - ts.y * fr * s2)
		return
	var s := maxf(vs.y * 1.08 / ts.y, vs.x * 1.12 / ts.x)
	_bg.scale = Vector2(s, s)
	var w := ts.x * s
	var hgt := ts.y * s
	_bg.position = Vector2(-(w - vs.x) * f, vs.y - hgt + (hgt - vs.y) * 0.25)

# o ponto com chão mais perto de x
func _chao_perto(x: float) -> float:
	if ground_at(x) < 5000.0:
		return x
	var best := float(D["inicio"])
	var dist := 1e9
	for g in D["ground"]:
		for bx in [float(g[0]) + 90.0, float(g[1]) - 90.0]:
			if absf(bx - x) < dist:
				dist = absf(bx - x)
				best = bx
	return best

# recua até 60 px da beira, para o lado que tem chão (não importa para onde Ren olha)
func _longe_da_beira(x: float) -> float:
	x = _chao_perto(x)
	for g in D["ground"]:
		if x >= g[0] and x <= g[1]:
			return clampf(x, float(g[0]) + minf(60.0, (g[1] - g[0]) * 0.5), float(g[1]) - minf(60.0, (g[1] - g[0]) * 0.5))
	return x

func _fell() -> void:
	player.velocity = Vector2.ZERO
	player.guarding = false
	player.take_damage(2, player.global_position.x)
	if player.hp > 0:
		player.global_position = Vector2(_longe_da_beira(_safe_x), GY - 4.0)
		player.invuln = 1.2

const IMP_FX := preload("res://src/impacto.gd")
# (v0.43) o chão racha nos golpes pesados: marcas que somem sozinhas (no máximo 6)
var _rachas: Array = []
func racha(x: float, forca := 1.0) -> void:
	if ground_at(x) > 5000.0:
		return
	var ramos := []
	for i in range(5):
		var pts := PackedVector2Array([Vector2.ZERO])
		var d := lerpf(-1.0, 1.0, i / 4.0)
		var p := Vector2.ZERO
		for j in range(4):
			p += Vector2(d * randf_range(14.0, 30.0) * forca + randf_range(-5, 5), randf_range(2.0, 9.0))
			pts.append(p)
		ramos.append(pts)
	_rachas.append({"x": x, "t": 0.0, "r": ramos})
	if _rachas.size() > 6:
		_rachas.pop_front()
	sacode(x, 520.0 * forca, 1.0)
	# palha, folhas e lascas voam do chão, na cor do lugar
	var pa := CPUParticles2D.new()
	pa.one_shot = true
	pa.emitting = true
	pa.amount = 10
	pa.lifetime = 1.3
	pa.explosiveness = 0.95
	pa.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pa.emission_rect_extents = Vector2(110.0 * forca, 4.0)
	pa.direction = Vector2(0, -1)
	pa.spread = 55.0
	pa.initial_velocity_min = 90.0
	pa.initial_velocity_max = 260.0
	pa.gravity = Vector2(0, 210)
	pa.angular_velocity_min = -360.0
	pa.angular_velocity_max = 360.0
	pa.scale_amount_min = 3.0
	pa.scale_amount_max = 6.0
	pa.color = {"torii": Color(0.8, 0.15, 0.2), "palacio": Color(0.85, 0.68, 0.3), "mosteiro": Color(0.6, 0.55, 0.75), "porto": Color(0.6, 0.72, 0.78), "laminas": Color(0.8, 0.72, 0.95), "zafir": Color(0.95, 0.6, 0.7), "luaroxa": Color(0.75, 0.65, 0.95)}.get(level_id, Color(0.82, 0.66, 0.38))
	pa.position = Vector2(x, GY - 4.0)
	pa.z_index = 6
	add_child(pa)
	get_tree().create_timer(2.0).timeout.connect(pa.queue_free)

func _draw_rachas() -> void:
	for r in _rachas:
		var a := clampf((5.0 - r["t"]) / 1.5, 0.0, 1.0)
		for pts in r["r"]:
			draw_set_transform(Vector2(r["x"], GY + 2.0))
			draw_polyline(pts, Color(0.02, 0.01, 0.02, 0.9 * a), 5.0)
			draw_polyline(pts, Color(1.0, 0.55, 0.2, 0.8 * maxf(0.0, 1.0 - r["t"] * 1.6)), 2.0)
	draw_set_transform(Vector2.ZERO)

# (v0.43) cenário que reage: lanternas, bandeiras e palha perto do impacto balançam
var _sacudidas: Array = []
func sacode(x: float, raio: float, forca: float) -> void:
	_sacudidas.append([x, raio, forca, 0.0])
	if _sacudidas.size() > 5:
		_sacudidas.pop_front()

func balanco(x: float) -> float:
	var s := 0.0
	for q in _sacudidas:
		var d := absf(x - q[0])
		if d < q[1]:
			s += sin(q[3] * 13.0 - d * 0.01) * exp(-q[3] * 2.4) * q[2] * (1.0 - d / q[1])
	return clampf(s, -1.5, 1.5)

func shake(a: float) -> void:
	if a >= 10.0 and player:
		sacode(player.global_position.x, 760.0, a / 16.0)
	_shake = maxf(_shake, a)

func _no_final() -> bool:
	return boss != null and is_instance_valid(boss) and boss.get("finalizando") == true

func hitstop(t: float) -> void:
	if _no_final():
		return   # o golpe final cuida do próprio tempo
	Engine.time_scale = 0.08
	await get_tree().create_timer(t, true, false, true).timeout
	if not _no_final():
		Engine.time_scale = 1.0

func toast(t: String) -> void:
	if OS.get_cmdline_user_args().has("--gravar"):
		return   # (v0.26) gravação do comercial: sem avisos na tela
	_toast.text = t
	_layout_ui()
	var tw := create_tween()
	_toast.modulate.a = 1.0
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)

func banner(t: String) -> void:
	if OS.get_cmdline_user_args().has("--gravar"):
		return   # (comercial) sem faixas de aviso na gravação
	_banner.text = t
	_layout_ui()
	var tw := create_tween()
	tw.tween_property(_banner, "modulate:a", 1.0, 0.3)
	tw.tween_interval(4.5)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.6)

func _layout_ui() -> void:
	var vs := get_viewport().get_visible_rect().size
	# (v0.31) avisos abaixo do painel do poder (antes se sobrepunham a ele no canto de cima)
	_toast.position = Vector2(0, vs.y * 0.42)
	_toast.size = Vector2(vs.x, 40)
	_banner.position = Vector2(vs.x * 0.18, 118)
	_banner.size = Vector2(vs.x * 0.64, 80)

# ---------------- diálogos e eventos ----------------
func say(id: String, after := Callable()) -> void:
	var LV = load("res://src/levels.gd")
	if OS.get_cmdline_user_args().has("--nodlg"):
		await get_tree().process_frame
		if after.is_valid():
			after.call()
		return
	frozen = true
	player.locked = true
	player.velocity.x = 0.0
	hud.release_all()
	hud.show_controls = false
	dlg.say(LV.D[id])
	await dlg.finished
	await get_tree().create_timer(0.12).timeout
	hud.release_all()
	hud.show_controls = true
	frozen = false
	player.locked = false
	if after.is_valid():
		after.call()

var _gate_glow := 0.0
var _gate_open := false
var no_death := false
var _fence_wall: StaticBody2D
var _fence_broken := false
var _cao_wall: StaticBody2D
var _cao_guard: Node

func _event(id: String) -> void:
	match id:
		"intro_ferreiros":
			_intro_prologue()
		"intro_masmorra":
			_intro_masmorra()
		"saida_masmorra":
			_saida_masmorra()
		"cao":
			_cao_scene()
		"portao":
			_gate_sequence()
		"memoria_1", "memoria_2", "memoria_3":
			_whisper(id)
		"memoria_porta":
			_memory_gate()
		"aliado_mosteiro", "aliado_porto", "aliado_laminas", "aliado_zafir", "aliado_luaroxa":
			# o aliado só fala sozinho na primeira passagem; depois, ATACAR perto dele
			if Game.seen(id):
				return
			Game.mark(id)
			say(id)
		"intro_vila":
			if not Game.seen("intro_vila"):
				Game.mark("intro_vila")
				say(id)
			elif Game.seen("tetsu_morte") and not Game.seen("tetsu_ausente"):
				Game.mark("tetsu_ausente")
				Game.save()
				await say("tetsu_ausente")
				if not Game.data["poderes"].has("corrente"):
					_forja_corrente()
			elif Game.seen("tetsu_morte") and not Game.data["poderes"].has("corrente"):
				_forja_corrente()
			elif Game.data["poderes"].has("carmesim") and not Game.seen("tetsu_carmesim") and not Game.seen("tetsu_morte"):
				# a origem da Forma Carmesim, contada pelo mestre na volta ao Refúgio
				Game.mark("tetsu_carmesim")
				Game.save()
				say("tetsu_carmesim")
		_:
			if id.begins_with("intro_"):
				if Game.seen(id):
					return
				Game.mark(id)
			# demo: sem o Refúgio, a entrada do Vale das Torii traz a lembrança do mestre (história + aparar e rolar)
			if Game.DEMO and id == "intro_torii":
				id = "tetsu_demo"
			say(id)

func _on_broken(id: String) -> void:
	Game.mark("quebrado_%s_%s" % [level_id, id])
	Game.save()
	match id:
		"segredo":
			spawn_pickup("vida", Vector2(4100, GY - 90))
			say("segredo")
		"nevoa":
			say("segredo_nevoa")
		"selo_carmesim":
			say("segredo_selo")
		_:
			if id.begins_with("jaula"):
				_free_prisoner(id)
			elif id.begins_with("caixa"):
				for b in D["breakables"]:
					if b[4] == id and randf() < 0.55:
						spawn_pickup(["cura", "ki", "cura"][randi() % 3], Vector2(float(b[0]) + float(b[1]) / 2.0, GY - 60.0))

# ---------------- prisioneiros: a história contada jogando ----------------
# ---- v0.18: o último ato do Executor e a morte do mestre Tetsu ----
func _tetsu_morte_cena() -> void:
	# (v0.18.1) em tempo real: o Executor ameaça, ergue-se e arremessa a naginata no Luke;
	# Tetsu corre, entra na frente, é atingido e cai sobre o cão.
	frozen = true
	player.locked = true
	player.velocity = Vector2.ZERO
	hud.release_all()
	var ex = boss
	var lx := clampf(player.global_position.x + 260.0, arena_x0 + 260.0, arena_x1 - 560.0)
	# o Executor, ferido, se arrasta até ficar à vista
	var ex_x: float = minf(ex.global_position.x, lx + 420.0) if ex and is_instance_valid(ex) else lx + 420.0
	if ex and is_instance_valid(ex):
		create_tween().tween_property(ex, "global_position:x", ex_x, 0.6)
	if luke and is_instance_valid(luke):
		luke.target = null
		luke.spr.set_facing(1)
		create_tween().tween_property(luke, "global_position:x", lx, 0.6)
	await get_tree().create_timer(0.7).timeout
	# a ameaça vem antes do golpe
	await say("tetsu_ameaca")
	frozen = true
	player.locked = true
	if luke and is_instance_valid(luke):
		luke.global_position.x = lx
		luke.spr.set_facing(1)
	var alvo_t := lx + 50.0
	var t = load("res://src/actor_sprite.gd").new()
	t.setup("tetsu")
	# (28/12) cutscene C4 em vídeo: Tetsu enfrenta o Executor e cai protegendo o Luke. Sem o vídeo, a cena acontece no próprio jogo.
	Game.stop_music()
	if await _cut_video("tetsu"):
		if ex and is_instance_valid(ex):
			ex.modulate.a = 0.0
		t.position = Vector2(alvo_t, GY)
		t.set_facing(1)
		t.z_index = 2
		add_child(t)
		t.play_anim("cai", true, 1.0)
		t.pause()
		t.frame = 4
	else:
		Game.sfx("bark", -2.0)
		load("res://src/fx.gd").spawn(self, "text", Vector2(lx, GY - 95), {"txt": "!", "col": Color(1, 0.85, 0.3), "life": 0.6})
		# o Executor se ergue e arremessa
		if ex and is_instance_valid(ex):
			ex.spr.set_facing(-1)
			ex.spr.play_anim("arremessa", true, 1.0)
		Game.sfx("boss_effort", -2.0)
		# Tetsu entra correndo pela esquerda ao mesmo tempo
		t.position = Vector2(maxf(arena_x0 - 40.0, player.global_position.x - 260.0), GY)
		t.set_facing(1)
		t.play_anim("corre", true, 1.3)
		t.z_index = 2
		add_child(t)
		create_tween().tween_property(t, "position:x", alvo_t, 0.75)
		await get_tree().create_timer(0.55).timeout
		# a naginata voa (sprite de verdade, girando de leve) do Executor até onde Tetsu está chegando
		var lanca := Sprite2D.new()
		lanca.texture = prop("naginata")
		lanca.flip_h = true
		lanca.scale = Vector2(0.8, 0.8)
		lanca.z_index = 30
		lanca.position = Vector2(ex_x - 70.0, GY - 150.0)
		add_child(lanca)
		Game.sfx("slash2", 0.0)
		var tw := create_tween()
		tw.tween_property(lanca, "position", Vector2(alvo_t + 40.0, GY - 105.0), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw.finished
		# impacto: Tetsu recebe o golpe no peito, protegendo o cão atrás dele
		t.position.x = alvo_t
		t.play_anim("golpeado", true, 1.0)
		Game.sfx("hit_big", 0.0)
		Game.sfx("hit2", -2.0)
		hitstop(0.22)
		shake(12.0)
		Game.flash(Color(0.9, 0.1, 0.1, 0.45), 0.35)
		load("res://src/fx.gd").spawn(self, "spark", Vector2(alvo_t + 20.0, GY - 100.0), {"col": Color(1, 0.3, 0.2), "r": 120.0, "life": 0.35})
		# a lança fica cravada e acompanha o corpo
		lanca.reparent(t)
		lanca.position = Vector2(70.0, -120.0)
		lanca.rotation = 0.45
		lanca.scale = Vector2(0.6, 0.6)
		if luke and is_instance_valid(luke):
			Game.sfx_remote("ganido", 0.0, "bark")
		if ex and is_instance_valid(ex):
			create_tween().tween_property(ex, "modulate:a", 0.0, 1.6).set_delay(0.6)
		Game.stop_music()
		await get_tree().create_timer(0.7).timeout
		# Tetsu cai de joelhos e tomba sobre o cão
		t.play_anim("cai", true, 0.75)
		create_tween().tween_property(lanca, "modulate:a", 0.0, 0.8).set_delay(0.6)
		await get_tree().create_timer(1.6).timeout
		t.pause()
		t.frame = 4
	Game.music("memoria", -12.0)
	# Ren corre até o mestre
	player.spr.play_anim("run", true, 1.2)
	player.spr.set_facing(1)
	var tw2 := create_tween()
	tw2.tween_property(player, "global_position:x", alvo_t - 120.0, 0.6)
	await tw2.finished
	player.spr.play_anim("idle")
	frozen = false
	await say("tetsu_morte")
	frozen = true
	player.locked = true
	# o último suspiro: o corpo assenta no chão
	t.play()
	Game.sfx("bark", -14.0)
	await get_tree().create_timer(2.4).timeout

# túmulo do mestre no Refúgio (depois da fase 5)
func _add_tumulo(x: float) -> void:
	var n := Node2D.new()
	n.position = Vector2(x, GY)
	n.z_index = 1
	add_child(n)
	n.draw.connect(func():
		# (v0.21.2) depois de "seis_chefes" Ren levou o martelo do mestre para a forja
		var tt := prop("tumulo_sem_martelo" if Game.seen("seis_chefes") else "tumulo")
		# v0.18.3: arte em vista lateral (monte de terra). Escala 1,3 — o martelo fica com ~60 cm
		# perto de Ren (150 px = 1,75 m); a base afunda 4 px no chão para não flutuar.
		var h := float(tt.get_height()) * 1.3
		var w := float(tt.get_width()) * 1.3
		# brilho fraco do incenso para o túmulo não sumir contra a forja
		for r in [70.0, 46.0, 26.0]:
			n.draw_circle(Vector2(0, -h * 0.35), r, Color(1.0, 0.62, 0.3, 0.05))
		var pts := PackedVector2Array()
		for i in range(18):
			var ang := TAU * i / 18.0
			pts.append(Vector2(cos(ang) * w * 0.52, sin(ang) * 5.0 + 2.0))
		n.draw_colored_polygon(pts, Color(0, 0, 0, 0.35))
		n.draw_texture_rect(tt, Rect2(-w / 2.0, -h + 4.0, w, h), false))
	n.queue_redraw()
	var k := {"n": 0}
	_interactables.append({"rect": Rect2(x - 110, GY - 200, 220, 200), "prompt": "ESPADA: lembrar o mestre", "cb": func():
		var ids := ["tumulo_tetsu_2" if Game.seen("seis_chefes") else "tumulo_tetsu", "tetsu_memoria_1", "tetsu_memoria_2", "tetsu_memoria_3"]
		say(ids[k["n"] % ids.size()])
		k["n"] += 1, "pos": Vector2(x, GY - 200)})

# o mesmo aldeão está na jaula, sai dela e depois espera no Refúgio (v0.18)
func prisoner_kind(key: String) -> String:
	var kinds := _ald_list()
	if kinds.is_empty():
		return ""
	var h := 0
	for c in key.to_utf8_buffer():
		h = (h * 31 + c) % 100003
	return kinds[h % kinds.size()]

func _free_prisoner(id: String) -> void:
	var R: Dictionary = load("res://src/levels.gd").RESGATE.get(level_id, {})
	var key := "%s:%s" % [level_id, id]
	var lst: Array = Game.data.get("resgatados", [])
	if not lst.has(key):
		lst.append(key)
	Game.data["resgatados"] = lst
	Game.save()
	var total := 0
	var fases: Dictionary = load("res://src/levels.gd").L
	for lv in fases:
		if lv == "cerco":
			continue   # não dá para voltar ao Cerco: não pode fazer falta para a conquista
		for b in fases[lv]["breakables"]:
			if b[3] == "jaula":
				total += 1
	if lst.filter(func(q): return not String(q).begins_with("cerco:")).size() >= total:
		Game.conquista("resgate")
	var br_x := 0.0
	for b in D["breakables"]:
		if b[4] == id:
			br_x = float(b[0]) + float(b[1]) / 2.0
	Game.sfx("sino", -10.0, 0.05)
	load("res://src/fx.gd").spawn(self, "ring", Vector2(br_x, GY - 70), {"col": Color(1, 0.85, 0.5), "r": 90.0, "life": 0.5})
	# o liberto agradece e corre de volta pelo caminho seguro
	var pk := prisoner_kind(key)
	if pk != "":
		var v := _villager(pk, Vector2(br_x, GY + 2.0), -1, "idle")
		var tw := create_tween()
		tw.tween_interval(1.0)
		tw.tween_callback(func(): v.play_anim("walk", true, 1.9))
		tw.tween_property(v, "position:x", v.position.x - 560.0, 1.8)
		tw.parallel().tween_property(v, "modulate:a", 0.0, 1.8).set_delay(0.8)
		tw.tween_callback(v.queue_free)
	var n := 0
	for k in lst:
		if String(k).begins_with(level_id + ":"):
			n += 1
	if R.has("grito"):
		load("res://src/fx.gd").spawn(self, "text", Vector2(br_x, GY - 210), {"txt": "Obrigado, ferreiro!", "col": Color(1, 0.92, 0.75), "life": 1.4})
	banner(tr("Libertos nesta terra: %d/3 — eles esperarão no Refúgio.") % n)

# ---------------- prólogo: cerca, o cão sem dono e o soldado ----------------
func _setup_prologue() -> void:
	# (v0.16) Ren agora foge da masmorra; na praça o cão já está com ele, sem cercado
	if not Game.seen("masmorra_fuga"):
		_fence_wall = _static_rect(400.0, GY - 600.0, 30.0, 600.0, 1)
	_spawn_luke(Vector2(560.0, GY))
	luke.set_skin("luke_rua")
	luke.target = null
	luke.spr.set_facing(-1)
	# soldado que maltrata o cão (só age depois da cena)
	_cao_guard = spawn_enemy("guarda", 2620.0, GY - 2.0)
	_cao_guard.set("hold", true)
	_cao_guard.facing = -1
	_cao_wall = _static_rect(2900.0, GY - 600.0, 30.0, 600.0, 1)

func _draw_fence() -> void:
	if (Game.seen("luke_salvo") and not _fence_wall) or Game.seen("masmorra_fuga"):
		return
	var x0 := 40.0
	var x1 := 420.0
	var x := x0
	var i := 0
	while x <= x1:
		var broken := _fence_broken and x > 360.0
		if not broken:
			var hgt := 190.0 + float((i * 37) % 30)
			draw_rect(Rect2(x, GY - hgt, 14, hgt), Color(0.28, 0.18, 0.11))
			draw_rect(Rect2(x + 2, GY - hgt, 4, hgt), Color(0.4, 0.27, 0.16))
			draw_colored_polygon(PackedVector2Array([Vector2(x, GY - hgt), Vector2(x + 7, GY - hgt - 14), Vector2(x + 14, GY - hgt)]), Color(0.28, 0.18, 0.11))
		x += 34.0
		i += 1
	var rail_end := 360.0 if _fence_broken else x1
	draw_rect(Rect2(x0, GY - 150, rail_end - x0 + 14, 10), Color(0.22, 0.14, 0.09))
	draw_rect(Rect2(x0, GY - 70, rail_end - x0 + 14, 10), Color(0.22, 0.14, 0.09))

func _intro_prologue() -> void:
	if Game.seen("luke_salvo"):
		return
	Game.sfx("bark", -4.0)
	if Game.seen("masmorra_fuga"):
		await say("intro_ferreiros_2")
		frozen = true
		player.locked = true
	else:
		await say("intro_ferreiros")
		frozen = true
		player.locked = true
		player.spr.set_facing(1)
		player.facing = 1
		player.pose("attack")
		await get_tree().create_timer(0.25).timeout
		player.pose("idle")
		Game.sfx("break", 0.0)
		shake(8.0)
		_fence_broken = true
		if _fence_wall:
			_fence_wall.queue_free()
			_fence_wall = null
		for k in range(4):
			load("res://src/fx.gd").spawn(self, "dust", Vector2(400.0 + randf_range(-20, 20), GY - randf_range(20, 150)), {"r": 60.0, "life": 0.5})
	# o cão corre na frente, mostrando o caminho
	Game.sfx("bark", -6.0)
	luke.spr.set_facing(1)
	luke.spr.play_anim("run")
	var tw := create_tween()
	tw.tween_property(luke, "position:x", 2440.0, 3.2)
	tw.tween_callback(func():
		luke.spr.play_anim("idle")
		luke.spr.set_facing(1))
	await get_tree().create_timer(0.4).timeout
	frozen = false
	player.locked = false
	banner("Siga o cão.")

func _cao_scene() -> void:
	if Game.seen("luke_salvo") or _cao_guard == null or not is_instance_valid(_cao_guard):
		return
	frozen = true
	player.locked = true
	hud.release_all()
	player.velocity.x = 0.0
	luke.position.x = 2440.0
	luke.spr.set_facing(1)
	# o soldado maltrata o cão
	for k in range(3):
		_cao_guard.spr.play_anim("attack", true, 1.2)
		await get_tree().create_timer(0.35).timeout
		Game.sfx("hit1", -4.0)
		# Luke não reage: ele gane e chora como um filhote
		Game.sfx_remote("ganido", 2.0, "bark")
		load("res://src/fxsprite.gd").play(self, "acerto", luke.position + Vector2(10, -40), {"scale_px": 1.6})
		var tw := create_tween()
		tw.tween_property(luke, "position:x", luke.position.x - 40.0, 0.15)
		luke.spr.modulate = Color(1, 0.5, 0.5)
		# o último chute abre um corte no pescoço do cão (gotas no chão, discretas)
		if k == 2:
			_luke_ferido = true
		await get_tree().create_timer(0.35).timeout
		luke.spr.modulate = Color.WHITE
	_cao_guard.spr.play_anim("walk")
	luke.spr.modulate = Color(0.85, 0.85, 0.9)
	Game.sfx_remote("choro", 0.0, "")
	await say("cao")
	luke.spr.modulate = Color.WHITE
	_cao_guard.set("hold", false)
	_cao_guard.connect("defeated", _amizade)
	banner("Derrote o soldado!")

func _amizade() -> void:
	await get_tree().create_timer(0.6).timeout
	frozen = true
	player.locked = true
	hud.release_all()
	# Ren se aproxima do cão
	player.pose("run")
	var dx := luke.position.x - 62.0
	player.spr.set_facing(1 if dx > player.position.x else -1)
	var tw := create_tween()
	tw.tween_property(player, "position:x", dx, absf(dx - player.position.x) / 380.0 + 0.05)
	await tw.finished
	player.spr.set_facing(1)
	player.facing = 1
	player.pose("crouch")
	luke.spr.set_facing(-1)
	Game.music("vila", -12.0)
	await say("amizade_1")
	frozen = true
	player.locked = true
	# o cão está ferido: Ren rasga um pedaço da própria faixa vermelha e faz um curativo no pescoço dele
	player.pose("idle")
	await get_tree().create_timer(0.25).timeout
	Game.sfx("rasgo", 0.0)
	_tira_de_pano(player.position + Vector2(10, -95), luke.position + Vector2(-6, -46))
	await get_tree().create_timer(0.7).timeout
	player.pose("crouch")
	# amarra: duas voltas e um nó
	for k in range(2):
		Game.sfx("rasgo", -10.0)
		load("res://src/fx.gd").spawn(self, "ring", luke.position + Vector2(0, -46), {"col": Color(0.9, 0.15, 0.2), "r": 26.0 + k * 8.0, "life": 0.3})
		await get_tree().create_timer(0.35).timeout
	luke.set_skin("luke")
	luke.spr.set_facing(-1)
	_luke_ferido = false
	Game.sfx_remote("ganido", -8.0, "bark")
	await get_tree().create_timer(0.5).timeout
	Game.mark("luke_salvo")
	await say("amizade_2")
	Game.music(D["musica"], -9.0)
	player.pose("idle")
	luke.target = player
	_luke_free = true
	if _cao_wall:
		_cao_wall.queue_free()
		_cao_wall = null
	Game.save()

# ---------------- o Grande Portão ----------------
func _gate_sequence() -> void:
	await say("portao")
	frozen = true
	player.locked = true
	hud.release_all()
	var gx: float = D["portao_x"]
	var tw := create_tween()
	player.spr.set_facing(1)
	player.facing = 1
	player.pose("run")
	create_tween().tween_property(cam, "zoom", Vector2(0.95, 0.95), 1.2).set_trans(Tween.TRANS_SINE)   # abre a câmera: o portão aparece inteiro
	tw.tween_property(player, "position:x", gx - 330.0, absf(gx - 330.0 - player.position.x) / 400.0)
	await tw.finished
	for i in range(3):
		player.pose(["attack", "rising", "finisher"][i])
		Game.sfx("anvil", -2.0)
		Game.sfx("slash3", -6.0)
		shake(6.0 + i * 4.0)
		load("res://src/fxsprite.gd").play(self, "aparo", Vector2(gx - 250.0, GY - 120.0), {"scale_px": 2.0 + i * 0.5})
		await get_tree().create_timer(0.55).timeout
	# o eixo-mestre se parte e as portas se abrem
	Game.sfx("impact", 2.0)
	Game.sfx("chains", 0.0)
	Game.flash(Color(1, 0.95, 0.8, 0.9), 1.0)
	shake(22.0)
	_gate_open = true
	create_tween().tween_property(self, "_gate_glow", 1.0, 0.6)
	for k in range(6):
		load("res://src/fx.gd").spawn(self, "dust", Vector2(gx + randf_range(-200, 200), GY - randf_range(0, 400)), {"r": 90.0, "life": 0.8})
	player.pose("idle")
	await get_tree().create_timer(0.8).timeout
	# o povo foge pelos portões
	_villagers_flee(gx)
	await get_tree().create_timer(2.2).timeout
	# os selos se rompem: sete rastros de luz
	var cols := [Color(1, 0.2, 0.15), Color(0.7, 0.95, 0.3), Color(0.65, 0.4, 1), Color(0.2, 0.9, 0.6), Color(1, 0.45, 0.75), Color(0.6, 0.3, 0.9), Color(0.95, 0.95, 1)]
	for i in range(7):
		var ang := -PI / 2.0 + (i - 3) * 0.32
		load("res://src/fx.gd").spawn(self, "streak", Vector2(gx, GY - 520.0), {"r": ang, "col": cols[i], "life": 1.6})
		Game.sfx("whisper" if i % 2 == 0 else "power", -12.0)
		await get_tree().create_timer(0.12).timeout
	await get_tree().create_timer(0.8).timeout
	_baku_prologue()

func _villagers_flee(gx: float) -> void:
	# o povo foge correndo pelo portão: aldeões no estilo do Ren, com passos de verdade
	var kinds := _ald_list()
	if kinds.is_empty():
		return
	kinds.shuffle()
	for i in range(22):
		var kind: String = kinds[i % kinds.size()]
		var v := _villager(kind, Vector2(gx - 900.0 - i * 58.0 + randf_range(-30, 30), GY + 2.0), 1, "walk", randf_range(1.9, 2.3))
		v.z_index = -1 if i % 3 == 0 else 2
		v.modulate = Color(0.88, 0.84, 0.84)
		var sp := randf_range(330.0, 430.0)
		var dur := (gx - v.position.x) / sp
		var tw := create_tween()
		tw.tween_interval(i * 0.12)
		tw.tween_property(v, "position:x", gx + randf_range(-40, 40), dur)
		tw.tween_property(v, "modulate:a", 0.0, 0.4)
		tw.tween_callback(v.queue_free)
	Game.sfx("step1", -6.0)

# ---------------- Forma Carmesim (fim da fase 2, DEC-020 / T-018) ----------------
var _carm_done := false

func carmesim_awaken() -> void:
	# A crise: a marca do peito (o sacrifício roubado de Arashi) bebe a energia do demônio
	# e transborda. Ren passa mal, Xui reconhece a oferenda, e o vermelho explode.
	if _carm_done or player == null or player.state == "dead":
		return
	_carm_done = true
	frozen = true
	player.locked = true
	player.velocity.x = 0.0
	hud.release_all()
	var ui_red := ColorRect.new()
	ui_red.color = Color(0.5, 0.0, 0.03, 0.0)
	ui_red.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_red.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(ui_red)
	var veias = load("res://src/veias_fx.gd").new()
	player.add_child(veias)
	var z0 := cam.zoom
	create_tween().tween_property(cam, "zoom", z0 * 1.28, 1.6).set_trans(Tween.TRANS_SINE)
	# 1) dor no peito: mão na marca, o corpo curva (batidas cada vez mais rápidas)
	player.pose("hurt")
	Game.sfx("ren_hurt", -2.0)
	var gaps := [0.75, 0.6, 0.48, 0.38]
	for k in range(gaps.size()):
		Game.sfx("coracao", 2.0 + k)
		veias.power = 0.2 + k * 0.18
		shake(3.0 + k * 2.0)
		var tw := create_tween()
		tw.tween_property(ui_red, "color:a", 0.18 + k * 0.05, 0.08)
		tw.tween_property(ui_red, "color:a", 0.05 + k * 0.03, 0.3)
		if k == 1:
			player.pose("tired")
			Game.sfx("whisper", 0.0)
		await get_tree().create_timer(gaps[k]).timeout
	# 2) cai de joelhos; o demônio reconhece o que há dentro dele
	player.pose("crouch")
	Game.sfx("ren_effort", -4.0)
	await say("carmesim_desperta")
	# (23/12) cutscene C5 em vídeo (web: video/carmesim.mp4). Sem o arquivo, segue a cena do próprio jogo.
	var viu: bool = await _cut_video("carmesim")
	# 3) a explosão: grito, coluna vermelha, onda
	veias.power = 1.0
	for k in range(0 if viu else 3):
		Game.sfx("coracao", 6.0)
		shake(6.0 + k * 3.0)
		load("res://src/fx.gd").spawn(self, "ring", player.position + Vector2(0, -90), {"col": Color(1, 0.1, 0.15), "r": 70.0 + k * 50.0, "life": 0.4})
		await get_tree().create_timer(0.22).timeout
	Game.sfx("ren_effort", 4.0)
	Game.sfx("impact", 2.0)
	Game.sfx("hit_big", 0.0)
	Game.flash(Color(1, 0.12, 0.08, 0.9), 0.5)
	player.set_carmesim(true, -1.0)
	player.pose("idle")
	veias.queue_free()
	_carm_pillar()
	shake(20.0)
	banner("FORMA CARMESIM")
	var t2 := create_tween()
	t2.tween_property(cam, "zoom", z0, 0.5)
	t2.parallel().tween_property(ui_red, "color:a", 0.0, 0.8)
	await get_tree().create_timer(0.7).timeout
	ui_red.queue_free()
	await say("carmesim_desperta_2")
	player.pose("idle")
	frozen = false
	player.locked = false

# Vídeo curto no meio da fase, por cima do jogo (toque pula). Devolve true se tocou de verdade.
func _cut_video(nome: String) -> bool:
	if not OS.has_feature("web"):
		return await _cut_video_pc(nome)
	Game.music_volume_fade(-40.0, 0.4)
	JavaScriptBridge.eval("""
		(function(){
		  window._avCut = '';
		  var w = document.createElement('div'); w.id = 'avcut';
		  w.style.cssText = 'position:fixed;inset:0;background:#000;z-index:9999';
		  var v = document.createElement('video'); v.src = 'video/%s.mp4'; v.autoplay = true; v.playsInline = true;
		  v.setAttribute('playsinline',''); v.volume = 0.9; v.style.cssText = 'width:100%%;height:100%%;object-fit:contain';
		  var k = document.createElement('div'); k.textContent = '%s';
		  k.style.cssText = 'position:absolute;right:14px;top:12px;color:#fff;font:700 14px sans-serif;padding:6px 10px;background:rgba(0,0,0,.5);border:1px solid #c9a15a;border-radius:4px';
		  v.onended = function(){ window._avCut = 'fim'; }; v.onerror = function(){ window._avCut = 'erro'; };
		  k.onclick = function(){ window._avCut = 'fim'; };
		  w.appendChild(v); w.appendChild(k); document.body.appendChild(w);
		  var p = v.play(); if (p && p.catch) p.catch(function(){ v.muted = true; v.play().catch(function(){ window._avCut = 'erro'; }); });
		})();
	""" % [nome, tr("PULAR CENA ▶▶")])
	var r := ""
	var t := 0.0
	while r == "" and t < 14.0:
		await get_tree().create_timer(0.15).timeout
		t += 0.15
		# internet lenta: 5 s sem começar, segue sem o vídeo
		r = str(JavaScriptBridge.eval("(function(){var e=document.querySelector('#avcut video'); if(window._avCut) return window._avCut; return (e && e.currentTime < 0.05 && %f > 5.0) ? 'erro' : '';})()" % t))
	JavaScriptBridge.eval("var e=document.getElementById('avcut'); if(e){var v=e.querySelector('video'); if(v){v.pause(); v.src='';} e.remove();}")
	Game.music_volume_fade(-10.0, 0.6)
	return r != "erro"

# versão de PC: toca o .ogv que tools/exportar_pc.sh coloca no pacote; qualquer botão pula
func _cut_video_pc(nome: String) -> bool:
	var arq := "res://assets/video/%s.ogv" % nome
	if not ResourceLoader.exists(arq):
		return false
	Game.music_volume_fade(-40.0, 0.4)
	var fundo := ColorRect.new()
	fundo.color = Color.BLACK
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	var asp := AspectRatioContainer.new()
	asp.ratio = 1.75
	asp.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(asp)
	var v := VideoStreamPlayer.new()
	v.stream = load(arq)
	v.expand = true
	asp.add_child(v)
	_ui.add_child(fundo)
	v.play()
	var t := 0.0
	while t < 14.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if (t > 0.5 and not v.is_playing()) or (t > 0.6 and (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_cancel"))):
			break
	fundo.queue_free()
	Game.music_volume_fade(-10.0, 0.6)
	return true

# coluna de energia vermelha subindo do Ren + brasas
func _carm_pillar() -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = 90
	p.lifetime = 1.1
	p.explosiveness = 0.85
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(40, 10)
	p.direction = Vector2(0, -1)
	p.spread = 12.0
	p.initial_velocity_min = 500.0
	p.initial_velocity_max = 1100.0
	p.gravity = Vector2(0, 300)
	p.scale_amount_min = 4.0
	p.scale_amount_max = 9.0
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.85, 0.7, 1))
	g.set_color(1, Color(0.8, 0.0, 0.05, 0))
	p.color_ramp = g
	p.position = player.position
	p.z_index = 20
	add_child(p)
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)
	for k in range(3):
		load("res://src/fx.gd").spawn(self, "ring", player.position + Vector2(0, -80), {"col": Color(1, 0.2, 0.15), "r": 160.0 + k * 90.0, "life": 0.5 + k * 0.1})

func _carmesim_calm() -> void:
	frozen = true
	player.locked = true
	player.velocity.x = 0.0
	hud.release_all()
	if luke == null or not is_instance_valid(luke):
		player.set_carmesim(false)
		return
	luke.target = null
	# Ren caminha, possuído, para o centro da arena (fica sempre em quadro)
	var mid := (arena_x0 + arena_x1) * 0.5 if arena_x1 > arena_x0 else player.position.x
	var dir := signf(mid - player.position.x)
	if dir == 0.0:
		dir = 1.0
	var dest := player.position.x + dir * minf(absf(mid - player.position.x), 260.0)
	player.facing = int(dir)
	player.spr.set_facing(player.facing)
	Game.sfx("whisper", 2.0)
	shake(6.0)
	player.pose("run")
	player.spr.speed_scale = 0.45
	var tw := create_tween()
	tw.tween_property(player, "position:x", dest, 1.2)
	await tw.finished
	player.pose("idle")
	await say("carmesim_calma_1")
	frozen = true
	player.locked = true
	var side := signf(luke.position.x - player.position.x)
	if side == 0.0:
		side = dir
	player.facing = int(side)
	player.spr.set_facing(player.facing)
	luke.spr.set_facing(-int(side))
	luke.spr.play_anim("run")
	var tw2 := create_tween()
	tw2.tween_property(luke, "position:x", player.position.x + side * 80.0, 0.45)
	await tw2.finished
	luke.spr.play_anim("idle")
	Game.sfx("bark", 0.0)
	await get_tree().create_timer(0.4).timeout
	Game.sfx("absorb", 0.0)
	for k in range(3):
		load("res://src/fx.gd").spawn(self, "ring", luke.position + Vector2(0, -40), {"col": Color(1, 0.85, 0.4), "r": 160.0 + k * 90.0, "life": 0.8})
		await get_tree().create_timer(0.15).timeout
	player.set_carmesim(false)
	player.pose("crouch")
	await get_tree().create_timer(0.9).timeout
	await say("carmesim_calma_2")
	player.pose("idle")
	luke.target = player
	if not Game.data["poderes"].has("carmesim"):
		Game.data["poderes"].append("carmesim")
		Game.save()
	banner("Nova habilidade: Forma Carmesim (Ruptura cheia)")
	await get_tree().create_timer(1.4).timeout

# ---------------- v0.28: Ren forja a Corrente do Ferreiro na bigorna do mestre ----------------
func _forja_corrente() -> void:
	await say("forja_corrente")
	frozen = true
	player.locked = true
	hud.release_all()
	player.pose("crouch")
	# a forja inteira, em pintura (P02, ChatGPT do dono, 23/12): Ren na bigorna do mestre
	var art: Control = null
	if ResourceLoader.exists("res://assets/story/forja_corrente.jpg"):
		var pin := TextureRect.new()
		pin.texture = load("res://assets/story/forja_corrente.jpg")
		pin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		pin.set_anchors_preset(Control.PRESET_FULL_RECT)
		pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fundo := ColorRect.new()
		fundo.color = Color(0, 0, 0, 1)
		fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fundo.add_child(pin)
		art = fundo
		art.modulate.a = 0.0
		_ui.add_child(art)
		create_tween().tween_property(art, "modulate:a", 1.0, 0.5)
	var FX = load("res://src/fx.gd")
	for k in range(4):
		Game.sfx("anvil", -2.0)
		Game.sfx("chains", -8.0)
		shake(4.0)
		FX.spawn(self, "spark", player.global_position + Vector2(player.facing * 60.0, -40), {"col": Color(1, 0.6, 0.2), "r": 110.0, "life": 0.35})
		await get_tree().create_timer(0.6).timeout
	if art:
		var tw := create_tween()
		tw.tween_property(art, "modulate:a", 0.0, 0.5)
		tw.tween_callback(art.queue_free)
		await tw.finished
	player.pose("idle")
	Game.sfx("powerup", -2.0)
	FX.spawn(self, "ring", player.global_position + Vector2(0, -80), {"col": Color(1.0, 0.4, 0.15), "r": 200.0, "life": 0.6})
	if not Game.data["poderes"].has("corrente"):
		Game.data["poderes"].append("corrente")
	Game.mark("forja_corrente")
	Game.save()
	frozen = false
	player.locked = false
	banner("Novo poder: Corrente do Ferreiro")
	await get_tree().create_timer(1.6).timeout
	toast("Troque tocando no nome do poder, no alto da tela. Nos chefes, a corrente só pega na brecha.")

# ---------------- Baku reivindica as oferendas ----------------
func _baku_prologue() -> void:
	frozen = true
	player.locked = true
	player.velocity.x = 0.0
	hud.release_all()
	Game.stop_music()
	Game.sfx("impact", 0.0)
	Game.sfx("evil_laugh", -4.0)
	shake(12.0)
	var gx: float = D["portao_x"]
	arena_x0 = gx - 1000.0
	arena_x1 = gx - 120.0
	var b = load("res://src/boss_baku.gd").new()
	b.level = self
	b.facing = -1
	b.set("prologo", true)
	b.position = Vector2(player.global_position.x + 380.0, GY - 2.0)
	b.modulate = Color(0, 0, 0, 0)
	add_child(b)
	boss = b
	var tw := create_tween()
	tw.tween_property(b, "modulate", Color(1, 1, 1, 1), 1.2)
	await tw.finished
	await say("baku_prologo")
	# luta impossível: Ren resiste, mas não vence
	_arena_walls.append(_static_rect(arena_x0 - 100.0, GY - 3000.0, 100.0, 3000.0, 1))
	_arena_walls.append(_static_rect(arena_x1, GY - 3000.0, 100.0, 3000.0, 1))
	no_death = true
	hud.boss = b
	hud.boss_name = "BAKU — General da Fúria"
	Game.music("chefe_" + String(D.get("chefe", "")), -7.0)
	banner("Resista!")
	b.start()
	var t := 0.0
	while t < 14.0 and player.hp > 3:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
	# Baku derruba Ren
	frozen = true
	player.locked = true
	hud.release_all()
	hud.boss = null
	b.set_physics_process(false)
	b.spr.material = null
	b.telegraph_t = 0.0
	b.face_player()
	b.spr.play_anim("slash", true, 1.3)
	await get_tree().create_timer(0.45).timeout
	Game.sfx("slash3", 2.0)
	Game.sfx("ren_hurt", 0.0)
	shake(18.0)
	Game.flash(Color(0.9, 0.05, 0.1, 0.85), 0.8)
	player.facing = 1 if b.position.x > player.position.x else -1
	player.spr.set_facing(player.facing)
	player.pose("fall")
	player.set("state", "dead")
	var tw3 := create_tween()
	tw3.tween_property(player, "position:x", player.position.x - 90.0 * player.facing, 0.35)
	Game.stop_music()
	await get_tree().create_timer(1.0).timeout
	# (28/12) cutscene C3 em vídeo: Luke se põe na frente e o pingente acende. Sem o vídeo, a cena acontece no próprio jogo.
	var lado := signf(b.position.x - player.position.x)
	if await _cut_video("luke_salva"):
		b.position.x = player.position.x + 220.0 * lado
		luke.target = null
		luke.position.x = player.position.x + 90.0 * lado
		luke.spr.play_anim("idle")
		luke.spr.set_facing(1 if lado > 0.0 else -1)
	else:
		# Baku avança para o golpe final... e o cão se põe na frente
		b.spr.play_anim("walk")
		var tw4 := create_tween()
		tw4.tween_property(b, "position:x", player.position.x + 220.0 * signf(b.position.x - player.position.x), 1.0)
		luke.target = null
		luke.spr.play_anim("run")
		var tw5 := create_tween()
		tw5.tween_property(luke, "position:x", player.position.x + 90.0 * signf(b.position.x - player.position.x), 0.6)
		await tw4.finished
		luke.spr.play_anim("idle")
		luke.spr.set_facing(1 if b.position.x > luke.position.x else -1)
		Game.sfx("bark", 0.0)
		await get_tree().create_timer(0.5).timeout
		# o pingente brilha
		Game.sfx("power", 0.0)
		Game.sfx("absorb", 0.0)
		for k in range(3):
			load("res://src/fx.gd").spawn(self, "ring", luke.position + Vector2(0, -40), {"col": Color(1, 0.85, 0.4), "r": 300.0 + k * 140.0, "life": 0.9})
			await get_tree().create_timer(0.15).timeout
	Game.flash(Color(1, 0.92, 0.65, 0.95), 1.4)
	shake(14.0)
	b.spr.play_anim("tired")
	var tw6 := create_tween()
	tw6.tween_property(b, "position:x", b.position.x + 180.0 * signf(b.position.x - luke.position.x), 0.5)
	await get_tree().create_timer(0.8).timeout
	await say("baku_luz")
	frozen = true
	player.locked = true
	var tw7 := create_tween()
	tw7.tween_property(b, "modulate", Color(0, 0, 0, 0), 1.4)
	Game.sfx("baku_laugh", -6.0)
	await get_tree().create_timer(1.6).timeout
	no_death = false
	Game.data["cp"] = {}
	Game.advance("ferreiros")

func _start_arena() -> void:
	_arena_on = true
	if Game.familia_ativa("escudo"):
		player.veu = true
	if D.has("cor"):
		_muda_cor(D["cor"][0] * Color(1.0, 0.94, 0.93), D["cor"][1] * Color(1.0, 0.91, 0.88), 1.6)
	player.levou_dano = false
	Game.data["cp"] = {"fase": level_id, "x": arena_x0 + 120.0}
	Game.save()
	cam.limit_left = int(arena_x0)
	cam.limit_right = int(arena_x1)
	# arena inteira na tela: luta concentrada, sem chefe fora de vista
	var vs := get_viewport().get_visible_rect().size
	var z := clampf(vs.x / (arena_x1 - arena_x0), 0.85, 1.2)
	create_tween().tween_property(cam, "zoom", Vector2(z, z), 0.8)
	_arena_walls.append(_static_rect(arena_x0 - 100.0, GY - 3000.0, 100.0, 3000.0, 1))
	# respiro antes da tempestade: a música some, só o vento e as correntes
	Game.stop_music()
	Game.sfx("chains", -2.0)
	hud.boss = boss
	hud.boss_name = boss.display_name
	var ch: String = D["chefe"]
	var mortes: Dictionary = Game.data.get("mortes", {})
	var n_mortes := int(mortes.get(ch, 0))
	if Game.em_desafio():
		banner("%d/%d · %s" % [int(Game.desafio["i"]) + 1, Game.DESAFIO_FASES.size(), tr(boss.display_name)])
		Game.sfx("impact", -2.0)
		await get_tree().create_timer(0.9).timeout
	elif not Game.seen("chefe_" + ch):
		frozen = true
		player.locked = true
		hud.release_all()
		await _boss_intro()
		Game.mark("chefe_" + ch)
		await say("chefe_" + ch)
		frozen = false
		player.locked = false
	else:
		# recomeço rápido: sem repetir a conversa
		banner(boss.display_name)
		Game.sfx("impact", -2.0)
		await get_tree().create_timer(0.7).timeout
	if not Game.em_desafio() and n_mortes >= 3 and n_mortes % 3 == 0 and LV_D().has("dica_" + ch):
		await say("dica_" + ch)
	# (v0.31) ajuda honesta: a partir da 3ª queda no mesmo chefe, ele começa ferido (-20% de vida)
	# (v0.43) pista da fraqueza: só depois de cair uma vez e só para quem já tem o poder certo
	var FR = load("res://src/fraquezas.gd")
	if not Game.em_desafio() and n_mortes >= 1 and FR.PISTA.has(ch) and not FR.conhecida(ch) and Game.data["poderes"].has(FR.DE[ch]):
		banner(tr(FR.PISTA[ch]))
	if n_mortes >= 3 and Game.dif() != "lenda" and not Game.em_desafio() and boss.get("hp_max") != null:
		boss.hp = maxi(1, int(round(float(boss.hp_max) * 0.8)))
		toast(tr("Cada queda te ensinou algo: o demônio começa ferido."))
	if not Game.em_desafio():
		await _duelo()
	Game.music("chefe_" + String(D.get("chefe", "")), -7.0)
	boss.start()

# (v0.31) entrada de chefe: faixas de cinema, rugido, nome enorme e barra de vida enchendo do zero
func _boss_intro() -> void:
	var vs := get_viewport().get_visible_rect().size
	hud.boss_fill = 0.0
	hud.show_controls = false
	var barras: Array = []
	for i in range(2):
		var r := ColorRect.new()
		r.color = Color(0, 0, 0, 0.92)
		r.size = Vector2(vs.x, 56)
		r.position = Vector2(0, -56.0 if i == 0 else vs.y)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui.add_child(r)
		_ui.move_child(r, 0)   # atrás do HUD: a barra de vida do chefe enche por cima da faixa
		barras.append(r)
		create_tween().tween_property(r, "position:y", 0.0 if i == 0 else vs.y - 56.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.9).timeout
	Game.sfx("impact", 0.0)
	Game.sfx("boss_effort", -2.0)
	shake(12.0)
	Game.flash(Color(0.9, 0.15, 0.05, 0.45), 0.3)
	var partes: PackedStringArray = tr(boss.display_name).split("—")
	var card := VBoxContainer.new()
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.size = Vector2(vs.x, 160)
	card.position = Vector2(0, vs.y * 0.5 - 110)
	card.pivot_offset = Vector2(vs.x * 0.5, 80)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nome := Game.label(partes[0].strip_edges(), 72, Color(1, 0.86, 0.55))
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.add_theme_constant_override("outline_size", 12)
	nome.add_theme_color_override("font_outline_color", Color(0.15, 0.02, 0.02))
	card.add_child(nome)
	if partes.size() > 1:
		var sub := Game.label(partes[1].strip_edges().to_upper(), 22, Color(1, 0.55, 0.4))
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_constant_override("outline_size", 6)
		sub.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		card.add_child(sub)
	card.scale = Vector2(1.6, 1.6)
	card.modulate.a = 0.0
	_ui.add_child(card)
	var tw := create_tween()
	tw.tween_property(card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "modulate:a", 1.0, 0.18)
	await get_tree().create_timer(0.5).timeout
	Game.sfx("chains", -4.0)
	create_tween().tween_property(hud, "boss_fill", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.6).timeout
	var tw2 := create_tween()
	tw2.tween_property(card, "modulate:a", 0.0, 0.35)
	for i in range(2):
		tw2.parallel().tween_property(barras[i], "position:y", -56.0 if i == 0 else vs.y, 0.4)
	await tw2.finished
	card.queue_free()
	for b in barras:
		b.queue_free()
	hud.boss_fill = 1.0
	hud.show_controls = true

func LV_D() -> Dictionary:
	return load("res://src/levels.gd").D

# terra já libertada: a arena está vazia; volta ao refúgio
func _leave_free_land() -> void:
	frozen = true
	player.locked = true
	banner(tr("%s respira em paz... por ora.") % tr(D["nome"]).replace("——", "—").split("—")[-1].strip_edges())
	Game.sfx("victory", -10.0)
	await get_tree().create_timer(2.2).timeout
	Game.data["cp"] = {}
	Game.save()
	Game.goto("level", "vila")

# Luke late antes do golpe mais perigoso do chefe (sinal extra de leitura no celular)
func luke_alert() -> void:
	if luke == null or not is_instance_valid(luke):
		return
	Game.sfx("bark", -4.0)
	load("res://src/fx.gd").spawn(self, "text", luke.position + Vector2(0, -95), {"txt": "!", "col": Color(1, 0.85, 0.3), "life": 0.6})

# ---------------- altares de descanso ----------------
var _altar_tex: Texture2D
func _add_altar(x: float) -> void:
	var done := {"v": false}
	_interactables.append({"rect": Rect2(x - 120, GY - 220, 240, 220), "altar": true, "prompt": "ESPADA: descansar na lanterna", "cb": func(): _rest_at_altar(x, done), "pos": Vector2(x, GY - 210)})
	_altares.append(x)

var _altares: Array = []

func _rest_at_altar(x: float, done: Dictionary) -> void:
	Game.data["cp"] = {"fase": level_id, "x": x}
	Game.save()
	player.heal(99)
	Game.sfx("sino", -6.0, 0.0)
	load("res://src/fx.gd").spawn(self, "ring", Vector2(x, GY - 80), {"col": Color(1, 0.85, 0.5), "r": 120.0, "life": 0.6})
	if not done["v"]:
		done["v"] = true
		banner("Lanterna de descanso — a jornada foi gravada.")
	else:
		toast("Vigor restaurado.")

func _on_boss_defeated() -> void:
	if _boss_done or _dead:
		return
	_boss_done = true
	if _viva and is_instance_valid(_viva):
		_viva.acaba()
	_muda_cor(Color(1.0, 0.985, 0.95), Color(1.0, 0.97, 0.91), 2.5)
	hud.boss = null
	Game.stop_music()
	Game.sfx("victory", -2.0)
	if D["chefe"] != "executor":
		Game.conquista(D["chefe"])
		if not player.levou_dano:
			Game.conquista("intocavel")
	for f in get_tree().get_nodes_in_group("foes"):
		f.die()
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		s.queue_free()
	await get_tree().create_timer(1.0).timeout
	if Game.em_desafio():
		frozen = true
		player.locked = true
		hud.release_all()
		await get_tree().create_timer(0.8).timeout
		Game.desafio_proximo(player.hp)
		return
	if player.carmesim:
		await _carmesim_calm()
	if D["chefe"] == "executor":
		# não é demônio: não conta como selo; o último ato dele custa a vida de Tetsu
		await _tetsu_morte_cena()
		Game.mark("executor_vencido")
		Game.mark("tetsu_morte")
		Game.data["cp"] = {}
		Game.save()
		Game.advance(level_id)
		return
	if D["chefe"] == "shin":
		# não se desfaz: ajoelha-se e a revelação começa (docs/13)
		frozen = false
		await say("fim_shin")
		Game.mark("shin_vencido")
		Game.data["cp"] = {}
		Game.save()
		Game.advance(level_id)
		return
	await say("fim_" + D["chefe"])
	await _sussurro(D["chefe"])
	Game.data["vencidos"].append(D["chefe"])
	Game.data["cp"] = {}
	Game.data["etapa"] = "reward_" + String(D["chefe"])   # (v0.41) fechou o jogo na recompensa: continua dela
	Game.save()
	Game.advance(level_id)

func _on_player_died() -> void:
	_dead = true
	frozen = true
	Game.data["quedas"] = int(Game.data.get("quedas", 0)) + 1
	if Game.em_desafio():
		Game.desafio["hp"] = -1   # recomeça o mesmo demônio com a vida cheia; a queda conta no resultado
	if _arena_on and D.has("chefe"):
		var m: Dictionary = Game.data.get("mortes", {})
		m[D["chefe"]] = int(m.get(D["chefe"], 0)) + 1
		Game.data["mortes"] = m
		Game.save()
	Game.stop_music()
	Game.sfx("loss", -4.0)
	var l := Game.label("VOCÊ CAIU", 54, Color(0.95, 0.2, 0.25))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var vs := get_viewport().get_visible_rect().size
	l.position = Vector2(0, vs.y * 0.38)
	l.size = Vector2(vs.x, 70)
	l.modulate.a = 0.0
	_ui.add_child(l)
	create_tween().tween_property(l, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(0.9).timeout
	Game.goto("level", level_id)

# ---------------- pausa e poderes ----------------
func _cycle_power() -> void:
	if Game.data["poderes"].is_empty() or frozen:
		return
	var p := Game.cycle_power()
	player.apply_outfit()
	Game.sfx("powerup", -6.0)
	Game.flash(Color(Game.POWERS[p]["cor"].r, Game.POWERS[p]["cor"].g, Game.POWERS[p]["cor"].b, 0.35), 0.3)
	load("res://src/fx.gd").spawn(player, "ring", Vector2(0, -70), {"col": Game.POWERS[p]["cor"], "r": 110.0, "life": 0.35})
	toast(Game.POWERS[p]["nome"])

func _toggle_pause() -> void:
	if _pause:
		_pause.queue_free()
		_pause = null
		get_tree().paused = false
		return
	if frozen:
		return
	get_tree().paused = true
	hud.release_all()
	var c := Control.new()
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(dim)
	# (v0.33) duas colunas: antes os últimos botões caíam fora da tela do celular
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 28)
	c.add_child(hb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	hb.add_child(vb)
	var vb2 := VBoxContainer.new()
	vb2.add_theme_constant_override("separation", 10)
	vb2.alignment = BoxContainer.ALIGNMENT_CENTER
	vb2.custom_minimum_size = Vector2(290, 0)
	hb.add_child(vb2)
	vb.add_child(Game.label(tr("PAUSA — ") + tr(D["nome"]), 26, Color(1, 0.9, 0.7)))
	vb.add_child(Game.label(("DEMO GRATUITA · " + Game.VERSION.get_slice(" ", 0)) if Game.DEMO else Game.VERSION, 12, Color(1, 1, 1, 0.5), false))
	var inv := tr("Itens: ")
	if Game.data["itens"].is_empty():
		inv += tr("nenhum")
	else:
		var names := []
		for k in Game.data["itens"]:
			names.append(tr(Game.ITEMS[k]["nome"]))
		inv += ", ".join(names)
	var pw := tr("Poderes: Ren")
	for k in Game.data["poderes"]:
		pw += ", " + tr(Game.POWERS[k]["nome"])
	for fam in Game.FAMILIAS:
		if Game.familia_ativa(fam):
			inv += "\n★ " + tr(Game.FAMILIAS[fam]["nome"]) + ": " + tr(Game.FAMILIAS[fam]["desc"])
	var info := Game.label(inv + "\n" + pw, 15, Color(0.9, 0.88, 0.85), false)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(540, 0)
	vb.add_child(info)
	var golpes := Game.label("GOLPES — espada ×5 combo · segurar ESPADA: golpe carregado · cima+ESPADA: anti-aéreo · baixo+ESPADA: rasteira\nCHUTE ×3: alto, giratório, voadora · sequências (E = espada, C = chute) — E-C-E: Lâmina Giratória · E-E-C: Chute Ascendente · C-C-E: Investida do Ferreiro · C-E-C: Pisão do Trovão\nDEFESA no instante do golpe: aparo perfeito · rolar no golpe: esquiva perfeita · aparos quebram a postura do chefe", 13, Color(1, 0.85, 0.55), false)
	golpes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	golpes.custom_minimum_size = Vector2(540, 0)
	vb.add_child(golpes)
	var fl: Array = Game.fluidez()
	if not fl.is_empty():
		vb.add_child(Game.label(tr("Fluidez nesta fase: média %d FPS · mínima %d FPS") % fl, 13, Color(0.75, 1.0, 0.75, 0.8), false))
	vb2.add_child(Game.button("CONTINUAR", _toggle_pause))
	vb2.add_child(Game.button("OPÇÕES", func(): Game.abrir_opcoes()))
	if not D.get("hub", false) and not Game.em_desafio():   # no desafio, recomeçar encheria a vida sem contar queda
		vb2.add_child(Game.button("RECOMEÇAR FASE", func():
			get_tree().paused = false
			Game.goto("level", level_id)))
		if Game.data["vencidos"].size() > 0 and not level_id in ["cerco", "trono", "memoria"]:
			vb2.add_child(Game.button("VOLTAR AO REFÚGIO", func():
				get_tree().paused = false
				Game.data["cp"] = {}
				Game.goto("level", "vila")))
	vb2.add_child(Game.button("MENU INICIAL", func():
		get_tree().paused = false
		Game.save()
		Game.goto("title")))
	_ui.add_child(c)
	var vs := get_viewport().get_visible_rect().size
	hb.reset_size()
	hb.position = ((vs - hb.size) / 2.0).max(Vector2(6, 6))
	_pause = c
	Game.focar_janela(c)


# ================= v0.13 (DEC-026): profundidade, música que reage, emboscadas, sussurros, memória =================
func _build_foreground() -> void:
	var fg = load("res://src/foreground.gd").new()
	fg.level = self
	fg.GY = GY
	fg.largura = float(D["largura"])
	fg.theme = level_id if level_id in ["torii", "palacio", "vila", "mosteiro", "porto", "laminas", "zafir", "luaroxa"] else ("vila" if level_id == "cerco" else "ferreiros")
	add_child(fg)

func _exit_tree() -> void:
	Game.music_tension(1.0)

var _tension := 1.0
var _tension_want := 1.0
var _tension_scan := 0.0
func _update_tension(dt: float) -> void:
	_tension_scan -= dt
	if _tension_scan <= 0.0 and player:
		_tension_scan = 0.25
		var want := 0.0
		if D.get("hub", false) or D.get("memoria", false) or _arena_on or _amb_on:
			want = 1.0
		else:
			for f in get_tree().get_nodes_in_group("foes"):
				if f.get("dead"):
					continue
				var dv: Vector2 = f.global_position - player.global_position
				if absf(dv.x) < 760.0 and absf(dv.y) < 520.0:
					want = 1.0
					break
		_tension_want = want
	# abre rápido quando o perigo chega; abafa devagar quando passa
	_tension = move_toward(_tension, _tension_want, dt * (1.6 if _tension_want > _tension else 0.3))
	Game.music_tension(_tension)

# ---- emboscadas: pico de tensão no meio da fase (paredes de selo, ondas, depois respiro) ----
var _amb_on := false
var _amb_done := {}
var _amb_cur: Dictionary
var _amb_wave := 0
var _amb_foes: Array = []
var _amb_walls: Array = []
var _amb_x := Vector2.ZERO

func _check_ambush(px: float) -> void:
	if _amb_on or (D.has("chefe") and Game.data["vencidos"].has(D["chefe"])):
		return
	for a in D.get("emboscadas", []):
		if _amb_done.has(a["x"]):
			continue
		if px >= a["x"] and px < a["x1"]:
			_start_ambush(a)
			return

func _start_ambush(a: Dictionary) -> void:
	_amb_on = true
	_amb_done[a["x"]] = true
	_amb_cur = a
	_amb_wave = 0
	_amb_x = Vector2(a["x0"], a["x1"])
	_amb_walls.append(_static_rect(a["x0"] - 100.0, GY - 3000.0, 100.0, 3000.0, 1))
	_amb_walls.append(_static_rect(a["x1"], GY - 3000.0, 100.0, 3000.0, 1))
	_amb_drop = Time.get_ticks_msec() / 1000.0
	get_tree().create_timer(0.35).timeout.connect(func():
		for xx in [a["x0"], a["x1"]]:
			for k in range(4):
				load("res://src/fx.gd").spawn(self, "dust", Vector2(xx + randf_range(-50, 50), GY - 20.0), {"r": 80.0, "life": 0.6})
		Game.sfx("slam", -2.0)
		shake(10.0))
	banner("EMBOSCADA!")
	Game.sfx("impact", -2.0)
	Game.sfx("chains", -6.0)
	shake(8.0)
	luke_alert()
	await get_tree().create_timer(0.5).timeout
	_next_wave()

func _next_wave() -> void:
	var ondas: Array = _amb_cur["ondas"]
	if _amb_wave >= ondas.size():
		_end_ambush()
		return
	_amb_foes = []
	for f in ondas[_amb_wave]:
		var y: float = GY - (float(f[2]) if f.size() > 2 else 0.0) - 2.0
		var e = spawn_enemy(f[0], f[1], y, f[3] if f.size() > 3 else "")
		e.defeated.connect(_on_amb_foe_dead)
		_amb_foes.append(e)
		load("res://src/fxsprite.gd").play(self, "choque", Vector2(f[1], y), {"scale_px": 1.6, "tint": Color(1, 0.3, 0.25)})
	_amb_wave += 1

func _on_amb_foe_dead() -> void:
	await get_tree().process_frame
	for e in _amb_foes:
		if is_instance_valid(e) and not e.dead:
			return
	_amb_foes = []
	await get_tree().create_timer(0.7).timeout
	if _amb_on:
		_next_wave()

func _end_ambush() -> void:
	for w in _amb_walls:
		w.queue_free()
	_amb_walls.clear()
	_amb_on = false
	_amb_fall = Time.get_ticks_msec() / 1000.0
	Game.sfx("break", -2.0)
	Game.sfx("victory", -10.0)
	toast("Respira. O caminho está livre.")
	spawn_pickup("cura", player.global_position + Vector2(player.facing * 90.0, -60.0))
	spawn_pickup("ki", player.global_position + Vector2(player.facing * 150.0, -60.0))

var _amb_drop := 0.0
var _amb_fall := -1.0
func _draw_amb_walls() -> void:
	# barricadas de toras com talismãs das Sete Casas: caem do alto, fecham a passagem
	if not _amb_on and _amb_fall < 0.0:
		return
	var tex := prop("barricada")
	if tex == null:
		return
	var hh := 430.0
	var ww := hh * tex.get_width() / tex.get_height()
	var drop := clampf((Time.get_ticks_msec() / 1000.0 - _amb_drop) / 0.35, 0.0, 1.0)
	var yoff := -(1.0 - drop * drop) * 700.0
	var a := 1.0
	var tilt := 0.0
	if _amb_fall >= 0.0:
		var f := clampf((Time.get_ticks_msec() / 1000.0 - _amb_fall) / 0.6, 0.0, 1.0)
		a = 1.0 - f
		tilt = f * 0.5
		if f >= 1.0:
			_amb_fall = -1.0
	for side in [-1, 1]:
		var x: float = _amb_x.x - ww * 0.6 if side < 0 else _amb_x.y - ww * 0.4
		var base := Vector2(x + ww / 2.0, GY + 4.0)
		draw_set_transform(base, tilt * side, Vector2.ONE)
		draw_texture_rect(tex, Rect2(-ww / 2.0, -hh + yoff, ww, hh), false, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- o vilão observa: sussurro do Shin-Oni depois de cada chefe (planta o final) ----
func _sussurro(ch: String) -> void:
	var key := "sussurro_" + ch
	if not LV_D().has(key) or Game.seen(key):
		return
	Game.mark(key)
	Game.save()
	var cr := ColorRect.new()
	cr.color = Color(0.22, 0.0, 0.03, 0.0)
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(cr)
	var tw := create_tween()
	tw.tween_property(cr, "color:a", 0.6, 0.9)
	Game.sfx("evil_laugh", -12.0)
	shake(5.0)
	await tw.finished
	await say(key)
	var t2 := create_tween()
	t2.tween_property(cr, "color:a", 0.0, 0.6)
	await t2.finished
	cr.queue_free()

# ---- memória jogável: a noite do portão, depois do primeiro chefe (culpa real do Ren) ----
func _build_memory_filter() -> void:
	var l := CanvasLayer.new()
	l.layer = 2
	add_child(l)
	var cr := ColorRect.new()
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://src/memoria.gdshader")
	cr.material = m
	l.add_child(cr)
	# vultos do povo daquela noite, transparentes, apontando para o ferreiro
	for i in range(9):
		var x := 500.0 + i * 300.0 + randf_range(-40, 40)
		var ks := _ald_list()
		_ghosts.append([x, _ald_tex(ks[i % ks.size()]) if not ks.is_empty() else null, i % 2 == 0])

var _ghosts: Array = []
func _draw_ghosts() -> void:
	for g in _ghosts:
		var t: Texture2D = g[1]
		if t == null:
			continue
		var hh := 136.0
		var ww := t.get_width() * hh / t.get_height()
		var a := 0.22 + 0.08 * sin(Time.get_ticks_msec() * 0.002 + g[0])
		var r := Rect2(g[0] - ww / 2.0, GY - hh, ww, hh)
		if g[2]:
			# espelhado: x -> 2*g0 - x
			draw_set_transform(Vector2(g[0] * 2.0, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect(t, r, false, Color(0.75, 0.85, 1.0, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

const _VOZES := {
	"memoria_1": ["Foi ele! O ferreiro!", "Ele abriu o portão...", "Minha filha estava lá fora..."],
	"memoria_2": ["Os selos se romperam por causa dele.", "Herói? Ele soltou os demônios!", "Ren... por quê?"],
	"memoria_3": ["Você nos salvou... e condenou o mundo.", "As Casas mentem. Mas não mentem em tudo.", "Ouve a corrente rangendo, ferreiro?"],
}
func _whisper(id: String) -> void:
	var vs: Array = _VOZES.get(id, [])
	Game.sfx("chains", -14.0)
	for i in vs.size():
		var p := player.global_position + Vector2(randf_range(-260, 260), -230.0 - i * 46.0)
		load("res://src/fx.gd").spawn(self, "text", p, {"txt": vs[i], "col": Color(0.85, 0.9, 1.0, 0.9), "life": 2.6})
		await get_tree().create_timer(0.9).timeout

func _memory_gate() -> void:
	await say("memoria_porta")
	var gx: float = D["portao_x"]
	var done := {"v": false}
	_interactables.append({"rect": Rect2(gx - 260, GY - 300, 300, 300), "prompt": "ESPADA: romper o eixo-mestre", "pos": Vector2(gx - 120, GY - 250), "cb": func():
		if done["v"]:
			return
		done["v"] = true
		_memory_break()})

func _memory_break() -> void:
	frozen = true
	player.locked = true
	player.pose("finisher")
	Game.sfx("slash3", 0.0)
	Game.sfx("chains", 0.0)
	Game.sfx("impact", 0.0)
	Game.flash(Color(1, 0.15, 0.1, 0.85), 0.6)
	shake(20.0)
	_gate_open = true
	_gate_glow = 1.0
	# a lembrança inteira, em pintura: o eixo partido, o povo fugindo, os demônios surgindo
	var art := TextureRect.new()
	art.texture = load("res://assets/story/portao_eixo.jpg")
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.modulate.a = 0.0
	_ui.add_child(art)
	create_tween().tween_property(art, "modulate:a", 1.0, 0.5)
	await get_tree().create_timer(1.0).timeout
	Game.sfx("evil_laugh", -6.0)
	await say("memoria_fim")
	Game.advance("memoria")


# ---------------- aldeões no estilo do Ren, animados (v0.14) ----------------
const ALDEOES := ["erveira", "arroz_avental", "arroz_vermelho", "carregador", "idosa", "mae", "mendigo", "menino", "pescador", "velho_verde"]
func _ald_list() -> Array:
	var out: Array = []
	for k in ALDEOES:
		if ResourceLoader.exists("res://assets/sprites/ald_%s/ald_%s.json" % [k, k]) or FileAccess.file_exists("res://assets/sprites/ald_%s/ald_%s.json" % [k, k]):
			out.append(k)
	return out

func _villager(kind: String, pos: Vector2, facing_: int, anim := "idle", spd := 1.0) -> Node2D:
	var a = load("res://src/actor_sprite.gd").new()
	a.setup("ald_" + kind)
	a.set_facing(facing_)
	a.play_anim(anim, true, spd)
	# altura real (Ren 150 px = 1,75 m): adulto ~1,62 m, carregador alto, idosa curvada, menino de 10 anos ~1,38 m
	var fig: float = {"menino": 112.0, "idosa": 132.0, "carregador": 150.0, "mendigo": 148.0}.get(kind, 146.0)
	var alvo: float = {"menino": 118.0, "idosa": 130.0, "carregador": 150.0}.get(kind, randf_range(136.0, 144.0))
	a.scale = Vector2.ONE * (alvo / fig)
	a.position = pos
	add_child(a)
	return a

# quadro parado do aldeão, recortado (para desenhar fantasmas)
func _ald_tex(kind: String) -> Texture2D:
	var p := "res://assets/sprites/ald_%s/idle_00.png" % kind
	if not ResourceLoader.exists(p):
		return null
	var t: Texture2D = load(p)
	var at := AtlasTexture.new()
	at.atlas = t
	at.region = Rect2(t.get_image().get_used_rect())
	return at


# ---- curativo do Luke: faixa rasgada voando até o pescoço; gotas do ferimento ----
var _luke_ferido := false
func _tira_de_pano(a: Vector2, b: Vector2) -> void:
	var tira := Line2D.new()
	tira.width = 7.0
	tira.default_color = Color(0.78, 0.08, 0.12)
	tira.z_index = 15
	tira.points = PackedVector2Array([Vector2(-16, 0), Vector2(-5, 3), Vector2(6, -2), Vector2(16, 1)])
	tira.position = a
	add_child(tira)
	var tw := create_tween()
	tw.tween_property(tira, "position", b, 0.5).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(tira, "rotation", 0.6, 0.5)
	tw.tween_property(tira, "scale", Vector2(0.4, 0.4), 0.3)
	tw.tween_callback(tira.queue_free)

func _draw_luke_ferido() -> void:
	if not _luke_ferido or luke == null:
		return
	var p: Vector2 = luke.position
	for i in range(5):
		draw_circle(p + Vector2(-14 + i * 7, -2 + (i % 2) * 2), 2.5, Color(0.55, 0.02, 0.05, 0.9))
	var drip := fmod(Time.get_ticks_msec() * 0.001, 1.2) / 1.2
	draw_circle(p + Vector2(6, -44 + drip * 40.0), 2.0, Color(0.65, 0.03, 0.06, 1.0 - drip))


# ================= v0.16: Duelo do Ferreiro, golpe com retrato, Luke ao resgate =================
# DUELO: antes do chefe, os dois parados no vento. Espere o sinal e ATAQUE no instante certo.
func _duelo() -> void:
	if boss == null or OS.get_cmdline_user_args().has("--semduelo"):
		return
	frozen = true
	player.locked = true
	hud.release_all()
	player.velocity = Vector2.ZERO
	player.pose("idle")
	var top := ColorRect.new()
	var bot := ColorRect.new()
	for r in [top, bot]:
		r.color = Color(0, 0, 0, 1)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ui.add_child(r)
	var vs := get_viewport().get_visible_rect().size
	top.size = Vector2(vs.x, 0)
	bot.position = Vector2(0, vs.y)
	bot.size = Vector2(vs.x, 0)
	var tw := create_tween()
	tw.tween_property(top, "size:y", vs.y * 0.13, 0.4)
	tw.parallel().tween_property(bot, "position:y", vs.y * 0.87, 0.4)
	tw.parallel().tween_property(bot, "size:y", vs.y * 0.13, 0.4)
	var lbl := Game.label("DUELO — espere o sinal e toque ESPADA", 22, Color(1, 0.9, 0.7))
	lbl.position = Vector2(vs.x * 0.5 - 220, vs.y * 0.03)
	_ui.add_child(lbl)
	Game.sfx("whisper", -6.0)
	await get_tree().create_timer(0.6).timeout
	var wait := randf_range(1.4, 3.0)
	var t := 0.0
	var sinal := false
	var res := ""
	var mark: Label
	while res == "":
		await get_tree().process_frame
		t += get_process_delta_time()
		if not sinal and t >= wait:
			sinal = true
			Game.sfx("sino", 2.0)
			Game.flash(Color(1, 1, 1, 0.5), 0.12)
			mark = Game.label("!", 96, Color(1, 0.25, 0.2))
			mark.position = Vector2(vs.x * 0.5 - 20, vs.y * 0.25)
			_ui.add_child(mark)
		if hud.attack_pressed or hud.kick_pressed:
			res = "ok" if sinal and t - wait <= 0.5 else "cedo"
		elif sinal and t - wait > 0.5:
			res = "tarde"
	if mark:
		mark.queue_free()
	var bx: float = boss.global_position.x
	if res == "ok":
		# um corte só: Ren atravessa o chefe
		var dir := 1.0 if bx > player.global_position.x else -1.0
		player.pose("finisher")
		Game.sfx("slash3", 2.0)
		Game.flash(Color(1, 0.95, 0.85, 0.9), 0.25)
		var t2 := create_tween()
		t2.tween_property(player, "global_position:x", bx + dir * 170.0, 0.12)
		await t2.finished
		player.facing = -int(dir)
		player.spr.set_facing(player.facing)
		hitstop(0.35)
		shake(16.0)
		load("res://src/fx.gd").spawn(self, "slash", Vector2(bx, GY - 110), {"dir": int(dir), "col": Color(1, 0.9, 0.6), "r": 260.0, "life": 0.4})
		boss.take_hit(maxi(4, int(boss.hp_max * 0.15)), int(dir), "katana")
		boss.add_posture(60.0)
		banner("DUELO VENCIDO! O primeiro sangue é seu.")
	else:
		banner("Cedo demais!" if res == "cedo" else "Lento demais!")
		Game.sfx("slash2", 0.0)
		player.take_damage(1, bx, boss)
	await get_tree().create_timer(0.8).timeout
	var t3 := create_tween()
	t3.tween_property(top, "size:y", 0.0, 0.3)
	t3.parallel().tween_property(bot, "position:y", vs.y, 0.3)
	t3.parallel().tween_property(lbl, "modulate:a", 0.0, 0.3)
	await t3.finished
	top.queue_free()
	bot.queue_free()
	lbl.queue_free()
	player.pose("idle")
	frozen = false
	player.locked = false

# GOLPE ESPECIAL com retrato em tela cheia (estilo KOF): tudo congela meio segundo
func super_cutin(nome: String, carm := false) -> void:
	if nome == "" or OS.get_cmdline_user_args().has("--gravar"):
		return   # (comercial) sem o letreiro na gravação: o vídeo nomeia o poder
	var vs := get_viewport().get_visible_rect().size
	var c := Control.new()
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(c)
	var band := ColorRect.new()
	band.color = Color(0.05, 0.0, 0.02, 0.85)
	band.position = Vector2(0, vs.y * 0.3)
	band.size = Vector2(vs.x, vs.y * 0.36)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(band)
	for k in range(4):
		var st := ColorRect.new()
		st.color = Color(0.9, 0.08 + k * 0.05, 0.08, 0.7 - k * 0.12)
		st.position = Vector2(-vs.x, vs.y * 0.32 + k * vs.y * 0.08)
		st.size = Vector2(vs.x * 1.2, 6.0 + k * 3.0)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(st)
		var ts := c.create_tween().set_ignore_time_scale(true)
		ts.tween_property(st, "position:x", vs.x * 0.2, 0.25 + k * 0.05)
	var face := TextureRect.new()
	face.texture = Game.retrato_ren()
	face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.size = Vector2(vs.y * 0.36, vs.y * 0.36)
	face.position = Vector2(-face.size.x, vs.y * 0.3)
	face.modulate = Color(1, 0.55, 0.5) if carm else Color.WHITE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(face)
	var lb := Game.label(nome, 40, Color(1, 0.88, 0.5))
	lb.position = Vector2(vs.x, vs.y * 0.43)
	# nome comprido (ex.: Reflexo do Ferreiro) encolhe para caber ao lado do rosto
	var _larg: float = vs.x * 0.88 - vs.y * 0.36 - 40.0
	var _nec: float = lb.get_combined_minimum_size().x
	if _nec > _larg:
		lb.scale = Vector2.ONE * (_larg / _nec)
	c.add_child(lb)
	Engine.time_scale = 0.05
	Game.sfx("power", 0.0)
	var tw := c.create_tween().set_ignore_time_scale(true)
	tw.tween_property(face, "position:x", vs.x * 0.12, 0.16).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(lb, "position:x", vs.x * 0.12 + face.size.x + 24.0, 0.2).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.42)
	tw.tween_property(c, "modulate:a", 0.0, 0.12)
	await tw.finished
	if not _no_final():
		Engine.time_scale = 1.0   # (v0.43) se o golpe matou o chefe, o golpe final já cuida do tempo
	c.queue_free()

# LUKE AO RESGATE: uma vez por fase, quando Ren cairia, o Luke morde o inimigo e o arrasta
var _luke_salvou := false
func luke_resgate(src: Node) -> bool:
	if Game.em_desafio():
		return false
	if _luke_salvou or luke == null or not _luke_free or D.get("hub", false):
		return false
	_luke_salvou = true
	Game.conquista("luke")
	var alvo = src if src and is_instance_valid(src) and src.has_method("take_hit") else null
	if alvo == null:
		var best := 99999.0
		for f in get_tree().get_nodes_in_group("foes"):
			if not f.get("dead") and absf(f.global_position.x - player.global_position.x) < best:
				best = absf(f.global_position.x - player.global_position.x)
				alvo = f
	Game.sfx("bark", 2.0)
	Game.flash(Color(1, 0.9, 0.7, 0.6), 0.3)
	hitstop(0.2)
	toast("O LUKE TE SALVOU!")
	if alvo:
		var ax: float = alvo.global_position.x
		luke.spr.set_facing(1 if ax > luke.position.x else -1)
		luke.spr.play_anim("run", true, 1.6)
		var tw := create_tween()
		tw.tween_property(luke, "position:x", ax - 40.0 * signf(ax - luke.position.x), 0.18)
		tw.tween_callback(func():
			Game.sfx("bark", 4.0)
			Game.sfx("hit1", 0.0)
			load("res://src/fxsprite.gd").play(self, "acerto", alvo.global_position + Vector2(0, -60), {"scale_px": 2.2})
			if is_instance_valid(alvo) and not alvo.get("dead"):
				alvo.take_hit(3, 1 if ax > player.global_position.x else -1, "rasteira")
				alvo.set("stun_t", 1.6)
			shake(10.0))
	return true


# ================= v0.16/v0.21: a masmorra (Ren preso na cela do fundo, o cão traz as chaves) =================
# (v0.21) Ren fica DENTRO da cela pintada no fundo: as grades dela foram recortadas da arte do
# cenário e desenhadas na frente dele; a porta da cela abre pela dobradiça e ele sai para a frente.
var _cela_layer: CanvasLayer
var _cela_mirror: Node2D
var _cela_door: Sprite2D
var _ren_cela: Node2D
var _chaves: Node2D
const CELA_TX := Vector2(65, 193)     # canto da cela na textura do fundo (masmorra.png)
const CELA_PISO := 91.0               # chão dentro da cela (px da textura, a partir do canto)
const CELA_REN_TX := 44.0             # onde Ren espera, dentro da cela
const CELA_PORTA_TX := 26.0           # dobradiça da porta da cela
const CELA_ESCALA := 0.74             # Ren lá no fundo (mais longe = menor)
const CHAVE_X := 980.0

func _setup_masmorra() -> void:
	var inner := Sprite2D.new()
	inner.texture = prop("cela_interior")
	inner.centered = false
	inner.position = CELA_TX
	_bg.add_child(inner)
	_cela_layer = CanvasLayer.new()
	_cela_layer.layer = 1
	add_child(_cela_layer)
	_cela_mirror = Node2D.new()
	_cela_mirror.modulate = _bg.modulate
	_cela_layer.add_child(_cela_mirror)
	var g := Sprite2D.new()
	g.texture = prop("cela_grade")
	g.centered = false
	g.position = CELA_TX
	_cela_mirror.add_child(g)
	_cela_door = Sprite2D.new()
	_cela_door.texture = prop("cela_porta_bg")
	_cela_door.centered = false
	_cela_door.position = CELA_TX + Vector2(CELA_PORTA_TX, 0)
	_cela_mirror.add_child(_cela_door)
	# o Ren de verdade fica escondido; quem aparece na cela é um sprite dele, menor (lá no fundo)
	_ren_cela = load("res://src/actor_sprite.gd").new()
	_ren_cela.setup("ren")
	_ren_cela.play_anim("idle")
	_ren_cela.set_facing(1)
	_ren_cela.modulate = Color(0.9, 0.86, 0.86)
	add_child(_ren_cela)
	_spawn_luke(Vector2(330.0, GY))
	luke.set_skin("luke_rua")
	luke.target = null
	luke.spr.set_facing(-1)
	_chaves = Node2D.new()
	_chaves.position = Vector2(CHAVE_X, GY - 96.0)
	_chaves.z_index = 4
	_chaves.set_script(load("res://src/chaves.gd"))
	add_child(_chaves)

# ponto da textura do fundo -> posição no mundo
func _bg_to_world(tx: Vector2) -> Vector2:
	var scr: Vector2 = _bg.position + tx * _bg.scale
	return get_viewport().get_canvas_transform().affine_inverse() * scr

var _ren_na_cela := true
func _sync_cela() -> void:
	if _cela_mirror == null or _bg == null:
		return
	_cela_mirror.position = _bg.position
	_cela_mirror.scale = _bg.scale
	if _ren_cela and player and player.spr.visible:
		player.spr.visible = false
	if _ren_cela and _ren_na_cela:
		_ren_cela.position = _bg_to_world(CELA_TX + Vector2(CELA_REN_TX, CELA_PISO))
		_ren_cela.scale = Vector2.ONE * CELA_ESCALA

func _intro_masmorra() -> void:
	frozen = true
	player.locked = true
	hud.release_all()
	player.facing = 1
	player.spr.set_facing(1)
	Game.sfx("bark", -4.0)
	await say("intro_masmorra")
	frozen = true
	player.locked = true
	var porta_mundo := _bg_to_world(CELA_TX + Vector2(CELA_PORTA_TX + 25.0, CELA_PISO))
	# o cão corre até a mesa do carcereiro, salta e pega o molho de chaves
	luke.spr.set_facing(1)
	luke.spr.play_anim("run", true, 1.2)
	var tw := create_tween()
	tw.tween_property(luke, "position:x", CHAVE_X - 30.0, 1.1)
	await tw.finished
	luke.spr.play_anim("idle")
	var hop := create_tween()
	hop.tween_property(luke, "position:y", GY - 70.0, 0.2).set_trans(Tween.TRANS_SINE)
	hop.tween_property(luke, "position:y", GY, 0.25).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.2).timeout
	Game.sfx("pickup", -2.0)
	_chaves.reparent(luke)
	_chaves.position = Vector2(26, -40)
	await hop.finished
	# volta correndo com as chaves na boca até a frente da cela
	luke.spr.set_facing(-1)
	luke.spr.play_anim("run", true, 1.2)
	var tw2 := create_tween()
	tw2.tween_property(luke, "position:x", porta_mundo.x + 40.0, 1.0)
	await tw2.finished
	luke.spr.play_anim("idle")
	Game.sfx("bark", -6.0)
	# Ren vai até a porta, estica o braço pelas grades e pega as chaves
	_ren_cela.play_anim("run", true, 0.8)
	var tr := create_tween()
	tr.tween_method(func(v: float): _ren_cela.position = _bg_to_world(CELA_TX + Vector2(v, CELA_PISO)), CELA_REN_TX, CELA_PORTA_TX + 26.0, 0.35)
	_ren_na_cela = false
	await tr.finished
	_ren_cela.play_anim("idle")
	_chaves.queue_free()
	Game.sfx("cela_porta", 0.0)   # (v0.25) chave na fechadura + porta de ferro rangendo (ElevenLabs)
	await get_tree().create_timer(0.35).timeout
	# a porta da cela gira na dobradiça e abre
	var t3 := create_tween()
	t3.tween_property(_cela_door, "scale:x", 0.32, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t3.parallel().tween_property(_cela_door, "modulate", Color(0.6, 0.55, 0.55), 0.55)
	await t3.finished
	# Ren sai da cela: do fundo para a frente da cena (cresce até o tamanho normal)
	var dest := Vector2(porta_mundo.x - 10.0, GY)
	player.global_position = Vector2(dest.x, GY - 4.0)
	_ren_cela.play_anim("run", true, 0.9)
	var t4 := create_tween().set_parallel(true)
	t4.tween_property(_ren_cela, "position", dest, 0.6).set_trans(Tween.TRANS_SINE)
	t4.tween_property(_ren_cela, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	t4.tween_property(_ren_cela, "modulate", Color.WHITE, 0.6)
	await t4.finished
	_ren_cela.queue_free()
	_ren_cela = null
	player.spr.visible = true
	# as grades voltam para o fundo (agora Ren passa na frente delas)
	for n in _cela_mirror.get_children():
		n.reparent(_bg, false)
	_cela_mirror.queue_free()
	_cela_mirror = null
	await say("masmorra_chave")
	Game.sfx("bark", -6.0)
	luke.spr.set_facing(1)
	luke.spr.play_anim("run", true, 1.1)
	var t5 := create_tween()
	t5.tween_property(luke, "position:x", 2420.0, 3.0)
	t5.tween_callback(func(): luke.spr.play_anim("idle"))
	frozen = false
	player.locked = false
	banner("Siga o cão para fora da masmorra.")

func _saida_masmorra() -> void:
	frozen = true
	player.locked = true
	hud.release_all()
	Game.sfx("step1", -4.0)
	var cr := ColorRect.new()
	cr.color = Color(0, 0, 0, 0)
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(cr)
	var tw := create_tween()
	tw.tween_property(cr, "color:a", 1.0, 0.8)
	await tw.finished
	Game.advance("masmorra")

# ---------------- v0.20: a escolha final (jogável) ----------------
# Bigorna à esquerda (reforjar o selo e abrir mão dos poderes) e trono à direita (a máscara).
# Escolher = ir até um deles e ATACAR duas vezes (a segunda confirma).
var _escolha_pend := ""
var _escolha_t := 0.0
var _escolhido := false

func _setup_escolha() -> void:
	# o ferreiro antigo, ajoelhado no meio do salão
	var a = load("res://src/actor_sprite.gd").new()
	a.setup("antigo" if FileAccess.file_exists("res://assets/sprites/antigo/antigo.json") else "shin")
	if a.has_anim("ajoelhado"):
		a.play_anim("ajoelhado")
	elif a.has_anim("ajoelha"):
		a.play_anim("ajoelha", true, 0.6)
	a.position = Vector2(1080.0, GY)
	a.set_facing(-1)
	a.z_index = 0
	if not FileAccess.file_exists("res://assets/sprites/antigo/antigo.json"):
		a.scale = Vector2(0.86, 0.86)
		a.modulate = Color(0.55, 0.5, 0.5, 0.95)
	add_child(a)
	for e in [["bigorna", 330.0, 170.0], ["trono", 1580.0, 300.0]]:
		var n := Node2D.new()
		n.position = Vector2(e[1], GY)
		n.z_index = 0
		add_child(n)
		var nome: String = e[0]
		var hh: float = e[2]
		n.draw.connect(func():
			var tt := prop(nome)
			if tt == null:
				return
			var ww := hh * tt.get_width() / float(tt.get_height())
			var pts := PackedVector2Array()
			for i in range(18):
				var ang := TAU * i / 18.0
				pts.append(Vector2(cos(ang) * ww * 0.5, sin(ang) * 6.0 + 2.0))
			n.draw_colored_polygon(pts, Color(0, 0, 0, 0.4))
			var glow := Color(1, 0.6, 0.25, 0.06) if nome == "bigorna" else Color(1, 0.15, 0.1, 0.07)
			for r in [120.0, 80.0, 45.0]:
				n.draw_circle(Vector2(0, -hh * 0.5), r, glow)
			n.draw_texture_rect(tt, Rect2(-ww / 2.0, -hh + 4.0, ww, hh), false))
		n.queue_redraw()
	_interactables.append({"rect": Rect2(150, GY - 260, 360, 260), "prompt": "ESPADA: reforjar o selo", "cb": func(): _escolhe("bom"), "pos": Vector2(330, GY - 230)})
	_interactables.append({"rect": Rect2(1400, GY - 340, 360, 340), "prompt": "ESPADA: sentar no trono", "cb": func(): _escolhe("ruim"), "pos": Vector2(1580, GY - 330)})

func _process_escolha(dt: float) -> void:
	_escolha_t = maxf(0.0, _escolha_t - dt)
	if _escolha_t <= 0.0:
		_escolha_pend = ""

func _escolhe(qual: String) -> void:
	if _escolhido:
		return
	if _escolha_pend != qual or _escolha_t <= 0.0:
		_escolha_pend = qual
		_escolha_t = 4.0
		Game.sfx("ui_ok", -6.0)
		if qual == "bom":
			toast("Reforjar o selo: Ren abre mão de TODOS os poderes dos demônios. Toque ESPADA de novo para confirmar.")
		else:
			toast("Sentar no trono: a máscara será sua. Toque ESPADA de novo para confirmar.")
		return
	_escolhido = true
	frozen = false
	player.locked = true
	player.velocity = Vector2.ZERO
	if qual == "bom":
		await _final_bom()
	else:
		await _final_ruim()

func _final_bom() -> void:
	await say("escolha_bom")
	player.locked = true
	# Ren vai até a bigorna
	player.spr.play_anim("run", true, 1.0)
	player.spr.set_facing(-1)
	var twb := create_tween()
	twb.tween_property(player, "global_position:x", 480.0, maxf(0.3, absf(player.global_position.x - 480.0) / 500.0))
	await twb.finished
	player.spr.play_anim("idle")
	await get_tree().create_timer(0.3).timeout
	var FX = load("res://src/fx.gd")
	var bx := Vector2(330.0, GY - 120.0)
	Game.music("vila", -10.0)
	# cada poder sai do peito de Ren como uma brasa colorida e entra na bigorna
	var poderes: Array = Game.data.get("poderes", []).duplicate()
	for pk in poderes:
		var info: Dictionary = Game.POWERS.get(pk, {})
		var col: Color = info.get("cor", Color(1, 0.6, 0.3))
		var orb := Node2D.new()
		orb.position = player.global_position + Vector2(0, -100)
		orb.z_index = 40
		add_child(orb)
		orb.draw.connect(func():
			orb.draw_circle(Vector2.ZERO, 30.0, Color(col.r, col.g, col.b, 0.25))
			orb.draw_circle(Vector2.ZERO, 14.0, col)
			orb.draw_circle(Vector2.ZERO, 6.0, Color.WHITE))
		orb.queue_redraw()
		FX.spawn(self, "text", player.global_position + Vector2(0, -190), {"txt": String(info.get("nome", pk)), "col": col, "life": 0.9})
		Game.sfx("absorb", -6.0)
		var tw := create_tween()
		tw.tween_property(orb, "position", bx, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw.finished
		orb.queue_free()
		Game.sfx("anvil", -2.0)
		FX.spawn(self, "spark", bx, {"col": col, "r": 120.0, "life": 0.35})
		shake(4.0)
		await get_tree().create_timer(0.2).timeout
	Game.data["poderes"] = []
	Game.data["equipado"] = ""
	Game.flash(Color(1, 0.95, 0.8, 0.85), 0.8)
	Game.sfx("victory", -2.0)
	await get_tree().create_timer(1.2).timeout
	Game.mark("final_bom")
	Game.data["etapa"] = "final_bom"
	Game.save()
	Game.goto("story", "final_bom")

func _final_ruim() -> void:
	await say("escolha_ruim")
	player.locked = true
	player.spr.play_anim("run", true, 1.0)
	player.spr.set_facing(1)
	var tw := create_tween()
	tw.tween_property(player, "global_position:x", 1500.0, maxf(0.3, (1500.0 - player.global_position.x) / 500.0))
	await tw.finished
	player.spr.play_anim("idle")
	Game.stop_music()
	Game.sfx("evil_laugh", 0.0)
	Game.sfx("baku_laugh", -6.0)
	for k in range(3):
		load("res://src/fx.gd").spawn(self, "ring", player.global_position + Vector2(0, -100), {"col": Color(1, 0.15, 0.1), "r": 200.0 + k * 140.0, "life": 0.6})
		shake(8.0)
		await get_tree().create_timer(0.25).timeout
	player.spr.modulate = Color(1, 0.35, 0.3)
	Game.flash(Color(0.8, 0.05, 0.05, 0.9), 1.0)
	await get_tree().create_timer(1.4).timeout
	Game.mark("final_ruim")
	Game.data["etapa"] = "final_ruim"
	Game.save()
	Game.goto("story", "final_ruim")
