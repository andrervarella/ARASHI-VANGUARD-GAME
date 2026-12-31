extends "res://src/foe.gd"
# KAIREN — O Coletor de Mãos (Avareza). Ciclo fixo e legível (docs/10):
# mãos espectrais que puxam Ren (defesa ou rolamento escapam) → relíquias atiradas em arco
# (a Bocarra de Jade engole) → recua e se curva para recolher o tesouro (dano dobrado).
# Perto demais: garra rápida (aparável). Fase 2 (≤50%): mais mãos, duas levas de relíquias
# e um ladrão de relíquias chamado de vez em quando.

var state := "intro"
var t := 0.0
var phase := 1
var _cycle := 0
var _volleys := 0
var _hit_done := false
var _bob := 0.0
var _recua_dir := -1

func _ready() -> void:
	hp = 48
	hp_max = 48
	w = 100
	h = 236
	push_share = 0.8
	knock_mult = 0.0
	is_boss = true
	display_name = "KAIREN — O Coletor de Mãos"
	setup_sprite("kairen", "idle")

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	if state in ["garra", "garra_wind"]:
		_recolhe()

func damage_mult() -> float:
	return 2.0 if state == "recolhe" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max / 2:
		phase = 2
		Game.sfx_voz("kairen", "laugh", "evil_laugh", -6.0)
		level.toast("A cobiça de Kairen não tem fim!")
		level.shake(8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -130), {"col": Color(0.4, 1.0, 0.65), "r": 260.0, "life": 0.7})
	elif randf() < 0.25:
		Game.sfx_voz("kairen", "hurt", "boss_hurt", -8.0)

func _recolhe() -> void:
	state = "recolhe"
	t = 0.0
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("recolhe"), true, 0.8)

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	no_push = false
	spr.position.y = 0.0
	_recolhe()
	t = (2.3 if phase == 1 else 1.7) - dur

# (v0.43) brecha de Kairen: rebata uma relíquia com a katana e a ganância o obriga a catá-la
func reliquia_rebatida(de: Vector2) -> void:
	var b := Node2D.new()
	b.position = de
	b.z_index = 23
	b.set_script(load("res://src/voador.gd"))
	b.cor = Color(0.95, 0.75, 0.25)
	b.alvo = self
	b.chegou.connect(func():
		if not dead:
			ganha_brecha(tr("A RELÍQUIA CAIU!")))
	level.add_child(b)

func ai(dt: float) -> void:
	t += dt
	_bob += dt
	# ele flutua: o corpo sobe e desce devagar
	if state != "recolhe":
		spr.position.y = -6.0 + sin(_bob * 2.2) * 6.0
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
			velocity.x = 0.0
		"idle":
			spr.play_anim(_anim("idle"))
			face_player()
			var d := dist_x()
			velocity.x = move_toward(velocity.x, (-facing * 90.0 if d < 260.0 else (facing * 60.0 if d > 520.0 else 0.0)), 600.0 * dt)
			if (global_position.x < level.arena_x0 + 170.0 and velocity.x < 0.0) or (global_position.x > level.arena_x1 - 170.0 and velocity.x > 0.0):
				velocity.x = 0.0
			if d < 170.0 and t > 0.3:
				state = "garra_wind"
				t = 0.0
				telegraph_t = 0.45
				spr.play_anim(_anim("garra"), true, 0.0)
				spr.pause()
				return
			if t > (1.0 if phase == 1 else 0.7):
				_cycle += 1
				t = 0.0
				state = "maos_wind"
				telegraph_t = 0.65
				velocity.x = 0.0
				spr.play_anim(_anim("maos"), true, 0.6)
				Game.sfx("whisper", -4.0)
				if level.has_method("luke_alert"):
					level.luke_alert()
				if phase == 2 and _cycle % 3 == 0 and get_tree().get_nodes_in_group("foes").size() < 2:
					var sx: float = level.arena_x0 + 120.0 if global_position.x > (level.arena_x0 + level.arena_x1) * 0.5 else level.arena_x1 - 120.0
					level.spawn_enemy("ladrao", sx, level.GY - 4.0)
		"maos_wind":
			velocity.x = 0.0
			face_player()
			if t >= 0.65:
				telegraph_t = 0.0
				state = "pausa"
				t = 0.0
				_maos()
		"pausa":
			velocity.x = 0.0
			if t > 0.6:
				_volleys = 1 if phase == 1 else 2
				_arremesso_wind()
		"arremesso_wind":
			velocity.x = 0.0
			face_player()
			if t >= 0.5:
				telegraph_t = 0.0
				_reliquias()
				_volleys -= 1
				state = "arremesso"
				t = 0.0
		"arremesso":
			velocity.x = 0.0
			if t > 0.55:
				if _volleys > 0:
					_arremesso_wind()
				else:
					# recua para longe de Ren antes de se curvar para o tesouro
					state = "recua"
					t = 0.0
					face_player()
					_recua_dir = -facing
					var atras: float = (global_position.x - level.arena_x0) if _recua_dir < 0 else (level.arena_x1 - global_position.x)
					if atras < 360.0:
						_recua_dir = facing
						no_push = true
						Game.sfx("whisper", -6.0)
		"recua":
			# recua flutuando; encurralado, passa por cima de Ren para o outro lado
			velocity.x = _recua_dir * (380.0 if not no_push else 620.0)
			if no_push:
				spr.position.y = -60.0 * sin(clampf(t / 0.75, 0.0, 1.0) * PI)
			var fim := t > (0.45 if not no_push else 0.75)
			if global_position.x < level.arena_x0 + 160.0 or global_position.x > level.arena_x1 - 160.0:
				fim = true
			if fim:
				no_push = false
				global_position.x = clampf(global_position.x, level.arena_x0 + 160.0, level.arena_x1 - 160.0)
				face_player()
				_recolhe()
		"recolhe":
			velocity.x = 0.0
			spr.position.y = 0.0
			if t > (2.3 if phase == 1 else 1.7):
				spr.position.y = 0.0
				state = "idle"
				t = 0.0
		"garra_wind":
			velocity.x = 0.0
			if t >= 0.45:
				state = "garra"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 260.0
				spr.play()
				Game.sfx("slash2", -4.0)
				load("res://src/fx.gd").spawn(level, "slash", global_position + Vector2(facing * 100.0, -140.0), {"dir": facing, "col": Color(0.45, 0.95, 0.7), "r": 105.0, "life": 0.18})
		"garra":
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * dt)
			if not _hit_done and t < 0.25:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -220, -210), Vector2(220, 180))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.5:
				state = "idle"
				t = 0.0

