extends Node2D
# Luke — cão do Ren. Segue o dono, late de vez em quando.

var target: Node2D
var level: Node
var spr: AnimatedSprite2D
var _bark := 4.0
var vx := 0.0
var skin := "luke"
# faro: Luke fareja paredes que escondem segredos (mistério do faro dele, doc 13)
var _sniff_target: Node2D
var _sniff_t := 0.0
var _sniff_scan := 0.0
var _sniffed := {}

func _ready() -> void:
	spr = load("res://src/actor_sprite.gd").new()
	var sk := skin if FileAccess.file_exists("res://assets/sprites/%s/%s.json" % [skin, skin]) else "luke"
	spr.setup(sk)
	add_child(spr)
	spr.play_anim("idle")
	z_index = 1

func set_skin(sk: String) -> void:
	skin = sk
	if FileAccess.file_exists("res://assets/sprites/%s/%s.json" % [sk, sk]):
		var f: int = spr.facing
		spr.setup(sk)
		spr.play_anim("idle", true)
		spr.set_facing(f)

func _scan_secrets(dt: float) -> void:
	_sniff_scan -= dt
	if _sniff_scan > 0.0 or _sniff_target != null or level.frozen:
		return
	_sniff_scan = 0.3
	for b in get_tree().get_nodes_in_group("breakable"):
		if not is_instance_valid(b) or _sniffed.has(b) or not (b.get("kind") in ["rachada", "nevoa", "selo"]):
			continue
		if absf(b.global_position.x - global_position.x) < 420.0:
			_sniffed[b] = true
			_sniff_target = b
			_sniff_t = 2.6
			return

var _salto_t := -1.0
var _salto_de := Vector2.ZERO
var _salto_para := Vector2.ZERO
func _saltar(dt: float) -> void:
	var dist := absf(_salto_para.x - _salto_de.x)
	_salto_t += dt / maxf(0.35, dist / 640.0)
	var k := minf(1.0, _salto_t)
	global_position = _salto_de.lerp(_salto_para, k) + Vector2(0, -sin(k * PI) * (50.0 + dist * 0.22))
	spr.play_anim("run", false, 0.6)
	if k >= 1.0:
		_salto_t = -1.0

# ---- (v0.43) COMANDO DO LUKE: um toque e ele decide. Item solto por perto? Busca. Inimigo? Distrai. ----
const ESPERA := 10.0
var cd := 0.0
var tom := Color(1.0, 0.95, 0.8)   # cor de quem está distraído com ele (não é encanto)
var _ordem := ""                   # "" | busca | distrai
var _oque: Node2D
var _ordem_t := 0.0
var _chegou := false

func pronto() -> bool:
	return cd <= 0.0 and _ordem == ""

func mandar() -> void:
	if not pronto() or level.frozen or _salto_t >= 0.0:
		return
	var melhor: Node2D = null
	var md := 1e9
	for pk in get_tree().get_nodes_in_group("pickup"):
		var d: float = absf(pk.global_position.x - target.global_position.x)
		if d < 760.0 and d > 60.0 and d < md and not pk.get("magnet") and pk.kind != "vida" and level.ground_at(pk.global_position.x) < 5000.0:
			md = d
			melhor = pk
	_ordem = "busca"
	if melhor == null:
		_ordem = "distrai"
		for f in get_tree().get_nodes_in_group("foes"):
			var d2: float = absf(f.global_position.x - target.global_position.x)
			if not f.get("dead") and d2 < 720.0 and d2 < md and level.ground_at(f.global_position.x) < 5000.0:
				md = d2
				melhor = f
	if melhor == null:
		_ordem = ""
		cd = 1.5
		Game.sfx("bark", -8.0)
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -90), {"txt": "?", "col": Color(1, 0.9, 0.5), "life": 0.8})
		return
	_oque = melhor
	_ordem_t = 0.0
	_chegou = false
	_sniff_target = null
	spr.position.y = 0.0
	Game.sfx("bark", -4.0)

func _fim_ordem() -> void:
	_ordem = ""
	_oque = null
	cd = ESPERA
	spr.position.y = 0.0

