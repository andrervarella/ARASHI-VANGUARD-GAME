extends Node
# Autoload "Game": progresso, troca de cenas, sprites, sons e música.

const VERSION := "v0.45.1 · TESTE · 01/01/2027"
# (v0.30) demo pública: build com o recurso "demo" (preset WebDemo). Começo da história + 1º chefe e tela de resultado para compartilhar.
var DEMO := OS.has_feature("demo") or OS.get_cmdline_user_args().has("--demo")
var SAVE_PATH := "user://arashi_demo.json" if (OS.has_feature("demo") or OS.get_cmdline_user_args().has("--demo")) else "user://arashi_save.json"
var FONT_SERIF: Font = load("res://assets/fonts/DejaVuSerif-Bold.ttf")
var FONT_SANS: Font = load("res://assets/fonts/DejaVuSans-Bold.ttf")

# ---------------- idiomas (v0.25) ----------------
# O texto-fonte do jogo é o português. Inglês e chinês vêm de assets/i18n/<lang>.json
# (chave = frase em português). Os Labels traduzem sozinhos (auto_translate);
# o que é desenhado com draw_string passa por tr().
const LANGS := ["pt", "en", "zh"]
const LANG_NOMES := {"pt": "PORTUGUÊS", "en": "ENGLISH", "zh": "中文"}
const CFG_PATH := "user://arashi_cfg.json"
var lang := "pt"
# (v0.31) opções do jogador (salvas em CFG_PATH junto com o idioma)
var vol_musica := 0.8
var vol_efeitos := 1.0
var vibrar := true
var brilho := 0            # (v0.43) 0 normal · 1 claro · 2 sol forte
const BRILHOS := [1.14, 1.34, 1.58]
const BRILHO_NOME := ["Brilho: NORMAL", "Brilho: CLARO", "Brilho: SOL FORTE"]
var efeitos := 0             # (v0.44) 0 completos · 1 leves (celular simples)
var _leve_auto := false
func leve() -> bool:
	return efeitos == 1 or _leve_auto
var mostrar_fps := false   # (v0.33) medidor de fluidez na tela
var _traducoes := {}

func _init_lang() -> void:
	var cjk := "res://assets/fonts/NotoSerifCJK_sub.otf"
	if ResourceLoader.exists(cjk):
		var fc: Font = load(cjk)
		for f in [FONT_SERIF, FONT_SANS]:
			if f is FontFile:
				f.fallbacks = [fc]
	ThemeDB.fallback_font = FONT_SANS
	var l := ""
	if FileAccess.file_exists(CFG_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
		if typeof(d) == TYPE_DICTIONARY:
			l = String(d.get("lang", ""))
			vol_musica = clampf(float(d.get("vol_musica", 0.8)), 0.0, 1.0)
			vol_efeitos = clampf(float(d.get("vol_efeitos", 1.0)), 0.0, 1.0)
			vibrar = bool(d.get("vibrar", true))
			mostrar_fps = bool(d.get("mostrar_fps", false))
			efeitos = clampi(int(d.get("efeitos", 0)), 0, 1)
			brilho = clampi(int(d.get("brilho", 0)), 0, 2)
	if not l in LANGS:
		var so := OS.get_locale_language()
		l = so if so in ["en", "zh"] else "pt"
	set_lang(l, false)

func set_lang(l: String, gravar := true) -> void:
	if not l in LANGS:
		l = "pt"
	lang = l
	if l != "pt" and not _traducoes.has(l):
		var p := "res://assets/i18n/%s.json" % l
		if FileAccess.file_exists(p):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p))
			if typeof(d) == TYPE_DICTIONARY:
				var t := Translation.new()
				t.locale = l
				for k in d:
					t.add_message(k, d[k])
				TranslationServer.add_translation(t)
				_traducoes[l] = t
	TranslationServer.set_locale(l)
	if gravar:
		salvar_cfg()

func salvar_cfg() -> void:
	var f := FileAccess.open(CFG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"lang": lang, "vol_musica": vol_musica, "vol_efeitos": vol_efeitos, "vibrar": vibrar, "mostrar_fps": mostrar_fps, "brilho": brilho, "efeitos": efeitos}))
	aplicar_volumes()

# volumes por barramento (sem efeitos de áudio nos barramentos: na web o filtro silenciava tudo, v0.13.1)
# CUIDADO (v0.45.1): nunca usar AudioServer.add_bus(). Na web o Godot 4.4 troca a ordem dos canais e liga o Master em
# círculo: tudo toca e nada sai. Mudar bus_count cria os canais na ordem certa. Teste: tools/testes/som_web.py
func aplicar_volumes() -> void:
	if AudioServer.bus_count < 3:
		AudioServer.bus_count = 3
		AudioServer.set_bus_name(1, "Musica")
		AudioServer.set_bus_name(2, "Efeitos")
		AudioServer.set_bus_send(1, "Master")
		AudioServer.set_bus_send(2, "Master")
	for par in [["Musica", vol_musica], ["Efeitos", vol_efeitos]]:
		var i := AudioServer.get_bus_index(par[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(par[1]), 0.001)))
		AudioServer.set_bus_mute(i, float(par[1]) <= 0.01)

