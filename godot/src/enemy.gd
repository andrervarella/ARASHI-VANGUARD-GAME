extends "res://src/foe.gd"
# Inimigos comuns. kind: guarda | oni | servo | espirito | monge (Wu) | ladrao (Kairen)

var kind := "guarda"
var home_x := 0.0
var state := "patrol"
var t := 0.0
var cd := 0.0
var _hit_done := false
var _bob := 0.0
var _toque_hit := false
var hold := false
var _recuou := false         # arqueiro: um salto para trás por flecha (encurralado, ficava pulando sem nunca atirar)
var avisou := false          # (v0.32, dono) arqueiro e guarda com tocha erram o 1º ataque de propósito: mostra o perigo sem tirar vida
var variant := ""            # oni "salto": ensina a pergunta de Baku · servo "arremesso": atira restos do banquete (a Bocarra de Jade só é ganha depois de Xui)
                             # monge "sino": ensina a névoa de Wu · ladrao "puxao": ensina as mãos de Kairen

func _ready() -> void:
	home_x = position.x
	match kind:
		"guarda":
			hp = 4; w = 54; h = 140
			setup_sprite("guarda", "walk")
		"oni":
			hp = 3; w = 50; h = 112
			setup_sprite("oni", "walk")
		"servo":
			hp = 5; w = 56; h = 128
			setup_sprite("servo", "walk")
		"monge":
			hp = 6; w = 56; h = 140
			setup_sprite("monge", "walk")
		"ladrao":
			hp = 4; w = 52; h = 128
			setup_sprite("ladrao", "walk")
		"reflexo":
			# o reflexo de Ren saído do espelho da Inveja (Cidade das Lâminas)
			hp = 4; w = 44; h = 138
			setup_sprite("ren", "walk")
			spr.modulate = Color(0.72, 0.5, 1.0, 0.82)
		# v0.19: inimigos de Zafir e da Corte da Lua Roxa (fichas do dono)
		"veu":
			hp = 4; w = 48; h = 138
			setup_sprite("veu", "walk")
		"miragem":
			hp = 6; w = 58; h = 158
			setup_sprite("miragem", "walk")
		"guardalua":
			hp = 6; w = 58; h = 152
			setup_sprite("guardalua", "walk")
		"arqueiro":
			hp = 3; w = 50; h = 146
			setup_sprite("arqueiro", "walk")
		"espirito":
			hp = 2; w = 50; h = 130
			uses_gravity = false
			knock_mult = 0.6
			setup_sprite("espirito", "float")
			collision_mask = 0
			spr.modulate = Color(1, 1, 1, 0.85)
	hp_max = hp
	cd = randf_range(0.5, 1.5)
	# (v0.18) inimigos redesenhados no estilo do Ren vêm em tela maior: escala para a altura real
	var esc: float = {"monge": 0.66, "ladrao": 0.82, "servo": 0.56, "espirito": 0.6, "guardalua": 0.72, "veu": 0.75, "miragem": 0.83, "arqueiro": 0.98}.get(kind, 0.0)
	if esc > 0.0:
		spr.scale = Vector2(esc, esc)

func _anim_attack() -> String:
	return "attack" if spr.has_anim("attack") else "walk"

func ai(dt: float) -> void:
	if hold:
		velocity.x = 0.0
		return
	t += dt
	cd -= dt
	var p := player()
	if p == null:
		return
	var dx: float = p.global_position.x - global_position.x
	var dy: float = p.global_position.y - global_position.y
	var near := absf(dx) < 620.0 and absf(dy) < (520.0 if kind == "espirito" else 260.0)
	if state == "patrol" and near:
		state = "chase"
		Game.sfx("foe_alert", -14.0)
	if variant == "salto":
		_oni_salto(dt, dx, near)
		return
	if variant == "arremesso":
		_servo_arremesso(dt, dx, near)
		return
	if variant == "tocha":
		_oni(dt, dx, near)
		return
	if variant == "sino":
		_monge_sino(dt, dx, near)
		return
	if variant == "puxao":
		_ladrao_puxao(dt, dx, near)
		return
	match kind:
		"guarda": _guarda(dt, dx, near)
		"oni": _oni(dt, dx, near)
		"servo": _servo(dt, dx, near)
		"monge": _monge(dt, dx, near)
		"ladrao": _ladrao(dt, dx, near)
		"reflexo": _reflexo(dt, dx, near)
		"espirito": _espirito(dt, dx, dy)
		"veu": _veu(dt, dx, near)
		"miragem": _miragem(dt, dx, near)
		"guardalua": _guardalua(dt, dx, near)
		"arqueiro": _arqueiro(dt, dx, near)

