# REGISTRO DE DECISÕES APROVADAS

Uma entrada por decisão relevante. Não apague: marque como substituída. Ideias em estudo não são decisões.

## DEC-001 — Autorização permanente de commit e push na branch de trabalho
- Data: 2026-11-15 · Estado: **proposta** (vira aprovada quando o dono confirmar)
- Decisão: as IAs podem fazer commit e push na branch `dev` sem pedir a cada vez. Merge na `main`, gastos e publicação continuam pedindo autorização do dono.
- Aprovada por: não confirmada · Substitui: nenhuma

## DEC-002 — Método Prompt Mestre Universal V4.3 adotado
- Data: 2026-11-15 · Estado: aprovada (padrão do dono, registrado em conversa anterior)
- Decisão: seguir `andrervarella/PROMPT-MESTRE-CRIACAO-DE-GAMES-GAMES` (V4.3). **Revezamento** entre IAs, uma por vez, na branch `dev`; merge na `main` só nos portões (V, 1, 2, 3) com o "ok" do dono. Tarefa → FAZER → REVISAR (outro agente) → TESTAR → FECHADA; um commit por tarefa com o ID.
- Observação: até 15/11 o protótipo foi feito **sem seguir o método** (ver DEC-010).

## DEC-003 — Designs oficiais
- Data: 2026-11-15 · Estado: aprovada pelo dono
- Ren oficial = prancha "Ren Arashi — O Guerreiro Errante" (manto preto, katana, máscara oni): `assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png`. Luke oficial = ficha de pré-produção (`Luke_ficha_conceitual_original.png`). O design "Ren árabe" (pôster e `recortes-referencia/ren/`) está **superado**.
- Luke (AGENTS.md): cão pequeno branco com manchas castanhas e olhos azuis.

## DEC-004 — Rosto do Ren e fotos
- Data: 2026-11-15 · Estado: aprovada
- Ren é inspirado no dono (barba cheia, porte forte), com **cabelo um pouco mais comprido** que nas fotos. Fotos do dono e de Luke **não** entram no repositório público.

## DEC-005 — Ajustes narrativos
- Data: 2026-11-15 · Estado: aprovada pelo dono
- Seis ajustes em `docs/02_HISTORIA_E_UNIVERSO.md` ("Ajustes narrativos aprovados"): culpa real do Ren; selos com marcas de ofício; final com reforja do selo; aliado-descendente por mundo; mistério leve de Luke; escolha final jogável. Detalhes marcados "a definir" seguem abertos.

## DEC-006 — Plataforma e publicação do teste
- Data: 2026-11-15 · Estado: aprovada na prática (dono joga o link)
- Godot **4.4.1**, GL Compatibility, **export Web sem threads**, jogado no navegador do celular (Android), paisagem. Link jogável de teste: https://arashi-vanguard-prototipo.vercel.app (projeto Vercel `arashi-vanguard-prototipo`, deploy de produção a partir da branch `web-build`, que só guarda artefatos). Passos em `tools/README.md`.

## DEC-007 — Controles de toque
- Data: 2026-11-15 · Estado: **aprovada** (dono jogou a v7)
- Direcional único deslizante à esquerda; PULAR e ATACAR à direita; centro limpo; folga à direita; arte de HUD a finalizar. Detalhes em `docs/CONTROLES_E_CONVENCOES.md`. Substitui o esquema de botões separados (v4–v6).

## DEC-008 — Agachar e andar agachado
- Data: 2026-11-15 · Estado: **aprovada**. Mecânica e túnel de teste em `docs/CONTROLES_E_CONVENCOES.md`.

## DEC-009 — Botão de magia/poder e combos
- Data: 2026-11-15 · Estado: **pedido do dono, a especificar** (não é decisão de design ainda).
- O dono quer um botão de magia/poder para o Ren e combos. Fora do link atual. Especificar (T-008) antes de implementar.

## DEC-010 — Desvio declarado: Ren e Luke desenhados por código no protótipo
- Data: 2026-11-15 · Estado: **desvio; decisão do dono pendente**
- O protótipo v1–v7 desenha Ren, Luke, bonecos e cenário por código. O método (regra 3) **proíbe**, inclusive como placeholder. O dono aprovou a **dinâmica**, sabendo que a arte é provisória, mas ainda não decidiu se mantém até o lote-piloto ou troca já por imagens aprovadas. Cores do Luke estão erradas (bege com coleira; o oficial é branco com manchas castanhas e olhos azuis). **Substituir antes do Portão 1** (T-005).