# (v0.31) tela de opções (título e pausa): volume da música, dos efeitos e vozes, vibração
func abrir_opcoes(ao_fechar := Callable()) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 60
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(cl)
	var vs := get_viewport().get_visible_rect().size
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.7)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(fundo)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", panel_style(0.94))
	pc.custom_minimum_size = Vector2(440, 0)
	cl.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	pc.add_child(vb)
	var t := label("OPÇÕES", 28, Color(1, 0.86, 0.55))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	for item in [["Música", "vol_musica"], ["Efeitos e vozes", "vol_efeitos"]]:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		var l := label(item[0], 18, Color(1, 0.95, 0.85), false)
		l.custom_minimum_size = Vector2(170, 0)
		hb.add_child(l)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(get(item[1]))
		sl.custom_minimum_size = Vector2(220, 36)
		var trilho := StyleBoxFlat.new()
		trilho.bg_color = Color(0.08, 0.05, 0.05)
		trilho.border_color = Color(0.78, 0.6, 0.3)
		trilho.set_border_width_all(2)
		trilho.set_corner_radius_all(6)
		trilho.content_margin_top = 5
		trilho.content_margin_bottom = 5
		var cheio := trilho.duplicate()
		cheio.bg_color = Color(0.7, 0.08, 0.08)
		sl.add_theme_stylebox_override("slider", trilho)
		sl.add_theme_stylebox_override("grabber_area", cheio)
		sl.add_theme_stylebox_override("grabber_area_highlight", cheio)
		if ResourceLoader.exists("res://assets/ui/slider_knob.png"):
			var kt: Texture2D = load("res://assets/ui/slider_knob.png")
			sl.add_theme_icon_override("grabber", kt)
			sl.add_theme_icon_override("grabber_highlight", kt)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var campo: String = item[1]
		sl.value_changed.connect(func(v): set(campo, v); aplicar_volumes(); if campo == "vol_efeitos": sfx("ui_ok", -4.0))
		hb.add_child(sl)
		vb.add_child(hb)
	var bv := button("", func(): pass, 18)
	var _txt_vib := func(): bv.text = tr("Vibração: LIGADA") if vibrar else tr("Vibração: DESLIGADA")
	_txt_vib.call()
	bv.pressed.connect(func(): vibrar = not vibrar; _txt_vib.call(); vibra(60); sfx("ui_ok"))
	# (v0.44) dois por linha: cabe na tela do celular mesmo com a dificuldade embaixo
	var l1 := HBoxContainer.new()
	var l2 := HBoxContainer.new()
	for l in [l1, l2]:
		l.add_theme_constant_override("separation", 10)
		vb.add_child(l)
	l1.add_child(bv)
	var bbr := button(BRILHO_NOME[brilho], func(): pass, 18)
	bbr.pressed.connect(func():
		brilho = (brilho + 1) % 3
		bbr.text = BRILHO_NOME[brilho]
		if current != null and current.has_method("aplica_brilho"):
			current.aplica_brilho())
	l1.add_child(bbr)
	var bef := button("", func(): pass, 18)
	var _txt_ef := func(): bef.text = tr("Efeitos de luz: LEVES") if leve() else tr("Efeitos de luz: COMPLETOS")
	_txt_ef.call()
	bef.pressed.connect(func():
		efeitos = 0 if leve() else 1
		_leve_auto = false
		_txt_ef.call()
		if current != null and current.has_method("aplica_efeitos"):
			current.aplica_efeitos())
	l2.add_child(bef)
	var bfps := button("", func(): pass, 18)
	var _txt_fps := func(): bfps.text = tr("Mostrar fluidez (FPS): SIM") if mostrar_fps else tr("Mostrar fluidez (FPS): NÃO")
	_txt_fps.call()
	bfps.pressed.connect(func(): mostrar_fps = not mostrar_fps; _txt_fps.call())
	l2.add_child(bfps)
	for bt in [bv, bbr, bef, bfps]:
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.custom_minimum_size.x = 290.0
	# (v0.33) dificuldade: só dentro de uma fase (vale para os próximos inimigos); a demo e o desafio são sempre no Normal
	var nova := {"d": ""}
	if not DEMO and not em_desafio() and current != null and current.get("level_id") != null:
		var bd := button("", func(): pass, 18)
		var av := label("", 13, Color(1, 0.9, 0.75, 0.75), false)
		nova["d"] = dif()
		var _txt_d := func():
			bd.text = tr("Dificuldade: ") + tr(DIFICULDADES[nova["d"]]["nome"])
			av.text = "Sair da Lenda cancela a conquista desta jornada." if data.get("lenda_pura", false) and nova["d"] != "lenda" else "Vale ao fechar. A vida dos inimigos muda na próxima área."
		_txt_d.call()
		bd.pressed.connect(func():
			var ks: Array = DIFICULDADES.keys()
			nova["d"] = ks[(ks.find(nova["d"]) + 1) % ks.size()]
			_txt_d.call())
		vb.add_child(bd)
		av.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(av)
	var bf := button("FECHAR", func():
		salvar_cfg()
		if nova["d"] != "" and nova["d"] != dif():
			mudar_dificuldade(nova["d"])
			save()
			if current != null and current.get("player") != null:
				current.player.hp = mini(current.player.hp, hp_max())
		sfx("ui_back")
		cl.queue_free()
		if ao_fechar.is_valid():
			ao_fechar.call(), 20)
	vb.add_child(bf)
	pc.reset_size()
	pc.position = (vs - pc.size) / 2.0
	focar_janela(cl)

# vibração curta no celular (navegador Android); desligável nas opções
func vibra(ms: int) -> void:
	if not vibrar:
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{navigator.vibrate&&navigator.vibrate(%d)}catch(e){}" % ms)
	else:
		Input.vibrate_handheld(ms)

# Pasta da narração: o português fica em assets/voz/; os outros em assets/voz/<lang>/
func voz_path(story_id: String, n: int) -> String:
	if lang == "pt":
		return "res://assets/voz/%s_%d.ogg" % [story_id, n]
	return "res://assets/voz/%s/%s_%d.ogg" % [lang, story_id, n]

const ITEMS := {
	"coracao": {"nome": "Coração de Brasa", "desc": "+2 de vida máxima. Com 3 de vida ou menos, cada golpe de Ren queima: +1 de dano.", "cor": Color(0.95, 0.35, 0.2)},
	"pena": {"nome": "Pena de Corvo", "desc": "Pulo duplo no ar.", "cor": Color(0.45, 0.4, 0.6)},
	"fio": {"nome": "Fio Temperado", "desc": "O último golpe do combo solta uma onda cortante que atravessa a tela.", "cor": Color(0.85, 0.85, 0.95)},
	"omamori": {"nome": "Omamori Vermelho", "desc": "Uma vez por vida, volta com metade da vida.", "cor": Color(0.9, 0.15, 0.2)},
	"sandalia": {"nome": "Sandálias do Vento", "desc": "O arranque deixa um rastro de fogo que queima quem pisar.", "cor": Color(0.5, 0.85, 0.75)},
	"sino": {"nome": "Sino do Templo", "desc": "A Ruptura enche 50% mais rápido.", "cor": Color(0.95, 0.8, 0.35)},
	# Wu (Preguiça)
	"contas": {"nome": "Rosário de Sinos", "desc": "O terceiro chute seguido ecoa como um sino e atordoa quem estiver perto.", "cor": Color(0.85, 0.8, 0.7)},
	"incensario": {"nome": "Incensário da Apatia", "desc": "Imune à névoa lenta. Levar dano não tira Ruptura.", "cor": Color(0.62, 0.42, 0.85)},
	"sandalia_nevoa": {"nome": "Sandálias da Névoa", "desc": "O rolamento vai mais longe e a esquiva perfeita fica mais fácil.", "cor": Color(0.7, 0.6, 0.9)},
	# Kairen (Avareza)
	"luva": {"nome": "Luva de Alcance", "desc": "A katana alcança 25% mais longe.", "cor": Color(0.75, 0.55, 0.3)},
	"talisma": {"nome": "Talismã de Apropriação", "desc": "Cada aparo perfeito devolve 1 de vida.", "cor": Color(0.85, 0.2, 0.2)},
	"anel": {"nome": "Anel da Coleta Infinita", "desc": "Derrotar um inimigo enche 12 de Ruptura.", "cor": Color(0.2, 0.8, 0.55)},
	# Mei Shian (Inveja)
	"espelho_obsidiana": {"nome": "Espelho de Obsidiana", "desc": "Cada aparo perfeito solta um corte de luz que fere quem estiver à frente.", "cor": Color(0.6, 0.4, 0.9)},
	"manto_reflexo": {"nome": "Manto do Reflexo", "desc": "Depois de levar dano, Ren fica intocável por mais tempo.", "cor": Color(0.45, 0.3, 0.7)},
	"anel_imitacao": {"nome": "Anel da Imitação", "desc": "O Reflexo do Ferreiro dura o dobro.", "cor": Color(0.85, 0.65, 0.95)},
	# Shuyin (Luxúria)
	"leque_rubro": {"nome": "Leque do Encanto Rubro", "desc": "Golpes em inimigos tontos ou encantados causam o dobro de dano.", "cor": Color(0.95, 0.25, 0.45)},
	"colar_protetor": {"nome": "Colar Protetor", "desc": "Depois de 9 segundos sem apanhar, um véu de luz segura o próximo golpe.", "cor": Color(0.95, 0.75, 0.4)},
	"manto_ocultador": {"nome": "Manto Ocultador", "desc": "Imune ao encanto (esquerda e direita trocadas) e o Véu da Ilusão dura o dobro.", "cor": Color(0.85, 0.45, 0.7)},
	# Seiran (Soberba)
	"espada_superior": {"nome": "Espada Superior", "desc": "Golpes da katana dados no ar causam +2 de dano.", "cor": Color(0.8, 0.8, 1.0)},
	"coroa_pontas": {"nome": "Coroa de Pontas", "desc": "Quem fere Ren de perto leva 2 de dano de volta. Aparo perfeito: +10 de Ruptura.", "cor": Color(0.95, 0.8, 0.35)},
	"manto_alado": {"nome": "Manto Alado", "desc": "Segurar PULAR na descida faz Ren planar. Golpes no ar o mantêm suspenso.", "cor": Color(0.6, 0.45, 0.95)},
}

