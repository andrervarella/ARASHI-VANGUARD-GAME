extends RefCounted
# Dados das fases. Unidades do mundo: personagens ~150 px de altura; chão em GY.
# ground: trechos de chão [x0, x1] (o resto é abismo)
# plats: plataformas atravessáveis [x, y_acima_do_chão, largura]
# blocks: blocos sólidos [x, y_topo_acima_do_chão, largura, altura, estilo]
# foes: [tipo, x] ou [tipo, x, altura]
# prompts: [x, texto] dicas do tutorial
# events: [x, id_do_dialogo]
# breakables: [x, largura, altura, tipo, id]

const GY := 900.0

const L := {
	"ferreiros": {
		"cor": [Color(1, 0.97, 0.92), Color(1, 0.93, 0.85)],
		"bg_chao": 0.896,
		"nevoa_chao": Color(0.28, 0.09, 0.05),
		"nome": "Prólogo — Cidade de Arashi",
		"bg": "ferreiros", "musica": "fase_ferreiros", "amb": "amb_rain", "particulas": "brasas",
		"chao": Color(0.16, 0.11, 0.10), "borda": Color(0.42, 0.26, 0.18),
		"largura": 6600.0, "inicio": 260.0, "luke_inicio": false,
		"ground": [[0, 3420], [3640, 6600]],
		"plats": [[3240, 190, 300], [3560, 320, 240], [4900, 200, 260]],
		"blocks": [[1560, 300, 360, 188, "viga"]],
		# a cidade de Arashi: fachadas, barracas e lanternas atrás do caminho (só cenário)
		"decor": [["casa", 760, 560], ["barris", 1260, 150], ["barraca", 2200, 235], ["cerca", 2900, 100], ["carroca", 3260, 135], ["casa", 4000, 560], ["forja", 4560, 265], ["barris", 4950, 150], ["barraca", 5250, 235], ["barraca", 5620, 235], ["cerca", 5880, 100]],
		"foes": [["oni", 3150], ["guarda", 3950], ["oni", 4980, 200], ["guarda", 4600]],
		"prompts": [
			[140, "Deslize o direcional  ◀ ▶  para andar"],
			[700, "PULAR salta. Segure para ir mais alto."],
			[1300, "Um telhado em chamas!  ▼  Agache e passe por baixo."],
			[1950, "ESPADA (botão da katana) corta. Toque várias vezes: são 5 golpes em sequência."],
			[2400, "CHUTE (botão do pé): golpeia com os pés. Misture ESPADA e CHUTE para técnicas."],
			[3050, "Pule nas plataformas. ▼ + PULAR desce delas. A katana também corta no ar e agachado."],
			[4150, "Toque DEFESA duas vezes para rolar e escapar de um golpe."],
			[5000, "Segure DEFESA para bloquear, e ande enquanto defende. No instante exato do golpe, o inimigo vacila."],
		],
		"events": [[40, "intro_ferreiros"], [2150, "cao"], [5800, "portao"]],
		"portao_x": 6250.0,
		"breakables": [[900, 120, 110, "caixa", "caixa_1"], [3080, 120, 110, "caixa", "caixa_2"], [5250, 140, 150, "caixa", "caixa_3"]],
		"pickups": [[2800, 60, "cura"], [3680, 380, "ki"], [5500, 60, "cura"]],
	},
	"torii": {
		"cor": [Color(1, 0.95, 0.95), Color(1, 0.92, 0.87)],
		"bg_chao": 0.857,
		"nevoa_chao": Color(0.22, 0.05, 0.12),
		"nome": "Fase 1 — Vale das Torii",
		"bg": "torii", "musica": "fase_torii", "amb": "amb_water", "particulas": "petalas",
		"chao": Color(0.12, 0.10, 0.13), "borda": Color(0.36, 0.30, 0.34),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 1800], [2050, 3600], [3880, 5200], [5420, 8200]],
		"plats": [[1840, 160, 170], [2400, 230, 260], [2800, 380, 260], [3620, 200, 220], [4300, 220, 300], [5240, 180, 160], [5900, 230, 280], [6200, 300, 380]],
		"blocks": [[1300, 120, 160, 120, "pedra"], [3200, 140, 180, 140, "pedra"], [6200, 110, 140, 110, "pedra"]],
		"brinca": [["vento", 3990], ["vento", 4300], ["vento", 4610]],
		"foes": [["guarda", 900], ["oni", 1500], ["oni", 2850, 380], ["guarda", 3000], ["oni", 3400], ["guarda", 4200], ["guarda", 4600], ["oni", 4400, 220], ["oni", 5700], ["guarda", 6000], ["oni", 6400]],
		"prompts": [[150, "Fase 1 — Vale das Torii"], [3890, "Portões do vento: atravesse os três com o ARRANQUE. Um recarrega o próximo."]],
		"events": [[40, "intro_torii"]],
		"breakables": [[6250, 100, 520, "nevoa", "nevoa", 300], [2300, 110, 100, "caixa", "caixa_1"], [4700, 110, 100, "caixa", "caixa_2"], [1640, 90, 120, "jaula", "jaula_1"], [2620, 90, 120, "jaula", "jaula_2"], [6680, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[2850, 470, "cura"], [4350, 300, "ki"], [6500, 60, "cura"], [6470, 300, "vida"]],
		"altares": [5480.0],
		# ritmo: começo leve, emboscada no meio (pico), respiro com o altar, trecho final, chefe
		"emboscadas": [{"x": 4300.0, "x0": 3920.0, "x1": 5180.0, "ondas": [[["guarda", 4950], ["oni", 4000]], [["oni", 4980, 0, "salto"], ["guarda", 3990]]]}],
		"decor": [["santuario_quebrado", 1150, 190], ["espadas_quebradas", 3300, 120], ["santuario_quebrado", 5650, 190], ["espadas_quebradas", 6800, 120]],
		# arranjos sorteados; "salto" = oni que ensina a pergunta de Baku
		"arranjos": [
			[["guarda", 900], ["oni", 1500, 0, "salto"], ["oni", 2850, 380], ["guarda", 3000], ["oni", 3400, 0, "salto"], ["guarda", 4200], ["guarda", 4600], ["oni", 4400, 220], ["oni", 5750, 0, "salto"], ["guarda", 6000], ["oni", 6400]],
			[["oni", 900], ["guarda", 1500], ["oni", 2850, 380], ["oni", 3100, 0, "salto"], ["guarda", 3450], ["oni", 4200, 0, "salto"], ["guarda", 4650], ["oni", 4400, 220], ["guarda", 5750], ["oni", 6000, 0, "salto"], ["guarda", 6450]],
		],
		"chefe": "baku", "arena": [7000.0, 8150.0],
	},
	"palacio": {
		"cor": [Color(1, 0.96, 0.88), Color(1, 0.93, 0.82)],
		"bg_chao": 0.812,
		"nevoa_chao": Color(0.22, 0.13, 0.06),
		"nome": "Fase 2 — Palácio de Xui",
		"bg": "xui", "musica": "fase_palacio", "amb": "", "particulas": "incenso",
		"chao": Color(0.10, 0.12, 0.10), "borda": Color(0.62, 0.50, 0.22),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2300], [2560, 4700], [4950, 8200]],
		"plats": [[2330, 200, 200], [1500, 230, 280], [3300, 210, 240], [3700, 400, 240], [4720, 200, 200], [5600, 230, 300], [5920, 300, 380]],
		# mesas de banquete na altura real (~0,85 m)
		"blocks": [[900, 78, 220, 78, "mesa"], [4200, 78, 240, 78, "mesa"], [6100, 78, 220, 78, "mesa"]],
		"brinca": [["mesa", 640], ["mesa", 2700], ["mesa", 5150]],
		"foes": [["servo", 800], ["espirito", 1400, 360], ["servo", 1900], ["servo", 2900], ["espirito", 3500, 400], ["servo", 3900], ["espirito", 4500, 300], ["servo", 5300], ["servo", 5800], ["espirito", 6300, 320], ["servo", 6500]],
		"prompts": [[150, "Fase 2 — Palácio de Xui"], [420, "O banquete de Xui: dê um CHUTE na mesa e ela varre os servos."], [3950, "Uma parede rachada... só um golpe de fúria a derruba."]],
		"events": [[40, "intro_palacio"]],
		"breakables": [[4000, 200, 300, "rachada", "segredo"], [5970, 100, 520, "selo", "selo_carmesim", 300], [2150, 90, 120, "jaula", "jaula_1"], [3550, 90, 120, "jaula", "jaula_2"], [6650, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[3750, 480, "cura"], [5650, 340, "ki"], [6700, 60, "cura"], [6220, 300, "vida"]],
		"altares": [5050.0],
		"emboscadas": [{"x": 2900.0, "x0": 2600.0, "x1": 3480.0, "ondas": [[["servo", 3380], ["servo", 2680, 0, "arremesso"]], [["espirito", 3000, 300], ["servo", 3400]]]}],
		# a Gula contada pelo cenário: servos famintos acorrentados ao lado do banquete
		"decor": [["servo_acorrentado", 700, 110], ["servo_acorrentado", 1250, 110], ["servo_acorrentado", 4380, 110], ["servo_acorrentado", 6300, 110]],
		# arranjos sorteados; "arremesso" = servo arremessador de restos do banquete (a Bocarra de Jade só é ganha depois de vencer Xui)
		"arranjos": [
			[["servo", 800], ["espirito", 1400, 360], ["servo", 1900, 0, "arremesso"], ["servo", 2900], ["espirito", 3500, 400], ["servo", 3900, 0, "arremesso"], ["espirito", 4500, 300], ["servo", 5300], ["servo", 5800, 0, "arremesso"], ["espirito", 6300, 320], ["servo", 6500]],
			[["servo", 800, 0, "arremesso"], ["espirito", 1400, 360], ["servo", 1900], ["servo", 2900, 0, "arremesso"], ["servo", 3250], ["espirito", 4500, 300], ["servo", 3900], ["servo", 5300, 0, "arremesso"], ["espirito", 5800, 330], ["servo", 6300], ["servo", 6550, 0, "arremesso"]],
		],
		"chefe": "xui", "arena": [7050.0, 8150.0],
	},
	"mosteiro": {
		"cor": [Color(0.89, 0.94, 1), Color(0.92, 0.96, 1)],
		"bg_chao": 0.862,
		"nevoa_chao": Color(0.16, 0.10, 0.22),
		"nome": "Mosteiro de Wu",
		"bg": "mosteiro", "musica": "fase_mosteiro", "amb": "amb_water", "particulas": "nevoa_violeta",
		"chao": Color(0.11, 0.09, 0.14), "borda": Color(0.34, 0.28, 0.40),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2200], [2420, 4600], [4850, 8200]],
		"plats": [[2200, 170, 240], [2700, 260, 260], [3100, 400, 240], [4620, 190, 240], [5500, 240, 300], [5900, 330, 300]],
		"blocks": [[1500, 120, 160, 120, "pedra"], [3820, 130, 170, 130, "pedra"]],
		# névoa da apatia: Ren fica lento dentro dela; o sino grande a dissipa por um tempo
		"nevoas": [[1000.0, 1450.0], [2900.0, 3500.0], [5150.0, 5700.0], [6250.0, 6750.0]],
		"sinos": [880.0, 2780.0, 5050.0, 6150.0],
		# puzzle dos sinos: [x, altura, escala, ordem]
		"brinca": [["sino", 5600, 240, 1.0, 1], ["sino", 5830, 0, 0.72, 0], ["sino", 6060, 330, 1.35, 2], ["lacre", 6200, "Um lacre de silêncio. Três sinos o quebram: do menor ao maior."]],
		"foes": [["monge", 1200], ["espirito", 1900, 320], ["guarda", 2600], ["monge", 3300], ["monge", 4100], ["espirito", 4400, 300], ["monge", 5400], ["guarda", 6000], ["monge", 6500]],
		"prompts": [[150, "Mosteiro de Wu"], [5420, "Três sinos dormem aqui. Toque-os do menor ao maior."], [900, "A névoa violeta deixa Ren lento. Toque ESPADA perto do sino para dissipá-la."]],
		"events": [[40, "intro_mosteiro"], [3650, "aliado_mosteiro"]],
		"breakables": [[2380, 110, 100, "caixa", "caixa_1"], [4700, 110, 100, "caixa", "caixa_2"], [1700, 90, 120, "jaula", "jaula_1"], [3600, 90, 120, "jaula", "jaula_2"], [6820, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[3150, 490, "cura"], [4650, 290, "ki"], [6600, 60, "cura"], [5950, 420, "vida"]],
		"altares": [5000.0],
		"emboscadas": [{"x": 4150.0, "x0": 3700.0, "x1": 4560.0, "ondas": [[["monge", 4500, 0, "sino"], ["guarda", 3760]], [["espirito", 4100, 300], ["monge", 4520]]]}],
		"decor": [["estatua_monge", 600, 170], ["lanterna_pedra", 2000, 130], ["estatua_monge", 4300, 170], ["lanterna_pedra", 5300, 130], ["lanterna_pedra", 6900, 130]],
		"aliado": [3700.0, "erveira"],
		# "sino" = monge que toca o sino e cria a névoa ao redor: ensina a pergunta de Wu
		"arranjos": [
			[["monge", 1200], ["espirito", 1900, 320], ["guarda", 2600], ["monge", 3300, 0, "sino"], ["monge", 4100], ["espirito", 4400, 300], ["monge", 5400, 0, "sino"], ["guarda", 6000], ["monge", 6500]],
			[["guarda", 1200], ["monge", 1900, 0, "sino"], ["espirito", 2700, 300], ["monge", 3300], ["monge", 4100, 0, "sino"], ["guarda", 4450], ["espirito", 5400, 320], ["monge", 6000], ["monge", 6500, 0, "sino"]],
		],
		"chefe": "wu", "arena": [7050.0, 8150.0],
	},
	"porto": {
		"cor": [Color(0.88, 0.95, 1), Color(0.9, 0.98, 0.98)],
		"bg_chao": 0.862,
		"nevoa_chao": Color(0.06, 0.10, 0.12),
		"nome": "Porto de Qinglong",
		"bg": "porto", "musica": "fase_porto", "amb": "amb_water", "particulas": "chuva",
		"chao": Color(0.12, 0.09, 0.07), "borda": Color(0.36, 0.26, 0.18),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		# cais com vãos de água entre um píer e outro
		"ground": [[0, 1600], [1820, 3300], [3560, 5000], [5660, 8200]],
		"plats": [[1610, 160, 200], [2400, 230, 260], [2800, 370, 240], [3330, 190, 220], [4300, 230, 280], [5800, 250, 300]],
		"blocks": [[1150, 110, 150, 110, "caixas"], [3900, 110, 150, 110, "caixas"], [6300, 110, 150, 110, "caixas"]],
		# baús da cobiça: abrir dá prêmio... e chama os ladrões
		"baus": [1350.0, 4450.0, 6050.0],
		"brinca": [["balsa", 5110, 170, 4], ["balsa", 5330, 170, 4], ["balsa", 5550, 170, 4]],
		"foes": [["ladrao", 900], ["guarda", 1400], ["ladrao", 2600], ["ladrao", 2900, 370], ["guarda", 3700], ["ladrao", 4200], ["guarda", 4700], ["ladrao", 5330, 20], ["ladrao", 5800], ["guarda", 6100], ["ladrao", 6500]],
		"prompts": [[150, "Porto de Qinglong"], [4860, "O cais acabou. As balsas balançam com o seu peso... e derrubam quem cai na água."], [1250, "Um baú de tesouro... ESPADA perto dele para abrir. A cobiça cobra o seu preço."]],
		"events": [[40, "intro_porto"], [3650, "aliado_porto"]],
		"breakables": [[2300, 110, 100, "caixa", "caixa_1"], [5960, 110, 100, "caixa", "caixa_2"], [2050, 90, 120, "jaula", "jaula_1"], [4000, 90, 120, "jaula", "jaula_2"], [6780, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[2850, 460, "cura"], [4350, 320, "ki"], [6650, 60, "cura"], [5850, 340, "vida"]],
		"altares": [5740.0],
		"emboscadas": [{"x": 2700.0, "x0": 1900.0, "x1": 3250.0, "ondas": [[["ladrao", 3200], ["ladrao", 1960, 0, "puxao"]], [["guarda", 3180], ["ladrao", 2000]]]}],
		"decor": [["caixas_porto", 500, 150], ["ancora", 2200, 140], ["caixas_porto", 3700, 150], ["ancora", 6650, 140], ["caixas_porto", 6900, 150]],
		"aliado": [3700.0, "pescador"],
		# "puxao" = ladrão que lança a mão de jade e puxa Ren: ensina a pergunta de Kairen
		"arranjos": [
			[["ladrao", 900], ["guarda", 1400], ["ladrao", 2600, 0, "puxao"], ["ladrao", 2900, 370], ["guarda", 3700], ["ladrao", 4200, 0, "puxao"], ["guarda", 4700], ["ladrao", 5330, 20], ["ladrao", 5800], ["guarda", 6100], ["ladrao", 6500, 0, "puxao"]],
			[["guarda", 900], ["ladrao", 1400, 0, "puxao"], ["ladrao", 2600], ["guarda", 3000], ["ladrao", 3800, 0, "puxao"], ["ladrao", 4300], ["guarda", 4750], ["ladrao", 5330, 20], ["ladrao", 5800, 0, "puxao"], ["ladrao", 6150], ["guarda", 6500]],
		],
		"chefe": "kairen", "arena": [7050.0, 8150.0],
	},
	# ---- v0.18: Fase 5 — o Refúgio atacado pelas Sete Casas (gatilho de 4 demônios, docs/13) ----
	"cerco": {
		"bg_chao": 0.896,
		"nevoa_chao": Color(0.30, 0.06, 0.03),
		"nome": "Fase 5 — O Cerco do Refúgio",
		"bg": "refugio_chamas", "chao_de": "vila", "musica": "fase_cerco", "amb": "amb_rain", "particulas": "brasas",
		# luz HD-2D PONTUAL (docs/LUZ_HD2D_PONTUAL.md): o Refúgio está em chamas, o fogo é a cena
		"luz": {"ambiente": Color(0.56, 0.48, 0.5), "ambiente_fundo": Color(0.74, 0.66, 0.68),
			"chamas_fundo": [Vector3(93, 159, 64), Vector3(668, 176, 57), Vector3(650, 160, 22), Vector3(455, 186, 36), Vector3(244, 194, 59), Vector3(150, 207, 38), Vector3(179, 276, 51), Vector3(509, 286, 70), Vector3(226, 275, 37), Vector3(204, 373, 40)],
			"focos": [700, 1600, 2500, 3400, 4300, 5200, 6100, 7000]},
		"chao": Color(0.13, 0.09, 0.08), "borda": Color(0.40, 0.24, 0.16),
		"largura": 7600.0, "inicio": 220.0, "luke_inicio": true,
		"ground": [[0, 2600], [2820, 7600]],
		"plats": [[2620, 170, 220], [3400, 230, 280], [3800, 360, 240], [5200, 220, 300]],
		"blocks": [[1500, 110, 150, 110, "caixas"], [4500, 120, 160, 120, "pedra"]],
		"brinca": [["morador", 1950, "mae"], ["morador", 3950, "velho_verde"], ["morador", 5950, "menino"]],
		"foes": [["guarda", 900], ["guarda", 1700, 0, "tocha"], ["guarda", 2300], ["guarda", 3100], ["guarda", 3500, 230], ["guarda", 4100, 0, "tocha"], ["guarda", 4800], ["guarda", 5500, 0, "tocha"], ["guarda", 5900]],
		"prompts": [[150, "Fase 5 — O Cerco do Refúgio"], [1500, "Um morador encurralado! Derrote os guardas em volta e chegue perto dele."]],
		"events": [[40, "intro_cerco"], [3000, "cerco_meio"]],
		"breakables": [[1250, 90, 120, "jaula", "jaula_1"], [3650, 90, 120, "jaula", "jaula_2"], [5700, 90, 120, "jaula", "jaula_3"], [2100, 110, 100, "caixa", "caixa_1"]],
		"pickups": [[3850, 450, "cura"], [5250, 320, "ki"], [6000, 60, "cura"]],
		"altares": [4300.0],
		"emboscadas": [{"x": 5000.0, "x0": 4700.0, "x1": 5560.0, "ondas": [[["guarda", 5500], ["guarda", 4760, 0, "tocha"]], [["guarda", 5520], ["guarda", 4780]]]}],
		"decor": [["barricada", 2500, 140], ["barris", 3300, 150], ["barricada", 6200, 140]],
		"arranjos": [
			[["guarda", 900], ["guarda", 1700, 0, "tocha"], ["guarda", 2300], ["guarda", 3100], ["guarda", 3500, 230], ["guarda", 4100, 0, "tocha"], ["guarda", 4800], ["guarda", 5500, 0, "tocha"], ["guarda", 5900]],
		],
		"chefe": "executor", "arena": [6500.0, 7550.0],
	},
	# ---- v0.18: Fase 6 — Cidade das Lâminas, Mei Shian (Inveja) ----
	"laminas": {
		"cor": [Color(0.9, 0.98, 0.97), Color(0.93, 1, 0.95)],
		"bg_chao": 0.862,
		"nevoa_chao": Color(0.16, 0.06, 0.22),
		"nome": "Cidade das Lâminas",
		"bg": "laminas", "chao_de": "laminas", "musica": "fase_laminas", "amb": "", "particulas": "petalas",
		"chao": Color(0.09, 0.07, 0.12), "borda": Color(0.50, 0.38, 0.20),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2100], [2350, 4500], [4760, 8200]],
		"plats": [[2140, 180, 200], [2900, 260, 260], [3300, 400, 220], [4520, 190, 220], [5600, 240, 300], [6000, 360, 260]],
		"blocks": [[1300, 110, 160, 110, "bloco_laminas"], [3900, 120, 170, 120, "bloco_laminas"]],
		# espelhos da inveja: ao passar, o reflexo de Ren sai do vidro e luta
		"espelhos": [1000.0, 2700.0, 4300.0, 5400.0, 6500.0],
		"brinca": [["espelho", 5640, 0, 0], ["espelho", 5840, 0, 1], ["espelho", 6040, 0, 2], ["lacre", 6200, "Três espelhos, um caminho. Só o verdadeiro reflete quem anda com você."]],
		"foes": [["guarda", 1500], ["espirito", 2000, 320], ["guarda", 3100], ["guarda", 3600], ["espirito", 4200, 300], ["guarda", 5100], ["guarda", 6000], ["espirito", 6300, 320]],
		"prompts": [[150, "Cidade das Lâminas"], [5480, "Três espelhos, um caminho. Só o verdadeiro reflete quem anda com você. Golpeie-o."], [900, "Um espelho... o seu reflexo tem inveja de você. Ele sai do vidro e copia os seus golpes."]],
		"events": [[40, "intro_laminas"], [3650, "aliado_laminas"]],
		"breakables": [[2300, 110, 100, "caixa", "caixa_1"], [1750, 90, 120, "jaula", "jaula_1"], [3700, 90, 120, "jaula", "jaula_2"], [6820, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[3350, 490, "cura"], [4560, 290, "ki"], [6700, 60, "cura"], [6050, 460, "vida"]],
		"altares": [4950.0],
		"emboscadas": [{"x": 2900.0, "x0": 2400.0, "x1": 3300.0, "ondas": [[["reflexo", 3250], ["guarda", 2450]], [["reflexo", 2460], ["espirito", 3000, 300]]]}],
		"decor": [["espelho", 1000, 230], ["espelho", 2700, 230], ["espelho", 4300, 230], ["espelho", 5400, 230], ["espelho", 6500, 230]],
		"aliado": [3700.0, "erveira"],
		"arranjos": [
			[["guarda", 1500], ["espirito", 2000, 320], ["guarda", 3100], ["guarda", 3600], ["espirito", 4200, 300], ["guarda", 5100], ["guarda", 6000], ["espirito", 6300, 320]],
		],
		"chefe": "mei", "arena": [7050.0, 8150.0],
	},
	# ---- v0.19: Fase 7 — Zafir, a cidade-miragem, Shuyin (Luxúria) ----
	"zafir": {
		"cor": [Color(1, 0.97, 0.88), Color(1, 0.93, 0.84)],
		"bg_chao": 0.86,
		"nevoa_chao": Color(0.24, 0.05, 0.11),
		"nome": "Zafir, a cidade-miragem",
		"bg": "zafir", "chao_de": "zafir", "musica": "fase_zafir", "amb": "", "particulas": "petalas",
		"chao": Color(0.14, 0.08, 0.08), "borda": Color(0.55, 0.36, 0.22),
		"largura": 8200.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2300], [2560, 5000], [5660, 8200]],
		"plats": [[2320, 180, 220], [3100, 250, 260], [3500, 390, 220], [5900, 260, 280], [6300, 380, 240]],
		"blocks": [[1400, 110, 140, 110, "bloco_zafir"], [4300, 120, 160, 120, "bloco_zafir"]],
		# lanternas do desejo: a fumaça rosa troca esquerda e direita (apagar com a katana)
		"lanternas": [1100.0, 2000.0, 2900.0, 3900.0, 4700.0, 5980.0, 6500.0],
		# plataformas de miragem: [x, largura, altura, vez]
		"brinca": [["miragem", 5090, 140, 30, 0], ["miragem", 5250, 140, 100, 1], ["miragem", 5410, 140, 100, 0], ["miragem", 5570, 140, 30, 1]],
		"foes": [["veu", 1600], ["espirito", 2200, 320], ["miragem", 3000], ["veu", 3700], ["espirito", 4400, 300], ["miragem", 4850], ["veu", 5850], ["miragem", 6200], ["espirito", 6600, 320]],
		"prompts": [[150, "Zafir, a cidade-miragem"], [4860, "Plataformas de miragem: piscam antes de sumir. Espere a próxima se firmar."], [850, "Lanterna do desejo: a fumaça rosa troca esquerda e direita. Golpeie a lanterna para apagá-la."]],
		"events": [[40, "intro_zafir"], [3800, "aliado_zafir"]],
		"breakables": [[2700, 110, 100, "caixa", "caixa_1"], [1800, 90, 120, "jaula", "jaula_1"], [4000, 90, 120, "jaula", "jaula_2"], [6850, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[3550, 480, "cura"], [5060, 290, "ki"], [6800, 60, "cura"], [6350, 480, "vida"]],
		"altares": [5760.0],
		"emboscadas": [{"x": 3250.0, "x0": 2700.0, "x1": 3650.0, "ondas": [[["veu", 3600], ["miragem", 2750]], [["espirito", 3000, 300], ["veu", 2760]]]}],
		"aliado": [3850.0, "idosa"],
		"arranjos": [
			[["veu", 1600], ["espirito", 2200, 320], ["miragem", 3000], ["veu", 3700], ["espirito", 4400, 300], ["miragem", 4850], ["veu", 5850], ["miragem", 6200], ["espirito", 6600, 320]],
		],
		"chefe": "shuyin", "arena": [7050.0, 8150.0],
	},
	# ---- v0.19: Fase 8 — Corte da Lua Roxa, Seiran (Soberba) ----
	"luaroxa": {
		"cor": [Color(0.92, 0.92, 1), Color(0.96, 0.92, 1)],
		"bg_chao": 0.86,
		"nevoa_chao": Color(0.13, 0.05, 0.22),
		"nome": "Corte da Lua Roxa",
		"bg": "luaroxa", "chao_de": "luaroxa", "musica": "fase_luaroxa", "amb": "", "particulas": "petalas",
		"chao": Color(0.07, 0.05, 0.10), "borda": Color(0.45, 0.35, 0.55),
		"largura": 8600.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2000], [2300, 3900], [4200, 6000], [6300, 8600]],
		"plats": [[2050, 200, 220], [2650, 330, 240], [3050, 470, 220], [3950, 220, 220], [4650, 300, 260], [5050, 450, 240], [5450, 600, 220], [6050, 210, 220], [7700, 130, 200], [8250, 130, 200]],
		"blocks": [[1350, 110, 100, 110, "bloco_luaroxa"], [4800, 120, 100, 120, "bloco_luaroxa"]],
		# estandartes da soberba: enquanto de pé, lâminas da lua caem sobre Ren (cortar o estandarte)
		"estandartes": [[1100.0, 500.0, 1900.0], [3300.0, 2400.0, 3850.0], [5300.0, 4300.0, 5950.0], [6900.0, 6400.0, 7250.0]],
		"brinca": [["luar", 4620, 5780], ["luar", 2500, 3200]],
		"foes": [["guardalua", 1300], ["guardalua", 1800], ["arqueiro", 3300], ["guardalua", 3450], ["guardalua", 4500], ["arqueiro", 5700], ["guardalua", 5650], ["guardalua", 6650], ["guardalua", 7050]],
		"prompts": [[150, "Corte da Lua Roxa"], [2360, "Onde o luar toca o chão, o corpo pesa menos. Pule alto."], [700, "Estandarte da Soberba: enquanto estiver de pé, lâminas da lua caem sobre você. Corte o estandarte."]],
		"events": [[40, "intro_luaroxa"], [4450, "aliado_luaroxa"]],
		"breakables": [[4900, 110, 100, "caixa", "caixa_1"], [1600, 90, 120, "jaula", "jaula_1"], [3550, 90, 120, "jaula", "jaula_2"], [7150, 90, 120, "jaula", "jaula_3"]],
		"pickups": [[3080, 560, "cura"], [5470, 690, "ki"], [7200, 60, "cura"], [5070, 540, "vida"]],
		"altares": [6500.0],
		"emboscadas": [{"x": 4950.0, "x0": 4300.0, "x1": 5900.0, "ondas": [[["guardalua", 5800], ["guardalua", 4350]], [["espirito", 5000, 320], ["guardalua", 5850]]]}],
		"aliado": [4400.0, "carregador"],
		"arranjos": [
			[["guardalua", 1300], ["guardalua", 1800], ["arqueiro", 3300], ["guardalua", 3450], ["guardalua", 4500], ["arqueiro", 5700], ["guardalua", 5650], ["guardalua", 6650], ["guardalua", 7050]],
		],
		"chefe": "seiran", "arena": [7450.0, 8500.0],
	},
	# ---- v0.20: Fase final — A Fortaleza de Shin-Oni (sete salões, um por pecado) ----
	"fortaleza": {
		"cor": [Color(1, 0.93, 0.92), Color(1, 0.91, 0.87)],
		"bg_chao": 0.86,
		"nevoa_chao": Color(0.22, 0.03, 0.04),
		"nome": "Fase Final — A Fortaleza de Shin-Oni",
		"bg": "fortaleza", "chao_de": "fortaleza", "musica": "fase_fortaleza", "amb": "", "particulas": "brasas",
		"chao": Color(0.08, 0.04, 0.04), "borda": Color(0.6, 0.2, 0.15),
		"largura": 10100.0, "inicio": 200.0, "luke_inicio": true,
		"ground": [[0, 2100], [2350, 4700], [4950, 7200], [7450, 10100]],
		"plats": [[2120, 190, 220], [4720, 190, 220], [7220, 190, 220], [3300, 300, 240], [5800, 300, 240], [8000, 280, 240]],
		"blocks": [[900, 110, 150, 110, "bloco_fortaleza"], [6600, 120, 170, 120, "bloco_fortaleza"]],
		# um salão por pecado: as mecânicas de cada terra voltam, todas juntas
		"nevoas": [[2700.0, 3250.0]],
		"sinos": [2600.0],
		"baus": [4100.0],
		"espelhos": [5300.0, 5900.0],
		"lanternas": [6500.0, 6950.0],
		"estandartes": [[7700.0, 7450.0, 8350.0]],
		"brinca": [["mesa", 2420], ["luar", 7600, 8300], ["vento", 1250], ["vento", 1530], ["vento", 1810]],
		"foes": [["oni", 600], ["guarda", 1150, 0, "tocha"], ["oni", 1700], ["servo", 2200], ["servo", 2550, 0, "arremesso"], ["monge", 3100], ["monge", 3600, 0, "sino"], ["ladrao", 3950], ["ladrao", 4450, 0, "puxao"], ["espirito", 5150, 320], ["espirito", 5650, 360], ["veu", 6300], ["miragem", 6800], ["guardalua", 7550], ["arqueiro", 7950], ["guardalua", 8050]],
		"prompts": [[150, "Fase Final — A Fortaleza de Shin-Oni"], [500, "Salão da IRA"], [1900, "Salão da GULA"], [2500, "Salão da PREGUIÇA"], [3800, "Salão da AVAREZA"], [4950, "Salão da INVEJA"], [6150, "Salão da LUXÚRIA"], [7350, "Salão da SOBERBA"]],
		"events": [[40, "intro_fortaleza"], [4300, "meio_fortaleza"]],
		"breakables": [[1500, 110, 100, "caixa", "caixa_1"], [5000, 110, 100, "caixa", "caixa_2"]],
		"pickups": [[3330, 390, "cura"], [5830, 390, "ki"], [8030, 370, "cura"], [4740, 280, "vida"], [8550, 60, "cura"]],
		"altares": [4300.0, 8500.0],
		"emboscadas": [{"x": 5600.0, "x0": 4980.0, "x1": 6100.0, "ondas": [[["reflexo", 6050], ["espirito", 5100, 320]], [["veu", 6050], ["miragem", 5020]]]}],
		"arranjos": [
			[["oni", 600], ["guarda", 1150, 0, "tocha"], ["oni", 1700], ["servo", 2200], ["servo", 2550, 0, "arremesso"], ["monge", 3100], ["monge", 3600, 0, "sino"], ["ladrao", 3950], ["ladrao", 4450, 0, "puxao"], ["espirito", 5150, 320], ["espirito", 5650, 360], ["veu", 6300], ["miragem", 6800], ["guardalua", 7550], ["arqueiro", 7950], ["guardalua", 8050]],
		],
		"chefe": "shin", "arena": [8800.0, 9950.0],
	},
	# ---- v0.20: a escolha final (depois da revelação) ----
	"trono": {
		"cor": [Color(0.97, 0.93, 1), Color(1, 0.92, 0.9)],
		"bg_chao": 0.86,
		"nevoa_chao": Color(0.22, 0.03, 0.04),
		"nome": "O Trono Vazio",
		"bg": "fortaleza", "chao_de": "fortaleza", "musica": "memoria", "amb": "", "particulas": "brasas",
		"chao": Color(0.08, 0.04, 0.04), "borda": Color(0.6, 0.2, 0.15),
		"largura": 1900.0, "inicio": 900.0, "luke_inicio": true,
		"ground": [[0, 1900]],
		"plats": [], "blocks": [], "foes": [],
		"prompts": [], "breakables": [], "pickups": [],
		"events": [[40, "intro_trono"]],
		"escolha": true,
	},
	"masmorra": {
		"bg_chao": 0.865,
		"nevoa_chao": Color(0.12, 0.06, 0.05),
		"nome": "Prólogo — Masmorra das Sete Casas",
		"bg": "masmorra", "chao_de": "ferreiros", "musica": "memoria", "amb": "amb_rain", "particulas": "brasas",
		# luz HD-2D PONTUAL (docs/LUZ_HD2D_PONTUAL.md): fuga da masmorra no escuro, só a luz das tochas
		"luz": {"ambiente": Color(0.52, 0.5, 0.57), "ambiente_fundo": Color(0.74, 0.7, 0.75), "cor_fogo": Color(1.0, 0.62, 0.3), "brilho_fundo": 0.9,
			"chamas_fundo": [Vector3(198, 194, 46), Vector3(476, 194, 46), Vector3(557, 116, 52), Vector3(641, 145, 40), Vector3(278, 284, 30), Vector3(445, 330, 34)],
			"focos": [420, 1150, 1850, 2550], "raio_foco": 2.1},
		"chao": Color(0.13, 0.1, 0.1), "borda": Color(0.32, 0.24, 0.2),
		"largura": 2700.0, "inicio": 260.0, "luke_inicio": false,
		"ground": [[0, 2700]],
		"plats": [], "blocks": [],
		"decor": [["barris", 1500, 150], ["barris", 2050, 150]],
		# (v0.43) o primeiro inimigo já aparece no primeiro minuto
		"foes": [["guarda", 1480], ["guarda", 2080]],
		"prompts": [[1080, "ESPADA para golpear, CHUTE para empurrar. Toques seguidos viram combo."]],
		"events": [[40, "intro_masmorra"], [2480, "saida_masmorra"]],
		"breakables": [], "pickups": [],
	},
	"memoria": {
		"bg_chao": 0.896,
		"nevoa_chao": Color(0.30, 0.06, 0.05),
		"nome": "Memória — a noite do portão",
		"bg": "ferreiros", "chao_de": "ferreiros", "musica": "memoria", "amb": "amb_rain", "particulas": "brasas",
		"chao": Color(0.16, 0.11, 0.10), "borda": Color(0.42, 0.26, 0.18),
		"largura": 3800.0, "inicio": 200.0, "luke_inicio": false, "memoria": true,
		"ground": [[0, 3800]],
		"plats": [], "blocks": [],
		"decor": [["casa", 900, 560], ["barraca", 1700, 235], ["casa", 2500, 560], ["forja", 3000, 265]],
		"foes": [],
		"prompts": [[120, "Uma lembrança... siga em frente."]],
		"events": [[650, "memoria_1"], [1500, "memoria_2"], [2350, "memoria_3"], [3050, "memoria_porta"]],
		"portao_x": 3450.0,
		"breakables": [], "pickups": [],
	},
	# ---- v0.43: a última noite antes da Fortaleza. Nenhum inimigo: só o Ren, o Luke e o fogo ----
	"vigilia": {
		"cor": [Color(0.86, 0.9, 1), Color(1, 0.93, 0.82)],
		"bg_chao": 0.896,
		"nevoa_chao": Color(0.08, 0.08, 0.15),
		"nome": "A Última Noite",
		"bg": "refugio", "chao_de": "vila", "musica": "memoria", "amb": "", "particulas": "brasas",
		"chao": Color(0.13, 0.11, 0.12), "borda": Color(0.40, 0.31, 0.25),
		"largura": 1900.0, "inicio": 260.0, "luke_inicio": true,
		"ground": [[0, 1900]],
		"plats": [], "blocks": [], "foes": [],
		"decor": [["barris", 420, 120], ["carroca", 1560, 130]],
		"prompts": [[120, "A Última Noite"]],
		"events": [[60, "intro_vigilia"]],
		"breakables": [], "pickups": [],
		"fogueira": 1050.0,
	},
	"vila": {
		"cor": [Color(0.96, 0.97, 1), Color(1, 0.96, 0.9)],
		"bg_chao": 0.896,
		"nevoa_chao": Color(0.12, 0.1, 0.15),
		"nome": "Refúgio de Arashi",
		"bg": "refugio", "musica": "vila", "amb": "amb_rain", "particulas": "chuva",
		"chao": Color(0.13, 0.11, 0.12), "borda": Color(0.40, 0.31, 0.25),
		"largura": 5400.0, "inicio": 300.0, "luke_inicio": true, "hub": true,
		"ground": [[0, 5400]],
		"plats": [],
		"blocks": [],
		"foes": [],
		"prompts": [],
		"events": [[40, "intro_vila"]],
		"breakables": [],
		"pickups": [],
		"npcs": [["tetsu", 900]],
		"tumulo_x": 140.0,
		"portas": [
			[1600, "torii", "Vale das Torii", "Baku — Ira"],
			[2080, "palacio", "Palácio de Xui", "Xui — Gula"],
			[2560, "mosteiro", "Mosteiro de Wu", "Wu — Preguiça"],
			[3040, "porto", "Porto de Qinglong", "Kairen — Avareza"],
			[3520, "laminas", "Cidade das Lâminas", "Mei Shian — Inveja"],
			[4000, "zafir", "Zafir, a miragem", "Shuyin — Luxúria"],
			[4480, "luaroxa", "Corte da Lua Roxa", "Seiran — Soberba"],
			[4960, "fortaleza", "Fortaleza das Sete Torres", "O Senhor dos Sete Pecados"],
		],
	},
}

