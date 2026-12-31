extends Node
# Teste de campanha: começa um jogo novo e atravessa TODAS as cenas até o final, numa partida só.
# Ele anda aos saltos e derruba os inimigos de propósito: prova a sequência, as portas, as falas, as
# recompensas e o jogo salvo. NÃO prova dificuldade, controles nem ritmo.
#   --final bom|ruim     qual final escolher
#   --ordem a,b,c...     ordem das terras livres
#   --fechar nunca|recompensa|cena   simula o celular fechando o jogo (apaga a memória e volta por CONTINUAR)
const LIMITE := 9000            # quadros sem mudar de cena = travou
const LIVRES := ["mosteiro", "porto", "laminas", "zafir", "luaroxa"]
const FASE_DE := {"torii": "baku", "palacio": "xui", "mosteiro": "wu", "porto": "kairen", "laminas": "mei", "zafir": "shuyin", "luaroxa": "seiran"}

var final := "bom"
var fechar := "nunca"
var ordem: Array = LIVRES.duplicate()
var cena = null
var nome := ""
var n := 0
var fechados := {}
var usados := {}
var caminho: Array = []
var erros: Array = []
var fim := false
var preso := 0
var maior_x := 0.0
var no_trono := {}   # poderes e itens ao chegar à escolha final (o final bom abre mão dos poderes)

func _arg(k: String, d: String) -> String:
	var a := OS.get_cmdline_user_args()
	var i := a.find(k)
	return a[i + 1] if i != -1 and i + 1 < a.size() else d

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	final = _arg("--final", "bom")
	fechar = _arg("--fechar", "nunca")
	if _arg("--ordem", "") != "":
		ordem = Array(_arg("--ordem", "").split(","))

func _nome(c) -> String:
	if c.get("story_id") != null: return "historia:" + String(c.story_id)
	if c.get("level_id") != null: return "fase:" + String(c.level_id)
	if c.get("boss") != null: return "recompensa:" + String(c.boss)
	return "titulo"

func _physics_process(_d: float) -> void:
	if fim or Game.current == null or Game._going or not is_instance_valid(Game.current):
		return
	if Game.current != cena:
		cena = Game.current
		nome = _nome(cena)
		n = 0
		usados = {}
		preso = 0
		maior_x = 0.0
		caminho.append(nome)
		print("CENA ", nome, "  etapa=", Game.data["etapa"], " vencidos=", Game.data["vencidos"].size(), " poderes=", Game.data["poderes"].size(), " itens=", Game.data["itens"].size())
		if nome == "fase:trono":
			no_trono = Game.data.duplicate(true)
		if nome == "titulo":
			if caminho.size() == 1:
				cena._comecar("normal")   # o mesmo caminho do botão NOVO JOGO
			else:
				_terminar()
			return
	if nome == "titulo":
		return
	n += 1
	if n > LIMITE:
		erros.append("TRAVOU em %s" % nome)
		var lv = cena
		if nome.begins_with("fase:"):
			print("  x=", lv.player.global_position.x, " frozen=", lv.frozen, " arena=", lv._arena_on, " eventos=", lv._events_done.keys(), " fala=", lv.dlg.visible)
		_terminar()
		return
	if nome.begins_with("recompensa:"):
		_recompensa()
	elif nome.begins_with("historia:"):
		if fechar == "cena" and n == 40 and not nome in ["historia:intro", "historia:abertura"] and not fechados.has(nome):
			_fechar_e_abrir()
	else:
		_fase()

func _fechar_e_abrir() -> void:
	fechados[nome] = true
	var antes: Dictionary = Game.data.duplicate(true)
	Game.new_game()
	if not Game.load_save():
		erros.append("jogo salvo não abriu em " + nome)
		return
	print("  FECHOU em ", nome, " -> volta em ", Game.data["etapa"])
	for k in ["poderes", "itens", "vencidos"]:
		if Game.data[k].size() < antes[k].size():
			print("  (", k, " ainda não gravado: ", antes[k].size(), " -> ", Game.data[k].size(), ")")
	if nome.begins_with("recompensa:") and Game.data["etapa"] != "reward_" + String(cena.boss):
		erros.append("fechou na recompensa de %s e voltou em %s" % [cena.boss, Game.data["etapa"]])
	Game.continue_game()

func _recompensa() -> void:
	if not cena._pronto or cena._picked:
		return
	if fechar != "nunca" and not fechados.has(nome):
		_fechar_e_abrir()
		return
	cena._pick(Game.TRIOS[cena.boss][0])

func _tecla(k: int) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = p
		Input.parse_input_event(e)

