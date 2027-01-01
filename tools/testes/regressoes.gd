extends Node
# Defeitos que a revisão da v0.43 achou: cada um vira teste para não voltar.
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("  ok     " if c else "  FALHOU ") + t)
	if not c: falhas += 1
func q(n: int) -> void:
	for i in range(n): await get_tree().physics_frame
func fase(id: String, cp := -1.0):
	while Game._going: await q(1)
	Game.data["cp"] = {} if cp < 0.0 else {"fase": id, "x": cp}
	Game.mark("intro_" + id)
	Game.goto("level", id)
	for i in range(1200):
		await q(1)
		var l = Game.current
		if l != null and l.get("level_id") == id and l.get("player") != null and not Game._going: break
	var lv = Game.current
	await q(10)
	lv.frozen = false; lv.player.locked = false
	return lv
func toque(h, pos: Vector2, dedo := 3, aperta := true) -> void:
	var e := InputEventScreenTouch.new()
	e.index = dedo; e.position = pos; e.pressed = aperta
	h._input(e)

func _ready() -> void:
	await q(5)
	while Game.current == null or Game._going: await q(1)
	await q(30)
	Game.new_game()
	Game.data["poderes"] = ["furia", "jade", "vazio", "coleta", "reflexo"]
	Game.data["vencidos"] = ["baku", "xui", "wu", "kairen"]
	Game.mark("luke_salvo")
	# 1) jogo salvo antigo num lugar que virou abismo
	for c in [["zafir", 5400.0], ["porto", 5450.0]]:
		var a = await fase(c[0], c[1])
		await q(90)
		if a.player.hp < Game.hp_max():
			print("  dbg x=%d hp=%d chao=%s perto=%s" % [a.player.global_position.x, a.player.hp, a.player.is_on_floor(), get_tree().get_nodes_in_group("foes").filter(func(f): return absf(f.global_position.x - a.player.global_position.x) < 700.0).map(func(f): return [f.get("kind"), int(f.global_position.x)])])
		ok(a.player.hp == Game.hp_max() and a.ground_at(a.player.global_position.x) < 5000.0 and a.player.is_on_floor(), c[0] + ": jogo salvo no altar antigo começa em terra firme")
	# 2) cair virado para trás volta para o chão
	var lv = await fase("zafir")
	var p = lv.player
	for lado in [-1, 1]:
		p.invuln = 0.0; p.hp = Game.hp_max()
		lv._safe_x = 4998.0; p.facing = lado
		lv._fell()
		ok(lv.ground_at(p.global_position.x) < 5000.0, "queda olhando para %d volta ao chão" % lado)
	# 3) lanterna de descanso com inimigo perto não rouba o golpe
	for f in get_tree().get_nodes_in_group("foes"):
		if f != lv.boss: f.remove_from_group("foes"); f.queue_free()
	await q(3)
	p.global_position = Vector2(5760.0, lv.GY - 2.0)
	await q(3)
	ok(lv._near_interactable() != null, "sem inimigo a lanterna aceita descanso")
	var e = lv.spawn_enemy("veu", 5900.0, lv.GY); e.hold = true
	await q(2)
	ok(lv._near_interactable() == null, "com inimigo perto, ESPADA é golpe")
	# 4) botão do Luke: todo toque no desenho é dele
	Game.toque = true
	var h = lv.hud
	h.show_controls = true; h._layout()
	var b: Dictionary = h.BTN["luke"]
	var certos := 0; var total := 0
	for i in range(-3, 4):
		for j in range(-3, 4):
			var d: Vector2 = Vector2(i, j) / 3.0 * b["r"]
			if d.length() > b["r"]: continue
			total += 1
			h.release_all()
			toque(h, b["pos"] + d)
			if h._stick_finger == -1 and h._fingers.get(3, "") == "luke": certos += 1
	h.release_all()
	ok(certos == total and total > 20, "botão do Luke: %d de %d toques" % [certos, total])
	toque(h, h.STICK_C + Vector2(40, 0)); ok(h._stick_finger == 3, "o direcional continua do direcional"); h.release_all()
	# 5) chefe parado antes da luta não leva fraqueza; golpe de verdade solta centelha com cor
	lv = await fase("luaroxa"); p = lv.player
	var ch = lv.boss
	ok(not ch.fraqueza("vazio") and ch.hp == ch.hp_max and ch.state == "intro", "fraqueza não alcança o chefe antes da luta")
	ok(load("res://src/impacto.gd").cor_de(ch).a > 0.9 and load("res://src/impacto.gd").cor_de(ch).r > 0.5, "centelha do chefe tem cor")
	p.hit_done = {}; p._hit_check(1, ch.hurt_rect(), "katana")
	ok(ch.hp == ch.hp_max - 1, "golpe de verdade acerta o chefe")
	# 6) retrato do poder não atropela o tempo parado do golpe final
	lv._arena_on = true
	lv.super_cutin("TESTE")
	ch.finalizando = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(1.2, true, false, true).timeout
	ok(Engine.time_scale < 0.5, "retrato respeita o golpe final")
	ch.finalizando = false; Engine.time_scale = 1.0
	# 7) toda fraqueza prometida na campanha é possível
	var FR = load("res://src/fraquezas.gd")
	ok(FR.DE["kairen"] == "furia", "Kairen cai para um poder que o jogador já tem")
	print("RESULTADO: " + ("PASSOU" if falhas == 0 else "FALHOU (%d)" % falhas))
	get_tree().quit()