# Trio exclusivo de cada chefe: Força · Defesa · Técnica/Mobilidade (T-013, docs/10).
const TRIOS := {
	"baku": ["fio", "coracao", "sandalia"],
	"xui": ["sino", "omamori", "pena"],
	"wu": ["contas", "incensario", "sandalia_nevoa"],
	"kairen": ["luva", "talisma", "anel"],
	"mei": ["espelho_obsidiana", "manto_reflexo", "anel_imitacao"],
	"shuyin": ["leque_rubro", "colar_protetor", "manto_ocultador"],
	"seiran": ["espada_superior", "coroa_pontas", "manto_alado"],
}
# (v0.43) Famílias: dois itens da mesma família acordam um efeito extra. Cada trio de chefe mistura famílias.
const FAMILIAS := {
	"brasa": {"nome": "Família da Brasa", "desc": "O golpe carregado enche duas vezes mais rápido.", "cor": Color(1.0, 0.5, 0.2), "itens": ["fio", "luva", "leque_rubro", "espada_superior"]},
	"escudo": {"nome": "Família do Escudo", "desc": "Ren entra na luta contra um demônio protegido do primeiro golpe.", "cor": Color(1.0, 0.82, 0.4), "itens": ["coracao", "omamori", "incensario", "talisma", "colar_protetor", "coroa_pontas"]},
	"vento": {"nome": "Família do Vento", "desc": "Um segundo arranque no ar.", "cor": Color(0.55, 0.9, 0.85), "itens": ["sandalia", "pena", "sandalia_nevoa", "manto_alado"]},
	"sino": {"nome": "Família do Sino", "desc": "O aparo perfeito toca um sino que atordoa todos por perto.", "cor": Color(0.95, 0.8, 0.35), "itens": ["sino", "contas", "anel"]},
	"espelho": {"nome": "Família do Espelho", "desc": "A esquiva perfeita deixa um reflexo que luta por 4 segundos.", "cor": Color(0.7, 0.55, 1.0), "itens": ["espelho_obsidiana", "manto_reflexo", "anel_imitacao", "manto_ocultador"]},
}

func familia_de(item: String) -> String:
	for f in FAMILIAS:
		if FAMILIAS[f]["itens"].has(item):
			return f
	return ""

func na_familia(f: String) -> int:
	var n := 0
	for k in FAMILIAS[f]["itens"]:
		if has_item(k):
			n += 1
	return n

func familia_ativa(f: String) -> bool:
	return na_familia(f) >= 2

const POWERS := {
	"": {"nome": "Ren", "desc": "Forma base.", "cor": Color(0.70, 0.05, 0.12), "custo": 0},
	"furia": {"nome": "Golpe da Fúria", "desc": "Investida em brasa que atravessa inimigos e quebra paredes rachadas. (poder de Baku)", "cor": Color(1.0, 0.42, 0.05), "custo": 40},
	"jade": {"nome": "Bocarra de Jade", "desc": "Escudo que engole projéteis e devolve vida. (poder de Xui)", "cor": Color(0.12, 0.78, 0.45), "custo": 30},
	"vazio": {"nome": "Sino do Vazio", "desc": "Uma badalada deixa inimigos e projéteis em câmera lenta por 5 segundos (metade do tempo nos chefes). (poder de Wu)", "cor": Color(0.62, 0.45, 0.95), "custo": 35},
	"coleta": {"nome": "Mão Coletora", "desc": "Mãos de jade puxam os inimigos próximos até Ren e os deixam tontos; também recolhem os itens soltos e destroem projéteis próximos; chefes só perdem postura. (poder de Kairen)", "cor": Color(0.95, 0.74, 0.28), "custo": 30},
	"reflexo": {"nome": "Reflexo do Ferreiro", "desc": "Um reflexo verde de Ren luta ao seu lado por 8 segundos e repete cada golpe. (poder de Mei Shian)", "cor": Color(0.3, 0.95, 0.6), "custo": 40},
	"ilusao": {"nome": "Véu da Ilusão", "desc": "Deixa uma miragem rosa de Ren no lugar: os inimigos comuns perdem o alvo e vão atrás dela; depois ela estoura em pétalas. (poder de Shuyin)", "cor": Color(1.0, 0.42, 0.62), "custo": 35},
	"aereo": {"nome": "Queda do Monarca", "desc": "Salta alto e despenca com a katana: a onda de choque fere tudo em volta. No ar, despenca na hora. (poder de Seiran)", "cor": Color(0.72, 0.5, 1.0), "custo": 35},
	"corrente": {"nome": "Corrente do Ferreiro", "desc": "Ren lança a corrente dos selos, forjada na bigorna do mestre: puxa o inimigo mais perto à frente e o deixa tonto, quebra projéteis no caminho. Nos chefes só pega na brecha (Seiran no alto, Shuyin dançando, Mei preparando o espelho, um golpe sendo carregado); fora dela, só tira postura. (poder do próprio Ren)", "cor": Color(0.85, 0.3, 0.15), "custo": 25},
	"carmesim": {"nome": "Forma Carmesim", "desc": "Desperta o sangue da Lua Vermelha: golpes mais fortes e mais velocidade por 12 segundos. Exige a Ruptura cheia e deixa Ren ofegante ao terminar.", "cor": Color(0.95, 0.08, 0.15), "custo": 100},
}

var data := {}
var current: Node = null
var _fade: ColorRect
var _fade_layer: CanvasLayer
var _sfx_players: Array = []
var _music: AudioStreamPlayer
var _music_name := ""
var _amb: AudioStreamPlayer
var _frames_cache := {}
var _sfx_cache := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	aplicar_volumes()
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade)
	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_sfx_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Musica"
	add_child(_music)
	# (v0.13.1) sem barramento/filtro extra: o filtro passa-baixa silenciava TODO o áudio na web
	_amb = AudioStreamPlayer.new()
	_amb.bus = "Musica"
	add_child(_amb)
	_init_lang()
	aplicar_volumes()
	new_game()
	_carregar_perfil()
	var ds := _ler_save()
	if not ds.is_empty():
		_retroativo(ds)
	_preparar_pc()
	var la := OS.get_cmdline_user_args().find("--lang")
	if la != -1:
		set_lang(OS.get_cmdline_user_args()[la + 1], false)
	var a := OS.get_cmdline_user_args()
	var i := a.find("--shots")
	if i != -1:
		_shots(a[i + 1], a[i + 2].split(","))

# Teste: salva capturas de tela em quadros definidos (--shots pasta 60,200,400)
func _shots(dir: String, at: PackedStringArray) -> void:
	var frames := []
	for s in at:
		frames.append(int(s))
	var n := 0
	while not frames.is_empty():
		await get_tree().process_frame
		n += 1
		if n >= frames[0]:
			frames.pop_front()
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/shot_%04d.png" % [dir, n])
	get_tree().quit()

# ---------------- progresso ----------------
func new_game() -> void:
	data = {"etapa": "abertura", "vencidos": [], "itens": [], "poderes": [], "equipado": "", "vistos": [], "tempo": 0.0, "quedas": 0, "dificuldade": "normal"}