func _walk_to(target_vx: float, dt: float) -> void:
	velocity.x = move_toward(velocity.x, target_vx, 900.0 * dt)
	if absf(target_vx) > 5.0:
		facing = 1 if target_vx > 0 else -1
		spr.set_facing(facing)
		spr.play_anim("walk")
	else:
		spr.play_anim("walk")
		spr.pause()

func _patrol(dt: float) -> void:
	if absf(position.x - home_x) > 160.0:
		facing = 1 if home_x > position.x else -1
	_walk_to(facing * 70.0, dt)
	if is_on_wall():
		facing = -facing

func _guarda(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 150.0:
				_walk_to(signf(dx) * 130.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.45
					spr.play_anim(_anim_attack(), true, 0.6)
		"windup":
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * dt)
			telegraph_t -= dt
			if t >= 0.45:
				state = "strike"
				t = 0.0
				_hit_done = false
				velocity.x = facing * 380.0
				Game.sfx("slash2", -8.0)
				spr.play_anim(_anim_attack(), false, 1.6)
		"strike":
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * dt)
			if not _hit_done and t < 0.22:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -180, -110), Vector2(180, 60))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.5:
				state = "chase"
				cd = randf_range(1.0, 1.6)

func _oni(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) > 420.0:
				want = signf(dx) * 110.0
			elif absf(dx) < 220.0:
				want = -signf(dx) * 90.0
			_walk_to(want, dt)
			face_player()
			if cd <= 0.0:
				state = "windup"
				t = 0.0
				telegraph_t = 0.4
				spr.play_anim(_anim_attack(), true, 0.9)
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.4:
				var p := player()
				var src := global_position + Vector2(facing * 30.0, -95)
				if variant == "tocha" and not avisou:
					avisou = true
					_tocha_raspando(p, src)
					state = "chase"
					cd = randf_range(2.0, 2.8)
					return
				var tgt: Vector2 = p.global_position + Vector2(0, -60)
				var tt := 0.85
				var v := Vector2((tgt.x - src.x) / tt, (tgt.y - src.y - 0.5 * 1400.0 * tt * tt) / tt)
				shoot(src, v, {"grav": 1400.0, "kind": "ember", "radius": 14.0, "dmg": 1})
				Game.sfx("power", -14.0)
				state = "chase"
				cd = randf_range(2.0, 2.8)

func _servo(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 120.0:
				_walk_to(signf(dx) * 150.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.5
					spr.play_anim(_anim_attack(), true, 0.55)
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.5:
				state = "strike"
				t = 0.0
				_hit_done = false
				Game.sfx("slash3", -8.0)
				spr.play_anim(_anim_attack(), false, 1.5)
		"strike":
			if not _hit_done and t < 0.2:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -150, -130), Vector2(150, 130))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.55:
				state = "chase"
				cd = randf_range(1.1, 1.7)