## DEC-011 — Divisão de trabalho e modelos
- Data: 2026-11-15 · Estado: aprovada (padrão do dono)
- Conceito, história e especificação: Claude no modelo mais forte (Fable). Execução/código: Sonnet. Sprites e imagens: ChatGPT/Codex com PixelLab. Cutscenes, música e vídeos: Fenaky. Revisão: outro agente que não escreveu. Nenhuma IA troca o próprio modelo; o dono troca no seletor.
- Gastos (PixelLab, Fenaky, ElevenLabs, Vercel pago) **sempre** pedem estimativa e autorização antes.

## DEC-012 — Método geral é obrigatório e consultado antes de criar
- Data: 2026-11-15 · Estado: aprovada pelo dono
- Decisão: quem trabalhar no ARASHI VANGUARD **deve consultar e seguir** as instruções gerais de criação de jogos (`andrervarella/PROMPT-MESTRE-CRIACAO-DE-GAMES-GAMES`, `PROMPT_MESTRE.md` V4.3 e módulos) antes de criar ou alterar qualquer coisa. Registrado em `AGENTS.md`, `CLAUDE.md` e no prompt do Fable. O pedido do dono vale mesmo se o repositório geral mudar de versão: usar a versão mais recente e anotar qual.

## DEC-013 — Chefes com padrão fixo e itens que mudam a luta, sem combinação melhor
- Data: 2026-11-15 · Estado: **princípios aprovados pelo dono**; padrões por chefe e números = rascunho a validar (T-013)
- Decisão: cada chefe tem ciclo de ataque fixo e legível (estilo Mega Man), dificuldade moderada, identidade mecânica própria. Os itens/poderes escolhidos mudam a facilidade de cada chefe, e **nenhuma combinação é a melhor**: a escolha expressa o estilo de jogo. Detalhes e regras de balanceamento em `docs/10_CHEFES_E_BALANCEAMENTO.md`.
- Relação com regras anteriores: complementa "três itens por chefe, escolha única" (`docs/04`); a escolha nunca bloqueia travessia ou final.

## DEC-014 — Acervo no Google Drive + GitHub (método V4.4)
- Data: 2026-11-15 · Estado: **aprovada pelo dono** (regra do método V4.4, `modulos/ACERVO_DRIVE_GITHUB.md`)
- Decisão: arte original, arquivos grandes, sprites de trabalho, áudio, vídeo e ZIPs vão para `GAMES_IA/ARASHI VANGUARD/` no Drive (pastas 00–05). GitHub guarda código, projeto Godot, docs, manifestos e **assets finais de runtime**. Link do Drive não entra no repositório público. Detalhes: `docs/ACERVO_DRIVE.md`.

## DEC-015 — Divisão padrão Drive × GitHub (refinamento da DEC-014)
- Data: 2026-11-15 22:50 · Estado: **aprovada pelo dono** ("vamos deixar padronizado assim")
- **GitHub:** só o que o jogo usa para rodar (sprites finais, cenários, UI, sons/músicas finais otimizados), código, projeto Godot, documentação, decisões, tarefas e manifestos.
- **Drive:** originais e referências aprovadas, rascunhos, versões descartadas, sprites de trabalho, vídeos, músicas-fonte e ZIPs.
- **Não duplicar tudo nos dois.** Exceção: o asset final de runtime fica no GitHub (o jogo não depende do Drive) e sua fonte/original fica no Drive.
- **Manifesto** (`docs/MANIFESTO_ASSETS.md`) é a ponte: ID, versão, status, local no Drive, local no GitHub, hash.
- **Limite do conector Drive (~3,1 MB por envio):** não enviar em partes soltas; enviar cópia **sem perda** (PNG recomprimido ou WebP lossless, pixels conferidos por script) e registrar os dois hashes; ZIP cujo conteúdo já está no acervo não é reenviado.
- **Repositório público:** arte não lançada no GitHub fica visível a qualquer pessoa. Tornar o repo privado é decisão do dono (pendente). Os PNG de referência que já estão em `assets/` **não serão removidos** sem decisão do dono.
- Link do Drive, URLs assinadas e credenciais nunca entram no repositório.

## DEC-016 — História consolidada, abertura e regra de cenas
- Data: 2026-11-16 15:06 · Estado: **aprovada pelo dono** ("Eu aprovo tudo")
- Trama, portão físico/tranca do selo, frase do jogo, ordem das fases (Baku fixo primeiro; seis em ordem livre a partir da Vila), Tetsu, revelação do Shin-Oni, finais, poderes que mudam a roupa, Mei Shian verde, Shin-Oni como nome e "Senhor dos Sete Pecados" como título: `docs/13_HISTORIA_CONSOLIDADA.md`.
- Higgsfield: no máximo 1 cutscene de uma tomada (8–10 s) por fase + 1 no final; resto em cena no jogo (estilo RPG). Áudio PT ou EN; legenda sempre no jogo. Sem voz do dono; sem dublagem por enquanto.
- Imagens enviadas em 16/11 são as oficiais atuais e prevalecem sobre as anteriores em conflito (ajusta a observação 1 de `docs/12`).

