extends Node2D
# (v0.43) A brincadeira própria de cada fase (campo "brinca" em levels.gd). Uma por terra, sempre com saída:
#  vento  (Torii)     três portões seguidos no ARRANQUE: um recarrega o próximo
#  mesa   (Palácio)   CHUTE na mesa do banquete e ela varre a sala
#  lacre  (Mosteiro)  três sinos do menor ao maior abrem o caminho
#  balsa  (Porto)     o cais acabou: atravesse lutando em balsas que balançam
#  morador(Cerco)     salve os moradores; eles retribuem na luta contra o Executor
#  espelho(Lâminas)   três espelhos, um caminho: o falso não conhece o Luke
#  miragem(Zafir)     plataformas que só existem metade do tempo
#  luar   (Lua Roxa)  onde a lua toca o chão, tudo pesa menos

var level: Node
var GY := 900.0
var itens: Array = []
var _t := 0.0
var _vento: Array = []
var _sinos := 0
var _lacre: Node2D
var _certo := 0
var _salvos := 0
var _pagos := false

func setup(lv: Node) -> void:
	level = lv
	GY = lv.GY
	var livre: bool = lv.D.has("chefe") and Game.data["vencidos"].has(lv.D["chefe"])
	_certo = randi() % 3
	for b in lv.D["brinca"]:
		var o := {"k": b[0], "x": float(b[1]), "a": b}
		match b[0]:
			"balsa", "miragem":
				var c := AnimatableBody2D.new()
				c.collision_layer = 4
				c.collision_mask = 0
				c.sync_to_physics = true
				var cs := CollisionShape2D.new()
				var rs := RectangleShape2D.new()
				rs.size = Vector2(float(b[2]), 18.0)
				cs.shape = rs
				cs.position = Vector2(0, 9.0)
				cs.one_way_collision = true
				cs.one_way_collision_margin = 12.0
				c.add_child(cs)
				o["y"] = GY - float(b[3])
				c.position = Vector2(o["x"], o["y"])
				lv.add_child.call_deferred(c)
				o["c"] = c
				o["cs"] = cs
				o["w"] = float(b[2])
				o["peso"] = 0.0
				o["f"] = itens.size() * 1.3
			"sino", "espelho":
				if livre:
					continue
				var a := _alvo(o, Vector2(84, 110) * float(b[3]) if b[0] == "sino" else Vector2(96, 190))
				a.position = Vector2(o["x"], GY - float(b[2]))
				lv.add_child.call_deferred(a)
			"mesa":
				var m := _alvo(o, Vector2(200, 90))
				m.position = Vector2(o["x"], GY)
				lv.add_child.call_deferred(m)
				o["v"] = 0.0
				o["ja"] = {}
				o["andou"] = 0.0
			"lacre":
				if livre:
					continue
				var br = load("res://src/breakable.gd").new()
				br.kind = "lacre"
				br.id = "lacre"
				br.dica = b[2]
				br.size = Vector2(60, 1200)
				br.position = Vector2(o["x"], GY)
				br.level = lv
				lv.add_child.call_deferred(br)
				_lacre = br
			"morador":
				if livre:
					continue
				o["v"] = lv._villager(b[2], Vector2(o["x"], GY + 2.0), -1, "idle")
				o["salvo"] = false
		itens.append(o)

func _alvo(o: Dictionary, tam: Vector2) -> Node2D:
	var a = load("res://src/toque.gd").new()
	a.size = tam
	a.bateu.connect(func(k: String): _bateu(o, k))
	o["n"] = a
	return a

func _bateu(o: Dictionary, k: String) -> void:
	match o["k"]:
		"mesa":
			if o["v"] != 0.0:
				return
			if not k in ["chute", "furia"]:
				Game.sfx("hit3", -8.0)
				level.toast("Pesada demais para a espada... um CHUTE a faria voar.")
				return
			o["v"] = level.player.facing * 980.0
			Game.sfx("slam", -2.0)
			level.hitstop(0.06)
			level.shake(6.0)
		"sino":
			_toca(o)
		"espelho":
			_olha(o)

