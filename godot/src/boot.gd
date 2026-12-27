extends Node
# Cena inicial. Para testes: godot -- --go level torii  |  --go story abertura

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	# gravação de marketing: um "diretor" externo joga o Ren (marketing/gameplay-reel/); não vai no jogo publicado
	if a.has("--diretor"):
		get_tree().root.add_child.call_deferred(load(a[a.find("--diretor") + 1]).new())
	var i := a.find("--go")
	if i != -1 and a.size() > i + 2:
		if a.has("--power"):
			Game.data["poderes"] = ["furia", "jade", "carmesim", "vazio", "coleta", "reflexo", "ilusao", "aereo", "corrente"]
			Game.data["equipado"] = a[a.find("--power") + 1]
		if a.has("--vencidos"):
			Game.data["vencidos"] = Array(a[a.find("--vencidos") + 1].split(","))
		if a.has("--vistos"):
			Game.data["vistos"].append_array(Array(a[a.find("--vistos") + 1].split(",")))
		if a.has("--itens"):
			Game.data["itens"] = Array(a[a.find("--itens") + 1].split(","))
		if a.has("--resgatados"):
			Game.data["resgatados"] = ["torii:jaula_1", "torii:jaula_2", "torii:jaula_3", "palacio:jaula_1", "palacio:jaula_2", "palacio:jaula_3"]
		if a.has("--x"):
			Game.data["cp"] = {"fase": a[i + 2], "x": float(a[a.find("--x") + 1])}
		Game.goto.call_deferred(a[i + 1], a[i + 2])
		if a.has("--testopcoes"):
			Game.abrir_opcoes.call_deferred()
		if a.has("--testescolha"):
			_test_escolha(a[a.find("--testescolha") + 1])
		if a.has("--testpoder"):
			_test_poder()
		if a.has("--testcarmesim"):
			_test_carmesim()
		if a.has("--testcurativo"):
			_test_curativo()
		if a.has("--halfboss"):
			_half_boss_later()
		if a.has("--killboss"):
			_kill_boss_later(16.0 if a.has("--halfboss") else 4.0)
	elif a.has("--desafio"):
		Game.iniciar_desafio.call_deferred()
		if a.has("--killboss"):
			_mata_todos()
	elif _atalho_web():
		pass
	else:
		Game.goto.call_deferred("title")

# Link de teste para o dono: ?teste=fase3 começa no Refúgio como se Baku e Xui já tivessem
# caído (portas do Mosteiro de Wu e do Porto de Qinglong abertas). Substitui o jogo salvo.
func _atalho_web() -> bool:
	if not OS.has_feature("web"):
		return false
	var q = JavaScriptBridge.eval("window.location.search", true)
	# ?teste=desafio libera o Desafio dos Demônios na tela inicial
	if typeof(q) == TYPE_STRING and String(q).contains("teste=desafio"):
		Game.perfil["terminou"] = true
		Game.salvar_perfil()
		return false
	if typeof(q) != TYPE_STRING or not String(q).contains("teste=fase"):
		return false
	var f5 := String(q).contains("teste=fase5")
	var f9 := String(q).contains("teste=fase9")
	var f7 := String(q).contains("teste=fase7") or f9
	var f6 := String(q).contains("teste=fase6") or f7
	Game.new_game()
	Game.data["vencidos"] = ["baku", "xui"]
	Game.data["poderes"] = ["furia", "jade", "carmesim"]
	Game.data["itens"] = ["coracao", "pena"]
	if f5 or f6:
		# Wu e Kairen também vencidos: começa no Cerco do Refúgio (fase 5) ou depois dele (fase 6)
		Game.data["vencidos"] = ["baku", "xui", "wu", "kairen"]
		Game.data["poderes"] = ["furia", "jade", "carmesim", "vazio", "coleta"]
		Game.data["itens"] = ["coracao", "pena", "contas", "luva"]
		for v in ["quatro_chefes", "chefe_wu", "chefe_kairen", "sussurro_wu", "sussurro_kairen", "tetsu_wu", "tetsu_kairen", "aliado_mosteiro", "aliado_porto"]:
			Game.data["vistos"].append(v)
	if f6:
		for v in ["executor_vencido", "tetsu_morte", "chefe_executor", "intro_cerco", "cerco_meio"]:
			Game.data["vistos"].append(v)
	if f7:
		# v0.19: Mei também vencida — portas de Zafir (Shuyin) e da Lua Roxa (Seiran) abertas
		Game.data["vencidos"].append("mei")
		Game.data["poderes"].append("reflexo")
		Game.data["poderes"].append("corrente")
		Game.data["vistos"].append("forja_corrente")
		Game.data["itens"].append("manto_reflexo")
		for v in ["cinco_chefes", "chefe_mei", "sussurro_mei", "aliado_laminas", "intro_laminas", "tetsu_ausente"]:
			Game.data["vistos"].append(v)
	if f9:
		# v0.20: os sete vencidos — começa na Fortaleza de Shin-Oni (fase final)
		Game.data["vencidos"].append_array(["shuyin", "seiran"])
		Game.data["poderes"].append_array(["vazio", "coleta", "ilusao", "aereo"])
		Game.data["itens"].append_array(["leque_rubro", "manto_alado"])
		for v in ["seis_chefes", "sete_chefes", "pos_shuyin", "pos_seiran", "chefe_shuyin", "chefe_seiran", "aliado_zafir", "aliado_luaroxa"]:
			Game.data["vistos"].append(v)
	Game.data["equipado"] = "furia"
	Game.data["vistos"].append_array(["masmorra_fuga", "luke_salvo", "intro_vila", "tetsu_1", "tetsu_2", "tetsu_3", "tetsu_carmesim", "memoria", "dois_chefes", "chefe_baku", "chefe_xui", "sussurro_baku", "sussurro_xui", "dica_faro"])
	Game.data["etapa"] = "cerco" if f5 else ("fortaleza" if f9 else "vila")
	Game.data["cp"] = {}
	Game.save()
	Game.goto.call_deferred("level", Game.data["etapa"])
	return true

