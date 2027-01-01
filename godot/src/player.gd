extends CharacterBody2D
# Ren Arashi — sprite oficial (PixelLab, DEC-017), combo de 3 golpes, poder equipável
# que troca a roupa (estilo Mega Man), agachar, pulo variável, dano e morte.

signal died
signal hp_changed

const SPEED := 430.0
const JUMP_V := -1160.0
const GRAVITY := 2700.0
const FALL_MAX := 1500.0
const W := 44.0
const H_STAND := 138.0
const H_CROUCH := 86.0

var ctl: Node
var level: Node
var spr: AnimatedSprite2D
var mat: ShaderMaterial
var hp := 10
var ki := 40.0
var charm_t := 0.0            # encanto de Shuyin: esquerda e direita trocadas (nunca o pulo)
var veu := false              # (v0.43) véu de luz: segura o próximo golpe (Colar Protetor / Família do Escudo)
var _sem_apanhar := 0.0
var _plunge := false          # Queda do Monarca (poder de Seiran)
var _plunge_t := 0.0
var facing := 1
var state := "normal"        # normal | attack | hurt | dash | dead
var locked := false          # diálogo / cena
var combo := 0
var atk_t := 0.0
var atk_len := 0.3
var atk_from := 0.06
var atk_to := 0.16
var atk_dmg := 1
var atk_kind := "stand"      # stand | low | air
var atk_reach := 150.0
var atk_lunge := 0.0
var queued := false
var queued_k := "S"   # próximo golpe da fila: S = espada, K = chute
var seq: Array = []     # últimas entradas da sequência (para os combos misturados)
var kchain := 0
var combo_window := 0.0
var hit_done := {}
var invuln := 0.0
var hurt_t := 0.0
var dash_t := 0.0
var air_jumps := 0
var crouching := false
var coyote := 0.0
var jump_buf := 0.0
var jade_t := 0.0
var jade_heals := 0
var revived := false
var step_t := 0.0
var was_floor := true
var drop_t := 0.0
var guarding := false
var _last_guard_tap := -10.0
var roll_buf := 0.0   # (v0.41) esquiva pedida no fim de um golpe, tombo ou queda: sai assim que der
var roll_t := 0.0
# (v0.32) invencibilidade fixa, no espírito do Mega Man (DEC-035): o jogador aprende o tempo e confia nele.
# Esquiva: intocável do primeiro ao último instante do rolamento, nem mais nem menos (o corpo fica azulado).
# Dano: tempo fixo piscando; o pisca acelera no final para avisar que vai acabar.
const INV_ESQUIVA := 0.40
const INV_ESQUIVA_NEVOA := 0.55   # Sandálias da Névoa: o rolamento inteiro dura mais
const INV_DANO := 1.10
const INV_DANO_MANTO := 1.80      # Manto do Reflexo
const PISCA_FIM := 0.35
var roll_dur := INV_ESQUIVA
var _azul := false
var _pisca := false               # só pisca depois de levar dano (ou voltar da queda), não no aparo/defesa
var roll_dir := 1
# (v0.33) ARRANQUE: disparo curto para a frente, no chão e uma vez no ar. É mobilidade, não defesa:
# não deixa o Ren intocável (quem faz isso é o rolamento, DEC-035/036).
const ARR_TEMPO := 0.18
const ARR_VEL := 1080.0
const ARR_ESPERA := 0.40
var arr_t := 0.0
var arr_cd := 0.0
var arr_ar := 1               # arranques no ar que ainda restam
var _fogo_ja := {}
var arr_buf := 0.0
var impulso := false          # pulou no meio do arranque: leva a velocidade para o ar
var levou_dano := false       # para a conquista "Intocável" (zerado quando a luta com o chefe começa)
var guard_t := 0.0
var tired_t := 0.0
var _dodged := false
var carmesim := false
var carmesim_t := 0.0        # < 0 = sem limite (cena roteirizada)
var _shape: RectangleShape2D
var _cshape: CollisionShape2D
var _aura: CPUParticles2D
# contador de golpes (estilo KOF) e golpe carregado (segurar ATAQUE)
var hit_count := 0
var hit_count_t := 0.0
var charge_t := 0.0
var _charge_lvl := 0
var _carga_cheia := false
var _jade_fx: Node2D
var slow_t := 0.0             # névoa da apatia (Wu): Ren fica lento
const IMP := preload("res://src/impacto.gd")
var _sq_ms := 0               # (v0.42) esmagamento ao levar golpe
var _sq_f := 0.0
var _rst_n := 0               # (v0.42) cópias do rastro já soltas neste golpe (no máximo 3)
var chain_t := 0.0            # Corrente do Ferreiro: tempo firmando os pés

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	floor_snap_length = 12.0
	_cshape = CollisionShape2D.new()
	_shape = RectangleShape2D.new()
	_shape.size = Vector2(W, H_STAND)
	_cshape.shape = _shape
	_cshape.position = Vector2(0, -H_STAND / 2.0)
	add_child(_cshape)
	spr = load("res://src/actor_sprite.gd").new()
	spr.setup("ren")
	mat = ShaderMaterial.new()
	mat.shader = load("res://src/outfit.gdshader")
	spr.material = mat
	add_child(spr)
	spr.play_anim("idle")
	_aura = CPUParticles2D.new()
	_aura.amount = 18
	_aura.lifetime = 0.9
	_aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_aura.emission_rect_extents = Vector2(26, 60)
	_aura.position = Vector2(0, -70)
	_aura.direction = Vector2(0, -1)
	_aura.spread = 20
	_aura.gravity = Vector2(0, -60)
	_aura.initial_velocity_min = 20
	_aura.initial_velocity_max = 60
	_aura.scale_amount_min = 3
	_aura.scale_amount_max = 5
	_aura.emitting = false
	_aura.show_behind_parent = true
	add_child(_aura)
	add_to_group("player")
	hp = Game.hp_max()
	apply_outfit()

# Poder equipado NÃO muda a cor da roupa (pedido do dono): aparece como aura discreta
# + um elemento: Fúria = mão em chamas; Jade = três contas de jade orbitando.
var _hand_fire: CPUParticles2D
var _orb_t := 0.0

func apply_outfit() -> void:
	var p: String = Game.data["equipado"]
	var info: Dictionary = Game.POWERS[p]
	mat.set_shader_parameter("amount", 0.0)
	mat.set_shader_parameter("cloth", 0.0)
	_aura.amount = 10
	_aura.scale_amount_min = 2
	_aura.scale_amount_max = 3
	_aura.emission_rect_extents = Vector2(30, 70)
	_aura.emitting = p != "" or carmesim
	_aura.color = Color(info["cor"].r, info["cor"].g, info["cor"].b, 0.45)
	if carmesim:
		_aura.amount = 26
		_aura.scale_amount_min = 3
		_aura.scale_amount_max = 6
		_aura.color = Color(1.0, 0.12, 0.18, 0.6)
	if _hand_fire == null:
		# (v0.14) Fúria equipada: brasas sobem do chão em volta do corpo, como calor de forja.
		# Nada de fogo preso na mão (ficava estranho); o fogo aparece no corte (ver _furia_trail).
		_hand_fire = CPUParticles2D.new()
		_hand_fire.amount = 16
		_hand_fire.lifetime = 0.9
		_hand_fire.local_coords = false
		_hand_fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_hand_fire.emission_rect_extents = Vector2(34, 4)
		_hand_fire.direction = Vector2(0, -1)
		_hand_fire.spread = 25
		_hand_fire.gravity = Vector2(0, -120)
		_hand_fire.initial_velocity_min = 30
		_hand_fire.initial_velocity_max = 90
		_hand_fire.scale_amount_min = 2
		_hand_fire.scale_amount_max = 4
		var g := Gradient.new()
		g.set_color(0, Color(1, 0.95, 0.6, 1))
		g.add_point(0.4, Color(1, 0.5, 0.1, 0.9))
		g.set_color(g.get_point_count() - 1, Color(0.6, 0.05, 0.05, 0))
		_hand_fire.color_ramp = g
		_hand_fire.z_index = 1
		add_child(_hand_fire)
	_hand_fire.emitting = p == "furia"
	queue_redraw()

func _process(dt: float) -> void:
	if carmesim and carmesim_t > 0.0 and not locked:
		carmesim_t -= dt
		if carmesim_t <= 0.0:
			set_carmesim(false, 0.0, true)
	if _hand_fire and _hand_fire.emitting:
		_hand_fire.position = Vector2(0, -6)
	if Game.data["equipado"] in ["jade", "vazio", "coleta", "reflexo", "ilusao", "aereo", "corrente"]:
		_orb_t += dt
		queue_redraw()
	if spr:
		spr.self_modulate = Color(0.78, 0.68, 1.0) if slow_t > 0.0 else Color.WHITE

# Ruptura (DEC-022): enche jogando bem — aparo, esquiva no limite, combo completo.
# Quase nada sozinha; levar dano tira. O Sino do Templo acelera os ganhos.
func gain_ki(v: float) -> void:
	if v > 0.0 and Game.has_item("sino"):
		v *= 1.5
	ki = clampf(ki + v, 0.0, 100.0)

func dmg_bonus() -> int:
	return (1 if Game.has_item("coracao") and hp <= 3 else 0) + (2 if carmesim else 0)

