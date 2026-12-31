extends Node2D
# (v0.43) área que sente o golpe do Ren (mesa, sino, espelho). Quem desenha e decide é o brinca.gd.
signal bateu(golpe)
var kind := "toque"
var size := Vector2(100, 100)
var _ult := -999

func _ready() -> void:
	add_to_group("breakable")

func get_rect() -> Rect2:
	return Rect2(global_position + Vector2(-size.x * 0.5, -size.y), size)

func hit_by(k: String) -> void:
	# um golpe só conta uma vez, mesmo que a espada passe por vários quadros
	var ag := Time.get_ticks_msec()
	if ag - _ult < 180:
		return
	_ult = ag
	bateu.emit(k)
