extends Node2D
## LUZ HD-2D LEVE — USO PONTUAL (dono, 22/12/2026; regra em docs/LUZ_HD2D_PONTUAL.md).
## Visual inspirado em Octopath Traveler: luz de verdade em cima da pixel art, sem 3D (o jogo roda no celular pelo navegador).
## Só nas fases em que o FOGO é a cena (Cerco do Refúgio em chamas, Masmorra das Sete Casas à luz de tocha). Nunca como padrão.
##   - fundo: escurece um pouco e as chamas/tochas PINTADAS ganham brilho que tremula (filho do próprio fundo, acompanha a rolagem);
##   - mundo: ambiente escurecido, focos de fogo ao longo da fase iluminando Ren, Luke, chão e inimigos;
##   - guardas com tocha carregam a luz junto (o jogador vê o inimigo chegando pela luz);
##   - luz suave que acompanha o Ren (ele nunca some no escuro).
## Ligado pelo campo "luz" da fase em levels.gd. `--sem-luz` desliga (comparativo). Sem sombras dinâmicas; focos fora da tela se apagam.

var lv: Node2D = null
var cfg: Dictionary = {}
var _t := 0.0
var _scan := 0.0
var _chamas: Array = []        # [PointLight2D, energia_base, semente]
var _focos: Array = []         # PointLight2D no mundo (recortados pela câmera)
var _tochas: Dictionary = {}   # inimigo -> PointLight2D
var _luz_ren: PointLight2D = null

static var _tex: Texture2D = null


static func halo() -> Texture2D:
	if _tex == null:
		var g := GradientTexture2D.new()
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		g.gradient = gr
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(1.0, 0.5)
		g.width = 256
		g.height = 256
		_tex = g
	return _tex


func _luz(cor: Color, energia: float, escala: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = halo()
	l.color = cor
	l.energy = energia
	l.texture_scale = escala
	l.blend_mode = Light2D.BLEND_MODE_ADD
	return l


func setup(level: Node2D, c: Dictionary) -> void:
	lv = level
	cfg = c
	process_mode = Node.PROCESS_MODE_ALWAYS          # o fogo continua vivo nos diálogos e na pausa
	var fogo: Color = cfg.get("cor_fogo", Color(1.0, 0.56, 0.22))
	# mundo
	var m := CanvasModulate.new()
	m.color = cfg.get("ambiente", Color(0.58, 0.55, 0.6))
	add_child(m)
	# fundo (camada própria): escurece e acende as chamas pintadas
	var bg_layer: CanvasLayer = lv.get("_bg_layer")
	var bg: Sprite2D = lv.get("_bg")
	if bg_layer != null and bg != null:
		var mb := CanvasModulate.new()
		mb.color = cfg.get("ambiente_fundo", Color(0.72, 0.68, 0.72))
		bg_layer.add_child(mb)
		var i := 0
		# no máximo 6 chamas no fundo (as maiores)
		var lista: Array = (cfg.get("chamas_fundo", []) as Array).duplicate()
		lista.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)
		for f in lista.slice(0, int(cfg.get("max_chamas_fundo", 6))):
			var v: Vector3 = f
			# brilho somado (não Light2D: luz não atravessa para a camada do fundo); posição/raio em px da pintura 688x384
			var gl := Sprite2D.new()
			gl.texture = halo()
			var cm := CanvasItemMaterial.new()
			cm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			gl.material = cm
			var br: float = float(cfg.get("brilho_fundo", 0.55))
			gl.modulate = Color(fogo.r, fogo.g * 0.85, fogo.b * 0.7, br)
			gl.scale = Vector2.ONE * (v.z * 1.6 / 128.0)
			gl.position = Vector2(v.x, v.y)
			bg.add_child(gl)
			_chamas.append([gl, br, float(i) * 1.7])
			i += 1
	# focos de fogo no mundo, ao longo da fase
	var gy: float = float(lv.get("GY"))
	var j := 0
	for x in cfg.get("focos", []):
		var l2 := _luz(fogo, 1.0, float(cfg.get("raio_foco", 2.4)))
		l2.position = Vector2(float(x), gy - 90.0)
		add_child(l2)
		_focos.append(l2)
		_chamas.append([l2, 1.0, 10.0 + float(j) * 2.3])
		j += 1
	_luz_ren = _luz(Color(1.0, 0.9, 0.8), float(cfg.get("luz_ren", 0.45)), 2.2)
	add_child(_luz_ren)


func _process(dt: float) -> void:
	_t += dt
	# chamas: tremulação irregular (duas ondas + um "estalo" de vez em quando)
	for c in _chamas:
		var s: float = c[2]
		var tr := 0.82 + 0.10 * sin(_t * 9.0 + s) + 0.06 * sin(_t * 23.0 + s * 2.1) + (0.08 if sin(_t * 3.1 + s * 5.0) > 0.93 else 0.0)
		if c[0] is PointLight2D:
			(c[0] as PointLight2D).energy = float(c[1]) * tr
		else:
			(c[0] as CanvasItem).modulate.a = float(c[1]) * tr
	var p: Node2D = lv.get("player")
	if p != null and is_instance_valid(p):
		_luz_ren.global_position = p.global_position + Vector2(-20.0, -130.0)
	# recorte: só os focos perto da tela ficam acesos
	var cam: Camera2D = lv.get("cam")
	if cam != null:
		var cx := cam.get_screen_center_position().x
		var meia := get_viewport_rect().size.x / maxf(cam.zoom.x, 0.01) * 0.5 + 420.0
		for l3 in _focos:
			(l3 as PointLight2D).enabled = absf((l3 as PointLight2D).global_position.x - cx) < meia
	# guardas com tocha levam a luz junto
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.4
		for f in get_tree().get_nodes_in_group("foes"):
			if str(f.get("variant")) == "tocha" and not _tochas.has(f):
				var lt := _luz(Color(1.0, 0.6, 0.25), 1.1, 1.7)
				add_child(lt)
				_tochas[f] = lt
	for f in _tochas.keys():
		var lt2: PointLight2D = _tochas[f]
		if not is_instance_valid(f) or not (f as Node).is_inside_tree():
			lt2.queue_free()
			_tochas.erase(f)
			continue
		var fc: int = int(f.get("facing")) if f.get("facing") != null else 1
		lt2.global_position = (f as Node2D).global_position + Vector2(fc * 26.0, -100.0)
		lt2.energy = 1.1 * (0.85 + 0.12 * sin(_t * 11.0 + float(f.get_instance_id() % 97)))