func speed() -> float:
	return SPEED * (1.2 if carmesim else 1.0) * (0.5 if slow_t > 0.0 else 1.0)

# névoa da apatia: o Incensário da Apatia deixa Ren imune
func apply_slow(t: float) -> void:
	if Game.has_item("incensario"):
		return
	slow_t = maxf(slow_t, t)

# ---------------- Forma Carmesim ----------------
func set_carmesim(on: bool, dur := 12.0, tire := false) -> void:
	if on == carmesim:
		if on:
			carmesim_t = dur
		return
	carmesim = on
	carmesim_t = dur if on else 0.0
	var an: String = spr.animation
	var fr: int = spr.frame
	spr.setup("ren_carmesim" if on else "ren")
	spr.play_anim(an if spr.has_anim(an) else "idle", true)
	if spr.animation == an:
		spr.frame = mini(fr, spr.sprite_frames.get_frame_count(an) - 1)
	spr.set_facing(facing)
	if tire and not on and state in ["normal", "attack"]:
		# o preço do sangue carmesim: Ren fica ofegante e exposto por um instante
		state = "tired"
		tired_t = 1.5
		guarding = false
		_set_crouch(false)
		spr.play_anim("tired" if spr.has_anim("tired") else "crouch", true)
		level.toast("O sangue carmesim cobra seu preço...")
	Game.flash(Color(1, 0.1, 0.15, 0.7) if on else Color(1, 1, 1, 0.5), 0.35)
	load("res://src/fx.gd").spawn(self, "ring", Vector2(0, -80), {"col": Color(1, 0.15, 0.2) if on else Color(1, 0.95, 0.8), "r": 130.0, "life": 0.5})
	apply_outfit()

func hurt_rect() -> Rect2:
	var h := H_CROUCH if crouching else H_STAND
	return Rect2(global_position + Vector2(-W / 2.0, -h), Vector2(W, h))

func attack_rect() -> Rect2:
	var reach := atk_reach
	var x0 := 6.0 if facing > 0 else -6.0 - reach
	match atk_kind:
		"low": return Rect2(global_position + Vector2(x0, -84), Vector2(reach, 80))
		"anti": return Rect2(global_position + Vector2(-30.0 if facing > 0 else -reach + 30.0, -300), Vector2(reach, 290))
		"carga": return Rect2(global_position + Vector2(x0, -190), Vector2(reach, 185))
		"air", "kick_air": return Rect2(global_position + Vector2(x0, -165), Vector2(reach, 160))
		"kick", "trovao", "investida": return Rect2(global_position + Vector2(x0, -160), Vector2(reach, 130))
		"ascendente": return Rect2(global_position + Vector2(x0, -260), Vector2(reach, 250))
		"giratoria": return Rect2(global_position + Vector2(x0, -180), Vector2(reach, 170))
	if combo == 2:
		return Rect2(global_position + Vector2(x0, -210), Vector2(reach, 200))
	return Rect2(global_position + Vector2(x0, -150), Vector2(reach, 128))

# ---------------- entrada ----------------
func _inp(k: String):
	if locked or ctl == null or state == "dead":
		return 0.0 if k == "move" else false
	var v = ctl.get(k)
	if k == "move" and charm_t > 0.0:
		return -v
	return v

# encanto (lanternas do desejo e Shuyin): troca esquerda e direita por alguns segundos
func apply_charm(t: float) -> void:
	if state == "dead":
		return
	if Game.has_item("manto_ocultador"):
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -170), {"txt": "IMUNE", "col": Color(1, 0.75, 0.85), "life": 0.6})
		return
	if charm_t <= 0.0:
		Game.sfx("whisper", -4.0)
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -175), {"txt": "ENCANTO!", "col": Color(1, 0.5, 0.7), "life": 1.0})
		if not Game.seen("dica_encanto"):
			Game.mark("dica_encanto")
			level.toast("Encantado: esquerda e direita trocadas por alguns segundos!")
	charm_t = maxf(charm_t, t)
	queue_redraw()

var _suspenso := 0.0
func pode_arrancar() -> bool:
	# aprende no Vale das Torii: o prólogo já ensina coisas demais
	return level != null and not (level.level_id in ["masmorra", "ferreiros"])

func _start_arranque(dir: float) -> void:
	if state == "attack":
		queued = false
		combo = 0
		kchain = 0
	state = "arranque"
	arr_t = ARR_TEMPO
	arr_cd = ARR_ESPERA
	arr_buf = 0.0
	if not is_on_floor():
		arr_ar -= 1
	_fogo_ja = {}
	guarding = false
	impulso = false
	spr.position.y = 0.0
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		spr.set_facing(facing)
	_set_crouch(false)
	velocity = Vector2(facing * ARR_VEL, 0.0)
	spr.play_anim("arranque" if spr.has_anim("arranque") else "run", true, 1.0)
	Game.sfx("esquiva", -4.0, 0.12)
	if is_on_floor():
		load("res://src/fx.gd").spawn(level, "dust", global_position + Vector2(-facing * 20.0, 0), {"r": 70.0, "life": 0.35})

# rastro do arranque: cópias do quadro atual que somem depressa
func _rastro(cor := Color(1.0, 0.25, 0.2, 0.5), desvio := Vector2.ZERO, dura := 0.22) -> void:
	var g := Sprite2D.new()
	g.texture = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	g.centered = false
	g.offset = spr.offset
	g.flip_h = spr.flip_h
	g.position = spr.global_position + desvio
	g.modulate = cor if not carmesim else Color(1.0, 0.1, 0.15, 0.65)
	g.z_index = -1
	level.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, dura)
	tw.tween_callback(g.queue_free)

