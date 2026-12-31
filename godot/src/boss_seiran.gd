extends "res://src/foe.gd"
# SEIRAN — O Monarca da Soberba, fase 8 (v0.19). Pergunta do chefe (docs/10): "Você consegue chegar nele?"
# ALTO: flutua acima de Ren e dispara lâminas da lua (pule, defenda ou role)
# → MIRA: a sombra dele marca o chão onde Ren está (saia de baixo)
# → ESTOCADA: despenca com a katana e crava no chão → EXPOSTO (dano dobrado) → SOBE de volta.
# Fase 2 (≤50%): estocada dupla, lâminas em leque e onda de choque no pouso.

var state := "intro"
var t := 0.0
var phase := 1
var _alvo_x := 0.0
var _mergulhos := 0
var _hit_done := false
var _bob := 0.0
var _aviso := 0.0
const ALTURA := 165.0

func _ready() -> void:
	hp = 54
	hp_max = 54
	w = 70
	h = 170
	push_share = 0.8
	knock_mult = 0.0
	is_boss = true
	uses_gravity = false
	no_push = true
	display_name = "SEIRAN — O Monarca da Soberba"
	setup_sprite("seiran", "flutua")
	collision_mask = 0
	spr.scale = Vector2(0.84, 0.84)

func start() -> void:
	state = "alto"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func _gy() -> float:
	return level.GY

func parried() -> void:
	if state == "mergulho":
		_exposto(2.4)

func damage_mult() -> float:
	return 2.0 if state == "exposto" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("seiran", "laugh", "evil_laugh", -6.0)
		level.toast("Coroa da Lua! Seiran ataca com fúria dobrada!")
		level.shake(8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -120), {"col": Color(0.7, 0.45, 1.0), "r": 300.0, "life": 0.7})
	elif randf() < 0.25:
		Game.sfx_voz("seiran", "hurt", "boss_hurt", -8.0)

func _exposto(dur: float) -> void:
	state = "exposto"
	t = 2.6 - dur
	telegraph_t = 0.0
	velocity = Vector2.ZERO
	spr.play_anim(_anim("exposto"), true, 0.8)
	load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(0, -60), {"col": Color(0.85, 0.7, 1.0), "r": 130.0, "life": 0.4})

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	_aviso = 0.0
	_mergulhos = 0
	if global_position.y < _gy() - 4.0:
		create_tween().tween_property(self, "global_position:y", _gy(), 0.22)
	_exposto(dur)

# (v0.43) brecha de Seiran: alcance-o no céu. Três golpes no ar racham a coroa e ele cai.
var _no_ar := 0
func take_hit(dmg: int, dir: int, k: String) -> void:
	super(dmg, dir, k)
	if dead or finalizando or state in ["exposto", "mergulho", "intro"] or global_position.y > _gy() - 40.0:
		return
	_no_ar += 1
	if _no_ar >= 3 and ganha_brecha(tr("COROA RACHADA!")):
		_no_ar = 0
	elif _no_ar < 3:
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -h - 40), {"txt": "%d/3" % _no_ar, "col": Color(0.85, 0.7, 1.0), "life": 0.7})

func ai(dt: float) -> void:
	t += dt
	_bob += dt
	_aviso = maxf(0.0, _aviso - dt)
	queue_redraw()
	var p := player()
	match state:
		"intro":
			spr.play_anim(_anim("flutua"))
			global_position.y = _gy() - ALTURA + sin(_bob * 2.0) * 10.0
		"alto":
			spr.play_anim(_anim("flutua"))
			face_player()
			# paira acima e um pouco à frente de Ren, sem nunca descer
			var px: float = p.global_position.x if p else global_position.x
			var lado := -1.0 if global_position.x < px else 1.0
			var tx := clampf(px + lado * 240.0, level.arena_x0 + 120.0, level.arena_x1 - 120.0)
			velocity.x = move_toward(velocity.x, clampf((tx - global_position.x) * 2.0, -260.0, 260.0), 900.0 * dt)
			velocity.y = 0.0
			global_position.y = lerpf(global_position.y, _gy() - ALTURA + sin(_bob * 2.0) * 10.0, minf(1.0, dt * 4.0))
			if t > (1.1 if phase == 1 else 0.75):
				t = 0.0
				state = "tiro_wind"
				telegraph_t = 0.5
				velocity.x = 0.0
				spr.play_anim(_anim("tiro"), true, 0.0)
				spr.pause()
				Game.sfx("whisper", -6.0)
		"tiro_wind":
			velocity.x = 0.0
			face_player()
			if t >= 0.5:
				telegraph_t = 0.0
				spr.play_anim(_anim("tiro"), true, 1.2)
				_laminas()
				state = "pos_tiro"
				t = 0.0
		"pos_tiro":
			if t > 0.9:
				state = "mira"
				t = 0.0
				_mergulhos = 1 if phase == 1 else 2
				_marca()
		"mira":
			# sobe um pouco e segue a marca no chão
			velocity.x = 0.0
			global_position.x = lerpf(global_position.x, _alvo_x, minf(1.0, dt * 6.0))
			global_position.y = lerpf(global_position.y, _gy() - ALTURA - 35.0, minf(1.0, dt * 4.0))
			if t >= 0.85:
				state = "mergulho"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				global_position.x = _alvo_x
				velocity = Vector2(0, 1700.0)
				spr.play_anim(_anim("estocada"), true, 1.4)
				Game.sfx("slash3", -2.0)
				load("res://src/fx.gd").spawn(level, "streak", global_position + Vector2(0, -100), {"r": PI / 2.0, "col": Color(0.75, 0.5, 1.0), "life": 0.3})
		"mergulho":
			velocity.x = 0.0
			if not _hit_done and p:
				var r := Rect2(global_position + Vector2(-w * 0.6, -h * 0.6), Vector2(w * 1.2, h * 0.7))
				if r.intersects(p.hurt_rect()):
					_hit_done = true
					p.take_damage(2, global_position.x, self, true)
			if global_position.y >= _gy() - 2.0:
				global_position.y = _gy()
				velocity = Vector2.ZERO
				_pouso()
		"entre":
			# estocada dupla: volta a subir um pouco e mira de novo
			velocity = Vector2.ZERO
			global_position.y = lerpf(global_position.y, _gy() - 200.0, minf(1.0, dt * 6.0))
			if t > 0.45:
				state = "mira"
				t = 0.25
				_marca()
		"exposto":
			velocity = Vector2.ZERO
			if t > 2.6:
				state = "sobe"
				t = 0.0
				spr.play_anim(_anim("flutua"))
				Game.sfx("whisper", -8.0)
		"sobe":
			velocity.x = 0.0
			global_position.y = lerpf(global_position.y, _gy() - ALTURA, minf(1.0, dt * 2.5))
			if t > 1.0:
				state = "alto"
				t = 0.0

