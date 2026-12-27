extends Node
# Diretor de gravação (só para marketing; o jogo publicado não carrega este arquivo).
# Joga o Ren pelos MESMOS comandos do jogador (ESPADA, CHUTE, PULO, PODER...), reagindo aos inimigos.
# Uso: ver gravar.sh. Cenas: combate | chefe | poder | corrente | luke | plataforma | chefe2 (qualquer chefe) | andar
# --fotos PASTA --cada N   salva capturas PNG da tela a cada N quadros (capturas da Steam, ver steam/fontes/capturas.sh)

var cena := ""
var lv: Node
var p: Node
var hud: Node
var t := 0.0            # tempo desde que o Ren existe
var log_f: FileAccess
var fila: Array = []    # golpes que faltam da sequência atual
var padrao := 0
var esp := 0.0          # espera entre toques
var feito := {}
var pulo_t := 0.0
var _pw_n := 0

func _ready() -> void:
	process_physics_priority = -100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	cena = a[a.find("--cena") + 1]
	seed(int(a[a.find("--semente") + 1]) if a.has("--semente") else 1)
	if a.has("--rota"):
		for r in a[a.find("--rota") + 1].split(","):
			var q := r.split(":")
			rota.append([float(q[0]), float(q[1]), float(q[2])])
	log_f = FileAccess.open(a[a.find("--diario") + 1], FileAccess.WRITE)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Musica"), true)

func _limpa() -> void:
	for f in get_tree().get_nodes_in_group("foes"):
		if not f.get("is_boss"):
			f.remove_from_group("foes")
			f.queue_free()

# tira do quadro o que não é da ação (jaulas, caixas, itens no chão) no trecho gravado
func _limpa_cenario() -> void:
	for b in get_tree().get_nodes_in_group("breakable") + get_tree().get_nodes_in_group("pickup"):
		if absf(b.global_position.x - p.global_position.x) < 1300.0:
			b.queue_free()
	lv._interactables.clear()
	lv.D = lv.D.duplicate()
	lv.D["emboscadas"] = []

func _bota(lista: Array) -> void:
	var i := 0
	for e in lista:
		var n = lv.spawn_enemy(e[0], e[1], lv.GY - 2.0 - (e[2] if e.size() > 2 else 0.0))
		n.state = "chase"
		n.facing = -1 if e[1] > p.global_position.x else 1
		n.spr.set_facing(n.facing)
		n.cd = 1.1 + i * 0.7   # atacam um de cada vez, como numa luta coreografada
		i += 1

func _prepara() -> void:
	hud._gravar = true          # sem botões de toque
	lv._toast.visible = false
	lv._banner.visible = false
	lv._interact_lbl.modulate.a = 0.0
	# enfeites chapados do alto do primeiro plano (lanternas/folhas em vetor) ficam fora da gravação
	for n in lv.get_children():
		if n.get("sem_topo") != null:
			n.sem_topo = true
			n.queue_redraw()
	p.hp = Game.hp_max()
	p.ki = 100.0
	match cena:
		"combate":
			_limpa()
			_limpa_cenario()
			var x0: float = p.global_position.x
			padrao = randi() % 6
			_bota([["guarda", x0 + randf_range(230, 330)], ["guarda", x0 + randf_range(340, 420)], ["oni", x0 + randf_range(460, 560)], ["guarda", x0 - randf_range(260, 420)], ["guarda", x0 + randf_range(600, 700)], ["guarda", x0 - randf_range(450, 600)]])
		"poder":
			_limpa()
			_limpa_cenario()
			var x1: float = p.global_position.x
			padrao = randi() % 6
			_bota([["guarda", x1 + randf_range(250, 330)], ["ladrao", x1 + randf_range(350, 430)], ["guarda", x1 - randf_range(220, 330)]])
		"luke":
			_limpa()
			_limpa_cenario()
		"plataforma":
			_limpa()
			_limpa_cenario()
			for b in get_tree().get_nodes_in_group("breakable") + get_tree().get_nodes_in_group("pickup"):
				b.queue_free()
			lv.D["estandartes"] = []
			if lv.luke:
				lv.luke.visible = false   # o Luke segue pelo ar entre as plataformas; fora deste clipe
		"corrente":
			_limpa()
			_limpa_cenario()
			var x2: float = p.global_position.x
			padrao = randi() % 6
			_bota([["guarda", x2 + randf_range(420, 460)], ["servo", x2 - randf_range(640, 760)]])

