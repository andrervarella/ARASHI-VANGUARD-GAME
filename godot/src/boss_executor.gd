extends "res://src/foe.gd"
# O EXECUTOR DAS SETE CASAS (fase 5, v0.18). Não é demônio: é o carrasco das famílias.
# Ciclo legível: avança → VARREDURA rente ao chão (pule) → ESTOCADA que atravessa (role ou apare)
# → planta a naginata para respirar (dano dobrado). Fase 2 (≤50%): flechas de fogo das muralhas
# e reforço de soldados.

var state := "intro"
var t := 0.0
var phase := 1
var _golpes := 0
var _hit_done := false
var _arrow_t := 0.0

func _ready() -> void:
	hp = 42
	hp_max = 42
	w = 90
	h = 200
	push_share = 0.75
	knock_mult = 0.0
	is_boss = true
	display_name = "O EXECUTOR DAS SETE CASAS"
	setup_sprite("executor", "idle")
	spr.scale = Vector2(0.86, 0.86)

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	if state in ["estocada", "varredura"]:
		_respira(1.6)

func damage_mult() -> float:
	return 2.0 if state == "respira" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("executor", "effort", "boss_effort", 0.0)
		level.toast("Arqueiros nas muralhas! Flechas de fogo!")
		level.shake(8.0)
		for d in [-1, 1]:
			var sx: float = clampf(global_position.x + d * 420.0, level.arena_x0 + 100.0, level.arena_x1 - 100.0)
			level.spawn_enemy("guarda", sx, level.GY - 4.0)
	elif randf() < 0.25:
		Game.sfx_voz("executor", "hurt", "boss_hurt", -8.0)

func _respira(dur := 1.8) -> void:
	state = "respira"
	t = 2.0 - dur
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("recupera"), true, 0.8)

func ai(dt: float) -> void:
	t += dt
	if phase == 2 and state != "intro":
		_arrow_t -= dt
		if _arrow_t <= 0.0:
			_arrow_t = 1.9
			var p := player()
			var x: float = (p.global_position.x if p else global_position.x) + randf_range(-160.0, 160.0)
			shoot(Vector2(x, level.GY - 900.0), Vector2(0, 380), {"grav": 600.0, "kind": "ember", "radius": 14.0, "dmg": 1})
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
			velocity.x = 0.0
		"idle":
			face_player()
			var d := dist_x()
			velocity.x = facing * 150.0 if d > 260.0 else 0.0
			spr.play_anim(_anim("walk") if absf(velocity.x) > 1.0 else _anim("idle"))
			if t > (0.8 if phase == 1 else 0.5) and d < 520.0:
				_golpes = 2 if phase == 1 else 3
				_proximo()
		"varredura_wind":
			velocity.x = 0.0
			if spr.frame >= 2:
				spr.pause()
			if t >= 0.6:
				state = "varredura"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				spr.play()
				Game.sfx("slash3", -2.0)
				load("res://src/fx.gd").spawn(level, "slash", global_position + Vector2(facing * 110.0, -40.0), {"dir": facing, "col": Color(1.0, 0.3, 0.2), "r": 230.0, "life": 0.25, "low": true})
		"varredura":
			# rente ao chão: pular escapa
			if not _hit_done and t < 0.25:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -300, -70), Vector2(300, 68))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.55:
				_fim_golpe()
		"estocada_wind":
			velocity.x = 0.0
			if t >= 0.5:
				state = "estocada"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 900.0
				spr.play_anim(_anim("estocada"), true, 1.2)
				Game.sfx("slash2", -2.0)
				Game.sfx_voz("executor", "effort", "boss_effort", -6.0)
				load("res://src/fx.gd").spawn(self, "thrust", Vector2(facing * 60.0, -120.0), {"dir": facing, "col": Color(1.0, 0.3, 0.2), "r": 300.0, "life": 0.3})
		"estocada":
			velocity.x = move_toward(velocity.x, 0.0, 2200.0 * dt)
			if global_position.x < level.arena_x0 + 120.0 or global_position.x > level.arena_x1 - 120.0:
				velocity.x = 0.0
			if not _hit_done and t < 0.35:
				var r2 := Rect2(global_position + Vector2(0 if facing > 0 else -230, -150), Vector2(230, 70))
				var pl2 := player()
				if pl2 and r2.intersects(pl2.hurt_rect()):
					_hit_done = true
					pl2.take_damage(2, global_position.x, self, true)
			if t > 0.6:
				_fim_golpe()
		"respira":
			velocity.x = 0.0
			if t > 2.0:
				state = "idle"
				t = 0.0

func _proximo() -> void:
	face_player()
	t = 0.0
	if dist_x() < 230.0 or randf() < 0.5:
		state = "varredura_wind"
		telegraph_t = 0.6
		spr.play_anim(_anim("varredura"), true, 0.9)
	else:
		state = "estocada_wind"
		telegraph_t = 0.5
		spr.play_anim(_anim("estocada"), true, 0.0)
		spr.pause()
		if level.has_method("luke_alert"):
			level.luke_alert()

func _fim_golpe() -> void:
	_golpes -= 1
	if _golpes > 0:
		_proximo()
	else:
		_respira(1.8 if phase == 1 else 1.4)

# ele não se desfaz como um demônio: cai de joelhos (a cena de Tetsu vem depois)
func die() -> void:
	if dead:
		return
	dead = true
	remove_from_group("foes")
	telegraph_t = 0.0
	velocity = Vector2.ZERO
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		s.queue_free()
	Game.sfx_voz("executor", "death", "boss_death", -4.0)
	level.shake(10.0)
	spr.play_anim(_anim("recupera"), true, 0.6)
	await get_tree().create_timer(1.2).timeout
	defeated.emit()
