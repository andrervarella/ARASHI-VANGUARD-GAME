extends "res://src/foe.gd"
# SHIN-ONI — O Senhor dos Sete Pecados, fase final (v0.20). Pergunta do chefe (docs/10):
# "Qual estilo você construiu?" — alterna mini-ciclos dos sete pecados, um por vez,
# sempre anunciados por cor e nome. Fichas AV-FIC-013/014.
# Fase 1 (A Ascensão): golpes físicos — corte do pecado, rugido da ira, erupção infernal.
# Fase 2 (A Corrupção, ≤ 2/3): cada ciclo traz um pecado (ira, gula, preguiça, avareza, inveja, luxúria, soberba).
# Fase 3 (O Pecado Total, ≤ 1/3): dois pecados fundidos por ciclo, mais rápido.
# Ao fim de cada ciclo ele fica EXPOSTO (dano dobrado). A morte não o destrói: ele se ajoelha (revelação).

var state := "intro"
var t := 0.0
var phase := 1
var _hit_done := false
var _ciclo := 0
var _pecados: Array = []
var _aura := Color(1, 0.2, 0.15)
var _aura_t := 0.0
var _marcas: Array = []    # erupções/lâminas marcadas no chão: [x, tempo]
var _golpes := 0

const PECADOS := {
	"ira": {"nome": "IRA", "cor": Color(1.0, 0.3, 0.15)},
	"gula": {"nome": "GULA", "cor": Color(0.6, 0.85, 0.3)},
	"preguica": {"nome": "PREGUIÇA", "cor": Color(0.7, 0.6, 1.0)},
	"avareza": {"nome": "AVAREZA", "cor": Color(0.35, 1.0, 0.6)},
	"inveja": {"nome": "INVEJA", "cor": Color(0.3, 0.9, 0.55)},
	"luxuria": {"nome": "LUXÚRIA", "cor": Color(1.0, 0.45, 0.7)},
	"soberba": {"nome": "SOBERBA", "cor": Color(0.72, 0.5, 1.0)},
}

func _ready() -> void:
	hp = 90
	hp_max = 90
	w = 84
	h = 186
	push_share = 0.85
	knock_mult = 0.0
	is_boss = true
	display_name = "SHIN-ONI — O Senhor dos Sete Pecados"
	setup_sprite("shin", "idle")
	spr.scale = Vector2(0.8, 0.8)

func start() -> void:
	state = "idle"
	t = 0.0

func _anim(n: String) -> String:
	return n if spr.has_anim(n) else "idle"

func parried() -> void:
	if state == "corte":
		_exposto(2.0)

func damage_mult() -> float:
	return 2.0 if state == "exposto" else 1.0

func on_hurt() -> void:
	if phase == 1 and hp <= hp_max * 2 / 3:
		phase = 2
		_anuncia("A CORRUPÇÃO", Color(1, 0.25, 0.2))
		level.toast("Shin-Oni desperta os pecados! Cada ciclo traz um, anunciado pela cor.")
	elif phase == 2 and hp <= hp_max / 3:
		phase = 3
		_anuncia("O PECADO TOTAL", Color(1, 0.1, 0.1))
		level.toast("O Pecado Total: dois pecados de uma vez!")
	elif randf() < 0.2:
		Game.sfx_voz("shin", "hurt", "boss_hurt", -8.0)

func _anuncia(txt: String, col: Color) -> void:
	Game.sfx_voz("shin", "laugh", "evil_laugh", -4.0)
	level.shake(10.0)
	level.hitstop(0.12)
	_aura = col
	_aura_t = 1.2
	load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -130), {"col": col, "r": 380.0, "life": 0.8})
	load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -260), {"txt": txt, "col": col, "life": 1.3})

func _exposto(dur: float) -> void:
	state = "exposto"
	t = 2.6 - dur
	telegraph_t = 0.0
	velocity.x = 0.0
	spr.play_anim(_anim("cansado"), true, 0.7)
	load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(0, -140), {"col": Color(1, 0.8, 0.5), "r": 140.0, "life": 0.4})

