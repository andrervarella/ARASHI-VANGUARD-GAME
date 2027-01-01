extends Node2D
# (v0.44, DEC-041) A arena muda quando o demônio entra na segunda metade da luta. Nada foi repintado:
# o céu troca de cor, a lua cresce e cada pecado toma o lugar do seu jeito. Só visual: não fere nem atrapalha.
# céu, chão e brasa: cores do shader · lua: [x, y, raio, cresce] · chuva: o que cai (ou sobe) · luz: aura do chefe
const T := {
	"baku": {"alto": Vector3(1.6, 0.74, 0.55), "baixo": Vector3(1.5, 0.85, 0.65), "brasa": Vector3(0.62, 0.22, 0.04), "lua": Vector4(0.534, 0.117, 0.18, 0.55),
		"chuva": "brasas", "cor": Color(1.0, 0.5, 0.15), "chao": Color(1.0, 0.36, 0.06), "som": "baku_laugh"},
	"xui": {"alto": Vector3(0.62, 1.05, 0.5), "baixo": Vector3(0.75, 1.1, 0.55), "brasa": Vector3(0.1, 0.3, 0.04),
		"chuva": "vapor", "cor": Color(0.5, 0.9, 0.3)},
	"wu": {"alto": Vector3(0.45, 0.42, 0.85), "baixo": Vector3(0.6, 0.55, 1.0), "brasa": Vector3(0.14, 0.08, 0.3),
		"chuva": "cinza", "cor": Color(0.7, 0.6, 1.0)},
	"kairen": {"alto": Vector3(0.62, 0.72, 0.8), "baixo": Vector3(1.15, 0.95, 0.6), "brasa": Vector3(0.4, 0.26, 0.04),
		"chuva": "moedas", "cor": Color(1.0, 0.82, 0.3), "raios": true},
	"executor": {"alto": Vector3(1.35, 0.6, 0.5), "baixo": Vector3(1.25, 0.8, 0.7), "brasa": Vector3(0.45, 0.12, 0.03), "lua": Vector4(0.668, 0.25, 0.22, 0.35),
		"chuva": "brasas", "cor": Color(1.0, 0.45, 0.2)},
	"mei": {"alto": Vector3(0.45, 1.05, 0.8), "baixo": Vector3(0.6, 1.1, 0.85), "brasa": Vector3(0.04, 0.3, 0.18), "lua": Vector4(0.622, 0.13, 0.13, 0.5),
		"chuva": "cacos", "cor": Color(0.5, 1.0, 0.75)},
	"shuyin": {"alto": Vector3(1.35, 0.62, 1.05), "baixo": Vector3(1.15, 0.8, 1.05), "brasa": Vector3(0.4, 0.06, 0.24), "lua": Vector4(0.624, 0.132, 0.13, 0.6),
		"chuva": "petalas", "cor": Color(1.0, 0.6, 0.8)},
	"seiran": {"alto": Vector3(0.75, 0.55, 1.2), "baixo": Vector3(0.85, 0.7, 1.25), "brasa": Vector3(0.2, 0.08, 0.5), "lua": Vector4(0.507, 0.156, 0.15, 0.6),
		"chuva": "sobe", "cor": Color(0.8, 0.65, 1.0)},
	"shin": {"alto": Vector3(0.95, 0.5, 0.55), "baixo": Vector3(1.2, 0.7, 0.65), "brasa": Vector3(0.5, 0.05, 0.04), "lua": Vector4(0.622, 0.117, 0.14, 0.6),
		"chuva": "brasas", "cor": Color(1.0, 0.3, 0.2), "chao": Color(1.0, 0.16, 0.08)},
}
const SINAIS := {"ira": "怒", "gula": "食", "preguica": "怠", "avareza": "貪", "inveja": "妬", "luxuria": "欲", "soberba": "傲"}
const COR_SINAL := {"ira": Color(1, 0.4, 0.15), "gula": Color(0.5, 0.95, 0.4), "preguica": Color(0.7, 0.6, 1), "avareza": Color(1, 0.82, 0.3),
	"inveja": Color(0.35, 1, 0.65), "luxuria": Color(1, 0.5, 0.75), "soberba": Color(0.75, 0.55, 1)}
var level: Node
var tema := {}
var k := 0.0
var _mat: ShaderMaterial
var _ps: CPUParticles2D
var _t := 0.0
var _raio := 0.0
var _prox := 3.0
var _fim := false
var _sinais := {}

