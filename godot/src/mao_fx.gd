extends Node2D
# Mão espectral que se estica de A até B e volta (Mão Coletora de Ren e mãos de Kairen).

var from := Vector2.ZERO
var to := Vector2.ZERO
var col := Color(0.35, 1.0, 0.6)
var life := 0.45
var _t := 0.0

func _ready() -> void:
	z_index = 30

func _process(dt: float) -> void:
	_t += dt
	if _t >= life:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var k := _t / life
	# estica até o alvo na primeira metade, recolhe na segunda
	var reach := sin(k * PI)
	var tip := from.lerp(to, reach)
	var a := 1.0 - maxf(0.0, k - 0.7) / 0.3
	var dir := (to - from).normalized()
	var nrm := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array()
	for i in range(13):
		var u := i / 12.0
		var p := from.lerp(tip, u) + nrm * sin(u * 9.0 + _t * 20.0) * 6.0 * (1.0 - u)
		pts.append(p - global_position)
	draw_polyline(pts, Color(col.r, col.g, col.b, 0.25 * a), 14.0)
	draw_polyline(pts, Color(col.r, col.g, col.b, 0.85 * a), 5.0)
	var h := tip - global_position
	# palma e dedos
	draw_circle(h, 13.0, Color(col.r, col.g, col.b, 0.3 * a))
	draw_circle(h, 8.0, Color(col.lightened(0.3).r, col.lightened(0.3).g, col.lightened(0.3).b, 0.9 * a))
	for f in range(4):
		var ang := dir.angle() + (f - 1.5) * 0.38
		draw_line(h, h + Vector2(cos(ang), sin(ang)) * 18.0, Color(col.r, col.g, col.b, 0.9 * a), 3.0)

static func spawn(parent: Node, a: Vector2, b: Vector2, c := Color(0.35, 1.0, 0.6), t := 0.45) -> Node2D:
	var m = load("res://src/mao_fx.gd").new()
	m.from = a
	m.to = b
	m.col = c
	m.life = t
	parent.add_child(m)
	return m