# ---- Mosteiro: do menor ao maior ----
func _toca(o: Dictionary) -> void:
	var ordem: int = o["a"][4]
	o["bal"] = 1.0
	Game.sfx("sino", -2.0, 0.0)
	level.sacode(o["x"], 300.0, 0.5)
	load("res://src/fx.gd").spawn(level, "ring", o["n"].position + Vector2(0, -60), {"col": Color(0.8, 0.65, 1.0), "r": 90.0 + 50.0 * ordem, "life": 0.45})
	if _lacre == null or not is_instance_valid(_lacre) or o.get("ok", false):
		return
	if ordem == _sinos:
		o["ok"] = true
		_sinos += 1
		if _sinos >= 3:
			level.toast("O canto dos sinos desperta o caminho!")
			_abre_lacre()
	else:
		_sinos = 0
		for i in itens:
			if i["k"] == "sino":
				i["ok"] = false
		level.toast("Desafinado... a névoa responde. Do menor ao maior.")
		level.add_fog(o["x"] - 170.0, o["x"] + 170.0, 3.0)

func _abre_lacre() -> void:
	if _lacre and is_instance_valid(_lacre):
		_lacre.abre()
	_lacre = null

# ---- Lâminas: o reflexo verdadeiro mostra o Luke ----
func _olha(o: Dictionary) -> void:
	if o.get("partido", false):
		return
	o["partido"] = true
	o["n"].remove_from_group("breakable")
	Game.sfx("break", 0.0)
	level.hitstop(0.07)
	level.IMP_FX.faiscas(level, Vector2(o["x"], GY - 120.0), level.player.facing, Color(0.85, 0.75, 1.0), 10)
	if int(o["a"][3]) == _certo:
		level.toast("O reflexo verdadeiro! O caminho se abre.")
		for i in itens:
			if i["k"] == "espelho" and not i.get("partido", false):
				i["partido"] = true
				i["n"].remove_from_group("breakable")
		_abre_lacre()
	else:
		level.toast("Reflexo falso! Ele não conhece o Luke...")
		var e = level.spawn_enemy("reflexo", o["x"], GY - 4.0)
		e.state = "chase"
		e.cd = 0.6

func pesa_menos(x: float) -> bool:
	for o in itens:
		if o["k"] == "luar" and x > o["x"] and x < float(o["a"][2]):
			return true
	return false

func _physics_process(dt: float) -> void:
	if level == null or level.frozen:
		return
	_t += dt
	var p = level.player
	if p == null:
		return
	for o in itens:
		match o["k"]:
			"balsa":
				var em: bool = absf(p.global_position.x - o["c"].position.x) < o["w"] * 0.5 + 10.0 and p.is_on_floor() and absf(p.global_position.y - o["c"].position.y) < 24.0
				o["peso"] = move_toward(o["peso"], 1.0 if em else 0.0, dt * 3.0)
				o["dx"] = clampf((p.global_position.x - o["c"].position.x) / (o["w"] * 0.5), -1.0, 1.0) * o["peso"]
				o["c"].position = Vector2(o["x"] + sin(_t * 0.8 + o["f"]) * 26.0, o["y"] + sin(_t * 1.7 + o["f"]) * 8.0 + o["peso"] * 13.0)
			"miragem":
				var c := fmod(_t + float(o["a"][4]) * 1.7, 3.4)
				o["fase"] = c
				var firme := c < 2.1
				if firme == o["cs"].disabled:
					o["cs"].set_deferred("disabled", not firme)
			"mesa":
				if o["v"] != 0.0:
					_desliza(o, dt)
			"vento":
				if p.state == "arranque" and absf(p.global_position.x - o["x"]) < 40.0 and _t - o.get("em", -9.0) > 1.0:
					_sopra(o, p)
			"morador":
				_socorre(o, p, dt)
	if _salvos > 0 and not _pagos and level.boss and is_instance_valid(level.boss) and level._arena_on and level.boss.hp <= level.boss.hp_max / 2:
		_pagos = true
		level.toast(tr("Os moradores que você salvou jogam remédios! (+%d)") % _salvos)
		for i in range(_salvos):
			level.spawn_pickup("cura", Vector2(lerpf(level.arena_x0 + 200.0, level.arena_x1 - 200.0, (i + 1.0) / (_salvos + 1.0)), GY - 60.0))