func _physics_process(dt: float) -> void:
	arr_cd = maxf(0.0, arr_cd - dt)
	arr_buf = 0.12 if (_inp("dash_pressed") and pode_arrancar()) else maxf(0.0, arr_buf - dt)
	# esquiva: tocar DEFESA duas vezes rápido = rolamento. O toque fica guardado 0,15 s (como o pulo e o arranque).
	# Durante o próprio rolamento os toques não contam: emendar um no outro deixaria Ren intocável para sempre.
	roll_buf = maxf(0.0, roll_buf - dt)
	if _inp("guard_pressed") and state != "roll" and state != "dead":
		var agora := Time.get_ticks_msec() / 1000.0
		if agora - _last_guard_tap < 0.32:
			roll_buf = 0.15
			_last_guard_tap = -10.0
		else:
			_last_guard_tap = agora
	invuln = maxf(0.0, invuln - dt)
	_blink()
	slow_t = maxf(0.0, slow_t - dt)
	if charm_t > 0.0:
		charm_t = maxf(0.0, charm_t - dt)
		queue_redraw()
	if _plunge:
		_plunge_t += dt
		if _plunge_t > 2.5:
			_plunge = false
	if hit_count > 0:
		hit_count_t -= dt
		if hit_count_t <= 0.0:
			hit_count = 0
	combo_window = maxf(0.0, combo_window - dt)
	drop_t = maxf(0.0, drop_t - dt)
	set_collision_mask_value(3, drop_t <= 0.0)
	if not carmesim:
		gain_ki(1.0 * dt)
	if Game.has_item("colar_protetor") and not veu and state != "dead":
		_sem_apanhar += dt
		if _sem_apanhar >= 9.0:
			veu = true
			Game.sfx("powerup", -14.0)
	if veu or _veu_desenhado:
		_veu_desenhado = veu
		queue_redraw()
	if jade_t > 0.0:
		jade_t -= dt
		queue_redraw()
		if jade_t <= 0.0:
			queue_redraw()
	var on_floor := is_on_floor()
	if on_floor:
		coyote = 0.1
		arr_ar = 2 if Game.familia_ativa("vento") else 1
		if velocity.y >= 0.0:
			impulso = false
		air_jumps = (1 if Game.has_item("pena") else 0)
		if _plunge and _plunge_t > 0.2:
			_plunge_land()
	else:
		coyote -= dt
	if _inp("jump_pressed"):
		jump_buf = 0.12
	else:
		jump_buf -= dt
	match state:
		"dead":
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * dt)
			velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
			move_and_slide()
			return
		"hurt":
			hurt_t -= dt
			velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * dt)
			move_and_slide()
			spr.play_anim("hurt")
			if hurt_t <= 0.0:
				state = "normal"
			_blink()
			return
		"chain":
			# Corrente do Ferreiro: Ren firma os pés enquanto a corrente vai e volta
			chain_t -= dt
			velocity.x = move_toward(velocity.x, 0.0, 2600.0 * dt)
			velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
			move_and_slide()
			if chain_t <= 0.0:
				state = "normal"
			return
		"tired":
			tired_t -= dt
			velocity.x = move_toward(velocity.x, 0.0, 2000.0 * dt)
			velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
			move_and_slide()
			if tired_t <= 0.0:
				state = "normal"
			_blink()
			return
		"roll":
			roll_t -= dt
			velocity.x = roll_dir * 640.0 * (0.4 + 0.6 * clampf(roll_t / roll_dur, 0.0, 1.0)) * (0.7 if slow_t > 0.0 else 1.0)
			velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
			move_and_slide()
			spr.play_anim("roll" if spr.has_anim("roll") else "crouch")
			if roll_t <= 0.0:
				state = "normal"
				_set_crouch(false)
				if not _can_stand():
					_set_crouch(true)
			return
		"arranque":
			arr_t -= dt
			velocity = Vector2(facing * ARR_VEL * (0.6 if slow_t > 0.0 else 1.0), 0.0 if not on_floor else 60.0)
			move_and_slide()
			if Engine.get_physics_frames() % 2 == 0:
				_rastro()
			if Game.has_item("sandalia") and Engine.get_physics_frames() % 3 == 0:
				var fg = load("res://src/fogo_rastro.gd").new()
				fg.level = level
				fg.ja = _fogo_ja
				fg.position = global_position
				fg.z_index = 2
				level.add_child(fg)
			was_floor = is_on_floor()
			if _inp("attack_pressed"):
				# espada no meio do arranque: estocada com o embalo
				state = "normal"
				combo = 2
				combo_window = 0.2
				seq.clear()
				_press("S", is_on_floor())
				return
			if _inp("kick_pressed"):
				state = "normal"
				_press("K", is_on_floor())
				return
			if jump_buf > 0.0 and coyote > 0.0:
				state = "normal"
				_jump()
				impulso = true
				return
			if arr_t <= 0.0 or is_on_wall():
				state = "normal"
				velocity.x = facing * speed()
			return
		"dash":
			dash_t -= dt
			velocity = Vector2(facing * 1150.0, 0.0)
			move_and_slide()
			_hit_check(4 + dmg_bonus(), Rect2(global_position + Vector2(-70, -150), Vector2(140, 150)), "furia")
			if Engine.get_physics_frames() % 2 == 0:
				var f = load("res://src/fx.gd").spawn(level, "aura", global_position + Vector2(0, -70), {"col": Color(1, 0.4, 0.05), "r": 70.0, "life": 0.3})
			if dash_t <= 0.0:
				state = "normal"
				velocity.x = facing * 300.0
			return
	var dir: float = _inp("move")
	# arranque: no chão ou no ar; também corta o fim de um golpe
	if arr_buf > 0.0 and arr_cd <= 0.0 and (on_floor or arr_ar > 0) and not _plunge and _can_stand() and (state == "normal" or (state == "attack" and atk_t > atk_to)):
		_start_arranque(dir)
		return
	if roll_buf > 0.0 and is_on_floor() and state == "normal" and not _plunge:
		roll_buf = 0.0
		_start_roll(dir)
		return
	# defesa: segurar DEFESA no chão
	if _inp("guard_down") and is_on_floor() and state == "normal":
		if not guarding:
			guarding = true
			guard_t = 0.0
			_set_crouch(false)
			spr.play_anim("guard", true, 1.6)
		guard_t += dt
		if dir != 0.0 and guard_t < 0.05:
			facing = 1 if dir > 0.0 else -1
			spr.set_facing(facing)
		# anda devagar defendendo, sem virar de costas (recuar mantém a guarda)
		velocity.x = move_toward(velocity.x, dir * speed() * 0.45, 2400.0 * dt)
		velocity.y = minf(velocity.y + GRAVITY * dt, FALL_MAX)
		move_and_slide()
		spr.position.y = -absf(sin(Time.get_ticks_msec() * 0.012)) * 3.0 if absf(velocity.x) > 30.0 else 0.0
		_blink()
		return
	guarding = false
	spr.position.y = 0.0
	# agachar
	var want_crouch: bool = _inp("crouch_down") and on_floor
	if want_crouch:
		_set_crouch(true)
	elif crouching and _can_stand():
		_set_crouch(false)
	# ataque
	if _inp("attack_pressed"):
		if level and level.try_interact():
			pass
		elif state == "attack":
			queued = true
			queued_k = "S"
		elif _inp("up_down") and on_floor and not crouching:
			_start_special("anti")
		else:
			_press("S", on_floor)
	if _inp("kick_pressed"):
		if state == "attack":
			queued = true
			queued_k = "K"
		else:
			_press("K", on_floor)
	# golpe carregado: depois do corte, continuar segurando ATAQUE acumula força (estilo Mega Man)
	if _inp("attack_down") and state == "normal":
		charge_t += dt * (2.0 if Game.familia_ativa("brasa") else 1.0)
		_charge_fx()
	elif state == "normal" and not _inp("attack_down") and charge_t > 0.0:
		if charge_t >= 0.45:
			_start_special("carga")
		charge_t = 0.0
		_charge_lvl = 0
		mat.set_shader_parameter("flash", 0.0)
	elif state != "normal" and state != "attack" and charge_t > 0.0:
		charge_t = 0.0
		_charge_lvl = 0
		mat.set_shader_parameter("flash", 0.0)
	if _inp("power_pressed"):
		_use_power()
	if state == "attack":
		atk_t += dt
		var mult := 0.0 if on_floor and atk_kind != "air" else 0.8
		if atk_lunge > 0.0 and atk_t < atk_from + 0.06 and on_floor:
			velocity.x = facing * atk_lunge
		else:
			velocity.x = move_toward(velocity.x, dir * speed() * mult * (1.45 if impulso else 1.0), 3000.0 * dt)
		if atk_t < atk_from:
			_rst_n = 0
		elif atk_t <= atk_to + 0.05 and _rst_n < 3 and Engine.get_physics_frames() % 2 == 0:
			_rst_n += 1
			_rastro(Color(1.0, 0.42, 0.34, 0.42), Vector2(-facing * 9.0 * _rst_n, 0), 0.16)
		if atk_t >= atk_from and atk_t <= atk_to:
			_hit_check(atk_dmg, attack_rect(), "chute" if atk_kind in ["kick", "kick_air", "trovao", "ascendente"] else "katana")
			if atk_kind == "giratoria":
				# Lâmina Giratória: o corte gira e acerta dos dois lados
				facing = -facing
				_hit_check(atk_dmg, attack_rect(), "katana")
				facing = -facing
		if atk_t >= atk_len:
			state = "normal"
			combo_window = 0.25
			if atk_kind in ["anti", "carga", "giratoria", "ascendente", "investida", "trovao"]:
				queued = false
				combo = 0
				kchain = 0
				seq.clear()
			elif queued:
				queued = false
				_press(queued_k, is_on_floor())
			else:
				queued = false
	else:
		if dir != 0.0:
			facing = 1 if dir > 0.0 else -1
			spr.set_facing(facing)
		var sp := speed() * (0.4 if crouching else (0.65 if charge_t > 0.2 else 1.0)) * (1.45 if impulso and not on_floor else 1.0)
		velocity.x = move_toward(velocity.x, dir * sp, 3400.0 * dt)
	# pulo
	if jump_buf > 0.0 and not crouching and state != "attack":
		if coyote > 0.0:
			_jump()
		elif air_jumps > 0:
			air_jumps -= 1
			_jump()
			load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -10), {"col": Color(0.6, 0.55, 0.8), "r": 60.0, "life": 0.3})
	elif jump_buf > 0.0 and crouching and on_floor and _on_platform():
		drop_t = 0.25
		jump_buf = 0.0
		position.y += 4
	if not _inp("jump_down") and velocity.y < -300.0 and not _plunge:
		velocity.y = -300.0
	var leve: bool = level.brinca != null and not _plunge and level.brinca.pesa_menos(global_position.x)
	velocity.y = minf(velocity.y + GRAVITY * dt * (0.5 if leve else 1.0), FALL_MAX * (0.5 if leve else 1.0))
	if Game.has_item("manto_alado") and not on_floor and not _plunge and velocity.y > 0.0:
		# (v0.43) Manto Alado: plana segurando PULAR; o golpe no ar o segura no lugar
		if state == "attack" and _suspenso < 1.0:
			_suspenso += dt   # um segundo por salto: suspende, mas não voa
			velocity.y = minf(velocity.y, 60.0)
		elif _inp("jump_down"):
			velocity.y = minf(velocity.y, 210.0)
	move_and_slide()
	if is_on_floor():
		_suspenso = 0.0
	if is_on_floor() and not was_floor:
		Game.sfx("land", -10.0)
		load("res://src/fx.gd").spawn(level, "dust", global_position, {"r": 60.0, "life": 0.35})
	was_floor = is_on_floor()
	_animate(dt)
	_blink()

func _start_roll(dir: float) -> void:
	state = "roll"
	_dodged = false
	roll_dur = INV_ESQUIVA_NEVOA if Game.has_item("sandalia_nevoa") else INV_ESQUIVA
	roll_t = roll_dur
	guarding = false
	spr.position.y = 0.0
	roll_dir = int(signf(dir)) if dir != 0.0 else facing
	if dir != 0.0:
		facing = roll_dir
		spr.set_facing(facing)
	_set_crouch(true)
	spr.play_anim("roll" if spr.has_anim("roll") else "crouch", true, 1.6 * INV_ESQUIVA / roll_dur)
	Game.sfx("jump", -6.0, 0.15)
	load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 0.9})

func _jump() -> void:
	velocity.y = JUMP_V
	coyote = 0.0
	jump_buf = 0.0
	Game.sfx("jump", -8.0)

func _on_platform() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var o := c.get_collider()
		if o is CollisionObject2D and o.collision_layer & 4:
			return true
	return false

