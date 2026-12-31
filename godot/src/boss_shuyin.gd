extends "res://src/foe.gd"
# SHUYIN — A Dama do Desejo Vermelho (Luxúria), fase 7 (v0.19). Pergunta do chefe (docs/10):
# "Você mantém a cabeça fria?"
# LEQUE: onda de pétalas na altura do peito (agache, defenda ou pule)
# → DANÇA: desliza para o outro lado de Ren
# → ENCANTO: ergue a flor de lótus (sinalizado) e solta a fumaça rosa: esquerda e direita trocam por 3 s
#   (rolar na hora certa escapa; o PULO nunca é trocado)
# → AVANÇO: corta com o leque atravessando a arena e fica EXPOSTA (dano dobrado).
# Fase 2 (≤50%): duas ondas, encanto mais curto e mais frequente.

var state := "intro"
var t := 0.0
var phase := 1
var _hit_done := false
var _bob := 0.0
var _ciclo := 0
var _lotus := 0.0

func _ready() -> void:
	hp = 50
	hp_max = 50
	w = 66
	h = 158
	push_share = 0.8
	knock_mult = 0.0
	is_boss = true
	display_name = "SHUYIN — A Dama do Desejo Vermelho"
	setup_sprite("shuyin", "idle")
	spr.scale = Vector2(0.81, 0.81)

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	if state == "avanco":
		_exposta(2.4)

func damage_mult() -> float:
	return 2.0 if state == "exposta" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("shuyin", "laugh", "evil_laugh", -6.0)
		level.toast("Encanto Rubro! O encanto de Shuyin fica mais forte!")
		level.shake(8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -120), {"col": Color(1, 0.45, 0.7), "r": 280.0, "life": 0.7})
	elif randf() < 0.25:
		Game.sfx_voz("shuyin", "hurt", "boss_hurt", -8.0)

func _exposta(dur: float) -> void:
	state = "exposta"
	t = 2.4 - dur
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("exposta"), true, 0.8)
	load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(0, -140), {"col": Color(1, 0.7, 0.85), "r": 130.0, "life": 0.4})

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	_exposta(dur)

func ai(dt: float) -> void:
	t += dt
	_bob += dt
	_lotus = maxf(0.0, _lotus - dt * 0.5) if state != "encanto_wind" else minf(1.0, _lotus + dt * 1.4)
	queue_redraw()
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
		"idle":
			spr.play_anim(_anim("idle"))
			face_player()
			var d := dist_x()
			velocity.x = move_toward(velocity.x, (-facing * 120.0 if d < 320.0 else (facing * 80.0 if d > 560.0 else 0.0)), 900.0 * dt)
			if (global_position.x < level.arena_x0 + 160.0 and velocity.x < 0.0) or (global_position.x > level.arena_x1 - 160.0 and velocity.x > 0.0):
				velocity.x = 0.0
			if t > (1.0 if phase == 1 else 0.65):
				t = 0.0
				_ciclo += 1
				# fase 2: o encanto vem em todo ciclo; na fase 1, um ciclo sim e outro não começa pela dança
				if phase == 1 and _ciclo % 2 == 0:
					_dancar()
				else:
					state = "leque_wind"
					telegraph_t = 0.5
					velocity.x = 0.0
					spr.play_anim(_anim("leque"), true, 0.0)
					spr.pause()
					Game.sfx("whisper", -6.0)
		"leque_wind":
			velocity.x = 0.0
			face_player()
			if t >= 0.5:
				telegraph_t = 0.0
				spr.play_anim(_anim("leque"), true, 1.2)
				_onda(-110.0, false)
				if phase == 2:
					get_tree().create_timer(0.45).timeout.connect(func():
						if not dead:
							_onda(-4.0, true))
				state = "pos_leque"
				t = 0.0
		"pos_leque":
			velocity.x = 0.0
			if t > 0.8:
				_dancar()
		"danca":
			spr.play_anim(_anim("danca"))
			if t > 0.55 or (velocity.x < 0.0 and global_position.x < level.arena_x0 + 130.0) or (velocity.x > 0.0 and global_position.x > level.arena_x1 - 130.0):
				velocity.x = 0.0
				state = "encanto_wind"
				t = 0.0
				face_player()
				telegraph_t = 0.9 if phase == 1 else 0.7
				spr.play_anim(_anim("encanto"), true, 0.7)
				Game.sfx("sino", -8.0, 0.0)
				if level.has_method("luke_alert"):
					level.luke_alert()
			elif Engine.get_physics_frames() % 5 == 0:
				load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(0, -80), {"col": Color(1, 0.55, 0.75), "r": 50.0, "life": 0.3})
		"encanto_wind":
			velocity.x = 0.0
			if t >= (0.9 if phase == 1 else 0.7):
				telegraph_t = 0.0
				state = "pos_encanto"
				t = 0.0
				_encanto()
		"pos_encanto":
			if t > 0.5:
				state = "avanco_wind"
				t = 0.0
				face_player()
				telegraph_t = 0.45
				spr.play_anim(_anim("avanco"), true, 0.0)
				spr.pause()
		"avanco_wind":
			velocity.x = 0.0
			if t >= 0.45:
				state = "avanco"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 1050.0
				spr.play_anim(_anim("avanco"), true, 1.3)
				Game.sfx("slash3", -2.0)
				load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 70.0, -120.0), {"dir": facing, "col": Color(1, 0.45, 0.7), "r": 180.0, "life": 0.3})
		"avanco":
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * dt)
			if global_position.x < level.arena_x0 + 120.0 or global_position.x > level.arena_x1 - 120.0:
				velocity.x = 0.0
			if not _hit_done and t < 0.4:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -180, -180), Vector2(180, 160))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.6:
				_exposta(2.0 if phase == 1 else 1.5)
		"exposta":
			velocity.x = 0.0
			if t > 2.4:
				state = "idle"
				t = 0.0