## DEC-017 — Proporção adulta para todos os personagens (sprites)
- Data: 2026-11-16 15:29 · Estado: **aprovada pelo dono** (Ren V2 aprovado como base)
- Todos os personagens jogáveis e chefes usam a **proporção da ficha oficial** (adulto: ~7,5–8 cabeças, pernas longas), nunca proporção de boneco/chibi. Exceções naturais da própria ficha: Luke (cão pequeno), Xui (obeso), Shin-Oni e Baku (gigantes).
- Pipeline padrão do sprite: recorte de corpo inteiro da ficha → `image_to_pixelart` fiel (faithful, força ~200, altura ~150 px para o Ren) → `remove_background` → `create_character` v3 com referência de frente (gira para os lados mantendo a proporção) → limpeza de pixels → animações. O modo `pro` a partir de conceito **não** é usado para personagem principal: ele redesenha o corpo e encurtou o Ren (V1 reprovada).
- Ren base V2: personagem PixelLab `036acc6d` (72×156 por quadro). V1 `5e988eef` reprovada (proporção de boneco).

## DEC-018 — Músicas no link Web via build do Vercel (16/11/2026)
- O ambiente da IA não baixa arquivos do PixelLab (rede bloqueada). As músicas ficam na biblioteca PixelLab do dono e o **build do Vercel** (`baixar_musica.sh` na branch `web-build`) as baixa para `/music/` usando a variável **secreta** `MUSIC_URLS` do projeto (os links não vão para o repositório público). O jogo carrega `music/<nome>.mp3` sob demanda (`Game.music`). Para levar as músicas ao repositório/Drive, o dono baixa no site do PixelLab e envia.

## DEC-019 — Mundo das Sete Terras e linguagem épica (16/11/2026)
- Pedido do dono após jogar a v0.2: a trama vale para o **mundo** (Sete Terras, sete selos), Ren mora numa **aldeia**; falas em linguagem épica, sem gíria. Resumo em `docs/13` (cabeçalho). Ren abre o Portão **jogando** (fim do tutorial), não só em cena.
- Também pedidos e feitos: câmera mais próxima (zoom 1,0), **botão DEFESA** com aparo no instante exato, arte de objetos/coletáveis/ícones no PixelLab, fogo do Baku refeito com efeitos do PixelLab (VFX workbench).

## DEC-020 — Prólogo reescrito e poderes como aura + elemento (16/11/2026)
- Pedido do dono após jogar a v0.4. História de abertura: trevas, uma maldição cai sobre a terra; nascem demônios que encarnam os **sete pecados** do povo; os povos se unem e os prendem com **selos em sete regiões**; os governantes (a seita das **Sete Casas**) passam a usar a energia dos selos para enriquecer, sacrificando os humildes. Parecia lenda; não era.
- Na cidade de Ren, a ganância fecha os portões para sacrificar a cidade inteira (população marcada). Ren, cujo pai fez a fundação da muralha e do portão, abre os portões por senso de justiça. A Ira (Baku) vem cobrar o sacrifício; Ren luta e é ferido (luta "impossível" jogável). A luz do **pingente do Luke** repele a Ira naquela noite. Depois o ancião (Tetsu) explica e a jornada começa.
- Luke entra como **cão de rua sem lenço, com pingente** (que se conecta ao final). Ele late e avisa Ren; um soldado tenta sacrificar o cão; Ren o salva vencendo o soldado e, em cena comovente, dá o próprio lenço ao amigo.
- Legendas avançam só por toque. Esquiva = dois toques em DEFESA (rolamento). Poderes **não mudam a cor da roupa**: aura discreta + elemento (Fúria = mão em chamas; Jade = contas de jade orbitando).

## DEC-021 — Chefe final com novo visual (16/11/2026, direção do dono)
- O demônio ruivo de chifres da ficha "BAKU — IRA (Wrathcleaver)" **não é o Baku**: passa a ser a base visual do **chefe final (Shin-Oni, Senhor dos Sete Pecados)**, (ver revisão abaixo: sem máscara). O Baku jogável continua o "General da Fúria" (samurai de máscara oni).
- O pôster com todos os chefes deve ser editado: a figura da frente (parecida demais com o Baku) vira o novo chefe final. Arte final de personagem: precisa de aprovação do dono e do custo antes de gerar (T-019).
- **Revisão (16/11, 22h22):** o dono reprovou a versão com máscara/capacete. O chefe final usa o demônio ruivo da ficha **como ele é, sem máscara e sem capacete** (rosto demoníaco à mostra, chifres, juba vermelha, machado).