func _set_crouch(v: bool) -> void:
	if v == crouching:
		return
	crouching = v
	var h := H_CROUCH if v else H_STAND
	_shape.size = Vector2(W, h)
	_cshape.position = Vector2(0, -h / 2.0)

func _can_stand() -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(W - 4.0, H_STAND - 6.0)
	q.shape = r
	q.collision_mask = 1
	q.transform = Transform2D(0.0, global_position + Vector2(0, -H_STAND / 2.0 - 2.0))
	q.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()

# Combo de 5 golpes no chão: corte, corte ascendente, estocada, corte rápido, golpe final.
# [animação, velocidade, duração, início do acerto, fim do acerto, dano, alcance, avanço]
const COMBO := [
	["attack", 1.3, 0.27, 0.05, 0.15, 1, 150.0, 0.0],
	["rising", 1.2, 0.26, 0.06, 0.18, 1, 140.0, 120.0],
	["thrust", 1.3, 0.30, 0.07, 0.20, 1, 205.0, 420.0],
	["attack", 1.7, 0.22, 0.04, 0.13, 1, 150.0, 0.0],
	["finisher", 1.0, 0.46, 0.24, 0.36, 3, 190.0, 260.0],
]

# ---------------- chutes e combos misturados (DEC-027) ----------------
# Toques em ESPADA e CHUTE formam sequências. Três entradas certas viram um golpe especial:
#   espada-chute-espada  = Lâmina Giratória (corta dos dois lados)
#   espada-espada-chute  = Chute Ascendente (joga o inimigo para cima)
#   chute-chute-espada   = Investida do Ferreiro (avanço longo que derruba)
#   chute-espada-chute   = Pisão do Trovão (chute voador com onda no chão)
const MIXES := {"SKS": "giratoria", "SSK": "ascendente", "KKS": "investida", "KSK": "trovao"}
const MIX_NOME := {"giratoria": "Lâmina Giratória!", "ascendente": "Chute Ascendente!", "investida": "Investida do Ferreiro!", "trovao": "Pisão do Trovão!"}
# anim, velocidade, duração, acerto de, até, dano, alcance, avanço
const KCHAIN := [
	["kick_alto", 1.0, 0.52, 0.14, 0.34, 1, 140.0, 70.0],
	["kick_giro", 1.0, 0.58, 0.22, 0.44, 1, 155.0, 90.0],
	["kick_voo", 1.0, 0.62, 0.2, 0.48, 2, 180.0, 330.0],
]

func _press(k: String, on_floor: bool) -> void:
	if combo_window <= 0.0 and state != "attack":
		seq.clear()
	seq.append(k)
	if seq.size() > 3:
		seq.pop_front()
	var key := "".join(PackedStringArray(seq))
	if seq.size() == 3 and MIXES.has(key) and on_floor and not crouching:
		_start_mix(MIXES[key])
		return
	if k == "S":
		if seq.size() >= 2 and seq[seq.size() - 2] == "K":
			combo = 0
		kchain = 0
		_start_attack(on_floor)
	else:
		_start_kick(on_floor)

func _start_kick(on_floor: bool) -> void:
	var cont: bool = combo_window > 0.0 and seq.size() >= 2 and seq[seq.size() - 2] == "K" and kchain < KCHAIN.size()
	kchain = kchain + 1 if cont else 1
	combo = 0
	state = "attack"
	atk_t = 0.0
	hit_done = {}
	atk_kind = "kick" if on_floor else "kick_air"
	if crouching:
		atk_kind = "low"
	var c: Array = KCHAIN[2 if not on_floor else kchain - 1]
	atk_dmg = int(c[5]) + dmg_bonus()
	atk_len = c[2]
	atk_from = c[3]
	atk_to = c[4]
	atk_reach = c[6]
	atk_lunge = c[7] if on_floor and not crouching else 0.0
	var an: String = c[0]
	if crouching:
		an = "kick_rasteira" if spr.has_anim("kick_rasteira") else "crouch"
		atk_len = 0.5
		atk_from = 0.14
		atk_to = 0.32
		atk_reach = 160.0
	spr.play_anim(an, true, c[1])
	Game.sfx("esquiva", -6.0)
	# arco branco do pé no instante do impacto: o chute se lê na tela
	var kh: float = -40.0 if crouching else (-150.0 if an == "kick_alto" else -110.0)
	get_tree().create_timer(atk_from).timeout.connect(func():
		if state == "attack" and atk_kind in ["kick", "kick_air", "low"]:
			load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 70.0, kh), {"dir": facing, "col": Color(1, 0.97, 0.9), "r": 120.0, "life": 0.18}))
	if kchain == 3:
		Game.sfx("ren_effort", -8.0)
		if Game.has_item("contas"):
			get_tree().create_timer(atk_from + 0.05).timeout.connect(func():
				if state == "attack" and atk_kind == "kick":
					badalada(250.0, 1.0))
	_furia_trail()

func _start_mix(kind: String) -> void:
	state = "attack"
	atk_t = 0.0
	hit_done = {}
	combo = 0
	kchain = 0
	queued = false
	atk_kind = kind
	var FX = load("res://src/fx.gd")
	var col := Color(1, 0.88, 0.55)
	match kind:
		"giratoria":
			atk_dmg = 3 + dmg_bonus(); atk_len = 0.44; atk_from = 0.1; atk_to = 0.3; atk_reach = 190.0; atk_lunge = 0.0
			spr.play_anim("finisher", true, 1.25)
			Game.sfx("slash3", 0.0)
			FX.spawn(self, "slash", Vector2(facing * 60.0, -95.0), {"dir": facing, "col": col, "r": 170.0, "life": 0.3})
			FX.spawn(self, "slash", Vector2(-facing * 60.0, -95.0), {"dir": -facing, "col": col, "r": 170.0, "life": 0.3})
		"ascendente":
			atk_dmg = 2 + dmg_bonus(); atk_len = 0.55; atk_from = 0.2; atk_to = 0.42; atk_reach = 160.0; atk_lunge = 60.0
			spr.play_anim("kick_giro", true, 1.0)
			velocity.y = -420.0
			Game.sfx("esquiva", 0.0)
			FX.spawn(self, "rise", Vector2(facing * 50.0, -120.0), {"dir": facing, "col": col, "r": 150.0, "life": 0.25})
		"investida":
			atk_dmg = 3 + dmg_bonus(); atk_len = 0.42; atk_from = 0.06; atk_to = 0.3; atk_reach = 200.0; atk_lunge = 720.0
			spr.play_anim("thrust", true, 1.1)
			Game.sfx("slash3", 0.0)
			FX.spawn(self, "thrust", Vector2(facing * 40.0, -92.0), {"dir": facing, "col": col, "r": 260.0, "life": 0.3})
		"trovao":
			atk_dmg = 3 + dmg_bonus(); atk_len = 0.62; atk_from = 0.2; atk_to = 0.46; atk_reach = 180.0; atk_lunge = 380.0
			spr.play_anim("kick_voo", true, 1.0)
			Game.sfx("esquiva", 0.0)
			get_tree().create_timer(0.44).timeout.connect(func():
				if level == null:
					return
				level.shake(10.0)
				Game.sfx("slam", -4.0)
				FX.spawn(level, "ring", global_position + Vector2(facing * 80.0, -10.0), {"col": Color(1, 0.85, 0.4), "r": 160.0, "life": 0.35})
				# onda no chão: fere quem estiver perto, dos dois lados
				for f in get_tree().get_nodes_in_group("foes"):
					if is_instance_valid(f) and not f.get("dead") and absf(f.global_position.x - global_position.x) < 230.0 and absf(f.global_position.y - global_position.y) < 80.0:
						f.take_hit(1 + dmg_bonus(), facing, "rasteira"))
	Game.sfx_voz("ren", "effort_forte", "ren_effort", -2.0)
	level.toast(MIX_NOME[kind])
	level.hitstop(0.05)
	_furia_trail(true)

