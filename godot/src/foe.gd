extends CharacterBody2D
# Base de inimigos e chefes: vida, dano, brilho de acerto, contato, morte.

signal defeated

var level: Node
var spr: AnimatedSprite2D
var mat: ShaderMaterial
var hp := 3
var hp_max := 3
var dead := false
var facing := -1
var contact := 0            # KOF (DEC-025): encostar não fere; só golpes ferem
var push_share := 0.5       # quanto do empurrão o jogador sofre (chefes são mais pesados)
var w := 60.0
var h := 130.0
var uses_gravity := true
var knock_mult := 1.0
var flash_t := 0.0
var display_name := ""
var is_boss := false
# postura (chefes): enche com golpes seguidos e aparos; cheia = atordoado (DEC-026)
var posture := 0.0
var posture_max := 140.0
var _posture_idle := 0.0
var broken_t := 0.0
var slow_t := 0.0            # Sino do Vazio (poder de Wu): câmera lenta
var no_push := false         # flutuando por cima de Ren (Kairen): sem empurrão
var encanto_t := 0.0         # Véu da Ilusão (poder de Shuyin): segue a miragem e esquece Ren
var isca: Node = null
var _jit_until := 0
# (v0.42) esmagamento e queda: último golpe levado
const IMP := preload("res://src/impacto.gd")
var _sq_ms := 0
var _sq_f := 0.0
var _sq_base := Vector2.ONE
var _ult_dir := 0
var _ult_forte := false
# (v0.43) fraquezas, brecha própria e golpe final
const FRAQ := preload("res://src/fraquezas.gd")
var quem := ""               # "baku", "xui"... (só chefes)
var brecha_t := 0.0          # brecha conquistada pelo jogador: dano x2,5
var fraq_cd := 0.0
var brecha_cd := 0.0
var finalizando := false
const GRAVITY := 2700.0

func setup_sprite(set_name: String, first_anim: String) -> void:
	spr = load("res://src/actor_sprite.gd").new()
	spr.setup(set_name)
	mat = ShaderMaterial.new()
	mat.shader = load("res://src/flash.gdshader")
	spr.material = mat
	add_child(spr)
	spr.play_anim(first_anim)
	spr.set_facing(facing)
	collision_layer = 8
	collision_mask = 1 | 4
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(w, h)
	cs.shape = rs
	cs.position = Vector2(0, -h / 2.0)
	add_child(cs)
	add_to_group("foes")
	if is_boss:
		quem = String(get_script().resource_path).get_file().get_basename().trim_prefix("boss_")

func hurt_rect() -> Rect2:
	return Rect2(global_position + Vector2(-w / 2.0, -h), Vector2(w, h))

func player() -> Node:
	return level.player if level else null

func face_player() -> void:
	var p := player()
	if p:
		facing = 1 if p.global_position.x > global_position.x else -1
		spr.set_facing(facing)

func dist_x() -> float:
	var p := player()
	return absf(p.global_position.x - global_position.x) if p else 9999.0

func damage_mult() -> float:
	return 1.0