# (v0.43) guarda aberta por "dur" segundos
func _abre(dur: float) -> void:
	_exposto(dur)

# (v0.43) Shin-Oni é fraco ao poder que quebra o pecado que ele está usando agora
var _agora: Array = []
func _fraco_a(p: String) -> bool:
	if state != "pecado":
		return false
	for pk in _agora:
		if FRAQ.PECADO.get(pk, "") == p:
			return true
	return false

func ai(dt: float) -> void:
	t += dt
	_aura_t = maxf(0.0, _aura_t - dt)
	_marcas_tick(dt)
	queue_redraw()
	var p := player()
	match state:
		"intro":
			spr.play_anim(_anim("idle"))
		"idle":
			spr.play_anim(_anim("idle"))
			face_player()
			var d := dist_x()
			velocity.x = move_toward(velocity.x, (facing * 110.0 if d > 280.0 else 0.0), 900.0 * dt)
			if t > (1.0 if phase == 1 else (0.75 if phase == 2 else 0.55)):
				t = 0.0
				_ciclo += 1
				velocity.x = 0.0
				if phase == 1:
					_fisico()
				else:
					_escolhe_pecados()
		"corte_wind":
			velocity.x = 0.0
			if t >= 0.5:
				state = "corte"
				t = 0.0
				_hit_done = false
				telegraph_t = 0.0
				velocity.x = facing * 900.0
				spr.play_anim(_anim("golpe"), true, 1.4)
				Game.sfx("slash3", -2.0)
				load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 90.0, -120.0), {"dir": facing, "col": _aura, "r": 210.0, "life": 0.3})
		"corte":
			velocity.x = move_toward(velocity.x, 0.0, 2000.0 * dt)
			if not _hit_done and t < 0.35 and p:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -220, -190), Vector2(220, 170))
				if r.intersects(p.hurt_rect()):
					_hit_done = true
					p.take_damage(2, global_position.x, self)
			if t > 0.55:
				_golpes -= 1
				if _golpes > 0:
					state = "corte_wind"
					t = 0.25
					face_player()
					telegraph_t = 0.25
				else:
					_fim_ciclo()
		"rugido_wind":
			velocity.x = 0.0
			if t >= 0.7:
				telegraph_t = 0.0
				spr.play_anim(_anim("rugido"), true, 1.2)
				_rugido()
				state = "pos"
				t = 0.0
		"salto":
			# erupção infernal: sobe e marca três pontos no chão
			if t > 0.9 and is_on_floor():
				level.shake(12.0)
				Game.sfx("impact", 0.0)
				load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 3.0, "tint": _aura})
				state = "pos"
				t = 0.0
		"pecado":
			# o pecado está agindo; espera o tempo dele
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			if t > 1.6:
				_fim_ciclo()
		"pos":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			if t > 0.8:
				_fim_ciclo()
		"exposto":
			velocity.x = 0.0
			if t > 2.6:
				state = "idle"
				t = 0.0

func _fim_ciclo() -> void:
	# a cada dois ciclos (ou todo ciclo na fase 3) ele fica exposto
	if phase == 3 or _ciclo % 2 == 0:
		_exposto(2.2 if phase == 1 else (1.9 if phase == 2 else 1.5))
	else:
		state = "idle"
		t = 0.0

# ---------- fase 1: físico ----------
func _fisico() -> void:
	match _ciclo % 3:
		1:
			state = "corte_wind"
			_golpes = 2
			face_player()
			telegraph_t = 0.5
			spr.play_anim(_anim("golpe"), true, 0.0)
			spr.pause()
			Game.sfx("whisper", -6.0)
		2:
			state = "rugido_wind"
			telegraph_t = 0.7
			spr.play_anim(_anim("rugido"), true, 0.0)
			spr.pause()
			Game.sfx_voz("shin", "effort", "boss_effort", -2.0)
		0:
			_erupcao()

