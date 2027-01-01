extends Node2D
# Projétil inimigo: brasa (arco), vapor (lento), onda no chão, comida caindo.

const BRILHA := ["ember", "mao", "sino", "feixe", "petala", "lamina_lua"]
static var _clone: Texture2D   # guardada: textura carregada só dentro do desenho se perde
var level: Node
var vel := Vector2.ZERO
var grav := 0.0
var radius := 18.0
var dmg := 1
var kind := "ember"
var col := Color(1, 0.45, 0.1)
var life := 4.0
var ground_wave := false
var _t := 0.0
var absorbable := true
var slow_t := 0.0
var puxa := 0.0          # mão de Kairen: ao tocar, puxa Ren em vez de empurrar
var on_ground := ""      # "nevoa": ao tocar o chão, abre um campo de névoa lenta
var encanta := 0.0       # Shuyin: ao tocar, troca esquerda e direita de Ren por N segundos
var spin := 0.0
var aviso := false       # (v0.32) 1º ataque de arqueiro/tocha: erra de propósito e nunca fere; a flecha crava
var _cravada := -1.0

func _ready() -> void:
	add_to_group("enemy_shot")
	if kind in ["mao", "sino", "feixe", "petala", "lamina_lua", "flecha"]:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
	z_index = 15
	if kind in BRILHA and level and level.has_method("luz"):
		level.luz(self, col if kind != "mao" else Color(1, 0.8, 0.35), 190.0, 0.6, life, Vector2.ZERO)

