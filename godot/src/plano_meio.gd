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
	"porto": [[["props/ancora", 200], ["props/lanterna_pedra", 160], ["meio/arvore2", 300]], Color(0.34, 0.42, 0.48), Color(0.16, 0.26, 0.3, 0.55)],
	"laminas": [[["props/espadas_quebradas", 150], ["props/lanterna_pedra", 170], ["meio/arvore2", 300]], Color(0.42, 0.34, 0.52), Color(0.3, 0.14, 0.36, 0.5)],
	"zafir": [[["meio/pinheiro", 150], ["props/lanterna_pedra", 160]], Color(0.52, 0.32, 0.4), Color(0.5, 0.14, 0.26, 0.45)],
	"luaroxa": [[["props/lanterna_pedra", 170], ["meio/arvore", 430], ["meio/pinheiro", 150]], Color(0.42, 0.36, 0.6), Color(0.3, 0.16, 0.5, 0.5)],
	"fortaleza": [[["props/espadas_quebradas", 160], ["meio/arvore", 430], ["props/lanterna_pedra", 170]], Color(0.42, 0.26, 0.3), Color(0.4, 0.06, 0.1, 0.5)],
}
var level: Node
var GY := 900.0
var largura := 8000.0
var _nev: Node2D
var _tx := {}
var _pecas: Array = []   # [sprite, meia largura]

static func tem(id: String) -> bool:
	return P.has(id)

func setup(lv: Node) -> void:
	level = lv
	GY = lv.GY
	largura = float(lv.D["largura"])
	z_index = -5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
		_nev.draw_texture_rect(_tx["n"], Rect2(0, 0, (largura + 3200.0) / 3.0, 48.0), true, P[level.level_id][2]))
	_planta()

func _process(dt: float) -> void:
	if level and level.cam:
		var cx: float = level.cam.get_screen_center_position().x
		position.x = cx * K
		_nev.position.x = fmod(Time.get_ticks_msec() * 0.008, 768.0)
		# sobre um buraco a peça se apaga: nada pode parecer chão onde não há
		for p in _pecas:
			var x: float = p[0].position.x + position.x
			var ok: bool = level.ground_at(x - p[1] - 30.0) < 5000.0 and level.ground_at(x + p[1] + 30.0) < 5000.0 and level.ground_at(x) < 5000.0
			p[0].modulate.a = move_toward(p[0].modulate.a, 1.0 if ok else 0.0, dt * 3.5)
			p[0].visible = p[0].modulate.a > 0.0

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
		_pecas.append([e, w * 0.5])
		x += w + rng.randf_range(430.0, 760.0)
		i += 1
