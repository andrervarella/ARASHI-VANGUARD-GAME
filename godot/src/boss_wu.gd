extends "res://src/foe.gd"
# WU — O Monge Sem Amanhã (Preguiça). Ciclo fixo e legível (docs/10):
# Sino do Vazio (a névoa da apatia brota sob Ren + onda sonora lenta) → três golpes de
# cajado bem espaçados, cada um com aviso → meditação longa (indefeso, dano dobrado).
# Fase 2 (≤50%): dois campos de névoa, golpes um pouco mais rápidos, meditação mais curta.
# A Marcha Imóvel: entre os ataques, ele anda devagar e sem parar na direção de Ren.

var state := "intro"
var t := 0.0
var phase := 1
var _cycle := 0
var _blows := 0
var _hit_done := false
var _bob := 0.0

func _ready() -> void:
	hp = 46
	hp_max = 46
	w = 104
	h = 200
	push_share = 0.85
	knock_mult = 0.0
	is_boss = true
	display_name = "WU — O Monge Sem Amanhã"
	setup_sprite("wu", "idle")
	spr.scale = Vector2(0.9, 0.9)

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	# aparar o cajado quebra o ritmo: ele cai direto na meditação
	if state in ["golpe_wind", "golpe"]:
		_medita()

func damage_mult() -> float:
	return 2.0 if state == "medita" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx("sino", 0.0, 0.0)
		level.toast("Wu abre os olhos... e a névoa engole o mosteiro!")
		level.shake(8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -120), {"col": Color(0.65, 0.5, 1.0), "r": 260.0, "life": 0.7})
	elif randf() < 0.25:
		Game.sfx_voz("wu", "hurt", "boss_hurt", -8.0)

func _medita() -> void:
	state = "medita"
	t = 0.0
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("medita"), true, 0.8)

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	_medita()
	t = (2.6 if phase == 1 else 1.9) - dur

# (v0.43) brecha de Wu: na meditação, golpe comum mal o incomoda; golpe forte o acorda tonto
func take_hit(dmg: int, dir: int, k: String) -> void:
	if state == "medita" and brecha_t <= 0.0 and (k in ["carga", "anti"] or dmg >= 3) and k != "teste":
		ganha_brecha(tr("ACORDADO À FORÇA!"))
	super(dmg, dir, k)

func ai(dt: float) -> void:
	t += dt
	_bob += dt
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
			velocity.x = 0.0
		"idle":
			# Marcha Imóvel: devagar, mas nunca para
			face_player()
			velocity.x = facing * (45.0 if phase == 1 else 65.0) if dist_x() > 170.0 else 0.0
			spr.play_anim(_anim("walk") if absf(velocity.x) > 1.0 else _anim("idle"))
			if t > (1.1 if phase == 1 else 0.75):
				_cycle += 1
				t = 0.0
				state = "sino_wind"
				telegraph_t = 0.75
				velocity.x = 0.0
				spr.play_anim(_anim("sino"), true, 0.7)
				if level.has_method("luke_alert"):
					level.luke_alert()
		"sino_wind":
			velocity.x = 0.0
			if t >= 0.75:
				telegraph_t = 0.0
				_sino()
				state = "pausa"
				t = 0.0
		"pausa":
			velocity.x = 0.0
			if t > 0.7:
				_blows = 3
				_next_blow()
		"golpe_wind":
			velocity.x = 0.0
			face_player()
			if spr.animation == _anim("golpe") and spr.frame >= 4:
				spr.pause()
			if t >= (0.6 if phase == 1 else 0.45):
				state = "golpe"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 340.0
				spr.play()
				load("res://src/fx.gd").spawn(level, "slash", global_position + Vector2(facing * 130.0, -120.0), {"dir": facing, "col": Color(0.75, 0.62, 1.0), "r": 180.0, "life": 0.22})
				Game.sfx("slash3", -2.0)
				Game.sfx_voz("wu", "effort", "boss_effort", -6.0)
		"golpe":
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * dt)
			if not _hit_done and t > 0.05 and t < 0.3:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -280, -190), Vector2(280, 170))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self, true)
			if t > (0.55 if phase == 1 else 0.42):
				_blows -= 1
				if _blows > 0:
					_next_blow()
				else:
					_medita()
		"medita":
			velocity.x = 0.0
			spr.position.y = sin(_bob * 2.0) * 2.0
			if t > (2.6 if phase == 1 else 1.9):
				spr.position.y = 0.0
				state = "idle"
				t = 0.0

func _next_blow() -> void:
	state = "golpe_wind"
	t = 0.0
	telegraph_t = 0.6
	spr.play_anim(_anim("golpe"), true, 0.9)

# Sino do Vazio: névoa sob Ren (duas na fase 2) e uma onda sonora lenta para cada lado
func _sino() -> void:
	Game.sfx("sino", 2.0, 0.0)
	level.shake(6.0)
	var p := player()
	var px: float = p.global_position.x if p else global_position.x
	var a0: float = level.arena_x0
	var a1: float = level.arena_x1
	level.add_fog(clampf(px - 200.0, a0, a1), clampf(px + 200.0, a0, a1), 5.0)
	if phase == 2:
		var ox := px + (360.0 if px < (a0 + a1) * 0.5 else -360.0)
		level.add_fog(clampf(ox - 170.0, a0, a1), clampf(ox + 170.0, a0, a1), 5.0)
	for d in [-1, 1]:
		shoot(global_position + Vector2(d * 70.0, -60), Vector2(d * 240.0, 0), {"kind": "sino", "radius": 38.0, "dmg": 1, "life": 3.2, "col": Color(0.7, 0.55, 1.0)})
	for k in range(3):
		get_tree().create_timer(k * 0.14).timeout.connect(func():
			load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -150), {"col": Color(0.7, 0.55, 1.0), "r": 200.0 + k * 140.0, "life": 0.5}))

func die() -> void:
	if dead:
		return
	boss_death_sequence(Color(0.68, 0.52, 1.0))