func _espirito(dt: float, dx: float, dy: float) -> void:
	_bob += dt
	if state != "toque" or not spr.has_anim("attack"):
		spr.play_anim("float")
	if state == "patrol":
		position.y = position.y + sin(_bob * 2.0) * 0.6
		return
	var target := Vector2(dx, dy - 70.0)
	if absf(dx) > 5.0 and state != "toque":
		facing = 1 if dx > 0 else -1
		spr.set_facing(facing)
	match state:
		"toque_wind":
			# aviso: para e brilha antes do toque gelado (KOF: só o golpe fere)
			telegraph_t = 1.0
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * dt)
			if t > 0.45:
				telegraph_t = 0.0
				state = "toque"
				_toque_hit = false
				if spr.has_anim("attack"):
					spr.play_anim("attack", true, 1.2)
				t = 0.0
				velocity = target.normalized() * 420.0
				Game.sfx("slash2", -12.0)
		"toque":
			if not _toque_hit:
				var pl := player()
				var r := Rect2(global_position + Vector2(-34, -90), Vector2(68, 80))
				if pl and r.intersects(pl.hurt_rect()):
					_toque_hit = true
					pl.take_damage(1, global_position.x, self)
			if t > 0.28:
				state = "chase"
				t = 0.0
				cd = 1.5
				velocity = -velocity.normalized() * 160.0
		_:
			var v := target.normalized() * 120.0 if target.length() > 10.0 else Vector2.ZERO
			if cd > 0.6:
				v = -target.normalized() * 60.0
			velocity = velocity.move_toward(v, 300.0 * dt)
			velocity.y += sin(_bob * 3.0) * 40.0 * dt * 10.0
			if cd <= 0.0 and target.length() < 130.0:
				state = "toque_wind"
				t = 0.0


# ---- variantes que ensinam o chefe da terra (DEC-022) ----
# Oni saltador: prepara (sinal) → salta sobre Ren → impacto no chão → fica ofegante (dano dobrado).
# Mesma pergunta de Baku: "você sabe esquivar e punir?"
func damage_mult() -> float:
	return 2.0 if state == "ofegante" else 1.0

func _oni_salto(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			face_player()
			_walk_to(signf(dx) * 120.0 if absf(dx) > 260.0 else 0.0, dt)
			if cd <= 0.0 and is_on_floor() and absf(dx) < 520.0:
				state = "windup"
				t = 0.0
				telegraph_t = 0.55
				spr.play_anim(_anim_attack(), true, 0.0)
				spr.pause()
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			spr.position.y = 4.0
			if t >= 0.55:
				spr.position.y = 0.0
				state = "salto"
				t = 0.0
				var p := player()
				var tx: float = clampf(p.global_position.x - global_position.x, -420.0, 420.0)
				velocity = Vector2(tx / 0.62, -950.0)
				Game.sfx("jump", -8.0)
				spr.play_anim(_anim_attack(), true, 0.8)
		"salto":
			if t > 0.15 and is_on_floor():
				state = "ofegante"
				t = 0.0
				velocity.x = 0.0
				Game.sfx("slam", -6.0)
				level.shake(5.0)
				load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 1.3})
				var pl := player()
				if pl and pl.is_on_floor() and absf(pl.global_position.x - global_position.x) < 170.0:
					pl.take_damage(2, global_position.x, self)
				spr.play_anim("walk")
				spr.pause()
		"ofegante":
			velocity.x = 0.0
			spr.position.y = absf(sin(t * 9.0)) * 2.0
			if t > 1.1:
				spr.position.y = 0.0
				state = "chase"
				cd = randf_range(1.6, 2.4)

# Servo arremessador: mantém distância e atira restos do banquete em arco.
# Atira restos do banquete; a Bocarra de Jade (engole projéteis) só é ganha depois de vencer Xui.
func _servo_arremesso(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) > 480.0:
				want = signf(dx) * 120.0
			elif absf(dx) < 260.0:
				want = -signf(dx) * 100.0
			_walk_to(want, dt)
			face_player()
			if cd <= 0.0:
				state = "windup"
				t = 0.0
				telegraph_t = 0.45
				spr.play_anim(_anim_attack(), true, 0.7)
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.45:
				var p := player()
				var tgt: Vector2 = p.global_position + Vector2(0, -60)
				var src := global_position + Vector2(facing * 30.0, -110)
				var tt := 0.9
				var v := Vector2((tgt.x - src.x) / tt, (tgt.y - src.y - 0.5 * 1200.0 * tt * tt) / tt)
				shoot(src, v, {"grav": 1200.0, "kind": "food", "radius": 15.0, "dmg": 1, "col": [Color(0.8, 0.2, 0.2), Color(0.9, 0.6, 0.1), Color(0.5, 0.75, 0.2)].pick_random()})
				Game.sfx("slash1", -12.0)
				state = "chase"
				cd = randf_range(2.0, 2.8)


