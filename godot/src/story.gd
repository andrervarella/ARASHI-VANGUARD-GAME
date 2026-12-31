extends CanvasLayer
# Storyboard: quadros com movimento lento de câmera, faixas de cinema e legenda por código.

var story_id := "abertura"
var _slides: Array = []
var _i := -1
var _img: TextureRect
var _img2: TextureRect
var _sub: Label
var _center: Label
var _timer := 0.0
var _dur := 4.0
var _typing: Tween
var _busy := false
var _video: VideoStreamPlayer
var _bars: Array = []
var _fill: TextureRect
var _voz: AudioStreamPlayer
# (v0.18) cenas do dono que devem aparecer inteiras, sem corte nem zoom
const INTEIRAS := ["intro_heroi", "sete_silhuetas", "pingente_luz", "cerco", "tetsu_morte", "tumulo", "wu", "kairen", "mei", "shuyin", "seiran", "esperanca", "fortaleza", "revelacao", "shin_memoria", "escolha", "bom_reforja", "bom_portao", "bom_epilogo", "ruim_trono", "ruim_luke", "ruim_ciclo", "selos_forjados", "seita", "luke_grades", "selos_rompidos", "tetsu_forja", "forma_carmesim", "reconstrucao", "marcas_ren", "shin_trono", "aliados_selos", "sete_marcas", "ren_caido", "ren_luke_juntos", "luke_traz_de_volta", "selos_adormecidos", "dois_selos", "selo_preguica", "selo_avareza", "selo_inveja", "selo_luxuria", "selo_soberba", "casas_fogem", "forja_refugio", "povo_ergue_olhar", "heranca_ren", "mapa", "ritual", "riqueza", "dominio", "humildes", "aldeia", "lua_vermelha", "portao_trancado", "fuga", "ren_luke_estrada", "refugio", "mapa_paz", "nasce_maldicao"]
var _subbg: TextureRect
const FOCOS := preload("res://src/focos.gd")
var _foco_tw: Tween
var _voz_de := ""
var _voz_idx: Array = []   # demo: índice original de cada quadro (para achar a narração certa)

func _ready() -> void:
	var st: Dictionary = load("res://src/stories.gd").S.get(story_id, {})
	if st.has("usa"):
		# mesma pintura e mesma voz de outra história
		_voz_de = st["usa"]
		st = load("res://src/stories.gd").S[st["usa"]].merged({"jogo": st["jogo"], "musica": st["musica"]}, true)
	_slides = st.get("quadros", [])
	if not Game.DEMO and st.has("jogo"):
		var sel_j: Array = []
		for k in st["jogo"]:
			sel_j.append(_slides[k])
		_voz_idx = st["jogo"]
		_slides = sel_j
	if Game.DEMO and st.has("demo"):
		var sel: Array = []
		for k in st["demo"]:
			sel.append(_slides[k])
		_voz_idx = st["demo"]
		_slides = sel
	Game.music(st.get("musica", "titulo"), -6.0 if st.get("musica", "") == "abertura" else -10.0)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_fill = _make_img()
	_fill.modulate = Color(0.28, 0.26, 0.3)
	_fill.visible = false
	_img2 = _make_img()
	_img = _make_img()
	# faixas de cinema
	for k in range(2):
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
		_bars.append(bar)
	_subbg = TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	var gr := Gradient.new()
	gr.set_color(0, Color(0, 0, 0, 0))
	gr.set_color(1, Color(0, 0, 0, 0.85))
	gt.gradient = gr
	_subbg.texture = gt
	_subbg.stretch_mode = TextureRect.STRETCH_SCALE
	_subbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_subbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_subbg)
	_sub = Game.label("", 24, Color(0.98, 0.95, 0.9))
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_sub)
	_center = Game.label("", 34, Color(0.98, 0.92, 0.85))
	_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_center.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_center)
	var skip := Game.button("PULAR CENA ▶▶", _finish, 15)
	skip.position = Vector2(12, 12)
	add_child(skip)
	var hint := Game.label("", 16, Color(1, 0.92, 0.75), false)
	hint.name = "hint"
	add_child(hint)
	_voz = AudioStreamPlayer.new()
	_voz.bus = "Efeitos"
	_voz.bus = "Master"
	_voz.finished.connect(func(): Game.music_volume_fade(-10.0, 0.8))
	add_child(_voz)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_next()

# Ken Burns: zoom lento e pan alternado
func _ken_burns(dir: float) -> void:
	_img.scale = Vector2.ONE * 1.04
	_img.position = Vector2(-18.0 * dir, 0)
	var kb := create_tween().set_parallel(true)
	kb.tween_property(_img, "scale", Vector2.ONE * 1.14, 14.0).set_trans(Tween.TRANS_SINE)
	kb.tween_property(_img, "position", Vector2(18.0 * dir, -6.0), 14.0).set_trans(Tween.TRANS_SINE)

