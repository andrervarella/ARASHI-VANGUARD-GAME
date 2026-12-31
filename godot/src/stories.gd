extends RefCounted
# Histórias em quadros (storyboard). O texto só avança quando o jogador toca.
# "video": se existir res://assets/video/<id>.ogv, ele toca no lugar do quadro
# (vaga para as cutscenes do Higgsfield; a legenda continua por código).
# Linguagem épica (DEC-019, DEC-020): nada de gíria.

const S := {
	# (v0.26) cutscene de entrada (Flow/Veo, 10 s): só vídeo, sem narração; ao terminar segue para a abertura
	"intro": {
		"musica": "silencio",
		"quadros": [
			{"video": "intro", "img": "intro_heroi", "txt": "", "so_video": true, "dur": 3.0},
		],
	},
	"abertura": {
		"musica": "abertura",
		"jogo": [11, 12, 13, 14],   # (v0.43) ação antes de texto: a lenda dos selos passou para a boca do Tetsu ("lenda")
		"demo": [1, 2, 11, 12, 13, 14],   # (v0.31) na demo: só o essencial (~1 min até jogar)
		"quadros": [
			{"img": "mapa", "txt": "Houve um tempo em que as trevas cobriram as Sete Terras."},
			{"img": "nasce_maldicao", "alt": "ritual", "txt": "Do coração corrompido dos homens nasceu uma maldição. E da maldição nasceram demônios."},
			{"img": "sete_silhuetas", "txt": "Eram sete. Cada um trazia na carne um pecado: Ira, Gula, Preguiça, Avareza, Inveja, Luxúria e Soberba."},
			{"img": "selos_forjados", "alt": "forja", "txt": "Então os povos se uniram. Sacerdotes ergueram torii e cordas sagradas. Ferreiros forjaram correntes de aço consagrado."},
			{"img": "selos_adormecidos", "alt": "torii", "txt": "E sete selos aprisionaram os sete demônios, cada um numa região do mundo. Por gerações, houve paz."},
			{"img": "seita", "alt": "familias", "txt": "Mas o poder dos selos despertou outra fome. Os senhores das Sete Casas formaram uma seita secreta."},
			{"img": "ritual", "txt": "Sacrificando vidas diante dos selos, eles bebiam a força dos sacrificados: juventude, sorte, poder."},
			{"img": "riqueza", "txt": "Quanto mais vidas ofereciam, mais ricos ficavam. E maior se tornava a sua fome."},
			{"img": "dominio", "txt": "A energia roubada lhes deu domínio sobre as mentes. O povo obedecia de olhos baixos, sem saber por quê."},
			{"img": "humildes", "txt": "Em noites sem lua, os humildes desapareciam. O povo chamava aquilo de lenda. Não era lenda."},
			{"img": "shin_sombra", "txt": "E nas trevas, acima de todos, alguém observava. Alguém que um dia foi homem, com as marcas dos sete gravadas no peito."},
			{"img": "aldeia", "txt": "Na cidade de Arashi, ao pé das montanhas, vivia Ren, o ferreiro. Seu pai forjou as engrenagens dos portões."},
			{"img": "lua_vermelha", "txt": "Até que, numa noite de Lua Vermelha, as Casas decidiram oferecer ao selo da Ira uma cidade inteira.", "video": "abertura"},
			{"img": "portao_trancado", "txt": "Os portões foram fechados. O povo foi arrastado para a praça e marcado na testa para o sacrifício."},
			{"img": "luke_grades", "alt": "portao_eixo", "txt": "Ren também foi levado. Mas, naquela noite, um pequeno cão sem dono não parou de latir junto às grades."},
		],
	},
	"cicatriz": {
		"musica": "titulo",
		"demo": [1, 3, 4, 5],
		"quadros": [
			{"img": "fuga", "txt": "Enquanto Ren enfrentava a Ira, o povo de Arashi fugia rumo às montanhas."},
			{"img": "ren_caido", "alt": "baku2", "txt": "Ren caiu ferido. A lâmina de Baku deixou em seu rosto uma marca que arde como brasa."},
			{"img": "pingente_luz", "txt": "Mas o pingente do pequeno cão brilhou com uma luz antiga. A Ira recuou para as trevas, e a cidade não foi tomada."},
			{"img": "selos_rompidos", "alt": "lua_vermelha", "txt": "O sacrifício interrompido rompeu o equilíbrio dos selos. Naquela noite, os sete demônios se libertaram."},
			{"img": "ren_luke_estrada", "txt": "E as Sete Casas, para esconder o próprio crime, apontaram um único culpado: Ren Arashi."},
			{"img": "ren_luke_juntos", "alt": "ren_luke", "txt": "Para salvar o seu povo, ele libertou sete demônios. Agora, ao lado de Luke, vai caçar cada um deles."},
		],
	},
	"vila_chegada": {
		"musica": "vila",
		"quadros": [
			{"img": "refugio", "txt": "Nas montanhas, os sobreviventes de Arashi ergueram um refúgio entre os pinheiros."},
			{"img": "tetsu_forja", "alt": "pobres", "txt": "Ali vive Tetsu, um velho mestre ferreiro. Dizem que ele conhece os selos como ninguém, e que guarda segredos."},
		],
	},
	# (v0.43) a lenda dos sete selos, contada na forja do Tetsu: mesmas pinturas e mesma narração da abertura
	"lenda": {"musica": "abertura", "usa": "abertura", "jogo": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]},
	"dois_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "dois_selos", "alt": "xui", "txt": "Dois demônios caíram. Dois selos voltaram a dormir. Mas as cicatrizes de Ren se espalham."},
			{"img": "forma_carmesim", "alt": "baku", "txt": "Nas noites mais escuras, algo dentro dele quer sair. Algo vermelho como aquela lua: a Forma Carmesim."},
			{"img": "luke_traz_de_volta", "alt": "portao", "txt": "E só uma presença consegue trazê-lo de volta: o pequeno cão do pingente."},
			{"img": "ren_vs_shin", "txt": "No fim do caminho, sob a mesma lua, alguém o espera. Alguém que um dia também carregou os sete pecados no peito."},
			{"img": "mapa", "txt": "Dois caminhos se abrem: o Mosteiro de Wu, na montanha, e o Porto de Qinglong, no mar."},
		],
	},
	"quatro_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "selo_preguica", "alt": "wu", "txt": "A Preguiça adormeceu de novo no seu sino. A Avareza largou, enfim, as mãos que roubou."},
			{"img": "selo_avareza", "alt": "kairen", "txt": "E em cada selo, a mesma verdade: aço de ferreiro, sino de fundidor, corda de cordoeiro. Os selos nunca foram das Casas."},
			{"img": "seita", "alt": "familias", "txt": "As Sete Casas também sabem contar. E o ferreiro que devolve os selos conhece o segredo delas."},
			{"img": "cerco", "alt": "pobres", "txt": "Na volta, sobre o Refúgio, sobe uma fumaça que não é de forja."},
		],
	},
	"luto": {
		"musica": "memoria",
		"quadros": [
			{"img": "tetsu_morte", "alt": "ren_luke", "txt": "O mestre Tetsu caiu na frente do cão, como um escudo velho que ainda sabia o seu ofício."},
			{"img": "tumulo", "alt": "ren_luke_estrada", "txt": "Ao amanhecer, Ren cravou o martelo do mestre sobre as pedras e amarrou nele a faixa vermelha."},
			{"img": "reconstrucao", "alt": "refugio", "txt": "Os sobreviventes reconstruíram o Refúgio. E repetiam o que Tetsu revelou: os selos foram feitos pelo povo."},
			{"img": "heranca_ren", "alt": "lua", "txt": "Ren já não carrega a culpa. Carrega uma herança. E três terras ainda esperam por ele."},
		],
	},
	"cinco_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "selo_inveja", "alt": "mei", "txt": "Os espelhos da Cidade das Lâminas se partiram. A Inveja voltou a dormir no vidro que cem mãos poliram."},
			{"img": "marcas_ren", "alt": "ren_luke", "txt": "Mas cada selo devolvido deixa uma marca no peito de Ren. Já são cinco. E elas ardem."},
		],
	},
	# v0.19: depois de Shuyin e de Seiran (quando não caem no marco de 6 ou 7 demônios)
	"pos_shuyin": {
		"musica": "vila",
		"quadros": [
			{"img": "selo_luxuria", "alt": "shuyin", "txt": "As lanternas de Zafir se apagaram. Pela primeira vez em anos, o povo da cidade-miragem lembrou o caminho de casa."},
			{"img": "shin_trono", "alt": "shin_sombra", "txt": "Numa fortaleza distante, alguém olhava num espelho d'água e sorria: mais um pecado arde no peito do ferreiro."},
		],
	},
	"pos_seiran": {
		"musica": "vila",
		"quadros": [
			{"img": "selo_soberba", "alt": "seiran", "txt": "A lua roxa desceu do céu e virou só uma lua. Debaixo do trono caído, cem nomes voltaram à luz."},
			{"img": "casas_fogem", "alt": "familias", "txt": "Sem a Soberba para servir, as Sete Casas fugiram para a fortaleza do seu verdadeiro senhor."},
		],
	},
	# docs/13: 6 chefes = esperança. Aliados se reúnem, a vila revive, Ren decide reforjar o selo.
	"seis_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "aliados_selos", "alt": "humildes", "txt": "Seis selos voltaram a dormir. Um a um, os libertados chegaram ao Refúgio, cada um com um pedaço da mesma história."},
			{"img": "esperanca", "txt": "Diante do túmulo do mestre, Ren tomou o martelo de Tetsu nas mãos. Não para destruir. Para dar forma."},
			{"img": "forja_refugio", "alt": "forja", "txt": "Se o povo forjou os selos, o povo pode reforjá-los. A forja do Refúgio voltou a acender."},
		],
	},
	# 7 demônios: a fortaleza de Shin-Oni aguarda (fim da demonstração por enquanto)
	"sete_chefes": {
		"musica": "memoria",
		"quadros": [
			{"img": "sete_marcas", "alt": "demonios", "txt": "Ira, Gula, Preguiça, Avareza, Inveja, Luxúria e Soberba. Os sete voltaram a dormir, dentro do peito de um único homem."},
			{"img": "fortaleza", "txt": "No horizonte, sob a lua vermelha, a fortaleza de Shin-Oni acendeu as sete torres. Ele sabe. E espera."},
			{"img": "shin_sombra", "txt": "\"Eu também abri um portão um dia\", sussurrou a voz. \"Vem, ferreiro. Vem ver no que você vai se transformar.\""},
		],
	},
	# v0.20: a revelação (docs/13) — depois de vencer Shin-Oni
	"revelacao": {
		"musica": "memoria",
		"quadros": [
			{"img": "revelacao", "alt": "shin_sombra", "txt": "A forma do demônio rachou como ferro velho na têmpera. Por dentro, havia um homem: mãos queimadas de forja e, no rosto, a mesma cicatriz de Ren."},
			{"img": "shin_memoria", "alt": "portao_eixo", "txt": "Séculos atrás, outro ferreiro abriu outro portão para salvar o seu povo, com um cão ao seu lado. Ele prendeu os sete pecados no próprio peito, e as Casas o acorrentaram ao trono."},
			{"img": "escolha", "alt": "fortaleza", "txt": "Agora o trono está vazio. E as Sete Casas esperam um novo senhor."},
		],
	},
	"final_bom": {
		"musica": "vila",
		"quadros": [
			{"video": "final_bom", "depois": "bom_portao", "img": "bom_reforja", "alt": "forja", "txt": "Na bigorna, com os aliados, Ren martelou os sete fragmentos até virarem um só selo. Cada pecado saiu do seu peito como brasa que se apaga."},
			{"img": "bom_portao", "alt": "pobres", "txt": "Ao amanhecer, a cicatriz tinha sumido. E o portão de Arashi voltou a ser só um portão."},
			{"img": "povo_ergue_olhar", "alt": "dominio", "txt": "Sem demônios para servir, as Sete Casas perderam o domínio sobre as mentes. O povo olhou para cima pela primeira vez."},
			{"img": "bom_epilogo", "alt": "esperanca", "txt": "Ren voltou à forja. O túmulo do mestre Tetsu floresceu. E Luke dormia ao sol, como qualquer cão."},
			{"img": "mapa_paz", "alt": "mapa", "txt": "FIM\nObrigado por jogar ARASHI VANGUARD.", "titulo": true},
		],
	},
	"final_ruim": {
		"musica": "memoria",
		"quadros": [
			{"video": "final_ruim", "depois": "ruim_luke", "img": "ruim_trono", "alt": "shin_sombra", "txt": "Ren se sentou no trono. \"Com este poder, ninguém mais será sacrificado.\" A máscara se fechou sobre o seu rosto. As Sete Casas se ajoelharam, e sorriram."},
			{"img": "ruim_luke", "alt": "lua_vermelha", "txt": "Luke latiu uma vez. Depois outra. Ninguém respondeu. O pingente se apagou."},
			{"img": "ruim_ciclo", "alt": "portao_trancado", "txt": "Anos depois, sob outra lua vermelha, outra cidade foi oferecida a um selo. E um jovem ferreiro olhou para o portão."},
			{"img": "mapa", "txt": "FIM — final sombrio\nO ciclo continua. Existe outro caminho...", "titulo": true},
		],
	},
}