# teste: derruba o chefe alguns segundos depois de a arena começar
func _half_boss_later() -> void:
	await get_tree().create_timer(4.0).timeout
	for f in get_tree().get_nodes_in_group("foes"):
		if f.get("is_boss"):
			f.take_hit(int(f.hp - f.hp_max / 2), 1, "teste")

func _kill_boss_later(t := 4.0) -> void:
	await get_tree().create_timer(t).timeout
	for f in get_tree().get_nodes_in_group("foes"):
		if f.get("is_boss"):
			f.take_hit(999, 1, "teste")

# teste: Forma Carmesim curta (2 s) para ver o cansaço ao terminar
func _test_carmesim() -> void:
	await get_tree().create_timer(2.5).timeout
	for p in get_tree().get_nodes_in_group("player"):
		p.set_carmesim(true, 2.0)


# teste: pula a luta com o soldado do cão e mostra o curativo do Luke
func _test_curativo() -> void:
	await get_tree().create_timer(1.0).timeout
	var lv = null
	for n in get_tree().root.find_children("*", "Node2D", true, false):
		if n.has_method("_cao_scene"):
			lv = n
			break
	if lv:
		lv._fence_wall.queue_free() if lv._fence_wall else null
		lv._fence_wall = null
		lv.player.global_position.x = 2200.0
		await lv._cao_scene()
		await get_tree().create_timer(0.5).timeout
		for f in get_tree().get_nodes_in_group("foes"):
			f.take_hit(999, 1, "teste")

# teste: usa o poder equipado duas vezes (aos 2,5 s e aos 6 s) com a Ruptura cheia
func _test_poder() -> void:
	for t in [2.5, 6.0]:
		await get_tree().create_timer(t if t == 2.5 else 3.5).timeout
		var lv = Game.current
		if lv and lv.get("player"):
			lv.player.ki = 100.0
			lv.player._use_power()

# teste: escolhe o final (bom/ruim) aos 2 s, confirmando
func _test_escolha(q: String) -> void:
	await get_tree().create_timer(2.0).timeout
	var lv = Game.current
	lv._escolhe(q)
	await get_tree().create_timer(0.3).timeout
	lv._escolhe(q)

# teste: vence o Desafio inteiro sozinho (derruba cada chefe 3 s depois de ele começar)
func _mata_todos() -> void:
	while true:
		await get_tree().create_timer(1.0).timeout
		var lv = Game.current
		if lv and lv.get("boss") != null and is_instance_valid(lv.boss) and lv._arena_on and not lv.boss.dead:
			await get_tree().create_timer(3.0).timeout
			if is_instance_valid(lv) and is_instance_valid(lv.boss) and not lv.boss.dead:
				lv.boss.take_hit(9999, 1, "teste")