func take_hit(dmg: int, dir: int, _kind: String) -> void:
	if dead or finalizando:
		return
	if damage_mult() <= 0.0:
		# imune (Baku no prólogo): a lâmina ricocheteia
		Game.sfx("clash", -4.0)
		load("res://src/fxsprite.gd").play(level, "aparo", global_position + Vector2(-dir * w * 0.4, -h * 0.55), {"scale_px": 1.4})
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -h - 10), {"txt": "IMUNE", "col": Color(0.85, 0.85, 0.9), "life": 0.6})
		return
	# postura quebrada: dano +50% (não acumula com o cansaço do chefe)
	var d := int(ceil(dmg * maxf(damage_mult(), maxf(1.5 if broken_t > 0.0 else 0.0, 2.5 if brecha_t > 0.0 else 0.0))))
	hp -= d
	flash_t = 0.12
	_jit_until = Time.get_ticks_msec() + 150
	_ult_dir = dir
	_ult_forte = dmg >= 3 or _kind in ["anti", "carga"]
	_esmaga(0.2 if _ult_forte else 0.1)
	add_posture(4.0 + 3.0 * dmg + (10.0 if _kind == "rasteira" else 0.0))
	if not is_boss:
		match _kind:
			"rasteira":
				stun_t = maxf(stun_t, 0.6)
				Game.sfx("land", -6.0)
			"anti":
				if uses_gravity:
					velocity.y = -700.0
					stun_t = maxf(stun_t, 0.5)
	# (v0.31) 4 sons de acerto sorteados + tom variando mais, para nunca soar igual
	var hs: String = ["hit1", "hit2", "hit3", "hit4"][randi() % 4]
	Game.sfx(hs, -5.0 if hs in ["hit3", "hit4"] else -3.0, 0.1)
	load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(randf_range(-20, 20), -h - 10), {"txt": str(d), "col": Color(1, 0.85, 0.5) if d < 3 else Color(1, 0.4, 0.2), "life": 0.6})
	if knock_mult > 0.0 and _kind != "anti" and _kind != "corrente":
		velocity.x = dir * 320.0 * knock_mult
		if uses_gravity and is_on_floor():
			velocity.y = -200.0 * knock_mult
	if hp <= 0:
		hp = 0
		if is_boss and FRAQ.FINAL.has(quem) and level.player.state != "dead":
			_golpe_final()
		else:
			die()
	else:
		on_hurt()

var stun_t := 0.0

# Corrente do Ferreiro (v0.28): inimigo comum é puxado e fica tonto; chefe só perde postura,
# a não ser na brecha dele (cada chefe sobrescreve _brecha_corrente). Devolve true se "abriu".
func chain_pull(_ren: Node, dir: int) -> bool:
	if dead:
		return false
	if not is_boss:
		stun_t = maxf(stun_t, 1.4)
		take_hit(1, dir, "corrente")
		return true
	if _brecha_corrente():
		return true
	add_posture(30.0)
	flash_t = 0.1
	load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -h - 20), {"txt": tr("SEM BRECHA"), "col": Color(0.8, 0.8, 0.85), "life": 0.6})
	return false

func _brecha_corrente() -> bool:
	return false

# chamado quando o Ren apara o golpe no instante exato
func parried() -> void:
	stun_t = 0.9
	velocity.x = -facing * 200.0

# escala normal do sprite, mesmo no meio do esmagamento
func escala_base() -> Vector2:
	return _sq_base if _sq_ms > 0 else spr.scale

func _esmaga(f: float) -> void:
	_sq_base = escala_base()
	_sq_f = f * (0.6 if is_boss else 1.0)   # chefe é mais pesado: amassa menos
	_sq_ms = Time.get_ticks_msec()

func on_hurt() -> void:
	pass

# abre a guarda do chefe por "dur" segundos (cada chefe sabe como ele fica aberto)
func _abre(_dur: float) -> void:
	pass

# quem o poder p derruba agora (Shin-Oni troca conforme o pecado)
func _fraco_a(p: String) -> bool:
	return FRAQ.DE.get(quem, "") == p or FRAQ.TAMBEM.get(quem, "") == p

# um poder acertou este chefe: se for a fraqueza dele, a guarda cai
func fraqueza(p: String) -> bool:
	if get("state") == "intro" or level.get("_arena_on") != true:
		return false   # antes da luta nenhum poder o alcança
	if not is_boss or dead or finalizando or fraq_cd > 0.0 or damage_mult() <= 0.0 or not _fraco_a(p):
		return false
	fraq_cd = 9.0
	hp = maxi(1, hp - maxi(1, int(round(hp_max * 0.08))))
	on_hurt()
	brecha_t = 2.8
	_abre(2.8)
	var cor: Color = Game.POWERS[p]["cor"]
	Game.flash(Color(cor.r, cor.g, cor.b, 0.45), 0.25)
	_festa(tr("FRAQUEZA!"), cor.lightened(0.35))
	level.toast(FRAQ.FALA.get(quem, ""))
	FRAQ.aprende(quem)
	return true

# o jogador achou a brecha própria deste chefe (rebater, quebrar o espelho, esquivar no limite...)
func ganha_brecha(txt: String, dur := 2.4) -> bool:
	if get("state") == "intro" or dead or finalizando or brecha_cd > 0.0 or damage_mult() <= 0.0:
		return false
	brecha_cd = 5.0
	brecha_t = dur
	_abre(dur)
	_festa(txt, Color(1, 0.85, 0.35))
	if not Game.seen("dica_brecha"):
		Game.mark("dica_brecha")
		level.toast("Você achou a brecha dele! Dano muito maior enquanto durar.")
	return true