func _start_attack(on_floor: bool) -> void:
	combo = combo + 1 if combo_window > 0.0 and combo < COMBO.size() else 1
	state = "attack"
	atk_t = 0.0
	hit_done = {}
	atk_kind = "low" if crouching else ("stand" if on_floor else "air")
	if atk_kind != "stand":
		combo = 1
	var c: Array = COMBO[combo - 1]
	atk_dmg = int(c[5]) + dmg_bonus()
	atk_len = c[2]
	atk_from = c[3]
	atk_to = c[4]
	atk_reach = c[6] * (1.25 if Game.has_item("luva") else 1.0)
	atk_lunge = c[7] if atk_kind == "stand" else 0.0
	spr.play_anim(c[0] if atk_kind == "stand" else "attack", true, c[1])
	Game.sfx(["slash1", "slash2", "slash3", "slash1", "slash3"][combo - 1], -4.0)
	if combo >= 3:
		Game.sfx("ren_effort", -8.0)
	var col: Color = Game.POWERS[Game.data["equipado"]]["cor"].lightened(0.25)
	var FX = load("res://src/fx.gd")
	if atk_kind == "low":
		FX.spawn(self, "slash", Vector2(facing * 40.0, -40.0), {"dir": facing, "col": col, "r": 100.0, "life": 0.16, "low": true})
	elif atk_kind == "air":
		FX.spawn(self, "slash", Vector2(facing * 40.0, -90.0), {"dir": facing, "col": col, "r": 100.0, "life": 0.16})
	else:
		match combo:
			2: FX.spawn(self, "rise", Vector2(facing * 50.0, -60.0), {"dir": facing, "col": col, "r": 120.0, "life": 0.2})
			3: FX.spawn(self, "thrust", Vector2(facing * 30.0, -92.0), {"dir": facing, "col": col, "r": 200.0, "life": 0.18})
			5: FX.spawn(self, "slash", Vector2(facing * 50.0, -80.0), {"dir": facing, "col": col.lightened(0.2), "r": 165.0, "life": 0.3})
			_: FX.spawn(self, "slash", Vector2(facing * 40.0, -80.0), {"dir": facing, "col": col, "r": 100.0, "life": 0.16})
	_furia_trail(combo >= 5)
	if combo == 5 and atk_kind == "stand" and Game.has_item("fio"):
		# (v0.43) Fio Temperado: a lâmina solta uma onda no instante do corte
		get_tree().create_timer(atk_from).timeout.connect(func():
			if state == "attack" and combo == 5:
				var o = load("res://src/onda.gd").new()
				o.level = level
				o.dir = facing
				o.dmg = 1 + dmg_bonus()
				o.position = global_position + Vector2(facing * 60.0, -95.0)
				level.add_child(o))

func _hit_check(dmg: int, rect: Rect2, kind: String) -> void:
	for f in get_tree().get_nodes_in_group("foes"):
		if hit_done.has(f) or not is_instance_valid(f) or not f.has_method("hurt_rect"):
			continue
		if f.get("dead"):
			continue
		if rect.intersects(f.hurt_rect()):
			hit_done[f] = true
			var k2 := kind
			var dd := dmg
			# Leque do Encanto Rubro: dobro em quem está tonto ou encantado
			if Game.has_item("leque_rubro") and (f.get("stun_t") > 0.0 or f.get("encanto_t") > 0.0):
				dd *= 2
			# Espada Superior: golpes de katana no ar
			if Game.has_item("espada_superior") and kind == "katana" and not is_on_floor():
				dd += 2
			if atk_kind in ["low", "anti", "carga", "ascendente", "investida"]:
				k2 = {"low": "rasteira", "investida": "rasteira", "ascendente": "anti"}.get(atk_kind, atk_kind)
			if k2 == "furia" and f.get("is_boss"):
				f.fraqueza("furia")
			f.take_hit(dd, facing, k2)
			hit_count += 1
			if hit_count == 20:
				Game.conquista("sequencia")
			hit_count_t = 1.2
			gain_ki(3.0)
			if combo == COMBO.size() and atk_kind == "stand":
				gain_ki(10.0)
			var c: Rect2 = f.hurt_rect()
			# (v0.33) o golpe forte tem um visual só dele: um corte de pincel e, no máximo, o ideograma da tempestade
			if atk_kind == "carga" or (combo == COMBO.size() and atk_kind == "stand"):
				var cheio: bool = atk_kind == "carga" and _carga_cheia
				load("res://src/golpe_forte.gd").spawn(level, c.get_center(), facing, 2 if cheio else (1 if atk_kind == "carga" else 0))
				if cheio:
					Game.conquista("carregado")
				if is_on_floor():
					level.racha(c.get_center().x, 1.3 if cheio else 0.8)
			load("res://src/fxsprite.gd").play(level, "acerto" if dmg < 3 else "aparo", Vector2(clampf(rect.get_center().x, c.position.x, c.end.x), rect.get_center().y), {"scale_px": 2.2 if dmg < 3 else 1.8})
			# pausa de impacto que cresce com a sequência (peso de luta)
			level.hitstop((0.065 + minf(hit_count, 6) * 0.006) if dmg < 3 else 0.13)
			level.shake((4.0 + minf(hit_count, 6) * 0.6) if dmg < 3 else 12.0)
			FX_dir_spark(Vector2(clampf(rect.get_center().x, c.position.x, c.end.x), rect.get_center().y), dmg, IMP.cor_de(f))
	# relíquias de Kairen podem ser rebatidas
	for sh in get_tree().get_nodes_in_group("enemy_shot"):
		if sh.kind == "reliquia" and rect.has_point(sh.global_position):
			Game.sfx("clash", -2.0)
			if level.boss and is_instance_valid(level.boss) and level.boss.has_method("reliquia_rebatida"):
				level.boss.reliquia_rebatida(sh.global_position)
			sh.queue_free()
	for b in get_tree().get_nodes_in_group("breakable"):
		if hit_done.has(b):
			continue
		if rect.intersects(b.get_rect()):
			hit_done[b] = true
			b.hit_by(kind)

# (v0.43) badalada: atordoa os inimigos comuns por perto e abala a postura do chefe
func badalada(raio: float, dur: float) -> void:
	Game.sfx("sino", -3.0, 0.03)
	load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -80), {"col": Color(1, 0.85, 0.4), "r": raio, "life": 0.4})
	level.sacode(global_position.x, 420.0, 0.7)
	for f in get_tree().get_nodes_in_group("foes"):
		if is_instance_valid(f) and not f.get("dead") and f.global_position.distance_to(global_position) < raio + 60.0:
			if f.get("is_boss"):
				f.add_posture(14.0)
			else:
				f.stun_t = maxf(f.stun_t, dur)

# rastro de fogo do corte quando a Fúria está equipada
func _furia_trail(big := false) -> void:
	if Game.data["equipado"] != "furia" or carmesim:
		return
	var f := CPUParticles2D.new()
	f.one_shot = true
	f.emitting = true
	f.amount = 26 if big else 16
	f.lifetime = 0.4
	f.explosiveness = 0.9
	f.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	f.emission_rect_extents = Vector2(60, 40)
	f.direction = Vector2(facing, -0.4)
	f.spread = 35
	f.initial_velocity_min = 120
	f.initial_velocity_max = 320
	f.gravity = Vector2(0, -200)
	f.scale_amount_min = 3
	f.scale_amount_max = 7
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.95, 0.6, 1))
	g.add_point(0.35, Color(1, 0.45, 0.08, 0.95))
	g.set_color(g.get_point_count() - 1, Color(0.5, 0.05, 0.02, 0))
	f.color_ramp = g
	f.position = global_position + Vector2(facing * 85.0, -100.0)
	f.z_index = 21
	level.add_child(f)
	get_tree().create_timer(0.8).timeout.connect(f.queue_free)

# faíscas que voam na direção do golpe (além do clarão do acerto)
func FX_dir_spark(at: Vector2, dmg: int, cor := IMP.COR_LACA) -> void:
	var sp := CPUParticles2D.new()
	sp.one_shot = true
	sp.emitting = true
	sp.amount = 8 if dmg < 3 else 10   # (v0.42) pesado: mais rápidas e maiores, não mais numerosas
	sp.lifetime = 0.28
	sp.explosiveness = 1.0
	sp.direction = Vector2(facing, -0.25)
	sp.spread = 28.0
	sp.initial_velocity_min = 380.0
	sp.initial_velocity_max = 720.0 if dmg < 3 else 1000.0
	sp.gravity = Vector2(0, 900)
	sp.scale_amount_min = 3.0
	sp.scale_amount_max = 6.0 if dmg < 3 else 9.0
	sp.color = cor
	sp.global_position = at
	sp.z_index = 22
	level.add_child(sp)
	get_tree().create_timer(0.6).timeout.connect(sp.queue_free)

func _charge_fx() -> void:
	var lvl := 2 if charge_t >= 1.1 else (1 if charge_t >= 0.45 else 0)
	if lvl > _charge_lvl:
		_charge_lvl = lvl
		Game.sfx("sino", -8.0 if lvl == 1 else -3.0, 0.1)
		var col := Color(1, 0.85, 0.4) if lvl == 1 else Color(1, 0.25, 0.15)
		load("res://src/fx.gd").spawn(self, "ring", Vector2(0, -70), {"col": col, "r": 70.0 + 30.0 * lvl, "life": 0.3})
	if charge_t > 0.2:
		var pulse := 0.18 + 0.18 * sin(Time.get_ticks_msec() * (0.02 if _charge_lvl < 2 else 0.04))
		mat.set_shader_parameter("flash_color", Color(1, 0.85, 0.45) if _charge_lvl < 2 else Color(1, 0.3, 0.2))
		mat.set_shader_parameter("flash", pulse if _charge_lvl > 0 else pulse * 0.4)