# ---- Mosteiro de Wu (v0.17) ----
# Monge sonâmbulo: anda devagar, de olhos fechados; o cajado alcança longe, mas o golpe demora.
func _monge(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 210.0:
				_walk_to(signf(dx) * 70.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.75
					spr.play_anim(_anim_attack(), true, 0.5)
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if spr.frame >= 3:
				spr.pause()
			if t >= 0.75:
				state = "strike"
				t = 0.0
				_hit_done = false
				Game.sfx("slash3", -8.0)
				spr.play()
				spr.speed_scale = 1.6
		"strike":
			if not _hit_done and t < 0.25:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -250, -150), Vector2(250, 120))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(2, global_position.x, self)
			if t > 0.7:
				spr.speed_scale = 1.0
				state = "chase"
				cd = randf_range(1.6, 2.4)

# Monge do sino: de longe, toca o sininho e a névoa da apatia brota sob os pés de Ren;
# depois fecha os olhos para meditar (dano dobrado). Mesma pergunta de Wu: sai da névoa e pune.
var _alvo_x := 0.0
func _monge_sino(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) > 520.0:
				want = signf(dx) * 70.0
			elif absf(dx) < 260.0:
				want = -signf(dx) * 60.0
			_walk_to(want, dt)
			face_player()
			if cd <= 0.0:
				state = "windup"
				t = 0.0
				telegraph_t = 0.6
				_alvo_x = player().global_position.x
				spr.play_anim(_anim_attack(), true, 0.6)
				Game.sfx("sino", -12.0, 0.1)
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t > 0.15 and t < 0.6:
				load("res://src/fx.gd").spawn(level, "ring", Vector2(_alvo_x, level.GY - 20), {"col": Color(0.6, 0.45, 0.95), "r": 60.0 + t * 120.0, "life": 0.12})
			if t >= 0.6:
				level.add_fog(_alvo_x - 170.0, _alvo_x + 170.0, 3.5)
				Game.sfx("sino", -6.0, 0.0)
				state = "ofegante"
				t = 0.0
				spr.play_anim("walk")
				spr.pause()
		"ofegante":
			# meditando: olhos fechados, indefeso
			velocity.x = 0.0
			spr.position.y = sin(t * 3.0) * 1.5
			if t > 1.4:
				spr.position.y = 0.0
				state = "chase"
				cd = randf_range(2.4, 3.2)

# ---- Porto de Qinglong (v0.17) ----
# Ladrão de relíquias: rápido, dá um bote com os braços e rouba Ruptura se acertar.
func _ladrao(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 170.0:
				_walk_to(signf(dx) * 185.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.38
					spr.play_anim(_anim_attack(), true, 0.0)
					spr.pause()
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.38:
				state = "strike"
				t = 0.0
				_hit_done = false
				velocity.x = facing * 520.0
				Game.sfx("slash1", -8.0)
				spr.play_anim(_anim_attack(), false, 1.4)
		"strike":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			if not _hit_done and t < 0.28:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -150, -120), Vector2(150, 90))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					var hp0: int = pl.hp
					pl.take_damage(1, global_position.x, self)
					if pl.hp < hp0:
						pl.gain_ki(-15.0)
						load("res://src/fx.gd").spawn(level, "text", pl.global_position + Vector2(0, -175), {"txt": "Ruptura roubada!", "col": Color(1, 0.8, 0.3), "life": 0.7})
			if t > 0.6:
				state = "chase"
				cd = randf_range(1.0, 1.6)

# Ladrão da mão de jade: de longe, lança uma mão espectral que puxa Ren para perto;
# depois se curva para recolher o braço (dano dobrado). Mesma pergunta de Kairen.
func _ladrao_puxao(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) > 560.0:
				want = signf(dx) * 150.0
			elif absf(dx) < 300.0:
				want = -signf(dx) * 120.0
			_walk_to(want, dt)
			face_player()
			if cd <= 0.0 and absf(dx) < 620.0:
				state = "windup"
				t = 0.0
				telegraph_t = 0.5
				spr.play_anim(_anim_attack(), true, 0.0)
				spr.pause()
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.5:
				var src := global_position + Vector2(facing * 50.0, -95)
				shoot(src, Vector2(facing * 560.0, 0), {"kind": "mao", "radius": 22.0, "dmg": 1, "life": 1.3, "puxa": 700.0, "col": Color(0.35, 1.0, 0.6), "absorbable": true})
				Game.sfx("whisper", -6.0)
				spr.play_anim(_anim_attack(), false, 1.2)
				state = "ofegante"
				t = 0.0
		"ofegante":
			velocity.x = 0.0
			if t > 0.5:
				spr.play_anim("walk")
				spr.pause()
				spr.position.y = 4.0
			if t > 1.5:
				spr.position.y = 0.0
				state = "chase"
				cd = randf_range(2.0, 2.8)