# Diálogos: [quem, fala]. Retratos: ren, baku, xui, luke, tetsu. Linguagem épica (DEC-019).
const D := {
	"intro_vigilia": [
		["ren", "Amanhã a Fortaleza. Hoje não tem demônio, Luke. Só o fogo e nós dois."],
	],
	"vigilia_1": [
		["ren", "Lembra das grades? Você podia ter ido embora. Não tinha dono, não tinha dívida com ninguém."],
		["luke", "Au."],
		["ren", "Dizem que eu salvei uma cidade. Mentira. Eu só segui um cachorro."],
	],
	"vigilia_2": [
		["ren", "São sete vozes aqui dentro agora. A Ira grita. A Soberba ri. De noite elas falam todas juntas."],
		["ren", "Aí você ronca do meu lado... e elas calam."],
		["ren", "Se amanhã eu esquecer o meu nome, late. Do jeito que você latia. Eu volto."],
		["luke", "Au! Au!"],
	],
	"vigilia_3": [
		["ren", "Dorme, pequeno. Eu fico com o primeiro turno."],
	],
	"intro_masmorra": [
		["ren", "As masmorras das Sete Casas... Trancam aqui os marcados até a hora do sacrifício."],
		["ren", "A marca na testa de cada um de nós. Venderam Arashi inteira ao selo da Ira."],
		["luke", "Au! Au! Au!"],
		["ren", "Esse cão de novo. Late para mim desde que me jogaram aqui... como se quisesse me mostrar alguma coisa."],
	],
	"masmorra_chave": [
		["ren", "As chaves do carcereiro! Pequeno... você é mais esperto que todos os guardas desta masmorra."],
		["ren", "E a minha espada, largada na mesa. Erro deles."],
		["ren", "Agora, o portão da cidade. Eu sei onde fica o ponto fraco das engrenagens. Vamos!"],
	],
	"intro_ferreiros_2": [
		["ren", "Ar livre... e a cidade inteira em chamas. Pequeno, mostra o caminho!"],
		["luke", "Au! Au!"],
	],
	"intro_ferreiros": [
		["ren", "A marca do sacrifício... na testa de cada um de nós. As Sete Casas venderam Arashi inteira ao selo da Ira."],
		["luke", "Au! Au! Au!"],
		["ren", "Esse cão... late para a cerca desde que nos trancaram aqui. Como se quisesse me mostrar alguma coisa."],
		["ren", "A madeira está podre bem onde ele late. Pequeno, você viu o que nenhum de nós viu."],
		["ren", "Meu pai forjou as engrenagens destes portões. Se alguém sabe abri-los por dentro, sou eu."],
	],
	"cao": [
		["guarda", "Gente ou cachorro, tanto faz! O selo não escolhe a carne. Esta noite até os vira-latas sangram por ele. Quieto, sarnento!"],
		["luke", "Caim! Caim!... (o cãozinho chora, encolhido no chão)"],
		["ren", "Solta o animal, soldado."],
		["guarda", "Um marcado fugido da masmorra? Melhor ainda. O selo não se importa se a oferenda chega inteira."],
	],
	"amizade_1": [
		["ren", "Pronto, pequeno. Ninguém mais vai te ferir esta noite."],
		["luke", "Cai... cai..."],
		["ren", "Você está sangrando. A bota dele abriu um corte no seu pescoço... Fica quieto, deixa eu ver."],
		["ren", "E que pingente é esse? Ouro antigo... com o símbolo de Arashi, gravado por uma mão que não conheço."],
		["ren", "Não tenho atadura. Mas tenho isto."],
	],
	"amizade_2": [
		["ren", "Pronto. Um pedaço da minha faixa: vai segurar o sangue até a ferida fechar. Aperta um pouco, eu sei."],
		["luke", "Au..."],
		["ren", "Foi você que latiu a noite inteira junto às grades e me trouxe as chaves."],
		["ren", "De hoje em diante, ninguém vai te chamar de vira-lata sem nome. Vou te chamar de Luke."],
		["luke", "Au! Au!"],
		["ren", "Então vem, Luke. Ainda há uma cidade inteira para tirar daqui."],
	],
	"portao": [
		["ren", "Meu pai forjou as engrenagens destes portões. Ele dizia que todo portão precisa guardar um segredo para se abrir por dentro."],
		["ren", "Ali, atrás da placa de bronze: o eixo-mestre. Se ele se partir, as engrenagens cedem."],
		["luke", "Au!"],
		["ren", "Quando a luz passar, que o povo corra para as montanhas e não olhe para trás."],
	],
	"baku_prologo": [
		["baku", "Séculos sob a pedra... e quando enfim me oferecem um banquete de almas, um ferreiro abre as portas da mesa."],
		["baku", "Estas almas trazem a minha marca. Foram prometidas à Ira, e a Ira veio buscá-las."],
		["ren", "Ninguém aqui te pertence, demônio. Nem esta noite, nem nunca."],
		["baku", "Então erga o seu aço, ferreiro. Mostre-me o que vale a coragem de um homem marcado."],
	],
	"baku_luz": [
		["baku", "Essa luz... a luz do primeiro selo! Quem te deu isso, cão?!"],
		["baku", "Não importa. A minha marca já está em você, ferreiro. Onde quer que você vá, a Ira vai te encontrar."],
		["ren", "Luke... você me salvou... outra vez."],
	],
	"intro_torii": [
		["ren", "Os soldados das Sete Casas caçam o demônio... ou caçam a mim."],
		["ren", "Seja como for, ninguém mais pagará pelo portão que eu abri."],
	],
	"chefe_baku": [
		["baku", "O ferreiro marcado... e o cão da luz maldita. Veio morrer no meu vale?"],
		["ren", "Vim buscar o fragmento do seu selo. O mestre Tetsu disse que ele dorme dentro de você."],
		["baku", "Então arranque-o da minha carne, se puder! A Ira jamais se curva!"],
	],
	"fim_baku": [
		["baku", "Impossível... a Ira... não se apaga..."],
		["baku", "Essa marca nas engrenagens do selo... é marca de ferreiro. Igual à sua."],
		["baku", "Pergunte aos velhos ferreiros... quem forjou a nossa prisão..."],
		["ren", "Fala, demônio! O que você sabe do meu ofício?"],
	],
	"intro_vila": [
		["tetsu", "Bem-vindo ao Refúgio de Arashi, filho. Venha quando puder; há coisas que você precisa ouvir."],
	],
	"tetsu_1": [
		["tetsu", "Então é você o ferreiro que abriu os portões de Arashi."],
		["ren", "Abri. E por minha causa sete demônios andam livres pelo mundo."],
		["tetsu", "Não, filho. Por causa das Sete Casas. Você apenas devolveu ao povo o direito de fugir."],
		["tetsu", "Escute. Quando a maldição caiu sobre as Sete Terras, os povos selaram os demônios com aço, fé e sangue oferecido de livre vontade."],
		["tetsu", "Mas os senhores das Casas aprenderam a alimentar os selos com sangue que ninguém ofereceu. E quanto mais bebiam, mais famintos ficavam os demônios lá dentro."],
		["tetsu", "Os sete selos estão ligados uns aos outros. Quando a oferenda de Arashi se rompeu pela metade, todos racharam na mesma noite."],
		["ren", "Então ainda há um jeito de prendê-los outra vez?"],
		["tetsu", "Há. Cada demônio carrega dentro de si o fragmento do próprio selo. Derrote-o, e o fragmento volta a dormir. Sete fragmentos, e o mundo terá uma chance."],
		["tetsu", "Baku, a Ira, recuou para o Vale das Torii. A luz daquele pingente o feriu, mas não o venceu."],
		["ren", "O pingente de Luke... o que é ele, mestre?"],
		["tetsu", "...Uma pergunta para outro dia. Cuide bem desse cão. Ele escolheu você antes que você o escolhesse."],
		["tetsu", "Antes de partir, lembre: segure DEFESA diante do golpe; no instante exato, o inimigo vacila. Toque DEFESA duas vezes para rolar."],
		["tetsu", "Cada aparo perfeito e cada esquiva no limite alimentam a sua Ruptura, a força do espírito. É ela que desperta os poderes."],
		["tetsu", "Vá. O caminho para o Vale das Torii já está aberto. E volte com vida."],
	],
	# (v0.31) demo: sem o Refúgio, o Ren lembra o que o mestre disse (curto)
	"tetsu_demo": [
		["ren", "Vale das Torii. Antes de eu partir do Refúgio, o mestre Tetsu me avisou..."],
		["tetsu", "(Na memória de Ren) Baku, a Ira, recuou para o Vale das Torii. A luz do pingente o feriu, mas não o venceu."],
		["tetsu", "(Na memória de Ren) Cada demônio guarda o fragmento do próprio selo. Derrote-o, e o poder dele será seu."],
		["tetsu", "(Na memória de Ren) Diante do golpe, segure DEFESA: no instante exato, o inimigo vacila. Toque DEFESA duas vezes para rolar."],
		["ren", "Vamos, Luke. Hoje a Ira cai."],
	],
	"tetsu_2": [
		["tetsu", "Sente isto? A ira de Baku agora corre na sua mão. Toque no nome do poder, no alto, para empunhá-la; o botão PODER a desperta quando a Ruptura bastar."],
		["tetsu", "Cada poder que você toma deixa uma marca em você. Cuide do que carrega, filho."],
		["ren", "Mestre... Baku disse que a marca nas engrenagens do selo é marca de ferreiro. Igual à minha."],
		["tetsu", "...Os selos foram forjados, filho. E todo aço tem um ferreiro. Hoje não. Primeiro, sobreviva."],
		["tetsu", "O Palácio de Xui abriu as portas. Lá a Gula serve banquetes, enquanto o povo do lado de fora morre de fome."],
	],
	"tetsu_r1": [
		["tetsu", "O Vale das Torii espera você, filho. Baku não perdoa hesitação."],
	],
	"tetsu_r2": [
		["tetsu", "O Palácio de Xui fica além da torii dourada. Não coma nada que oferecerem a você lá dentro."],
	],
	"tetsu_3": [
		["tetsu", "Dois demônios tombaram. As cicatrizes já sobem pelo seu braço."],
		["tetsu", "Quando a dor arder demais, fique junto do cão. Ele conhece o caminho de volta."],
		["tetsu", "Agora dois caminhos se abriram: o Mosteiro de Wu, na montanha, e o Porto de Qinglong, no mar. A ordem é sua."],
	],
	"intro_palacio": [
		["ren", "Cheiro de banquete... em terras onde o povo morre de fome."],
	],
	"chefe_xui": [
		["xui", "Um convidado tão magro! Que desperdício para a minha mesa."],
		["xui", "Sente e coma. Aqui ninguém passa fome... desde que eu coma primeiro."],
		["ren", "O seu banquete é feito da vida do meu povo."],
	],
	"fim_xui": [
		["xui", "Ainda... tenho... fome..."],
		["ren", "Agora você sabe o que eles sentiram."],
	],
	# ---- v0.17: Mosteiro de Wu (Preguiça) ----
	"intro_mosteiro": [
		["ren", "Um mosteiro inteiro... e ninguém acorda. Os monges andam de olhos fechados, rezando para um amanhã que não vem."],
		["luke", "Au..."],
		["ren", "Fica perto, pequeno. Esta névoa pesa nas pernas como chumbo."],
	],
	"aliado_mosteiro": [
		["yuna", "Você não dorme? Então é o primeiro em três luas a subir esta montanha acordado."],
		["yuna", "Meu avô fundia os sinos deste mosteiro. Os grandes, os que nunca se calavam."],
		["yuna", "Dizia que o sino maior foi fundido junto com uma tranca de aço, por mãos de gente simples, e entregue aos monges para guardar."],
		["ren", "Uma tranca de aço... fundida por artesãos?"],
		["yuna", "Depois vieram os senhores das Casas e disseram que o sino era deles. Os monges deixaram. Era mais fácil do que lutar."],
		["yuna", "Toque os sinos pelo caminho. O som ainda espanta a névoa... por um tempo."],
	],
	"chefe_wu": [
		["wu", "...Mais um. Você sobe a montanha, sangra, luta. Para quê?"],
		["ren", "Para que o meu povo tenha um amanhã."],
		["wu", "O amanhã é só o hoje que se repete. Eu rezei por séculos por ele. Sente-se. Descanse. Desista comigo."],
		["ren", "Descanse você, monge. Eu ainda tenho trabalho na forja."],
	],
	"fim_wu": [
		["wu", "Ah... então ainda há quem não desista..."],
		["wu", "O sino da minha prisão... foi fundido por gente como você. Eu ouvia os martelos... antes de dormir."],
		["ren", "Gente como eu? Fala, monge!"],
		["wu", "...Que cansaço..."],
	],
	"dica_wu": [
		["tetsu", "(A voz do mestre, ao longe) A névoa de Wu prende os seus pés. Role para fora dela antes do golpe do cajado."],
		["tetsu", "Quando ele fecha os olhos e medita, está indefeso. Bate com tudo, filho."],
	],
	"sussurro_wu": [
		["shin", "A preguiça também é sua agora. Sentiu? Aquela voz que diz: para, senta, deixa que o mundo queime."],
		["shin", "Eu a ouvi por séculos. Um dia, ferreiro, você vai preferir obedecer a ela."],
	],
	# ---- v0.17: Porto de Qinglong (Avareza) ----
	"intro_porto": [
		["ren", "O porto de Qinglong. Navios cheios de ouro... e pescadores que não têm uma rede inteira."],
		["ren", "Cada baú aqui foi tirado das mãos de alguém. Cuidado com o que abrir, Ren."],
	],
	"aliado_porto": [
		["jun", "Ei, ferreiro! Não toque nesse ouro. Tudo o que brilha neste cais tem dono... e o dono tem mil mãos."],
		["jun", "Sou cordoeiro, como meu pai e o pai dele. Foram as nossas cordas que ergueram as correntes do selo de Qinglong."],
		["jun", "Nenhum senhor das Casas puxou uma corda sequer. Mas foi o nome deles que ficou gravado no selo."],
		["ren", "Ferreiros, e agora cordoeiros. Os selos foram feitos pelo povo..."],
		["jun", "E roubados pelo povo de cima. Vai. Kairen guarda as mãos dos que tentaram reclamar."],
	],
	"chefe_kairen": [
		["kairen", "Que mãos fortes, ferreiro. Mãos que abrem portões... mãos que forjam."],
		["kairen", "Me dá. Eu guardo com as outras. Nada se perde na minha coleção."],
		["ren", "Estas mãos não são suas. Nem as dos pescadores deste porto."],
		["kairen", "Tudo é meu. Só ainda não o tomei."],
	],
	"fim_kairen": [
		["kairen", "Não... a minha coleção... ainda falta tanto..."],
		["kairen", "As correntes do meu selo... foram trançadas por mãos pobres. Eu as quis também. Quis todas..."],
		["ren", "Que nunca mais tome o que não é seu."],
	],
	"dica_kairen": [
		["tetsu", "(A voz do mestre, ao longe) As mãos de Kairen te puxam. Segure DEFESA ou role quando elas brilharem."],
		["tetsu", "Depois de atirar as relíquias, ele se curva para recolhê-las. É aí que você o golpeia."],
	],
	"sussurro_kairen": [
		["shin", "Mais um pecado no seu peito, ferreiro. A cobiça é a mais doce de todas: sentiu vontade de guardar este poder só para você?"],
		["luke", "Grrr..."],
		["shin", "O cão sabe. Ele sempre sabe. Cuide bem dele, ferreiro. Nem tudo o que você ama dura."],
	],
	"tetsu_wu": [
		["tetsu", "Voltou da montanha de Wu. Está com os olhos pesados, filho; a apatia dele gruda na alma."],
		["ren", "Mestre, a neta do fundidor disse que o sino da prisão foi fundido por artesãos. E Wu ouvia martelos."],
		["tetsu", "...O seu sangue de ferreiro já entende o que eu ainda não tive coragem de dizer. Quando os quatro tombarem, eu te conto tudo."],
	],
	"tetsu_kairen": [
		["tetsu", "O cordoeiro de Qinglong ainda vive? Então ainda há quem se lembre."],
		["ren", "Ele disse que as correntes do selo foram trançadas pelo povo. E que as Casas puseram o nome delas no aço."],
		["tetsu", "Paciência, filho. A verdade inteira pesa mais que a sua katana. Quando os quatro tombarem, eu te conto tudo."],
	],
	"tetsu_r3": [
		["tetsu", "O Mosteiro de Wu e o Porto de Qinglong esperam por você. Escolha o caminho; os dois sangram o povo à sua maneira."],
	],
	# ---- v0.18: Fase 5 — o Cerco do Refúgio ----
	"intro_cerco": [
		["ren", "Fumaça sobre o Refúgio... não. NÃO!"],
		["luke", "Au! Au! Au!"],
		["ren", "Os estandartes das Sete Casas. Vieram buscar o ferreiro que sabe o segredo dos selos."],
		["ren", "Mestre Tetsu! Aguenta, eu estou chegando!"],
	],
	"cerco_meio": [
		["tetsu", "(ao longe) Ren! Leve o povo pela ponte do rio! Eu seguro o portão!"],
		["ren", "Não vou deixar o senhor sozinho, mestre!"],
	],
	"chefe_executor": [
		["executor", "O ferreiro marcado. As Sete Casas mandam lembranças... e uma sentença."],
		["executor", "Selos voltaram a dormir sem a nossa bênção. Ninguém pode saber quem os forjou."],
		["ren", "Queimaram um refúgio de gente que não tinha mais nada. Por um segredo?"],
		["executor", "Por um trono. Ajoelhe-se, e a morte será rápida."],
	],
	"dica_executor": [
		["tetsu", "(A voz do mestre, ao longe) A lança dele varre o chão: pule. A estocada atravessa: role."],
		["tetsu", "Depois de dois golpes ele planta a lança para respirar. Esse é o seu instante."],
	],
	"tetsu_ameaca": [
		["executor", "Vencido por um ferreiro... As Casas não perdoam derrota."],
		["executor", "Mas não volto de mãos vazias. Se não posso levar o ferreiro... levo o que ele ama."],
	],
	"tetsu_morte": [
		["ren", "MESTRE!"],
		["tetsu", "...Argh. Velho demais para correr... mas não para isto."],
		["ren", "Mestre! Não, não, não... aguenta, por favor!"],
		["tetsu", "Escute, filho. Não há tempo para a história inteira, então ouça só a verdade."],
		["tetsu", "Os sete selos não foram feitos pelas Casas. Foram forjados por ferreiros, fundidores, cordoeiros, tecelões. Gente comum."],
		["tetsu", "As Casas mataram os artesãos, apagaram os nomes e gravaram os delas no aço. Meu mestre foi o último dessa linhagem. Eu era aprendiz dele. Fugi. Me calei por medo a vida inteira."],
		["tetsu", "O seu sangue de ferreiro reconhece o selo porque foi o seu povo que o fez. Você não é o culpado, Ren. É o herdeiro."],
		["luke", "Ainn... ainn..."],
		["tetsu", "Cuide do cão... ele escolheu você... como um cão, um dia, escolheu outro ferreiro..."],
		["ren", "Mestre? ...MESTRE!"],
	],
	"tumulo_tetsu": [
		["ren", "(Diante do túmulo do mestre) O martelo do senhor fica aqui, mestre. O meu segue comigo."],
		["ren", "Vou devolver os nomes que as Casas roubaram. Um selo de cada vez."],
	],
	"tumulo_tetsu_2": [
		["ren", "(Diante do túmulo do mestre) O martelo do senhor agora forja comigo, mestre. As pedras guardam o seu lugar."],
		["ren", "Vou devolver os nomes que as Casas roubaram. Um selo de cada vez."],
	],
	"tetsu_memoria_1": [
		["tetsu", "(Na memória de Ren) Aparar não é parar o golpe, filho. É ouvir o aço do outro e responder no tempo certo."],
	],
	"tetsu_memoria_2": [
		["tetsu", "(Na memória de Ren) Quem forja não destrói. Mesmo quando corta, corta para dar forma."],
	],
	"tetsu_memoria_3": [
		["tetsu", "(Na memória de Ren) O medo me calou a vida inteira. Não deixe que ele te cale também."],
	],
	# ---- v0.20: Fase final — Fortaleza de Shin-Oni ----
	"intro_fortaleza": [
		["ren", "Sete torres, sete salões. Cada um com o cheiro de uma terra que eu atravessei."],
		["luke", "Grrr..."],
		["ren", "Fica perto, Luke. Daqui não tem volta."],
	],
	"meio_fortaleza": [
		["shinoni", "Você já atravessou metade do meu coração, ferreiro. Reconhece o que encontra? É o seu."],
		["ren", "Não. É o que roubaram de nós."],
	],
	"chefe_shin": [
		["shinoni", "Finalmente. O ferreiro que pôs os meus sete filhos para dormir... dentro do próprio peito."],
		["ren", "Vim acabar com isso."],
		["shinoni", "Acabar? Sente-se no meu lugar. As Sete Casas vão te obedecer. Nenhuma cidade mais será sacrificada... se VOCÊ mandar."],
		["ren", "Foi isso que te prometeram também?"],
		["shinoni", "...Saque a espada."],
	],
	"dica_shin": [
		["tetsu", "(A voz do mestre, na memória) Ele usa os sete. Olhe a cor da aura: ela diz qual pecado vem. Tudo o que você aprendeu serve aqui."],
		["tetsu", "Quando ele se curva, ofegante, é a sua hora."],
	],
	"fim_shin": [
		["shinoni", "Argh... esse cão... o pingente..."],
		["shinoni", "Eu tive um cão com um igual. Ele latia junto às grades... na noite em que abri o meu portão."],
		["ren", "Você... era um ferreiro."],
		["shinoni", "Ainda sou. Debaixo disto tudo."],
	],
	"intro_trono": [
		["antigo", "Ali está a bigorna. Os sete fragmentos esperam por um martelo honesto."],
		["antigo", "E ali, o trono. A máscara serve a quem se sentar. As Casas se ajoelham diante de quem a usa... e o acorrentam a ela, como me acorrentaram."],
		["antigo", "Se reforjar o selo, os poderes dos demônios saem de você para sempre. Você volta a ser só um homem."],
		["luke", "(Luke olha para Ren e espera.)"],
	],
	"escolha_bom": [
		["ren", "Eu sou ferreiro. O que o povo forjou, volta para o povo."],
		["antigo", "...Então eu posso, enfim, descansar."],
	],
	"escolha_ruim": [
		["ren", "Com este poder, ninguém mais vai ser sacrificado."],
		["antigo", "Foi exatamente o que eu disse, há trezentos anos."],
	],
	# ---- v0.19: Fase 7 — Zafir (Luxúria) ----
	"intro_zafir": [
		["ren", "Zafir... uma cidade inteira brilhando no meio do deserto. E ninguém nas ruas trabalha. Só dançam, bebem e sorriem."],
		["ren", "Um sorriso que não pisca. Como se tivessem esquecido que um dia tiveram casa."],
		["luke", "Atchim! (o cão espirra a fumaça rosa e se encolhe atrás de Ren)"],
	],
	"aliado_zafir": [
		["leila", "Não respire a fumaça das lanternas, ferreiro. Ela faz os pés esquecerem o caminho."],
		["leila", "Sou Leila, tecelã. A minha avó teceu o véu do selo da Luxúria, fio por fio, com os dedos sangrando."],
		["leila", "As Casas penduraram o véu num palácio e disseram que o desejo era delas. A seda era nossa."],
		["ren", "O aço, o sino, as correntes... e agora a seda. Sempre o povo por baixo."],
		["leila", "Shuyin vai te oferecer o que você perdeu. Recuse. Quem aceita nunca mais sai de Zafir."],
	],
	"chefe_shuyin": [
		["shuyin", "Você chegou tão cansado, ferreiro... Fique. Aqui ninguém morre, ninguém trabalha, ninguém chora."],
		["shuyin", "Quer o seu mestre de volta? Olhe: ele está ali, sorrindo diante da forja. Basta largar a espada."],
		["ren", "O meu mestre dorme debaixo das pedras que eu mesmo empilhei. Não me venda fumaça."],
		["shuyin", "Então dance comigo até esquecer o caminho de casa."],
	],
	"fim_shuyin": [
		["shuyin", "Ninguém... nunca recusou o meu jardim..."],
		["ren", "Um jardim de onde ninguém volta para casa é só uma jaula mais bonita."],
		["shuyin", "A seda do meu selo... tecida por mãos calejadas... eu queria tanto que fossem macias..."],
	],
	"dica_shuyin": [
		["tetsu", "(A voz do mestre, na memória) Quando a fumaça rosa te tocar, os seus pés mentem: esquerda vira direita. Pense ao contrário, ou role antes que ela chegue."],
		["tetsu", "Depois do encanto, ela avança com o leque e fica aberta. É a sua hora."],
	],
	"sussurro_shuyin": [
		["shin", "Ela ofereceu o seu mestre vivo, e você recusou. Eu não recusei, ferreiro. Há muito tempo."],
		["shin", "O desejo agora mora em você. Você vai sonhar com tudo o que perdeu... e acordar com as mãos vazias."],
	],
	# ---- v0.19: Fase 8 — Corte da Lua Roxa (Soberba) ----
	"intro_luaroxa": [
		["ren", "A Corte da Lua Roxa. Escadarias que sobem até o céu, e a lua tão perto que parece um trono."],
		["ren", "Lá em cima vive alguém que nunca olhou para baixo."],
		["luke", "Grrr..."],
	],
	"aliado_luaroxa": [
		["goro", "Ninguém sobe estas escadas sem curvar a cabeça, ferreiro. Os estandartes vigiam."],
		["goro", "Sou Goro, canteiro. O meu bisavô talhou as pedras do trono da Soberba. Cada pedra levava gravado, por baixo, o nome de quem a carregou."],
		["goro", "As Casas viraram as pedras ao contrário, para ninguém ler os nomes."],
		["ren", "Então vou virar o trono inteiro."],
		["goro", "Seiran luta do alto e só desce para matar. Quando ele descer, não fuja: é aí que ele fica ao seu alcance."],
	],
	"chefe_seiran": [
		["seiran", "Então é você, o ferreiro que as Casas temem. Ajoelhe-se. Ninguém fala comigo de pé."],
		["seiran", "Nunca toquei o chão desta corte. O chão é para os que carregam pedras."],
		["ren", "Foram os que carregam pedras que ergueram o seu trono. Desça, e eu te mostro o peso de uma."],
		["seiran", "Só desço para esmagar. Olhe para cima, ferreiro, enquanto ainda tem pescoço."],
	],
	"fim_seiran": [
		["seiran", "Impossível... um homem do chão... alcançou a lua..."],
		["ren", "Eu não subi até você. Foi você que caiu."],
		["seiran", "As pedras do meu trono... cada uma tinha um nome... eu nunca olhei por baixo..."],
	],
	"dica_seiran": [
		["tetsu", "(A voz do mestre, na memória) Ele nunca luta de igual. Quando a sombra dele marcar o chão, saia de baixo."],
		["tetsu", "Depois da estocada, a lâmina fica presa na pedra. Corra e golpeie antes que ele volte ao alto."],
	],
	"sussurro_seiran": [
		["shin", "A soberba também é sua agora. Sente, não sente? Que ninguém mais tem o direito de te julgar."],
		["shin", "Venha à minha fortaleza, ferreiro. Eu te espero desde antes de você nascer."],
	],
	# ---- v0.18: Fase 6 — Cidade das Lâminas (Inveja) ----
	"intro_laminas": [
		["ren", "A Cidade das Lâminas. Espelhos em cada esquina... cada um mostra alguém mais rico, mais bonito, mais forte."],
		["ren", "Aqui ninguém olha para si. Só para o que o outro tem."],
		["luke", "Grrr..."],
	],
	"aliado_laminas": [
		["hana", "Não olhe muito tempo para os espelhos, ferreiro. Eles aprendem o seu rosto."],
		["hana", "Sou erveira, filha de um polidor de espelhos. Meu pai poliu o grande espelho do selo da Inveja."],
		["hana", "Ele dizia que o vidro foi fundido com areia do rio dos pobres e polido por cem mãos. As Casas só puseram a moldura dourada."],
		["ren", "Como o sino, as correntes e o meu aço. Sempre o povo por baixo, e o nome deles por cima."],
		["hana", "Mei Shian inveja até isso: o que foi feito com amor. Cuidado: ela vai te mostrar quem você podia ser."],
	],
	"chefe_mei": [
		["mei", "Que olhos tristes, ferreiro. Perdeu alguém? Eu posso ser ele. Posso ser qualquer um."],
		["mei", "Mas você... você tem algo que eu nunca tive. Alguém que deu a vida pelos seus. Isso eu quero."],
		["ren", "Não se rouba o amor de ninguém, demônio. Nem com mil espelhos."],
		["mei", "Então vou te quebrar até você ser só reflexo."],
	],
	"fim_mei": [
		["mei", "Por que... o seu reflexo... não me obedece..."],
		["ren", "Porque ele não te inveja. Ele só me imita."],
		["mei", "O vidro do meu selo... cem mãos... eu as invejava tanto..."],
	],
	"dica_mei": [
		["tetsu", "(A voz do mestre, na memória) As cópias correm rentes ao chão: pule por cima delas."],
		["tetsu", "A verdadeira avança por último com a lâmina, e então fica exposta. É a sua hora."],
	],
	"sussurro_mei": [
		["shin", "Mais um pecado, ferreiro. Você já sabe o que é perder um pai. Eu também soube, há muito tempo."],
		["shin", "A inveja vai sussurrar agora: por que ele e não eu? Ouça. Ela fala a verdade."],
	],
	"tetsu_ausente": [
		["ren", "(O banco do mestre está vazio. Só o martelo e a faixa vermelha sobre o túmulo.)"],
	],
	# ---- v0.28: Corrente do Ferreiro (DEC-034), poder do próprio Ren ----
	"forja_corrente": [
		["ren", "As Casas cravaram estacas de selo em volta do Refúgio, presas por correntes. As mesmas correntes que o povo trançou para elas."],
		["ren", "Mestre, a sua bigorna ainda está quente. O senhor me ensinou: o ferro não escolhe dono, quem escolhe é a mão que bate."],
		["luke", "Au!"],
		["ren", "Então eu vou bater. Uma corrente feita por mão livre, para puxar cada demônio até o meu aço."],
	],
	# ---- v0.13: o vilão observa (Shin-Oni ainda sem nome) ----
	"sussurro_baku": [
		["shin", "Eu ouvi a Ira cair, ferreiro. Ouvi também o seu coração... bateu mais forte quando ela entrou na sua marca."],
		["ren", "Quem está aí?! Apareça!"],
		["shin", "Continue. Me traga os sete, um por um. Cada pecado que você derruba fica com você... como ficou comigo."],
	],
	"sussurro_xui": [
		["shin", "A fome também é sua agora. Você a sentiu rasgar o seu peito, não sentiu?"],
		["shin", "O vermelho dos seus olhos é o mesmo da minha lua. Você já está ficando parecido comigo."],
		["luke", "Grrr... Au! Au!"],
		["shin", "...Esse cão. Esse pingente. Não pode ser."],
	],
	# ---- v0.13: a origem da Forma Carmesim (Tetsu explica no Refúgio) ----
	"tetsu_carmesim": [
		["tetsu", "Vi o vermelho nos seus olhos quando você voltou, Ren. Sente-se. É hora de saber o que marcou você."],
		["tetsu", "Naquela noite, a lâmina de Baku não trazia só a Ira. Trazia o sacrifício inteiro de Arashi: a vida que as Casas iam oferecer ao selo."],
		["tetsu", "Você abriu o portão e o ritual parou no meio. Aquela vida roubada ficou sem dono... e entrou em você pela ferida. Por isso a marca arde. Por isso é vermelha como aquela lua."],
		["tetsu", "E cada demônio que você derruba deixa um resto de si nessa marca, como cinza no fundo da forja. A Ira que você já carregava encontrou a fome de Xui... e o fogo pegou."],
		["ren", "Então a Forma Carmesim... é a força do meu povo? Dos que quase morreram naquela praça?"],
		["tetsu", "É. Por isso ela te obedece quando você luta com cabeça fria: o aparo certo, a esquiva no último instante. E te devora quando você luta por ódio."],
		["tetsu", "Os antigos tinham um nome para quem guardava pecados no próprio corpo: recipiente. Nenhum terminou bem."],
		["ren", "Então não serei recipiente. Serei ferreiro. Enquanto Luke estiver ao meu lado, eu volto."],
	],
	# ---- v0.13: memória jogável — a noite do portão ----
	"memoria_porta": [
		["ren", "(Outra vez este sonho.) O eixo-mestre... foi aqui. Meu pai o forjou para nunca ceder."],
		["ren", "Eu não sabia que, ao rompê-lo, as engrenagens dos selos girariam juntas. E, se soubesse... teria rompido assim mesmo."],
	],
	"memoria_fim": [
		["ren", "O povo passou. E atrás dele, saindo das sombras, sete vozes riram ao mesmo tempo."],
		["ren", "As Casas mentem sobre muita coisa. Mas não mentem sobre isto: fui eu que abri as jaulas."],
		["luke", "Au! Au!"],
		["ren", "...Luke. Estou acordado. Vamos. Cada demônio que eu soltei, eu mesmo vou buscar."],
	],
	"carmesim_desperta": [
		["ren", "(O peito... a marca está queimando. Agora não... não agora!)"],
		["xui", "Hmm? Esse cheiro... Eu conheço esse cheiro!"],
		["xui", "É a vida de Arashi! A oferenda daquela noite, a que as Casas nos prometeram! Está DENTRO de você, ferreiro!"],
		["xui", "Era para ser NOSSA. Devolva, ou eu arranco junto com o seu coração!"],
		["ren", "(A Ira de Baku ficou na marca... e agora ela bebe a fome dele também. Está transbordando!)"],
		["luke", "Auuu... Au!"],
	],
	"carmesim_desperta_2": [
		["ren", "Essa vida não é sua, nem minha. É do meu povo. E ela está com raiva, Gula."],
		["ren", "Vou te devorar por inteiro."],
	],
	"dica_baku": [
		["tetsu", "(A voz do mestre, ao longe) A Ira salta e desce com golpes pesados... e então respira."],
		["tetsu", "Role quando ele cair do alto. Só o golpeie enquanto ele ofega, filho. Não antes."],
	],
	"dica_xui": [
		["tetsu", "(A voz do mestre, ao longe) O vapor da Gula é lento: role por dentro dele ou apare no tempo certo."],
		["tetsu", "Quando ele saltar com a barriga, pule a onda. Depois ele arqueja: é a sua hora."],
	],
	"segredo_nevoa": [
		["ren", "A Bocarra de Jade engoliu a névoa... e atrás dela dormia uma lasca de aço consagrado."],
	],
	"segredo_selo": [
		["ren", "O selo carmesim cedeu ao meu sangue. Que poder é este, que abre o que nem a fúria abria?"],
	],
	"tetsu_refugio": [
		["tetsu", "Olhe à sua volta, filho. Cada rosto aqui é uma noite que as Sete Casas não tiveram."],
	],
	"tetsu_lenda_1": [
		["tetsu", "Dizem que a Lua Vermelha nasce quando o mundo derrama sangue demais numa só noite."],
		["tetsu", "Naquela noite em Arashi, ela nasceu. E algo dela ficou em você, filho."],
	],
	"tetsu_lenda_2": [
		["tetsu", "Os velhos falam de um senhor num trono de chifres, que um dia reuniu os sete pecados num só corpo."],
		["tetsu", "Chamam-no Senhor dos Sete Pecados. Rezo para que seja só uma lenda... como dizíamos dos selos."],
	],
	"tetsu_lenda_3": [
		["tetsu", "Já reparou como os demônios evitam o cão? Nem a Ira ousou tocá-lo."],
		["tetsu", "Há coisas que a lâmina não explica, filho. O afeto é uma delas."],
	],
	"carmesim_calma_1": [
		["ren", "Ainda não basta... Preciso de mais. Mais sangue. Mais selos."],
		["luke", "Au! Au! Auuu!"],
	],
	"carmesim_calma_2": [
		["ren", "Luke... a sua luz, outra vez. Eu quase me perdi naquela escuridão vermelha."],
		["ren", "Esse poder nasceu na noite da Lua Vermelha. Se eu não o dominar, ele me dominará."],
		["ren", "Fica ao meu lado, amigo. Enquanto eu ouvir você latir, sempre vou voltar."],
	],
	"segredo": [
		["ren", "Uma câmara oculta... e uma lasca de aço consagrado, ainda morna."],
	],
}

