extends Node2D
# Orbe: cura (+2 vida), ki (+35 poder), vida (+1 vida máxima, segredo).

var kind := "cura"
var level: Node
var _t := 0.0
var base_y := 0.0

var magnet := false

func _ready() -> void:
	base_y = position.y
	z_index = 5
	add_to_group("pickup")

func _process(dt: float) -> void:
	_t += dt
	var p = level.player if level else null
	if magnet and p:
		# Mão Coletora: o item voa até Ren
		var tgt: Vector2 = p.global_position + Vector2(0, -70)
		global_position = global_position.move_toward(tgt, 1100.0 * dt)
		base_y = position.y
	else:
		position.y = base_y + sin(_t * 3.0) * 6.0
	queue_redraw()
	if p and p.state != "dead" and p.hurt_rect().grow(20).has_point(global_position):
		match kind:
			"cura": p.heal(2); level.toast("+2 de vigor")
			"ki": p.gain_ki(35.0); level.toast("+ Ruptura")
			"vida":
				Game.mark("frag_%s_%d" % [level.level_id, int(position.x)])
				Game.save()
				Game.data["vida_extra"] = int(Game.data.get("vida_extra", 0)) + 1
				p.heal(99)
				level.toast("Lasca de aço consagrado: +1 de vida máxima!")
		Game.sfx("pickup", -4.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position, {"col": _col(), "r": 50.0, "life": 0.3})
		queue_free()

func _col() -> Color:
	return {"cura": Color(1, 0.25, 0.3), "ki": Color(1, 0.8, 0.25), "vida": Color(1, 0.5, 0.9)}[kind]

var _icon: Texture2D

func _draw() -> void:
	var c := _col()
	if _icon == null:
		var ip := "res://assets/icons/%s.png" % {"cura": "cura", "ki": "ki", "vida": "selo"}[kind]
		if ResourceLoader.exists(ip):
			_icon = load(ip)
	if _icon:
		draw_circle(Vector2.ZERO, 34.0, Color(c.r, c.g, c.b, 0.16 + 0.08 * sin(_t * 6.0)))
		var sz := Vector2(_icon.get_width(), _icon.get_height()) * (1.3 if kind != "vida" else 1.1)
		draw_texture_rect(_icon, Rect2(-sz / 2.0, sz), false)
		if int(_t * 2.0) % 3 == 0:
			draw_circle(Vector2(sz.x * 0.25, -sz.y * 0.3), 3.0, Color(1, 1, 1, 0.8))
		return
	var r := 16.0 if kind != "vida" else 22.0
	draw_circle(Vector2.ZERO, r * 1.8, Color(c.r, c.g, c.b, 0.18 + 0.08 * sin(_t * 6.0)))
	draw_circle(Vector2.ZERO, r, c)
	draw_circle(Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.7))
	draw_arc(Vector2.ZERO, r + 3.0, 0, TAU, 24, Color(0.9, 0.75, 0.4), 2.0)