func _make_img() -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (v0.34) pinturas: o filtro de pixel art do projeto serrilhava
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	return t

func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	_bars[0].position = Vector2.ZERO
	_bars[0].size = Vector2(vs.x, 62)
	_bars[1].position = Vector2(0, vs.y - 62)
	_bars[1].size = Vector2(vs.x, 62)
	_subbg.position = Vector2(0, vs.y - 62 - 150)
	_subbg.size = Vector2(vs.x, 150)
	_sub.position = Vector2(vs.x * 0.08, vs.y - 62 - 96)
	_sub.size = Vector2(vs.x * 0.84, 90)
	_center.position = Vector2(vs.x * 0.1, 0)
	_center.size = Vector2(vs.x * 0.8, vs.y)
	var h: Label = get_node("hint")
	h.position = Vector2(vs.x - 230, vs.y - 44)
	_img.pivot_offset = vs / 2.0
	_img2.pivot_offset = vs / 2.0

func _next() -> void:
	_i += 1
	if _i >= _slides.size():
		_finish()
		return
	var s: Dictionary = _slides[_i]
	_narrar(s)
	if _video_ok(s):
		_play_video(s)
		return
	_dur = float(s.get("dur", 4.0))
	_timer = 0.0
	# troca com fusão
	_img2.texture = _img.texture
	_img2.scale = _img.scale
	_img2.position = _img.position
	_img2.modulate = _img.modulate
	_img2.material = _img.material   # a cena que sai mantém o foco dela
	# (v0.34) a pintura (.jpg) vale antes da pixel art provisória (.png); se a cena ainda não chegou, usa a alternativa
	var ip := ""
	for nome in [String(s["depois"]) if s.has("depois") and _video_visto.has(_i) else String(s["img"]), String(s["img"]), String(s.get("alt", "lua"))]:
		for ext in ["jpg", "png"]:
			if ip == "" and ResourceLoader.exists("res://assets/story/%s.%s" % [nome, ext]):
				ip = "res://assets/story/%s.%s" % [nome, ext]
	_img.texture = load(ip)
	if _auto:
		print("QUADRO %d %s" % [_i, ip.get_file()])   # teste: prova de qual arquivo foi carregado
	_focar(ip.get_file().get_basename())
	_img.modulate.a = 0.0
	var dim: bool = s.get("texto_tela", false) or s.get("titulo", false)
	var target_mod := Color(0.42, 0.38, 0.42, 1) if dim else Color(1, 1, 1, 1)
	var tw := create_tween()
	tw.tween_property(_img, "modulate", target_mod, 0.8)
	# vale o arquivo realmente carregado (a cena nova ou a alternativa enquanto ela não chega)
	var inteira: bool = s.get("inteira", false) or INTEIRAS.has(ip.get_file().get_basename())
	var vs := get_viewport().get_visible_rect().size
	for bar in _bars:
		bar.visible = not inteira
	_fill.visible = inteira
	if inteira:
		# imagem inteira acima da legenda; o fundo escurecido da própria imagem preenche as laterais
		_fill.texture = _desfocada(_img.texture)
		_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_img.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_img.position = Vector2.ZERO
		_img.size = Vector2(vs.x, vs.y - 120.0)
		_img.pivot_offset = _img.size / 2.0
		_img.scale = Vector2.ONE
		_img2.visible = false
		create_tween().tween_property(_img, "scale", Vector2.ONE * 1.02, 14.0)
	else:
		_img2.visible = true
		_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_img.set_anchors_preset(Control.PRESET_FULL_RECT)
		_img.offset_left = 0; _img.offset_top = 0; _img.offset_right = 0; _img.offset_bottom = 0
		_img.pivot_offset = vs / 2.0
	var dir := 1.0 if _i % 2 == 0 else -1.0
	if inteira:
		pass
	else:
		_ken_burns(dir)
	var txt: String = s["txt"]
	_subbg.visible = not dim and txt != ""
	if dim:
		_sub.text = ""
		_center.text = txt
		_center.visible_ratio = 0.0
		_type(_center, txt)
	else:
		_center.text = ""
		_sub.text = txt
		_sub.visible_ratio = 0.0
		_type(_sub, txt)

# (v0.21) narração gravada no Higgsfield: assets/voz/<historia>_<n>.ogg (n = número do quadro)
var _manter_voz := false
func _narrar(s: Dictionary) -> void:
	if _manter_voz:
		_manter_voz = false   # o vídeo acabou: o quadro volta como imagem e a voz continua
		return
	_voz.stop()
	var p := Game.voz_path(_voz_de if _voz_de != "" else story_id, int(_voz_idx[_i]) if _i < _voz_idx.size() else _i)
	if ResourceLoader.exists(p):
		_voz.stream = load(p)
		_voz.volume_db = 2.0
		_voz.play()
		Game.music_volume_fade(-18.0, 0.4)   # a música abaixa enquanto o narrador fala