func _festa(txt: String, cor: Color) -> void:
	telegraph_t = 0.0
	level.hitstop(0.14)
	level.shake(12.0)
	Game.sfx("clash", 0.0)
	Game.sfx("hit_big", -2.0)
	Game.vibra(50)
	var FX = load("res://src/fx.gd")
	FX.spawn(level, "ring", global_position + Vector2(0, -h * 0.55), {"col": cor, "r": 200.0, "life": 0.45})
	FX.spawn(level, "text", global_position + Vector2(0, -h - 34), {"txt": txt, "col": cor, "life": 1.3})

func _golpe_final() -> void:
	finalizando = true
	telegraph_t = 0.0
	velocity = Vector2.ZERO
	spr.pause()
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		s.queue_free()
	var g = load("res://src/golpe_final.gd").new()
	g.level = level
	g.foe = self
	g.ren = level.player
	g.info = FRAQ.FINAL[quem]
	level.add_child(g)

func add_posture(v: float) -> void:
	if not is_boss or dead or finalizando or broken_t > 0.0:
		return
	posture = minf(posture_max, posture + v)
	_posture_idle = 0.0
	if posture >= posture_max:
		_break_posture()

func _break_posture() -> void:
	posture = 0.0
	broken_t = 2.4
	stun_t = 2.4
	telegraph_t = 0.0
	velocity.x = 0.0
	Game.sfx("clash", 0.0)
	Game.sfx("sino", -2.0)
	level.hitstop(0.16)
	level.shake(12.0)
	var FX = load("res://src/fx.gd")
	FX.spawn(level, "ring", global_position + Vector2(0, -h * 0.6), {"col": Color(1, 0.8, 0.3), "r": 150.0, "life": 0.5})
	FX.spawn(level, "text", global_position + Vector2(0, -h - 30), {"txt": "POSTURA QUEBRADA!", "col": Color(1, 0.85, 0.35), "life": 1.2})
	level.toast("Ataque agora: dano +50%!")

func _process(_dt: float) -> void:
	if spr == null:
		return
	# tremida do corpo no impacto (estilo luta) e postura que se recupera com o tempo
	if Time.get_ticks_msec() < _jit_until and not dead:
		var amp := 5.0 if _ult_forte else 3.0
		spr.position.x = amp if (Time.get_ticks_msec() / 30) % 2 == 0 else -amp
	elif spr.position.x != 0.0 and not dead:
		spr.position.x = 0.0
	if _sq_ms > 0:
		var fq := IMP.fator(_sq_ms, _sq_f)
		spr.scale = _sq_base * fq
		if fq == Vector2.ONE:
			_sq_ms = 0
	# pose de aviso: o corpo inclina para trás enquanto prepara o golpe
	var lean := -float(facing) * 0.14 if telegraph_t > 0.0 and not dead else 0.0
	spr.skew = lerpf(spr.skew, lean, 0.25)

func die() -> void:
	dead = true
	remove_from_group("foes")
	if not is_boss and Game.has_item("anel") and player():
		player().gain_ki(12.0)
	Game.sfx("foe_die", -6.0)
	load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -h / 2.0), {"col": Color(1, 0.3, 0.2), "r": 90.0, "life": 0.4})
	var r := randf()
	var cura: float = Game.DIFICULDADES[Game.dif()]["cura"]
	if r < cura:
		level.spawn_pickup("cura", global_position + Vector2(0, -40))
	elif r < cura + 0.17:
		level.spawn_pickup("ki", global_position + Vector2(0, -40))
	var tw := create_tween()
	if uses_gravity and not is_boss:
		# (v0.42) o corpo cai, quica e rola em vez de só sumir no lugar
		load("res://src/queda.gd").criar(self, _ult_dir if _ult_dir != 0 else -facing, _ult_forte)
		spr.visible = false
		tw.tween_interval(0.4)
	else:
		tw.tween_property(spr, "modulate", Color(1, 0.3, 0.3, 0.0), 0.4)   # espírito: não tem corpo, se desfaz no ar
	tw.tween_callback(queue_free)
	defeated.emit()