# tempo de jogo (só conta com o jogo rodando numa fase ou cena; usado na tela de resultado da demo)
func _process(dt: float) -> void:
	_medir_fluidez()
	if current != null and not get_tree().paused and not _going and (current.get("level_id") != null or current.get("story_id") != null):
		data["tempo"] = float(data.get("tempo", 0.0)) + dt

func has_save() -> bool:
	return not _ler_save().is_empty()

# (v0.41) o jogo é gravado duas vezes: se o celular morrer no meio de uma gravação, a outra cópia vale.
func save() -> void:
	if em_desafio():
		return   # o desafio nunca mexe no jogo salvo
	var txt := JSON.stringify(data)
	for arq in [SAVE_PATH + ".bak", SAVE_PATH]:
		var f := FileAccess.open(arq, FileAccess.WRITE)
		if f:
			f.store_string(txt)
			f.close()

# lê o jogo salvo; arquivo cortado ou estragado = tenta a cópia; {} = não há jogo salvo que sirva
func _ler_save() -> Dictionary:
	for arq in [SAVE_PATH, SAVE_PATH + ".bak"]:
		if not FileAccess.file_exists(arq):
			continue
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(arq)) != OK or typeof(j.data) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = j.data
		if typeof(d.get("etapa")) == TYPE_STRING and typeof(d.get("vencidos")) == TYPE_ARRAY and typeof(d.get("poderes")) == TYPE_ARRAY:
			return d
	return {}

func load_save() -> bool:
	var d := _ler_save()
	if d.is_empty():
		return false
	new_game()
	for k in d:
		data[k] = d[k]
	_retroativo(data)
	# (v0.41) demônio vencido sem o poder dele: o jogo foi fechado na tela de recompensa. Volta a ela.
	var falta := premio_pendente()
	if falta != "":
		data["etapa"] = "reward_" + falta
	return true

# demônio vencido cujo poder ainda não foi recebido ("" = nenhum). Depois do final bom Ren abre mão dos poderes: não conta.
func premio_pendente() -> String:
	if seen("shin_vencido"):
		return ""
	var poder_de: Dictionary = load("res://src/reward.gd").POWER_OF
	for b in data["vencidos"]:
		if poder_de.has(b) and not data["poderes"].has(poder_de[b]):
			return b
	return ""

func has_item(k: String) -> bool:
	return data["itens"].has(k)

func hp_max() -> int:
	return 10 + (6 if dif() == "historia" else 0) + (2 if has_item("coracao") else 0) + int(data.get("vida_extra", 0))

# (v0.34) retrato do Ren: a cicatriz só existe depois do ferimento de Baku (história "cicatriz").
# No prólogo e na lembrança do portão, o rosto ainda está limpo.
func retrato_ren() -> Texture2D:
	var antes: bool = String(data.get("etapa", "")) in ["abertura", "masmorra", "ferreiros"]
	if current != null and current.get("level_id") != null and String(current.level_id) in ["masmorra", "ferreiros", "memoria"]:
		antes = true
	return load("res://assets/portraits/%s.jpg" % ("ren" if antes and not em_desafio() else "ren_cicatriz"))

func seen(flag: String) -> bool:
	return data["vistos"].has(flag)

func mark(flag: String) -> void:
	if not seen(flag):
		data["vistos"].append(flag)

func cycle_power() -> String:
	var list: Array = [""] + data["poderes"]
	var i := list.find(data["equipado"])
	data["equipado"] = list[(i + 1) % list.size()]
	return data["equipado"]

# ---------------- cenas ----------------
var _going := false

func goto(kind: String, arg = null) -> void:
	# evita duas trocas de cena ao mesmo tempo (causava fase/chefe duplicados)
	if _going:
		return
	_going = true
	_enviar_fluidez()
	await fade_out()
	if kind == "title":
		sair_desafio()
	get_tree().paused = false
	Engine.time_scale = 1.0
	if current:
		current.queue_free()
		current = null
	for n in get_tree().get_nodes_in_group("cena"):
		n.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	var n: Node
	match kind:
		"title": n = load("res://src/title.gd").new()
		"story": n = load("res://src/story.gd").new(); n.set("story_id", arg)
		"level": n = load("res://src/level.gd").new(); n.set("level_id", arg)
		"reward": n = load("res://src/reward.gd").new(); n.set("boss", arg)
		"demo_fim": n = load("res://src/demo_fim.gd").new()
		"desafio_fim": n = load("res://src/desafio_fim.gd").new()
		_: n = load("res://src/title.gd").new()
	current = n
	if kind == "level" or kind == "demo_fim":
		marco(String(arg) if kind == "level" else "venceu")
	n.add_to_group("cena")
	get_tree().root.add_child(n)
	_going = false
	fade_in()

# (v0.31) demo: marco de progresso para a contagem do Vercel (cada marco vira uma "página" no painel)
func marco(nome: String) -> void:
	if not OS.has_feature("web") or em_desafio():
		return
	_visita_marco(nome if DEMO else "teste-" + nome)   # (v0.42) o link de teste também conta quem abriu, começou e chegou em cada fase

# conta como "página vista" e devolve o endereço original: recarregar a página continua funcionando
func _visita_marco(nome: String) -> void:
	JavaScriptBridge.eval("try{window._avUrl=window._avUrl||location.href;history.pushState({},'','/%s');setTimeout(function(){history.replaceState({},'',window._avUrl)},1200)}catch(e){}" % nome)

