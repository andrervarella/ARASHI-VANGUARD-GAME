extends Node2D
# (v0.44, DEC-041) Luz dos poderes: o golpe especial e a magia iluminam Ren, os inimigos e o chão em volta.
# No máximo 4 luzes ao mesmo tempo, só em combate; no modo leve, nenhuma.
const MAX := 4
const LUZ := preload("res://src/luz_hd2d.gd")
var _l: Array = []   # {n, quem, desl, e, t, dur}

func acende(quem: Node2D, cor: Color, raio := 260.0, energia := 0.8, dur := 0.6, desl := Vector2(0, -80)) -> void:
	if Game.leve() or quem == null or not is_instance_valid(quem):
		return
	var livre = null
	for o in _l:
		if o["quem"] == quem and o["dur"] > 0.0 and o["t"] < o["dur"] and o["n"].color == cor:
			livre = o   # a mesma fonte só renova
	if livre == null:
		if _l.size() >= MAX:
			# lotou: a magia mais antiga cede o lugar; a aura do chefe e a luz de Ren ficam
			for o in _l:
				if not is_instance_valid(o["quem"]) or o["quem"].is_in_group("enemy_shot"):
					livre = o
					break
			if livre == null:
				return
		else:
			var n := PointLight2D.new()
			n.texture = LUZ.halo()
			n.blend_mode = Light2D.BLEND_MODE_ADD
			add_child(n)
			# a pintura do fundo fica noutra camada: o halo leva a luz até ela
			var h := Sprite2D.new()
			h.texture = LUZ.halo()
			h.z_index = -3
			var m := CanvasItemMaterial.new()
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			h.material = m
			n.add_child(h)
			livre = {"n": n}
		_l.erase(livre)
		_l.append(livre)
	var luz: PointLight2D = livre["n"]
	luz.color = cor
	luz.texture_scale = raio / 128.0
	luz.get_child(0).scale = Vector2.ONE * raio / 128.0 * 1.15
	luz.enabled = true
	livre["quem"] = quem
	livre["desl"] = desl
	livre["e"] = energia
	livre["t"] = 0.0
	livre["dur"] = dur
	luz.global_position = quem.global_position + desl
	_forca(luz, energia)

# os personagens são escuros: a luz precisa de força para aparecer neles
func _forca(luz: PointLight2D, e: float) -> void:
	e *= Game.BRILHOS[0] / Game.BRILHOS[Game.brilho]   # no SOL FORTE o mundo já está claro: não estoura
	luz.energy = e * 2.4
	luz.get_child(0).modulate = Color(luz.color.r, luz.color.g, luz.color.b, 0.3 * e)

func apaga() -> void:
	for o in _l:
		o["n"].queue_free()
	_l.clear()

func acesas() -> int:
	return _l.filter(func(o): return o["n"].enabled).size()

func _process(dt: float) -> void:
	for o in _l:
		var luz: PointLight2D = o["n"]
		if not luz.enabled:
			continue
		o["t"] += dt
		if is_instance_valid(o["quem"]) and o["quem"].is_inside_tree():
			luz.global_position = o["quem"].global_position + o["desl"]
		elif o["dur"] - o["t"] > 0.18:
			o["t"] = o["dur"] - 0.18   # quem carregava a luz sumiu: ela se apaga onde estava
		var f: float = clampf((o["dur"] - o["t"]) / 0.18, 0.0, 1.0)
		_forca(luz, o["e"] * f * (0.92 + 0.08 * sin(o["t"] * 31.0)))
		if o["t"] >= o["dur"]:
			luz.enabled = false
	_l = _l.filter(func(o):
		if o["n"].enabled:
			return true
		o["n"].queue_free()
		return false)
