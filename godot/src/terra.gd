extends Node2D
# Mecânicas próprias das terras 3 e 4 (v0.17):
#  · Mosteiro de Wu: névoa da apatia (Ren fica lento) e sinos grandes que a dissipam.
#  · Porto de Qinglong: baús da cobiça (prêmio que chama ladrões).
#  · Aliado descendente de artesão que dá a pista da fase (docs/13).

var level: Node
var GY := 900.0
var fogs: Array = []      # {x0, x1, life (-1 = fixa), off (s sem névoa)}
var bells: Array = []     # {x, t (balanço)}
var chests: Array = []    # {x, open}
var mirrors: Array = []   # {x, usado}: espelhos da Inveja que soltam o reflexo de Ren
var _fog_layer: Node2D
var _t := 0.0

func setup(lv: Node) -> void:
	level = lv
	GY = lv.GY
	var D: Dictionary = lv.D
	for n in D.get("nevoas", []):
		fogs.append({"x0": float(n[0]), "x1": float(n[1]), "life": -1.0, "off": 0.0})
	for x in D.get("sinos", []):
		var b := {"x": float(x), "t": 0.0}
		bells.append(b)
		lv._interactables.append({"rect": Rect2(x - 110, GY - 260, 220, 260), "prompt": "ATACAR: tocar o sino", "cb": func(): ring_bell(b), "pos": Vector2(x, GY - 250)})
	for x in D.get("baus", []):
		var c := {"x": float(x), "open": false}
		chests.append(c)
		lv._interactables.append({"rect": Rect2(x - 90, GY - 140, 180, 140), "prompt": "ATACAR: abrir o baú", "cb": func(): open_chest(c), "pos": Vector2(x, GY - 130)})
	for x in D.get("espelhos", []):
		mirrors.append({"x": float(x), "usado": false})
	if D.has("aliado"):
		var al: Array = D["aliado"]
		var v = lv._villager(al[1], Vector2(al[0], GY + 2.0), -1, "idle")
		var key := "aliado_" + String(lv.level_id)
		lv._interactables.append({"rect": Rect2(float(al[0]) - 80, GY - 170, 160, 170), "prompt": "ATACAR: ouvir", "cb": func(): lv.say(key), "pos": Vector2(al[0], GY - 175)})
		v.z_index = 0
	_fog_layer = Node2D.new()
	_fog_layer.z_index = 22
	_fog_layer.draw.connect(_draw_fog)
	lv.add_child.call_deferred(_fog_layer)

# névoa temporária (golpe de Wu, monge do sino)
func add_fog(x0: float, x1: float, life: float) -> void:
	fogs.append({"x0": x0, "x1": x1, "life": life, "off": 0.0, "grow": 0.0})

func in_fog(x: float) -> bool:
	for f in fogs:
		if f["off"] <= 0.0 and x > f["x0"] and x < f["x1"]:
			return true
	return false

func ring_bell(b: Dictionary) -> void:
	b["t"] = 2.5
	Game.sfx("sino", 2.0, 0.0)
	Game.sfx("sino", -6.0, 0.0)
	level.shake(3.0)
	for k in range(3):
		get_tree().create_timer(k * 0.15).timeout.connect(func():
			load("res://src/fx.gd").spawn(level, "ring", Vector2(b["x"], GY - 200), {"col": Color(0.85, 0.75, 1.0), "r": 220.0 + k * 160.0, "life": 0.6}))
	var cleared := false
	for f in fogs:
		if absf((f["x0"] + f["x1"]) * 0.5 - b["x"]) < 1000.0:
			f["off"] = 10.0
			cleared = true
	for e in get_tree().get_nodes_in_group("foes"):
		if is_instance_valid(e) and not e.get("is_boss") and absf(e.global_position.x - b["x"]) < 700.0:
			e.stun_t = maxf(e.stun_t, 1.2)
	if cleared:
		level.toast("O sino espanta a névoa... por um tempo.")

func open_chest(c: Dictionary) -> void:
	if c["open"]:
		return
	c["open"] = true
	Game.sfx("pickup", -2.0)
	Game.sfx("chains", -6.0)
	for i in range(3):
		level.spawn_pickup(["cura", "ki", "cura"][i], Vector2(c["x"] - 60.0 + i * 60.0, GY - 120.0))
	# a cobiça cobra: dois ladrões saltam das sombras
	level.toast("O ouro tinha dono... os ladrões vêm cobrar!")
	level.shake(5.0)
	for d in [-1, 1]:
		var x: float = c["x"] + d * 520.0
		if level.ground_at(x) < 5000.0:
			var e = level.spawn_enemy("ladrao", x, GY - 4.0, "puxao" if d < 0 else "")
			e.state = "chase"

