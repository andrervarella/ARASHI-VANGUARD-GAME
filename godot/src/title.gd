extends CanvasLayer
# Tela-título: arte oficial da capa, pétalas caindo e menu.

var _bg: TextureRect
var _logo: TextureRect
var _t := 0.0
var _menu: HBoxContainer
var _creditos: Control
var _menu2: HBoxContainer   # (v0.33) segunda linha: opções, conquistas, desafio, créditos
var _press: Label
var _started := false
var _langs: HBoxContainer
var _gancho: Label

func _ready() -> void:
	Game.preload_remote_sfx()
	# fundo: a mesma arte ampliada e escurecida preenche as sobras da tela larga
	var back := TextureRect.new()
	back.texture = load("res://assets/ui/title.jpg")
	back.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.modulate = Color(0.25, 0.2, 0.25)
	add_child(back)
	# a arte inteira, sem cortar nada
	_bg = TextureRect.new()
	_bg.texture = load("res://assets/ui/title.jpg")
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.pivot_offset = Vector2(480, 270)
	add_child(_bg)
	# (v0.36) a pintura vem sem letreiro; o logotipo oficial fica preso a ela (mesmo zoom, em qualquer tela)
	_logo = TextureRect.new()
	_logo.texture = load("res://assets/ui/logo_alpha.png")
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(_logo)
	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0, 0, 0, 0)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	# pétalas
	var pet := CPUParticles2D.new()
	pet.amount = 40
	pet.lifetime = 7.0
	pet.preprocess = 7.0
	pet.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pet.emission_rect_extents = Vector2(700, 10)
	pet.position = Vector2(480, -20)
	pet.direction = Vector2(0.4, 1)
	pet.spread = 25
	pet.gravity = Vector2(10, 30)
	pet.initial_velocity_min = 30
	pet.initial_velocity_max = 70
	pet.angular_velocity_min = -120
	pet.angular_velocity_max = 120
	pet.scale_amount_min = 3
	pet.scale_amount_max = 6
	pet.color = Color(0.85, 0.08, 0.15, 0.9)
	add_child(pet)
	# menu
	_menu = HBoxContainer.new()
	_menu.add_theme_constant_override("separation", 10)
	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_menu)
	_menu2 = HBoxContainer.new()
	_menu2.add_theme_constant_override("separation", 10)
	add_child(_menu2)
	if Game.has_save():
		_menu.add_child(Game.button("CONTINUAR", _on_continue, 18))
	_menu.add_child(Game.button("NOVO JOGO", _on_new, 18))
	if Game.desafio_liberado():
		_menu.add_child(Game.button("DESAFIO DOS DEMÔNIOS", _on_desafio, 18))
	_menu2.add_child(Game.button("OPÇÕES", func(): Game.sfx("ui_ok"); Game.abrir_opcoes(), 15))
	if not Game.DEMO:
		_menu2.add_child(Game.button("CONQUISTAS", Game.abrir_conquistas, 15))
	_menu2.add_child(Game.button("CRÉDITOS", _on_credits, 15))
	if OS.has_feature("pc") and not OS.has_feature("web"):
		_menu2.add_child(Game.button("SAIR", func(): get_tree().quit(), 15))
	# (v0.25) idioma: português / inglês / chinês (legendas e narração seguem a escolha)
	_langs = HBoxContainer.new()
	_langs.add_theme_constant_override("separation", 6)
	add_child(_langs)
	_monta_langs()
	var ver := Game.label("DEMO GRATUITA" if Game.DEMO else Game.VERSION, 15 if Game.DEMO else 13, Color(1, 0.8, 0.35, 0.9) if Game.DEMO else Color(1, 1, 1, 0.55), false)
	ver.position = Vector2(12, 8)
	add_child(ver)
	if Game.DEMO:
		_gancho = Game.label("Derrote o primeiro demônio e roube o poder dele.", 17, Color(1, 0.92, 0.8, 0.95), false)
		_gancho.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_gancho.add_theme_constant_override("outline_size", 6)
		_gancho.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		add_child(_gancho)
	Game.music("titulo", -6.0)
	Game.ambience("amb_rain", -22.0)
	get_viewport().size_changed.connect(_layout)
	_layout()
	# PRESS START: o navegador só libera o som depois do primeiro toque
	_menu.modulate.a = 0.0
	_menu.visible = false
	_menu2.modulate.a = 0.0
	_menu2.visible = false
	_langs.visible = false
	_press = Game.label("TOQUE PARA COMEÇAR" if Game.toque else "APERTE QUALQUER BOTÃO", 22, Color(1, 0.9, 0.75), false)
	_press.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_press)
	_layout()