func setup(lv: Node, quem: String) -> void:
	level = lv
	tema = T[quem]
	_mat = lv._bg.material
	z_index = -1   # atrás de quem luta
	_mat.set_shader_parameter("alto", tema["alto"])
	_mat.set_shader_parameter("baixo", tema["baixo"])
	_mat.set_shader_parameter("brasa", tema["brasa"])
	if tema.has("lua"):
		_mat.set_shader_parameter("lua", tema["lua"])
	_chuva()
	if quem == "shin":
		_poe_sinais()
	level.shake(9.0)
	Game.sfx("impact", -6.0, 0.0)
	Game.sfx("absorb", -6.0, 0.0)

func acaba() -> void:
	_fim = true
	if _ps:
		_ps.emitting = false

func _process(dt: float) -> void:
	_t += dt
	k = move_toward(k, 0.0 if _fim else 1.0, dt / 2.4)
	_mat.set_shader_parameter("k", smoothstep(0.0, 1.0, k))
	if _ps and is_instance_valid(_ps):
		_ps.modulate.a = k
	if level._meio:
		# as peças do plano do meio pegam a luz da arena, como a pintura
		level._meio.tinge(k, tema["baixo"], tema["brasa"])
		level._meio.limpa = not _sinais.is_empty() and not _fim
	if _fim and k <= 0.0:
		_mat.set_shader_parameter("raio", 0.0)
		for s in _sinais.values():
			s.queue_free()
		queue_free()
		return
	if tema.has("raios") and not _fim:
		_prox -= dt
		if _prox <= 0.0:
			# relâmpago no fundo: um clarão só, que some devagar (nada de piscar rápido)
			_prox = randf_range(5.0, 8.5)
			_raio = 1.0
			Game.sfx("impact", -12.0, 0.2)
		_raio = move_toward(_raio, 0.0, dt * 1.4)
		_mat.set_shader_parameter("raio", _raio * 0.9)
	var b = level.boss
	if b != null and is_instance_valid(b) and not b.get("dead") and not _fim and fmod(_t, 0.5) < dt:
		level.luz(b, tema["cor"], 300.0, 0.42, 0.72, Vector2(0, -110))
	for s in _sinais:
		var ativo: bool = b != null and is_instance_valid(b) and b.get("state") == "pecado" and (b.get("_agora") as Array).has(s)
		var c: Color = COR_SINAL[s]
		_sinais[s].modulate = _sinais[s].modulate.lerp(Color(c.r, c.g, c.b, 1.0 * k) if ativo else Color(0.95, 0.7, 0.5, 0.42 * k), minf(1.0, dt * 6.0))
		_sinais[s].scale = _sinais[s].scale.lerp(Vector2.ONE * (1.25 if ativo else 0.8), minf(1.0, dt * 8.0))
	if tema.has("chao"):
		queue_redraw()

# o calor sobe do chão da arena
func _draw() -> void:
	if not tema.has("chao"):
		return
	var c: Color = tema["chao"]
	var x0: float = level.arena_x0 - 200.0
	var x1: float = level.arena_x1 + 200.0
	var h := 150.0 + 18.0 * sin(_t * 1.9)
	var f := Color(c.r, c.g, c.b, 0.3 * k * (0.85 + 0.15 * sin(_t * 3.1)))
	var n := Color(c.r, c.g, c.b, 0.0)
	draw_polygon(PackedVector2Array([Vector2(x0, level.GY), Vector2(x1, level.GY), Vector2(x1, level.GY - h), Vector2(x0, level.GY - h)]), PackedColorArray([f, f, n, n]))
	draw_polygon(PackedVector2Array([Vector2(x0, level.GY), Vector2(x1, level.GY), Vector2(x1, level.GY + 34.0), Vector2(x0, level.GY + 34.0)]), PackedColorArray([f, f, n, n]))

# os sete pecados acesos no céu; o que Shin-Oni está usando brilha (e diz qual poder o quebra)
func _poe_sinais() -> void:
	var i := 0
	for s in SINAIS:
		var n := Node2D.new()
		var a := lerpf(-1.0, 1.0, i / 6.0)
		n.position = Vector2(level.get_viewport().get_visible_rect().size.x * 0.5 + a * 300.0, 150.0 + a * a * 34.0)
		n.modulate.a = 0.0
		var ch: String = SINAIS[s]
		n.draw.connect(func():
			n.draw_circle(Vector2.ZERO, 30.0, Color(0.02, 0, 0, 0.6))
			n.draw_arc(Vector2.ZERO, 30.0, 0, TAU, 28, Color.WHITE, 2.0)
			n.draw_string(Game.FONT_SERIF, Vector2(-20, 15), ch, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 38, Color.WHITE))
		level._bg_layer.add_child(n)   # no céu, atrás de tudo, logo abaixo da barra de vida
		_sinais[s] = n
		i += 1