func _alvo() -> Node:
	var m: Node = null
	var md := 1e9
	for f in get_tree().get_nodes_in_group("foes"):
		if f.get("dead"):
			continue
		var d := absf(f.global_position.x - p.global_position.x)
		if d < md:
			md = d
			m = f
	return m

func _zera() -> void:
	hud.move = 0.0
	hud.walking = false
	for k in ["jump_down", "attack_down", "kick_down", "power_down", "guard_down", "crouch_down", "up_down", "jump_pressed", "attack_pressed", "power_pressed", "kick_pressed", "guard_pressed"]:
		hud.set(k, false)

const PADROES := [["S", "S", "S", "S", "S"], ["S", "K", "S"], ["S", "S", "K"], ["K", "K", "S"], ["U"], ["S", "S", "S", "S", "S"]]

# algum inimigo perto está avisando o golpe? devolve o que falta para ele bater (ou 9)
func _perigo() -> Array:
	var m := 9.0
	var q: Node = null
	for f in get_tree().get_nodes_in_group("foes"):
		if f.get("dead") or f.stun_t > 0.0:
			continue
		var d := absf(f.global_position.x - p.global_position.x)
		if d < (330.0 if f.is_boss else 260.0) and f.telegraph_t > 0.0 and f.telegraph_t < m:
			m = f.telegraph_t
			q = f
	return [m, q]

var _guarda_t := 0.0
var _guarda_lado := 0.0
# luta reativa: aproxima, encadeia sequências diferentes, apara no instante certo e troca de alvo
func _luta(dt: float, parar := 118.0) -> void:
	var f := _alvo()
	esp -= dt
	if f == null:
		fila.clear()
		return
	var per := _perigo()
	if _guarda_t > 0.0:
		_guarda_t -= dt
		hud.guard_down = true
		return
	if p.state == "attack":
		var alcance := false
		for g in get_tree().get_nodes_in_group("foes"):
			var gx: float = (g.global_position.x - p.global_position.x) * p.facing
			if not g.get("dead") and gx > -20.0 and gx < 215.0:
				alcance = true
		if not alcance or per[0] < 0.42:
			fila.clear()
		if fila.size() > 0 and p.atk_t > p.atk_len * 0.55 and not p.queued:
			_toca(fila.pop_front())
		return
	if per[1] != null and per[0] < 0.5:
		var ld := signf(per[1].global_position.x - p.global_position.x)
		if ld != float(p.facing):
			hud.move = ld * 0.42
			hud.walking = true
		elif per[0] < 0.09:
			hud.guard_down = true
			_guarda_t = 0.3
			fila.clear()
		return
	var dx: float = f.global_position.x - p.global_position.x
	if absf(dx) > parar + 30.0 and p.combo_window <= 0.0:
		hud.move = signf(dx)
		fila.clear()
		return
	if signf(dx) != float(p.facing):
		hud.move = signf(dx)
		return
	if esp <= 0.0:
		if fila.is_empty():
			fila = PADROES[padrao % PADROES.size()].duplicate()
			padrao += 1
		_toca(fila.pop_front())
		esp = 0.05

func _toca(k: String) -> void:
	match k:
		"S": hud.attack_pressed = true
		"K": hud.kick_pressed = true
		"U":
			hud.up_down = true
			hud.attack_pressed = true