func _input(e: InputEvent) -> void:
	if _started:
		return
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed) or (e is InputEventJoypadButton and e.pressed):
		_started = true
		get_viewport().set_input_as_handled()
		Game.sfx("ui_ok", -4.0)
		Game.music_restart("titulo", -6.0)
		_press.visible = false
		_menu.visible = true
		_menu2.visible = true
		create_tween().tween_property(_menu2, "modulate:a", 1.0, 0.6)
		_langs.visible = true
		create_tween().tween_property(_menu, "modulate:a", 1.0, 0.6)

func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	_bg.pivot_offset = vs / 2.0
	var esc: float = minf(vs.x / 1672.0, vs.y / 941.0)
	_logo.size = Vector2(622, 258) * esc
	_logo.position = (vs - Vector2(1672, 941) * esc) / 2.0 + Vector2(538, 29) * esc
	_menu.reset_size()
	_menu2.reset_size()
	_menu2.position = Vector2((vs.x - _menu2.size.x) / 2.0, vs.y - _menu2.size.y - 12.0)
	_menu.position = Vector2((vs.x - _menu.size.x) / 2.0, _menu2.position.y - _menu.size.y - 8.0)
	if _langs:
		_langs.reset_size()
		_langs.position = Vector2(vs.x - _langs.size.x - 12.0, 8.0)
	if _press:
		_press.size = Vector2(vs.x, 40)
		_press.position = Vector2(0, vs.y - 58.0)
	if _gancho:
		_gancho.size = Vector2(vs.x, 24)
		_gancho.position = Vector2(0, vs.y - 138.0)

func _process(dt: float) -> void:
	_t += dt
	if _press and _press.visible:
		_press.modulate.a = 0.55 + 0.45 * sin(_t * 3.0)
	_bg.scale = Vector2.ONE * (1.0 + 0.01 * sin(_t * 0.15))

func _on_desafio() -> void:
	Game.ambience("")
	Game.stop_music()
	Game.iniciar_desafio()

func _on_new() -> void:
	if Game.DEMO:
		_comecar("normal")   # demo: um toque e já está jogando
	else:
		Game.escolher_dificuldade(_comecar)

func _comecar(d: String) -> void:
	Game.marco("comecou")
	Game.new_game()
	Game.data["dificuldade"] = d
	Game.data["lenda_pura"] = d == "lenda"
	Game.ambience("")
	Game.stop_music()
	Game.goto("story", "intro")   # (v0.26) cutscene de entrada antes da abertura

func _on_continue() -> void:
	Game.load_save()
	Game.ambience("")
	Game.continue_game()

func _on_credits() -> void:
	if _creditos:
		_creditos.queue_free()
		_creditos = null
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Game.panel_style(0.92))
	var l := Game.label("ARASHI VANGUARD\nDireção criativa: André Varela\nCódigo e montagem: Claude (Anthropic)\nSprites e cenários: PixelLab (a partir das artes oficiais)\nEfeitos sonoros: Oculus Audio Pack 1 — Meta, CC BY 4.0; vozes e efeitos: ElevenLabs\nFontes: DejaVu e Noto Serif CJK (OFL)\n\nToque para fechar", 16, Color(0.97, 0.92, 0.85), false)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	add_child(p)
	var vs := get_viewport().get_visible_rect().size
	p.reset_size()
	p.position = (vs - p.size) / 2.0
	p.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed or e is InputEventScreenTouch and e.pressed:
			_on_credits())
	_creditos = p

func _monta_langs() -> void:
	for c in _langs.get_children():
		c.queue_free()
	for l in Game.LANGS:
		var b := Game.button(Game.LANG_NOMES[l], func(): _escolhe_lang(l), 13)
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		if l != Game.lang:
			b.modulate = Color(1, 1, 1, 0.5)
		_langs.add_child(b)

func _escolhe_lang(l: String) -> void:
	Game.set_lang(l)
	_monta_langs()
	await get_tree().process_frame
	_layout()