# Para onde ir depois de cada etapa (roteiro das fases 1 e 2).
func advance(from: String) -> void:
	if DEMO:
		# demo: depois da chegada à vila vai direto ao Vale das Torii (Baku); vencer Baku encerra a demo
		if from == "vila_chegada":
			data["etapa"] = "torii"; data["cp"] = {}; mark("tetsu_1"); save(); goto("level", "torii"); return
		if from == "reward_baku":
			data["etapa"] = "demo_fim"; save(); goto("demo_fim"); return
	match from:
		"intro": goto("story", "abertura")
		"abertura": data["etapa"] = "masmorra"; save(); goto("level", "masmorra")
		"masmorra": mark("masmorra_fuga"); data["etapa"] = "ferreiros"; data["cp"] = {}; save(); goto("level", "ferreiros")
		"ferreiros": data["etapa"] = "cicatriz"; save(); goto("story", "cicatriz")
		"cicatriz": data["etapa"] = "vila_chegada"; save(); goto("story", "vila_chegada")
		"torii": goto("reward", "baku")
		"reward_baku", "reward_xui", "reward_wu", "reward_kairen", "reward_mei", "reward_shuyin", "reward_seiran":
			data["cp"] = {}
			var falta := premio_pendente()
			if falta != "":
				data["etapa"] = "reward_" + falta; save(); goto("reward", falta); return
			var nv: int = data["vencidos"].size()
			# v0.19: marcos por número de demônios (docs/13): 6 = esperança, 7 = a fortaleza aguarda
			if nv >= 7 and not seen("sete_chefes"):
				mark("sete_chefes"); data["etapa"] = "sete_chefes"; save(); goto("story", "sete_chefes"); return
			if nv >= 6 and not seen("seis_chefes"):
				mark("seis_chefes"); data["etapa"] = "seis_chefes"; save(); goto("story", "seis_chefes"); return
			var pos := {"reward_mei": "cinco_chefes", "reward_shuyin": "pos_shuyin", "reward_seiran": "pos_seiran"}
			if pos.has(from) and not seen(pos[from]):
				mark(pos[from]); data["etapa"] = pos[from]; save(); goto("story", pos[from]); return
			# a ordem das terras é livre; marcos da história por número de demônios vencidos
			if nv >= 4 and not seen("quatro_chefes"):
				mark("quatro_chefes"); data["etapa"] = "quatro_chefes"; save(); goto("story", "quatro_chefes")
			elif nv >= 4 and not seen("tetsu_morte"):
				data["etapa"] = "cerco"; save(); goto("level", "cerco")
			elif nv == 2 and not seen("dois_chefes"):
				mark("dois_chefes"); data["etapa"] = "dois_chefes"; save(); goto("story", "dois_chefes")
			elif not seen("memoria"):
				data["etapa"] = "memoria"; save(); goto("level", "memoria")
			else:
				data["etapa"] = "vila"; save(); goto("level", "vila")
		"memoria": mark("memoria"); data["etapa"] = "vila"; data["cp"] = {}; save(); goto("level", "vila")
		"vila_chegada": data["etapa"] = "lenda"; save(); goto("story", "lenda")
		"lenda": data["etapa"] = "vila"; save(); goto("level", "vila")
		"palacio": goto("reward", "xui")
		"mosteiro": goto("reward", "wu")
		"porto": goto("reward", "kairen")
		# (v0.43) a última noite com o Luke antes da Fortaleza
		"sete_chefes": data["etapa"] = "vigilia"; data["cp"] = {}; save(); goto("level", "vigilia")
		"vigilia": mark("vigilia"); data["etapa"] = "fortaleza"; data["cp"] = {}; save(); goto("level", "fortaleza")
		"dois_chefes", "cinco_chefes", "pos_shuyin", "pos_seiran", "seis_chefes": data["etapa"] = "vila"; save(); goto("level", "vila")
		# v0.18: depois do 4º demônio, as Casas atacam o Refúgio (fase 5)
		"quatro_chefes": data["etapa"] = "cerco"; data["cp"] = {}; save(); goto("level", "cerco")
		"cerco": data["etapa"] = "luto"; data["cp"] = {}; save(); goto("story", "luto")
		"luto": data["etapa"] = "vila"; save(); goto("level", "vila")
		"laminas": goto("reward", "mei")
		"zafir": goto("reward", "shuyin")
		"luaroxa": goto("reward", "seiran")
		# v0.20: o final
		"fortaleza": data["etapa"] = "revelacao"; save(); goto("story", "revelacao")
		"revelacao": data["etapa"] = "trono"; data["cp"] = {}; save(); goto("level", "trono")
		"final_bom", "final_ruim":
			perfil["terminou"] = true   # libera o Desafio dos Demônios na tela inicial
			salvar_perfil()
			conquista(from)
			if data.get("lenda_pura", false):
				conquista("lenda")
			data["etapa"] = "vila"; data["cp"] = {}; save(); goto("title")
		_: goto("level", "vila")

func continue_game() -> void:
	var e: String = data["etapa"]
	if e.begins_with("reward_"):
		goto("reward", e.trim_prefix("reward_")); return
	match e:
		"abertura", "cicatriz", "vila_chegada", "lenda", "dois_chefes", "quatro_chefes", "luto", "cinco_chefes", "pos_shuyin", "pos_seiran", "seis_chefes", "sete_chefes", "revelacao", "final_bom", "final_ruim": goto("story", e)
		"demo_fim": goto("demo_fim")
		_: goto("level", e)

func fade_out(t := 0.35) -> void:
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, t)
	await tw.finished

func fade_in(t := 0.45) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, t)
	await tw.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func flash(col := Color(1, 1, 1, 0.8), t := 0.25) -> void:
	_fade.color = Color(col.r, col.g, col.b, col.a)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, t)
	await tw.finished
	_fade.color = Color(0, 0, 0, 0)

# ---------------- sprites ----------------
# Devolve {"frames": SpriteFrames, "meta": {anim: {anchor, size}}}
func sprite_set(name: String) -> Dictionary:
	if _frames_cache.has(name):
		return _frames_cache[name]
	var base := "res://assets/sprites/%s/" % name
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base + name + ".json"))
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for an in meta:
		sf.add_animation(an)
		sf.set_animation_speed(an, float(meta[an]["fps"]))
		sf.set_animation_loop(an, bool(meta[an]["loop"]))
		for fn in meta[an]["frames"]:
			sf.add_frame(an, load(base + fn))
	var r := {"frames": sf, "meta": meta}
	_frames_cache[name] = r
	return r

# ---------------- áudio ----------------
func sfx(name: String, vol_db := 0.0, pitch_var := 0.06) -> void:
	var s: AudioStream = _sfx_cache.get(name)
	if s == null:
		var p := "res://assets/sfx/%s.ogg" % name
		if not ResourceLoader.exists(p):
			return
		s = load(p)
		_sfx_cache[name] = s
	for p in _sfx_players:
		if not p.playing:
			p.stream = s
			p.volume_db = vol_db
			p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
			p.play()
			return

# (v0.25) voz própria de cada personagem (ElevenLabs): tenta "<quem>_<tipo>" e cai no genérico
func sfx_voz(quem: String, tipo: String, generico: String, vol_db := 0.0) -> void:
	var n := "%s_%s" % [quem, tipo]
	if _sfx_cache.has(n) or ResourceLoader.exists("res://assets/sfx/%s.ogg" % n):
		sfx(n, vol_db)
	else:
		sfx(generico, vol_db)

# Efeitos que vêm da biblioteca PixelLab pelo build (dist/sfx/*.wav), como as músicas (DEC-018)
var _sfx_remote := {}
var _sfx_loading := {}
func sfx_remote(name: String, vol_db := 0.0, fallback := "") -> void:
	var s: AudioStream = _sfx_remote.get(name)
	if s == null:
		_fetch_sfx(name)
		if fallback != "":
			sfx(fallback, vol_db, 0.0)
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = s
			p.volume_db = vol_db
			p.pitch_scale = 1.0
			p.play()
			return

func _fetch_sfx(name: String) -> void:
	if _sfx_loading.has(name) or not OS.has_feature("web"):
		return
	_sfx_loading[name] = true
	var req := HTTPRequest.new()
	add_child(req)
	var base := ""
	var loc = JavaScriptBridge.eval("window.location.href.replace(/[^/]*$/, '')", true)
	if typeof(loc) == TYPE_STRING:
		base = loc
	req.request_completed.connect(func(result, code, _h, body: PackedByteArray):
		req.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200 or body.size() < 1000:
			return
		var w := AudioStreamWAV.load_from_buffer(body)
		if w:
			_sfx_remote[name] = w)
	req.request(base + "sfx/%s.wav" % name)

func preload_remote_sfx() -> void:
	for n in ["ganido", "choro"]:
		_fetch_sfx(n)

var _music_cache := {}
var _music_loading := {}

func music(name: String, vol_db := -8.0) -> void:
	if name == _music_name:
		return
	_music_name = name
	var st: AudioStream = _music_cache.get(name)
	if st == null:
		for ext in ["ogg", "mp3"]:
			var p := "res://assets/music/%s.%s" % [name, ext]
			if ResourceLoader.exists(p):
				st = load(p)
				break
	if st == null and OS.has_feature("web"):
		# No link jogável, as músicas (biblioteca PixelLab do dono) são baixadas no deploy
		# para /music/<nome>.mp3 e carregadas aqui sob demanda.
		_fetch_music(name, vol_db)
		return
	if st == null:
		_music.stop()
		return
	_play_music(st, vol_db)

