extends RefCounted
# (v0.42) SENSAÇÃO DE IMPACTO (DEC-039): esmagamento, partículas e cor de acerto. Tudo barato: nada lê a tela.

const COR_BRASA := Color(1.0, 0.66, 0.28)      # Ren atingido: brasa da forja, nunca vermelho (não pode parecer sangue)
const COR_LACA := Color(1.0, 0.93, 0.7)        # soldados e gente: a centelha dourada que o jogo já usava
const COR_ENCANTO := Color(0.86, 0.72, 1.0)    # espíritos e a corte da Lua Roxa

static func cor_de(f: Node) -> Color:
	return COR_ENCANTO if String(f.get("kind")) in ["espirito", "reflexo", "guardalua", "miragem", "veu"] else COR_LACA

# 6 a 10 centelhas com gravidade no ponto do golpe
static func faiscas(level: Node, at: Vector2, dir: int, cor: Color, n := 8) -> void:
	var sp := CPUParticles2D.new()
	sp.one_shot = true
	sp.emitting = true
	sp.amount = clampi(n, 6, 10)
	sp.lifetime = 0.34
	sp.explosiveness = 1.0
	sp.direction = Vector2(dir, -0.5)
	sp.spread = 38.0
	sp.initial_velocity_min = 260.0
	sp.initial_velocity_max = 560.0
	sp.gravity = Vector2(0, 1300)
	sp.scale_amount_min = 3.0
	sp.scale_amount_max = 6.0
	sp.color = cor
	sp.position = at
	sp.z_index = 22
	level.add_child(sp)
	level.get_tree().create_timer(0.7).timeout.connect(sp.queue_free)

# Esmagamento: 2 quadros achatado e ~70 ms voltando, em tempo real (a pausa do impacto não o estica).
# Devolve o fator a aplicar sobre a escala normal do sprite; os pés são o ponto de apoio.
const SEGURA := 34.0
const VOLTA := 70.0
static func fator(inicio_ms: int, forca: float) -> Vector2:
	var p := float(Time.get_ticks_msec() - inicio_ms)
	if inicio_ms <= 0 or p >= SEGURA + VOLTA:
		return Vector2.ONE
	var k := 1.0 if p < SEGURA else 1.0 - (p - SEGURA) / VOLTA
	return Vector2(1.0 + forca * k, 1.0 - forca * k)
