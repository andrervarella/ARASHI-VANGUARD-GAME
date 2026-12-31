extends Node2D
# (v0.33) Marca do golpe forte: uma pincelada de tinta (sumi-e) rasga o inimigo.
# nivel 0 = fim do combo (dourado) · 1 = carregado (vermelho) · 2 = Corte da Tempestade: duas pinceladas em X
# e o ideograma 嵐 ("arashi", tempestade), o mesmo do portão da tela-título.

var nivel := 0
var dir := 1
var t := 0.0
var vida := 0.4
var _lascas: Array = []
var _brilho: Node2D
const CORES := [Color(1.0, 0.72, 0.25), Color(1.0, 0.2, 0.1), Color(0.95, 0.04, 0.08)]
static var _tx: Texture2D
static var _bx: Texture2D

static func spawn(parent: Node, pos: Vector2, d: int, n: int) -> void:
	var g = load("res://src/golpe_forte.gd").new()
	g.nivel = n
	g.dir = d
	g.position = pos
	g.z_index = 24
	parent.add_child(g)

# (v0.43) golpe final dos chefes: as duas pinceladas na cor do demônio e, se o corte foi perfeito, o ideograma do pecado
var letra := "嵐"
var tinta: Variant = null
static func final(parent: Node, pos: Vector2, d: int, ideo: String, cor: Color) -> void:
	var g = load("res://src/golpe_forte.gd").new()
	g.nivel = 2
	g.dir = d
	g.letra = ideo
	g.tinta = cor
	g.position = pos
	g.z_index = 24
	parent.add_child(g)

func _ready() -> void:
	if _tx == null:
		_tx = load("res://assets/fx/pincel.png")
		_bx = load("res://assets/fx/brilho.png")
	vida = [0.3, 0.42, 0.85][nivel]
	for i in range([6, 12, 22][nivel]):
		var a := randf_range(-0.8, 0.8) - 0.5
		_lascas.append([Vector2(randf_range(-60, 60), randf_range(-40, 40)), Vector2(cos(a) * dir, sin(a)) * randf_range(180, 520), randf_range(2.5, 6.0) * (1.0 + nivel * 0.3)])
	# clarão atrás da tinta (soma de luz)
	_brilho = Node2D.new()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_brilho.material = m
	_brilho.show_behind_parent = true
	_brilho.draw.connect(func():
		var k := t / vida
		var r: float = [90.0, 130.0, 210.0][nivel] * (0.7 + 0.5 * k)
		var c: Color = tinta if tinta != null else CORES[nivel]
		_brilho.draw_texture_rect(_bx, Rect2(-r, -r, r * 2, r * 2), false, Color(c.r, c.g, c.b, 0.75 * (1.0 - k) * (1.0 - k))))
	add_child(_brilho)

func _process(dt: float) -> void:
	t += dt
	if t >= vida:
		queue_free()
		return
	queue_redraw()
	_brilho.queue_redraw()

# a pincelada corre da entrada para a saída do corte e depois seca
func _traco(ang: float, comp: float, larg: float, atraso: float, cor: Color) -> void:
	var k := clampf((t - atraso) / maxf(0.01, vida - atraso), 0.0, 1.0)
	if t < atraso:
		return
	var abre := minf(1.0, (t - atraso) / 0.07)
	var a := minf(1.0, (1.0 - k) * 1.8)
	draw_set_transform(Vector2.ZERO, ang * dir, Vector2(dir, 1))
	for c in [[1.22, Color(0.04, 0.0, 0.01, 0.9 * a)], [1.0, Color(cor.r, cor.g, cor.b, a)], [0.26, Color(1, 0.95, 0.85, a * (1.0 - k))]]:
		var h: float = larg * float(c[0])
		draw_texture_rect_region(_tx, Rect2(-comp * 0.5, -h * 0.5, comp * abre, h), Rect2(0, 0, 640.0 * abre, 160), c[1])
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw() -> void:
	var k := t / vida
	var cor: Color = tinta if tinta != null else CORES[nivel]
	if nivel == 2 and letra != "":
		var tam := 200
		var font := Game.FONT_SERIF
		var s := 1.5 - 0.5 * minf(1.0, k * 6.0)
		var a := minf(1.0, k * 8.0) * minf(1.0, (1.0 - k) * 2.5)
		var off := Vector2(-tam * 0.5, tam * 0.36)
		draw_set_transform(Vector2(0, -150), -0.06, Vector2(s, s))
		draw_string_outline(font, off, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 16, Color(0.04, 0.0, 0.01, 0.8 * a))
		draw_string(font, off, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(cor.r, cor.g, cor.b, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_traco(-0.5, [260.0, 380.0, 540.0][nivel], [44.0, 62.0, 84.0][nivel], 0.0, cor)
	if nivel == 2:
		_traco(0.45, 480.0, 70.0, 0.09, cor)
	for l in _lascas:
		var p: Vector2 = l[0] + l[1] * t + Vector2(0, 500.0) * t * t
		var tm: float = l[2] * (1.0 - k)
		draw_circle(p, tm, Color(cor.r, cor.g, cor.b, 1.0 - k) if int(l[2] * 10) % 2 == 0 else Color(0.05, 0.0, 0.01, 1.0 - k))