func _sopra(o: Dictionary, p: Node) -> void:
	o["em"] = _t
	p.arr_cd = 0.0
	p.arr_ar = maxi(p.arr_ar, 1)
	p.arr_t += 0.07
	p.gain_ki(5.0)
	_vento = _vento.filter(func(v): return _t - v[1] < 3.0 and v[0] != o["x"])
	_vento.append([o["x"], _t])
	Game.sfx("esquiva", -2.0, 0.0)
	Game.sfx("sino", -14.0 + _vento.size() * 3.0, 0.0)
	load("res://src/fx.gd").spawn(level, "ring", Vector2(o["x"], GY - 90.0), {"col": Color(1, 0.85, 0.5), "r": 130.0, "life": 0.35})
	level.sacode(o["x"], 260.0, 0.8)
	if _vento.size() >= 3:
		_vento.clear()
		if not Game.seen("vento_" + level.level_id):
			Game.mark("vento_" + level.level_id)
			level.spawn_pickup("cura", Vector2(p.global_position.x + p.facing * 150.0, GY - 60.0))
		p.gain_ki(30.0)
		level.toast("O vento das Torii corre com você! + Ruptura")

func _desliza(o: Dictionary, dt: float) -> void:
	var n: Node2D = o["n"]
	n.position.x += o["v"] * dt
	o["andou"] += absf(o["v"]) * dt
	var d := 1 if o["v"] > 0.0 else -1
	for f in get_tree().get_nodes_in_group("foes"):
		if not o["ja"].has(f) and is_instance_valid(f) and not f.get("dead") and n.get_rect().grow(12.0).intersects(f.hurt_rect()):
			o["ja"][f] = true
			f.take_hit(4, d, "carga")
			level.hitstop(0.05)
			level.IMP_FX.faiscas(level, f.hurt_rect().get_center(), d, Color(1, 0.85, 0.5), 8)
	if Engine.get_physics_frames() % 5 == 0:
		load("res://src/fx.gd").spawn(level, "dust", Vector2(n.position.x - d * 90.0, GY), {"r": 40.0, "life": 0.3})
	var bateu: bool = false
	for b in level.D["blocks"]:
		if n.position.x + d * 100.0 > b[0] and n.position.x + d * 100.0 < b[0] + b[2]:
			bateu = true
	if o["andou"] > 900.0 or bateu or level.ground_at(n.position.x) > 5000.0:
		o["v"] = 0.0
		o["k"] = "fim"
		Game.sfx("break", -2.0)
		level.racha(n.position.x, 0.8)
		for i in range(4):
			load("res://src/fx.gd").spawn(level, "dust", n.position + Vector2(randf_range(-80, 80), randf_range(-60, 0)), {"r": 60.0, "life": 0.45})
		n.queue_free()

func _socorre(o: Dictionary, p: Node, dt: float) -> void:
	var v = o["v"]
	if v == null or not is_instance_valid(v):
		return
	if o["salvo"]:
		v.position.x -= 230.0 * dt
		o["foge"] = o.get("foge", 0.0) + dt
		v.modulate.a = clampf(2.6 - o["foge"], 0.0, 1.0)
		if o["foge"] > 2.6:
			v.queue_free()
		return
	if absf(p.global_position.x - o["x"]) > 230.0:
		return
	for f in get_tree().get_nodes_in_group("foes"):
		if not f.get("dead") and absf(f.global_position.x - o["x"]) < 420.0:
			return
	o["salvo"] = true
	_salvos += 1
	v.play_anim("walk", true, 1.6)
	v.set_facing(-1)
	Game.sfx("powerup", -10.0)
	level.toast(tr("Morador salvo (%d/3). Ele não vai esquecer.") % _salvos)

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	for o in itens:
		match o["k"]:
			"balsa": _d_balsa(o)
			"miragem": _d_miragem(o)
			"mesa": _d_mesa(o)
			"vento": _d_vento(o)
			"sino": _d_sino(o)
			"espelho": _d_espelho(o)
			"luar": _d_luar(o)
			"morador": _d_morador(o)