func _play_music(st: AudioStream, vol_db: float) -> void:
	if st is AudioStreamMP3 or st is AudioStreamOggVorbis:
		st.loop = true
	_music.stream = st
	_music.volume_db = -40.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", vol_db + _tension_db, 1.2)

func _fetch_music(name: String, vol_db: float) -> void:
	if _music_loading.has(name):
		return
	_music_loading[name] = true
	var req := HTTPRequest.new()
	add_child(req)
	var base := ""
	var loc = JavaScriptBridge.eval("window.location.href.replace(/[^/]*$/, '')", true)
	if typeof(loc) == TYPE_STRING:
		base = loc
	req.request_completed.connect(func(result, code, _h, body: PackedByteArray):
		req.queue_free()
		_music_loading.erase(name)
		if result != HTTPRequest.RESULT_SUCCESS or code != 200 or body.size() < 1000:
			# música nova ainda não publicada: usa a do título no lugar
			if name != "titulo" and _music_name == name:
				_music_name = ""
				# música própria da fase ainda não publicada: cai na música geral de fase
				music("fase" if name.begins_with("fase_") or name == "memoria" else ("chefe" if name.begins_with("chefe_") else "titulo"), vol_db)
			return
		var mp := AudioStreamMP3.new()
		mp.data = body
		_music_cache[name] = mp
		if _music_name == name:
			_play_music(mp, vol_db))
	req.request(base + "music/%s.mp3" % name)

# toca de novo do começo (usado depois do 1º toque, quando o navegador libera o áudio)
func music_restart(name: String, vol_db := -8.0) -> void:
	_music_name = ""
	_music.stop()
	music(name, vol_db)

# 0 = calmo (música um pouco mais baixa), 1 = combate (volume cheio). Só volume: seguro na web.
var _tension_db := 0.0
func music_tension(t: float) -> void:
	var nd := lerpf(-5.0, 0.0, clampf(t, 0.0, 1.0))
	if absf(nd - _tension_db) < 0.05:
		return
	_music.volume_db += nd - _tension_db
	_tension_db = nd

# (v0.21) abaixa/volta a música durante uma cutscene em vídeo
func music_volume_fade(db: float, t: float) -> void:
	create_tween().tween_property(_music, "volume_db", db, t)

func stop_music() -> void:
	_music_name = ""
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, 0.8)
	tw.tween_callback(_music.stop)

func ambience(name: String, vol_db := -16.0) -> void:
	if name == "":
		_amb.stop()
		return
	var p := "res://assets/sfx/%s.ogg" % name
	if not ResourceLoader.exists(p):
		return
	var st: AudioStreamOggVorbis = load(p)
	st.loop = true
	_amb.stream = st
	_amb.volume_db = vol_db
	_amb.play()

# ---------------- utilidades de interface ----------------
func panel_style(alpha := 0.82, border := Color(0.78, 0.6, 0.3)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.03, 0.05, alpha)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 6
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func button(text: String, cb: Callable, size := 22) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE if toque else Control.FOCUS_ALL   # no PC, os menus funcionam por teclado e controle
	b.add_theme_font_override("font", FONT_SERIF)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color(0.97, 0.9, 0.78))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(1, 0.85, 0.6))
	var n := panel_style(0.78, Color(0.75, 0.55, 0.25))
	var h := panel_style(0.9, Color(1.0, 0.8, 0.4))
	h.bg_color = Color(0.45, 0.04, 0.09, 0.92)
	var p := h.duplicate()
	p.bg_color = Color(0.62, 0.06, 0.12, 0.95)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	var fs: StyleBox = StyleBoxEmpty.new()
	if not toque:
		fs = StyleBoxFlat.new()
		fs.draw_center = false
		fs.border_color = Color(1.0, 0.85, 0.4)
		fs.set_border_width_all(3)
		fs.set_corner_radius_all(6)
	b.add_theme_stylebox_override("focus", fs)
	b.pressed.connect(func():
		sfx("ui_ok", -4.0)
		cb.call())
	return b

# ---------------- utilidades de texto ----------------
func label(text: String, size: int, col := Color.WHITE, serif := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", FONT_SERIF if serif else FONT_SANS)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", max(4, size / 5))
	return l


# ================= v0.33: dificuldade =================
const DIFICULDADES := {
	"historia": {"nome": "HISTÓRIA", "desc": "Para curtir a aventura. Bem mais vida, e os golpes fortes doem a metade.", "cor": Color(0.45, 0.8, 0.6), "vida": 0.75, "chefe": 0.75, "dano": 0.5, "cura": 0.40},
	"normal": {"nome": "NORMAL", "desc": "O desafio do jeito que o jogo foi pensado.", "cor": Color(0.95, 0.75, 0.35), "vida": 1.0, "chefe": 1.0, "dano": 1.0, "cura": 0.28},
	"lenda": {"nome": "LENDA", "desc": "Para quem quer sofrer. Inimigos resistentes, dano maior e pouca cura.", "cor": Color(0.95, 0.25, 0.2), "vida": 1.25, "chefe": 1.3, "dano": 1.5, "cura": 0.16},
}

func dif() -> String:
	if DEMO or em_desafio():
		return "normal"
	var d := String(data.get("dificuldade", "normal"))
	return d if DIFICULDADES.has(d) else "normal"

func mudar_dificuldade(d: String) -> void:
	data["dificuldade"] = d
	if d != "lenda":
		data["lenda_pura"] = false   # a conquista da Lenda exige a jornada inteira nela

# dano que o Ren sofre (sempre pelo menos 1)
func dano_recebido(n: int) -> int:
	# a fração sobra para o próximo golpe: na Lenda, golpes de 1 viram 1, 2, 1, 2...
	var t := n * float(DIFICULDADES[dif()]["dano"]) + _dano_resto
	var d := maxi(1, int(t))
	_dano_resto = clampf(t - d, 0.0, 0.99)
	return d

var _dano_resto := 0.0

func ajustar_vida(foe: Node) -> void:
	var m := float(DIFICULDADES[dif()]["chefe" if foe.get("is_boss") else "vida"])
	if m != 1.0:
		foe.hp_max = maxi(1, int(round(float(foe.hp_max) * m)))
		foe.hp = foe.hp_max

# ================= v0.33: perfil do jogador (conquistas, recordes); separado do jogo salvo =================
var perfil := {"conquistas": [], "cont": {}, "terminou": false, "recorde": {}}
func _perfil_path() -> String:
	return "user://arashi_perfil_demo.json" if DEMO else "user://arashi_perfil.json"

func _carregar_perfil() -> void:
	if not FileAccess.file_exists(_perfil_path()):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(_perfil_path()))
	if typeof(d) == TYPE_DICTIONARY:
		for k in perfil:
			if d.has(k) and typeof(d[k]) == typeof(perfil[k]):
				perfil[k] = d[k]

# quem já tinha vencido demônios ou terminado o jogo antes da v0.33 recebe o que já conquistou (sem avisos)
func _retroativo(d: Dictionary) -> void:
	if DEMO:
		return
	var ids: Array = d.get("vencidos", []).duplicate()
	var vistos: Array = d.get("vistos", [])
	if vistos.has("shin_vencido"):
		ids.append("shin")
	for f in ["final_bom", "final_ruim"]:
		if vistos.has(f):
			ids.append(f)
			perfil["terminou"] = true
	for i in ids:
		if CONQUISTAS.has(i) and not perfil["conquistas"].has(i):
			perfil["conquistas"].append(i)
	salvar_perfil()

