extends Node
# v0.44: arena que muda na metade da luta, luz dos poderes e plano do meio. Nada pode sobrar depois da luta.
const F := {"baku": "torii", "xui": "palacio", "wu": "mosteiro", "kairen": "porto", "executor": "cerco", "mei": "laminas", "shuyin": "zafir", "seiran": "luaroxa", "shin": "fortaleza"}
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("  ok     " if c else "  FALHOU ") + t)
	if not c: falhas += 1
func q(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func _ready() -> void:
	await q(5)
	while Game.current == null or Game._going: await q(1)
	await q(30)
	Game.new_game()
	Game.data["poderes"] = ["furia", "jade", "vazio", "coleta", "reflexo", "ilusao", "aereo", "carmesim"]
	for id in F:
		Game.data["cp"] = {}; Game.data["vencidos"] = []; Game.data["mortes"] = {}
		for k in ["chefe_" + id, "intro_" + F[id], "dica_brecha", "dica_duelo", "carmesim_awaken"]: Game.mark(k)
		while Game._going: await q(1)
		Game.goto("level", F[id])
		for i in range(1200):
			await q(1)
			var l = Game.current
			if l != null and l.get("level_id") == F[id] and l.get("player") != null and l.boss != null: break
		var lv = Game.current; var p = lv.player; var b = lv.boss
		lv._carm_done = true
		await q(20)
		lv.frozen = false; p.locked = false; p.invuln = 9999.0
		ok((lv._meio != null) == (F[id] != "cerco"), id + ": plano do meio no lugar certo")
		if lv._meio:
			var PM = lv._meio.P[F[id]][0].map(func(x): return x[0]) if lv._meio.P.has(F[id]) else lv._meio.P2[F[id]]["perto"] + lv._meio.P2[F[id]]["longe"]
			ok(PM.filter(func(x): return x in ["props/lanterna_desejo", "props/estandarte", "props/espelho", "props/sino_grande", "props/caixas_porto", "props/barris"]).is_empty(), id + ": nenhuma peça do fundo imita objeto de golpear")
			var pior := 0.0; var em_buraco := 0
			for x in lv._meio._pecas:
				var ant: float = lv._meio.alfa(x, 0.0)
				for cx in range(0, int(lv.D["largura"]), 10):
					var a: float = lv._meio.alfa(x, float(cx))
					pior = maxf(pior, absf(a - ant)); ant = a
					if x[2] != lv._meio._longe and a > 0.02 and lv.ground_at(x[0].position.x + cx * lv._meio.K) > 5000.0 and x[0].position.x + cx * lv._meio.K < lv.D["largura"]: em_buraco += 1
			ok(em_buraco == 0, id + ": nenhuma peça em pé sobre buraco")
			ok(pior < 0.06, id + ": nenhuma peça surge ou some de repente (%.3f por 10 px)" % pior)
		p.global_position = Vector2(lv.arena_x0 + 420.0, lv.GY - 2.0)
		for i in range(1200):
			await q(1); lv.frozen = false
			if i == 700 and b.state == "intro": b.start()
			if b.state != "intro": break
		await q(5)
		ok(lv._viva == null, id + ": a arena começa normal")
		b.hp = int(b.hp_max / 2) + 1; b.take_hit(2, 1, "katana")
		for i in range(200):
			lv.frozen = false; await q(1)
		ok(lv._viva != null and is_instance_valid(lv._viva) and lv._viva.k > 0.95, id + ": a arena muda na metade da vida")
		if id == "shin":
			b.state = "pecado"; b._agora = ["gula"]; b.t = 0.0
			await q(30)
			ok(lv._viva._sinais.size() == 7 and lv._viva._sinais["gula"].modulate.a > lv._viva._sinais["ira"].modulate.a + 0.2, "shin: o sinal do pecado da vez acende")
		for i in range(7): b.shoot(p.global_position + Vector2(300, -300), Vector2.ZERO, {"kind": "ember", "grav": 0.0, "life": 1.0})
		b.shoot(Vector2(p.global_position.x, -900), Vector2.ZERO, {"kind": "mao", "life": 0.3})
		await q(2)
		ok(load("res://src/fx.gd").tex("mao").get_width() > 1, "a mão de Kairen tem desenho")
		ok(lv._luzes.acesas() > 0 and lv._luzes.get_child_count() <= 4, id + ": no máximo 4 luzes (%d)" % lv._luzes.get_child_count())
		Game.efeitos = 1
		lv._luzes.apaga(); await q(2)
		lv.luz(p, Color.RED); await q(2)
		ok(lv._luzes.get_child_count() == 0, id + ": no modo leve nenhuma luz acende")
		Game.efeitos = 0
		var v = lv._viva; var mat = lv._bg.material
		lv._on_boss_defeated()
		for i in range(200):
			lv.frozen = false; await q(1)
			if not is_instance_valid(v): break
		ok(not is_instance_valid(v) and float(mat.get_shader_parameter("k")) < 0.01, id + ": depois da vitória o céu volta ao normal")
		Engine.time_scale = 1.0
	print("RESULTADO: " + ("PASSOU" if falhas == 0 else "FALHOU (%d)" % falhas))
	get_tree().quit()
