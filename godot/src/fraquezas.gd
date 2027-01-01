extends RefCounted
# (v0.43, DEC-040) A roda dos pecados: cada poder roubado quebra o orgulho de um demônio.
# Baku abre Xui e Kairen; Xui → Wu → Seiran → Mei → Shuyin; as mãos de Kairen seguram Baku (só no desafio e no New Game+,
# porque Baku é sempre o primeiro). Ninguém é obrigado a usar: todo chefe cai sem isto.
const DE := {"xui": "furia", "wu": "jade", "seiran": "vazio", "mei": "aereo", "shuyin": "reflexo", "kairen": "furia", "baku": "coleta"}
# segundo poder que também serve (quem já venceu Shuyin pode enganar as mãos de Kairen)
const TAMBEM := {"kairen": "ilusao"}
# contra Shin-Oni, vale o poder que quebra o pecado que ele está usando
const PECADO := {"ira": "coleta", "gula": "furia", "preguica": "jade", "avareza": "ilusao", "inveja": "aereo", "luxuria": "reflexo", "soberba": "vazio"}
# o que o jogador vê quando acerta a fraqueza
const FALA := {
	"xui": "O vapor do banquete pega fogo!",
	"wu": "A Bocarra engole o som do sino!",
	"seiran": "O tempo pesa: o monarca despenca!",
	"mei": "O impacto do alto trinca todos os espelhos!",
	"shuyin": "Shuyin se perde no reflexo!",
	"kairen": "O ouro derrete nas mãos dele!",
	"baku": "Mãos maiores que a ira o derrubam!",
	"shin": "O pecado se volta contra ele!",
}
# pista (aparece só para quem já caiu uma vez e já tem o poder certo)
const PISTA := {
	"xui": "Luke fareja: o vapor de Xui cheira a óleo de cozinha... uma brasa bastaria.",
	"wu": "Luke tapa os ouvidos: e se algo engolisse o som do sino?",
	"seiran": "Luke olha para cima: nem um rei voa se o tempo ficar pesado.",
	"mei": "Luke late para o alto: espelho nenhum aguenta um impacto vindo de cima.",
	"shuyin": "Luke rosna para o próprio reflexo: Shuyin também não resiste a um.",
	"kairen": "Luke fareja o ouro de Kairen: metal nenhum aguenta a fúria da forja.",
	"baku": "Luke puxa a barra do manto: contra um gigante, mãos maiores.",
}
# golpe final de cada demônio: nome, ideograma do pecado e cor
const FINAL := {
	"baku": ["CORTE DA IRA", "怒", Color(1.0, 0.35, 0.08)],
	"xui": ["CORTE DA GULA", "食", Color(0.45, 0.95, 0.4)],
	"wu": ["CORTE DA PREGUIÇA", "怠", Color(0.7, 0.55, 1.0)],
	"kairen": ["CORTE DA AVAREZA", "貪", Color(1.0, 0.8, 0.3)],
	"mei": ["CORTE DA INVEJA", "妬", Color(0.35, 1.0, 0.65)],
	"shuyin": ["CORTE DA LUXÚRIA", "欲", Color(1.0, 0.45, 0.7)],
	"seiran": ["CORTE DA SOBERBA", "傲", Color(0.72, 0.5, 1.0)],
	"shin": ["CORTE DOS SETE PECADOS", "罪", Color(1.0, 0.15, 0.12)],
}

static func conhecida(quem: String) -> bool:
	return (Game.data.get("fraquezas", []) as Array).has(quem)

static func aprende(quem: String) -> void:
	if quem == "shin" or conhecida(quem):
		return
	var l: Array = Game.data.get("fraquezas", [])
	l.append(quem)
	Game.data["fraquezas"] = l
	Game.save()