func _process(dt: float) -> void:
	_t += dt
	var i := fogs.size() - 1
	while i >= 0:
		var f: Dictionary = fogs[i]
		f["grow"] = minf(1.0, float(f.get("grow", 1.0)) + dt * 2.5)
		if f["off"] > 0.0:
			f["off"] -= dt
		if f["life"] > 0.0:
			f["life"] -= dt
			if f["life"] <= 0.0:
				fogs.remove_at(i)
		i -= 1
	for b in bells:
		b["t"] = maxf(0.0, b["t"] - dt)
	var p = level.player
	if p and not level.frozen:
		for m in mirrors:
			if not m["usado"] and absf(p.global_position.x - m["x"]) < 260.0:
				m["usado"] = true
				Game.sfx("clash", -4.0)
				Game.sfx("whisper", -4.0)
				load("res://src/fx.gd").spawn(level, "ring", Vector2(m["x"], GY - 120), {"col": Color(0.75, 0.5, 1.0), "r": 160.0, "life": 0.5})
				load("res://src/fx.gd").spawn(level, "spark", Vector2(m["x"], GY - 120), {"col": Color(0.85, 0.7, 1.0), "r": 120.0, "life": 0.35})
				var e = level.spawn_enemy("reflexo", m["x"], GY - 4.0)
				e.state = "chase"
				e.cd = 0.6
	if p and not level.frozen and p.global_position.y > GY - 160.0 and in_fog(p.global_position.x):
		p.apply_slow(0.25)
	queue_redraw()
	if _fog_layer:
		_fog_layer.queue_redraw()

func _draw() -> void:
	var bt: Texture2D = level.prop("sino_grande")
	for b in bells:
		var sw: float = sin(_t * 9.0) * 0.06 * b["t"]
		if bt:
			var h := 250.0
			var w := h * bt.get_width() / float(bt.get_height())
			_shadow(Vector2(b["x"], GY), w * 0.8)
			draw_set_transform(Vector2(b["x"], GY - h + 4.0), sw, Vector2.ONE)
			draw_texture_rect(bt, Rect2(-w / 2.0, 0, w, h), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_rect(Rect2(b["x"] - 50, GY - 220, 100, 220), Color(0.3, 0.22, 0.12))
		if b["t"] > 0.0:
			draw_circle(Vector2(b["x"], GY - 150), 90.0 * b["t"], Color(0.75, 0.6, 1.0, 0.05 * b["t"]))
	for c in chests:
		var t: Texture2D = level.prop("bau_aberto" if c["open"] else "bau")
		var h2 := 92.0
		if t:
			var w2 := h2 * t.get_width() / float(t.get_height())
			_shadow(Vector2(c["x"], GY), w2 * 0.8)
			draw_texture_rect(t, Rect2(c["x"] - w2 / 2.0, GY - h2 + 4.0, w2, h2), false)
		else:
			draw_rect(Rect2(c["x"] - 50, GY - 70, 100, 70), Color(0.45, 0.08, 0.08))
		if not c["open"]:
			draw_circle(Vector2(c["x"], GY - 50), 60.0 + 6.0 * sin(_t * 3.0), Color(1, 0.8, 0.3, 0.07))

func _draw_fog() -> void:
	for f in fogs:
		if f["off"] > 0.0:
			# névoa espantada: só um fiapo no chão
			_fog_band(f, 0.18)
			continue
		var fade := 1.0
		if f["life"] > 0.0:
			fade = minf(1.0, f["life"] / 0.6)
		_fog_band(f, fade * float(f.get("grow", 1.0)))

var _puff: Texture2D
func _fog_band(f: Dictionary, a: float) -> void:
	if _puff == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 64
		gt.height = 64
		_puff = gt
	var x0: float = f["x0"]
	var x1: float = f["x1"]
	var n := int((x1 - x0) / 55.0) + 1
	for k in range(n):
		var x := x0 + 30.0 + k * 55.0 + sin(_t * 0.7 + k) * 16.0
		var y := GY - 40.0 + sin(_t * 1.3 + k * 1.7) * 12.0
		var r := 95.0 + 20.0 * sin(_t * 0.9 + k * 2.3)
		_fog_layer.draw_texture_rect(_puff, Rect2(x - r, y - r * 0.8, r * 2.0, r * 1.6), false, Color(0.6, 0.42, 0.95, 0.34 * a))
		_fog_layer.draw_texture_rect(_puff, Rect2(x - r * 0.7 + 18.0, y - r * 1.3, r * 1.4, r * 1.2), false, Color(0.7, 0.55, 1.0, 0.2 * a))
	_fog_layer.draw_texture_rect(_puff, Rect2(x0 - 40.0, GY - 40.0, x1 - x0 + 80.0, 70.0), false, Color(0.62, 0.46, 0.95, 0.5 * a))

func _shadow(c: Vector2, w: float) -> void:
	var pts := PackedVector2Array()
	for i in range(18):
		var a := TAU * i / 18.0
		pts.append(c + Vector2(cos(a) * w * 0.5, sin(a) * 7.0))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.38))