func salvar_perfil() -> void:
	var f := FileAccess.open(_perfil_path(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(perfil))

# id: [nome, descrição, ícone, quantas vezes]
const CONQUISTAS := {
	"baku": ["A Ira Adormece", "Derrote Baku.", "furia", 1],
	"xui": ["Fome Saciada", "Derrote Xui.", "jade", 1],
	"wu": ["O Sino Acordou", "Derrote Wu.", "vazio", 1],
	"kairen": ["Mãos Vazias", "Derrote Kairen.", "coleta", 1],
	"mei": ["Espelho Partido", "Derrote Mei Shian.", "reflexo", 1],
	"shuyin": ["Fim da Miragem", "Derrote Shuyin.", "ilusao", 1],
	"seiran": ["A Queda do Monarca", "Derrote Seiran.", "aereo", 1],
	"shin": ["O Trono Vazio", "Derrote Shin-Oni.", "carmesim", 1],
	"final_bom": ["Um Só Selo", "Reforje o selo e encerre o ciclo.", "selo", 1],
	"final_ruim": ["O Novo Senhor", "Sente-se no trono.", "coroa_pontas", 1],
	"aparo": ["Olho de Ferreiro", "Faça 10 aparos perfeitos.", "espelho_obsidiana", 10],
	"esquiva": ["Sombra da Lua", "Faça 10 esquivas perfeitas.", "sandalia_nevoa", 10],
	"sequencia": ["Tempestade de Aço", "Acerte 20 golpes em sequência.", "fio", 1],
	"carregado": ["Corte da Tempestade", "Acerte o golpe carregado no máximo.", "espada_superior", 1],
	"intocavel": ["Intocável", "Vença um demônio sem levar nenhum golpe.", "omamori", 1],
	"luke": ["Melhor Amigo", "Seja salvo pelo Luke.", "pena", 1],
	"resgate": ["Ninguém Fica para Trás", "Liberte todos os prisioneiros.", "coracao", 1],
	"lenda": ["Lenda de Arashi", "Termine o jogo inteiro na dificuldade Lenda.", "anel", 1],
	"desafio": ["Oito em Fila", "Complete o Desafio dos Demônios.", "sino", 1],
	"desafio_s": ["Mão Firme", "Complete o Desafio dos Demônios sem cair.", "talisma", 1],
}
var _fila_conq: Array = []
var _conq_na_tela := false

func conquista(id: String) -> void:
	if DEMO or not CONQUISTAS.has(id) or perfil["conquistas"].has(id):
		return
	perfil["conquistas"].append(id)
	salvar_perfil()
	if OS.get_cmdline_user_args().has("--gravar"):
		return
	_fila_conq.append(id)
	if not _conq_na_tela:
		_mostra_conquista()

# conquistas de contagem (ex.: 10 aparos)
func conta(id: String) -> void:
	if DEMO or perfil["conquistas"].has(id):
		return
	perfil["cont"][id] = int(perfil["cont"].get(id, 0)) + 1
	if int(perfil["cont"][id]) >= int(CONQUISTAS[id][3]):
		conquista(id)
	elif int(perfil["cont"][id]) % 3 == 0:
		salvar_perfil()

func _mostra_conquista() -> void:
	_conq_na_tela = true
	while not _fila_conq.is_empty():
		var c: Array = CONQUISTAS[_fila_conq.pop_front()]
		var cl := CanvasLayer.new()
		cl.layer = 95
		cl.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(cl)
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", panel_style(0.95, Color(1.0, 0.8, 0.35)))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		pc.add_child(hb)
		hb.add_child(_icone(c[2], 44))
		var vb := VBoxContainer.new()
		vb.add_child(label("CONQUISTA", 12, Color(1, 0.8, 0.4), false))
		vb.add_child(label(c[0], 19, Color(1, 0.95, 0.85)))
		hb.add_child(vb)
		cl.add_child(pc)
		pc.reset_size()
		var vs := get_viewport().get_visible_rect().size
		pc.position = Vector2((vs.x - pc.size.x) / 2.0, -90)
		sfx("powerup", -4.0, 0.0)
		var tw := cl.create_tween().set_ignore_time_scale(true)
		tw.tween_property(pc, "position:y", 74.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(2.4)
		tw.tween_property(pc, "position:y", -90.0, 0.3)
		await tw.finished
		cl.queue_free()
	_conq_na_tela = false

func _icone(nome: String, tam: float) -> TextureRect:
	var t := TextureRect.new()
	var p := "res://assets/icons/%s.png" % nome
	if ResourceLoader.exists(p):
		t.texture = load(p)
	t.custom_minimum_size = Vector2(tam, tam)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

# painel de tela cheia para menus (dificuldade, conquistas); devolve [camada, coluna]
func painel_menu(titulo: String, larg: float) -> Array:
	var cl := CanvasLayer.new()
	cl.layer = 60
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(cl)
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.78)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(fundo)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.custom_minimum_size = Vector2(larg, 0)
	cl.add_child(vb)
	var t := label(titulo, 28, Color(1, 0.86, 0.55))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	return [cl, vb]

func centralizar(c: Control) -> void:
	c.reset_size()
	c.position = ((get_viewport().get_visible_rect().size - c.size) / 2.0).max(Vector2(8, 6))

func escolher_dificuldade(ao_escolher: Callable) -> void:
	var pm := painel_menu("ESCOLHA A DIFICULDADE", 820)
	var cl: CanvasLayer = pm[0]
	var vb: VBoxContainer = pm[1]
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	vb.add_child(hb)
	for k in DIFICULDADES:
		var d: Dictionary = DIFICULDADES[k]
		var b := button("%s\n\n%s" % [tr(d["nome"]), tr(d["desc"])], func():
			cl.queue_free()
			ao_escolher.call(k), 17)
		b.custom_minimum_size = Vector2(264, 170)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sb: StyleBoxFlat = b.get_theme_stylebox("normal").duplicate()
		sb.border_color = d["cor"]
		sb.set_border_width_all(4 if k == "normal" else 2)
		b.add_theme_stylebox_override("normal", sb)
		hb.add_child(b)
	var nota := label("Você pode mudar depois, na pausa, em OPÇÕES.", 15, Color(1, 1, 1, 0.75), false)
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(nota)
	vb.add_child(button("VOLTAR", func(): cl.queue_free(), 17))
	centralizar(vb)
	focar_janela(cl)

func abrir_conquistas() -> void:
	var tem: Array = perfil["conquistas"]
	var pm := painel_menu(tr("CONQUISTAS") + "  %d/%d" % [tem.size(), CONQUISTAS.size()], 900)
	var cl: CanvasLayer = pm[0]
	var vb: VBoxContainer = pm[1]
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(900, 370)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var gr := GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 10)
	gr.add_theme_constant_override("v_separation", 8)
	sc.add_child(gr)
	for id in CONQUISTAS:
		var c: Array = CONQUISTAS[id]
		var ok: bool = tem.has(id)
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", panel_style(0.85, Color(1.0, 0.8, 0.35) if ok else Color(0.35, 0.3, 0.3)))
		pc.custom_minimum_size = Vector2(436, 64)
		pc.mouse_filter = Control.MOUSE_FILTER_PASS
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		pc.add_child(hb)
		var ic := _icone(c[2], 44)
		ic.modulate = Color.WHITE if ok else Color(0.12, 0.1, 0.12, 0.9)
		hb.add_child(ic)
		var tx := VBoxContainer.new()
		tx.add_child(label(c[0], 17, Color(1, 0.93, 0.78) if ok else Color(0.7, 0.66, 0.64)))
		var ds := tr(c[1])
		if not ok and int(c[3]) > 1:
			ds += "  %d/%d" % [int(perfil["cont"].get(id, 0)), int(c[3])]
		tx.add_child(label(ds, 13, Color(1, 1, 1, 0.8 if ok else 0.55), false))
		hb.add_child(tx)
		gr.add_child(pc)
	vb.add_child(button("VOLTAR", func(): cl.queue_free(), 18))
	centralizar(vb)
	focar_janela(cl)

