extends "res://src/foe.gd"
# XUI — O Falso Paraíso (Gula). Ciclo: bebe → sopro de vapor (projéteis lentos, a Bocarra
# de Jade engole) → salto com barrigada → ondas de choque nos dois lados (pule!) →
# ofegante (vulnerável, dano dobrado). Fase 2 (≤50%): mais vapor, comida chovendo e
# chama Espíritos do Incenso.

var state := "intro"
var t := 0.0
var phase := 1
var _did := false
var _cycle := 0
var _rain_t := 0.0

func _ready() -> void:
	hp = 44
	hp_max = 44
	w = 130
	h = 190
	push_share = 0.8
	knock_mult = 0.0
	is_boss = true
	display_name = "XUI — O Falso Paraíso"
	setup_sprite("xui", "idle")

func start() -> void:
	state = "idle"
	t = 0.0

func parried() -> void:
	if state in ["slash", "breath", "approach"]:
		state = "tired"
		t = 0.0
		telegraph_t = 0.0
		spr.play_anim("tired" if spr.has_anim("tired") else "idle")

func damage_mult() -> float:
	return 2.0 if state == "tired" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("xui", "laugh", "xui_laugh", 0.0)
		level.toast("A fome de Xui desperta!")
		level.shake(8.0)
		if level.has_method("carmesim_awaken"):
			level.carmesim_awaken()

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	state = "tired"
	t = (2.0 if phase == 1 else 1.5) - dur
	velocity.x = 0.0
	spr.play_anim("idle", true, 0.35)

