extends Node2D
# (v0.43) coisa rebatida pela katana voando até o chefe (o prato podre de Xui, a relíquia de Kairen).
signal chegou
var alvo: Node2D
var cor := Color(1, 0.8, 0.3)
var _t := 0.0
var _de := Vector2.ZERO

func _ready() -> void:
	_de = position

func _process(dt: float) -> void:
	if not is_instance_valid(alvo) or alvo.dead:
		queue_free()
		return
	_t += dt / 0.28
	var ate: Vector2 = alvo.global_position + Vector2(0, -float(alvo.h) * 0.7)
	position = _de.lerp(ate, minf(1.0, _t)) + Vector2(0, -sin(minf(1.0, _t) * PI) * 70.0)
	queue_redraw()
	if _t >= 1.0:
		chegou.emit()
		queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 26.0, Color(cor.r, cor.g, cor.b, 0.3))
	draw_circle(Vector2.ZERO, 17.0, Color(0.1, 0.06, 0.03))
	draw_circle(Vector2.ZERO, 14.0, cor)
