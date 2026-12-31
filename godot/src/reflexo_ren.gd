extends Node2D
# Reflexo do Ferreiro (poder de Mei Shian, v0.18): uma cópia violeta de Ren que o segue
# um passo atrás, imita cada pose e repete cada golpe no próprio lugar.

var ren: Node
var level: Node
var life := 8.0
var _spr: AnimatedSprite2D
var _done := {}
var _last_atk := -1.0

func _ready() -> void:
	z_index = -1
	_spr = load("res://src/actor_sprite.gd").new()
	_spr.setup("ren")
	_spr.modulate = Color(0.75, 0.5, 1.0, 0.0)
	add_child(_spr)
	create_tween().tween_property(_spr, "modulate:a", 0.72, 0.3)

func _physics_process(dt: float) -> void:
	if ren == null or not is_instance_valid(ren) or ren.state == "dead":
		queue_free()
		return
	life -= dt
	if life <= 0.0:
		set_physics_process(false)
		var tw := create_tween()
		tw.tween_property(_spr, "modulate:a", 0.0, 0.4)
		tw.tween_callback(queue_free)
		return
	var alvo: Vector2 = ren.global_position + Vector2(-ren.facing * 95.0, 0)
	global_position = global_position.lerp(alvo, minf(1.0, dt * 9.0))
	# imita a pose de Ren quadro a quadro
	var rs: AnimatedSprite2D = ren.spr
	if _spr.animation != rs.animation:
		_spr.play_anim(rs.animation, true, rs.speed_scale)
	_spr.frame = rs.frame
	_spr.set_facing(ren.facing)
	# repete o golpe: mesmo retângulo de ataque, deslocado até o reflexo
	if ren.state == "attack" and ren.atk_t >= ren.atk_from and ren.atk_t <= ren.atk_to:
		if _last_atk < 0.0 or ren.atk_t < _last_atk:
			_done.clear()
		_last_atk = ren.atk_t
		var r: Rect2 = ren.attack_rect()
		r.position += global_position - ren.global_position
		for f in get_tree().get_nodes_in_group("foes"):
			if _done.has(f) or not is_instance_valid(f) or f.get("dead"):
				continue
			if r.intersects(f.hurt_rect()):
				_done[f] = true
				if f.get("is_boss"):
					f.fraqueza("reflexo")
				f.take_hit(maxi(1, int(ren.atk_dmg) - 1), ren.facing, "katana")
				load("res://src/fx.gd").spawn(level, "spark", r.get_center(), {"col": Color(0.8, 0.55, 1.0), "r": 70.0, "life": 0.2})
	elif ren.state != "attack":
		_last_atk = -1.0