func _rugido() -> void:
	Game.sfx_voz("shin", "laugh", "baku_laugh", -2.0)
	Game.sfx("slam", 0.0)
	level.shake(12.0)
	for d in [-1, 1]:
		shoot(global_position + Vector2(d * 70.0, 0), Vector2(d * 560.0, 0), {"kind": "wave", "ground_wave": true, "radius": 30.0, "dmg": 2, "life": 1.6, "col": Color(1, 0.4, 0.2), "absorbable": false})
	load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -120), {"col": Color(1, 0.35, 0.2), "r": 320.0, "life": 0.5})

func _erupcao() -> void:
	state = "salto"
	t = 0.0
	var p := player()
	velocity = Vector2(0, -900.0)
	spr.play_anim(_anim("rugido"), true, 0.9)
	var base: float = p.global_position.x if p else global_position.x
	for k in [-1, 0, 1]:
		_marca(clampf(base + k * 230.0, level.arena_x0 + 60.0, level.arena_x1 - 60.0), 1.0 + absf(k) * 0.25, "erupcao")

# ---------- fases 2 e 3: os sete pecados ----------
func _escolhe_pecados() -> void:
	if _pecados.is_empty():
		_pecados = PECADOS.keys()
		_pecados.shuffle()
	var lista := [_pecados.pop_front()]
	if phase == 3:
		if _pecados.is_empty():
			_pecados = PECADOS.keys()
			_pecados.shuffle()
		lista.append(_pecados.pop_front())
	_agora = lista.duplicate()
	var nomes := []
	for pk in lista:
		nomes.append(tr(PECADOS[pk]["nome"]))
	_anuncia(" + ".join(nomes), PECADOS[lista[0]]["cor"])
	telegraph_t = 0.6
	state = "pecado"
	t = -0.6
	spr.play_anim(_anim("rugido"), true, 0.8)
	for i in range(lista.size()):
		var pk: String = lista[i]
		get_tree().create_timer(0.6 + i * 0.5).timeout.connect(func():
			if not dead:
				_pecado(pk))

func _pecado(pk: String) -> void:
	var p := player()
	if p == null:
		return
	var src := global_position + Vector2(facing * 60.0, -130.0)
	match pk:
		"ira":
			_rugido()
		"gula":
			# devora a energia: chuva de comida podre e recupera um pouco se Ren não o acertar
			for i in range(5):
				var x := randf_range(level.arena_x0 + 80.0, level.arena_x1 - 80.0)
				shoot(Vector2(x, level.GY - 900.0), Vector2(0, 150), {"grav": 900.0, "kind": "food", "radius": 16.0, "dmg": 1, "col": Color(0.6, 0.8, 0.25)})
			hp = mini(hp_max, hp + 3)
			load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -230), {"txt": "+3", "col": Color(0.6, 0.85, 0.3), "life": 0.8})
		"preguica":
			# sino da preguiça: névoa lenta que rola pelo chão
			shoot(global_position + Vector2(facing * 70.0, -60.0), Vector2(facing * 260.0, 0), {"kind": "sino", "radius": 38.0, "dmg": 1, "life": 3.0, "col": Color(0.7, 0.55, 1.0), "slow_t": 2.5})
		"avareza":
			# mão de jade: puxa Ren para perto
			shoot(src, Vector2(facing * 620.0, 0), {"kind": "mao", "radius": 24.0, "dmg": 1, "life": 1.5, "puxa": 720.0, "col": Color(0.35, 1.0, 0.6)})
		"inveja":
			# reflexos de Ren correndo pelo chão, dos dois lados
			for d in [-1, 1]:
				var sx: float = level.arena_x0 + 30.0 if d > 0 else level.arena_x1 - 30.0
				shoot(Vector2(sx, level.GY - 4.0), Vector2(d * 600.0, 0), {"kind": "clone", "ground_wave": true, "radius": 36.0, "dmg": 1, "life": 2.2, "col": Color(0.4, 0.95, 0.6), "absorbable": false})
		"luxuria":
			# encanto: onda rosa; quem não rolar troca esquerda e direita
			load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -110), {"col": Color(1, 0.45, 0.7), "r": 560.0, "life": 0.6})
			Game.sfx("absorb", -4.0)
			if absf(p.global_position.x - global_position.x) < 650.0 and p.invuln <= 0.0 and p.state != "roll":
				p.apply_charm(2.5)
			shoot(src, Vector2(facing * 640.0, 0), {"kind": "petala", "radius": 24.0, "dmg": 1, "life": 2.0, "col": Color(1, 0.45, 0.7), "absorbable": true})
		"soberba":
			# lâminas da lua caem onde Ren está (marcas no chão)
			for k in range(3):
				_marca(clampf(p.global_position.x + (k - 1) * 170.0 + p.velocity.x * 0.3, level.arena_x0 + 60.0, level.arena_x1 - 60.0), 0.8 + k * 0.2, "lamina")

