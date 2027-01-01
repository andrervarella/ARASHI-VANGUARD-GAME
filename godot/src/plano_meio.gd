extends Node2D
# (v0.44, DEC-041) Plano do meio: fica entre a pintura do fundo e o chão do jogo e anda mais devagar que o chão.
# Usa só peças que o jogo já tem (props e recortes das próprias pinturas), apagadas e com névoa no pé,
# para dar profundidade sem parecer coisa de tocar. Desenhado uma vez só.
const K := 0.42                 # quanto acompanha a câmera (0 = colado no chão, 1 = colado na tela)
# [peça, altura, tom] por lugar; a névoa é a cor da faixa no pé
const P := {
	"torii": [[["meio/pinheiro", 185], ["props/lanterna_pedra", 150], ["meio/arvore2", 330]], Color(0.5, 0.42, 0.55), Color(0.36, 0.12, 0.2, 0.5)],
	"palacio": [[["meio/pilar", 620]], Color(0.42, 0.4, 0.42), Color(0.2, 0.12, 0.2, 0.45)],
	"mosteiro": [[["meio/arvore", 470], ["props/estatua_monge", 190], ["meio/arvore2", 340]], Color(0.62, 0.58, 0.75), Color(0.42, 0.36, 0.55, 0.55)],
	"porto": [[["props/caixas_porto", 170], ["props/ancora", 190], ["props/barris", 130]], Color(0.34, 0.42, 0.48), Color(0.16, 0.26, 0.3, 0.55)],
	"laminas": [[["props/espadas_quebradas", 150], ["props/lanterna_pedra", 170], ["meio/arvore2", 360]], Color(0.42, 0.34, 0.52), Color(0.3, 0.14, 0.36, 0.5)],
	"zafir": [[["props/lanterna_desejo", 260], ["meio/pinheiro", 180]], Color(0.52, 0.32, 0.4), Color(0.5, 0.14, 0.26, 0.45)],
	"luaroxa": [[["props/estandarte", 280], ["props/lanterna_pedra", 160], ["meio/pinheiro", 190]], Color(0.42, 0.36, 0.6), Color(0.3, 0.16, 0.5, 0.5)],
	"fortaleza": [[["props/estandarte", 260], ["props/espadas_quebradas", 160], ["meio/arvore2", 360]], Color(0.42, 0.26, 0.3), Color(0.4, 0.06, 0.1, 0.5)],
}
var level: Node
var GY := 900.0
var largura := 8000.0
var _nev: Node2D
var _tx := {}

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
		_nev.draw_texture_rect(_tx["n"], Rect2(-1600.0, GY - 120.0, largura + 3200.0, 144.0), true, P[level.level_id][2]))

func _process(_dt: float) -> void:
	if level and level.cam:
		var cx: float = level.cam.get_screen_center_position().x
		position.x = cx * K
		_nev.position.x = fmod(Time.get_ticks_msec() * 0.008, 768.0)

func _draw() -> void:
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
		draw_texture_rect(t, Rect2(x + (w if vira else 0.0), GY - h + 2.0, -w if vira else w, h), false, d[1])
		x += w + rng.randf_range(430.0, 760.0)
		i += 1
