extends Node2D
# Projétil inimigo: brasa (arco), vapor (lento), onda no chão, comida caindo.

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

func _ready() -> void:
	add_to_group("enemy_shot")
	z_index = 15

func _physics_process(dt: float) -> void:
	if level and level.frozen:
		return
	if slow_t > 0.0:
		slow_t -= dt
		dt *= 0.3
	_t += dt
	life -= dt
	vel.y += grav * dt
	position += vel * dt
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
	if p and p.state != "dead":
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
			p.take_damage(dmg, position.x - signf(vel.x) * 10.0, null, ground_wave)
			queue_free()
			return
	queue_redraw()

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
			# mão espectral de jade, os dedos à frente
			var d := vel.normalized()
			var nrm := Vector2(-d.y, d.x)
			draw_line(-d * 60.0, Vector2.ZERO, Color(col.r, col.g, col.b, 0.35), 12.0)
			draw_line(-d * 60.0, Vector2.ZERO, Color(col.r, col.g, col.b, 0.85), 4.0)
			draw_circle(Vector2.ZERO, radius * 0.7, Color(col.r, col.g, col.b, 0.35))
			draw_circle(Vector2.ZERO, radius * 0.45, col.lightened(0.35))
			for f in range(4):
				var a := d.angle() + (f - 1.5) * 0.4 + sin(_t * 18.0) * 0.08
				draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * radius * 1.3, col, 3.0)
			draw_line(Vector2.ZERO, nrm * radius, col, 3.0)
		"reliquia":
			# relíquia roubada girando: moeda de ouro com furo quadrado, ou jade
			var sx := absf(cos(_t * 9.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(maxf(0.25, sx), 1.0))
			draw_circle(Vector2.ZERO, radius + 2.0, Color(0.15, 0.08, 0.02))
			draw_circle(Vector2.ZERO, radius, col)
			draw_rect(Rect2(-4, -4, 8, 8), Color(0.15, 0.08, 0.02))
			draw_arc(Vector2.ZERO, radius - 3.0, 0, TAU, 18, col.lightened(0.4), 2.0)
		"sino":
			# onda sonora violeta do sino de Wu
			var k := fmod(_t * 3.0, 1.0)
			draw_arc(Vector2.ZERO, radius * (0.5 + k * 0.6), -0.9 + (PI if vel.x < 0 else 0.0), 0.9 + (PI if vel.x < 0 else 0.0), 16, Color(col.r, col.g, col.b, 0.9 - k * 0.6), 5.0)
			draw_arc(Vector2.ZERO, radius * 0.6, 0, TAU, 20, Color(col.r, col.g, col.b, 0.5), 3.0)
			draw_circle(Vector2.ZERO, radius * 0.35, Color(col.r, col.g, col.b, 0.3))
		"food":
			draw_circle(Vector2.ZERO, radius, col)
			draw_circle(Vector2(-radius * 0.3, -radius * 0.3), radius * 0.35, Color(1, 1, 1, 0.5))
			draw_line(Vector2(0, -radius), Vector2(4, -radius - 8), Color(0.3, 0.5, 0.2), 3.0)

func _frame(name: String) -> Rect2:
	var m: Array = load("res://src/fxsprite.gd").SHEETS[name]
	var n := int(_t * float(m[4])) % int(m[3])
	return Rect2((n % int(m[2])) * m[0], (n / int(m[2])) * m[1], m[0], m[1])
