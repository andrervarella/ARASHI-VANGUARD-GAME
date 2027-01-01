extends Node2D
# (v0.44, DEC-041) Plano do meio: fica entre a pintura do fundo e o chão do jogo e anda mais devagar que o chão.
# Usa só peças que o jogo já tem (props e recortes das próprias pinturas), apagadas e com névoa no pé,
# para dar profundidade sem parecer coisa de tocar. Desenhado uma vez só.
const K := 0.42                 # quanto acompanha a câmera (0 = colado no chão, 1 = colado na tela)
# [peça, altura, tom] por lugar; a névoa é a cor da faixa no pé
# Regra (revisão v0.44): nunca usar aqui a arte de algo que o jogador golpeia (lanterna do desejo, estandarte, espelho,
# sino, baú, caixa) nem nada que pareça piso. Altura: até umas 2,4 vezes o tamanho da peça, para o pixel não engrossar.
const P := {
	"torii": [[["meio/pinheiro", 150], ["props/lanterna_pedra", 150], ["meio/arvore2", 300]], Color(0.5, 0.42, 0.55), Color(0.36, 0.12, 0.2, 0.5)],
	"palacio": [[["meio/pilar", 620]], Color(0.42, 0.4, 0.42), Color(0.2, 0.12, 0.2, 0.45)],
	"mosteiro": [[["meio/arvore", 470], ["props/estatua_monge", 190], ["meio/arvore2", 300]], Color(0.62, 0.58, 0.75), Color(0.42, 0.36, 0.55, 0.55)],
	"laminas": [[["props/espadas_quebradas", 150], ["props/lanterna_pedra", 170], ["meio/arvore2", 300]], Color(0.42, 0.34, 0.52), Color(0.3, 0.14, 0.36, 0.5)],
}
# (v0.45) Terras com peças próprias (P57, desenhadas pelo ChatGPT): dois planos. "perto" anda com a câmera um pouco,
# "longe" anda mais e some na névoa. Escala fixa, para o pixel ficar do tamanho do pixel da pintura do fundo.
const KL := 0.66
const E_PERTO := 1.3   # cabe inteira na tela com Ren no chão
const E_LONGE := 1.05
const P2 := {
	"porto": {"perto": ["porto_guindaste", "porto_barco", "porto_poste_redes"], "longe": ["porto_mastro"],
		"tom": Color(0.62, 0.72, 0.78), "fundo": Color(0.15, 0.25, 0.3), "nevoa": Color(0.16, 0.26, 0.3, 0.55)},
	"zafir": {"perto": ["zafir_coluna_seda", "zafir_palmeira", "zafir_biombo"], "longe": ["zafir_arco"],
		"tom": Color(0.66, 0.56, 0.6), "fundo": Color(0.36, 0.1, 0.18), "nevoa": Color(0.5, 0.14, 0.26, 0.45)},
	"luaroxa": {"perto": ["luaroxa_cerejeira", "luaroxa_coluna_dragao", "luaroxa_leao"], "longe": ["luaroxa_pagode"],
		"tom": Color(0.72, 0.68, 0.82), "fundo": Color(0.24, 0.13, 0.42), "nevoa": Color(0.3, 0.16, 0.5, 0.5)},
	"fortaleza": {"perto": ["fortaleza_pilar_corrente", "fortaleza_braseiro", "fortaleza_pilar_mascara"], "longe": ["fortaleza_torre"],
		"tom": Color(0.78, 0.66, 0.68), "fundo": Color(0.32, 0.06, 0.1), "nevoa": Color(0.4, 0.06, 0.1, 0.5)},
}
var level: Node
var GY := 900.0
var largura := 8000.0
var _nev: Node2D
var _tx := {}
var _pecas: Array = []   # [sprite, meia largura, plano]
var _longe: Node2D
var limpa := false   # luta com Shin-Oni: nada na frente dos sinais do céu
var _mats: Array = []   # [material, cor da névoa]
var _some := 0.0
var _vaos: Array = []   # buracos: [começo, fim]

static func tem(id: String) -> bool:
	return P.has(id) or P2.has(id)

func setup(lv: Node) -> void:
	level = lv
	GY = lv.GY
	largura = float(lv.D["largura"])
	z_index = -5
	var g: Array = lv.D["ground"].duplicate()
	g.sort_custom(func(a, b): return a[0] < b[0])
	for i in range(g.size() - 1):
		_vaos.append([float(g[i][1]), float(g[i + 1][0])])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cor_nevoa: Color
	if P2.has(lv.level_id):
		var d2: Dictionary = P2[lv.level_id]
		cor_nevoa = d2["nevoa"]
		_longe = Node2D.new()
		add_child(_longe)
		_fileira(_longe, d2["longe"], E_LONGE, KL, 0.5, d2, 700.0, 1150.0, 520.0)
		_fileira(self, d2["perto"], E_PERTO, K, 0.16, d2, 620.0, 980.0, 240.0)
		_afasta_na_arena()
	else:
		cor_nevoa = P[lv.level_id][2]
		for p in P[lv.level_id][0]:
			_tx[p[0]] = load("res://assets/%s.png" % p[0])
	_tx["n"] = load("res://assets/fx/nevoa_faixa.png")
	_nev = Node2D.new()
	_nev.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_nev.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(_nev)
	_nev.draw.connect(func():
		# uma fileira só, três vezes maior (repetir na altura fazia listras)
		_nev.draw_set_transform(Vector2(-1600.0, GY - 120.0), 0.0, Vector2(3, 3))
		_nev.draw_texture_rect(_tx["n"], Rect2(0, 0, (largura + 3200.0) / 3.0, 48.0), true, cor_nevoa))
	if P.has(lv.level_id):
		_planta()

