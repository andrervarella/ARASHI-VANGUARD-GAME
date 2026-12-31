extends CanvasLayer
# (v0.43) Golpe final: a vida do demônio acabou, o tempo para e o anel se fecha sobre ele.
# ESPADA na hora certa = corte perfeito (vida e Ruptura de volta). Errar ou não tocar: o chefe cai do mesmo jeito.
# Conta em tempo real, então nunca prende a luta: sem toque nenhum, termina sozinho.
const DUR := 1.15          # até o anel sumir
const JAN_A := 0.62        # janela do toque perfeito (fração do anel)
const JAN_B := 0.94
var level: Node
var foe: Node
var ren: Node
var info: Array
var t := 0.0
var fase := "anel"
var perfeito := false
var _c: Control
var _solto := false        # só vale um toque novo: quem já estava batendo não erra por isso

func _ready() -> void:
	layer = 12
	_c = Control.new()
	_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_c.draw.connect(_desenha)
	add_child(_c)
	ren.locked = true
	ren.guarding = false
	ren.state = "normal"
	ren.velocity = Vector2.ZERO
	Engine.time_scale = 0.06
	Game.sfx("sino", 0.0, 0.0)
	Game.vibra(60)

func _alvo() -> Vector2:
	return level.get_viewport().get_canvas_transform() * (foe.global_position + Vector2(0, -float(foe.h) * 0.55))

var _ms := 0
func _process(_dt: float) -> void:
	if not is_instance_valid(foe) or not is_instance_valid(ren):
		_solta()
		return
	# tempo real, com teto por quadro: um engasgo do celular não come a janela do toque
	var ag := Time.get_ticks_usec()
	t += minf(0.05, (ag - _ms) / 1000000.0) if _ms > 0 else 0.0
	_ms = ag
	if fase == "anel":
		if t < 0.12:
			_solto = false
		var h = level.hud
		if not h.attack_down:
			_solto = true
		elif _solto and t > 0.12:
			var k := t / DUR
			perfeito = k >= JAN_A and k <= JAN_B
			_corta()
		if fase == "anel" and t >= DUR:
			_corta()
	_c.queue_redraw()

func _corta() -> void:
	fase = "corte"
	Engine.time_scale = 1.0
	var d := 1 if foe.global_position.x > ren.global_position.x else -1
	ren.facing = d
	ren.spr.set_facing(d)
	ren.spr.play_anim("finisher", true, 1.2)
	var de: Vector2 = ren.global_position
	var x1 := clampf(foe.global_position.x + d * 170.0, level.arena_x0 + 60.0, level.arena_x1 - 60.0)
	var para := Vector2(x1, level.GY - 2.0)
	Game.sfx("slash3", 2.0)
	Game.sfx("ren_effort", -2.0)
	for i in range(5):
		ren.global_position = de.lerp(para, float(i + 1) / 5.0)
		ren._rastro(Color(info[2].r, info[2].g, info[2].b, 0.55), Vector2.ZERO, 0.35)
		await get_tree().process_frame
		if not is_instance_valid(foe) or not is_instance_valid(ren):
			_solta()
			return
	ren.velocity = Vector2.ZERO
	var centro: Vector2 = foe.global_position + Vector2(0, -foe.h * 0.55)
	load("res://src/golpe_forte.gd").final(level, centro, d, info[1] if perfeito else "", info[2])
	Game.sfx("hit_big", 2.0)
	Game.sfx("impact", 0.0)
	Game.vibra(140 if perfeito else 80)
	level.shake(22.0 if perfeito else 12.0)
	level.racha(foe.global_position.x, 1.6)
	if perfeito:
		Game.flash(Color(1, 0.97, 0.85, 0.85), 0.3)
		ren.heal(3)
		ren.gain_ki(100.0)
		level.toast(tr("%s! Vida e Ruptura restauradas.") % tr(info[0]))
		Game.data["finais_perfeitos"] = int(Game.data.get("finais_perfeitos", 0)) + 1
	_solta()

func _solta() -> void:
	fase = "fim"
	Engine.time_scale = 1.0
	if is_instance_valid(ren):
		ren.locked = false
		ren.invuln = maxf(ren.invuln, 1.5)
	if is_instance_valid(foe):
		foe.finalizando = false
		foe.die()
	queue_free()

func _exit_tree() -> void:
	if fase == "anel":
		Engine.time_scale = 1.0

func _desenha() -> void:
	if fase != "anel" or not is_instance_valid(foe):
		return
	var vs := _c.get_viewport_rect().size
	_c.draw_rect(Rect2(Vector2.ZERO, vs), Color(0.05, 0.0, 0.02, 0.42))
	var c := _alvo()
	c = Vector2(clampf(c.x, 130.0, vs.x - 130.0), clampf(c.y, 120.0, vs.y - 150.0))
	var k := clampf(t / DUR, 0.0, 1.0)
	var bom := k >= JAN_A and k <= JAN_B
	var cor: Color = info[2]
	var alvo_r := 46.0
	var r := lerpf(210.0, 26.0, k)
	_c.draw_arc(c, alvo_r, 0, TAU, 48, Color(0, 0, 0, 0.8), 15.0)
	_c.draw_arc(c, alvo_r, 0, TAU, 48, Color(1, 0.86, 0.4) if not bom else Color(1, 1, 0.9), 9.0)
	_c.draw_arc(c, r, 0, TAU, 64, Color(0, 0, 0, 0.7), 10.0)
	_c.draw_arc(c, r, 0, TAU, 64, cor.lightened(0.5 if bom else 0.1), 6.0)
	var f := Game.FONT_SERIF
	var txt := tr("ESPADA!")
	var tam := 34 if bom else 26
	var p := Vector2(0, c.y + 100.0)
	_c.draw_string_outline(f, p, txt, HORIZONTAL_ALIGNMENT_CENTER, c.x * 2.0, tam, 9, Color(0, 0, 0, 0.95))
	_c.draw_string(f, p, txt, HORIZONTAL_ALIGNMENT_CENTER, c.x * 2.0, tam, Color(1, 0.95, 0.75) if bom else Color(1, 0.8, 0.45))