func _physics_process(dt: float) -> void:
	if flash_t > 0.0:
		flash_t -= dt
	mat.set_shader_parameter("flash", 0.85 if flash_t > 0.0 else _telegraph())
	if dead:
		return
	if level == null or level.frozen or finalizando:
		return
	if uses_gravity and not is_boss and global_position.y > level.GY + 420.0:
		# (v0.43) caiu na água ou no abismo: sai da luta (antes ficava caindo para sempre e podia prender uma emboscada)
		Game.sfx("land", -8.0)
		load("res://src/fx.gd").spawn(level, "dust", Vector2(global_position.x, level.GY + 40.0), {"r": 80.0, "life": 0.5, "col": Color(0.7, 0.85, 0.95)})
		dead = true
		remove_from_group("foes")
		defeated.emit()
		queue_free()
		return
	brecha_t = maxf(0.0, brecha_t - dt)
	fraq_cd = maxf(0.0, fraq_cd - dt)
	brecha_cd = maxf(0.0, brecha_cd - dt)
	if broken_t > 0.0:
		broken_t -= dt
	elif is_boss and posture > 0.0:
		_posture_idle += dt
		if _posture_idle > 1.6:
			posture = maxf(0.0, posture - 14.0 * dt)
	if stun_t > 0.0:
		stun_t -= dt
		telegraph_t = 0.0
		velocity.x = move_toward(velocity.x, 0.0, 2000.0 * dt)
		if uses_gravity:
			velocity.y = minf(velocity.y + GRAVITY * dt, 1500.0)
		move_and_slide()
		spr.pause()
		if stun_t <= 0.0:
			spr.play()
		_push_bodies()
		return
	# câmera lenta do Sino do Vazio: o inimigo pensa, cai e anda a 35%
	var f := 1.0
	if slow_t > 0.0:
		slow_t -= dt
		f = 0.35
		spr.time_mult = 0.35
		spr.self_modulate = Color(0.75, 0.65, 1.0)
		if slow_t <= 0.0:
			spr.time_mult = 1.0
			spr.self_modulate = Color.WHITE
	if encanto_t > 0.0 and not is_boss:
		encanto_t -= dt
		telegraph_t = 0.0
		spr.modulate.a = maxf(spr.modulate.a, 0.85)   # (v0.32) Guarda da Miragem encantada no meio do sumiço não fica invisível
		if isca and is_instance_valid(isca):
			var dx: float = isca.global_position.x - global_position.x
			velocity.x = move_toward(velocity.x, (signf(dx) * 90.0 if absf(dx) > 50.0 else 0.0), 900.0 * dt)
			facing = 1 if dx > 0.0 else -1
			spr.set_facing(facing)
			spr.self_modulate = isca.get("tom") if isca.get("tom") != null else Color(1.0, 0.7, 0.85)
			if spr.has_anim("walk"):
				spr.play_anim("walk")
		else:
			encanto_t = 0.0
		if encanto_t <= 0.0:
			spr.self_modulate = Color.WHITE
	else:
		ai(dt * f)
	if uses_gravity:
		velocity.y = minf(velocity.y + GRAVITY * dt * f, 1500.0)
	if f < 1.0:
		velocity *= f
		move_and_slide()
		velocity /= f
	else:
		move_and_slide()
	_push_bodies()

# Caixas de empurrão (estilo KOF): corpos não se atravessam, mas encostar não causa dano.
# O rolamento passa por baixo do inimigo; pulos passam por cima.
func _push_bodies() -> void:
	var p := player()
	if p == null or dead or not uses_gravity or no_push:
		return
	if p.state in ["roll", "dead"] or p.locked:
		return
	if absf(global_position.y - p.global_position.y) > 60.0:
		return
	var dx: float = p.global_position.x - global_position.x
	var ov: float = (w * 0.5 + p.W * 0.5 - 8.0) - absf(dx)
	if ov <= 0.0:
		return
	var dir: float = signf(dx) if absf(dx) > 1.0 else float(-p.facing)
	var mp: float = ov * push_share
	var motion := Vector2(dir * mp, 0.0)
	if p.test_move(p.global_transform.translated(Vector2(0, -2)), motion):
		mp = 0.0
	else:
		p.global_position.x += dir * mp
	var mf: float = ov - mp
	if mf > 0.0 and not test_move(global_transform.translated(Vector2(0, -2)), Vector2(-dir * mf, 0.0)):
		global_position.x -= dir * mf