# ---- Cidade das Lâminas (v0.18) ----
# Reflexo de Ren: copia o jeito dele de lutar — avança rápido, dois cortes seguidos, recua.
var _cortes := 0
func _reflexo(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 140.0:
				velocity.x = move_toward(velocity.x, signf(dx) * 260.0, 1400.0 * dt)
				facing = 1 if dx > 0 else -1
				spr.set_facing(facing)
				spr.play_anim("run" if spr.has_anim("run") else "walk")
			else:
				face_player()
				velocity.x = move_toward(velocity.x, 0.0, 2000.0 * dt)
				spr.play_anim("idle" if spr.has_anim("idle") else "walk")
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					_cortes = 2
					telegraph_t = 0.35
		"windup":
			velocity.x = 0.0
			telegraph_t -= dt
			if t >= 0.35:
				state = "strike"
				t = 0.0
				_hit_done = false
				velocity.x = facing * 300.0
				spr.play_anim("attack", true, 1.4)
				Game.sfx("slash1", -8.0)
				load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 40.0, -80.0), {"dir": facing, "col": Color(0.75, 0.5, 1.0), "r": 100.0, "life": 0.18})
		"strike":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			if not _hit_done and t < 0.2:
				var r := Rect2(global_position + Vector2(0 if facing > 0 else -150, -150), Vector2(150, 128))
				var pl := player()
				if pl and r.intersects(pl.hurt_rect()):
					_hit_done = true
					pl.take_damage(1, global_position.x, self)
			if t > 0.32:
				_cortes -= 1
				if _cortes > 0:
					state = "windup"
					t = 0.25
				else:
					state = "chase"
					cd = randf_range(1.2, 1.8)
					velocity.x = -facing * 260.0

# ---------------- v0.19: Zafir e Corte da Lua Roxa ----------------
var _sumiu := false   # Guarda da Miragem: some em fumaça uma vez ao ser ferido

# golpe corpo a corpo genérico: retângulo à frente, dano 1
func _golpe(alcance: float, altura: float, y0: float) -> void:
	if _hit_done:
		return
	var r := Rect2(global_position + Vector2(0.0 if facing > 0 else -alcance, y0), Vector2(alcance, altura))
	var pl := player()
	if pl and r.intersects(pl.hurt_rect()):
		_hit_done = true
		pl.take_damage(1, global_position.x, self)

# Véu Carmesim: dança a meia distância e lança pétalas que encantam (esquerda/direita trocadas);
# de perto, corta com os leques.
func _veu(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) > 460.0:
				want = signf(dx) * 170.0
			elif absf(dx) < 150.0 and cd > 0.3:
				want = -signf(dx) * 150.0
			_walk_to(want, dt)
			face_player()
			if cd <= 0.0:
				t = 0.0
				state = "corte_wind" if absf(dx) < 190.0 else "petala_wind"
				telegraph_t = 0.42
				spr.play_anim(_anim_attack(), true, 0.0)
				spr.pause()
		"petala_wind":
			velocity.x = 0.0
			if t >= 0.42:
				telegraph_t = 0.0
				spr.play_anim(_anim_attack(), false, 1.4)
				shoot(global_position + Vector2(facing * 50.0, -100.0), Vector2(facing * 520.0, 0), {"kind": "petala", "radius": 16.0, "dmg": 1, "life": 1.6, "col": Color(1, 0.45, 0.7), "absorbable": true, "encanta": 1.6})
				Game.sfx("slash1", -10.0)
				state = "pos"
				t = 0.0
		"corte_wind":
			velocity.x = 0.0
			if t >= 0.36:
				telegraph_t = 0.0
				_hit_done = false
				velocity.x = facing * 460.0
				spr.play_anim(_anim_attack(), false, 1.6)
				Game.sfx("slash2", -8.0)
				state = "corte"
				t = 0.0
		"corte":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			if t < 0.26:
				_golpe(150.0, 100.0, -125.0)
			if t > 0.55:
				state = "chase"
				cd = randf_range(1.1, 1.7)
		"pos":
			velocity.x = 0.0
			if t > 0.5:
				state = "chase"
				cd = randf_range(1.3, 2.0)