# Prisioneiros libertados: a história contada jogando. Cada terra prende o povo do jeito do seu pecado.
# (v0.43) o que cada vitória traz para o Refúgio: [objeto, x, altura, frase]
const CONQUISTADO := {
	"baku": ["torii", 1840, 250, "Um torii do Vale. As crianças passam por baixo correndo; dizem que dá coragem."],
	"xui": ["mesa", 2320, 112, "A mesa de Xui. Agora quem serve come primeiro."],
	"wu": ["sino_grande", 2800, 190, "O sino do Mosteiro. Toca ao amanhecer, e ninguém mais acorda com medo."],
	"kairen": ["caixas_porto", 3280, 150, "O tesouro de Kairen virou farinha, remédio e pregos."],
	"mei": ["espelho", 3760, 200, "Um espelho da Cidade das Lâminas. Ele só mostra quem está na frente. Demorou para acreditarem."],
	"shuyin": ["lanterna_desejo", 4240, 210, "A lanterna de Zafir. Sem encanto, é só uma luz bonita. É o bastante."],
	"seiran": ["estandarte", 4720, 240, "O estandarte da Lua Roxa, costurado de novo. Virou a bandeira da escola."],
}
# o que os moradores dizem das escolhas do jogador: [condição, frase]; o primeiro ainda não dito
const COMENTARIOS := [
	["finais:3", "Contam que você espera o demônio cair e corta uma vez só. As crianças brincam disso com gravetos."],
	["fraq:3", "Você usa o poder de um contra o outro. Meu avô diria: ferreiro esperto deixa o metal brigar com o metal."],
	["fam:brasa", "Suas coisas cheiram a brasa. A gente sente você chegando antes de ver."],
	["fam:escudo", "Todo esse aço em cima de você... e ainda assim é você quem protege a gente."],
	["fam:vento", "Um menino jurou que viu você correr no ar. Eu mandei ele dormir. Era verdade?"],
	["fam:sino", "Quando você passa, os sinos do acampamento respondem sozinhos."],
	["fam:espelho", "Ontem vi dois de você atravessando a ponte. Não me explique. Prefiro não saber."],
	["item:omamori", "Esse omamori vermelho era da minha mãe. Fica melhor em você."],
	["item:coroa_pontas", "Usa a coroa daquele monarca? Então que ela machuque quem merece."],
	["quedas:15", "Você já caiu tantas vezes que a terra devia saber o seu nome. E olha você aí, de pé."],
	["venc:4", "Quatro demônios. Eu parei de contar os dias e comecei a contar as noites em que dormi."],
	["venc:2", "Dois selos dormindo... Ontem alguém cantou aqui. Fazia um ano que ninguém cantava."],
	["venc:1", "Falam do seu cachorro mais do que de você, sabia? Não fique bravo."],
]
const RESGATE := {
	"torii": {
		"grito": "Os soldados das Sete Casas nos prenderam aqui para a Ira!",
		"falas": [
			"Íamos ser executados por gritar de fome diante dos soldados. Você nos deu outra noite de vida.",
			"Meu irmão foi levado para outra jaula deste Vale. Se você o vir... diga a ele que eu esperei.",
			"A Ira deles era maior que a nossa culpa. Obrigado, ferreiro.",
		],
	},
	"palacio": {
		"grito": "Trancados na despensa... sentindo o cheiro do banquete!",
		"falas": [
			"Servíamos banquetes de olhos baixos. Nunca provamos uma migalha.",
			"Ele comia enquanto nossos filhos choravam lá fora. Agora divido o pão com eles.",
			"Guardei este bolinho de arroz do banquete... é para o seu cão.",
		],
	},
	"mosteiro": {
		"grito": "Os monges nos trancaram para a reza eterna!",
		"falas": [
			"Eu varria este pátio. Um dia parei e não consegui mais levantar a vassoura. Tu me acordaste.",
			"Os sinos tocavam ao amanhecer. Faz três luas que ninguém amanhece aqui.",
			"Obrigado, ferreiro. Vou descer a montanha antes que a névoa me alcance de novo.",
		],
	},
	"porto": {
		"grito": "Nos acorrentaram como carga, para pagar dívidas que nunca fizemos!",
		"falas": [
			"Devíamos uma moeda e pagamos com a rede, o barco e a casa. Agora tenho só as mãos... e você as salvou.",
			"O senhor do porto contava as nossas mãos como contava moedas.",
			"Vou pescar de novo, ferreiro. Desta vez, para os meus filhos.",
		],
	},
	"cerco": {
		"grito": "Os soldados nos amarraram para levar como exemplo!",
		"falas": [
			"Eu vi o mestre Tetsu enfrentar dez soldados no portão. Nunca vi um velho tão valente.",
			"Queimaram a minha casa pela segunda vez. Mas ainda tenho as mãos, e ainda tenho o Refúgio.",
			"Tu voltaste por nós, ferreiro. Ninguém nunca voltou por nós.",
		],
	},
	"zafir": {
		"grito": "Nos trancaram aqui até esquecermos as nossas casas!",
		"falas": [
			"Eu dançava noite e dia e nem lembrava o nome dos meus filhos. A fumaça tirou tudo de mim, menos as pernas.",
			"Lembrei agora: tenho uma casa nas montanhas. Vou voltar a pé, se for preciso.",
			"A minha mãe tecia seda para o palácio. Nunca vestiu uma peça do que fez.",
		],
	},
	"luaroxa": {
		"grito": "Carregamos as pedras da corte e depois nos trancaram aqui!",
		"falas": [
			"Subi esta escadaria mil vezes com uma pedra nas costas. Hoje desço sem nada, e sou livre.",
			"O meu nome está gravado debaixo de uma pedra do trono. Agora alguém vai ler.",
			"Nunca olhei a lua de frente. Os guardas não deixavam. É bonita, sabias?",
		],
	},
	"laminas": {
		"grito": "Nos trancaram diante dos espelhos até esquecermos os nossos rostos!",
		"falas": [
			"Passei tanto tempo olhando o espelho que esqueci de olhar para os meus filhos.",
			"Agora quero ver um rosto de verdade. O seu serve, ferreiro.",
			"Obrigada. Vou contar a todos que o vidro do selo foi feito por nós.",
		],
	},
}
