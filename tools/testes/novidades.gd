extends Node
# Teste da v0.43: brincadeira de cada fase, itens novos, famílias, comando do Luke, última noite.
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("  ok     " if c else "  FALHOU ") + t)
	if not c: falhas += 1
func q(n: int) -> void:
	for i in range(n): await get_tree().physics_frame
func fase(id: String):
	while Game._going: await q(1)
	Game.data["cp"] = {}
	Game.mark("intro_" + id)
	Game.goto("level", id)
	await q(10)
	while Game._going or Game.current == null or Game.current.get("level_id") != id or Game.current.player == null: await q(1)
	var lv = Game.current
	if id != "vigilia":
		for ev in lv.D["events"]: lv._events_done[ev[1]] = true   # sem conversas no meio do teste
	for am in lv.D.get("emboscadas", []): lv._amb_done[am["x"]] = true
	await q(10)
	for f in get_tree().get_nodes_in_group("foes"):
		if f != lv.boss: f.remove_from_group("foes"); f.queue_free()
	await q(5)
	lv.frozen = false
	lv.player.locked = false
	lv.player.invuln = 9999.0
	return lv
func bota(p, x: float, y := 0.0) -> void:
	p.global_position = Vector2(x, p.level.GY - 3.0 - y); p.velocity = Vector2.ZERO; p.state = "normal"
func de(lv, k: String) -> Array:
	return lv.brinca.itens.filter(func(o): return o["k"] == k)

