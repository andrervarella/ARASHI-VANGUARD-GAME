extends Node2D
# Efeitos rápidos desenhados por código: corte, faísca, onda, poeira, texto.

var kind := "spark"
var t := 0.0
var life := 0.25
var col := Color.WHITE
var dir := 1
var r := 80.0
var txt := ""
var low := false
var _seed := 0

static func spawn(parent: Node, k: String, pos: Vector2, opts := {}) -> Node2D:
	var f = load("res://src/fx.gd").new()
	f.kind = k
	f.position = pos
	for key in opts:
		f.set(key, opts[key])
	f._seed = randi()
	f.z_index = 20
	parent.add_child(f)
	return f

# (v0.18) cortes, anéis, faíscas e estocadas com textura lisa e brilho aditivo (acabamento da ficha do Ren)
const TEX_KINDS := ["slash", "rise", "thrust", "ring", "spark", "aura"]
static var _tx := {}
static func tex(n: String) -> Texture2D:
	if not _tx.has(n):
		_tx[n] = load("res://assets/fx/%s.png" % n)
	return _tx[n]

func _ready() -> void:
	if kind in TEX_KINDS:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m

func _tex_at(n: String, rot: float, sc: Vector2, rad: float, c: Color) -> void:
	draw_set_transform(Vector2.ZERO, rot, sc)
	draw_texture_rect(tex(n), Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, c)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _process(dt: float) -> void:
	t += dt
	if t >= life:
		queue_free()
		return
	if kind == "text":
		position.y -= 60.0 * dt
	queue_redraw()

func _draw() -> void:
	var k := t / life
	var a := 1.0 - k
	match kind:
		"slash":
			# meia-lua do corte: varre um pouco, cresce e some; núcleo branco por cima da cor
			var sw := lerpf(-0.35, 0.12, minf(1.0, k * 2.5))
			var grow := 0.82 + 0.23 * minf(1.0, k * 3.0)
			var sy := 0.45 if low else 1.0
			var rot := (sw + (0.35 if low else 0.0)) * dir
			_tex_at("arco", rot, Vector2(dir * grow, grow * sy), r * 1.05, Color(col.r, col.g, col.b, a))
			_tex_at("arco", rot, Vector2(dir * grow * 0.97, grow * sy * 0.97), r * 1.05, Color(1, 1, 1, 0.55 * a * a))
		"spark":
			var rng := RandomNumberGenerator.new()
			rng.seed = _seed
			var g := 0.5 + 0.7 * minf(1.0, k * 4.0)
			_tex_at("brilho", 0.0, Vector2.ONE, r * 0.7 * g, Color(col.r, col.g, col.b, 0.7 * a))
			_tex_at("faisca", rng.randf() * 0.8, Vector2.ONE, r * g, Color(1, 1, 1, a))
			_tex_at("faisca", 0.785 + rng.randf() * 0.5, Vector2.ONE, r * 0.6 * g, Color(col.r, col.g, col.b, a))
		"ring":
			_tex_at("anel", 0.0, Vector2.ONE, r * (0.25 + k), Color(col.r, col.g, col.b, a))
		"wave":
			# onda de choque no chão (meia-elipse)
			var w := r * (0.3 + k * 1.2)
			draw_arc(Vector2.ZERO, w, PI, TAU, 32, Color(col.r, col.g, col.b, a), 8.0 * a + 1.0)
		"dust":
			# (v0.33) nuvem de poeira em pixel art (PixelLab), no lugar dos círculos cinza
			var q := mini(6, int(k * 7.0))
			var lg := r * 2.4
			var at := lg * 0.5
			draw_texture_rect_region(tex("poeira"), Rect2(-lg * 0.5, -at * 0.84, lg * (1.0 if _seed % 2 == 0 else -1.0), at), Rect2(q * 96, 0, 96, 48), Color(col.r, col.g, col.b, 0.9 * minf(1.0, (1.0 - k) * 3.0)))
		"text":
			var font := Game.FONT_SERIF
			draw_string_outline(font, Vector2(-260, 0), tr(txt), HORIZONTAL_ALIGNMENT_CENTER, 520, 30, 8, Color(0, 0, 0, a))
			draw_string(font, Vector2(-260, 0), tr(txt), HORIZONTAL_ALIGNMENT_CENTER, 520, 30, Color(col.r, col.g, col.b, a))
		"rise":
			# corte ascendente: a meia-lua abre para cima e para a frente
			var g2 := 0.85 + 0.2 * minf(1.0, k * 3.0)
			var rot2 := (-1.0 + 0.4 * minf(1.0, k * 2.5)) * dir
			_tex_at("arco", rot2, Vector2(dir * g2, g2), r * 1.05, Color(col.r, col.g, col.b, a))
			_tex_at("arco", rot2, Vector2(dir * g2 * 0.97, g2 * 0.97), r * 1.05, Color(1, 1, 1, 0.5 * a * a))
		"thrust":
			# estocada: feixe de luz que dispara para a frente
			var ln := r * (0.5 + 0.6 * minf(1.0, k * 3.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1))
			draw_texture_rect(tex("estocada"), Rect2(0, -26, ln, 52), false, Color(col.r, col.g, col.b, a))
			draw_texture_rect(tex("estocada"), Rect2(0, -12, ln * 0.95, 24), false, Color(1, 1, 1, 0.8 * a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"streak":
			# rastro de luz subindo ao céu (selos se rompendo)
			var d := Vector2(cos(r), sin(r))
			var head := d * 1400.0 * minf(1.0, k * 1.6)
			var tail := d * 1400.0 * maxf(0.0, k * 1.6 - 0.45)
			draw_line(tail, head, Color(col.r, col.g, col.b, 0.35 * a), 26.0)
			draw_line(tail, head, Color(col.r, col.g, col.b, 0.9 * a), 9.0)
			draw_circle(head, 14.0, Color(1, 1, 1, a))
		"aura":
			_tex_at("brilho", 0.0, Vector2.ONE, r * (0.6 + 0.4 * k), Color(col.r, col.g, col.b, 0.5 * a))