var telegraph_t := 0.0
func _telegraph() -> float:
	if telegraph_t <= 0.0:
		mat.set_shader_parameter("flash_color", Color(1, 1, 1))
		return 0.0
	mat.set_shader_parameter("flash_color", Color(1, 0.15, 0.1))
	return 0.25 + 0.25 * sin(Time.get_ticks_msec() * 0.03)

func ai(_dt: float) -> void:
	pass

func hit_player(rect: Rect2, dmg: int) -> void:
	var p := player()
	if p and rect.intersects(p.hurt_rect()):
		p.take_damage(dmg, global_position.x, self)

func shoot(pos: Vector2, vel: Vector2, opts := {}) -> Node:
	var s = load("res://src/shot.gd").new()
	s.position = pos
	s.vel = vel
	for k in opts:
		s.set(k, opts[k])
	s.level = level
	level.add_child(s)
	return s


# Morte de chefe: câmera lenta, explosões pelo corpo, o selo reabsorve o demônio
# (rastro de luz) e o corpo se desfaz em brasas. Vaga para cutscene futura: "fim_<chefe>".
func boss_death_sequence(col: Color) -> void:
	dead = true
	remove_from_group("foes")
	telegraph_t = 0.0
	velocity = Vector2.ZERO
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		s.queue_free()
	Game.stop_music()
	var quem := String(get_script().resource_path).get_file().get_basename().trim_prefix("boss_")
	Game.sfx_voz(quem, "death", "boss_death", 0.0)
	Game.vibra(180)
	Game.flash(Color(1, 1, 1, 0.9), 0.5)
	Engine.time_scale = 0.35
	level.shake(18.0)
	spr.pause()
	var base := spr.position
	var FS = load("res://src/fxsprite.gd")
	for i in range(8):
		spr.position = base + Vector2(randf_range(-6, 6), randf_range(-3, 3))
		flash_t = 0.07 if i % 2 == 0 else 0.0
		FS.play(level, "aparo" if i % 2 == 0 else "acerto", global_position + Vector2(randf_range(-w * 0.6, w * 0.6), randf_range(-h, -20)), {"scale_px": 2.6, "tint": col.lightened(0.3)})
		Game.sfx("hit_big", -4.0)
		await get_tree().create_timer(0.14, true, false, true).timeout
	Engine.time_scale = 1.0
	spr.position = base
	FS.play(level, "choque", global_position, {"scale_px": 3.4, "tint": col.lightened(0.4)})
	level.shake(22.0)
	Game.sfx("impact", 0.0)
	# o corpo se desfaz
	var dm := ShaderMaterial.new()
	dm.shader = load("res://src/dissolve.gdshader")
	dm.set_shader_parameter("edge_color", col)
	spr.material = dm
	var embers := CPUParticles2D.new()
	embers.amount = 70
	embers.lifetime = 1.6
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(w * 0.6, h * 0.5)
	embers.position = Vector2(0, -h * 0.5)
	embers.direction = Vector2(0, -1)
	embers.spread = 30
	embers.gravity = Vector2(0, -120)
	embers.initial_velocity_min = 40
	embers.initial_velocity_max = 140
	embers.scale_amount_min = 3
	embers.scale_amount_max = 7
	embers.color = col
	embers.z_index = 21
	add_child(embers)
	var tw := create_tween()
	tw.tween_method(func(v): dm.set_shader_parameter("progress", v), 0.0, 1.15, 2.2)
	await get_tree().create_timer(0.9).timeout
	# a essência volta para o selo
	load("res://src/fx.gd").spawn(level, "streak", global_position + Vector2(0, -h * 0.6), {"r": -PI / 2.0, "col": col, "life": 1.4})
	Game.sfx("chains", -2.0)
	await tw.finished
	embers.emitting = false
	await get_tree().create_timer(0.8).timeout
	defeated.emit()
