extends Node2D
# Corrente do Ferreiro (v0.28, DEC-034): poder do próprio Ren, forjado com as correntes dos selos.
# Vai até o alvo (mira automática), engancha e volta. Inimigo comum vem junto e fica tonto;
# chefe só "abre" na brecha dele (chain_pull de cada chefe). Errar custa tempo parado.
# A corrente é um objeto desenhado por código (elos + gancho + fita do selo); o Ren usa sprite.

var ren: Node
var level: Node
var alvo: Node = null
var dir := 1
var fase := "ida"        # ida | volta
var tip := Vector2.ZERO
var _t := 0.0
var _puxado: Node = null
var _acertou := false
var _espera := 0.13      # o Ren gira a corrente (quadros 0 e 1 da folha) antes de soltar
const ALCANCE := 620.0
const VEL_IDA := 2600.0
const VEL_VOLTA := 1900.0

func _ready() -> void:
	z_index = 5
	tip = _mao()

# ponta da corrente na mão do Ren, medida na folha "corrente" (quadro 2: braço esticado; quadro 3: puxando)
func _mao() -> Vector2:
	if not is_instance_valid(ren):
		return tip
	# (v0.33) o ponto segue o quadro que está na tela, não a fase: antes a corrente descia da mão no meio do lançamento
	if ren.spr.animation == "corrente" and ren.spr.frame >= 5:
		return ren.global_position + Vector2(ren.facing * 72.0, -110.0)
	return ren.global_position + Vector2(ren.facing * 96.0, -119.0)

func _centro(f: Node) -> Vector2:
	return f.global_position + Vector2(0, -float(f.h) * 0.55)

func _process(dt: float) -> void:
	_t += dt
	if not is_instance_valid(ren) or not is_instance_valid(level):
		queue_free()
		return
	if ren.state in ["hurt", "dead", "fall"]:
		# Ren apanhou no meio do lançamento: a corrente escapa da mão (nada de corrente solta no ar)
		if _puxado and is_instance_valid(_puxado):
			_puxado = null
		queue_free()
		return
	if _espera > 0.0:
		_espera -= dt
		tip = _mao()
		visible = _espera <= 0.0
		return
	var mao := _mao()
	if fase == "ida":
		var destino: Vector2
		if alvo and is_instance_valid(alvo) and not alvo.get("dead"):
			destino = _centro(alvo)
		else:
			alvo = null
			destino = mao + Vector2(dir * ALCANCE, 0)
		tip = tip.move_toward(destino, VEL_IDA * dt)
		_quebra_tiros()
		if alvo and tip.distance_to(destino) < 24.0:
			_engancha()
		elif alvo == null and tip.distance_to(destino) < 8.0:
			# errou: a corrente cai e Ren perde um instante recolhendo
			fase = "volta"
			ren.chain_t = maxf(ren.chain_t, 0.0) + 0.25
			Game.sfx("chains", -10.0)
		elif tip.distance_to(mao) > ALCANCE + 60.0:
			fase = "volta"
	else:
		tip = tip.move_toward(mao, VEL_VOLTA * dt)
		if _puxado and is_instance_valid(_puxado) and not _puxado.get("dead"):
			# o inimigo vem preso ao gancho até a frente de Ren
			var px: float = clampf(tip.x, mao.x - 2000.0, mao.x + 2000.0)
			var alvo_x: float = ren.global_position.x + ren.facing * 105.0
			if absf(px - ren.global_position.x) < 105.0:
				px = alvo_x
			if not _puxado.test_move(_puxado.global_transform, Vector2(px - _puxado.global_position.x, -4.0)):
				_puxado.global_position.x = px
		if tip.distance_to(mao) < 20.0:
			queue_free()
	queue_redraw()

func _quebra_tiros() -> void:
	for s in get_tree().get_nodes_in_group("enemy_shot"):
		if is_instance_valid(s) and s.global_position.distance_to(tip) < 46.0:
			load("res://src/fx.gd").spawn(level, "spark", s.global_position, {"col": Color(1, 0.6, 0.3), "r": 70.0, "life": 0.25})
			Game.sfx("clash", -8.0)
			s.queue_free()