func _cumpre(dt: float) -> void:
	_ordem_t += dt
	if not is_instance_valid(_oque) or _oque.get("dead") == true or _ordem_t > 5.5:
		_fim_ordem()
		return
	var lado := signf(_oque.global_position.x - target.global_position.x)
	var tx: float = _oque.global_position.x + (lado * 95.0 if _ordem == "distrai" else 0.0)
	if level.ground_at(tx) > 5000.0:
		tx = _oque.global_position.x - lado * 95.0
	if not _chegou:
		var dx := tx - global_position.x
		if absf(dx) > 26.0 and _ordem_t < 1.6:
			vx = signf(dx) * 980.0
			global_position.x += clampf(vx * dt, -absf(dx), absf(dx))
			# por cima de abismo ele vai num salto só
			var gy: float = level.piso_em(global_position.x)
			global_position.y = lerpf(global_position.y, (gy if gy < 5000.0 else level.GY - 90.0), minf(1.0, dt * 14.0))
			spr.play_anim("run", false, 1.8)
			spr.set_facing(1 if vx > 0.0 else -1)
			return
		_chegou = true
		vx = 0.0
		_ordem_t = 1.6
		if _ordem == "busca":
			_oque.magnet = true
			Game.sfx("pickup", -8.0)
			load("res://src/fx.gd").spawn(level, "ring", _oque.global_position, {"col": Color(1, 0.9, 0.5), "r": 60.0, "life": 0.3})
			_fim_ordem()
			return
		Game.sfx("bark", 0.0)
		load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -90), {"txt": tr("AU! AU!"), "col": Color(1, 0.9, 0.5), "life": 0.9})
		if _oque.get("is_boss"):
			# chefe não é bobo: hesita um instante, sem parar a luta
			_oque.slow_t = maxf(_oque.slow_t, 1.8)
			_oque.add_posture(12.0)
		else:
			for f in get_tree().get_nodes_in_group("foes"):
				if not f.get("is_boss") and not f.get("dead") and absf(f.global_position.x - _oque.global_position.x) < 240.0:
					f.encanto_t = 3.2
					f.isca = self
	# fica latindo no lugar enquanto eles o encaram
	spr.play_anim("idle")
	spr.set_facing(1 if _oque.global_position.x > global_position.x else -1)
	spr.position.y = -absf(sin(_ordem_t * 11.0)) * 9.0
	if int(_ordem_t * 1.6) != int((_ordem_t - dt) * 1.6):
		Game.sfx("bark", -10.0)
	if _ordem_t > (2.4 if _oque.get("is_boss") else 4.8):
		_fim_ordem()

func _physics_process(dt: float) -> void:
	if target == null or level == null:
		return
	cd = maxf(0.0, cd - dt)
	if _ordem != "":
		if not level.frozen:
			_cumpre(dt)
		return
	_scan_secrets(dt)
	if _sniff_target != null:
		if not is_instance_valid(_sniff_target):
			_sniff_target = null
		else:
			_sniff_t -= dt
			var sx: float = _sniff_target.global_position.x - 70.0 * signf(_sniff_target.global_position.x - target.global_position.x + 0.01)
			var sdx := sx - global_position.x
			if absf(sdx) > 20.0 and _sniff_t > 1.6:
				vx = move_toward(vx, signf(sdx) * 520.0, 2400.0 * dt)
				global_position.x += vx * dt
				spr.play_anim("run", false, 1.2)
				spr.set_facing(1 if vx > 0 else -1)
			else:
				vx = 0.0
				spr.play_anim("idle")
				spr.set_facing(1 if _sniff_target.global_position.x > global_position.x else -1)
				spr.position.y = -absf(sin(Time.get_ticks_msec() * 0.02)) * 3.0
				if _sniff_t <= 1.6 and _sniff_t + dt > 1.6:
					Game.sfx("bark", -10.0)
					load("res://src/fx.gd").spawn(level, "text", global_position + Vector2(0, -90), {"txt": "?!", "col": Color(1, 0.9, 0.5), "life": 1.0})
					if not Game.seen("dica_faro"):
						Game.mark("dica_faro")
						level.toast("Luke fareja algo atrás desta parede...")
			if _sniff_t <= 0.0:
				_sniff_target = null
				spr.position.y = 0.0
			return
	if _salto_t >= 0.0:
		_saltar(dt)
		return
	var tx: float = target.global_position.x - 90.0 * target.get("facing")
	var dx: float = tx - global_position.x
	var pisa: bool = target.has_method("is_on_floor") and target.is_on_floor()
	if absf(dx) > 900.0 and pisa and level.ground_at(tx) < 5000.0:
		global_position = Vector2(tx, level.piso_em(tx))
		dx = 0.0
	var want := 0.0
	if absf(dx) > 40.0:
		want = signf(dx) * minf(560.0, absf(dx) * 3.0)
	vx = move_toward(vx, want, 2400.0 * dt)
	# (v0.33) o Luke não anda mais no ar: para na beira e salta o abismo quando o Ren já está do outro lado
	if level.ground_at(global_position.x + signf(vx) * 34.0 + vx * dt) > 5000.0 and absf(vx) > 1.0 and level.ground_at(global_position.x) < 5000.0:
		var s := signf(vx)
		var x := global_position.x + s * 40.0
		while level.ground_at(x) > 5000.0 and absf(x - global_position.x) < 700.0:
			x += s * 20.0
		x += s * 50.0
		vx = 0.0
		if pisa and level.ground_at(x) < 5000.0 and (target.global_position.x - x) * s > -60.0:
			_salto_de = global_position
			_salto_para = Vector2(x, level.piso_em(x))
			_salto_t = 0.0
			spr.set_facing(int(s))
			return
	global_position.x += vx * dt
	var gy: float = level.piso_em(global_position.x)
	if gy > 5000.0:
		gy = global_position.y
	global_position.y = move_toward(global_position.y, gy, 1100.0 * dt)
	if absf(vx) > 30.0:
		spr.play_anim("run", false, clampf(absf(vx) / 400.0, 0.7, 1.4))
		spr.set_facing(1 if vx > 0 else -1)
	else:
		spr.play_anim("idle")
		spr.set_facing(1 if target.global_position.x > global_position.x else -1)
	_bark -= dt
	if _bark <= 0.0:
		_bark = randf_range(9.0, 18.0)
		if not level.frozen:
			Game.sfx("bark", -16.0)