# golpes especiais: cima+ATAQUE (corte anti-aéreo) e o Corte da Tempestade (carregado)
func _start_special(kind: String) -> void:
	state = "attack"
	atk_t = 0.0
	hit_done = {}
	combo = 0
	queued = false
	atk_kind = kind
	var col: Color = Game.POWERS[Game.data["equipado"]]["cor"].lightened(0.25)
	var FX = load("res://src/fx.gd")
	if kind == "anti":
		atk_dmg = 2 + dmg_bonus()
		atk_len = 0.34
		atk_from = 0.04
		atk_to = 0.2
		atk_reach = 150.0
		atk_lunge = 0.0
		velocity.y = -560.0
		spr.play_anim("rising", true, 1.1)
		Game.sfx("slash2", -3.0)
		FX.spawn(self, "rise", Vector2(facing * 30.0, -130.0), {"dir": facing, "col": col, "r": 150.0, "life": 0.24})
		return
	var full := charge_t >= 1.1
	_carga_cheia = full
	atk_dmg = (4 if full else 2) + dmg_bonus()
	atk_len = 0.46
	atk_from = 0.1
	atk_to = 0.28
	atk_reach = 260.0 if full else 220.0
	atk_lunge = 420.0 if full else 320.0
	spr.play_anim("finisher", true, 1.35)
	Game.sfx("slash3", 0.0)
	Game.sfx("ren_effort", -4.0)
	mat.set_shader_parameter("flash", 0.0)
	level.shake(8.0 if full else 5.0)
	FX.spawn(self, "slash", Vector2(facing * 70.0, -90.0), {"dir": facing, "col": Color(1, 0.85, 0.5) if not full else Color(1, 0.35, 0.2), "r": 200.0 if full else 170.0, "life": 0.32})
	if full:
		# Corte da Tempestade: a lâmina solta uma onda que viaja
		var o = load("res://src/onda.gd").new()
		o.level = level
		o.dir = facing
		o.dmg = 2 + dmg_bonus()
		o.global_position = global_position + Vector2(facing * 60.0, -95.0)
		level.add_child(o)

func _cutin(nome: String) -> void:
	if level and level.has_method("super_cutin"):
		level.super_cutin(nome, carmesim)

func _use_power() -> void:
	var p: String = Game.data["equipado"]
	if p == "" or state in ["dash", "hurt", "dead", "tired", "arranque"]:
		if p == "":
			level.toast("Nenhum poder de demônio equipado ainda.")
		return
	if p == "carmesim" and carmesim:
		return
	var cost: float = Game.POWERS[p]["custo"]
	if ki < cost:
		Game.sfx("ui_back", -6.0)
		level.toast("A Ruptura ainda não basta.")
		return
	ki -= cost
	Game.sfx("power", -2.0)
	_cutin({"furia": "GOLPE DA FÚRIA", "jade": "BOCARRA DE JADE", "carmesim": "FORMA CARMESIM", "vazio": "SINO DO VAZIO", "coleta": "MÃO COLETORA", "reflexo": "REFLEXO DO FERREIRO", "ilusao": "VÉU DA ILUSÃO", "aereo": "QUEDA DO MONARCA", "corrente": "CORRENTE DO FERREIRO"}.get(p, ""))
	level.luz(self, Game.POWERS[p]["cor"], 360.0, 0.95, {"jade": 1.8, "carmesim": 1.2, "vazio": 0.9}.get(p, 0.6))
	match p:
		"furia":
			state = "dash"
			dash_t = 0.26
			hit_done = {}
			invuln = maxf(invuln, 0.35)
			spr.play_anim("attack", true, 1.6)
			level.shake(6.0)
			load("res://src/fx.gd").spawn(self, "slash", Vector2(facing * 50.0, -80.0), {"dir": facing, "col": Color(1, 0.45, 0.05), "r": 150.0, "life": 0.3})
		"carmesim":
			Game.sfx("evil_laugh", -8.0)
			level.shake(10.0)
			set_carmesim(true, 12.0)
		"jade":
			jade_t = 1.8
			jade_heals = 0
			if _jade_fx and is_instance_valid(_jade_fx):
				_jade_fx.queue_free()
			_jade_fx = load("res://src/jade_fx.gd").new()
			_jade_fx.facing = facing
			add_child(_jade_fx)
			level.shake(5.0)
			load("res://src/fx.gd").spawn(self, "ring", Vector2(0, -70), {"col": Color(0.2, 0.9, 0.5), "r": 150.0, "life": 0.4})
		"vazio":
			# uma badalada: tudo em volta entra na câmera lenta da apatia, menos Ren
			Game.sfx("sino", 2.0, 0.0)
			Game.sfx("sino", -4.0, 0.0)
			level.shake(4.0)
			for k in range(3):
				get_tree().create_timer(k * 0.12).timeout.connect(func():
					load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -80), {"col": Color(0.65, 0.5, 1.0), "r": 260.0 + k * 140.0, "life": 0.55}))
			for f in get_tree().get_nodes_in_group("foes"):
				if is_instance_valid(f) and absf(f.global_position.x - global_position.x) < 1000.0:
					f.slow_t = 2.5 if f.get("is_boss") else 5.0
					if f.get("is_boss"):
						f.fraqueza("vazio")
			for s in get_tree().get_nodes_in_group("enemy_shot"):
				s.slow_t = 5.0
		"reflexo":
			# um reflexo verde sai do caco de espelho e luta ao lado de Ren
			Game.sfx("clash", -4.0)
			Game.sfx("whisper", -6.0)
			var rf = load("res://src/reflexo_ren.gd").new()
			rf.ren = self
			rf.level = level
			rf.life = 16.0 if Game.has_item("anel_imitacao") else 8.0
			rf.global_position = global_position + Vector2(-facing * 95.0, 0)
			level.add_child(rf)
			load("res://src/fx.gd").spawn(level, "spark", global_position + Vector2(-facing * 95.0, -80), {"col": Color(0.8, 0.55, 1.0), "r": 140.0, "life": 0.35})
		"ilusao":
			# uma miragem rosa de Ren fica no lugar e atrai os inimigos
			Game.sfx("whisper", -2.0)
			Game.sfx("absorb", -8.0)
			var mg = load("res://src/miragem_ren.gd").new()
			mg.ren = self
			mg.level = level
			mg.life = 12.0 if Game.has_item("manto_ocultador") else 6.0
			var mx: float = global_position.x + facing * 130.0
			if test_move(global_transform, Vector2(facing * 130.0, -4.0)):
				mx = global_position.x - facing * 130.0
			mg.global_position = Vector2(mx, global_position.y)
			mg.facing = facing
			level.add_child(mg)
			invuln = maxf(invuln, 0.5)
			load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -80), {"col": Color(1, 0.5, 0.7), "r": 180.0, "life": 0.45})
		"aereo":
			# Queda do Monarca: salta alto (ou já no ar) e despenca com a katana
			Game.sfx("slash3", -4.0)
			_plunge = true
			_plunge_t = 0.0
			invuln = maxf(invuln, 1.2)
			if is_on_floor():
				velocity.y = -1150.0
				get_tree().create_timer(0.32).timeout.connect(func():
					if _plunge:
						velocity = Vector2(0, 1900.0))
			else:
				velocity = Vector2(0, 1900.0)
			spr.play_anim("attack", true, 1.4)
			load("res://src/fx.gd").spawn(level, "rise", global_position + Vector2(0, -60), {"col": Color(0.72, 0.5, 1.0), "r": 120.0, "life": 0.35})
		"corrente":
			# Corrente do Ferreiro (poder do próprio Ren, v0.28): lança a corrente dos selos
			# e puxa o alvo; nos chefes só funciona na brecha de cada um (chain_pull)
			state = "chain"
			chain_t = 0.5
			velocity.x = 0.0
			Game.sfx("slash3", -6.0)
			Game.sfx("chains", -2.0)
			spr.play_anim("corrente" if spr.has_anim("corrente") else "attack", true, 1.0)
			var ch = load("res://src/corrente.gd").new()
			ch.ren = self
			ch.level = level
			ch.dir = facing
			ch.alvo = _alvo_corrente()
			level.add_child(ch)
		"coleta":
			# mãos de jade puxam os inimigos próximos e recolhem itens e projéteis
			Game.sfx("absorb", -2.0)
			level.shake(5.0)
			var hand := global_position + Vector2(facing * 30.0, -80.0)
			var MF = load("res://src/mao_fx.gd")
			for f in get_tree().get_nodes_in_group("foes"):
				if not is_instance_valid(f) or f.get("dead"):
					continue
				var d: float = f.global_position.distance_to(global_position)
				if d > 560.0:
					continue
				MF.spawn(level, hand, f.global_position + Vector2(0, -f.h * 0.5), Color(0.35, 1.0, 0.6), 0.45)
				if f.get("is_boss"):
					f.add_posture(40.0)
					f.fraqueza("coleta")
					continue
				var tx: float = global_position.x + facing * 110.0
				if not f.test_move(f.global_transform, Vector2(tx - f.global_position.x, -4.0)):
					create_tween().tween_property(f, "global_position:x", tx, 0.28).set_delay(0.12)
				f.stun_t = maxf(f.stun_t, 1.7)
				f.add_posture(20.0)
			for s in get_tree().get_nodes_in_group("enemy_shot"):
				if s.global_position.distance_to(global_position) < 380.0:
					MF.spawn(level, hand, s.global_position, Color(0.35, 1.0, 0.6), 0.3)
					s.queue_free()
			for pk in get_tree().get_nodes_in_group("pickup"):
				if pk.global_position.distance_to(global_position) < 700.0:
					MF.spawn(level, hand, pk.global_position, Color(1.0, 0.85, 0.4), 0.4)
					pk.magnet = true