# desliza dançando para o outro lado de Ren
func _dancar() -> void:
	var p := player()
	state = "danca"
	t = 0.0
	var alvo: float = (p.global_position.x if p else global_position.x)
	var dir := 1.0 if alvo > global_position.x else -1.0
	facing = int(dir)
	spr.set_facing(facing)
	velocity.x = dir * 900.0
	Game.sfx("whisper", -10.0)

# onda de pétalas do leque (alta: agache/defenda; baixa, rente ao chão: pule)
func _onda(hy: float, baixa: bool) -> void:
	var src := global_position + Vector2(facing * 60.0, hy)
	shoot(src, Vector2(facing * 640.0, 0), {"kind": "petala", "ground_wave": baixa, "radius": 24.0, "dmg": 1, "life": 2.0, "col": Color(1, 0.45, 0.7), "absorbable": true})
	Game.sfx("slash2", -6.0)

# a fumaça rosa: quem não rolar na hora fica encantado
func _encanto() -> void:
	Game.sfx("absorb", -4.0)
	Game.sfx("whisper", -2.0)
	level.shake(5.0)
	var FX = load("res://src/fx.gd")
	for k in range(3):
		get_tree().create_timer(k * 0.1).timeout.connect(func():
			FX.spawn(level, "ring", global_position + Vector2(0, -110), {"col": Color(1, 0.45, 0.7), "r": 260.0 + k * 200.0, "life": 0.5}))
	var p := player()
	# (v0.43) brecha de Shuyin: rolar através da fumaça no instante exato. Ela não aceita ser ignorada.
	if p and p.state == "roll" and absf(p.global_position.x - global_position.x) < 700.0:
		ganha_brecha(tr("ENCANTO RECUSADO!"))
		return
	if p and absf(p.global_position.x - global_position.x) < 700.0 and p.invuln <= 0.0 and p.state != "roll":
		p.apply_charm(3.0 if phase == 1 else 2.0)

func _draw() -> void:
	if _lotus <= 0.0 or dead:
		return
	# flor de lótus rosada se abrindo acima da mão (aviso do encanto)
	var c := Vector2(facing * 50.0, -230.0)
	var a := _lotus
	draw_circle(c, 70.0 * a, Color(1, 0.45, 0.7, 0.10 * a))
	for i in range(8):
		var ang := i * TAU / 8.0 + _bob * 0.8
		var tip := c + Vector2(cos(ang), sin(ang) * 0.6) * 30.0 * a
		draw_colored_polygon(PackedVector2Array([c, tip + Vector2(sin(ang), -cos(ang)) * 7.0 * a, tip, tip - Vector2(sin(ang), -cos(ang)) * 7.0 * a]), Color(1, 0.55, 0.75, 0.85 * a))
	draw_circle(c, 7.0 * a, Color(1, 0.85, 0.5, a))

func die() -> void:
	if dead:
		return
	boss_death_sequence(Color(1, 0.45, 0.7))

# Corrente do Ferreiro: presa no meio da dança ou do encanto, a dança se quebra
func _brecha_corrente() -> bool:
	if state in ["danca", "encanto_wind", "leque_wind"]:
		_exposta(1.5)
		Game.sfx_voz("shuyin", "hurt", "boss_hurt", -4.0)
		return true
	return false