func _engancha() -> void:
	_acertou = true
	fase = "volta"
	var d := 1 if alvo.global_position.x > ren.global_position.x else -1
	var brecha: bool = alvo.chain_pull(ren, d) if alvo.has_method("chain_pull") else false
	if not alvo.get("is_boss"):
		_puxado = alvo
	# os 5 do acerto: clarão, faíscas na direção, som no quadro, tremida e congelamento curto
	Game.sfx("hit_big", -4.0 if brecha else -8.0)
	Game.sfx("chains", -4.0)
	level.hitstop(0.09 if brecha else 0.05)
	level.shake(10.0 if brecha else 5.0)
	var FX = load("res://src/fx.gd")
	FX.spawn(level, "spark", tip, {"col": Color(1, 0.55, 0.2), "r": 120.0 if brecha else 80.0, "life": 0.3, "dir": -d})
	if brecha:
		FX.spawn(level, "ring", tip, {"col": Color(1, 0.4, 0.15), "r": 170.0, "life": 0.4})
		FX.spawn(level, "text", tip + Vector2(0, -70), {"txt": tr("PUXADO!"), "col": Color(1, 0.75, 0.35), "life": 0.8})
		ren.gain_ki(10.0)

func _draw() -> void:
	var mao := to_local(_mao())
	var p := to_local(tip)
	var v := p - mao
	var L := v.length()
	if L < 2.0:
		return
	var u := v / L
	var n := Vector2(-u.y, u.x)
	# barriga da corrente: esticada na ida, folgada na volta
	var sag := 0.0 if fase == "ida" else minf(28.0, L * 0.06)
	var elos := int(L / 12.0)
	var ferro := Color(0.5, 0.48, 0.46)
	var brilho := Color(0.85, 0.82, 0.76)
	var preto := Color(0.06, 0.04, 0.04)
	for i in range(elos + 1):
		var k := float(i) / maxf(1.0, float(elos))
		var c := mao + v * k + Vector2(0, sag * 4.0 * k * (1.0 - k))
		if i % 2 == 0:
			# elo de frente: anel oval alongado na direção da corrente
			var pts := PackedVector2Array()
			for j in range(13):
				var a := TAU * j / 12.0
				pts.append(c + u * cos(a) * 8.0 + n * sin(a) * 5.0)
			draw_polyline(pts, preto, 5.0)
			draw_polyline(pts, ferro, 3.0)
			draw_line(c - u * 6.0 - n * 4.0, c - u * 1.0 - n * 5.0, brilho, 1.5)
		else:
			# elo de lado: barra grossa
			draw_line(c - u * 8.0, c + u * 8.0, preto, 7.0)
			draw_line(c - u * 7.0, c + u * 7.0, ferro, 4.0)
			draw_line(c - u * 5.0 - n * 1.0, c + u * 3.0 - n * 1.0, brilho, 1.5)
	# gancho de ferreiro com a ponta em brasa
	var ang := u.angle()
	draw_arc(p, 18.0, ang - 2.4, ang + 1.2, 14, Color(0.06, 0.04, 0.04), 10.0)
	draw_arc(p, 18.0, ang - 2.4, ang + 1.2, 14, Color(0.62, 0.6, 0.58), 6.0)
	draw_arc(p, 18.0, ang - 1.2, ang + 0.6, 8, Color(1.0, 0.55, 0.2), 2.5)
	var ponta := p + Vector2(cos(ang + 1.2), sin(ang + 1.2)) * 18.0
	draw_colored_polygon(PackedVector2Array([ponta + n * 3.0, ponta - u * 14.0 + n * 2.0, ponta - n * 7.0]), Color(1.0, 0.6, 0.25))
	draw_circle(p, 22.0, Color(1.0, 0.4, 0.15, 0.10))
	# fita vermelha do selo amarrada perto do gancho, balançando
	var fb := p - u * 26.0
	var on := sin(_t * 22.0) * 5.0
	draw_line(fb, fb - u * 16.0 + n * (10.0 + on), Color(0.85, 0.08, 0.08), 4.0)
	draw_line(fb, fb - u * 20.0 - n * (6.0 - on), Color(0.7, 0.05, 0.05), 3.0)
	draw_rect(Rect2(fb - Vector2(4, 5), Vector2(8, 10)), Color(0.95, 0.85, 0.6))
