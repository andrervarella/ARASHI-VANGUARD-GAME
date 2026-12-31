extends CanvasLayer
# Tela de vitória: poder do chefe (aura + elemento, DEC-020) + escolha de 1 entre os 3 itens do chefe.

var boss := "baku"
const POWER_OF := {"baku": "furia", "xui": "jade", "wu": "vazio", "kairen": "coleta", "mei": "reflexo", "shuyin": "ilusao", "seiran": "aereo"}
const ART := {"baku": "baku2", "xui": "xui", "wu": "selo_preguica", "kairen": "selo_avareza", "mei": "selo_inveja", "shuyin": "selo_luxuria", "seiran": "selo_soberba"}
const OUTFIT := {"furia": "Com este poder equipado, a mão de Ren arde em chamas e uma aura de brasas o envolve.", "jade": "Com este poder equipado, três contas de jade orbitam Ren e uma névoa verde o acompanha.", "vazio": "Com este poder equipado, um sininho de bronze balança no cinto de Ren e uma névoa violeta fria o acompanha.", "coleta": "Com este poder equipado, uma braçadeira com mãos de jade envolve o braço de Ren.", "reflexo": "Com este poder equipado, um caco de espelho verde brilha preso à faixa de Ren.", "ilusao": "Com este poder equipado, um leque rubro pende da faixa de Ren e pétalas rosadas o acompanham.", "aereo": "Com este poder equipado, uma coroa de pontas dourada brilha às costas de Ren."}

var _picked := false
var _pronto := false   # só aceita a escolha depois da revelação

func _ready() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/story/%s.jpg" % ART.get(boss, "baku2"))
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(0.35, 0.3, 0.33)
	add_child(bg)
	var p: String = POWER_OF[boss]
	if not Game.data["poderes"].has(p):
		Game.data["poderes"].append(p)
	Game.data["equipado"] = p
	Game.music("titulo", -12.0)
	var vs := get_viewport().get_visible_rect().size
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	root.position = Vector2(vs.x * 0.08, 24)
	root.custom_minimum_size = Vector2(vs.x * 0.84, 0)
	add_child(root)
	var t := Game.label("VITÓRIA!", 44, Color(1, 0.85, 0.5))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(t)
	var info: Dictionary = Game.POWERS[p]
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Game.panel_style(0.88, info["cor"]))
	var pl := Game.label(tr("Novo poder: %s\n%s\n%s") % [tr(info["nome"]), tr(info["desc"]), tr(OUTFIT[p])], 17, Color(0.98, 0.94, 0.88), false)
	pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var hbp := HBoxContainer.new()
	hbp.add_theme_constant_override("separation", 14)
	var ipp := "res://assets/icons/%s.png" % p
	if ResourceLoader.exists(ipp):
		var trx := TextureRect.new()
		trx.texture = load(ipp)
		trx.custom_minimum_size = Vector2(80, 80)
		trx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		trx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hbp.add_child(trx)
	pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbp.add_child(pl)
	pc.add_child(hbp)
	root.add_child(pc)
	var sub := Game.label("Escolha 1 item:" if Game.DEMO else "Escolha 1 item (fica com você para sempre):", 19, Color(1, 0.9, 0.75))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sub)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(hb)
	# trio fixo e exclusivo de cada chefe (docs/04 e docs/10, T-013): um eixo de estilo por item
	var pool: Array = Game.TRIOS.get(boss, []).duplicate()
	if pool.is_empty():
		for k in Game.ITEMS:
			if not Game.has_item(k):
				pool.append(k)
	for i in range(mini(3, pool.size())):
		var k: String = pool[i]
		var it: Dictionary = Game.ITEMS[k]
		# (v0.43) família do item; se for o segundo, mostra o efeito que ele acorda
		var fam := Game.familia_de(k)
		var linha := ""
		if fam != "":
			linha = "\n" + tr(Game.FAMILIAS[fam]["nome"])
			if Game.na_familia(fam) == 1:
				linha = "\n★ " + tr(Game.FAMILIAS[fam]["nome"]) + ": " + tr(Game.FAMILIAS[fam]["desc"])
		var b := Game.button("%s\n%s%s" % [tr(it["nome"]), tr(it["desc"]), linha], func(): _pick(k), 14)
		b.custom_minimum_size = Vector2((vs.x * 0.84 - 30.0) / 3.0, 170)
		var ip := "res://assets/icons/%s.png" % k
		if ResourceLoader.exists(ip):
			b.icon = load(ip)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sb: StyleBoxFlat = b.get_theme_stylebox("normal").duplicate()
		sb.border_color = it["cor"]
		b.add_theme_stylebox_override("normal", sb)
		hb.add_child(b)
	if pool.is_empty():
		hb.add_child(Game.button("CONTINUAR", func(): _pick("")))
	_revelar(root, p, info["cor"], vs)

