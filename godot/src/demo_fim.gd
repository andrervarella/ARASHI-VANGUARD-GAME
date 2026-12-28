extends CanvasLayer
# (v0.30) Fim da demo pública: cartão de resultado feito para print e para desafiar amigos.
# Rank pelas quedas (o tempo aparece como desafio): 0 = S, 1 = A, 2–3 = B, 4+ = C.

const RANKS := {
	"S": ["LENDA DE ARASHI", Color(1.0, 0.82, 0.3)],
	"A": ["LÂMINA DE ELITE", Color(0.95, 0.35, 0.25)],
	"B": ["FERREIRO TEIMOSO", Color(0.75, 0.75, 0.85)],
	"C": ["SALVO PELO LUKE", Color(0.7, 0.55, 0.4)],
}
const INSTAGRAM := "https://www.instagram.com/_avgames/"

var _rank := "C"
var _tempo := ""
var _stamp: Control
var _t := 0.0
var _toast: Label

func _ready() -> void:
	var tempo := float(Game.data.get("tempo", 0.0))
	var quedas := int(Game.data.get("quedas", 0))
	_tempo = "%d:%02d" % [int(tempo) / 60, int(tempo) % 60]
	_rank = "S" if quedas == 0 else ("A" if quedas == 1 else ("B" if quedas <= 3 else "C"))
	var vs := get_viewport().get_visible_rect().size

	var bg := TextureRect.new()
	var fp := "res://assets/story/sete_silhuetas.jpg"
	bg.texture = load(fp if ResourceLoader.exists(fp) else "res://assets/story/sete_silhuetas.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# pintura (.jpg) usa filtro suave; a pixel art provisória (.png) continua nítida
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if ResourceLoader.exists(fp) else CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(0.32, 0.22, 0.24)
	add_child(bg)
	var pet := CPUParticles2D.new()
	pet.amount = 30
	pet.lifetime = 6.0
	pet.preprocess = 6.0
	pet.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pet.emission_rect_extents = Vector2(vs.x * 0.6, 10)
	pet.position = Vector2(vs.x * 0.5, -20)
	pet.direction = Vector2(0.3, 1)
	pet.gravity = Vector2(8, 28)
	pet.initial_velocity_min = 25
	pet.initial_velocity_max = 60
	pet.scale_amount_min = 2
	pet.scale_amount_max = 5
	pet.color = Color(1.0, 0.45, 0.1, 0.8)
	add_child(pet)

	# logo do jogo (recorte da capa com transparência)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/logo_alpha.png")
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size = Vector2(300, 112)
	logo.position = Vector2(vs.x * 0.5 - 150, 4)
	add_child(logo)

	var t := Game.label("VOCÊ DERROTOU BAKU, A IRA", 26, Color(1, 0.86, 0.55))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.size = Vector2(vs.x, 34)
	t.position = Vector2(0, 116)
	add_child(t)

	# estatísticas (esquerda)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Game.panel_style(0.86, Color(0.85, 0.3, 0.15)))
	pc.position = Vector2(vs.x * 0.5 - 370, 160)
	pc.custom_minimum_size = Vector2(330, 170)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)
	vb.add_child(_linha("TEMPO", _tempo))
	vb.add_child(_linha("QUEDAS", str(quedas)))
	var pw: String = tr(Game.POWERS.get("furia", {}).get("nome", "Fúria"))
	vb.add_child(_linha("PODER ROUBADO", pw))
	var falta := Game.label("Faltam 6 demônios.", 17, Color(1, 0.7, 0.6), false)
	vb.add_child(falta)
	add_child(pc)

	# carimbo do rank (direita)
	var info: Array = RANKS[_rank]
	_stamp = Control.new()
	_stamp.position = Vector2(vs.x * 0.5 + 70, 150)
	_stamp.size = Vector2(300, 190)
	_stamp.pivot_offset = Vector2(150, 80)
	add_child(_stamp)
	var cap := Game.label("RANK", 16, Color(1, 1, 1, 0.75), false)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.size = Vector2(300, 20)
	_stamp.add_child(cap)
	var letra := Game.label(_rank, 110, info[1])
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letra.add_theme_constant_override("outline_size", 10)
	letra.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.02))
	letra.size = Vector2(300, 130)
	letra.position = Vector2(0, 8)
	_stamp.add_child(letra)
	var nome := Game.label(info[0], 20, info[1])
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.add_theme_constant_override("outline_size", 6)
	nome.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02))
	nome.size = Vector2(300, 28)
	nome.position = Vector2(0, 146)
	_stamp.add_child(nome)
	_stamp.scale = Vector2(3, 3)
	_stamp.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(func(): Game.sfx("slash3", 2.0); Game.flash(Color(1, 0.8, 0.4, 0.5), 0.2))
	tw.parallel().tween_property(_stamp, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_stamp, "modulate:a", 1.0, 0.12)
	tw.tween_callback(func(): Game.sfx("powerup", -2.0))

	# botões
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.size = Vector2(vs.x, 60)
	hb.position = Vector2(0, 352)
	add_child(hb)
	var bd := Game.button("DESAFIAR UM AMIGO", _desafiar, 20)
	var sb: StyleBoxFlat = bd.get_theme_stylebox("normal").duplicate()
	sb.bg_color = Color(0.62, 0.08, 0.06, 0.95)
	sb.border_color = Color(1, 0.8, 0.35)
	bd.add_theme_stylebox_override("normal", sb)
	hb.add_child(bd)
	hb.add_child(Game.button("SEGUIR @_avgames", _seguir, 17))
	hb.add_child(Game.button("JOGAR DE NOVO", _de_novo, 17))

	var em := Game.label("O jogo completo está chegando. Toque em SEGUIR para ver primeiro.", 15, Color(1, 0.92, 0.8, 0.85), false)
	em.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	em.size = Vector2(vs.x, 20)
	em.position = Vector2(0, 420)
	add_child(em)
	var site := Game.label(tr("Jogue grátis no celular: ") + _host(), 15, Color(1, 0.82, 0.4), false)
	site.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	site.size = Vector2(vs.x, 20)
	site.position = Vector2(0, vs.y - 34)
	add_child(site)

	_toast = Game.label("", 18, Color(1, 1, 1), false)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.size = Vector2(vs.x, 24)
	_toast.position = Vector2(0, 450)
	add_child(_toast)
	Game.music("titulo", -8.0)

