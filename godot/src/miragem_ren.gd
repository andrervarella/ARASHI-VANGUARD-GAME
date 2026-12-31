extends Node2D
# Véu da Ilusão (poder de Shuyin, v0.19): uma miragem rosa de Ren fica parada no lugar.
# Os inimigos comuns por perto perdem o alvo e caminham até ela, encantados.
# Quando acaba, a miragem estoura em pétalas: fere e atordoa quem estiver em volta.

var ren: Node
var level: Node
var life := 6.0
var facing := 1
var _spr: AnimatedSprite2D
var _t := 0.0
const RAIO := 900.0

func _ready() -> void:
	z_index = -1
	add_to_group("isca")
	_spr = load("res://src/actor_sprite.gd").new()
	_spr.setup("ren")
	_spr.play_anim("idle")
	_spr.set_facing(facing)
	_spr.modulate = Color(1.0, 0.55, 0.75, 0.0)
	add_child(_spr)
	create_tween().tween_property(_spr, "modulate:a", 0.7, 0.25)
	_encantar()

# os inimigos comuns por perto passam a seguir a miragem
func _encantar() -> void:
	for f in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(f) or f.get("dead") or f.get("is_boss"):
			continue
		if absf(f.global_position.x - global_position.x) < RAIO:
			f.encanto_t = life
			f.isca = self

func _physics_process(dt: float) -> void:
	if level == null or level.frozen:
		return
	_t += dt
	life -= dt
	# tremor de miragem
	_spr.position.x = sin(_t * 23.0) * 2.0
	_spr.modulate.a = 0.55 + 0.15 * sin(_t * 7.0)
	if int(_t * 4.0) != int((_t - dt) * 4.0):
		_encantar()
	queue_redraw()
	if life <= 0.0:
		_estoura()

func _estoura() -> void:
	set_physics_process(false)
	Game.sfx("clash", -4.0)
	Game.sfx("whisper", -6.0)
	var FX = load("res://src/fx.gd")
	FX.spawn(level, "ring", global_position + Vector2(0, -80), {"col": Color(1, 0.5, 0.7), "r": 260.0, "life": 0.5})
	FX.spawn(level, "spark", global_position + Vector2(0, -80), {"col": Color(1, 0.7, 0.85), "r": 150.0, "life": 0.35})
	level.shake(6.0)
	for f in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(f) or f.get("dead"):
			continue
		if f.get("isca") == self:
			f.encanto_t = 0.0
			f.isca = null
		if absf(f.global_position.x - global_position.x) < 240.0:
			f.take_hit(3, 1 if f.global_position.x > global_position.x else -1, "katana")
			f.IMP.faiscas(level, f.hurt_rect().get_center(), 1 if f.global_position.x > global_position.x else -1, f.IMP.cor_de(f))
			if f.get("is_boss"):
				f.fraqueza("ilusao")
				f.add_posture(30.0)
			else:
				f.stun_t = maxf(f.stun_t, 1.2)
	var tw := create_tween()
	tw.tween_property(_spr, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)

func _draw() -> void:
	# pétalas girando em volta da miragem
	for i in range(8):
		var ang := _t * 1.6 + i * TAU / 8.0
		var c := Vector2(cos(ang) * 55.0, -80.0 + sin(ang * 1.3) * 60.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4, 0), c + Vector2(0, 5), c + Vector2(-4, 0)]), Color(1, 0.5, 0.7, 0.8))
	draw_circle(Vector2(0, -80), 90.0, Color(1, 0.45, 0.7, 0.05))