## DEC-022 — Plano de game design aprovado (16/11/2026, 22h39)
- O dono aprovou executar o plano da análise "6 conceitos" (doc artefato *ARASHI VANGUARD — Análise de Game Design*).
- **Ruptura** substitui o ki que enchia sozinho; **cansaço** de 1,5 s ao fim da Forma Carmesim; aparo perfeito com sino e pausa no impacto; esquiva perfeita.
- **Fases que ensinam o chefe**: oni saltador no Vale das Torii (pergunta de Baku), servo arremessador no Palácio (ensina a Bocarra de Jade). Arranjos de inimigos feitos à mão e sorteados (2 por fase); chefes nunca variam.
- **Ritmo**: silêncio e impacto antes do chefe na 1ª vez; recomeço rápido sem repetir a conversa; altares de descanso no meio das fases (gravam o ponto e restauram o vigor).
- **Ajuda opcional**: após 3 derrotas no mesmo chefe, lembrança de um conselho do Tetsu; Luke late antes do golpe mais perigoso.
- **Revisitar terras libertadas**: metade das tropas, mais fracas; segredos que pedem poderes (névoa → Jade; selo carmesim → Forma Carmesim), cada um com um fragmento de selo (+1 vida máxima), uma vez só.
- **Textos no tom do mundo**; conversa longa só no refúgio, com lendas do Tetsu ao falar de novo com ele.
- **Trios fixos de itens** por chefe (T-013 parcial).
- **Fora do plano por ora**: fases procedurais, árvore de habilidades, muitos inimigos novos, dublagem, NG+.

## DEC-023 — Direção de arte travada, escopo enxuto e história jogável (16/11/2026, 23h)
- Dono aprovou os itens 1–3 da avaliação franca: **bíblia visual** (`docs/BIBLIA_VISUAL.md`), **escopo enxuto** e **história contada jogando**. Teste com 3 pessoas: **o dono não quer** (removido do plano).
- **Escopo:** sete terras continuam, cada uma = **uma fase curta (5–8 min) + chefe**; **sem mapa grande conectado** (substitui o "Metroidvania compacto"). Revisitar terras libertadas para segredos continua.
- **História jogando:** em cada terra há prisioneiros do pecado daquela terra para libertar (jaulas); os libertos aparecem no Refúgio e cada um tem uma fala. Menos texto no meio da ação.
- **Controles:** andar ou correr pelo direcional (polegar perto do centro anda; na borda corre); suporte a **controle físico** (gamepad Bluetooth/USB) sem mudar o toque.
- **Coerência:** Luke só aparece de lenço (sprite e retrato) depois que Ren o dá; olhos azuis.

## DEC-024 — Abertura da seita e efeitos pelo build (17/11/2026)
- A seita das Sete Casas é formada pelos **mais ricos e pelos líderes**; os sacrifícios dão **energia vital** (juventude, sorte, sucesso, poder) e **domínio psicológico** sobre o povo.
- Efeitos sonoros da biblioteca PixelLab seguem o caminho das músicas (DEC-018): links em variável secreta do Vercel (`SFX_URLS`), baixados no build para `sfx/*.wav` e carregados em tempo real; sem link no repositório.

## DEC-025 — Contato estilo KOF: encostar não fere (17/11/2026)
- Pedido do dono: tocar ou chegar perto de chefe/inimigo não pode causar dano; combate parecido com The King of Fighters.
- Decisão: `contact = 0` em todos; corpos se empurram (caixa de empurrão em `foe.gd::_push_bodies`), sem atravessar. Rolamento e pulo passam. Todo dano vem de golpe com aviso (corte, pisão, toque do espírito, projétil, onda).
- Consequência: aproximar-se do chefe para punir no cansaço fica seguro; o risco é só ler o golpe.

## DEC-026 — Rodada de melhorias aprovada pelo dono (17/11/2026)
- O dono aprovou todas as sugestões (peso no golpe, leitura, comandos, golpes por direção, postura do chefe, flow, vilão cedo, culpa jogável, faro do Luke, pecado no cenário) e pediu: **golpe carregado segurando ATAQUE**, **explicação da transformação amarrada à história** e **efeito mais trabalhado da Bocarra de Jade**.
- **Origem da Forma Carmesim (cânone):** a lâmina de Baku trazia o sacrifício de Arashi; o ritual parou no meio e essa vida roubada entrou em Ren pela ferida (por isso a marca é vermelha como a Lua Vermelha). Cada demônio derrotado deixa um resto na marca ("cinza na forja"). Obedece quando Ren luta com cabeça fria (aparo, esquiva = Ruptura) e o devora quando luta por ódio. "Recipiente" é o nome antigo de quem guarda pecados no corpo — prepara a revelação do Shin-Oni.
- Shin-Oni aparece cedo (silhueta na abertura, sussurro após cada chefe) sem nome; reage ao pingente do Luke (gancho do final).
- Imagens do Shin-Oni no jogo são recortes do pôster aprovado (AV-POSTER-002) até o dono mandar as artes dedicadas (lista enviada no chat).
- Balanço inicial: carregado 2/4 de dano (+onda 2); postura máx. 140; aparo +34; dano na postura quebrada ×1,5 sem acumular com o cansaço.