# alvo da corrente: o inimigo vivo mais perto à frente de Ren (mira automática, pensada para o toque)
func _alvo_corrente() -> Node:
	var melhor: Node = null
	var md := 1e9
	for f in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(f) or f.get("dead"):
			continue
		var dx: float = (f.global_position.x - global_position.x) * facing
		var dy: float = absf((f.global_position.y - f.h * 0.5) - (global_position.y - 80.0))
		if dx < -10.0 or dx > 600.0 or dy > 300.0:
			continue
		if dx < md:
			md = dx
			melhor = f
	return melhor

# Queda do Monarca: onda de choque ao tocar o chão
func _plunge_land() -> void:
	_plunge = false
	Game.sfx("impact", 0.0)
	Game.sfx("hit_big", -4.0)
	level.shake(16.0)
	level.hitstop(0.1)
	var FX = load("res://src/fx.gd")
	FX.spawn(level, "ring", global_position + Vector2(0, -20), {"col": Color(0.72, 0.5, 1.0), "r": 300.0, "life": 0.5})
	FX.spawn(level, "spark", global_position + Vector2(0, -30), {"col": Color(0.85, 0.7, 1.0), "r": 160.0, "life": 0.35})
	load("res://src/fxsprite.gd").play(level, "choque", global_position, {"scale_px": 2.6, "tint": Color(0.8, 0.6, 1.0)})
	level.racha(global_position.x, 1.5)
	for f in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(f) or f.get("dead"):
			continue
		if absf(f.global_position.x - global_position.x) < 270.0 and absf(f.global_position.y - global_position.y) < 320.0:
			var d := 5 + dmg_bonus() + (2 if Game.has_item("espada_superior") else 0)
			f.take_hit(d, 1 if f.global_position.x > global_position.x else -1, "anti")
			IMP.faiscas(level, f.hurt_rect().get_center(), 1 if f.global_position.x > global_position.x else -1, IMP.cor_de(f), 10)
			if not f.get("is_boss"):
				f.stun_t = maxf(f.stun_t, 1.0)
			else:
				f.add_posture(30.0)
				f.fraqueza("aereo")
	for b in get_tree().get_nodes_in_group("breakable"):
		if b.get_rect().intersects(Rect2(global_position + Vector2(-270, -200), Vector2(540, 220))):
			b.hit_by("furia")

# chamado pelos projéteis inimigos
func absorbs(p: Vector2) -> bool:
	if jade_t <= 0.0:
		return false
	if p.distance_to(global_position + Vector2(0, -70)) > 150.0:
		return false
	Game.sfx("absorb", -6.0)
	if _jade_fx and is_instance_valid(_jade_fx):
		_jade_fx.chomp()
		_jade_fx.facing = facing
	if jade_heals < 3 and hp < Game.hp_max():
		jade_heals += 1
		hp += 1
		hp_changed.emit()
	gain_ki(8.0)
	if level.get("boss") and is_instance_valid(level.boss):
		level.boss.fraqueza("jade")
	return true

var _veu_desenhado := false
func _draw() -> void:
	if veu and state != "dead":
		var vt := Time.get_ticks_msec() * 0.003
		var vp := PackedVector2Array()
		for i in range(33):
			var va := TAU * i / 32.0
			vp.append(Vector2(cos(va) * (46.0 + 2.0 * sin(vt)), -78.0 + sin(va) * 92.0))
		draw_colored_polygon(vp, Color(1, 0.88, 0.5, 0.07))
		draw_polyline(vp, Color(1, 0.88, 0.5, 0.45 + 0.2 * sin(vt)), 2.5)
	if charm_t > 0.0 and state != "dead":
		# encanto: pétalas rosadas girando sobre a cabeça e uma seta dupla
		for i in range(5):
			var ang := _orb_t * 3.0 + i * TAU / 5.0
			var c := Vector2(cos(ang) * 26.0, -168.0 + sin(ang) * 7.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 0), c + Vector2(0, 6), c + Vector2(-5, 0)]), Color(1, 0.45, 0.65, 0.9))
		draw_circle(Vector2(0, -90), 70.0, Color(1, 0.4, 0.65, 0.05 + 0.04 * sin(_orb_t * 6.0)))
	if Game.data["equipado"] == "ilusao" and state != "dead":
		# leque rubro pendendo da faixa (elemento do poder de Shuyin)
		var lc := Vector2(-facing * 12.0, -88.0)
		var pts := PackedVector2Array([lc])
		for k in range(7):
			var a := -0.4 - k * 0.22
			pts.append(lc + Vector2(cos(a) * 16.0 * -facing, -sin(a) * 16.0))
		draw_colored_polygon(pts, Color(0.85, 0.15, 0.3, 0.9))
		draw_circle(lc, 2.0, Color(0.95, 0.8, 0.4))
		draw_circle(lc, 18.0, Color(1, 0.45, 0.65, 0.05 + 0.04 * sin(_orb_t * 3.0)))
	elif Game.data["equipado"] == "aereo" and state != "dead":
		# pequena coroa de pontas dourada às costas (elemento do poder de Seiran)
		var cc2 := Vector2(-facing * 16.0, -128.0)
		for k in range(5):
			var a2 := PI + 0.35 + k * 0.6
			draw_line(cc2, cc2 + Vector2(cos(a2), sin(a2)) * 15.0, Color(0.9, 0.72, 0.3, 0.9), 2.0)
		draw_arc(cc2, 9.0, 0, TAU, 16, Color(0.9, 0.72, 0.3, 0.9), 2.0)
		draw_circle(cc2, 20.0, Color(0.7, 0.5, 1.0, 0.05 + 0.04 * sin(_orb_t * 3.0)))
	if Game.data["equipado"] == "vazio" and state != "dead":
		# sininho de bronze balançando no cinto (elemento do poder de Wu)
		var sw := sin(_orb_t * 5.0) * 0.35
		var top := Vector2(-facing * 10.0, -74.0)
		var b := top + Vector2(sin(sw), cos(sw)) * 14.0
		draw_line(top, b, Color(0.25, 0.18, 0.12), 2.0)
		draw_colored_polygon(PackedVector2Array([b + Vector2(-6, 0), b + Vector2(6, 0), b + Vector2(8, 11), b + Vector2(-8, 11)]), Color(0.72, 0.52, 0.22))
		draw_circle(b + Vector2(0, 12), 2.0, Color(0.95, 0.85, 0.5))
		draw_circle(b + Vector2(0, 5), 14.0, Color(0.6, 0.45, 1.0, 0.08))
	elif Game.data["equipado"] == "reflexo" and state != "dead":
		# caco de espelho verde preso à faixa
		var cc := Vector2(-facing * 8.0, -96.0)
		var pul := 0.5 + 0.5 * sin(_orb_t * 4.0)
		draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -9), cc + Vector2(6, 0), cc + Vector2(0, 10), cc + Vector2(-5, 1)]), Color(0.7, 0.5, 1.0, 0.85))
		draw_circle(cc, 14.0, Color(0.75, 0.5, 1.0, 0.06 + 0.08 * pul))
	elif Game.data["equipado"] == "corrente" and state != "dead" and state != "chain":
		# rolo da corrente no quadril com a fita vermelha do selo
		var rc := Vector2(-facing * 12.0, -76.0)
		var pulc := 0.5 + 0.5 * sin(_orb_t * 3.0)
		for k in range(3):
			draw_arc(rc + Vector2(0, k * 2.0), 9.0 - k, 0, TAU, 12, Color(0.32, 0.3, 0.3), 3.0)
			draw_arc(rc + Vector2(0, k * 2.0), 9.0 - k, PI * 1.1, PI * 1.6, 6, Color(0.7, 0.66, 0.6), 1.5)
		var sw2 := sin(_orb_t * 4.0) * 3.0
		draw_line(rc + Vector2(0, 8), rc + Vector2(sw2 - facing * 4.0, 24), Color(0.8, 0.1, 0.1), 3.0)
		draw_circle(rc, 18.0, Color(1.0, 0.4, 0.2, 0.04 + 0.05 * pulc))
	elif Game.data["equipado"] == "coleta" and state != "dead":
		# braçadeira com mãos de jade no antebraço (elemento do poder de Kairen)
		var c := Vector2(facing * 14.0, -84.0)
		var pul := 0.5 + 0.5 * sin(_orb_t * 3.0)
		draw_rect(Rect2(c + Vector2(-6, -5), Vector2(12, 10)), Color(0.55, 0.4, 0.15))
		draw_rect(Rect2(c + Vector2(-5, -3), Vector2(10, 6)), Color(0.2, 0.75 + 0.2 * pul, 0.5))
		draw_circle(c, 16.0, Color(0.35, 1.0, 0.6, 0.06 + 0.06 * pul))
	if Game.data["equipado"] == "jade" and state != "dead":
		# três contas de jade orbitando, discretas
		for i in range(3):
			var ang := _orb_t * 2.2 + i * TAU / 3.0
			var c := Vector2(cos(ang) * 42.0, -82.0 + sin(ang) * 14.0)
			var front := sin(ang) > 0.0
			var col := Color(0.25, 0.85, 0.55, 0.95 if front else 0.45)
			draw_circle(c, 7.0, Color(0.05, 0.25, 0.15, col.a))
			draw_circle(c, 5.5, col)
			draw_circle(c + Vector2(-2, -2), 1.8, Color(0.85, 1, 0.9, col.a))