func _d_balsa(o: Dictionary) -> void:
	var c: Vector2 = o["c"].position
	var w: float = o["w"]
	draw_set_transform(c, 0.05 * float(o.get("dx", 0.0)) + 0.018 * sin(_t * 1.3 + o["f"]))
	var b: Texture2D = level.prop("barris")
	if b:
		# barris amarrados fazem a balsa flutuar (metade deles está debaixo d'água)
		for i in range(int(w / 62.0)):
			draw_texture_rect_region(b, Rect2(-w * 0.5 + 6.0 + i * 62.0, 12.0, 58, 34), Rect2(0, 52, 74, 29))
	var t: Texture2D = level.prop("plataforma")
	if t:
		draw_texture_rect(t, Rect2(-w * 0.5, -2.0, w, 30.0), false)
	draw_set_transform(Vector2.ZERO)
	# água batendo na madeira
	for i in range(3):
		var xx := c.x - w * 0.5 + fmod(_t * 26.0 + i * w / 3.0, w)
		draw_line(Vector2(xx, c.y + 46.0), Vector2(xx + 34.0, c.y + 46.0), Color(0.55, 0.75, 0.85, 0.5), 3.0)

func _d_miragem(o: Dictionary) -> void:
	var c: float = o.get("fase", 0.0)
	var a := 1.0
	if c > 2.1:
		a = 0.13 + 0.05 * sin(_t * 9.0)
	elif c > 1.4:
		a = 0.55 + 0.4 * sin(_t * 26.0)   # vai sumir: pisca antes
	var w: float = o["w"]
	var y: float = o["y"]
	draw_rect(Rect2(o["x"] - w * 0.5, y + 6.0, w, 26.0), Color(1.0, 0.45, 0.7, 0.10 * a))
	var t: Texture2D = level.prop("plataforma_jade")
	if t:
		draw_texture_rect(t, Rect2(o["x"] - w * 0.5, y - 2.0, w, 30.0), false, Color(1.0, 0.72, 0.86, a))
	draw_line(Vector2(o["x"] - w * 0.5, y), Vector2(o["x"] + w * 0.5, y), Color(1, 0.7, 0.85, 0.25 + 0.5 * a), 2.0)

func _d_mesa(o: Dictionary) -> void:
	if not is_instance_valid(o["n"]):
		return
	var t: Texture2D = level.prop("mesa")
	var c: Vector2 = o["n"].position
	if t:
		draw_set_transform(c, 0.06 * signf(o["v"]))
		draw_texture_rect(t, Rect2(-104.0, -108.0, 208.0, 110.0), false)
		draw_set_transform(Vector2.ZERO)
	if o["v"] == 0.0 and absf(level.player.global_position.x - c.x) < 260.0:
		var y := c.y - 128.0 + sin(_t * 5.0) * 4.0
		for d in [-1, 1]:
			draw_colored_polygon(PackedVector2Array([Vector2(c.x + d * 34.0, y), Vector2(c.x + d * 14.0, y - 11.0), Vector2(c.x + d * 14.0, y + 11.0)]), Color(1, 0.85, 0.4, 0.9))

func _d_vento(o: Dictionary) -> void:
	var t: Texture2D = level.prop("torii")
	var h := 250.0
	var ac := clampf(1.0 - (_t - float(o.get("em", -9.0))) / 2.5, 0.0, 1.0)
	if t:
		var w := h * t.get_width() / float(t.get_height())
		var m := Color(0.86, 0.84, 0.88).lerp(Color(1.25, 1.1, 0.9), ac)
		draw_texture_rect(t, Rect2(o["x"] - w * 0.5, GY - h + 4.0, w, h), false, m)
	# fios de vento atravessando o portão
	for i in range(4):
		var k := fmod(_t * 0.9 + i * 0.27, 1.0)
		var y := GY - 40.0 - i * 36.0
		draw_line(Vector2(o["x"] - 70.0 + k * 110.0, y), Vector2(o["x"] - 30.0 + k * 110.0, y - 3.0), Color(1, 0.92, 0.75, sin(k * PI) * (0.35 + 0.5 * ac)), 2.0)