# Guarda da Miragem: varredura longa com a glaive; ao ser ferido pela primeira vez,
# desfaz-se em fumaça rosa e reaparece atrás de Ren.
func _miragem(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 200.0:
				_walk_to(signf(dx) * 115.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.55
					spr.play_anim(_anim_attack(), true, 0.0)
					spr.pause()
		"windup":
			velocity.x = 0.0
			if t >= 0.55:
				telegraph_t = 0.0
				_hit_done = false
				velocity.x = facing * 240.0
				spr.play_anim(_anim_attack(), false, 1.3)
				Game.sfx("slash3", -8.0)
				load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 90.0, -90.0), {"dir": facing, "col": Color(1, 0.55, 0.75), "r": 150.0, "life": 0.25})
				state = "strike"
				t = 0.0
		"strike":
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * dt)
			if t < 0.3:
				_golpe(215.0, 120.0, -130.0)
			if t > 0.7:
				state = "chase"
				cd = randf_range(1.2, 1.8)
		"sumido":
			velocity.x = 0.0
			if t > 0.55:
				var pl := player()
				var nx: float = pl.global_position.x - pl.facing * 170.0 if pl else global_position.x
				global_position.x = nx
				face_player()
				spr.visible = true
				var tw := create_tween()
				spr.modulate.a = 0.0
				tw.tween_property(spr, "modulate:a", 1.0, 0.25)
				load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -90), {"col": Color(1, 0.5, 0.7), "r": 120.0, "life": 0.35})
				state = "windup"
				t = 0.1
				telegraph_t = 0.45
				spr.play_anim(_anim_attack(), true, 0.0)
				spr.pause()

func on_hurt() -> void:
	if kind == "miragem" and not _sumiu and hp > 0:
		_sumiu = true
		state = "sumido"
		t = 0.0
		telegraph_t = 0.0
		Game.sfx("whisper", -8.0)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -90), {"col": Color(1, 0.5, 0.7), "r": 140.0, "life": 0.4})
		var tw := create_tween()
		tw.tween_property(spr, "modulate:a", 0.0, 0.2)

# Guarda Real da Lua: estocada longa de yari (aviso claro); dá passo à frente no golpe.
func _guardalua(dt: float, dx: float, near: bool) -> void:
	match state:
		"patrol": _patrol(dt)
		"chase":
			if not near:
				state = "patrol"
				return
			if absf(dx) > 230.0:
				_walk_to(signf(dx) * 120.0, dt)
			else:
				face_player()
				_walk_to(0.0, dt)
				if cd <= 0.0:
					state = "windup"
					t = 0.0
					telegraph_t = 0.5
					spr.play_anim(_anim_attack(), true, 0.0)
					spr.pause()
		"windup":
			velocity.x = move_toward(velocity.x, -facing * 60.0, 900.0 * dt)
			if t >= 0.5:
				telegraph_t = 0.0
				_hit_done = false
				velocity.x = facing * 420.0
				spr.play_anim(_anim_attack(), false, 1.5)
				Game.sfx("slash2", -6.0)
				load("res://src/fx.gd").spawn(self, "thrust", Vector2(facing * 120.0, -100.0), {"dir": facing, "col": Color(0.8, 0.6, 1.0), "r": 170.0, "life": 0.22})
				state = "strike"
				t = 0.0
		"strike":
			velocity.x = move_toward(velocity.x, 0.0, 1300.0 * dt)
			if t < 0.25:
				_golpe(240.0, 60.0, -120.0)
			if t > 0.75:
				state = "chase"
				cd = randf_range(1.3, 2.0)