# marcas no chão: aviso antes do golpe (erupção sobe do chão; lâmina cai do céu)
func _marca(x: float, tempo: float, tipo: String) -> void:
	_marcas.append([x, tempo, tempo, tipo])
	if level.has_method("luke_alert"):
		level.luke_alert()

func _marcas_tick(dt: float) -> void:
	for m in _marcas:
		m[1] -= dt
		if m[1] <= 0.0:
			if m[3] == "erupcao":
				Game.sfx("impact", -6.0)
				load("res://src/fxsprite.gd").play(level, "choque", Vector2(m[0], level.GY), {"scale_px": 2.2, "tint": Color(1, 0.3, 0.15)})
				load("res://src/fx.gd").spawn(level, "rise", Vector2(m[0], level.GY - 60.0), {"col": Color(1, 0.35, 0.15), "r": 140.0, "life": 0.4})
				var p := player()
				if p and absf(p.global_position.x - m[0]) < 70.0 and p.global_position.y > level.GY - 200.0:
					p.take_damage(2, m[0], self, true)
			else:
				shoot(Vector2(m[0], level.GY - 760.0), Vector2(0, 1400.0), {"kind": "lamina_lua", "radius": 22.0, "dmg": 1, "life": 1.4, "col": Color(0.72, 0.45, 1.0), "absorbable": true})
	_marcas = _marcas.filter(func(m): return m[1] > 0.0)

func _draw() -> void:
	if dead:
		return
	var gy_l: float = level.GY - global_position.y
	for m in _marcas:
		var k: float = 1.0 - m[1] / m[2]
		var cx: float = m[0] - global_position.x
		var col := Color(1, 0.3, 0.15) if m[3] == "erupcao" else Color(0.75, 0.4, 1.0)
		var pts := PackedVector2Array()
		for i in range(20):
			var a := TAU * i / 20.0
			pts.append(Vector2(cx + cos(a) * (34.0 + 30.0 * k), gy_l - 3.0 + sin(a) * 8.0))
		draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.25 + 0.45 * k))
	if _aura_t > 0.0:
		draw_circle(Vector2(0, -130), 150.0 * _aura_t, Color(_aura.r, _aura.g, _aura.b, 0.10 * _aura_t))

# não morre: ajoelha-se e espera a revelação (level.gd cuida do resto)
func die() -> void:
	if dead:
		return
	dead = true
	remove_from_group("foes")
	telegraph_t = 0.0
	velocity = Vector2.ZERO
	_marcas.clear()
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		s.queue_free()
	Game.sfx_voz("shin", "death", "boss_death", -4.0)
	level.shake(14.0)
	level.hitstop(0.2)
	spr.play_anim(_anim("ajoelha"), true, 0.6)
	await get_tree().create_timer(1.4).timeout
	defeated.emit()

# Corrente do Ferreiro: só no instante em que ele carrega um golpe (a brecha é curta)
func _brecha_corrente() -> bool:
	if state.ends_with("_wind"):
		_exposto(1.1)
		Game.sfx_voz("shin", "hurt", "boss_hurt", -4.0)
		return true
	return false