func _d_sino(o: Dictionary) -> void:
	var t: Texture2D = level.prop("sino_grande")
	if t == null:
		return
	o["bal"] = maxf(0.0, float(o.get("bal", 0.0)) - get_process_delta_time() * 0.7)
	var h := 128.0 * float(o["a"][3])
	var w := h * t.get_width() / float(t.get_height())
	var y: float = GY - float(o["a"][2])
	draw_set_transform(Vector2(o["x"], y), 0.07 * sin(_t * 22.0) * o["bal"])
	draw_texture_rect(t, Rect2(-w * 0.5, -h + 3.0, w, h), false, Color(1.3, 1.2, 0.95) if o.get("ok", false) else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if o.get("ok", false):
		draw_arc(Vector2(o["x"], y - h * 0.5), h * 0.62, 0, TAU, 32, Color(1, 0.85, 0.4, 0.55), 3.0)

func _d_espelho(o: Dictionary) -> void:
	var t: Texture2D = level.prop("espelho")
	if t == null:
		return
	var h := 235.0
	var w := h * t.get_width() / float(t.get_height())
	var x: float = o["x"]
	var part: bool = o.get("partido", false)
	draw_texture_rect(t, Rect2(x - w * 0.5, GY - h + 4.0, w, h), false, Color(0.4, 0.38, 0.45) if part else Color.WHITE)
	if part:
		return
	var p = level.player
	if p == null or absf(p.global_position.x - x) > 420.0:
		return
	var a := clampf((420.0 - absf(p.global_position.x - x)) / 160.0, 0.0, 1.0)
	var r: Texture2D = p.spr.sprite_frames.get_frame_texture("idle", 0)
	if r:
		var rh := 108.0
		var rw := rh * r.get_width() / float(r.get_height())
		draw_texture_rect(r, Rect2(x - rw * 0.5 - 4.0, GY - 78.0 - rh, rw, rh), false, Color(0.8, 0.75, 1.0, 0.85 * a))
	if int(o["a"][3]) == _certo and level.luke:
		var l: Texture2D = level.luke.spr.sprite_frames.get_frame_texture("idle", 0)
		if l:
			var lh := 38.0
			var lw := lh * l.get_width() / float(l.get_height())
			draw_texture_rect(l, Rect2(x + 2.0, GY - 78.0 - lh, lw, lh), false, Color(0.95, 0.92, 1.0, 0.95 * a))

func _d_luar(o: Dictionary) -> void:
	var x0: float = o["x"]
	var x1: float = float(o["a"][2])
	var topo := GY - 1100.0
	var pts := PackedVector2Array([Vector2(x0 + 160.0, topo), Vector2(x1 + 60.0, topo), Vector2(x1, GY), Vector2(x0, GY)])
	draw_polygon(pts, PackedColorArray([Color(0.75, 0.7, 1.0, 0.0), Color(0.75, 0.7, 1.0, 0.0), Color(0.75, 0.7, 1.0, 0.17), Color(0.75, 0.7, 1.0, 0.17)]))
	for i in range(18):
		var k := fmod(_t * 0.09 + i * 0.137, 1.0)
		var px := x0 + fmod(i * 173.0, x1 - x0) + sin(_t + i) * 14.0
		draw_circle(Vector2(px, GY - k * 700.0), 2.5 + (i % 3), Color(0.9, 0.87, 1.0, sin(k * PI) * 0.75))

func _d_morador(o: Dictionary) -> void:
	if o["salvo"] or not is_instance_valid(o["v"]):
		return
	var f := Game.FONT_SERIF
	var y := GY - 165.0 + sin(_t * 6.0) * 4.0
	draw_string_outline(f, Vector2(o["x"] - 40.0, y), "!", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 34, 8, Color(0, 0, 0, 0.9))
	draw_string(f, Vector2(o["x"] - 40.0, y), "!", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 34, Color(1, 0.8, 0.35))