# (v0.43) brecha de Xui: um prato podre cai perto do Ren; golpeado, voa para a boca aberta do glutão
func _prato() -> void:
	var p := player()
	if p == null or not get_tree().get_nodes_in_group("prato").is_empty():
		return
	var a = load("res://src/alvo.gd").new()
	a.level = level
	a.size = Vector2(74, 74)
	a.vida = 4.2
	a.add_to_group("prato")
	var lado := 1.0 if global_position.x > p.global_position.x else -1.0
	a.position = Vector2(clampf(p.global_position.x + lado * 100.0, level.arena_x0 + 70.0, level.arena_x1 - 70.0), level.GY - 700.0)
	a.desenha = _desenha_prato
	level.add_child(a)
	a.create_tween().tween_property(a, "position:y", level.GY, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	a.quebrou.connect(_arremessa_prato.bind(a))

func _desenha_prato(a: Node2D) -> void:
	var c := Vector2(0, -32)
	a.draw_circle(c, 27.0, Color(0.1, 0.06, 0.03))
	a.draw_circle(c, 24.0, Color(0.45, 0.6, 0.18))
	a.draw_circle(c + Vector2(-8, -7), 8.0, Color(0.72, 0.85, 0.35))
	for i in range(4):
		var g: float = a.t * 2.0 + i * 1.57
		a.draw_circle(c + Vector2(cos(g) * 15.0, sin(g) * 12.0), 3.5, Color(0.3, 0.12, 0.35))
	for i in range(3):
		var y := fmod(a.t * 30.0 + i * 16.0, 48.0)
		a.draw_circle(c + Vector2(sin(a.t * 3.0 + i) * 9.0, -28.0 - y), 5.0, Color(0.55, 0.8, 0.3, 0.45 * (1.0 - y / 48.0)))

func _arremessa_prato(a: Node2D) -> void:
	var b := Node2D.new()
	b.position = a.global_position
	b.z_index = 23
	b.set_script(load("res://src/voador.gd"))
	b.cor = Color(0.5, 0.7, 0.2)
	b.alvo = self
	b.chegou.connect(func():
		if not dead:
			hp = maxi(1, hp - 2)
			Game.sfx_voz("xui", "hurt", "boss_hurt", 0.0)
			ganha_brecha(tr("ENGOLIU PODRE!"), 2.6))
	level.add_child(b)

func ai(dt: float) -> void:
	t += dt
	if phase == 2 and state != "intro":
		_rain_t -= dt
		if _rain_t <= 0.0:
			_rain_t = 2.6
			var x := randf_range(level.arena_x0 + 80.0, level.arena_x1 - 80.0)
			shoot(Vector2(x, level.GY - 900.0), Vector2(0, 120), {"grav": 900.0, "kind": "food", "radius": 16.0, "dmg": 1, "col": [Color(0.8, 0.2, 0.2), Color(0.9, 0.6, 0.1), Color(0.5, 0.75, 0.2)].pick_random()})
	match state:
		"intro":
			spr.play_anim("idle")
		"idle":
			spr.play_anim("idle")
			face_player()
			velocity.x = move_toward(velocity.x, 0.0, 2000.0 * dt)
			if t > (0.9 if phase == 1 else 0.55):
				_cycle += 1
				t = 0.0
				_did = false
				if _cycle % 2 == 1:
					state = "breath"
					_prato()
					spr.play_anim("breath", true, 1.0)
					Game.sfx_voz("xui", "laugh", "xui_laugh", -6.0)
				else:
					state = "slam_wind"
					spr.play_anim("slam", true, 0.8)
					if level.has_method("luke_alert"):
						level.luke_alert()
				if phase == 2 and _cycle % 4 == 0 and get_tree().get_nodes_in_group("foes").size() < 2:
					level.spawn_enemy("espirito", global_position.x + randf_range(-300, 300), level.GY - 300.0)
		"breath":
			telegraph_t = 1.0 if spr.frame < 4 else 0.0
			if spr.frame >= 5 and not _did:
				_did = true
				var p := player()
				var src := global_position + Vector2(facing * 70.0, -150)
				var base: float = (p.global_position + Vector2(0, -70) - src).angle()
				var n := 3 if phase == 1 else 5
				for i in range(n):
					var ang: float = base + (i - (n - 1) / 2.0) * 0.28
					shoot(src, Vector2(cos(ang), sin(ang)) * 250.0, {"kind": "vapor", "radius": 22.0, "dmg": 1, "life": 3.5, "col": Color(0.6, 0.82, 0.3)})
				Game.sfx("whisper", -6.0)
			if not spr.is_playing() or t > 1.6:
				telegraph_t = 0.0
				state = "idle"
				t = 0.0
		"slam_wind":
			telegraph_t = 1.0
			velocity.x = 0.0
			if spr.frame > 1:
				spr.pause()
			if t > 0.5:
				telegraph_t = 0.0
				state = "slam_air"
				t = 0.0
				var p := player()
				var lx := clampf(p.global_position.x, level.arena_x0 + 150.0, level.arena_x1 - 150.0)
				var air := 0.8
				velocity = Vector2((lx - global_position.x) / air, -0.5 * GRAVITY * air)
				Game.sfx_voz("xui", "effort", "boss_effort", -2.0)
		"slam_air":
			spr.pause()
			if is_on_floor() and t > 0.15:
				velocity.x = 0.0
				spr.frame = 3
				spr.play()
				Game.sfx("slam", 2.0)
				level.shake(16.0)
				level.racha(global_position.x, 1.6)
				hit_player(Rect2(global_position + Vector2(-w * 0.5 - 30.0, -h * 0.55), Vector2(w + 60.0, h * 0.55)), 2)
				for d in [-1, 1]:
					shoot(global_position + Vector2(d * 80.0, 0), Vector2(d * 480.0, 0), {"kind": "wave", "ground_wave": true, "radius": 28.0, "dmg": 2, "life": 1.6, "col": Color(0.55, 1.0, 0.65), "absorbable": false})
				load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 3.0, "tint": Color(0.7, 1, 0.75)})
				state = "tired"
				t = 0.0
		"tired":
			if not spr.is_playing() or spr.animation != "slam":
				spr.play_anim("idle", false, 0.35)
			if t > (2.0 if phase == 1 else 1.5):
				state = "idle"
				t = 0.0

func die() -> void:
	if dead:
		return
	boss_death_sequence(Color(0.55, 1.0, 0.45))