func _fase() -> void:
	var lv = cena
	if lv.dlg and lv.dlg.visible:
		if n % 6 == 0:
			_tecla(KEY_ENTER)
		return
	if lv.player == null or not is_instance_valid(lv.player) or lv.frozen or lv.player.locked or lv._dead:
		return
	if fechar == "cena" and n > 90 and not fechados.has(nome) and (lv._arena_on or not lv.D.has("chefe")):
		_fechar_e_abrir()
		return
	var p = lv.player
	if not lv.no_death:
		p.hp = Game.hp_max()
	if lv.level_id == "vila":
		_vila(lv, p)
		return
	if lv.level_id == "trono":
		if n % 60 == 0:
			lv._escolhe(final)
		return
	# derruba quem estiver por perto; o chefe só depois de 1 s de luta e em duas metades
	for f in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(f) or f.get("dead") or f.get("prologo"):
			continue
		if f.get("is_boss"):
			if lv._arena_on and n % 90 == 0:
				var meia: bool = f.hp > f.hp_max / 2.0
				f.take_hit(int(f.hp - f.hp_max / 2) + 1 if meia else 9999, 1, "teste")
		elif absf(f.global_position.x - p.global_position.x) < 700.0 and n % 10 == 0:
			f.take_hit(999, 1, "teste")
	if lv.no_death:
		if n % 60 == 0:
			p.take_damage(2, p.global_position.x + 50.0)
		return
	if lv._arena_on:
		return
	if p.is_on_floor() and n % 20 == 0:
		var it = lv._near_interactable()
		if it != null:
			var k := str(it["pos"])
			if int(usados.get(k, 0)) < 1:
				usados[k] = 1
				lv.try_interact()
				return
	if n % 4 == 0:
		# parou numa parede quebrável ou num telhado baixo: salta por cima dela
		preso = preso + 1 if p.global_position.x <= maior_x + 4.0 else 0
		maior_x = maxf(maior_x, p.global_position.x)
		var x: float = p.global_position.x + (24.0 if preso < 8 else 24.0 + 40.0 * (preso - 7))
		if x < float(lv.D["largura"]) - 60.0:
			var g: float = lv.ground_at(x)
			p.global_position = Vector2(x, (g if g < 5000.0 else lv.GY) - 6.0)
			p.velocity = Vector2.ZERO

func _vila(lv, p) -> void:
	if n % 45 != 0:
		return
	var alvo := -1.0
	if not Game.seen("tetsu_1"):
		alvo = 900.0
	else:
		var fila: Array = ["torii", "palacio"] + ordem + ["fortaleza"]
		for t in fila:
			for d in lv._doors:
				if alvo < 0.0 and d[1] == t and lv._door_state(d) == "aberto":
					alvo = d[0]
	if alvo < 0.0:
		var est := []
		for d in lv._doors:
			est.append("%s=%s" % [d[1], lv._door_state(d)])
		erros.append("SEM SAÍDA no Refúgio: " + ", ".join(est))
		_terminar()
		return
	if absf(p.global_position.x - alvo) > 20.0:
		p.global_position = Vector2(alvo, lv.GY - 6.0)
		p.velocity = Vector2.ZERO
	elif p.is_on_floor():
		lv.try_interact()

func _terminar() -> void:
	fim = true
	if Game.DEMO:   # a demo termina na tela de resultado, não nos finais
		get_tree().quit(0 if erros.is_empty() and Game.data["etapa"] == "demo_fim" else 1)
		return
	if caminho.has("fase:trono") or erros.is_empty():
		var v: Array = Game.data["vencidos"]
		for f in FASE_DE:
			if not v.has(FASE_DE[f]):
				erros.append("terminou sem vencer " + FASE_DE[f])
		var pods: Array = ["furia", "jade", "carmesim", "vazio", "coleta", "reflexo", "ilusao", "aereo", "corrente"]
		for q in pods:
			if not no_trono.get("poderes", []).has(q):
				erros.append("poder perdido: " + q)
		if Game.data["itens"].size() != 7:
			erros.append("itens: %d de 7 (%s)" % [Game.data["itens"].size(), Game.data["itens"]])
		for h in ["dois_chefes", "quatro_chefes", "luto", "seis_chefes", "sete_chefes", "revelacao", "final_" + final]:
			if not caminho.has("historia:" + h):
				erros.append("história pulada: " + h)
		# a história depois do 5º demônio muda conforme a ordem escolhida (Mei, Shuyin ou Seiran)
		if not ["cinco_chefes", "pos_shuyin", "pos_seiran"].any(func(h): return caminho.has("historia:" + h)):
			erros.append("história pulada: a do 5º demônio")
		for f in ["memoria", "cerco", "trono"]:
			if not caminho.has("fase:" + f):
				erros.append("fase pulada: " + f)
	print("CENAS ", caminho.size())
	for e in erros:
		print("ERRO ", e)
	print("RESULTADO ", "PASSOU" if erros.is_empty() else "FALHOU")
	get_tree().quit(0 if erros.is_empty() else 1)
