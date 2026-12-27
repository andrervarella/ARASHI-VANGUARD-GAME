extends Node
# Testes automáticos de combate (não vão no jogo publicado). Rodam pelo gancho --diretor do boot.gd.
# --teste iframes            mede quantos instantes o rolamento e o pós-dano protegem
# --teste aviso --quem arqueiro|tocha --dist N --anda -1|0|1    1º ataque erra, 2º é de verdade
# --teste chefe --fase_chefe 1|2|3 --rolas "t:dir,..." --ate S   Ren só rola; registra cada golpe que entrou
var a: PackedStringArray
var modo := ""
var lv: Node
var p: Node
var t := 0.0
var passo := 0
var e: Node
var hp_ant := 0
var rolas: Array = []
var boss_t := -1.0
var pronto := false
var cont := 0
var soma := 0.0
var tiros := 0
var visto := {}
var dano := 0

func _arg(n: String, d := "") -> String:
	return a[a.find(n) + 1] if a.has(n) else d

func _ready() -> void:
	process_physics_priority = -100
	a = OS.get_cmdline_user_args()
	modo = _arg("--teste")
	seed(int(_arg("--semente", "1")))
	for r in _arg("--rolas").split(",", false):
		var q := r.split(":")
		rolas.append([float(q[0]), float(q[1])])

func _fim() -> void:
	set_physics_process(false)
	get_tree().quit()

func _physics_process(dt: float) -> void:
	if p == null or not is_instance_valid(p):
		var c := get_tree().get_nodes_in_group("cena")
		for n in c:
			if n.get("player") != null and n.get("arena_x0") != null:
				lv = n
				p = n.player
		return
	t += dt
	if not pronto:
		if t < 0.5:
			return
		pronto = true
		if modo != "chefe":
			for f in get_tree().get_nodes_in_group("foes"):
				f.remove_from_group("foes")
				f.queue_free()
	match modo:
		"iframes": _iframes(dt)
		"aviso": _aviso(dt)
		"chefe": _chefe(dt)
		"visual": _visual()

func _iframes(dt: float) -> void:
	passo += 1
	if passo < 5:
		return
	if passo == 5:
		p.invuln = 0.0
		p.hp = 8
		p._start_roll(1.0)
		cont = 0
		soma = 0.0
		return
	if visto.get("fase", 0) == 0:
		# um golpe por instante durante o rolamento
		var h: int = p.hp
		var st: String = p.state
		p.take_damage(1, p.global_position.x + 50.0)
		if p.hp == h:
			cont += 1
			soma += dt
		else:
			print("ROLAMENTO protegeu %d instantes = %.3f s (estado no 1º golpe que entrou: %s)" % [cont, soma, st])
			visto["fase"] = 1
			cont = 0
			soma = 0.0
	else:
		var h2: int = p.hp
		p.take_damage(1, p.global_position.x + 50.0)
		if p.hp == h2:
			cont += 1
			soma += dt
		else:
			print("POS-DANO protegeu %d instantes = %.3f s" % [cont, soma])
			_fim()

func _aviso(dt: float) -> void:
	if e == null:
		var quem := _arg("--quem")
		e = load("res://src/enemy.gd").new()
		e.level = lv
		if quem == "tocha":
			e.kind = "guarda"
			e.variant = "tocha"
		else:
			e.kind = quem
		e.position = Vector2(p.global_position.x + float(_arg("--dist", "400")), lv.GY - 4.0)
		lv.add_child(e)
		e.cd = 0.3
		hp_ant = p.hp
		return
	boss_t += dt
	lv.hud.move = float(_arg("--anda", "0")) if p.global_position.x > 5650.0 and p.global_position.x < 7150.0 else 0.0
	if a.has("--rastro") and Engine.get_physics_frames() % 20 == 0:
		print("  ", snappedf(boss_t, 0.01), " ", e.state, " cd=", snappedf(e.cd, 0.01), " dx=", int(e.global_position.x - p.global_position.x), " chao=", e.is_on_floor())
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		if not visto.has(s.get_instance_id()):
			visto[s.get_instance_id()] = true
			tiros += 1
			print("  t=%.2f tiro %d aviso=%s" % [boss_t, tiros, s.aviso])
		if tiros == 1 and s.aviso:
			var perto: float = (s.position - (p.global_position + Vector2(0, -69))).length()
			visto["perto"] = minf(visto.get("perto", 9999.0), perto)
			if p.hurt_rect().has_point(s.position):
				visto["cruzou"] = true
	if p.hp < hp_ant:
		print("  t=%.2f DANO no tiro %d" % [boss_t, tiros])
		if visto.get("d1") == null:
			visto["d1"] = tiros
		hp_ant = p.hp
		p.hp = 8
		hp_ant = 8
	if tiros >= 3 or boss_t > 14.0:
		print("RESULTADO %s dist=%s anda=%s: 1o dano no tiro %s, 1o tiro passou a %.0f px do peito, cruzou o corpo=%s" % [_arg("--quem"), _arg("--dist", "400"), _arg("--anda", "0"), visto.get("d1", "nenhum"), visto.get("perto", -1.0), visto.get("cruzou", false)])
		_fim()

func _chefe(dt: float) -> void:
	var b = lv.boss
	if b == null or b.state == "intro" or lv.frozen:
		lv.hud.move = 1.0 if b == null or not lv._arena_on else 0.0
		return
	if boss_t < 0.0:
		boss_t = 0.0
		var fz := int(_arg("--fase_chefe", "1"))
		if fz == 2:
			b.hp = int(b.hp_max * (0.6 if b.hp_max >= 90 else 0.5))
			b.on_hurt()
		elif fz == 3:
			b.hp = int(b.hp_max * 0.6); b.on_hurt()
			b.hp = int(b.hp_max * 0.3); b.on_hurt()
		p.hp = 8
		hp_ant = 8
		seed(int(_arg("--semente", "1")))
	lv.hud.move = 0.0
	boss_t += dt
	p.hp = 8 if p.hp == hp_ant else p.hp
	if visto.get("st") != b.state:
		visto["st"] = b.state
		print("ESTADO %.3f %s d=%.0f" % [boss_t, b.state, b.global_position.x - p.global_position.x])
	if p.hp < hp_ant:
		print("GOLPE %.3f %s" % [boss_t, b.state])
		if a.has("--piso") and boss_t > float(_arg("--piso")) + 0.001:   # a busca só quer o próximo golpe
			print("FIM")
			_fim()
	hp_ant = 8
	p.hp = 8
	while not rolas.is_empty() and boss_t >= rolas[0][0]:
		var r = rolas.pop_front()
		if p.state == "normal" and p.is_on_floor():
			p._start_roll(r[1])
	if boss_t > float(_arg("--ate", "20")):
		print("FIM")
		_fim()

# rola e depois leva um golpe (para olhar o azulado e o pisca na gravação)
func _visual() -> void:
	if a.has("--rastro") and passo % 5 == 0:
		print(passo, " ", p.state, " inv=", snappedf(p.invuln, 0.01), " mod=", p.spr.modulate)
	passo += 1
	if passo == 10:
		p._start_roll(1.0)
	elif passo == 50:
		p.take_damage(1, p.global_position.x + 50.0)