func take_damage(n: int, src_x: float, src: Node = null, heavy := false) -> void:
	if state == "roll" and _dodged:
		return   # o rolamento inteiro é intocável
	if state == "roll" and not locked:
		# esquiva no limite: o golpe passou pelo rolamento
		_dodged = true
		Game.conta("esquiva")
		gain_ki(15.0)
		if src and src.has_method("add_posture"):
			src.add_posture(12.0)
		if Game.familia_ativa("espelho"):
			var rfx = load("res://src/reflexo_ren.gd").new()
			rfx.ren = self
			rfx.level = level
			rfx.life = 4.0
			rfx.position = global_position
			level.add_child(rfx)
		Game.sfx("esquiva", -2.0)
		level.hitstop(0.12)
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -170), {"txt": "Esquiva perfeita!", "col": Color(0.85, 0.95, 1.0), "life": 0.7})
		return
	if invuln > 0.0 or state == "dead" or locked:
		return
	var bs = level.get("boss")
	if bs != null and is_instance_valid(bs) and (bs.dead or bs.finalizando):
		return   # o chefe já caiu: nada mais tira a vitória do jogador
	if guarding and (src_x - global_position.x) * facing >= 0.0:
		var front := global_position + Vector2(facing * 34.0, -78.0)
		if guard_t < 0.2:
			# aparo perfeito: sem custo, inimigo vacila
			Game.sfx("clash", 0.0)
			Game.sfx("hit_big", -6.0)
			load("res://src/fxsprite.gd").play(level, "aparo", front, {"scale_px": 2.0})
			gain_ki(25.0)
			Game.sfx("sino", -2.0, 0.02)
			level.hitstop(0.14)
			level.shake(6.0)
			load("res://src/fx.gd").spawn(level, "ring", front, {"col": Color(1, 0.85, 0.35), "r": 90.0, "life": 0.35})
			level.toast("Aparo perfeito!")
			Game.conta("aparo")
			Game.vibra(25)
			if src and src.has_method("parried"):
				src.parried()
			if src and src.has_method("add_posture"):
				src.add_posture(34.0)
			if Game.has_item("espelho_obsidiana"):
				# corte de luz refletido pelo espelho
				load("res://src/fx.gd").spawn(level, "slash", front + Vector2(facing * 60.0, 0), {"dir": facing, "col": Color(0.7, 0.45, 1.0), "r": 160.0, "life": 0.25})
				for f in get_tree().get_nodes_in_group("foes"):
					if is_instance_valid(f) and not f.get("dead") and Rect2(front + Vector2(0 if facing > 0 else -240, -100), Vector2(240, 170)).intersects(f.hurt_rect()):
						f.take_hit(2, facing, "katana")
			if Game.familia_ativa("sino"):
				badalada(260.0, 1.1)
			if Game.has_item("coroa_pontas"):
				gain_ki(10.0)
			if Game.has_item("talisma") and hp < Game.hp_max():
				heal(1)
				load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -175), {"txt": "+1", "col": Color(1, 0.4, 0.4), "life": 0.6})
			invuln = 0.25
			return
		var cost := 20.0 if heavy else 10.0
		if ki >= cost:
			ki -= cost
			Game.sfx("clash", -3.0)
			load("res://src/fxsprite.gd").play(level, "defesa", global_position + Vector2(facing * 22.0, -80.0), {"scale_px": 1.6, "flip": facing < 0})
			velocity.x = -facing * 260.0
			level.shake(3.0)
			invuln = 0.2
			return
		# guarda quebrada: metade do dano
		level.toast("Guarda quebrada!")
		n = int(ceil(n / 2.0))
		guarding = false
	_sem_apanhar = 0.0
	if veu:
		# o véu se quebra no lugar do Ren
		veu = false
		invuln = 0.7
		Game.sfx("break", -4.0)
		Game.sfx("sino", -8.0)
		level.hitstop(0.08)
		IMP.faiscas(level, global_position + Vector2(0, -84.0), -facing, Color(1, 0.92, 0.7), 10)
		load("res://src/fx.gd").spawn(level, "ring", global_position + Vector2(0, -80), {"col": Color(1, 0.88, 0.6), "r": 130.0, "life": 0.35})
		queue_redraw()
		return
	if Game.has_item("coroa_pontas") and src and is_instance_valid(src) and src.has_method("take_hit") and absf(src.global_position.x - global_position.x) < 260.0:
		src.take_hit(2, 1 if src.global_position.x > global_position.x else -1, "espinho")
	n = Game.dano_recebido(n)
	levou_dano = true
	hp -= n
	if not Game.has_item("incensario"):
		gain_ki(-10.0)
	if level and level.get("no_death") and hp < 2:
		hp = 2
	hp_changed.emit()
	Game.vibra(70 if heavy else 40)
	Game.sfx("ren_hurt", -4.0)
	Game.sfx("hit2", -6.0)
	level.shake(12.0 if heavy else 8.0)
	level.hitstop(0.06)
	_sq_ms = Time.get_ticks_msec()
	_sq_f = 0.2 if heavy else 0.12
	var lado := -1 if src_x > global_position.x else 1
	IMP.faiscas(level, global_position + Vector2(-lado * 14.0, -84.0), lado, IMP.COR_BRASA, 10 if heavy else 7)
	if hp <= 0 and level and level.has_method("luke_resgate") and level.luke_resgate(src):
		# o Luke salvou o Ren: volta com um pouco de vida
		hp = 3
		hp_changed.emit()
		invuln = 2.2
		_pisca = true
		state = "hurt"
		hurt_t = 0.5
		return
	if hp <= 0:
		if Game.has_item("omamori") and not revived:
			revived = true
			hp = int(Game.hp_max() / 2)
			hp_changed.emit()
			invuln = 2.0
			_pisca = true
			Game.flash(Color(1, 0.2, 0.25, 0.7), 0.6)
			level.toast("O Omamori Vermelho te protegeu!")
			return
		_die()
		return
	state = "hurt"
	hurt_t = 0.35
	invuln = INV_DANO_MANTO if Game.has_item("manto_reflexo") else INV_DANO
	_pisca = true
	var away := -1.0 if src_x > global_position.x else 1.0
	velocity = Vector2(away * 420.0, -380.0)
	_set_crouch(false)

func heal(n: int) -> void:
	hp = mini(Game.hp_max(), hp + n)
	hp_changed.emit()

func _die() -> void:
	if carmesim:
		set_carmesim(false)
	hp = 0
	state = "dead"
	# cai de costas no chão (animação própria, sem girar o sprite)
	spr.play_anim("fall" if spr.has_anim("fall") else "hurt", true)
	Game.sfx("ren_death", -2.0)
	Game.vibra(220)
	var tw := create_tween()
	tw.tween_interval(1.3)
	tw.tween_callback(func(): died.emit())

func _blink() -> void:
	if _sq_ms > 0:
		spr.scale = IMP.fator(_sq_ms, _sq_f)
		if spr.scale == Vector2.ONE:
			_sq_ms = 0
	if state == "dead":
		spr.modulate.a = 1.0
		return
	if invuln <= 0.0:
		_pisca = false
	if state == "roll":
		spr.modulate.a = 1.0
		_azul = true
		mat.set_shader_parameter("flash_color", Color(0.45, 0.8, 1.0))
		mat.set_shader_parameter("flash", 0.34)
		return
	if _azul:
		_azul = false
		mat.set_shader_parameter("flash", 0.0)
	var some := _pisca and int(invuln * (24.0 if invuln < PISCA_FIM else 12.0)) % 2 == 0
	spr.modulate.a = 0.3 if some else 1.0   # só a transparência: a cor é das cenas (ex.: final sombrio)

func _animate(dt: float) -> void:
	if state == "dead" or (posing and locked):
		return
	posing = false
	if state == "chain":
		return   # a folha "corrente" toca inteira (lançar e puxar)
	if state == "attack":
		if crouching:
			spr.play_anim("crouch")
			spr.pause()
			spr.frame = 1
		return
	if not is_on_floor():
		spr.play_anim("jump_up" if velocity.y < 0.0 else "jump_down")
	elif crouching:
		spr.play_anim("crouch")
		spr.pause()
		spr.frame = 1 if absf(velocity.x) < 20.0 else (int(Time.get_ticks_msec() / 200) % 2)
	elif absf(velocity.x) > 40.0 and absf(velocity.x) < speed() * 0.6 and spr.has_anim("walk"):
		spr.play_anim("walk", false, clampf(absf(velocity.x) / (speed() * 0.42), 0.7, 1.2))
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.45
			Game.sfx("step1" if randf() < 0.5 else "step2", -22.0, 0.12)
	elif absf(velocity.x) > 40.0:
		spr.play_anim("run", false, clampf(absf(velocity.x) / SPEED, 0.6, 1.3))
		step_t -= dt
		if step_t <= 0.0:
			step_t = 0.3
			Game.sfx("step1" if randf() < 0.5 else "step2", -18.0, 0.12)
	else:
		spr.play_anim("idle")

# usado nas cenas roteirizadas: segura a pose até pose("idle")
var posing := false
func pose(an: String) -> void:
	posing = an != "idle"
	spr.play_anim(an, true)
