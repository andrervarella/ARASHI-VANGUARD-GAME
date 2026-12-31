extends Node2D
# Primeiro plano em paralaxe (DEC-026): silhuetas escuras que passam na frente da câmera,
# mais rápido que o mundo, para dar profundidade. Finas e espaçadas para não esconder o jogo.

var level: Node
var theme := "ferreiros"
var largura := 6000.0
var GY := 900.0
var sem_topo := false:   # só a gravação de marketing liga (marketing/gameplay-reel)
	set(v):
		sem_topo = v
		if _topo:
			_topo.queue_redraw()
const K := 0.35
var _topo: Node2D
const SIL := Color(0.03, 0.02, 0.04, 0.93)

func _ready() -> void:
	z_index = 23
	_topo = Node2D.new()
	add_child(_topo)
	_topo.draw.connect(func():
		if sem_topo:
			return
		var n := int(largura * (1.0 + K) / 900.0) + 2
		for i in range(0, n, 2):
			_top(500.0 + i * 900.0 + (i % 3) * 120.0, i))

func _process(_dt: float) -> void:
	if level and level.cam:
		position.x = -level.cam.get_screen_center_position().x * K
		var c: Vector2 = level.cam.get_screen_center_position()
		_topo.skew = sin(Time.get_ticks_msec() * 0.0009) * 0.012 + level.balanco(c.x) * 0.05
		_topo.position.y = c.y - get_viewport().get_visible_rect().size.y * 0.5 / level.cam.zoom.y

func _draw() -> void:
	# (v0.14) nada de colunas de cima a baixo: elas pareciam faixas pretas (defeito).
	# Agora: galhos/cortinas pendendo do alto e arbustos/pedras baixos, só nas bordas da tela.
	var n := int(largura * (1.0 + K) / 900.0) + 2
	for i in range(n):
		var x := 500.0 + i * 900.0 + (i % 3) * 120.0
		if i % 2 == 0:
			pass   # enfeites do alto: nó separado (_topo), desenhado uma vez só
		else:
			_low(x, i)
	_grass()

func _sil(a := 0.9) -> Color:
	var c: Color = {"torii": Color(0.10, 0.03, 0.05), "palacio": Color(0.07, 0.03, 0.06), "vila": Color(0.03, 0.05, 0.06), "mosteiro": Color(0.05, 0.04, 0.08), "porto": Color(0.03, 0.04, 0.05), "zafir": Color(0.10, 0.03, 0.05), "luaroxa": Color(0.05, 0.03, 0.08)}.get(theme, Color(0.07, 0.04, 0.03))
	return Color(c.r, c.g, c.b, a)

# (v0.33) enfeites do alto em pixel art (PixelLab, assets/topo/), presos à borda de cima da tela:
# antes eram formas chapadas desenhadas por código, e apareciam soltas no ar quando a câmera subia
const TOPO := {"torii": "bordo", "palacio": "borla", "mosteiro": "bandeiras", "porto": "rede", "zafir": "veu", "luaroxa": "estandarte", "vila": "pinheiro"}
var _topo_tx: Texture2D

func _top(x: float, i: int) -> void:
	if _topo_tx == null:
		_topo_tx = load("res://assets/topo/%s.png" % TOPO.get(theme, "lanternas"))
	var tx := _topo_tx
	var esc := 1.45
	var tam := Vector2(tx.get_width(), tx.get_height()) * esc
	var vira := -1.0 if theme in ["torii", "vila"] and i % 4 == 0 else 1.0
	_topo.draw_texture_rect(tx, Rect2(x - tam.x * 0.5, -8.0, tam.x * vira, tam.y), false)

func _low(x: float, i: int) -> void:
	# arbusto/pedras escuros na beira de baixo (passam na frente dos pés)
	var y := GY + 128.0
	var c := _sil(0.92)
	draw_circle(Vector2(x, y - 20), 46.0, c)
	draw_circle(Vector2(x + 48, y - 8), 38.0, c)
	draw_circle(Vector2(x - 46, y - 4), 34.0, c)
	if theme == "torii" or theme == "vila":
		for k in range(5):
			var bx := x - 50 + k * 25
			draw_line(Vector2(bx, y - 30), Vector2(bx + (k - 2) * 8, y - 78 - (k % 2) * 18), c, 4.0)

func _grass() -> void:
	# capim / entulho escuro na beira de baixo da tela (tufos em triângulos simples)
	var w := largura * (1.0 + K) + 1400.0
	var col := Color(0.02, 0.015, 0.03, 0.9)
	draw_rect(Rect2(-200, GY + 122, w + 200, 400), col)
	var x := -200.0
	var k := 0
	while x < w:
		var hgt := 30.0 + 14.0 * sin(k * 1.7) + 8.0 * sin(k * 0.6)
		draw_colored_polygon(PackedVector2Array([Vector2(x, GY + 124), Vector2(x + 18, GY + 128 - hgt), Vector2(x + 38, GY + 124)]), col)
		x += 38.0
		k += 1