func _poder() -> void:
	hud.power_pressed = true
	_pw_n += 1

func _uma(k: String) -> bool:
	if feito.has(k):
		return false
	feito[k] = true
	return true

func _troca(para: String) -> void:
	# a troca do jogo (som, clarão e anel), parando no poder pedido
	var ps: Array = Game.data["poderes"]
	var i := ps.find(para)
	Game.data["equipado"] = ps[(i - 1 + ps.size()) % ps.size()]
	lv._cycle_power()

var _qf := 0
func _process(_dt: float) -> void:
	var a := OS.get_cmdline_user_args()
	if not a.has("--fotos") or p == null or t < 0.8:
		return
	_qf += 1
	if _qf % int(a[a.find("--cada") + 1]) == 0:
		var n := "%s/%s_%04d.png" % [a[a.find("--fotos") + 1], cena, _qf]
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(n)

func _physics_process(dt: float) -> void:
	if p == null or not is_instance_valid(p):
		lv = Game.current
		if lv == null or lv.get("player") == null or lv.get("hud") == null:
			return
		p = lv.player
		hud = lv.hud
		_prepara()
		return
	t += dt
	_zera()
	# sem as falas (--nodlg) ninguém devolve o controle ao jogador no começo da luta do prólogo
	if cena == "luke" and hud.boss != null and _uma("solta"):
		lv.frozen = false
		p.locked = false
	if not lv.frozen and not p.locked:
		call("_c_" + cena, dt)
	var viv := 0
	for f in get_tree().get_nodes_in_group("foes"):
		if not f.get("dead"):
			viv += 1
	log_f.store_line("%d %.2f %s %s x=%.0f y=%.0f vivos=%d hp=%d chao=%s f=%s l=%s dist=%.0f perigo=%.2f" % [Engine.get_process_frames(), t, p.state, p.spr.animation, p.global_position.x, p.global_position.y, viv, p.hp, p.is_on_floor(), lv.frozen, p.locked, (_alvo().global_position.x - p.global_position.x) if _alvo() else 0.0, _perigo()[0]])
	log_f.flush()

func _c_combate(dt: float) -> void:
	if t < 0.5:
		return
	# reforço: mais dois chegam correndo de fora do quadro quando a luta esvazia
	var viv := get_tree().get_nodes_in_group("foes").filter(func(f): return not f.get("dead")).size()
	if viv <= 2 and _uma("reforco"):
		_bota([["guarda", p.global_position.x + 470.0], ["guarda", p.global_position.x + 560.0], ["guarda", p.global_position.x - 520.0]])
	_luta(dt)

func _c_chefe(dt: float) -> void:
	if not lv._arena_on:
		hud.move = 1.0
		return
	_luta_baku(dt)

func _luta_baku(dt: float) -> void:
	var b = lv.boss
	if b == null:
		return
	var dx: float = b.global_position.x - p.global_position.x
	if _guarda_t > 0.0:
		_guarda_t -= dt
		hud.guard_down = true
		return
	if b.state == "tired":
		_luta(dt, 150.0)       # brecha: o combo inteiro entra
		return
	fila.clear()
	if p.state == "attack":
		return
	if b.state == "slash":
		# espera o golpe e apara no instante certo (o Baku vacila)
		if b.spr.frame >= 4 and not b._hit_done:
			hud.guard_down = true
			_guarda_t = 0.35
		return
	if absf(dx) > 300.0:
		hud.move = signf(dx)
	elif absf(dx) > 190.0:
		hud.move = signf(dx) * 0.42
		hud.walking = true