# Arqueiro da Corte: mantém distância e atira flechas violeta retas (defenda, pule ou agache);
# se Ren chega perto, salta para trás.
func _arqueiro(dt: float, dx: float, near: bool) -> void:
	var far := absf(dx) < 900.0
	match state:
		"patrol":
			_patrol(dt)
			if far and state == "patrol" and absf(dx) < 900.0:
				state = "chase"
		"chase":
			if not far:
				state = "patrol"
				return
			var want := 0.0
			if absf(dx) < 260.0 and is_on_floor() and cd < 1.0 and not _recuou:
				_recuou = true
				# salto para trás
				velocity = Vector2(-signf(dx) * 360.0, -520.0)
				Game.sfx("land", -12.0)
				cd = maxf(cd, 0.7)
			elif absf(dx) > 700.0:
				want = signf(dx) * 120.0
			elif absf(dx) < 420.0:
				want = -signf(dx) * 110.0
			if is_on_floor():
				_walk_to(want, dt)
			face_player()
			if cd <= 0.0 and is_on_floor():
				state = "mira"
				t = 0.0
				telegraph_t = 0.6
				velocity.x = 0.0
				spr.play_anim(_anim_attack(), true, 0.0)
				spr.pause()
		"mira":
			velocity.x = 0.0
			face_player()
			if t >= 0.6:
				telegraph_t = 0.0
				spr.play_anim(_anim_attack(), false, 1.6)
				if not avisou:
					avisou = true
					_flecha_aviso()
				else:
					shoot(global_position + Vector2(facing * 60.0, -100.0), Vector2(facing * 880.0, 0), {"kind": "flecha", "radius": 10.0, "dmg": 1, "life": 1.4, "col": Color(0.75, 0.5, 1.0), "absorbable": true})
				Game.sfx("slash1", -8.0)
				state = "pos"
				t = 0.0
				_recuou = false
		"pos":
			velocity.x = 0.0
			if t > 0.45:
				state = "chase"
				cd = randf_range(1.6, 2.4)

# 1ª flecha: crava no chão logo à frente de Ren (some depois de um instante). Não fere nem se ele correr para cima dela.
func _flecha_aviso() -> void:
	var p := player()
	var src := global_position + Vector2(facing * 60.0, -100.0)
	var lado := signf(global_position.x - p.global_position.x)
	var voo: float = clampf(absf(p.global_position.x - src.x) / 880.0, 0.1, 1.0)
	var x: float = p.global_position.x + lado * 95.0 + p.velocity.x * voo
	if (x - src.x) * facing < 40.0:
		x = src.x + facing * 40.0   # Ren colado no arqueiro: crava aos pés dele
	var y: float = p.global_position.y if p.is_on_floor() else level.ground_at(x)
	if y > level.GY + 50.0:
		y = level.GY
	shoot(src, (Vector2(x, y) - src).normalized() * 880.0, {"kind": "flecha", "radius": 10.0, "life": 1.6, "col": Color(0.75, 0.5, 1.0), "absorbable": true, "aviso": true})

# 1ª tocha: passa por cima da cabeça de Ren e cai atrás dele.
func _tocha_raspando(p: Node, src: Vector2) -> void:
	const G := 1400.0
	var px: float = p.global_position.x + p.velocity.x * 0.5
	var d: float = maxf(60.0, absf(px - src.x))
	var topo: float = p.global_position.y - 138.0 - 34.0   # rente à cabeça de Ren em pé
	var chao: float = p.global_position.y - 8.0
	# parábola que passa por (px, topo) e cai no chão ~110 px atrás dele
	var d2 := d + 110.0
	# y(s) = src.y + b*s + a*s², com s = distância horizontal; a = G / (2 vx²)
	var a: float = ((chao - src.y) / d2 - (topo - src.y) / d) / (d2 - d)
	var b: float = (topo - src.y) / d - a * d
	var vx: float = sqrt(G / (2.0 * a)) if a > 0.0 else 400.0
	shoot(src, Vector2(facing * vx, b * vx), {"grav": G, "kind": "ember", "radius": 14.0, "aviso": true})
	Game.sfx("power", -14.0)