func _physics_process(dt: float) -> void:
	if level and level.frozen:
		return
	if slow_t > 0.0:
		slow_t -= dt
		dt *= 0.3
	if _cravada >= 0.0:
		_cravada += dt
		modulate.a = clampf((1.6 - _cravada) / 0.4, 0.0, 1.0)
		queue_redraw()
		if _cravada > 1.6:
			queue_free()
		return
	_t += dt
	life -= dt
	vel.y += grav * dt
	var antes := position
	position += vel * dt
	if aviso and kind == "flecha":
		# chão, plataforma ou parede: a flecha crava onde bater
		var q := PhysicsRayQueryParameters2D.create(antes, position + vel * dt * 0.5, 1 | 4)
		var bate := get_world_2d().direct_space_state.intersect_ray(q)
		if bate:
			position = bate.position - vel.normalized() * 24.0
			_crava()
			return
	if life <= 0.0:
		queue_free()
		return
	if not ground_wave and level and position.y > level.ground_at(position.x) - radius * 0.5:
		if on_ground == "nevoa" and level.has_method("add_fog"):
			level.add_fog(position.x - 170.0, position.x + 170.0, 4.0)
		load("res://src/fxsprite.gd").play(level, "acerto", position, {"scale_px": 1.6})
		queue_free()
		return
	var p = level.player if level else null
	if p and p.state != "dead" and aviso:
		if absorbable and p.absorbs(position):
			load("res://src/fx.gd").spawn(level, "ring", position, {"r": 40.0, "col": Color(0.3, 1, 0.6), "life": 0.25})
			queue_free()
			return
	elif p and p.state != "dead":
		if absorbable and p.absorbs(position):
			load("res://src/fx.gd").spawn(level, "ring", position, {"r": 40.0, "col": Color(0.3, 1, 0.6), "life": 0.25})
			queue_free()
			return
		var r := Rect2(position - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
		if ground_wave:
			r = Rect2(position + Vector2(-radius, -60), Vector2(radius * 2.0, 60))
		if r.intersects(p.hurt_rect()):
			if puxa > 0.0:
				# a mão agarra e puxa Ren para perto do dono (defesa ou rolamento escapam)
				var hp0: int = p.hp
				p.take_damage(dmg, position.x - signf(vel.x) * 10.0, null, false)
				if p.hp < hp0 and p.state == "hurt":
					p.velocity = Vector2(-signf(vel.x) * puxa, -260.0)
					Game.sfx("chains", -6.0)
				queue_free()
				return
			var hp1: int = p.hp
			p.take_damage(dmg, position.x - signf(vel.x) * 10.0, null, ground_wave)
			if encanta > 0.0 and p.hp < hp1 and p.has_method("apply_charm"):
				p.apply_charm(encanta)
			queue_free()
			return
	queue_redraw()

func _crava() -> void:
	_cravada = 0.0
	remove_from_group("enemy_shot")
	Game.sfx("hit3", -8.0)
	load("res://src/fx.gd").spawn(level, "dust", position + vel.normalized() * 24.0, {"r": 34.0, "life": 0.4})

func _draw() -> void:
	var FS = load("res://src/fxsprite.gd")
	match kind:
		"ember":
			draw_set_transform(Vector2.ZERO, vel.angle(), Vector2.ONE)
			FS.draw_sheet(self, "brasa_oni", _frame("brasa_oni"), Vector2.ZERO, 1.6, false)
		"vapor":
			draw_set_transform(Vector2.ZERO, vel.angle(), Vector2.ONE)
			FS.draw_sheet(self, "vapor", _frame("vapor"), Vector2.ZERO, 2.2, false)
		"wave":
			FS.draw_sheet(self, "onda_brasa", _frame("onda_brasa"), Vector2.ZERO, 2.4, vel.x < 0.0, col)
		"mao":
			# mão espectral de jade: rastro de luz + palma brilhando + a mão (v0.18, textura lisa)
			var FX = load("res://src/fx.gd")
			var d := vel.normalized()
			draw_set_transform(Vector2.ZERO, d.angle() + PI, Vector2.ONE)
			draw_texture_rect(FX.tex("estocada"), Rect2(0, -18, 140, 36), false, Color(col.r, col.g, col.b, 0.85))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(FX.tex("brilho"), Rect2(-radius * 2.2, -radius * 2.2, radius * 4.4, radius * 4.4), false, Color(col.r, col.g, col.b, 0.8))
			var ht: Texture2D = FX.tex("mao")   # guardada: carregada só aqui dentro, virava um quadrado branco
			if ht:
				draw_set_transform(Vector2.ZERO, d.angle(), Vector2(1, 1))
				draw_texture_rect(ht, Rect2(-radius * 1.6, -radius * 1.6, radius * 3.2, radius * 3.2), false, Color(0.75, 1, 0.85, 1))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"reliquia":
			# relíquia roubada girando, com brilho dourado
			var FX2 = load("res://src/fx.gd")
			draw_texture_rect(FX2.tex("brilho"), Rect2(-radius * 2.4, -radius * 2.4, radius * 4.8, radius * 4.8), false, Color(col.r, col.g, col.b, 0.45))
			var sx := absf(cos(_t * 9.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(maxf(0.25, sx), 1.0))
			draw_circle(Vector2.ZERO, radius + 2.0, Color(0.15, 0.08, 0.02))
			draw_circle(Vector2.ZERO, radius, col)
			draw_circle(Vector2(-radius * 0.3, -radius * 0.3), radius * 0.45, col.lightened(0.4))
			draw_rect(Rect2(-4, -4, 8, 8), Color(0.15, 0.08, 0.02))
		"sino":
			# onda sonora do sino de Wu: anel liso que pulsa
			var FX3 = load("res://src/fx.gd")
			var k := fmod(_t * 2.5, 1.0)
			draw_texture_rect(FX3.tex("anel"), Rect2(-radius * (0.8 + k), -radius * (0.8 + k), radius * (1.6 + 2.0 * k), radius * (1.6 + 2.0 * k)), false, Color(col.r, col.g, col.b, 0.9 - 0.6 * k))
			draw_texture_rect(FX3.tex("brilho"), Rect2(-radius, -radius, radius * 2.0, radius * 2.0), false, Color(col.r, col.g, col.b, 0.6))
		"feixe":
			# feixe do espelho de Mei Shian
			var FX4 = load("res://src/fx.gd")
			draw_set_transform(Vector2.ZERO, 0.0 if vel.x > 0 else PI, Vector2.ONE)
			draw_texture_rect(FX4.tex("estocada"), Rect2(-160, -22, 200, 44), false, Color(col.r, col.g, col.b, 0.9))
			draw_texture_rect(FX4.tex("estocada"), Rect2(-120, -8, 160, 16), false, Color(1, 1, 1, 0.9))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"clone":
			# reflexo de Mei correndo, translúcido, com rastro
			if _clone == null and ResourceLoader.exists("res://assets/sprites/mei/idle_00.png"):
				_clone = load("res://assets/sprites/mei/idle_00.png")
			var ct: Texture2D = _clone
			if ct:
				var hh := 210.0
				var ww := hh * ct.get_width() / float(ct.get_height())
				for k in range(3):
					var off := -signf(vel.x) * k * 40.0
					draw_set_transform(Vector2(off, 0), 0.0, Vector2(signf(vel.x), 1))
					draw_texture_rect(ct, Rect2(-ww * 0.5, -hh, ww, hh), false, Color(0.75, 0.5, 1.0, 0.6 - k * 0.18))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"petala":
			# onda de pétalas do leque de Shuyin: meia-lua rosada com pétalas soltas
			var FX5 = load("res://src/fx.gd")
			draw_set_transform(Vector2.ZERO, 0.0 if vel.x > 0 else PI, Vector2.ONE)
			draw_texture_rect(FX5.tex("arco"), Rect2(-radius * 1.6, -radius * 2.0, radius * 2.6, radius * 4.0), false, Color(col.r, col.g, col.b, 0.85))
			draw_texture_rect(FX5.tex("brilho"), Rect2(-radius * 1.2, -radius * 1.2, radius * 2.4, radius * 2.4), false, Color(col.r, col.g, col.b, 0.5))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for k in range(5):
				var a := _t * 6.0 + k * 1.3
				var c := Vector2(-signf(vel.x) * (k * 14.0 + 10.0), sin(a) * radius * 1.2)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)]), Color(1, 0.7, 0.8, 0.85))
		"flecha":
			# flecha da corte: haste escura, ponta violeta brilhante e rastro
			var FX7 = load("res://src/fx.gd")
			var d := vel.normalized()
			if _cravada >= 0.0:
				# presa no chão: treme um pouco e fica só a haste com as penas
				d = d.rotated(sin(_cravada * 70.0) * 0.10 * maxf(0.0, 1.0 - _cravada * 3.0))
				draw_texture_rect(FX7.tex("brilho"), Rect2(-d * 10.0 - Vector2(13, 13), Vector2(26, 26)), false, Color(col.r, col.g, col.b, 0.5))
				draw_line(-d * 46.0, d * 24.0, Color(0.85, 0.75, 1.0, 0.95), 3.0)
				var n3 := Vector2(-d.y, d.x)
				for k in range(3):
					var b: Vector2 = -d * (46.0 - k * 7.0)
					draw_line(b, b - d * 8.0 + n3 * 7.0, Color(col.r, col.g, col.b, 0.9), 2.0)
					draw_line(b, b - d * 8.0 - n3 * 7.0, Color(col.r, col.g, col.b, 0.9), 2.0)
				return
			draw_texture_rect(FX7.tex("brilho"), Rect2(d * 22.0 - Vector2(16, 16), Vector2(32, 32)), false, Color(col.r, col.g, col.b, 0.7))
			draw_line(-d * 46.0, d * 18.0, Color(0.85, 0.75, 1.0, 0.9), 3.0)
			draw_line(-d * 90.0, -d * 30.0, Color(col.r, col.g, col.b, 0.35), 5.0)
			var n2 := Vector2(-d.y, d.x)
			draw_colored_polygon(PackedVector2Array([d * 30.0, d * 14.0 + n2 * 7.0, d * 14.0 - n2 * 7.0]), Color(1, 0.9, 1.0))
		"lamina_lua":
			# lâmina da lua roxa: meia-lua violeta girando
			var FX6 = load("res://src/fx.gd")
			draw_texture_rect(FX6.tex("brilho"), Rect2(-radius * 2.0, -radius * 2.0, radius * 4.0, radius * 4.0), false, Color(col.r, col.g, col.b, 0.55))
			draw_set_transform(Vector2.ZERO, _t * 14.0 if spin == 0.0 else vel.angle(), Vector2.ONE)
			draw_texture_rect(FX6.tex("arco"), Rect2(-radius * 1.5, -radius * 1.5, radius * 3.0, radius * 3.0), false, Color(col.r, col.g, col.b, 0.95))
			draw_texture_rect(FX6.tex("arco"), Rect2(-radius, -radius, radius * 2.0, radius * 2.0), false, Color(1, 1, 1, 0.7))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"food":
			draw_circle(Vector2.ZERO, radius, col)
			draw_circle(Vector2(-radius * 0.3, -radius * 0.3), radius * 0.35, Color(1, 1, 1, 0.5))
			draw_line(Vector2(0, -radius), Vector2(4, -radius - 8), Color(0.3, 0.5, 0.2), 3.0)

func _frame(name: String) -> Rect2:
	var m: Array = load("res://src/fxsprite.gd").SHEETS[name]
	var n := int(_t * float(m[4])) % int(m[3])
	return Rect2((n % int(m[2])) * m[0], (n / int(m[2])) * m[1], m[0], m[1])