func _arremesso_wind() -> void:
	state = "arremesso_wind"
	t = 0.0
	telegraph_t = 0.5
	spr.play_anim(_anim("arremesso"), true, 0.9)

# Mãos espectrais: viajam rente ao chão e à altura do peito; a fase 2 manda uma terceira por cima
func _maos() -> void:
	# miragem do Véu da Ilusão em cena: as mãos agarram o vazio
	if not get_tree().get_nodes_in_group("isca").is_empty() and fraqueza("ilusao"):
		return
	var src := global_position + Vector2(facing * 60.0, 0)
	var MF = load("res://src/mao_fx.gd")
	var alturas := [-95.0, -40.0] if phase == 1 else [-95.0, -40.0, -170.0]
	var i := 0
	for hy in alturas:
		var delay := i * 0.22
		get_tree().create_timer(delay).timeout.connect(func():
			if dead:
				return
			shoot(src + Vector2(0, hy), Vector2(facing * 600.0, 0), {"kind": "mao", "radius": 24.0, "dmg": 1, "life": 1.6, "puxa": 720.0, "col": Color(0.35, 1.0, 0.6)})
			MF.spawn(level, global_position + Vector2(0, -150), src + Vector2(facing * 40.0, hy), Color(0.35, 1.0, 0.6), 0.3))
		i += 1
	Game.sfx("chains", -4.0)

# Relíquias roubadas em arco: caem em volta de Ren (a Bocarra de Jade as engole)
func _reliquias() -> void:
	var p := player()
	if p == null:
		return
	var src := global_position + Vector2(facing * 40.0, -200)
	var n := 5
	for k in range(n):
		var tx: float = p.global_position.x + (k - (n - 1) / 2.0) * 120.0
		var tt := 1.0 + absf(k - 2) * 0.08
		var v := Vector2((tx - src.x) / tt, (level.GY - 20.0 - src.y - 0.5 * 1200.0 * tt * tt) / tt)
		var col: Color = [Color(0.95, 0.75, 0.25), Color(0.3, 0.85, 0.55), Color(0.95, 0.75, 0.25)][k % 3]
		shoot(src, v, {"grav": 1200.0, "kind": "reliquia", "radius": 15.0, "dmg": 1, "life": 3.0, "col": col})
	Game.sfx("slash1", -8.0)
	Game.sfx("pickup", -10.0)

func die() -> void:
	if dead:
		return
	boss_death_sequence(Color(0.4, 1.0, 0.65))
