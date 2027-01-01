extends Node
# Teste do pacote "sensação de impacto" (v0.42): esmagamento, rastro, centelhas, queda, sombra, foco e cor.
# O esmagamento anda em tempo real; por isso o teste espera em milissegundos, não em quadros.
var falhas := []
func ok(c: bool, t: String) -> void:
	print(("  ok     " if c else "  FALHOU ") + t)
	if not c: falhas.append(t)
func quadros(n: int) -> void:
	for i in range(n): await get_tree().physics_frame
func ms(n: int) -> void:
	var a := Time.get_ticks_msec()
	while Time.get_ticks_msec() - a < n: await get_tree().process_frame
func centelhas(lv) -> Array:
	return lv.get_children().filter(func(c): return c is CPUParticles2D and c.one_shot)
func limpa(lv) -> void:
	for f in get_tree().get_nodes_in_group("foes"): f.remove_from_group("foes"); f.queue_free()
	await quadros(3)

func _ready() -> void:
	while Game.current == null or Game.current.get("player") == null: await get_tree().process_frame
	var lv = Game.current
	var p = lv.player
	await quadros(20)
	await limpa(lv)
	# 1) inimigo comum: amassa e volta à escala certa
	var e = lv.spawn_enemy("monge", p.global_position.x + 260.0, p.global_position.y)
	e.hold = true; e.hp = 50
	await quadros(4)
	var b: Vector2 = e.spr.scale
	e.take_hit(1, 1, "katana"); await get_tree().process_frame; await get_tree().process_frame
	var leve: float = 1.0 - e.spr.scale.y / b.y
	await ms(160)
	ok(leve > 0.02 and e.spr.scale.is_equal_approx(b), "golpe leve amassa (%.2f) e volta à escala" % leve)
	e.take_hit(5, 1, "carga"); await get_tree().process_frame; await get_tree().process_frame
	var forte: float = 1.0 - e.spr.scale.y / b.y
	for i in range(6): e.take_hit(1, 1, "katana"); await ms(12)
	await ms(160)
	ok(forte > leve, "golpe pesado amassa mais (%.2f)" % forte)
	ok(e.spr.scale.is_equal_approx(b), "seis golpes emendados não deformam o inimigo para sempre")
	# 2) queda: nasce, assenta deitado no chão, some; o inimigo sai da luta na hora
	var viu := [false]
	e.defeated.connect(func(): viu[0] = true)
	e.take_hit(999, 1, "carga")
	var q = get_tree().get_nodes_in_group("queda")
	ok(viu[0] and q.size() == 1 and not e.spr.visible, "vencido: luta liberada na hora e corpo caindo")
	var c = q[0]; var x0: float = c.global_position.x; var quique := false; var baixo := false; var vy := 0.0
	var ang := 0.0; var y := 0.0
	for i in range(110):
		await quadros(1)
		if not is_instance_valid(c): break
		if vy > 200.0 and c.v.y < 0.0: quique = true
		vy = c.v.y; ang = c.rotation; y = c.global_position.y
		if c._parado > 0.0: baixo = true; break
	ok(quique and baixo and absf(cos(ang)) < 0.15, "quica e termina deitado")
	ok(absf(y + c.meia_w - lv.GY) < 12.0 and c.global_position.x > x0 + 5.0, "termina em cima do chão (há um bloco logo à frente), empurrado na direção do golpe (dy %.0f, dx %.0f)" % [y + c.meia_w - lv.GY, c.global_position.x - x0])
	await quadros(80)
	ok(get_tree().get_nodes_in_group("queda").is_empty(), "o corpo some e não fica acumulando")
	var angs := {}
	for i in range(12):
		var k = lv.spawn_enemy("guarda", p.global_position.x + 300.0, p.global_position.y); k.hold = true
		await quadros(2)
		k.take_hit(999, 1, "katana")
		for z in get_tree().get_nodes_in_group("queda"): angs[snappedf(z.alvo, 0.001)] = true
	ok(get_tree().get_nodes_in_group("queda").size() <= 6, "no máximo 6 corpos ao mesmo tempo")
	ok(angs.size() >= 8, "cada queda sai um pouco diferente (%d em 12)" % angs.size())
	var s = lv.spawn_enemy("espirito", p.global_position.x + 300.0, p.global_position.y - 60.0)
	await quadros(260)   # o corpo mais demorado some em até 3,2 s
	if is_instance_valid(s): s.take_hit(999, 1, "katana")
	ok(get_tree().get_nodes_in_group("queda").is_empty(), "espírito se desfaz no ar, sem corpo")
	await limpa(lv)
	var m = lv.spawn_enemy("miragem", p.global_position.x + 300.0, p.global_position.y)
	m.hold = true
	await quadros(2)
	m.spr.modulate.a = 0.0
	m.take_hit(999, 1, "katana")
	var qm = get_tree().get_nodes_in_group("queda")
	ok(qm.size() == 1 and qm[0]._s.self_modulate.a == 1.0, "Guarda da Miragem vencida enquanto sumida: o corpo aparece")
	await quadros(130)
	# 3) rastro: no máximo 3 cópias por golpe e todas somem
	await quadros(60)
	var mx := 0
	p._press("S", true)
	for i in range(40):
		await quadros(1)
		mx = maxi(mx, lv.get_children().filter(func(c2): return c2 is Sprite2D and c2.z_index == -1).size())
	ok(p._rst_n == 3 and mx >= 2 and mx <= 3, "rastro do golpe: %d cópias" % mx)
	await quadros(60)
	ok(lv.get_children().filter(func(c2): return c2 is Sprite2D and c2.z_index == -1).is_empty(), "o rastro some")
	# 4) Ren leva golpe: amassa, solta 6 a 10 centelhas (cor de brasa, não vermelho) e volta à escala
	for z in centelhas(lv): z.free()
	p.invuln = 0.0; p.locked = false; p.state = "normal"; p.guarding = false
	p.take_damage(1, p.global_position.x + 50.0)
	var cs := centelhas(lv)
	ok(cs.size() == 1 and cs[0].amount >= 6 and cs[0].amount <= 10 and cs[0].gravity.y > 0.0 and cs[0].color.g > 0.5, "centelhas no Ren")
	await quadros(2)
	var am: bool = p.spr.scale.y < 0.99
	await ms(200); await quadros(2)
	ok(am and p.spr.scale == Vector2.ONE, "Ren amassa e volta à escala")
	# 5) cor por fase e foco das cenas
	ok(lv._cor_mat != null, "a fase tem correção de cor")
	var F: Dictionary = load("res://src/focos.gd").F
	var faltam := F.keys().filter(func(n): return not ResourceLoader.exists("res://assets/story/%s.jpg" % n) or F[n].size() > 3)
	ok(faltam.is_empty(), "os %d focos apontam para pinturas que existem" % F.size())
	print("RESULTADO: " + ("PASSOU" if falhas.is_empty() else "FALHOU"))
	get_tree().quit(0 if falhas.is_empty() else 1)