## DEC-027 — Chute, combos mistos, aldeões no estilo do Ren e barreiras do cenário (17/11/2026)
- Pedido do dono: botão de chute com sequência de 3 e combinações espada/chute; coadjuvantes no mesmo estilo do Ren, com movimento; barreiras que pareçam parte do cenário; vilão só em vulto; transformação com cena de mal-estar e explicação coerente; fogo da Fúria sem mão em chamas.
- Combos: SKS Lâmina Giratória, SSK Chute Ascendente, KKS Investida do Ferreiro, KSK Pisão do Trovão (3 entradas dentro da janela de combo).
- Aldeões: recorte em pixel das fichas do dono → personagem v3 no PixelLab com referência (frente) + perfil importado → andar v3. Recortes em `assets/referencias-aprovadas/aldeoes/pixel/` (públicos, servem de link para o PixelLab).
- Música que reage: só volume (o filtro silenciava a web).
- Cutscenes em vídeo (Higgsfield): **pendente**, anotar para transformação e entrada/derrota de chefes (T-023).

## DEC-028 — Masmorra no lugar do cercado; mecânicas para vídeo curto (17/11/2026)
- Dono pediu que a prisão do Ren fosse uma cela de verdade em outro cenário (masmorra), com o cão salvando-o; e aprovou Duelo do Ferreiro, golpe com retrato, Luke ao resgate, lista de golpes e música por chefe.
- Cutscene em vídeo da masmorra fica para o Higgsfield (T-024).
- Não feito nesta rodada: reduzir o download inicial (~66 MB; o motor sozinho tem 43 MB) e padronizar o pixel dos objetos antigos.

## DEC-029 — Fases 3 e 4: Mosteiro de Wu e Porto de Qinglong (28/11/2026)
- Dono pediu para construir só as duas próximas fases e os dois chefes, para revisar com calma antes de seguir.
- Escolhidas Wu (Preguiça) e Kairen (Avareza) porque já têm arte oficial (fichas AV-FIC-007 e AV-FIC-004 no Drive) e porque, juntas, fecham o gatilho de 4 chefes da história.
- Abertura: depois de Baku e Xui; ordem livre entre as duas.
- Cada fase ensina a pergunta do chefe com uma variante de inimigo (monge do sino; ladrão da mão de jade), como em DEC-022.
- Arte dos chefes: pixel art limpa no estilo do Ren (create_image_pro com a ficha como referência e o sprite do Ren como estilo), não a conversão direta da ficha (granulada, recusada pelo dono).
- O evento dos 4 chefes (ataque à vila, morte do Tetsu) fica para a próxima rodada; a demo termina com uma tela-ponte.
- Regra do dono: antes de pedir imagem nova, conferir Drive e repositório; prompts para o ChatGPT devem dizer o caminho exato do arquivo no repositório.

## DEC-030 — Fases 5 e 6, morte do Tetsu e padrão de arte (28/11/2026)
- Dono aprovou as fases 3 e 4 e pediu o evento dos 4 chefes e mais uma ou duas fases. Feitos: Fase 5 (Cerco do Refúgio, chefe Executor das Sete Casas, morte do Tetsu) e Fase 6 (Cidade das Lâminas, Mei Shian).
- O Executor é humano: não entra em `vencidos` (marca `executor_vencido`), não dá poder nem item; a recompensa é a verdade de Tetsu.
- Padrão de arte de personagem: ficha do dono (ChatGPT/Drive) → `create_image_pro` com o sprite do Ren como estilo (frente e perfil) → personagem v3 → animações v3; o ZIP do PixelLab (`/mcp/characters/<id>/download`) agora baixa direto no sandbox (tools/montar_zip.py).
- Efeitos de ataque: texturas lisas geradas por código com mistura aditiva, não traços.
- Fichas de NPC do dono guardadas em `assets/referencias-aprovadas/npcs/` para as próximas fases.

