extends Node2D
# (v0.43) rastro de fogo do arranque (Sandálias do Vento): queima quem pisar. Cada labareda fere cada inimigo uma vez.
var level: Node
var ja := {}          # compartilhado entre as labaredas do mesmo arranque
var _t := 0.0
var _s := randf()

func _physics_process(dt: float) -> void:
	_t += dt
	if _t > 1.1:
		queue_free()
		return
	if _t > 0.06:
		var r := Rect2(global_position + Vector2(-26, -44), Vector2(52, 46))
		for f in get_tree().get_nodes_in_group("foes"):
			if not ja.has(f) and is_instance_valid(f) and not f.get("dead") and r.intersects(f.hurt_rect()):
				ja[f] = true
				f.take_hit(1, 1 if f.global_position.x > global_position.x else -1, "fogo")
	queue_redraw()

func _draw() -> void:
	var FS = load("res://src/fxsprite.gd")
	var m: Array = FS.SHEETS["onda_brasa"]
	var n := int((_t + _s) * 14.0) % int(m[3])
	var k := minf(1.0, _t / 0.08) * clampf((1.1 - _t) / 0.35, 0.0, 1.0)
	FS.draw_sheet(self, "onda_brasa", Rect2((n % int(m[2])) * m[0], (n / int(m[2])) * m[1], m[0], m[1]), Vector2.ZERO, 1.5 * k + 0.2, _s > 0.5, Color(1, 1, 1, k))