func _c_poder(dt: float) -> void:
	# 1) equipa a Queda do Monarca e despenca no meio do bando
	if t > 0.35 and _uma("t1"):
		_troca("aereo")
	if t > 0.95 and _uma("p1"):
		_poder()
		return
	if t < 1.0:
		return
	if p._plunge:
		hud.move = 1.0
		hud.jump_down = true
		return
	# 2) troca para o Reflexo do Ferreiro e luta com a cópia ao lado
	if p.is_on_floor() and p.state == "normal" and _uma("t2"):
		feito["hora"] = t
		p.ki = 100.0
		_troca("reflexo")
		_bota([["guarda", p.global_position.x + 480.0], ["ladrao", p.global_position.x + 560.0], ["guarda", p.global_position.x + 650.0], ["ladrao", p.global_position.x - 500.0]])
	if feito.has("hora") and t > feito["hora"] + 0.55 and _uma("p2"):
		_poder()
		return
	if feito.has("p2"):
		_luta(dt)

func _c_corrente(dt: float) -> void:
	p.ki = maxf(p.ki, 60.0)
	if t < 0.45:
		return
	# quando um cai, outro entra correndo pela borda do quadro (um lado de cada vez)
	var viv := get_tree().get_nodes_in_group("foes").filter(func(f): return not f.get("dead")).size()
	if viv <= 1 and feito.get("n", 0) < 3:
		feito["n"] = feito.get("n", 0) + 1
		var ld := 1.0 if feito["n"] % 2 == 1 else -1.0
		_bota([[["oni", "guarda", "servo"][feito["n"] - 1] if feito["n"] > 1 else "guarda", p.global_position.x + ld * 640.0]])
	var f := _alvo()
	if f == null or p.state in ["chain", "attack"]:
		if p.state == "attack":
			_luta(dt)
		return
	var dx: float = f.global_position.x - p.global_position.x
	if absf(dx) > 260.0:
		if absf(dx) < 480.0 and p.is_on_floor():
			if signf(dx) != float(p.facing):
				hud.move = signf(dx)
			else:
				_poder()
		else:
			hud.move = signf(dx)
		return
	_luta(dt)

func _c_luke(dt: float) -> void:
	# luta impossível do prólogo: Ren apara o Baku enquanto o povo foge; aí as forças acabam
	# e a cena do jogo segue sozinha (Baku o derruba, Luke se põe na frente, o medalhão brilha)
	if not lv.boss:
		hud.move = 1.0
		return
	feito["luta"] = feito.get("luta", 0.0) + dt
	if feito["luta"] > 6.0:
		p.hp = 3
		return
	_luta_baku(dt)

# plataforma: [x do pulo, segundos segurando PULO, pulo duplo depois de (s) ou -1]
var rota: Array = []
var _rk := 0
var _seg := 0.0
var _duplo := -1.0
func _c_plataforma(dt: float) -> void:
	hud.move = 1.0
	if t < 0.3:
		return
	if _seg > 0.0:
		_seg -= dt
		hud.jump_down = true
	if _duplo > 0.0:
		_duplo -= dt
		if _duplo <= 0.0:
			hud.jump_pressed = true
			hud.jump_down = true
			_seg = 0.5
	if _rk < rota.size() and p.global_position.x >= rota[_rk][0] and p.is_on_floor():
		hud.jump_pressed = true
		hud.jump_down = true
		_seg = rota[_rk][1]
		_duplo = rota[_rk][2]
		_rk += 1

# qualquer chefe: entra na arena e luta de verdade; a vida é reposta só para a sessão de fotos não acabar cedo
func _c_chefe2(dt: float) -> void:
	p.hp = maxi(p.hp, Game.hp_max() - 2)
	p.ki = maxf(p.ki, 45.0)
	if not lv._arena_on:
		hud.move = 1.0
		return
	var b = lv.boss
	if b == null or b.state == "intro":
		return
	feito["b"] = feito.get("b", 0.0) + dt
	if fmod(feito["b"], 5.0) < dt and p.is_on_floor():
		_poder()
		return
	_luta(dt, 150.0)

func _c_andar(_dt: float) -> void:
	hud.move = 0.42
	hud.walking = true