## DEC-031 — Fases 7 e 8, marcos de 6 e 7 demônios (29/11/2026)
- Dono pediu as duas fases que faltavam. Feitos: Fase 7 (Zafir, a cidade-miragem, chefe Shuyin — Luxúria) e Fase 8 (Corte da Lua Roxa, chefe Seiran — Soberba). As portas abrem depois da morte do Tetsu, junto com a Cidade das Lâminas (ordem livre entre as três).
- Mecânicas: lanternas do desejo (a fumaça rosa troca esquerda e direita; golpear apaga) e estandartes da Soberba (lâminas da lua caem sobre Ren com a marca no chão; cortar o estandarte para). Docs/10: o encanto nunca troca o PULO.
- Shuyin: leque (onda de pétalas) → dança → encanto sinalizado (lótus + latido do Luke) → avanço com leque → exposta. Seiran: paira, lâminas da lua → marca no chão → estocada → exposto → sobe; fase 2 estocada dupla e onda no pouso.
- Poderes: Véu da Ilusão (miragem rosa que atrai os inimigos comuns e estoura em pétalas) e Queda do Monarca (salto alto + despencada com onda de choque). Itens: Leque do Encanto Rubro, Colar Protetor, Manto Ocultador; Espada Superior, Coroa de Pontas, Manto Alado.
- História por número de demônios (docs/13): 5º = história curta do chefe vencido; 6 = esperança (aliados no Refúgio, Ren decide reforjar o selo); 7 = a fortaleza de Shin-Oni aguarda (fim da demonstração). A antiga tela de fim depois da Mei virou história curta.
- Fichas da Shuyin (AV-FIC-010, 011) e do Seiran (AV-FIC-012) trazidas do Drive para `assets/referencias-aprovadas/chefes/`.
- Pendente do dono: pôster do Seiran, fichas dos inimigos de Zafir e da Lua Roxa, cenas "esperança" e "fortaleza" (prompts enviados). Até chegarem, as fases usam inimigos existentes e as histórias usam imagens alternativas.

## DEC-032 — Fase final, revelação e os dois finais (29/11/2026)
- Dono pediu a última fase e a escolha entre finais. Feitos: Fortaleza de Shin-Oni (sete salões, um por pecado, com as mecânicas de todas as terras juntas) e o chefe final Shin-Oni (fichas AV-FIC-013/014 do Drive): fase 1 física (corte, rugido, erupção marcada no chão); fase 2 um pecado por ciclo, anunciado por cor e nome; fase 3 dois pecados fundidos. Ele não morre: ajoelha-se.
- Revelação (docs/13): o demônio racha e revela um ferreiro antigo com a mesma cicatriz de Ren; ele teve um cão com o mesmo pingente (sem explicar se Luke é o mesmo espírito).
- Escolha JOGÁVEL (docs/02 item 6): na sala do trono, ir até a bigorna (reforjar o selo; Ren devolve TODOS os poderes, um a um) ou até o trono (a máscara). Atacar duas vezes confirma. Final bom = cicatriz some, portão volta a ser só portão; final ruim = Ren vira o novo Shin-Oni, o ciclo recomeça.
- `sete_chefes` não é mais o fim da demo: leva à fortaleza. Porta "Fortaleza de Shin-Oni" no Refúgio (abre com 7 demônios). Link `?teste=fase9`.
- Histórias: repetições trocadas por 6 imagens que existiam sem uso; 21 imagens novas pedidas ao dono (`docs/PROMPTS_IMAGENS_FINAL_E_HISTORIA.md`). Até chegarem, cada quadro usa uma imagem alternativa existente.

## DEC-033 — Luz HD-2D leve só em uso pontual (dono, 22/12/2026) — APROVADO
- Luz de verdade em cima da pixel art (estilo Octopath, sem 3D), aplicada pelo agente só onde for muito necessário. Regra e lista: `docs/LUZ_HD2D_PONTUAL.md`.
- Aplicada em: Cerco do Refúgio (vila em chamas, guardas com tocha) e Prólogo da Masmorra (tochas). Desempenho no Android do dono ainda não medido.

