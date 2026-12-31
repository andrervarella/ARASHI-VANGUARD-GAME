extends Node
# Teste dos chefes (v0.43): fraqueza, brecha própria e golpe final de cada um. Sempre termina, com ou sem toque.
var falhas := 0
const F := {"baku": "torii", "xui": "palacio", "wu": "mosteiro", "kairen": "porto", "mei": "laminas", "shuyin": "zafir", "seiran": "luaroxa", "shin": "fortaleza"}
func ok(c: bool, t: String) -> void:
	print(("  ok     " if c else "  FALHOU ") + t)
	if not c: falhas += 1
func q(n: int) -> void:
	for i in range(n): await get_tree().physics_frame
func arena(id: String):
	Game.data["cp"] = {}
	Game.data["vencidos"] = []
	Game.data["mortes"] = {}
	for k in ["chefe_" + id, "intro_" + F[id], "dica_brecha", "dica_duelo", "carmesim_awaken"]: Game.mark(k)
	while Game._going: await q(1)
	Game.goto("level", F[id])
	for i in range(1200):
		await q(1)
		var l = Game.current
		if l != null and l.get("level_id") == F[id] and l.get("player") != null and l.boss != null: break
	var lv = Game.current
	lv._carm_done = true
	await q(20)
	lv.frozen = false
	lv.player.locked = false
	lv.player.global_position = Vector2(lv.arena_x0 + 420.0, lv.GY - 2.0)
	for i in range(1200):
		await q(1)
		lv.frozen = false
		if i == 700 and lv.boss.state == "intro": lv.boss.start()   # as conversas da fase não interessam aqui
		if lv.boss.state != "intro": break
	return lv

func _ready() -> void:
	await q(5)
	while Game.current == null or Game._going: await q(1)
	await q(30)
	Game.new_game()
	Game.data["poderes"] = ["furia", "jade", "vazio", "coleta", "reflexo", "ilusao", "aereo", "carmesim"]
	var FR = load("res://src/fraquezas.gd")
	var so := OS.get_cmdline_user_args()
	for id in F:
		if so.has("--so") and so[so.find("--so") + 1] != id: continue
		var lv = await arena(id)
		var b = lv.boss
		var p = lv.player
		ok(b.state != "intro" and b.quem == id, id + ": luta começou")
		p.invuln = 9999.0
		# poder errado não faz nada
		var h0: int = b.hp
		if id == "shin":
			ok(not b.fraqueza("furia"), "shin: fora do pecado nenhum poder vale")
			b.state = "pecado"; b.t = 0.0; b._agora = ["soberba"]
			ok(not b.fraqueza("furia") and b.fraqueza("vazio"), "shin: só o poder do pecado da vez")
		else:
			var errado := "furia" if FR.DE[id] != "furia" else "jade"
			ok(not b.fraqueza(errado) and b.hp == h0, id + ": poder errado não abre")
			ok(b.fraqueza(FR.DE[id]) and FR.conhecida(id), id + ": fraqueza abre e fica anotada")
		ok(b.hp < h0 and b.damage_mult() == 2.0 and b.brecha_t > 2.0, id + ": exposto e ferido")
		ok(not b.fraqueza("vazio" if id == "shin" else FR.DE[id]), id + ": não dá para repetir em seguida")
		var h1: int = b.hp
		b.take_hit(2, 1, "katana")
		ok(h1 - b.hp == 5, id + ": dano x2,5 na brecha (%d)" % (h1 - b.hp))
		for i in range(300):
			lv.frozen = false
			await q(1)
		ok(b.brecha_t <= 0.0 and b.damage_mult() < 2.5, id + ": a brecha fecha e a luta segue (%s)" % b.state)
		b.brecha_cd = 0.0
		await brecha(id, lv, b, p)
		# golpe final: ímpares com toque perfeito, pares sem toque nenhum
		b.brecha_t = 0.0
		var viu := [false]
		b.defeated.connect(func(): viu[0] = true)
		if b.state in ["mergulho"]: await q(60)
		b.take_hit(9999, 1, "teste")
		ok(b.finalizando and not b.dead, id + ": o tempo para para o golpe final")
		var com: bool = id in ["baku", "wu", "mei", "shin"]
		p.hp = 2
		var g = lv.get_children().filter(func(c): return c.get_script() and c.get_script().resource_path.ends_with("golpe_final.gd"))
		if com:
			g[0].t = 1.15 * 0.75
			g[0]._solto = true
			lv.hud.attack_down = true
			lv.hud.set_process(false)
		var ini := Time.get_ticks_msec()
		while Time.get_ticks_msec() - ini < 4000:
			await get_tree().process_frame
			if b.dead: break
		lv.hud.set_process(true)
		ok(b.dead and (not p.locked or id == "shin"), id + ": cai " + ("com corte perfeito" if com else "sozinho, sem toque"))
		if com: ok(p.hp == 5 and p.ki >= 99.0, id + ": corte perfeito devolve vida e Ruptura (%d, %d)" % [p.hp, p.ki])
		for i in range(1500):
			await get_tree().process_frame
			if viu[0]: break
		ok(viu[0], id + ": a vitória é registrada")
		await q(5)
	print("RESULTADO " + ("PASSOU" if falhas == 0 else "FALHOU"))
	get_tree().quit(0 if falhas == 0 else 1)

func brecha(id: String, lv, b, p) -> void:
	match id:
		"baku":
			b.state = "idle"; b.t = 0.0; b._begin_leap()
			for i in range(200):
				await q(1)
				if b.state == "leap" and b.velocity.y > 900.0: p.global_position.x = clampf(b._land_x + 150.0, lv.arena_x0 + 60, lv.arena_x1 - 60)
				if b.state in ["landed", "tired"]: break
		"xui":
			b.state = "idle"; b._prato(); await q(45)
			var a = get_tree().get_nodes_in_group("prato")
			ok(a.size() == 1, "xui: o prato podre cai")
			if a.size() == 1: a[0].hit_by("katana")
			for i in range(60): await get_tree().process_frame
		"wu":
			b._medita(); b.take_hit(1, 1, "katana")
			ok(b.brecha_t <= 0.0, "wu: golpe comum não acorda")
			b.take_hit(4, 1, "carga")
		"kairen":
			b.state = "idle"; b._reliquias(); await q(3)
			var r = get_tree().get_nodes_in_group("enemy_shot").filter(func(s): return s.kind == "reliquia")
			ok(r.size() > 0, "kairen: relíquias no ar")
			r[0].global_position = p.global_position + Vector2(p.facing * 70.0, -90.0)
			p.hit_done = {}; p._hit_check(1, Rect2(p.global_position + Vector2(-150, -160), Vector2(300, 160)), "katana")
			for i in range(60): await get_tree().process_frame
		"mei":
			b.state = "clones"; b.t = 0.0; b._clones = 2; b._poe_espelho(); await q(2)
			for i in range(3): b._esp.hit_by("katana")
		"shuyin":
			b.global_position.x = p.global_position.x + 200.0; p.state = "roll"; p.roll_t = 0.3; b._encanto()
		"seiran":
			b.state = "alto"; b.global_position.y = lv.GY - 165.0
			for i in range(3): b.take_hit(1, 1, "katana")
		"shin":
			b.state = "pecado"; b._agora = ["ira"]; b.fraq_cd = 0.0; b.fraqueza("coleta")
	lv.frozen = false
	ok(b.brecha_t > 1.0 and b.damage_mult() == 2.0, id + ": brecha própria abre (%s)" % b.state)
	await q(30)
