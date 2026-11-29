extends Node2D
# Mão espectral que se estica de A até B e volta (Mão Coletora de Ren e mãos de Kairen).

var from := Vector2.ZERO
var to := Vector2.ZERO
var col := Color(0.35, 1.0, 0.6)
var life := 0.45
var _t := 0.0

func _ready() -> void:
	z_index = 30
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m

func _process(dt: float) -> void:
	_t += dt
	if _t >= life:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	# (v0.18) braço de luz liso + mão, em vez de linhas
	var k := _t / life
	var reach := sin(k * PI)
	var tip := from.lerp(to, reach)
	var a := 1.0 - maxf(0.0, k - 0.7) / 0.3
	var FX = load("res://src/fx.gd")
	var o := from - global_position
	var h := tip - global_position
	var ln := (h - o).length()
	draw_set_transform(h, (o - h).angle(), Vector2.ONE)
	draw_texture_rect(FX.tex("estocada"), Rect2(0, -16, ln, 32), false, Color(col.r, col.g, col.b, 0.85 * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_texture_rect(FX.tex("brilho"), Rect2(h - Vector2(40, 40), Vector2(80, 80)), false, Color(col.r, col.g, col.b, 0.8 * a))
	var ht: Texture2D = load("res://assets/fx/mao.png") if ResourceLoader.exists("res://assets/fx/mao.png") else null
	if ht:
		draw_set_transform(h, (h - o).angle(), Vector2.ONE)
		draw_texture_rect(ht, Rect2(-30, -30, 60, 60), false, Color(0.8, 1, 0.9, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func spawn(parent: Node, a: Vector2, b: Vector2, c := Color(0.35, 1.0, 0.6), t := 0.45) -> Node2D:
	var m = load("res://src/mao_fx.gd").new()
	m.from = a
	m.to = b
	m.col = c
	m.life = t
	parent.add_child(m)
	return m