## DEC-034 — Corrente do Ferreiro, poder do próprio Ren (dono, 13/12 e 22/12/2026) — APROVADO
- Dono pediu um poder de corrente "estilo Scorpion" e escolheu que seja **poder novo**, não troca da Mão Coletora.
- Sem copiar o Scorpion: nada de kunai na corda, roupa de ninja amarela ou a frase dele. A corrente é a dos selos (as Casas cercaram o Refúgio com estacas de selo e correntes; o cordoeiro de Qinglong contou que o povo trançou essas correntes).
- Como se ganha: depois do Cerco (Tetsu já morto), na volta ao Refúgio, Ren forja a corrente na bigorna do mestre (`forja_corrente`). Fica para as fases 6 a 9.
- Como funciona: custo 25 de Ruptura; mira automática no inimigo vivo mais perto à frente (até ~600 px); inimigo comum é puxado até Ren e fica tonto 1,4 s; quebra projéteis no caminho; errar deixa Ren parado um instante. Chefe: fora da brecha só tira postura ("SEM BRECHA"); na brecha fica exposto ("PUXADO!"): Seiran no alto (é arrancado do céu), Mei preparando espelho/lâmina/clones, Shuyin dançando ou preparando encanto/leque, Shin-Oni carregando qualquer golpe.
- Arte: ícone feito no PixelLab (1 geração); a corrente é desenhada por código (objeto, não personagem); o Ren usa o golpe de espada até chegar a folha "Ren lançando a corrente" (P01 de `docs/PEDIDOS_DE_IMAGEM.md`). O jogo já usa a animação `corrente` sozinho quando ela existir.
- Aprendizado aplicado (`aprendizados/RECOMENDACOES-DESTE-JOGO.md` item 1): o enganche tem os 5 do acerto (clarão/anel, faíscas, som no quadro, tremida e congelamento curto), maior quando acerta a brecha.
- Testado por gravação (EMULADO): Seiran arrancado do céu e exposto, Shuyin fora da brecha, inimigos comuns puxados. Não jogado no celular.

## DEC-035 — Esquiva de tempo fixo (estilo Mega Man) e 1º ataque de aviso (dono, 26/12/2026) — APROVADO
Origem: `pedidos-do-dono/2026-12-26_ideias_gamedev_juan.md`. Aplicado na v0.32 (versão de teste).

**1. Invencibilidade com tempo fixo.** Regra única para o jogador: **rolando = intocável; parou de rolar = pode levar golpe**.

| Situação | Tempo | Como aparece |
|---|---|---|
| Esquiva (rolamento) | **0,40 s** (o rolamento inteiro; antes 0,42 s, com sobra invisível) | Ren fica azulado |
| Esquiva com Sandálias da Névoa | **0,55 s** (o rolamento também dura isso e vai mais longe) | azulado |
| Depois de levar golpe | **1,10 s** | Ren pisca; nos últimos 0,35 s pisca mais rápido |
| Depois de levar golpe com Manto do Reflexo | **1,80 s** | idem |

- Constantes no topo de `godot/src/player.gd` (`INV_ESQUIVA`, `INV_ESQUIVA_NEVOA`, `INV_DANO`, `INV_DANO_MANTO`). Não espalhar números soltos.
- Aparo e defesa não piscam mais (confundia com o pisca do dano).
- Defeito achado e corrigido: o pisca do dano **nunca aparecia na tela** (o shader do Ren e o dos inimigos ignoravam a cor/transparência do nó). Com isso também passaram a aparecer a morte dos inimigos sumindo em vermelho e os tons do Sino do Vazio e dos reflexos.
- Brecha dos chefes: todo golpe de corpo dos chefes fere por no máximo 0,40 s; ao fim do ciclo cada chefe fica aberto de 1,3 a 2,6 s. Prova por busca automática em `docs/TESTES.md`.

**2. Primeiro ataque erra de propósito.** Cada arqueiro e cada guarda com tocha erra o 1º ataque: a flecha crava no chão à frente do Ren; a tocha passa rente à cabeça e cai atrás. Esse 1º tiro não fere nem se o Ren correr para cima dele. Do 2º em diante, normal. Chefes (e as flechas de fogo da luta do Executor) ficam de fora.
- Defeito achado e corrigido: arqueiro encurralado ficava pulando para trás sem nunca atirar; agora dá um salto por flecha.

**Não fazer (dono):** final secreto no New Game+.

## DEC-036 — Arranque, dificuldade, Desafio dos Demônios, conquistas e golpe forte (dono, 27/12/2026) — PEDIDO PELO DONO, aguarda ele jogar
Aplicado na v0.33 (versão de teste). A demo pública não muda até o dono aprovar.

