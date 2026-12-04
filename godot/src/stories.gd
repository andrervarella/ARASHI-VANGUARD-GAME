extends RefCounted
# Histórias em quadros (storyboard). O texto só avança quando o jogador toca.
# "video": se existir res://assets/video/<id>.ogv, ele toca no lugar do quadro
# (vaga para as cutscenes do Higgsfield; a legenda continua por código).
# Linguagem épica (DEC-019, DEC-020): nada de gíria.

const S := {
	"abertura": {
		"musica": "abertura",
		"quadros": [
			{"img": "mapa", "txt": "Houve um tempo em que as trevas cobriram as Sete Terras.", "texto_tela": true},
			{"img": "ritual", "txt": "Do coração corrompido dos homens nasceu uma maldição. E da maldição nasceram demônios.", "texto_tela": true},
			{"img": "demonios", "txt": "Eram sete. Cada um trazia na carne um pecado do povo:\nIra, Gula, Preguiça, Avareza, Inveja, Luxúria e Soberba.", "texto_tela": true},
			{"img": "selos_forjados", "alt": "forja", "txt": "Então os povos se uniram. Sacerdotes ergueram torii e cordas sagradas, ferreiros forjaram correntes de aço consagrado..."},
			{"img": "torii", "txt": "...e sete selos aprisionaram os sete demônios, cada um numa região do mundo. Por gerações, houve paz."},
			{"img": "seita", "alt": "familias", "txt": "Mas o poder dos selos despertou outra fome. Os mais ricos, os senhores que governavam as Sete Casas, formaram uma seita secreta."},
			{"img": "ritual", "txt": "Descobriram que, sacrificando vidas diante dos selos, bebiam a energia vital dos sacrificados: juventude, sorte, sucesso... poder."},
			{"img": "riqueza", "txt": "Quanto mais vidas ofereciam, mais ricos e temidos ficavam. E maior se tornava a sua fome."},
			{"img": "dominio", "txt": "A energia roubada lhes deu algo ainda pior: domínio sobre as mentes. O povo obedecia de olhos baixos, sem saber por quê, como se a vontade lhe tivesse sido arrancada."},
			{"img": "humildes", "txt": "Em noites sem lua, os humildes desapareciam. O povo chamava aquilo de lenda, contada à beira do fogo para assustar as crianças.\nNão era lenda."},
			{"img": "shin_sombra", "txt": "E nas trevas, acima de todos, alguém observava. Alguém mais antigo que os selos... com as marcas deles gravadas no próprio peito."},
			{"img": "aldeia", "txt": "Na cidade de Arashi, ao pé das montanhas, vivia Ren, ferreiro. Seu pai lançara as fundações da grande muralha e forjara as engrenagens dos portões."},
			{"img": "lua_vermelha", "txt": "Até que, numa noite de Lua Vermelha, a ganância das Casas não conheceu limite: decidiram oferecer ao selo da Ira uma cidade inteira.", "video": "abertura"},
			{"img": "portao_trancado", "txt": "Os portões foram fechados. Soldados arrastaram o povo para a praça, e em cada testa traçaram a marca do sacrifício."},
			{"img": "luke_grades", "alt": "portao_eixo", "txt": "Ren também foi levado. Mas, naquela noite, um pequeno cão sem dono não parou de latir junto às grades..."},
		],
	},
	"cicatriz": {
		"musica": "titulo",
		"quadros": [
			{"img": "fuga", "txt": "Enquanto Ren enfrentava a Ira, o povo de Arashi fugia pelos portões abertos, rumo às montanhas."},
			{"img": "baku2", "txt": "Ren tombou ferido. A lâmina de Baku deixou em seu rosto uma marca que arde como brasa e não se apaga."},
			{"img": "lua", "txt": "Mas o pingente do pequeno cão brilhou com uma luz antiga. A Ira recuou para as trevas antes que o sol nascesse, e a cidade não foi tomada."},
			{"img": "selos_rompidos", "alt": "lua_vermelha", "txt": "O sacrifício interrompido rompeu o equilíbrio dos selos. Naquela mesma noite, os sete demônios se libertaram e tomaram as Sete Terras."},
			{"img": "ren_luke_estrada", "txt": "E as Sete Casas, para esconder o próprio crime, apontaram um único culpado: Ren Arashi."},
			{"img": "ren_luke", "txt": "Para salvar o seu povo, ele libertou sete demônios. Agora, ao lado de Luke, há de caçar cada um."},
		],
	},
	"vila_chegada": {
		"musica": "vila",
		"quadros": [
			{"img": "refugio", "txt": "Nas montanhas, os sobreviventes de Arashi ergueram um refúgio entre os pinheiros."},
			{"img": "tetsu_forja", "alt": "pobres", "txt": "Ali vive Tetsu, um velho mestre ferreiro. Dizem que ele conhece os selos melhor do que qualquer sacerdote... e que guarda segredos que nunca contou."},
		],
	},
	"dois_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "xui", "txt": "Dois demônios tombaram. Dois fragmentos de selo voltaram a dormir. Mas as cicatrizes de Ren começam a se espalhar."},
			{"img": "forma_carmesim", "alt": "baku", "txt": "Nas noites mais escuras, algo dentro dele anseia por sair. Algo vermelho como a lua daquela noite: a Forma Carmesim."},
			{"img": "portao", "txt": "E só uma presença consegue trazê-lo de volta: o pequeno cão do pingente de jade."},
			{"img": "ren_vs_shin", "txt": "E no fim do caminho, sob a mesma lua, alguém o espera. Alguém que um dia também carregou os sete pecados no peito."},
			{"img": "mapa", "txt": "Dois caminhos se abrem no mapa: o Mosteiro de Wu, na montanha, e o Porto de Qinglong, no mar."},
		],
	},
	"quatro_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "wu", "txt": "A Preguiça adormeceu de novo no seu sino. A Avareza largou, enfim, as mãos que roubou."},
			{"img": "kairen", "txt": "E nos dois selos, a mesma verdade: aço de ferreiro, sino de fundidor, corda de cordoeiro. Os selos nunca foram das Casas."},
			{"img": "familias", "txt": "As Sete Casas também sabem contar. Quatro fragmentos voltaram a dormir... e o ferreiro que os devolve conhece o segredo delas."},
			{"img": "cerco", "alt": "pobres", "txt": "Na volta, sobre o Refúgio, sobe uma fumaça que não é de forja."},
		],
	},
	"luto": {
		"musica": "memoria",
		"quadros": [
			{"img": "tetsu_morte", "alt": "ren_luke", "txt": "O mestre Tetsu caiu na frente do cão, como um escudo velho que ainda sabia o seu ofício."},
			{"img": "tumulo", "alt": "ren_luke_estrada", "txt": "Ao amanhecer, Ren cravou o martelo do mestre sobre as pedras e amarrou nele um pedaço da faixa vermelha."},
			{"img": "reconstrucao", "alt": "refugio", "txt": "Os sobreviventes reconstruíram o Refúgio com o que sobrou. E repetiam o que Tetsu revelou: os selos foram feitos pelo povo."},
			{"img": "lua", "txt": "Ren já não carrega a culpa. Carrega uma herança. A Cidade das Lâminas, terra da Inveja, o espera."},
		],
	},
	"cinco_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "mei", "txt": "Os espelhos da Cidade das Lâminas se partiram. A Inveja voltou a dormir no vidro que cem mãos poliram."},
			{"img": "marcas_ren", "alt": "ren_luke", "txt": "Mas cada selo devolvido deixa uma marca no peito de Ren. Já são cinco. E elas ardem."},
		],
	},
	# v0.19: depois de Shuyin e de Seiran (quando não caem no marco de 6 ou 7 demônios)
	"pos_shuyin": {
		"musica": "vila",
		"quadros": [
			{"img": "shuyin", "txt": "As lanternas de Zafir se apagaram. Pela primeira vez em anos, o povo da cidade-miragem lembrou o caminho de casa."},
			{"img": "shin_trono", "alt": "shin_sombra", "txt": "Numa fortaleza distante, alguém observava num espelho d'água e sorria: mais um pecado arde no peito do ferreiro."},
		],
	},
	"pos_seiran": {
		"musica": "vila",
		"quadros": [
			{"img": "seiran", "txt": "A lua roxa desceu do céu e virou só uma lua. Debaixo do trono caído, cem nomes voltaram à luz."},
			{"img": "familias", "txt": "Sem a Soberba para servir, as Sete Casas fugiram para a fortaleza do seu verdadeiro senhor."},
		],
	},
	# docs/13: 6 chefes = esperança. Aliados se reúnem, a vila revive, Ren decide reforjar o selo.
	"seis_chefes": {
		"musica": "vila",
		"quadros": [
			{"img": "aliados_selos", "alt": "humildes", "txt": "Seis selos voltaram a dormir. E, um a um, chegaram ao Refúgio os que Ren libertou, cada um com um pedaço da mesma história: o sino, a corrente, o espelho, a seda, a pedra."},
			{"img": "esperanca", "txt": "Os selos foram feitos por eles. Diante do túmulo do mestre, Ren tomou o martelo de Tetsu nas mãos. Não para destruir: para dar forma."},
			{"img": "forja", "alt": "refugio", "txt": "Se o povo forjou os selos, o povo pode reforjá-los. A forja do Refúgio voltou a acender."},
		],
	},
	# 7 demônios: a fortaleza de Shin-Oni aguarda (fim da demonstração por enquanto)
	"sete_chefes": {
		"musica": "memoria",
		"quadros": [
			{"img": "sete_marcas", "alt": "demonios", "txt": "Ira, Gula, Preguiça, Avareza, Inveja, Luxúria e Soberba. Os sete voltaram a dormir... dentro do peito de um único homem."},
			{"img": "fortaleza", "txt": "No horizonte, sob a lua vermelha, a fortaleza de Shin-Oni acendeu as sete torres. Ele sabe. E espera."},
			{"img": "shin_sombra", "txt": "\"Eu também abri um portão um dia\", sussurrou a voz. \"Vem, ferreiro. Vem ver o que te tornas.\""},
		],
	},
	# v0.20: a revelação (docs/13) — depois de vencer Shin-Oni
	"revelacao": {
		"musica": "memoria",
		"quadros": [
			{"img": "revelacao", "alt": "shin_sombra", "txt": "A forma do demônio rachou como ferro velho na têmpera. Por dentro, havia um homem: mãos queimadas de forja... e no rosto, a mesma cicatriz de Ren."},
			{"img": "shin_memoria", "alt": "portao_eixo", "txt": "Séculos atrás, outro ferreiro abriu outro portão para salvar o seu povo. Ao seu lado, um pequeno cão com um pingente de jade. Ele prendeu os sete pecados no próprio peito... e as Casas o acorrentaram ao trono."},
			{"img": "escolha", "alt": "fortaleza", "txt": "Agora o trono está vazio. E as Sete Casas esperam um novo senhor."},
		],
	},
	"final_bom": {
		"musica": "vila",
		"quadros": [
			{"img": "bom_reforja", "alt": "forja", "txt": "Na bigorna, com os aliados, Ren martelou os sete fragmentos até virarem um só selo. Cada pecado saiu do seu peito como uma brasa que se apaga. O selo voltou ao povo que o fez."},
			{"img": "bom_portao", "alt": "pobres", "txt": "Ao amanhecer, a cicatriz tinha sumido. E o portão de Arashi voltou a ser só um portão."},
			{"img": "dominio", "txt": "Sem demônios a servir, as Sete Casas perderam o domínio sobre as mentes. O povo olhou para cima pela primeira vez."},
			{"img": "bom_epilogo", "alt": "esperanca", "txt": "Ren voltou à forja. O túmulo do mestre Tetsu floresceu. E Luke dormia ao sol, como qualquer cão."},
			{"img": "mapa", "txt": "FIM\nObrigado por jogar ARASHI VANGUARD.", "titulo": true},
		],
	},
	"final_ruim": {
		"musica": "memoria",
		"quadros": [
			{"img": "ruim_trono", "alt": "shin_sombra", "txt": "Ren sentou-se no trono: \"com este poder, ninguém mais será sacrificado\". A máscara se fechou sobre o seu rosto. As Sete Casas se ajoelharam... e sorriram."},
			{"img": "ruim_luke", "alt": "lua_vermelha", "txt": "Luke latiu uma vez. Depois outra. Ninguém respondeu. O pingente de jade se apagou."},
			{"img": "ruim_ciclo", "alt": "portao_trancado", "txt": "Anos depois, sob outra lua vermelha, outra cidade foi oferecida a um selo. E um jovem ferreiro olhou para o portão."},
			{"img": "mapa", "txt": "FIM — final sombrio\nO ciclo continua. Existe outro caminho...", "titulo": true},
		],
	},
}