func _type(l: Label, txt: String) -> void:
	if _typing:
		_typing.kill()
	_typing = create_tween()
	_typing.tween_property(l, "visible_ratio", 1.0, max(0.8, txt.length() / 30.0)).set_delay(0.4)

# (v0.21) Cutscene curta em vídeo (só nos finais). Na web toca um <video> MP4 por cima do jogo,
# baixado do servidor só quando a cena chega (não pesa no carregamento inicial).
var _video_falhou := {}
var _video_visto := {}   # (28/12) o vídeo tocou de verdade: o quadro continua na imagem em que ele terminou
func _video_ok(s: Dictionary) -> bool:
	if not s.has("video") or _video_falhou.has(_i):
		return false
	if OS.has_feature("web"):
		return true
	return ResourceLoader.exists("res://assets/video/%s.ogv" % s["video"])

var _web_video := false
func _play_video(s: Dictionary) -> void:
	_dur = 999.0
	_sub.text = ""
	_center.text = ""
	Game.music_volume_fade(-40.0, 0.6)
	if OS.has_feature("web"):
		_web_video = true
		var txt := tr(String(s.get("txt", ""))).replace("\\", "").replace("'", "\\'").replace("\n", " ")
		JavaScriptBridge.eval("""
			(function(){
			  window._avDone = false;
			  var w = document.createElement('div'); w.id = 'avcut';
			  w.style.cssText = 'position:fixed;inset:0;background:#000;z-index:9999;display:flex;align-items:center;justify-content:center';
			  var v = document.createElement('video'); v.src = 'video/%s.mp4'; v.playsInline = true; v.autoplay = true;
			  v.setAttribute('playsinline',''); v.style.cssText = 'max-width:100%%;max-height:100%%;width:100%%;height:100%%;object-fit:contain';
			  var t = document.createElement('div'); t.textContent = '%s';
			  t.style.cssText = 'position:absolute;left:8%%;right:8%%;bottom:5%%;color:#fbf2e6;font:600 18px sans-serif;text-align:center;text-shadow:0 2px 6px #000';
			  var k = document.createElement('div'); k.textContent = '%s';
			  k.style.cssText = 'position:absolute;right:14px;top:12px;color:#fff;font:700 14px sans-serif;padding:6px 10px;background:rgba(0,0,0,.5);border:1px solid #c9a15a;border-radius:4px';
			  var fim = function(){ window._avDone = true; };
			  v.volume = %s;
			  v.onended = fim; v.onerror = function(){ window._avDone = 'erro'; }; k.onclick = fim; w.onclick = fim;
			  w.appendChild(v); w.appendChild(t); w.appendChild(k); document.body.appendChild(w);
			  var p = v.play(); if (p && p.catch) p.catch(function(){ v.muted = true; v.play().catch(function(){ window._avDone = 'erro'; }); });
			})();
		""" % [s["video"], txt, tr("PULAR CENA ▶▶"), "0.3" if _voz.playing else "0.9"])   # (v0.26) com narrador por cima, o som do vídeo fica baixo
		return
	_video = VideoStreamPlayer.new()
	_video.stream = load("res://assets/video/%s.ogv" % s["video"])
	_video.expand = true
	_video.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_video)
	move_child(_video, 2)
	_sub.text = s["txt"]
	_sub.visible_ratio = 1.0
	_video.finished.connect(_end_video)
	_video.play()

func _end_video() -> void:
	if _web_video:
		_web_video = false
		JavaScriptBridge.eval("var e=document.getElementById('avcut'); if(e){var v=e.querySelector('video'); if(v){v.pause(); v.src='';} e.remove();}")
	elif _video:
		_video.stop()
		_video.queue_free()
		_video = null
	else:
		return
	_video_visto[_i] = true
	# nos finais, o próximo quadro já é a imagem em que o vídeo termina: se o narrador acabou, segue direto
	if _slides[_i].has("depois") and not _voz.playing:
		Game.music_volume_fade(-10.0, 0.6)
		_video_falhou[_i] = true
		_next()
		return
	# depois do vídeo, o mesmo quadro aparece como imagem, com o texto e a narração seguindo (web e PC iguais)
	Game.music_volume_fade(-18.0 if _voz.playing else -10.0, 0.6)
	_video_falhou[_i] = true
	if _slides[_i].get("so_video", false):
		# (v0.26) cena só de vídeo (a entrada): terminou, segue direto
		Game.music_volume_fade(-10.0, 0.6)
		_next()
		return
	_manter_voz = true
	_i -= 1
	_next()