- **Arranque (dash):** botão próprio acima do PULAR (E ou Ctrl no teclado, LT no controle). 0,18 s a 1080 px/s, espera de 0,40 s, uma vez no ar. **Não deixa intocável**: quem protege é o rolamento (DEC-035); o arranque é mobilidade. Cancela em estocada (ESPADA), chute ou pulo com embalo. Só aparece a partir do Vale das Torii, para não ensinar tudo no prólogo.
- **Dificuldade:** História (vida do inimigo ×0,75, dano ×0,5, +4 de vida), Normal (como era) e Lenda (inimigo ×1,25, chefe ×1,3, dano ×1,5, menos cura, sem a ajuda da 3ª queda). Números em `DIFICULDADES`, em `godot/src/game.gd`. Demo e Desafio são sempre no Normal.
- **Desafio dos Demônios:** os 8 demônios em sequência, com o mesmo equipamento para todos. Libera ao terminar a história. Cair recomeça o mesmo demônio e conta queda. Rank pelas quedas: 0 = S, até 2 = A, até 5 = B. Nunca mexe no jogo salvo.
- **Conquistas:** 20, guardadas no aparelho, em arquivo separado do jogo salvo. Os ids servem depois para as conquistas da Steam.
- **Golpe forte:** pincelada de tinta (dourada no fim do combo, vermelha no carregado) e, no carregado máximo, o ideograma 嵐, "tempestade", o mesmo do portão da tela-título. O letreiro com o rosto do Ren saiu desse golpe porque tapava o próprio golpe.
- **Fluidez:** opção de mostrar FPS. O link de teste e a demo mandam só a média e a mínima por fase para o contador de visitas do Vercel, sem dado pessoal.
- **PC:** `tools/exportar_pc.sh` gera Windows e Linux com músicas e vídeos dentro; menus por teclado e controle; F11 alterna a tela cheia.

## DEC-037 — Imagens pintadas em toda a história e regras de continuidade (dono pediu a integração em 27/12/2026; aguarda ele jogar)
Aplicado nas v0.34 e v0.35 (versões de teste).

- P23 a P53 integradas; nenhuma pixel art provisória restou nas cenas de história.
- **Flor de 12 pétalas = cidade de Arashi** (portão). **Flor de 5 pétalas = Sete Casas.**
- **Portão oficial de Arashi:** telhas curvas com frontão, folhas avermelhadas, uma engrenagem em cada folha, flor de 12 pétalas. O de `ruim_ciclo` é diferente de propósito: é "outra cidade".
- **Forma Carmesim:** vale a ficha AV-FIC-002 (cabelo longo prateado com pontas vermelhas), agora em `assets/referencias-aprovadas/protagonistas/`. A pintura foi corrigida no P54 (28/12).
- O fundo da recompensa de cada demônio é a pintura do selo dele, no lugar do pôster com título escrito.
- **Vídeos:** C6 liberado (P51 chegou). C5 liberado (P54 chegou em 28/12).
- **Tela-título (28/12):** a pintura vem sem letreiro e o jogo põe o logotipo oficial por cima (`ui/logo_alpha.png`, agora a versão da capa aprovada da Steam). A arte antiga com letreiro ficou em `marketing/titulo_com_logo_v1.jpg`, só para refazer os vídeos já prontos.

## DEC-038 — Jogo salvo e testes automáticos (30/12/2026) — aguarda o dono jogar
- A vitória grava a etapa `reward_<chefe>`: a recompensa nunca se perde. Todo salvamento vai para dois arquivos.
- Toque guardado da esquiva: 0,15 s, fora do próprio rolamento (não muda o tempo intocável da DEC-035).
- `tools/testes/tudo.sh` tem de passar antes de publicar versão nova.

## DEC-039 — Sensação de impacto e cinema (dono pediu em 31/12/2026) — aguarda o dono jogar
- Técnicas 3D traduzidas para 2D, sem HD-2D. Tabela do que entrou em `docs/ESTADO_ATUAL.md` (v0.42).
- Centelha no Ren é **cor de brasa**, nunca vermelha, para não parecer sangue.
- Pintura nova na história: medir o foco e pôr em `godot/src/focos.gd`; se a cena inteira for o assunto, deixar sem foco.
- Fase nova: campo `cor` (alto, chão) entre 0,82 e 1,0 por canal. Sutil: não pode esconder inimigo.

## DEC-040 — Variedade dentro do que já existe (dono pediu em 31/12/2026) — aguarda o dono jogar
- Nada de fase, chefe ou cutscene nova por enquanto. **Desafio do dia: recusado pelo dono.**
- Fraqueza ajuda, nunca obriga: todo chefe tem de cair sem ela.
- Item novo ou mudado precisa mudar o jeito de jogar; "+1" sozinho não entra.
- Cada fase tem uma brincadeira própria, sempre com saída e sem repetir a de outra terra (a Fortaleza é a exceção: mistura).
- O golpe final nunca pode prender a luta.

## DEC-041 — Arena que muda, luz dos poderes e profundidade (dono pediu em 01/01/2027) — aguarda o dono jogar
- Amplia a DEC-033 só para combate: poderes, magias e chefe na segunda metade. Não é luz HD-2D como padrão.
- Nada de cenário 3D e nada de refazer pintura ou personagem.
- Efeito visual nunca parece ataque ou item: o que cai fica atrás da luta.
