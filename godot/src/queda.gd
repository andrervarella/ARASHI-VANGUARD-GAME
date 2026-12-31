extends Node2D
# (v0.42) Queda com física simples: o inimigo comum vencido voa, quica, rola um pouco e fica no chão até sumir.
# Só desenho: não colide com ninguém, não dá dano e não segura a luta (o "defeated" sai na hora, como antes).

const MAX := 6
const GRAV := 2100.0
var level: Node
var v := Vector2.ZERO
var giro := 0.0
var alvo := 0.0          # ângulo em que ele descansa (deitado)
var meia_w := 25.0
var meia_h := 65.0
var _quiques := 0
var _parado := 0.0
var _t := 0.0
var _deitou := false
var _s: Sprite2D

static func criar(f: Node, dir: int, forte: bool) -> Node2D:
	var tree: SceneTree = f.get_tree()
	var ja := tree.get_nodes_in_group("queda")
	if ja.size() >= MAX:
		ja[0].remove_from_group("queda")
		ja[0].queue_free()
	var q = load("res://src/queda.gd").new()
	q.level = f.level
	q.meia_w = f.w * 0.5
	q.meia_h = f.h * 0.5
	q.position = f.global_position + Vector2(0, -q.meia_h)
	var k := 1.35 if forte else 1.0
	q.v = Vector2(dir * randf_range(170.0, 290.0), -randf_range(300.0, 430.0)) * k
	q.giro = dir * randf_range(3.6, 5.4)
	# quase sempre deita de costas; no golpe forte pode dar meia volta a mais
	q.alvo = dir * (PI * 0.5 + (PI if randf() < (0.45 if forte else 0.12) else 0.0) + randf_range(-0.07, 0.07))
	var spr = f.spr
	if spr.has_anim("hurt"):
		spr.play_anim("hurt", true)
	var s := Sprite2D.new()
	s.texture = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	s.centered = false
	s.offset = spr.offset
	s.flip_h = spr.flip_h
	s.scale = f.escala_base()
	s.position = Vector2(0, q.meia_h)
	s.material = f.mat.duplicate()
	s.material.set_shader_parameter("flash", 0.0)
	s.self_modulate = spr.modulate
	s.self_modulate.a = 1.0   # a Guarda da Miragem pode ser vencida enquanto está sumida: o corpo aparece
	q._s = s
	q.add_child(s)
	q.add_to_group("queda")
	f.level.add_child(q)
	return q

func _raio(de: Vector2, ate: Vector2, mascara: int) -> Dictionary:
	return get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(de, ate, mascara))

func _alcance() -> float:
	return absf(cos(rotation)) * meia_h + absf(sin(rotation)) * meia_w

func _physics_process(dt: float) -> void:
	_t += dt
	if _parado > 0.0 or _t > 2.4:
		_parado += dt
		modulate.a = clampf(1.0 - (_parado - 0.45) / 0.35, 0.0, 1.0)
		if _parado > 0.8 or _t > 4.0:
			queue_free()
		return
	v.y += GRAV * dt
	var passo := v * dt
	# parede da fase ou bloco: bate e volta
	var lado := absf(cos(rotation)) * meia_w + absf(sin(rotation)) * meia_h
	if absf(passo.x) > 0.0 and not _raio(global_position, global_position + Vector2(passo.x + signf(passo.x) * lado, 0), 1).is_empty():
		v.x *= -0.4
		passo.x = 0.0
	position += passo
	rotation += giro * dt
	if absf(rotation) >= absf(alvo):
		rotation = alvo
		giro = 0.0
		_deitou = true
	if v.y <= 0.0:
		return
	var ch := _raio(global_position + Vector2(0, -8), global_position + Vector2(0, _alcance() + 2.0), 1 | 4)
	if ch.is_empty():
		return
	position.y = ch["position"].y - _alcance()
	if v.y > 190.0 and _quiques < 2:
		_quiques += 1
		v = Vector2(v.x * 0.62, -v.y * randf_range(0.26, 0.36))
		load("res://src/fx.gd").spawn(level, "dust", ch["position"], {"r": 46.0 if _quiques == 1 else 30.0, "life": 0.35})
		if _quiques == 1:
			Game.sfx("land", -10.0, 0.1)
	else:
		# enquanto rola, o corpo anda junto com o giro; deitado, escorrega um pouco e para
		if not _deitou:
			giro = signf(alvo) * maxf(absf(giro), 7.0)
			v = Vector2(signf(alvo) * maxf(absf(v.x), 130.0), 0.0)
		else:
			v = Vector2(move_toward(v.x, 0.0, 900.0 * dt), 0.0)
		if absf(v.x) < 12.0 and _deitou:
			_parado = 0.001