var _auto := OS.get_cmdline_user_args().has("--autostory")   # teste: avança sozinho
var _auto_t := 0.0
func _process(dt: float) -> void:
	_timer += dt
	if _auto and not _web_video:
		_auto_t += dt
		if _auto_t > 1.2:
			_auto_t = 0.0
			if _video:
				_end_video()
			else:
				_next()
	if _web_video and _timer > 0.3:
		_timer = 0.0
		if JavaScriptBridge.eval("window._avDone === 'erro'"):
			# sem vídeo (falhou ao carregar): mostra a imagem do quadro no lugar
			_video_falhou[_i] = true
			_web_video = false
			JavaScriptBridge.eval("var e=document.getElementById('avcut'); if(e) e.remove();")
			Game.music_volume_fade(-10.0, 0.5)
			_i -= 1
			_next()
		elif JavaScriptBridge.eval("window._avDone === true"):
			_end_video()
		return
	# nos finais: o narrador passou da duração do vídeo; quando ele termina, segue sozinho
	if _video_visto.has(_i) and _i < _slides.size() and _slides[_i].has("depois") and not _voz.playing and _timer > 0.8:
		_next()
		return
	# o texto só avança quando o jogador toca (quem quer ler tem tempo)
	var h: Label = get_node("hint")
	var l: Label = _center if _center.text != "" else _sub
	var ready := l.visible_ratio >= 1.0 and _video == null and not _web_video
	h.text = "▶ toque para continuar" if ready else ""
	h.modulate.a = 0.55 + 0.45 * sin(_timer * 4.0) if ready else 0.0

func _input(e: InputEvent) -> void:
	var tap: bool = (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_J, KEY_X]) or (e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_A, JOY_BUTTON_X])
	if not tap:
		return
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e.position.y < 70 and e.position.x < 200:
			return   # botão PULAR
	if _web_video:
		return   # o toque é tratado pelo próprio vídeo (pula)
	if _video:
		_end_video()
		return
	var l: Label = _center if _center.text != "" else _sub
	if l.visible_ratio < 1.0:
		if _typing:
			_typing.kill()
		l.visible_ratio = 1.0
	else:
		_next()

func _finish() -> void:
	if _busy:
		return
	_busy = true
	_voz.stop()
	Game.music_volume_fade(-10.0, 0.5)
	if _web_video:
		_web_video = false
		JavaScriptBridge.eval("var e=document.getElementById('avcut'); if(e) e.remove();")
	set_process_input(false)
	Game.advance(story_id)

# a leitura da pintura é a parte cara: uma vez por quadro, para o foco e para as laterais
var _lida: Image
var _lida_de: Texture2D
func _ler(t: Texture2D) -> Image:
	if _lida_de != t:
		_lida_de = t
		_lida = t.get_image()
		if _lida != null and _lida.is_compressed():
			_lida.decompress()
	return _lida

# (v0.42) profundidade de campo: a cena abre nítida e, em 1,4 s, o fundo sai de foco em volta do personagem
func _focar(nome: String) -> void:
	if _foco_tw:
		_foco_tw.kill()
	_img.material = null
	if not FOCOS.F.has(nome):
		return
	var im := _ler(_img.texture)
	if im == null:
		return
	im = im.duplicate()
	im.clear_mipmaps()
	im.shrink_x2()
	im.shrink_x2()
	var m := ShaderMaterial.new()
	m.shader = load("res://src/foco.gdshader")
	m.set_shader_parameter("borrada", ImageTexture.create_from_image(im))
	m.set_shader_parameter("px", Vector2(1.0 / im.get_width(), 1.0 / im.get_height()))
	var fs: Array = FOCOS.F[nome]
	for i in range(3):
		var e: Array = fs[i] if i < fs.size() else [0.0, 0.0, 0.0, 0.0]
		m.set_shader_parameter("f%d" % (i + 1), Vector4(e[0], e[1], e[2], e[3]))
	_img.material = m
	_foco_tw = create_tween()
	_foco_tw.tween_method(func(k: float): m.set_shader_parameter("forca", k), 0.0, 1.0, 1.4).set_delay(0.5).set_trans(Tween.TRANS_SINE)

# (v0.34) laterais: miniatura da cena esticada com filtro suave = desfoque sem custo.
# Antes a cópia nítida repetia personagens (pareciam nove demônios em vez de sete).
func _desfocada(t: Texture2D) -> Texture2D:
	var im := _ler(t)
	if im == null:
		return t
	im = im.duplicate()
	im.resize(209, 118, Image.INTERPOLATE_BILINEAR)
	im.resize(26, 15, Image.INTERPOLATE_LANCZOS)
	im.resize(104, 60, Image.INTERPOLATE_CUBIC)
	return ImageTexture.create_from_image(im)