func _chuva() -> void:
	var p := CPUParticles2D.new()
	_ps = p
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(640, 20)
	p.position = Vector2(0, -330)
	p.lifetime = 4.0
	p.amount = 34
	p.color = tema["cor"]
	p.z_index = -2   # atrás da luta: não confunde com ataque nem com item
	match tema["chuva"]:
		"brasas":
			p.position = Vector2(0, 260)
			p.direction = Vector2(0.25, -1)
			p.spread = 18
			p.gravity = Vector2(18, -26)
			p.initial_velocity_min = 90
			p.initial_velocity_max = 210
			p.scale_amount_min = 3
			p.scale_amount_max = 6
			p.amount = 44
		"vapor":
			p.texture = load("res://assets/fx/nevoa_faixa.png")
			p.position = Vector2(0, 250)
			p.direction = Vector2(0, -1)
			p.gravity = Vector2(0, -10)
			p.initial_velocity_min = 20
			p.initial_velocity_max = 55
			p.scale_amount_min = 1.2
			p.scale_amount_max = 2.4
			p.amount = 12
			p.lifetime = 6.0
			p.color = Color(0.45, 0.75, 0.25, 0.14)
		"cinza":
			p.direction = Vector2(-0.5, 1)
			p.spread = 20
			p.gravity = Vector2(-6, 6)
			p.initial_velocity_min = 40
			p.initial_velocity_max = 90
			p.scale_amount_min = 3
			p.scale_amount_max = 5
			p.lifetime = 8.0
			p.preprocess = 2.0
			p.color = Color(0.85, 0.82, 1.0, 0.6)
		"moedas", "cacos":
			p.texture = _losango(tema["chuva"] == "moedas")
			p.direction = Vector2(-0.12, 1)
			p.gravity = Vector2(0, 240 if tema["chuva"] == "moedas" else 30)
			p.initial_velocity_min = 90
			p.initial_velocity_max = 170
			p.angular_velocity_min = -260
			p.angular_velocity_max = 260
			p.angle_max = 360
			p.scale_amount_min = 1.6
			p.scale_amount_max = 2.6
			p.amount = 20
			p.color = Color.WHITE
			if tema["chuva"] == "moedas":
				# ouro velho e miúdo: as relíquias que Kairen joga são grandes e brilham
				p.lifetime = 2.2
				p.color = Color(0.5, 0.42, 0.3, 0.65)
				p.scale_amount_min = 1.0
				p.scale_amount_max = 1.6
		"petalas":
			p.texture = _losango(false, true)
			p.position = Vector2(560, -60)
			p.emission_rect_extents = Vector2(60, 300)
			p.direction = Vector2(-1, 0.25)
			p.gravity = Vector2(0, 20)
			p.initial_velocity_min = 220
			p.initial_velocity_max = 380
			p.angular_velocity_min = -200
			p.angular_velocity_max = 200
			p.angle_max = 360
			p.scale_amount_min = 1.8
			p.scale_amount_max = 3.0
			p.amount = 34
			p.color = Color.WHITE
		"sobe":
			p.position = Vector2(0, 270)
			p.direction = Vector2(0, -1)
			p.gravity = Vector2(0, -60)
			p.initial_velocity_min = 20
			p.initial_velocity_max = 70
			p.scale_amount_min = 3
			p.scale_amount_max = 7
	if Game.leve():
		p.amount = maxi(6, p.amount / 2)
	level.cam.add_child(p)
	tree_exiting.connect(func():
		if is_instance_valid(p): p.queue_free())

# figurinhas de poucos pixels, desenhadas aqui mesmo
func _losango(moeda: bool, petala := false) -> ImageTexture:
	var im := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	for y in range(7):
		for x in range(7):
			var d := absi(x - 3) + absi(y - 3)
			if petala:
				if d <= 3 and x + y < 9 and absi(x - y) <= 3:
					im.set_pixel(x, y, Color(1, 0.72, 0.85, 0.9) if x + y < 5 else Color(0.9, 0.35, 0.58, 0.9))
			elif moeda:
				if Vector2(x - 3, y - 3).length() <= 3.2:
					im.set_pixel(x, y, Color(0.45, 0.28, 0.05) if x == 3 and absi(y - 3) <= 1 else (Color(1, 0.88, 0.45) if x + y < 6 else Color(0.8, 0.55, 0.15)))
			elif d <= 3 and x <= y + 1:
				im.set_pixel(x, y, Color(0.9, 1, 0.96, 0.85) if x + y < 6 else Color(0.35, 0.75, 0.6, 0.7))
	return ImageTexture.create_from_image(im)
