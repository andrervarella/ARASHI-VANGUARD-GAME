extends "res://src/foe.gd"
# MEI SHIAN — A Dama dos Espelhos (Inveja), fase 6 (v0.18). Ciclo legível (docs/10):
# ESPELHO: ergue o espelho e dispara um feixe na altura do peito (agache ou defenda)
# → CLONES: reflexos correm rentes ao chão em direção a Ren, um de cada vez (pule)
# → LÂMINA DA INVEJA: a verdadeira atravessa a arena com um corte e fica EXPOSTA (dano dobrado).
# Fase 2 (≤50%): três clones, feixe duplo, exposição mais curta.

var state := "intro"
var t := 0.0
var phase := 1
var _clones := 0
var _hit_done := false
var _bob := 0.0

func _ready() -> void:
	hp = 46
	hp_max = 46
	w = 80
	h = 210
	push_share = 0.8
	knock_mult = 0.0
	is_boss = true
	display_name = "MEI SHIAN — A Dama dos Espelhos"
	setup_sprite("mei", "idle")
	spr.scale = Vector2(0.76, 0.76)

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	if state == "lamina":
		_exposta(2.0)

func damage_mult() -> float:
	return 2.0 if state == "exposta" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("mei", "laugh", "evil_laugh", -6.0)
		level.toast("Reflexo Absoluto! Os espelhos se multiplicam!")
		level.shake(8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -120), {"col": Color(0.75, 0.5, 1.0), "r": 280.0, "life": 0.7})
	elif randf() < 0.25:
		Game.sfx_voz("mei", "hurt", "boss_hurt", -8.0)

func _exposta(dur: float) -> void:
	state = "exposta"
	t = 2.4 - dur
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("exposta"), true, 0.8)
	load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(0, -150), {"col": Color(0.85, 0.7, 1.0), "r": 130.0, "life": 0.4})

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	_clones = 0
	_exposta(dur)

# (v0.43) brecha de Mei: o espelho de onde saem os reflexos fica ao lado dela; quebre-o
var _esp: Node2D
func _poe_espelho() -> void:
	if is_instance_valid(_esp):
		return
	var p := player()
	var lado := 1.0 if p and p.global_position.x > global_position.x else -1.0
	var a = load("res://src/alvo.gd").new()
	a.level = level
	a.size = Vector2(96, 170)
	a.hp = 3
	a.vida = 6.0
	a.position = Vector2(clampf(global_position.x + lado * 130.0, level.arena_x0 + 80.0, level.arena_x1 - 80.0), level.GY)
	a.desenha = func(n: Node2D):
		var tx: Texture2D = level.prop("espelho")
		if tx:
			var alt := 190.0
			var larg := alt * tx.get_width() / float(tx.get_height())
			n.draw_texture_rect(tx, Rect2(-larg * 0.5, -alt + 4.0, larg, alt), false)
		for i in range(3 - n.hp):
			n.draw_polyline(PackedVector2Array([Vector2(-8 + i * 12, -150), Vector2(12 - i * 20, -112), Vector2(-14 + i * 16, -76), Vector2(6, -46)]), Color(1, 1, 1, 0.9), 3.0)
	a.quebrou.connect(func():
		Game.sfx("break", 0.0)
		level.IMP_FX.faiscas(level, a.global_position + Vector2(0, -90), 1, Color(0.8, 1.0, 0.95), 10)
		if not dead:
			for s in get_tree().get_nodes_in_group("enemy_shot"):
				if s.kind == "clone":
					s.queue_free()
			Game.sfx_voz("mei", "hurt", "boss_hurt", 0.0)
			ganha_brecha(tr("ESPELHO PARTIDO!")))
	_esp = a
	level.add_child(a)