func _ready() -> void:
	await q(5)
	while Game.current == null or Game._going: await q(1)
	await q(30)
	Game.new_game()
	# ---- Torii: arranque encadeado ----
	var lv = await fase("torii")
	var p = lv.player
	bota(p, 3930.0); await q(5)
	for g in de(lv, "vento"):
		bota(p, g["x"] - 60.0); p.arr_cd = 0.0; p._start_arranque(1.0); await q(12)
	ok(Game.seen("vento_torii"), "torii: três portões no arranque chamam o vento")
	# ---- itens de movimento ----
	Game.data["itens"] = ["sandalia"]
	bota(p, 700.0)
	var e = lv.spawn_enemy("guarda", 800.0, lv.GY - 2.0); e.hold = true; await q(4)
	var h: int = e.hp
	p.arr_cd = 0.0; p._start_arranque(1.0); await q(40)
	ok(e.hp < h, "Sandálias: o rastro do arranque queima")
	Game.data["itens"] = ["sandalia", "pena"]
	bota(p, 500.0); await q(5)
	ok(Game.familia_ativa("vento") and p.arr_ar == 2, "Família do Vento: dois arranques no ar")
	Game.data["itens"] = ["colar_protetor"]
	p._sem_apanhar = 8.95; await q(8)
	ok(p.veu, "Colar: o véu acende depois de um tempo sem apanhar")
	h = p.hp; p.invuln = 0.0; p.take_damage(2, p.global_position.x + 40.0, e)
	ok(p.hp == h and not p.veu, "Colar: o véu segura um golpe e se quebra")
	Game.data["itens"] = ["coroa_pontas"]
	p.invuln = 0.0; e.global_position.x = p.global_position.x + 80.0; var he: int = e.hp
	p.take_damage(1, e.global_position.x, e)
	ok(not is_instance_valid(e) or e.dead or e.hp == he - 2, "Coroa: quem fere de perto se fere")
	await q(40); p.invuln = 9999.0
	Game.data["itens"] = ["contas"]
	var e2 = lv.spawn_enemy("monge", p.global_position.x + 180.0, lv.GY - 2.0); e2.hp = 90; e2.hold = true; await q(4)
	p.badalada(250.0, 1.0)
	ok(e2.stun_t > 0.5, "Rosário: a badalada atordoa")
	Game.data["itens"] = ["fio"]
	bota(p, 500.0); await q(3); p.combo = 4; p.combo_window = 1.0; p.seq.clear(); p._start_attack(true); await q(22)
	ok(lv.get_children().any(func(c): return c.get_script() and c.get_script().resource_path.ends_with("onda.gd")), "Fio: o 5º golpe solta a onda")
	Game.data["itens"] = ["fio", "luva", "sino", "anel", "espelho_obsidiana", "manto_reflexo", "talisma", "omamori"]
	ok(["brasa", "sino", "espelho", "escudo"].all(func(f): return Game.familia_ativa(f)) and not Game.familia_ativa("vento"), "famílias contam certo")
	var semf := []
	for k in Game.ITEMS:
		if Game.familia_de(k) == "": semf.append(k)
	ok(semf.is_empty(), "todo item tem família %s" % [semf])
	# ---- Luke ----
	Game.data["itens"] = []
	for f in get_tree().get_nodes_in_group("foes"):
		if f != lv.boss: f.remove_from_group("foes"); f.queue_free()
	for k in get_tree().get_nodes_in_group("pickup"): k.queue_free()
	await q(3)
	bota(p, 500.0); lv.luke.global_position = Vector2(420, lv.GY); p.hp = 3; p.ki = 0.0
	lv.spawn_pickup("ki", Vector2(900.0, lv.GY - 60.0)); await q(3)
	lv.luke.mandar(); await q(150)
	ok(p.ki > 30.0 and not lv.luke.pronto(), "Luke busca o item solto e depois descansa")
	lv.luke.cd = 0.0
	var e3 = lv.spawn_enemy("guarda", 900.0, lv.GY - 2.0); await q(3)
	lv.luke.mandar(); await q(70)
	ok(e3.encanto_t > 0.0 and e3.isca == lv.luke, "Luke distrai o inimigo")
	await q(330)
	ok(e3.encanto_t <= 0.0 and lv.luke._ordem == "", "e volta para o Ren")
	# ---- Palácio: mesa ----
	lv = await fase("palacio"); p = lv.player
	var m = de(lv, "mesa")[0]
	bota(p, m["x"] - 120.0)
	var s1 = lv.spawn_enemy("servo", m["x"] + 260.0, lv.GY - 2.0); s1.hold = true; s1.hp = 20; await q(4)
	m["n"].hit_by("katana"); ok(m["v"] == 0.0, "palácio: a espada não move a mesa")
	await get_tree().create_timer(0.25, true, false, true).timeout
	OS.delay_msec(220)
	p.facing = 1; m["n"].hit_by("chute"); await q(90)
	ok(s1.hp <= 16 and m["k"] == "fim", "palácio: a mesa chutada varre o servo e se quebra")
	# ---- Mosteiro: sinos ----
	lv = await fase("mosteiro"); p = lv.player
	var si := de(lv, "sino"); si.sort_custom(func(a, b): return a["a"][4] < b["a"][4])
	lv.brinca._toca(si[2]); ok(lv.brinca._sinos == 0 and is_instance_valid(lv.brinca._lacre), "mosteiro: fora de ordem não abre")
	for s in si: lv.brinca._toca(s)
	await q(5)
	ok(get_tree().get_nodes_in_group("breakable").filter(func(b): return b.kind == "lacre").is_empty(), "mosteiro: do menor ao maior, o lacre cai")
	# ---- Porto: balsas ----
	lv = await fase("porto"); p = lv.player
	var ba := de(lv, "balsa")
	var firme := true
	for b in ba:
		bota(p, b["x"], 60.0); await q(70)
		if not p.is_on_floor():
			firme = false
			print("   balsa ", b["x"], " ", p.global_position, " ", b["c"].position, " ", lv.frozen)
	ok(firme and ba[2]["peso"] > 0.9, "porto: as três balsas seguram o Ren e afundam um pouco")
	var l1 = lv.spawn_enemy("ladrao", 5220.0, lv.GY + 30.0); await q(120)
	ok(not is_instance_valid(l1) or l1.dead, "porto: inimigo na água sai da luta")
	bota(p, 5220.0, -30.0); await q(100)
	ok(p.global_position.y < lv.GY + 20.0, "porto: Ren que cai volta ao cais")
	# ---- Cerco: moradores ----
	lv = await fase("cerco"); p = lv.player
	for o in de(lv, "morador"):
		bota(p, o["x"] - 60.0); await q(5)
	ok(lv.brinca._salvos == 3, "cerco: três moradores salvos")
	# ---- Lâminas: espelho ----
	lv = await fase("laminas"); p = lv.player
	var es := de(lv, "espelho")
	var falso = es.filter(func(o): return int(o["a"][3]) != lv.brinca._certo)[0]
	lv.brinca._olha(falso); await q(3)
	ok(is_instance_valid(lv.brinca._lacre) and get_tree().get_nodes_in_group("foes").size() >= 1, "lâminas: o falso solta um reflexo")
	lv.brinca._olha(es.filter(func(o): return int(o["a"][3]) == lv.brinca._certo)[0]); await q(5)
	ok(lv.brinca._lacre == null, "lâminas: o verdadeiro abre o caminho")
	# ---- Zafir: miragem ----
	lv = await fase("zafir"); p = lv.player
	var mi := de(lv, "miragem"); var on := false; var off := false; var buraco := false
	for i in range(230):
		await q(1)
		if mi[0]["cs"].disabled: off = true
		else: on = true
		if mi[0]["cs"].disabled and mi[1]["cs"].disabled: buraco = true
	ok(on and off and not buraco, "zafir: aparecem e somem, e sempre há uma firme")
	# ---- Lua Roxa: luar ----
	lv = await fase("luaroxa"); p = lv.player
	var alt := []
	for x in [4400.0, 4700.0]:
		bota(p, x); await q(6)
		p.velocity.y = -900.0; p.global_position.y -= 6.0
		var mny: float = p.global_position.y
		p.set_meta("t", 1)
		for i in range(90):
			lv.hud.jump_down = true
			await q(1); mny = minf(mny, p.global_position.y)
		alt.append(lv.GY - mny)
	ok(alt[1] > alt[0] * 1.3, "lua roxa: no luar o pulo vai mais alto (%d x %d)" % alt)
	# ---- lugares revisitados ----
	Game.data["vencidos"] = ["wu", "mei"]
	lv = await fase("mosteiro")
	ok(get_tree().get_nodes_in_group("breakable").filter(func(b): return b.kind == "lacre").is_empty(), "terra libertada: sem lacre no caminho")
	# ---- a última noite ----
	Game.data["vencidos"] = ["baku", "xui", "wu", "kairen", "mei", "shuyin", "seiran"]
	lv = await fase("vila")
	ok(lv._trofeus.size() == 7, "refúgio: uma conquista de cada terra")
	Game.data["etapa"] = "vigilia"
	lv = await fase("vigilia"); p = lv.player
	bota(p, 1000.0); await q(5)
	lv.try_interact()
	for i in range(6000):
		if i % 8 == 0 and lv != null and is_instance_valid(lv) and lv.dlg and lv.dlg.visible: _enter()
		await q(1)
		if Game.data["etapa"] == "fortaleza": break
	ok(Game.data["etapa"] == "fortaleza", "a última noite termina e leva à Fortaleza")
	print("RESULTADO " + ("PASSOU" if falhas == 0 else "FALHOU"))
	get_tree().quit(0 if falhas == 0 else 1)

func _enter() -> void:
	for pr in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = KEY_ENTER
		ev.pressed = pr
		Input.parse_input_event(ev)