func _linha(a: String, b: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var la := Game.label(a, 16, Color(1, 1, 1, 0.7), false)
	la.custom_minimum_size = Vector2(170, 0)
	h.add_child(la)
	h.add_child(Game.label(b, 24, Color(1, 0.95, 0.85)))
	return h

func _process(dt: float) -> void:
	_t += dt
	if _t > 1.2 and _stamp:
		_stamp.rotation = sin(_t * 1.6) * 0.03

func _host() -> String:
	if OS.has_feature("web"):
		var h = JavaScriptBridge.eval("window.location.host", true)
		if typeof(h) == TYPE_STRING and h != "":
			return h
	return "arashi-vanguard-demo.vercel.app"

func _msg(t: String) -> void:
	_toast.text = t
	_toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)

func _desafiar() -> void:
	Game.sfx("ui_ok")
	Game.marco("compartilhou")
	var txt := "Derrotei Baku, a Ira, em %s no ARASHI VANGUARD. Rank %s: %s. É um jogo brasileiro feito só no celular. Duvido você bater 👉" % [_tempo, _rank, RANKS[_rank][0]]
	if not OS.has_feature("web"):
		_msg("Compartilhar só funciona no navegador.")
		return
	var js := """(function(t){var u=location.origin+'/';
		if(navigator.share){navigator.share({title:'ARASHI VANGUARD',text:t,url:u}).catch(function(){});return 'share';}
		if(navigator.clipboard){navigator.clipboard.writeText(t+' '+u);return 'copy';}
		return 'none';})(%s)""" % JSON.stringify(txt)
	var r = JavaScriptBridge.eval(js, true)
	if r == "copy":
		_msg("Desafio copiado! Cole no WhatsApp ou no Instagram.")
	elif r == "none":
		_msg("Tire um print desta tela e mande pro seu amigo!")

func _seguir() -> void:
	Game.sfx("ui_ok")
	Game.marco("seguiu")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.open('%s','_blank')" % INSTAGRAM)

func _de_novo() -> void:
	Game.sfx("ui_ok")
	Game.new_game()
	Game.save()
	Game.goto("story", "intro")