# (v0.31) revelação do poder roubado: o ícone surge grande com anel de luz e faíscas, treme e só então o painel aparece
func _revelar(root: Control, p: String, cor: Color, vs: Vector2) -> void:
	root.modulate.a = 0.0
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var centro := vs * 0.5
	var anel := Line2D.new()
	anel.width = 6.0
	anel.default_color = Color(cor.r, cor.g, cor.b, 0.9)
	for i in range(49):
		var a := TAU * i / 48.0
		anel.add_point(Vector2(cos(a), sin(a)) * 60.0)
	anel.position = centro
	anel.scale = Vector2(0.2, 0.2)
	add_child(anel)
	var fa := CPUParticles2D.new()
	fa.position = centro
	fa.emitting = false
	fa.one_shot = true
	fa.amount = 60
	fa.lifetime = 1.0
	fa.explosiveness = 0.95
	fa.spread = 180.0
	fa.initial_velocity_min = 180.0
	fa.initial_velocity_max = 420.0
	fa.gravity = Vector2(0, 260)
	fa.scale_amount_min = 3.0
	fa.scale_amount_max = 6.0
	fa.color = cor.lightened(0.3)
	add_child(fa)
	var ic := TextureRect.new()
	var ipp := "res://assets/icons/%s.png" % p
	if ResourceLoader.exists(ipp):
		ic.texture = load(ipp)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.size = Vector2(180, 180)
	ic.pivot_offset = Vector2(90, 90)
	ic.position = centro - Vector2(90, 90)
	ic.scale = Vector2(0.1, 0.1)
	add_child(ic)
	var nome := Game.label(tr("PODER ROUBADO"), 30, Color(1, 0.88, 0.55))
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.add_theme_constant_override("outline_size", 8)
	nome.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.02))
	nome.size = Vector2(vs.x, 40)
	nome.position = Vector2(0, centro.y + 105)
	nome.modulate.a = 0.0
	add_child(nome)
	Game.sfx("power", -2.0)
	var tw := create_tween()
	tw.tween_property(ic, "scale", Vector2(1.35, 1.35), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(anel, "scale", Vector2(2.6, 2.6), 0.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(anel, "modulate:a", 0.0, 0.7)
	tw.tween_callback(func(): fa.emitting = true; Game.sfx("powerup", -2.0); Game.flash(Color(cor.r, cor.g, cor.b, 0.5), 0.25))
	tw.tween_property(ic, "scale", Vector2.ONE, 0.2)
	tw.parallel().tween_property(nome, "modulate:a", 1.0, 0.2)
	for i in range(6):
		tw.tween_property(ic, "position:x", centro.x - 90 + (6.0 if i % 2 == 0 else -6.0), 0.04)
	tw.tween_property(ic, "position:x", centro.x - 90, 0.04)
	tw.tween_interval(0.7)
	tw.tween_property(ic, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(nome, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(root, "modulate:a", 1.0, 0.35)
	tw.tween_callback(func(): root.mouse_filter = Control.MOUSE_FILTER_PASS; _pronto = true)

func _pick(k: String) -> void:
	if _picked or not _pronto:
		return
	_picked = true
	if k != "":
		Game.data["itens"].append(k)
	Game.save()
	Game.advance("reward_" + boss)