# a arena mudou de luz: as peças e a névoa delas acompanham
func tinge(k: float, baixo: Vector3, brasa: Vector3) -> void:
	modulate = Color.WHITE.lerp(Color(baixo.x, baixo.y, baixo.z), k)
	for m in _mats:
		var n: Color = m[1]
		m[0].set_shader_parameter("nevoa", n.lerp(Color(n.get_luminance() * baixo.x + brasa.x * 0.35, n.get_luminance() * baixo.y + brasa.y * 0.35, n.get_luminance() * baixo.z + brasa.z * 0.35), k))

# quanto a peça aparece com a câmera em cx. Perto de um buraco ela se dissolve conforme a DISTÂNCIA, nunca de repente:
# nada pode parecer chão onde não há. O plano longe fica sempre: está na névoa, do outro lado do vão.
func alfa(p: Array, cx: float) -> float:
	if p[2] == _longe:
		return 1.0
	var x: float = p[0].position.x + cx * K
	var d := 9999.0
	for b in _vaos:
		d = minf(d, maxf(b[0] - (x + p[1]), (x - p[1]) - b[1]))
	return smoothstep(0.0, 170.0, d)

# com a câmera parada na arena, uma peça longe não pode ficar escondida atrás de uma perto
func _afasta_na_arena() -> void:
	if not level.D.has("arena"):
		return
	var cx: float = (float(level.D["arena"][0]) + float(level.D["arena"][1])) * 0.5
	for l in _pecas:
		if l[2] != _longe:
			continue
		for p in _pecas:
			if p[2] == _longe:
				continue
			var dx: float = (l[0].position.x + cx * KL) - (p[0].position.x + cx * K)
			var falta: float = l[1] + p[1] + 60.0 - absf(dx)
			if falta > 0.0 and absf(dx) < 700.0:
				l[0].position.x += falta * (1.0 if dx >= 0.0 else -1.0)

func _process(_dt: float) -> void:
	if level and level.cam:
		var cx: float = level.cam.get_screen_center_position().x
		position.x = cx * K
		if _longe:
			_longe.position.x = cx * (KL - K)
		_nev.position.x = fmod(Time.get_ticks_msec() * 0.008, 768.0)
		_some = move_toward(_some, 1.0 if limpa else 0.0, _dt * 1.2)
		for p in _pecas:
			var a := alfa(p, cx) * (1.0 - _some)
			p[0].modulate.a = a
			p[0].visible = a > 0.01

func _planta() -> void:
	var d: Array = P[level.level_id]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(level.level_id)
	var x := 260.0
	var i := 0
	while x < largura * (1.0 - K) + 900.0:
		var p: Array = d[0][i % d[0].size()]
		var t: Texture2D = _tx[p[0]]
		var h: float = float(p[1]) * rng.randf_range(0.9, 1.12)
		var w := h * t.get_width() / t.get_height()
		var vira := rng.randf() < 0.5
		var e := Sprite2D.new()
		e.texture = t
		e.flip_h = vira
		e.scale = Vector2.ONE * h / t.get_height()
		e.position = Vector2(x + w * 0.5, GY - h * 0.5 + 2.0)
		e.modulate = d[1]
		add_child(e)
		move_child(e, 0)   # a névoa cobre os pés
		_pecas.append([e, w * 0.5, self])
		x += w + rng.randf_range(430.0, 760.0)
		i += 1

# distribui as peças com espaço desigual, embaralhadas, sem repetir a vizinha
func _fileira(onde: Node2D, nomes: Array, esc: float, k: float, longe: float, d: Dictionary, vao0: float, vao1: float, x0: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(level.level_id + str(k))
	var m := ShaderMaterial.new()
	m.shader = load("res://src/meio.gdshader")
	m.set_shader_parameter("nevoa", d["fundo"])
	m.set_shader_parameter("f", longe)
	_mats.append([m, d["fundo"]])
	var x := x0
	var ult := ""
	var saco: Array = []
	while x < largura * (1.0 - k) + 900.0:
		if saco.is_empty():
			saco = nomes.duplicate()
			for i in range(saco.size() - 1, 0, -1):
				var j := rng.randi_range(0, i)
				var tmp = saco[i]
				saco[i] = saco[j]
				saco[j] = tmp
			if saco.size() > 1 and saco[-1] == ult:
				saco.push_front(saco.pop_back())
		if saco.size() > 1 and saco[-1] == ult:
			saco.push_front(saco.pop_back())
		ult = saco.pop_back()
		var e := Sprite2D.new()
		e.texture = load("res://assets/meio/%s.png" % ult)
		e.material = m
		e.modulate = d["tom"]
		e.scale = Vector2.ONE * esc
		e.flip_h = rng.randf() < 0.5
		var w := e.texture.get_width() * esc
		e.position = Vector2(x + w * 0.5, GY - e.texture.get_height() * esc * 0.5 + 3.0)
		onde.add_child(e)
		_pecas.append([e, w * 0.5, onde])
		x += w + rng.randf_range(vao0, vao1)