func _marca() -> void:
	var p := player()
	_alvo_x = clampf(p.global_position.x if p else global_position.x, level.arena_x0 + 80.0, level.arena_x1 - 80.0)
	_aviso = 0.85
	telegraph_t = 0.85
	Game.sfx("sino", -10.0, 0.0)
	if level.has_method("luke_alert"):
		level.luke_alert()

func _pouso() -> void:
	level.racha(global_position.x, 1.2)
	level.shake(14.0)
	level.hitstop(0.08)
	Game.sfx("impact", 0.0)
	load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 2.8, "tint": Color(0.8, 0.6, 1.0)})
	load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -20), {"col": Color(0.72, 0.45, 1.0), "r": 220.0, "life": 0.45})
	if phase == 2:
		# onda de choque rente ao chão para os dois lados (pule)
		for d in [-1, 1]:
			shoot(global_position + Vector2(d * 60.0, -4.0), Vector2(d * 560.0, 0), {"kind": "lamina_lua", "ground_wave": true, "radius": 26.0, "dmg": 1, "life": 1.3, "col": Color(0.72, 0.45, 1.0), "absorbable": false})
	_mergulhos -= 1
	if _mergulhos > 0:
		state = "entre"
		t = 0.0
	else:
		_exposto(2.2 if phase == 1 else 1.6)

# lâminas da lua: três mirando Ren (fase 2: cinco em leque)
func _laminas() -> void:
	var p := player()
	if p == null:
		return
	var src := global_position + Vector2(facing * 40.0, -120.0)
	var alvo: Vector2 = p.global_position + Vector2(0, -70.0)
	var base := (alvo - src).angle()
	var n := 3 if phase == 1 else 5
	var abre := 0.16 if phase == 1 else 0.2
	for i in range(n):
		var a := base + (i - (n - 1) * 0.5) * abre
		shoot(src, Vector2(cos(a), sin(a)) * 560.0, {"kind": "lamina_lua", "radius": 22.0, "dmg": 1, "life": 2.4, "col": Color(0.75, 0.5, 1.0), "absorbable": true})
	Game.sfx("slash2", -4.0)

func _draw() -> void:
	# sombra no chão (mostra onde ele está quando paira) e a marca da estocada
	var gy_l := _gy() - global_position.y
	var alt := clampf(-gy_l / 400.0, 0.0, 1.0)
	if gy_l > 4.0 and not dead:
		var pts := PackedVector2Array()
		for i in range(18):
			var a := TAU * i / 18.0
			pts.append(Vector2(cos(a) * (60.0 - 20.0 * alt), gy_l + sin(a) * 7.0))
		draw_colored_polygon(pts, Color(0, 0, 0, 0.35 - 0.15 * alt))
	if _aviso > 0.0 and not dead:
		var k := 1.0 - _aviso / 0.85
		var cx := _alvo_x - global_position.x
		var pts2 := PackedVector2Array()
		for i in range(22):
			var a2 := TAU * i / 22.0
			pts2.append(Vector2(cx + cos(a2) * (40.0 + 40.0 * k), gy_l - 3.0 + sin(a2) * 9.0))
		draw_colored_polygon(pts2, Color(0.75, 0.4, 1.0, 0.25 + 0.45 * k))
		draw_line(Vector2(cx, gy_l), Vector2(cx, gy_l - 600.0), Color(0.75, 0.45, 1.0, 0.15 * k), 8.0)

func die() -> void:
	if dead:
		return
	# cai do céu antes de se desfazer
	global_position.y = _gy()
	boss_death_sequence(Color(0.7, 0.45, 1.0))

# postura quebrada no ar: o monarca despenca e fica ao alcance
func _break_posture() -> void:
	super()
	if global_position.y < _gy() - 4.0:
		create_tween().tween_property(self, "global_position:y", _gy(), 0.3)
	_aviso = 0.0
	state = "exposto"
	t = 0.0
	spr.play_anim(_anim("exposto"), true, 0.8)

# Corrente do Ferreiro: no alto, o monarca é arrancado do céu e cai exposto
func _brecha_corrente() -> bool:
	if state in ["alto", "mira", "tiro_wind", "pos_tiro", "sobe", "entre"] and global_position.y < _gy() - 40.0:
		create_tween().tween_property(self, "global_position:y", _gy(), 0.22)
		_exposto(1.8)
		Game.sfx_voz("seiran", "hurt", "boss_hurt", -4.0)
		return true
	return false
