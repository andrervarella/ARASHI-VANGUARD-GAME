extends Node2D
# (v0.43) Alvo que a katana acerta no meio da luta: a comida podre de Xui, o espelho de Mei.
# Entra no grupo "breakable" para o golpe do Ren achá-lo, mas não tem corpo: ninguém tromba nele.
signal acertado(dir)
signal quebrou
var kind := "alvo"
var size := Vector2(90, 90)
var hp := 1
var vida := 4.0
var level: Node
var desenha: Callable
var _tr := 0.0
var t := 0.0

func _ready() -> void:
	add_to_group("breakable")
	z_index = 14

func get_rect() -> Rect2:
	return Rect2(global_position + Vector2(-size.x * 0.5, -size.y), size)

func hit_by(_k: String) -> void:
	hp -= 1
	_tr = 0.15
	Game.sfx("clash", -6.0)
	acertado.emit(level.player.facing if level and level.player else 1)
	if hp <= 0:
		remove_from_group("breakable")
		quebrou.emit()
		queue_free()

func _process(dt: float) -> void:
	if level and level.frozen:
		return
	t += dt
	vida -= dt
	_tr = maxf(0.0, _tr - dt)
	modulate.a = clampf(vida / 0.4, 0.0, 1.0)
	if vida <= 0.0:
		queue_free()
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(randf_range(-4, 4) if _tr > 0.0 else 0.0, 0))
	# anel dourado pulsando: "isto dá para golpear"
	var c := Vector2(0, -size.y * 0.5)
	draw_arc(c, maxf(size.x, size.y) * (0.56 + 0.05 * sin(t * 7.0)), 0, TAU, 32, Color(1, 0.85, 0.4, 0.75), 3.0)
	if desenha.is_valid():
		desenha.call(self)
	draw_set_transform(Vector2.ZERO)
