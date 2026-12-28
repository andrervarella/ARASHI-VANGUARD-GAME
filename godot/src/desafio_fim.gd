extends CanvasLayer
# (v0.33) Resultado do Desafio dos Demônios: tempo, quedas, rank e recorde.

const RANKS := {
	"S": ["LENDA DE ARASHI", Color(1.0, 0.82, 0.3)],
	"A": ["LÂMINA DE ELITE", Color(0.95, 0.35, 0.25)],
	"B": ["FERREIRO TEIMOSO", Color(0.75, 0.75, 0.85)],
	"C": ["SALVO PELO LUKE", Color(0.7, 0.55, 0.4)],
}

func _ready() -> void:
	var tempo := float(Game.data.get("tempo", 0.0))
	var quedas := int(Game.data.get("quedas", 0))
	var rank := "S" if quedas == 0 else ("A" if quedas <= 2 else ("B" if quedas <= 5 else "C"))
	var vs := get_viewport().get_visible_rect().size
	Game.conquista("desafio")
	if quedas == 0:
		Game.conquista("desafio_s")
	# recorde: menos quedas primeiro; empatou, vale o menor tempo
	var r: Dictionary = Game.perfil["recorde"]
	var novo: bool = r.is_empty() or quedas < int(r["quedas"]) or (quedas == int(r["quedas"]) and tempo < float(r["tempo"]))
	if novo:
		Game.perfil["recorde"] = {"tempo": tempo, "quedas": quedas}
		Game.salvar_perfil()
	var bg := TextureRect.new()
	bg.texture = load("res://assets/story/demonios.jpg")
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(0.35, 0.28, 0.3)
	add_child(bg)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.custom_minimum_size = Vector2(620, 0)
	add_child(vb)
	_linha(vb, "OITO DEMÔNIOS DERROTADOS", 30, Color(1, 0.86, 0.55))
	_linha(vb, rank, 96, RANKS[rank][1])
	_linha(vb, RANKS[rank][0], 22, RANKS[rank][1])
	_linha(vb, tr("Tempo %s   ·   Quedas %d") % [_hora(tempo), quedas], 24, Color(1, 0.95, 0.85))
	var rec: Dictionary = Game.perfil["recorde"]
	_linha(vb, tr("NOVO RECORDE!") if novo else tr("Seu recorde: %s com %d quedas") % [_hora(float(rec["tempo"])), int(rec["quedas"])], 17, Color(1, 0.8, 0.4))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 12)
	vb.add_child(hb)
	hb.add_child(Game.button("TENTAR DE NOVO", func(): Game.sair_desafio(); Game.iniciar_desafio(), 19))
	hb.add_child(Game.button("MENU INICIAL", func(): Game.goto("title"), 19))
	vb.reset_size()
	vb.position = (vs - vb.size) / 2.0
	Game.music("titulo", -8.0)
	Game.sfx("victory", -4.0)

func _hora(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]

func _linha(vb: VBoxContainer, txt: String, tam: int, cor: Color) -> void:
	var l := Game.label(txt, tam, cor)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(l)