# ================= v0.33: Desafio dos Demônios (todos os chefes em sequência) =================
# Mesmo equipamento para todo mundo, para os tempos serem comparáveis. Não toca no jogo salvo.
const DESAFIO_FASES := ["torii", "palacio", "mosteiro", "porto", "laminas", "zafir", "luaroxa", "fortaleza"]
const DESAFIO_KIT := ["coracao", "pena", "contas", "luva", "manto_reflexo", "colar_protetor", "coroa_pontas"]
var desafio := {}
var _data_guardada := {}

func em_desafio() -> bool:
	return not desafio.is_empty()

func desafio_liberado() -> bool:
	return not DEMO and bool(perfil["terminou"])

func iniciar_desafio() -> void:
	_data_guardada = data
	desafio = {"i": 0, "hp": -1}
	new_game()
	data["itens"] = DESAFIO_KIT.duplicate()
	data["poderes"] = ["furia", "jade", "carmesim", "vazio", "coleta", "reflexo", "ilusao", "aereo", "corrente"]
	data["equipado"] = "furia"
	data["vistos"] = ["luke_salvo", "tetsu_morte", "dica_encanto", "dica_faro", "dica_arranque"]
	goto("level", DESAFIO_FASES[0])

func desafio_proximo(hp: int) -> void:
	if _going:
		return
	desafio["hp"] = hp
	desafio["i"] += 1
	if int(desafio["i"]) >= DESAFIO_FASES.size():
		goto("desafio_fim")
	else:
		goto("level", DESAFIO_FASES[desafio["i"]])

func sair_desafio() -> void:
	if em_desafio():
		desafio = {}
		data = _data_guardada

# ================= v0.33: medidor de fluidez =================
# Conta o tempo real entre quadros durante as fases. No link de teste e na demo, manda só a média
# e a mínima para o contador de visitas (sem nenhum dado da pessoa), para medirmos em celulares de verdade.
var _fl_ant := 0
var _lento := 0.0
var _fl_hist := PackedInt32Array()
var _fl_n := 0
var _fl_soma := 0.0
var _fl_lbl: Label
var _fl_quadros: Array = []

func _medir_fluidez() -> void:
	var agora := Time.get_ticks_usec()
	var d := (agora - _fl_ant) / 1000.0
	_fl_ant = agora
	if _fl_hist.is_empty():
		_fl_hist.resize(251)
	if mostrar_fps:
		if _fl_lbl == null:
			_fl_lbl = label("", 14, Color(0.7, 1.0, 0.7), false)
			_fl_layer().add_child(_fl_lbl)
		_fl_quadros.append(d)
		if _fl_quadros.size() >= 30:
			var s := 0.0
			var mx := 0.0
			for q in _fl_quadros:
				s += q
				mx = maxf(mx, q)
			_fl_lbl.text = "%d FPS · mín %d" % [int(round(30000.0 / maxf(s, 0.1))), int(1000.0 / maxf(mx, 0.1))]
			_fl_quadros.clear()
			_fl_lbl.position = Vector2(get_viewport().get_visible_rect().size.x - 230.0, 14.0)
	if _fl_lbl:
		_fl_lbl.visible = mostrar_fps
	# só vale jogo rodando; pausas longas (aba escondida, carregamento) ficam de fora
	if current == null or current.get("level_id") == null or get_tree().paused or _going or d > 250.0:
		return
	_fl_hist[int(d)] += 1
	# (v0.44) celular sofrendo (menos de 38 quadros por segundo por 8 segundos): os efeitos de luz se apagam sozinhos
	_lento = minf(8.0, _lento + d / 1000.0) if d > 26.0 else maxf(0.0, _lento - d / 500.0)
	if _lento >= 8.0 and not _leve_auto and OS.has_feature("web"):
		_leve_auto = true
		if current.has_method("aplica_efeitos"):
			current.aplica_efeitos()
	_fl_n += 1
	_fl_soma += d

var _fl_cl: CanvasLayer
func _fl_layer() -> CanvasLayer:
	if _fl_cl == null:
		_fl_cl = CanvasLayer.new()
		_fl_cl.layer = 96
		add_child(_fl_cl)
	return _fl_cl

# [média, mínima]: a mínima é o ritmo dos 1% de quadros mais lentos (os engasgos)
func fluidez() -> Array:
	if _fl_n < 60:
		return []
	var resta := int(ceil(_fl_n * 0.01))
	var ms := 250
	while ms > 0:
		resta -= _fl_hist[ms]
		if resta <= 0:
			break
		ms -= 1
	return [int(round(1000.0 * _fl_n / _fl_soma)), int(round(1000.0 / maxf(ms, 1.0)))]

func _enviar_fluidez() -> void:
	var f := fluidez()
	if _fl_soma < 20000.0 or f.is_empty():
		return
	if OS.has_feature("web"):
		var fase := String(current.level_id) if current and current.get("level_id") != null else "x"
		_visita_marco("fluidez-%s-media-%d-minima-%d" % [fase, int(f[0] / 5) * 5, int(f[1] / 5) * 5])
	_fl_hist.fill(0)
	_fl_n = 0
	_fl_soma = 0.0

# ================= v0.33: PC (teclado e controle) =================
var toque := DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--toque")

func _preparar_pc() -> void:
	if OS.has_feature("pc") and OS.has_feature("template"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not toque:
		toque = true   # notebook com tela de toque: os botões aparecem no primeiro toque
	if OS.has_feature("web"):
		return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed)):
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)

# janela aberta por cima: no teclado/controle, só os botões dela recebem foco até ela fechar
func focar_janela(janela: Node) -> void:
	if toque:
		return
	var de_tras: Array = []
	for b in get_tree().root.find_children("*", "Button", true, false):
		if b.focus_mode != Control.FOCUS_NONE and not janela.is_ancestor_of(b):
			b.focus_mode = Control.FOCUS_NONE
			de_tras.append(b)
	var bs := janela.find_children("*", "Button", true, false)
	if not bs.is_empty():
		bs[0].grab_focus.call_deferred()
	janela.tree_exited.connect(func():
		for b in de_tras:
			if is_instance_valid(b):
				b.focus_mode = Control.FOCUS_ALL)

# menus por teclado/controle: a primeira seta (ou direcional) acende o primeiro botão do menu de cima
func _unhandled_input(e: InputEvent) -> void:
	if toque or get_viewport().gui_get_focus_owner() != null:
		return
	for a in ["ui_up", "ui_down", "ui_left", "ui_right", "ui_focus_next"]:
		if e.is_action_pressed(a):
			var melhor: Button = null
			var cam := -9999
			for b in get_tree().root.find_children("*", "Button", true, false):
				if not b.is_visible_in_tree() or b.focus_mode == Control.FOCUS_NONE:
					continue
				var c: CanvasLayer = b.get_canvas_layer_node()
				var l := c.layer if c else 0
				if l > cam:
					cam = l
					melhor = b
			if melhor:
				melhor.grab_focus()
				get_viewport().set_input_as_handled()
			return