func ai(dt: float) -> void:
	t += dt
	_bob += dt
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
		"idle":
			spr.play_anim(_anim("idle"))
			face_player()
			var d := dist_x()
			velocity.x = move_toward(velocity.x, (-facing * 110.0 if d < 300.0 else 0.0), 900.0 * dt)
			if (global_position.x < level.arena_x0 + 170.0 and velocity.x < 0.0) or (global_position.x > level.arena_x1 - 170.0 and velocity.x > 0.0):
				velocity.x = 0.0
			if t > (0.9 if phase == 1 else 0.6):
				t = 0.0
				state = "espelho_wind"
				telegraph_t = 0.6
				velocity.x = 0.0
				spr.play_anim(_anim("espelho"), true, 0.8)
				Game.sfx("whisper", -4.0)
		"espelho_wind":
			velocity.x = 0.0
			face_player()
			if t >= 0.6:
				telegraph_t = 0.0
				_feixe(-150.0)
				if phase == 2:
					get_tree().create_timer(0.45).timeout.connect(func():
						if not dead:
							_feixe(-60.0))
				state = "pausa"
				t = 0.0
		"pausa":
			if t > 0.8:
				_clones = 2 if phase == 1 else 3
				_poe_espelho()
				state = "clones"
				t = 0.6
		"clones":
			velocity.x = 0.0
			if t > 0.75:
				t = 0.0
				if _clones > 0:
					_clones -= 1
					_clone()
				else:
					state = "lamina_wind"
					telegraph_t = 0.55
					face_player()
					spr.play_anim(_anim("lamina"), true, 0.0)
					spr.pause()
					if level.has_method("luke_alert"):
						level.luke_alert()
		"lamina_wind":
			velocity.x = 0.0
			if t >= 0.55:
				state = "lamina"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 1100.0
				spr.play_anim(_anim("lamina"), true, 1.3)
				Game.sfx("slash3", -2.0)
				load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 70.0, -130.0), {"dir": facing, "col": Color(0.75, 0.45, 1.0), "r": 190.0, "life": 0.3})
		"lamina":
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * dt)
			if global_position.x < level.arena_x0 + 120.0 or global_position.x > level.arena_x1 - 120.0:
				velocity.x = 0.0
			if not _hit_done and t < 0.4:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -180, -190), Vector2(180, 170))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.6:
				_exposta(2.2 if phase == 1 else 1.6)
		"exposta":
			velocity.x = 0.0
			if t > 2.4:
				state = "idle"
				t = 0.0

# feixe do espelho: corre na altura do peito (agachar ou defender)
func _feixe(hy: float) -> void:
	var src := global_position + Vector2(facing * 60.0, hy)
	shoot(src, Vector2(facing * 760.0, 0), {"kind": "feixe", "radius": 20.0, "dmg": 1, "life": 2.0, "col": Color(0.8, 0.55, 1.0), "absorbable": true})
	Game.sfx("clash", -6.0)

# reflexo que corre rente ao chão do lado oposto de Ren
func _clone() -> void:
	var p := player()
	if p == null:
		return
	var de_onde := -1.0 if p.global_position.x > (level.arena_x0 + level.arena_x1) * 0.5 else 1.0
	var sx: float = p.global_position.x + de_onde * 520.0
	sx = clampf(sx, level.arena_x0 + 60.0, level.arena_x1 - 60.0)
	var dir := signf(p.global_position.x - sx)
	shoot(Vector2(sx, level.GY - 4.0), Vector2(dir * 620.0, 0), {"kind": "clone", "ground_wave": true, "radius": 36.0, "dmg": 1, "life": 2.2, "col": Color(0.75, 0.5, 1.0), "absorbable": false})
	Game.sfx("whisper", -8.0)

func die() -> void:
	if dead:
		return
	boss_death_sequence(Color(0.75, 0.5, 1.0))

# Corrente do Ferreiro: enganchada enquanto prepara o espelho ou a lâmina, a duelista perde o passo
func _brecha_corrente() -> bool:
	if state in ["espelho_wind", "lamina_wind", "clones"]:
		_exposta(1.5)
		Game.sfx_voz("mei", "hurt", "boss_hurt", -4.0)
		return true
	return false
