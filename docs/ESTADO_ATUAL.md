# ESTADO ATUAL DO JOGO — ARASHI VANGUARD

> Leitura obrigatória de quem chega. Se divergir do Git, vale o Git.

- Atualizado em: 2026-12-31 (America/Sao_Paulo)
- **Demo pública (para divulgar):** https://arashi-vanguard-demo.vercel.app (branch `demo-build`, projeto Vercel `arashi-vanguard-demo`)
- Fonte de verdade: https://github.com/andrervarella/ARASHI-VANGUARD-GAME
- Branch canônica: `main` (só docs antigos até o dono aprovar o PR) · **Branch de trabalho: `dev`** (tem tudo)
- Link jogável de teste: https://arashi-vanguard-prototipo.vercel.app (**v0.45.1 TESTE** · antes: v0.45 · v0.44 · v0.43 · v0.42 · v0.41 · v0.40 · v0.39 · v0.38 · v0.37 · v0.36 · v0.35 · v0.34 · v0.33 · v0.32 · **v0.29 · 22 imagens pintadas e corrente animada** · antes: v0.24 · finais com imagens cinematográficas (estilo pintado)**, versão visível na tela-título e na pausa)
- Método: Prompt Mestre Universal **V4.4** (`andrervarella/PROMPT-MESTRE-CRIACAO-DE-GAMES-GAMES`)
- Estágio: **demo jogável das fases 1 a 6 (T-026/T-027)**, aguardando o dono jogar no celular
- Quem está com a vez: dono (jogar e dar retorno)

## v0.45.1 TESTE — 01/01/2027 — o som voltou (T-050)

- **Defeito:** na web o jogo ficou **sem som nenhum** (narração, música e efeitos) da v0.31 (25/12) à v0.45, e na demo pública v0.43. Nenhum arquivo foi perdido.
- **Causa:** a v0.31 criou os volumes separados com `AudioServer.add_bus()`. Na web o Godot 4.4 troca a ordem dos canais e o Master passa a mandar o som para os outros canais, em círculo, em vez da saída.
- **Correção:** `aplicar_volumes()` em `game.gd` cria os canais com `AudioServer.bus_count = 3`. Nunca usar `add_bus()`.
- **Por que passou:** os testes conferiam só se o som era mandado tocar. Agora `tools/testes/som_web.py PASTA_DO_EXPORT` mede o que sai do navegador e é **obrigatório antes de toda publicação** (teste e demo).
- **Medido:** v0.29 com som; v0.31, v0.45 e demo v0.43 com 0,000; v0.45.1 com som na abertura (voz e música) e na luta. Falta ouvir no Android.

## v0.45 TESTE — 01/01/2027 — peças próprias no plano do meio (P57, T-049)

As 4 folhas do ChatGPT (16 peças) entraram no jogo. Porto, Zafir, Lua Roxa e Fortaleza agora têm **dois** planos entre a pintura e o chão: um perto e um longe, com névoa. Os fundos, a física, as colisões e o combate não mudaram.

| Fase | Perto (anda 42% com a câmera) | Longe (66%, na névoa) |
|---|---|---|
| Porto | guindaste, barco amarrado ao poste, poste com redes | mastro de junco |
| Zafir | coluna com seda, palmeira, biombo | arco com cúpula |
| Lua Roxa | cerejeira, coluna do dragão, leão de pedra | pagode |
| Fortaleza | pilar com corrente, braseiro aceso, pilar com máscara | torre queimada |

- **Recorte:** `tools/arte/recorta_meio.py` (repetível). Volta ao pixel nativo (a folha vem 4x) e reduz pela metade escolhendo pixel que já existe, sem média. Zero magenta nas 16 peças, conferido por contagem. Saída em `godot/assets/meio/`; originais no Drive, `pedidos_22-12`.
- **Proa do barco:** veio cortada reta atrás. Foi montada com o poste de redes cobrindo o corte (`porto_barco.png`).
- **Regras:** escala fixa e peça inteira na tela (1,3 perto · 1,05 longe), sem repetir a vizinha nem a mesma arte nos dois planos. Perto de um buraco a peça de perto se dissolve conforme a distância, nunca de repente; a de longe fica. Na arena os dois planos não se escondem. Acompanha a cor da arena do chefe. Com Shin-Oni as peças somem para não tapar os sinais do céu.
- Fogo do braseiro tremula. Código: `plano_meio.gd` (`P2`) e `meio.gdshader`. A cor da arena também passa a tingir as peças das quatro terras antigas.
- **Revisão independente (reprovou a 1ª versão; corrigido e com teste):** peças surgiam e sumiam no meio da tela; topo cortado; a mesma peça nos dois planos; peso à toa na demo.
- **Custo:** até 3,5 ms a mais por quadro no Porto, sem placa de vídeo. **Falta medir no Android.**

## v0.44 TESTE — 01/01/2027 — arenas que mudam, luz dos poderes e profundidade (T-048, DEC-041)

Ideias tiradas do Street Fighter II HD de fã (Alex Cruz), adaptadas sem 3D e **sem refazer nada**: nenhuma pintura ou personagem foi alterado, nenhum crédito gasto.

- **Arena que muda** (`arena_viva.gd`, `ceu_vivo.gdshader`): na metade da vida do demônio o céu troca de cor, a lua cresce e algo toma o lugar. Baku brasas e calor no chão · Xui verde podre e vapor · Wu noite e cinzas · Kairen chuva de moedas e relâmpago · Executor brasas · Mei cacos de espelho · Shuyin vento de pétalas · Seiran tudo sobe · Shin-Oni os sete ideogramas no céu. **O sinal do pecado que ele está usando acende**, e isso diz qual poder o quebra. Na vitória o céu volta ao normal.
- **Luz dos poderes** (`luzes.gd`): os poderes de Ren e as magias dos chefes iluminam personagens, chão e ar. No máximo 4 ao mesmo tempo.
- **Plano do meio** (`plano_meio.gd`): árvores, pilares, lanternas e estandartes entre o fundo e o chão, andando mais devagar. Peças que já existiam (`assets/props`) e 4 recortes das próprias pinturas (`assets/meio`). Não entra no Cerco, Refúgio e memórias.
- **Fundo vivo:** fogo e lanternas pintados tremulam.
- **Opções:** Efeitos de luz completos ou leves. Se o celular ficar abaixo de 38 quadros por segundo por 8 segundos, as luzes se apagam sozinhas.
- **Descartado no teste:** calcular a profundidade da pintura por IA (errou nas pinturas em pixel) e fendas desenhadas no chão (ficaram feias).
- **Revisão independente (reprovou a 1ª versão; corrigido):** peças do fundo imitavam lanterna e estandarte de golpear; peças em pé sobre buracos; moedas do céu pareciam ataque; névoa em listras; brasas na frente da luta; **a mão espectral de Kairen aparecia como quadrado branco (erro antigo)**.
- Teste novo: `tools/testes/arenas.gd`. Sem placa de vídeo, o quadro ficou 10 a 15% mais pesado. **Falta medir no Android.**

## Demo pública atualizada para a v0.43 — 01/01/2027 (dono autorizou)

Link: https://arashi-vanguard-demo.vercel.app (branch `demo-build`). Era v0.31. Corrige a perda da recompensa do Baku ao fechar o jogo nessa tela e leva as melhorias da v0.32 à v0.43 que cabem no trecho da demo. O pacote exportado foi jogado inteiro pelo jogador automático, fechando na recompensa, sem erro. Para voltar atrás: commit `79f0d61` da `demo-build`. **Não jogada por gente no Android.**

## v0.43 TESTE — 31/12/2026 — variedade dentro do que já existe (T-047, DEC-040)

O dono pediu tudo o que foi sugerido, **menos o desafio do dia**. Nenhuma fase, chefe, vídeo ou imagem nova; nenhum crédito gasto. Toda a arte é do próprio jogo.

**Chefes**
- **Roda das fraquezas:** o poder de Baku abre Xui e Kairen; Xui → Wu → Seiran → Mei → Shuyin; o de Kairen abre Baku, só no desafio ou no New Game+. Tira 8% da vida e abre a guarda por 2,8 s; só repete depois de 9 s. Shin-Oni é fraco ao poder do pecado que está usando. Ao lado da vida do chefe aparece "?" e, depois de descoberta, o ícone. Quem já caiu e tem o poder certo recebe uma pista do Luke. Dados em `fraquezas.gd`.
- **Brecha própria** (dano ×2,5): Baku crava a lâmina se Ren sair no último instante · Xui engole o prato podre rebatido · Wu só acorda tonto com golpe forte · Kairen corre atrás da relíquia rebatida · Mei perde o espelho (3 golpes) · Shuyin não aceita que rolem pelo encanto · Seiran cai com 3 golpes no ar.
- **Golpe final:** o tempo para, um anel se fecha; ESPADA na hora certa devolve 3 de vida e a Ruptura inteira. Sem toque, o chefe cai do mesmo jeito.

**Equipamentos:** 7 itens repetidos ou de número viraram efeito (Fio, Sandálias, Rosário, Colar, Coroa, Coração, Manto Alado). **Cinco famílias**: dois itens da mesma família acordam um efeito extra.

**Luke:** botão próprio acima do direcional (R no teclado, SELECT no controle). Busca item solto ou distrai inimigos; espera 10 s. Não busca a lasca de vida: essa é segredo.

**Fases** (`brinca.gd`, campo `brinca`): Torii portões do vento · Palácio mesa chutada · Mosteiro três sinos · Porto balsas · Cerco moradores · Lâminas espelho verdadeiro · Zafir plataformas de miragem · Lua Roxa luar que alivia o peso · Fortaleza mistura três.

**Ritmo e história:** a abertura caiu de 15 para 4 quadros; os outros 11 viraram a lenda contada pelo Tetsu, com as mesmas pinturas e narração. Dois guardas já na masmorra. Cada demônio vencido deixa um objeto no Refúgio; moradores comentam itens, quedas e golpes do jogador. Cena nova **A Última Noite** (fogueira e carinho no Luke) antes da Fortaleza.

**Leitura:** mundo 14% mais claro que o fundo, bordas menos escuras, opção **Brilho** (normal, claro, sol forte); buraco agora é preto de verdade e, no Porto, é água. Lanternas, bandeiras e enfeites balançam com a pancada; o chão racha.

**Revisão independente (reprovou a 1ª versão; tudo corrigido e virou teste em `regressoes.gd`):** jogo salvo antigo em Zafir caía sem parar; botão do Luke perdia toques para o direcional; centelha preta ao bater em chefe (vinha da v0.42); fraquezas impossíveis de descobrir; poder acordava chefe antes da luta; queda repetida na beira; descanso no meio da luta; retrato do poder atropelava o golpe final; caixa, mesa e estandarte mal posicionados.

**Corrigido junto:** inimigo que caía no abismo ficava caindo para sempre e podia prender uma emboscada.

- Testes novos: `tools/testes/chefes.gd` e `novidades.gd`, dentro do `tudo.sh`.
- **Não testado por gente:** dificuldade das novidades, toque do botão do Luke, janela do golpe final, FPS no Android.
- **Roteiro para os 5 jogadores:** `docs/TESTE_COM_JOGADORES.md` (quem chama é o dono).

## v0.42 TESTE — 31/12/2026 — sensação de impacto e cinema (T-046, DEC-039)

Só somou ao que existia (os "5 do acerto", tremida e centelhas da espada já estavam no jogo). Nenhuma imagem foi criada nem alterada.

| Pedido | Já existia | Entrou agora | Onde |
|---|---|---|---|
| 1. Sombra de contato | oval que encolhe no pulo | clareia no ar, abre 0,14 s no pouso; espírito flutuante e corpo caído também têm | `level.gd` `_draw_actor_shadows` |
| 2. Esmagamento e tremida | tremida do corpo e da tela | 2 quadros achatado + 70 ms voltando (10% leve, 20% pesado, chefe 60% disso); Ren também; golpe pesado treme mais | `impacto.gd`, `foe.gd`, `player.gd` |
| 3. Rastro | só no arranque | até 3 cópias em cada golpe | `player.gd` `_rastro` |
| 4. Centelhas | 10 na espada (22 no golpe pesado) | 8 no leve e 10 no pesado, maiores; cor por inimigo; 7 a 10 cor de brasa quando Ren leva golpe; Onda, Miragem e Queda do Monarca também | `impacto.gd` |
| 5. Queda | sumia no lugar | voa, quica até 2 vezes, às vezes rola, deita e some; no máximo 6 corpos; sem sangue. Chefes mantêm a morte deles; espírito se desfaz no ar | `queda.gd` |
| 6. Profundidade de campo | não | 34 das 57 pinturas; as outras 23 ficam nítidas porque a cena inteira é o assunto (multidão, mapa, sete demônios) | `focos.gd`, `foco.gdshader` |
| 7. Cor por fase | não | 11 fases; aperta na luta com o chefe e alivia na vitória. Cerco, Masmorra e Memória já têm tratamento próprio e ficaram como estavam | campo `cor` em `levels.gd`, `cor_fase.gdshader` |

- **Peso:** nada lê a tela inteira; a cor é uma multiplicação e o desfoque só roda em cena parada. **FPS no Android ainda não medido.**
- **Contador:** o link de teste agora conta quem abriu (`/`), começou (`/teste-comecou`) e entrou em cada fase (`/teste-<fase>`), no painel do Vercel.
- Teste novo: `tools/testes/impacto.gd`, dentro do `tudo.sh`.
- **Revisão independente:** aprovado; os 4 apontamentos (corpo invisível da Guarda da Miragem, corpo entrando no bloco, centelhas demais, leitura dupla da pintura) foram corrigidos.
- **Pendências:** dono jogar e medir a fluidez no Android (Opções > mostrar FPS); ajustar força do desfoque e da cor pelo gosto dele; pendências da v0.41 continuam.

## v0.41 TESTE — 30/12/2026 — jogo salvo à prova de falhas e testes automáticos (T-007, DEC-038)

- **Defeito grave corrigido:** fechar o jogo na tela de recompensa fazia perder o poder e o item; no 4º demônio, o jogo travava para sempre (todas as portas seladas ou vencidas). Agora a etapa `reward_<chefe>` é gravada na vitória e CONTINUAR volta à recompensa. Jogos já presos são consertados ao abrir (`Game.premio_pendente()`).
- **Jogo salvo em duas cópias** (`arashi_save.json` e `.bak`): arquivo cortado, vazio ou estragado abre pela cópia. Antes, CONTINUAR recomeçava do zero sem avisar.
- **Esquiva com toque guardado (0,15 s):** DEFESA duas vezes no fim de um golpe, tombo ou queda não se perde mais. Não dá para emendar rolamentos.
- **Testes automáticos:** `tools/testes/tudo.sh` (~1,5 min) joga a campanha inteira 3 vezes (dois finais, ordens diferentes, celular fechando em cada cena), a demo e o jogo salvo. O GitHub roda a cada envio (`.github/workflows/testes.yml`). **Rodar antes de todo export.** O jogador automático anda aos saltos e derruba os inimigos: não prova dificuldade, controles nem ritmo.
- **A demo pública (v0.31) ainda tem o defeito** de perder a recompensa do Baku ao fechar; só muda com o ok do dono.
- Pendente (dono): jogar no Android com som; regravar o quadro 2 da narração `cicatriz`; decidir a demo pública.

## v0.40 TESTE — 28/12/2026 — vídeos do Luke e do Tetsu refeitos

- `luke_salva` (7,5 s) e `tetsu` (8 s) refeitos no vidIQ (MiniMax H3, 96 créditos aprovados) com as imagens corrigidas como referência. Ren igual à ficha do começo ao fim; Luke em cena desde o primeiro quadro.
- **Receita que funcionou:** referência de composição = ilustração final já com o rosto certo + recorte `ren_rosto.jpg`; nenhuma imagem antiga do Ren junto (o Baku veio de `referencias_video/baku_praca.jpg`, recorte sem ele); pedir "sem coque, sem rabo de cavalo".
- Edição: só um corte seco de 0,6 s em `luke_salva` (o Baku deformava ao baixar a espada). Nenhum retoque, zoom ou desfoque.
- Testado: os dois tocando nas fases `ferreiros` e `cerco`, no Chrome de celular emulado. Som não ouvido.

## v0.39 TESTE — 28/12/2026 — cinco imagens com o rosto oficial do Ren

- Integradas do Drive (`pedidos_28-12`): `tetsu_morte`, `pingente_luz`, `esperanca` (com cicatriz), `bom_portao`, `bom_epilogo` (sem cicatriz).
- Auditoria: 1672x941; comparação pixel a pixel mostra mudança só na cabeça do Ren (até 1,2% da imagem). Rosto, barba, cabelo e cicatriz batem com a ficha.
- Ajuste do Claude: medalhão do Luke em `esperanca` era verde; agora é o dourado oficial (copiado de `bom_epilogo`).
- Vídeo `final_bom`: a parte da marreta (aprovada pelo dono) não mudou; o trecho do portão gerado em vídeo saiu (rosto com cara de boneco) e deu lugar à pintura `bom_portao` com câmera abrindo devagar (`tools/video/final_bom_portao_pintado.py`).
- Testes: 15 histórias e 14 fases sem erro de script; `final_bom` e `tetsu` tocando no Chrome de celular emulado.
- Pendente (os vídeos foram refeitos na v0.40): regravar o quadro 2 da narração `cicatriz` (dono); jogar em Android de verdade (dono); decidir a demo pública (dono).

## v0.38 TESTE — 28/12/2026 — rosto do Ren travado e cena do ferreiro refeita

- Pedido do dono: o rosto do Ren não estava fiel nos vídeos; na morte do Tetsu, o Luke aparecia do nada.
- Refeitos no vidIQ (MiniMax H3, 768p, 204 créditos aprovados): `luke_salva`, `tetsu`, `carmesim`, `final_bom`. `final_ruim` não mudou.
- **Como travar o rosto:** usar imagens de referência (`ingredients`), com `assets/cutscenes/referencias_video/ren_rosto.jpg` e `ren_corpo.jpg` (recortes da ficha oficial). **Não** enviar junto cena antiga em que o Ren aparece com outro rosto: o gerador copia o rosto da cena. Nos planos de rosto, pedir plano médio.
- Cena do Tetsu: Luke entre os dois desde o início, chefe mira no Luke, Tetsu larga o martelo e se joga por cima, clarão, Ren chega tarde.
- Edição: planos com rosto antigo do Ren cortados ou escurecidos (`luke_salva`, `tetsu`); fiapo vermelho removido (`carmesim`); barras laterais cortadas e último plano espelhado para a cicatriz ficar do lado certo (`final_bom`).
- As ilustrações paradas da história (ex.: `bom_portao`, `tetsu_morte`, `pingente_luz`) não foram alteradas.
- **28/12 à noite:** `final_bom` corrigido: a cicatriz do Ren foi apagada no amanhecer (`tools/video/apagar_cicatriz_final_bom.py`), porque a história diz que ela sumiu. Aberto o pedido `PEDIDO_ROSTO_REN.md` (5 imagens). A marca na testa em `luke_grades` é a marca de sacrifício do pedido P16: **não apagar**.
- **28/12, 22h:** o dono reprovou as correções. Retirados a câmera lenta por interpolação (`final_bom`, criava blocos tremendo) e os zooms (`tetsu` cortava a cabeça do Ren; `carmesim` cortava o Luke). **Lição:** não esconder rosto errado com zoom, desfoque ou câmera lenta; refazer o plano. `luke_salva` e `tetsu` ainda têm o Ren com rosto diferente da ficha: refazer depois que `pingente_luz` e `tetsu_morte` corrigidas chegarem, usando-as como referência (créditos só com aprovação).
- Falta: aprovação do dono, som ouvido por alguém, Android de verdade.

## v0.37 TESTE — 28/12/2026 — vídeos C3 a C7 no jogo (vidIQ)
- Gerados no vidIQ (MiniMax H3, 768p, imagem inicial + final), autorizados pelo dono: 264 créditos. Prontos em `assets/cutscenes/prontas/`; no site ficam em `video/`.
- C3 `luke_salva` (portão dos Ferreiros), C4 `tetsu` (fim do Cerco), C5 `carmesim` (despertar, luta com Xui), C6 `final_bom`, C7 `final_ruim`. Se o vídeo não carregar em 5 s, acontece a cena do próprio jogo (ou a imagem, nos finais).
- C6 remontado: um clarão cobre 2 s em que o Ren saía de cabelo curto. C4: clarão no corte do golpe.
- Testado no Chrome de celular simulado: os cinco tocando no momento certo, a volta ao jogo e o plano B do final bom. Não testado: Android de verdade; o som dos vídeos não foi ouvido, só medido.
- Falta: regravar o quadro 2 da narração `cicatriz` (dono).

## v0.36 TESTE — 28/12/2026 — Lote 5, imagens concluídas
- P54 (Forma Carmesim), P55 (tela-título sem letreiro) e P56 (elmo do soldado) no jogo. **Nenhum pedido de imagem em aberto.**
- Logotipo oficial preso à pintura da tela-título; conferido em 20:9 e 16:9, em português e inglês, com o menu cheio.
- Faltam: vídeos C3 a C7 (dono, no Google Flow; todos liberados) e a regravação do quadro 2 da narração `cicatriz`.
- Demo pública não mudou. Não testado: Android de verdade.

## v0.35 TESTE — 27/12/2026 — Lote 4 e auditoria de todas as imagens (DEC-037)
- P50–P53 no jogo. Recompensas de Wu, Kairen, Mei, Shuyin e Seiran sem pôster com texto; retrato do Executor centralizado e com fundo; filtro suave também na tela-título, recompensa, Desafio e cenas dentro das fases.
- Auditados: 56 cenas, 13 fundos, 33 ícones, 23 retratos, interface, objetos, efeitos e 35 personagens (pose parada e parte dos golpes; as animações não foram revistas quadro a quadro).
- P54, P55 e P56 chegaram na v0.36. `bg/vila.png` não é usado por nenhuma fase.
- Demo pública não mudou. Não testado: Android de verdade.

## v0.34 TESTE — 27/12/2026 — imagens pintadas em toda a história
- P23–P34 e P47–P49 integradas; os 12 PNGs provisórios saíram. Conferido quadro a quadro: `--autostory` imprime `QUADRO n arquivo`.
- **Armadilha:** apagar o PNG não bastava. O `.png.import` (fora do Git) fazia o jogo abrir a versão velha. Agora a pintura vale primeiro e `tools/comprimir_pinturas.sh` avisa registro órfão. **Rodar esse script antes de todo export** (sem ele o pacote vai de ~50 para 99 MB).
- Pinturas e retratos com filtro suave (antes saíam serrilhados); laterais desfocadas (a cópia nítida repetia personagens); os 3 primeiros textos da abertura foram para a legenda.
- Brasões: flor de **12 pétalas = cidade de Arashi** (portão), flor de **5 pétalas = Sete Casas**. A do portão foi igualada em P29, P30 e P32; o portão da fase ganhou folhas avermelhadas e a flor (`tools/portao_flor.py`).
- P50–P53 chegaram na v0.35.
- Testado: 15 histórias, 14 fases sem erro de script, pacote web. Não testado: Android de verdade. Demo pública não mudou.

## Auditoria de imagens — 27/12/2026 (no `dev`, ainda não publicada no link de teste)
- **18h:** P35–P46 chegaram, foram conferidas e estão no jogo. Faltam P47, P48, P49 e o Lote 2.
- Lote 2 (P23–P34): recebidas 0 de 12; nada foi conferido nem integrado. Lote 3 (P35–P49) e prompt único em `docs/PEDIDOS_DE_IMAGEM.md`.
- Resolvido com arte já aprovada, sem gerar nada: retratos de Yuna, Jun, Hana, Leila, Goro e do Ferreiro Antigo; Tetsu deixou de ser pixel art; Ren aparece com a cicatriz depois do prólogo (`Game.retrato_ren()`); "Ren caiu ferido" usa a pintura P04; "As Sete Casas também sabem contar" usa `seita.jpg`.
- O fim da demo usa filtro suave quando `sete_silhuetas.jpg` existir.
- Já prontos, sem pedido: fundos das fases, ícones, itens, botões, golpes e efeitos, sprites, capas da Steam, quadros de início e fim dos vídeos C3–C7 (o C6 está liberado, o C5 espera o P54).
- Testado: importação, 9 fases sem erro de script, capturas das histórias e dos diálogos. Não testado: Android.

## v0.33 TESTE — 27/12/2026 — Arranque, dificuldade, Desafio, conquistas (DEC-036)
- Novidades: ver DEC-036. Atalho: `?teste=desafio` libera o Desafio dos Demônios na tela inicial.
- Visual: portão do prólogo refeito (japonês, com muro dos dois lados; o antigo parecia castelo europeu e terminava em corte reto), enfeites do alto em pixel art, poeira em pixel art, corrente saindo da mão certa.
- Luke não anda mais no ar: para na beira e salta o abismo quando o Ren já passou.
- Pausa em duas colunas (os últimos botões ficavam fora da tela).
- Contador da demo conferido: funciona. Estava zerado porque ninguém tinha aberto (a visita `/teste-claude` de 27/12 é do Claude).
- O vídeo do final ruim não está no site (404); a cena usa a imagem. Resolve quando o vídeo C7 chegar.
- **Depende do dono:** jogar a v0.33 no Android; 12 imagens P23–P34 (prompt enviado em 27/12); vídeos C3–C7; regravar a frase da cicatriz.
- **Falta provar:** fluidez em Android de verdade (o medidor já está no link); versão de PC num Windows de verdade; controle físico.

## 27/12/2026 — Imagens da Steam montadas
- 10 imagens, ícones e 20 capturas em `steam/FINAL/` (detalhes, links e pendências em `steam/ENTREGAS.md`). **✅ Logo e capas aprovados pelo dono em 27/12/2026.** Nada foi publicado na Steam.
- Correções no código, já na v0.33 de teste (fora da demo): nomes de poder e de chefe não ficam mais cortados, avisos flutuantes ("POSTURA QUEBRADA!") inteiros e "toque para trocar" some quando não há botões de toque.
- Poeira do impacto refeita na v0.33.

## v0.32 TESTE — 26/12/2026 — Esquiva de tempo fixo e 1º ataque de aviso (DEC-035)
- Só no link de teste (https://arashi-vanguard-prototipo.vercel.app); a **demo pública continua na v0.31** até o dono aprovar.
- Esquiva intocável o rolamento inteiro (0,40 s, azulado); pós-dano fixo 1,10 s com pisca que agora aparece na tela.
- Arqueiro e guarda com tocha erram o 1º ataque de propósito. Arqueiro encurralado volta a atirar.
- Atalhos (substituem o jogo salvo): `?teste=fase5` (tochas, Executor) e `?teste=fase7` (porta da Lua Roxa: arqueiros).
- Pendência a sentir jogando: fase 2 do Executor (chefe + soldados + flechas) é o único trecho em que a esquiva sozinha não basta.
- Capas da Steam: pasta `steam/` conferida; esperando as camadas do ChatGPT em `steam/ENTREGAS.md`.

## v0.31 — 25/12/2026 — Polimento e demo mais enxuta
- **Demo:** abertura com 4 quadros (~45 s até jogar, antes ~2 min), cena depois da primeira derrota com 3 quadros, lembrança curta do mestre Tetsu na entrada do Vale das Torii (no lugar da fala longa; deixa claro que é lembrança). Contagem de progresso no Vercel (Web Analytics): cada marco vira uma "página" no painel — `/comecou`, `/masmorra`, `/ferreiros`, `/torii`, `/venceu`, `/compartilhou`, `/seguiu`.
- **Entrada de chefe (todos):** faixas de cinema, rugido, tremida, nome enorme com o título e a barra de vida enchendo do zero.
- **Ajuda honesta:** a dica do Tetsu na 3ª queda já existia; agora, a partir da 3ª queda no mesmo chefe, ele também começa com 20% menos vida (aviso na tela).
- **Vitória:** revelação do poder roubado (ícone grande, anel de luz, faíscas, tremida) antes do painel de itens; a escolha só vale depois da revelação.
- **Opções** (título e pausa): volume da música, volume de efeitos e vozes, vibração liga/desliga (salvo). Vibração curta ao levar golpe, no aparo perfeito, ao cair e na morte do chefe.
- **Som dos golpes:** 4 sons de acerto sorteados (2 novos do PixelLab) com tom variando ±10%.
- **Direcional de toque com arte própria** (PixelLab): aro dourado com rubis e botão de joia, no mesmo estilo dos botões.
- **Avisos na tela** mais baixos, sem cobrir o painel do poder.
- **Revisão independente de texto (30 itens, quase todos corrigidos):** abertura/cicatriz da demo com os quadros que explicam demônios, povo marcado e cicatriz; lembrança do Tetsu marcada como memória; "ATACAR" → "ESPADA" nas interações; "medalhão" → "pingente" nas falas (igual à narração); fragmento de selo do cenário virou "lasca de aço consagrado"; Shuyin sem "paraíso" (fica só no título do Xui); fases de ordem livre sem número; Yuna com sprite de moça; cor da Mei verde; tu/você padronizado; traduções EN/ZH das frases novas e fonte chinesa refeita.
- Pendências: ~~narração da cicatriz quadro 2~~ (regravada pelo dono e trocada em 01/01/2027, v0.43.1; em inglês e chinês o trecho foi cortado); conferir no celular se a vibração funciona no navegador.
- (RESOLVIDAS na v0.33) Pendências visuais vistas ao gravar o reel (26/12): enfeites do alto do primeiro plano são formas chapadas (retângulos laranja no prólogo e na Cidade das Lâminas, folhas no Vale das Torii); o portão do prólogo termina em corte reto; o Luke segue o Ren pelo ar entre plataformas; a corrente sai um pouco abaixo da mão no fim do lançamento.
- **Pedidos:** lote 2 de imagens (P23–P34, as 12 cenas ainda em pixel art) em `docs/PEDIDOS_DE_IMAGEM.md`; prompts do Google Flow das cutscenes C3–C7 em `docs/PROMPTS_FLOW_C3_C7.md`.
- Testado (EMULADO): entrada dos 9 chefes sem erro, vitória, opções, abertura curta da demo levando à masmorra. Não jogado no celular; som não ouvido.

## v0.30 — 25/12/2026 — Demo pública para divulgar
- **Link separado:** https://arashi-vanguard-demo.vercel.app — build com o recurso `demo` (preset `WebDemo`), save próprio (`arashi_demo.json`).
- **Roteiro da demo:** entrada → abertura → masmorra → ferreiros (Baku vence, o Luke salva) → cicatriz → chegada ao Refúgio → **direto ao Vale das Torii**, com o mestre Tetsu falando no começo (história + aparar/rolar) → vencer Baku → recompensa (rouba o poder) → **tela de resultado**.
- **Tela de resultado (`src/demo_fim.gd`):** tempo, quedas, poder roubado, rank pelas quedas (0 = S "Lenda de Arashi", 1 = A, 2–3 = B, 4+ = C "Salvo pelo vira-lata"), "Faltam 6 demônios", botões DESAFIAR UM AMIGO (compartilhar do celular; sem suporte, copia o texto), SEGUIR @_avgames e JOGAR DE NOVO; endereço do site escrito na tela para quem tirar print.
- **Link bonito no WhatsApp/Instagram:** título, descrição e imagem de prévia (`og.jpg`).
- **Mais leve:** a demo não leva as ilustrações, narrações e sprites dos chefes que não aparecem (pacote de 39 MB → 20 MB). Músicas, efeitos e vídeos vêm do site principal (rewrites no `vercel.json`).
- Testado por execução do pacote exportado (EMULADO): título, abertura, fase do Baku, recompensa e tela final sem erro de script; chegada ao Refúgio leva direto ao Baku. Não jogado no celular; não joguei a demo inteira do começo ao fim.
- Pendência: o Tetsu fala no Vale das Torii sem estar lá (só retrato na caixa de diálogo).

## v0.29 — 23/12/2026 — 22 imagens do ChatGPT no jogo
- **Corrente do Ferreiro animada:** folha P01 (4 quadros) — Ren gira, lança, estica e puxa; a corrente do jogo sai da mão. Se o Ren apanha no meio, a corrente escapa da mão.
- **Cenas pintadas:** 16 ilustrações no lugar das provisórias em pixel art + morte do Tetsu com medalhão dourado + pintura da forja na cena em que o Ren ganha a corrente. Só 1 correção feita pelo Claude (katana tirada do Ren preso em `luke_grades`).
- **Pacote mais leve:** todas as 47 ilustrações de história passaram de imagem sem perdas para WebP com perdas (de ~95 MB para ~17 MB dentro do jogo).
- **Cutscenes:** quadros iniciais das C3, C4 e C5 guardados em `assets/cutscenes/` para o Google Flow.
- Testado por gravação (EMULADO). Não jogado no celular.

## v0.28 — 22/12/2026 — Corrente do Ferreiro (DEC-034) e pedidos de imagem
- **Poder novo do Ren:** Corrente do Ferreiro. Ganha depois do Cerco, ao voltar ao Refúgio (Ren forja na bigorna do mestre). Puxa e deixa tonto o inimigo mais perto à frente; quebra projéteis; nos chefes só pega na brecha de cada um. Custo 25. Ícone do PixelLab; corrente desenhada por código; textos em EN/ZH (fonte chinesa recortada de novo).
- **Pedidos de imagem:** `docs/PEDIDOS_DE_IMAGEM.md` (P01–P22) para o ChatGPT do dono gerar e salvar no Drive. Quando chegarem, cada `.jpg` entra em `godot/assets/story/` no lugar da provisória (o jogo prefere `.jpg`).
- **Recomendações deste jogo:** `aprendizados/RECOMENDACOES-DESTE-JOGO.md` (ordem de prioridade e situação).
- Testado por gravação (EMULADO). Não jogado no celular; som não ouvido pelo Claude.

## v0.25 — 11/12/2026 — três idiomas e vozes de personagem (ElevenLabs)
- **Idioma no menu do título:** PORTUGUÊS / ENGLISH / 中文 (canto superior direito). A escolha fica salva; na 1ª vez segue o idioma do aparelho.
- **Legendas e textos:** `godot/assets/i18n/en.json` e `zh.json` (657 frases; chave = frase em português). Labels traduzem sozinhos; o que é desenhado direto passa por `tr()`. Glossário chinês: `docs/GLOSSARIO_CHINES.md`.
- **Narração:** português continua a do MiniMax (`assets/voz/`). Inglês e chinês: voz "Jeff Wells" do ElevenLabs (aprovada pelo dono, opção 6), 58 falas cada, em `assets/voz/en/` e `assets/voz/zh/`.
- **Fonte chinesa:** Noto Serif CJK SC Bold só com os caracteres usados (`assets/fonts/NotoSerifCJK_sub.otf`, OFL), como reserva das fontes DejaVu. Se o texto chinês mudar, refazer o recorte com pyftsubset.
- **Vozes de personagem (efeito, sem fala):** kiai/dor/queda do Ren, grito forte no golpe especial, latido e ganido do Luke, risada/dor/esforço/morte própria de cada chefe (`Game.sfx_voz`, cai no genérico se faltar). Porta da cela com chave e rangido (`cela_porta`).
- Testado só por render (título, história, fase e recompensa em EN e ZH). Áudio não foi ouvido por Claude.
- **Correção (11/12, noite):** `internationalization/locale/fallback="pt"` no project.godot. Sem isso o Godot caía no inglês quando o idioma era português (bug do primeiro deploy da v0.25).
- **Artes pintadas novas (ChatGPT do dono):** `revelacao.jpg`, `escolha.jpg` (lótus do lado do Refúgio trocado por martelo e bigorna, edição Seedream no ElevenLabs) e `pingente_luz.jpg` (sangue da lâmina do Baku e medalhão duplicado no peito do Ren removidos, mesma edição).

## v0.24 (11/12) — finais no estilo pintado (pedido do dono: cutscenes cinematográficas, não pixel art)
- bom_reforja.jpg e ruim_trono.jpg agora são imagens pintadas geradas no Higgsfield (gpt_image_2_6, referências: tetsu_morte para o estilo, ficha do Ren, Luke, Shin-Oni, aldeões). Conferidas: Luke com medalhão dourado, Ren coerente, sem sangue.
- O vídeo em pixel art do final bom saiu (VIDEO_URLS="nenhum|"); o cinematográfico está gerando no Higgsfield a partir da imagem nova. Até chegar, o quadro mostra a imagem.
- Downloads do Higgsfield (cloudfront) já funcionam na sessão.
- Pendentes no estilo pintado: revelação, escolha, Luke salvando Ren (pingente).

## v0.23 (11/12) — auditoria completa (revisor independente + render)
- Lógica: "Voltar ao Refúgio" escondido no Cerco/Trono/Memória (deixava o jogo sem saída); Tetsu fala na ordem certa (conversa dos 2 chefes antes das de Wu/Kairen); túmulo do Tetsu sem o martelo depois de "seis_chefes" (fala nova).
- Textos: ~140 falas convertidas para português do Brasil (você, pronome antes do verbo, gerúndio); dica do Xui não cita mais a Bocarra (que só vem depois dele); Xui sempre "ele"; linha do tempo ("séculos"), pai de Ren forjou as engrenagens, Luke trouxe as chaves, medalhão dourado (não jade), Mei verde, "Lua Vermelha"; falas que supunham a ordem dos chefes neutralizadas; botões ESPADA/CHUTE (tutorial do chute novo), "AVANÇAR" nos diálogos, "PULAR CENA" nas histórias; descrições de itens batem com o código.
- Imagens: abertura "Eram sete" e "selos rompidos" refeitas com as silhuetas dos 7 chefes reais (sprites do jogo); quadro do pingente (cicatriz) com Luke + medalhão brilhando + Baku recuando (PixelLab); arte do título sem o retângulo borrado.
- Vídeo: quadro 1 de cada final tem "video"; na web baixa video/<nome>.mp4 (VIDEO_URLS no build do Vercel). Sem o arquivo, mostra a imagem (plano B). Depois do vídeo o quadro volta como imagem e a narração continua.
- Não mexido (narração gravada): frases de stories.gd que o revisor apontou (abertura "mais antigo que os selos", luto "Cidade das Lâminas espera", sete_chefes "no que você vai se tornar", quatro_chefes "nos dois selos").
- PixelLab: 6 gerações até 16/12.
- Peso: as 39 imagens .jpg (histórias, título) passaram a ser importadas com compressão com perda leve (lossy 0,85) em vez de sem perda: 30 MB → 5,7 MB dentro do jogo, qualidade conferida por render.
- Pingente do Luke: cânone = medalhão dourado (assets/recortes-referencia/luke/Luke_pingente.png). A imagem tetsu_morte.jpg (do dono) mostra pingente verde — corrigir quando houver gerador de imagem.

## v0.22 (11/12) — narração PT-BR (voz do dono no MiniMax)
- Texto enxuto para o MiniMax em `docs/NARRACAO_MINIMAX_PT.md` (pausas `<#2#>` entre quadros e `<#3#>` entre cenas; legendas iguais à fala). O dono gerou com o narrador "Dublador épico".
- O áudio veio até "Vem ver no que você vai se tornar." (48 quadros: abertura → sete_chefes). Cortado pelas pausas (48 pausas, as de cena com ~3,4 s batem com as 11 trocas de cena) → `godot/assets/voz/<historia>_<n>.ogg` (Vorbis mono, 3,1 MB). Ritmo conferido: todos entre 9,8 e 13,6 caracteres/s.
- v0.22.1: o dono gerou o resto (revelação + 2 finais, 9 pausas = 10 quadros). Narração completa: 58 quadros, 4 MB. Os 2 quadros de "FIM" ficam sem voz (de propósito).
- Música abaixa para -18 dB enquanto o narrador fala. Som não testado (render sem áudio); conferir no celular.

## v0.21.1 (11/12) — vistoria de coerência (pedido do dono)
- Prólogo: o portão solto de lado saiu. Ren fica DENTRO da cela pintada no fundo (grades recortadas da arte e desenhadas na frente dele, Ren menor = lá no fundo); Luke traz as chaves, a porta da cela abre na dobradiça e Ren sai para a frente. Conferido quadro a quadro por render.
- Vistoria das 13 fases por render: a pedra de musgo (de floresta) aparecia em cidade, palácios e fortaleza → obstáculos próprios no PixelLab: caixotes de armas (Lâminas), baú laqueado (Zafir), leão de pedra (Lua Roxa), armaduras caídas (Fortaleza). Parede secreta do palácio de Xui virou painel laqueado rachado (`parede_<fase>.png`).
- Mantidos (coerentes): jaulas de bambu dos prisioneiros, espelhos, lanternas, estandartes, escala de Ren/Luke/inimigos.

## v0.21 (11/12) — 20 cenas novas de história (PixelLab) e base para vídeo/narração
- As 20 cenas que faltavam (abertura, cicatriz, vila, luto, cinco/seis/sete chefes, revelação, escolha, finais bom e ruim) foram feitas no PixelLab (`create_image_pro` 688x384, estilo de `refugio.png`, referências do Ren/Luke/Shin-Oni). Nenhuma imagem repete mais. Três refeitas por incoerência (arquitetura gótica na seita e no trono do Shin; Luke de pelo curto).
- Imagens das cenas aparecem inteiras (sem corte), como as do dono.
- Player de história: narração por quadro (`assets/voz/<historia>_<n>.ogg`, toca se existir) e cutscene em vídeo MP4 por cima do jogo na web (`video/<nome>.mp4`, baixado só na hora; toque pula). Ainda sem arquivos: o Higgsfield (teste grátis, 2 gerações por vez) deixou 2 imagens paradas na fila por mais de 40 min em 11/12.
- Teste: `--go story <id> --autostory` avança sozinho. Testado por render (EMULADO); não jogado no celular.

## v0.20 (29/11) — Fase final, revelação e dois finais (DEC-032)
- Fortaleza de Shin-Oni (sete salões dos pecados), chefe Shin-Oni em 3 fases, revelação do Ferreiro Antigo, sala da escolha jogável (bigorna x trono), finais bom e ruim. Cenário, chefe, trono, bigorna e ferreiro ajoelhado feitos no PixelLab; 2 músicas novas (MUSIC_URLS_7).
- Link de teste `?teste=fase9` (os sete vencidos, começa na fortaleza).
- Histórias revistas para não repetir imagens; 21 prompts para o dono em docs/PROMPTS_IMAGENS_FINAL_E_HISTORIA.md.
- Testado por render (EMULADO): fortaleza, luta, derrota → revelação → sala do trono → os dois finais. Não jogado no celular.

## v0.19.1 (29/11) — imagens do dono no jogo
- Inimigos próprios a partir das fichas do dono: Véu Carmesim (pétalas que encantam + corte de leque) e Guarda da Miragem (glaive; some em fumaça e reaparece atrás de Ren) em Zafir; Guarda Real da Lua (estocada de yari) e Arqueiro da Corte (flechas violeta, salta para trás) na Lua Roxa.
- Cenas "esperança" e "fortaleza" e pôster do Seiran nas histórias; retrato do Seiran novo.
- PixelLab: o `create_image_pro` passou a recusar tudo ("against policy", até uma maçã) em 29/11; os inimigos foram feitos com `create_image_pro_flash` + estilo do Ren, que funcionou.

## v0.19 (29/11) — Fase 7 Zafir (Shuyin) e Fase 8 Corte da Lua Roxa (Seiran) (DEC-031)
- Duas fases novas, abertas depois da morte do Tetsu (ordem livre com a Cidade das Lâminas). Cenários, chão, lanterna e estandarte, chefes e 8 ícones feitos no PixelLab no estilo do Ren; 4 músicas novas (variável secreta MUSIC_URLS_6).
- Mecânicas: lanternas do desejo (esquerda/direita trocadas) e estandartes da Soberba (lâminas da lua). Poderes Véu da Ilusão e Queda do Monarca; 6 itens.
- Histórias: 6 demônios = esperança; 7 = a fortaleza de Shin-Oni aguarda (fim da demo).
- Link de teste `?teste=fase7` (Mei também vencida; portas de Zafir e da Lua Roxa abertas). `?teste=fase6` também abre as três.
- Testado por render (EMULADO): fase, chefes em ciclo, poderes, recompensas, histórias e fluxo chefe → recompensa. Não jogado no celular ainda.
- Falta (dono): pôster do Seiran, fichas dos inimigos novos, cenas "esperança" e "fortaleza".

## v0.18.1–v0.18.3 (28/11) — acabamentos pedidos pelo dono
- v0.18.1: morte do Tetsu em tempo real (Executor ameaça o Luke, Tetsu entra na frente, sprites de golpe e queda); imagens da história inteiras.
- v0.18.2: martelo do túmulo em proporção.
- v0.18.3: túmulo refeito em vista lateral (monte de terra, pedras, martelo, fita vermelha, incenso; PixelLab, 10 gerações) — a arte antiga tinha base em perspectiva e parecia flutuar. Movido para a ponta esquerda do Refúgio, ao lado da forja (`tumulo_x` em levels.gd), fora do caminho das portas.

## v0.18 (28/11) — Fase 5 O Cerco do Refúgio, Fase 6 Cidade das Lâminas, arte e efeitos refeitos (DEC-030)
- **Fase 5 — O Cerco do Refúgio:** depois do 4º demônio, as Sete Casas queimam o Refúgio (fundo novo). Soldados e soldados da tocha (fogo em arco), jaulas com refugiados, emboscada. Chefe **o Executor das Sete Casas** (ficha do dono): varredura rente ao chão (pule), estocada que atravessa (role/apare), planta a naginata e respira (dano dobrado); fase 2 com flechas de fogo e reforços. Não é demônio, não conta como selo.
- **Morte do Tetsu:** derrotado, o Executor atira a naginata no Luke; Tetsu entra na frente e morre revelando que os selos foram forjados por artesãos e roubados pelas Casas, e que Ren é herdeiro, não culpado. Tela "luto"; no Refúgio o mestre vira um túmulo com o martelo (ATACAR: lembrar).
- **Fase 6 — Cidade das Lâminas (Inveja):** fundo novo; espelhos soltam o **reflexo de Ren** (copia o jeito dele: avanço e dois cortes); aliada Hana. Chefe **Mei Shian** (ficha AV-FIC-008): feixe do espelho (agache/defenda) → reflexos correndo rente ao chão (pule) → Lâmina da Inveja e fica exposta (dano dobrado). Poder **Reflexo do Ferreiro** (cópia violeta que repete os golpes por 8 s); itens Espelho de Obsidiana, Manto do Reflexo, Anel da Imitação. A demo termina depois dela.
- **Arte refeita no estilo do Ren** (fichas do dono via ChatGPT): servo do palácio, espírito do incenso, monge e ladrão — adultos e realistas, sem cara de minijogo.
- **Jaulas:** o mesmo aldeão está preso, sai e depois espera no Refúgio.
- **Efeitos de ataque lisos:** cortes, estocadas, anéis, faíscas, mãos de jade, sino e feixe agora são texturas suaves com brilho (tools/gerar_fx.py), no acabamento do "Ataque 1/2" da ficha do Ren.
- **Telas do Wu e do Kairen** mostram o pôster inteiro (corpo todo).
- **Links de teste:** `?teste=fase3`, `?teste=fase5`, `?teste=fase6`.
- **Músicas:** cerco, Executor, lâminas, Mei (PixelLab; MUSIC_URLS_5).
- **Pendente:** imagens de cena do ChatGPT (Refúgio em chamas, morte do Tetsu, túmulo) — o jogo usa imagens provisórias até chegarem.

## v0.17 (28/11) — Fase 3 Mosteiro de Wu e Fase 4 Porto de Qinglong (DEC-029)
- **Escopo pedido pelo dono:** só as duas próximas fases e os dois chefes, para revisar com calma. Abrem no Refúgio depois de Baku e Xui; a ordem entre elas é livre.
- **Mosteiro de Wu (Preguiça):** fundo e chão PixelLab; névoa da apatia no chão (Ren anda a 50%); sinos grandes que espantam a névoa por 10 s e atordoam quem está perto; inimigo novo **monge sonâmbulo** (lento, cajado longo) e a variante **monge do sino** (faz brotar névoa sob Ren e medita, dano dobrado), que ensina o Wu.
- **Porto de Qinglong (Avareza):** fundo e chão PixelLab; cais com vãos de água; **baús da cobiça** (dão cura e Ruptura, mas chamam dois ladrões); inimigo novo **ladrão de relíquias** (rápido, rouba Ruptura) e a variante **ladrão da mão de jade** (puxa Ren e fica curvado, dano dobrado), que ensina o Kairen.
- **Chefe Wu:** Sino do Vazio (névoa sob Ren + onda sonora) → três golpes de cajado bem avisados → meditação longa (dano dobrado). Fase 2: dois campos de névoa e ritmo mais curto. A Marcha Imóvel: anda devagar sem parar.
- **Chefe Kairen:** mãos espectrais que puxam (defesa ou rolamento escapam) → relíquias em arco (a Bocarra de Jade engole) → recua e se curva para recolher (dano dobrado); garra rápida se Ren encosta. Fase 2: três mãos, duas levas e um ladrão chamado de vez em quando.
- **Poderes novos:** Sino do Vazio (Wu, 35 de Ruptura: inimigos e projéteis em câmera lenta 5 s; chefe 2,5 s; elemento: sininho no cinto) e Mão Coletora (Kairen, 30: puxa e atordoa inimigos, recolhe itens e projéteis; elemento: braçadeira de jade).
- **Itens (1 de 3):** Wu — Rosário de Sinos (chute +1), Incensário da Apatia (imune à névoa e sem perda de Ruptura ao levar dano), Sandálias da Névoa (rolamento maior e esquiva mais fácil). Kairen — Luva de Alcance (katana +25%), Talismã de Apropriação (aparo perfeito cura 1), Anel da Coleta Infinita (+12 de Ruptura por inimigo).
- **História:** um aliado descendente de artesão por fase (Yuna, neta do fundidor de sinos; Velho Jun, cordoeiro) dá a pista de que os selos foram feitos pelo povo; falas de Wu, Kairen, Tetsu e do vulto. A tela de "dois chefes" deixou de ser o fim e aponta para as duas terras; a nova tela de "quatro chefes" encerra a demo com a fumaça sobre o Refúgio.
- **Fica para a próxima rodada (pedido do dono, uma etapa por vez):** o ataque das famílias à vila e a morte do Tetsu protegendo o Luke (gatilho de 4 chefes, docs/13).
- **Arte dos chefes:** das fichas oficiais AV-FIC-004 (Kairen) e AV-FIC-007 (Wu) no Drive, redesenhadas em pixel art limpa no estilo do sprite do Ren (o dono recusou a primeira versão, granulada).
- **Músicas:** fase e chefe de cada terra (PixelLab), na variável secreta MUSIC_URLS_4.

## v0.16 (17/11) — masmorra, Duelo do Ferreiro, golpe com retrato, Luke ao resgate (DEC-028)
- **Masmorra (novo começo):** depois da abertura, Ren está numa cela das Sete Casas (fundo novo PixelLab + porta de grades). O cão corre até a mesa do carcereiro, traz o molho de chaves na boca, Ren abre a cela e o segue escada acima até a cidade em chamas. O cercado de madeira saiu.
- **Duelo do Ferreiro:** antes de cada chefe, faixas pretas de cinema, os dois parados; ao sinal "!", ATAQUE (ou CHUTE) em até 0,5 s: Ren atravessa o chefe com um corte (15% da vida + postura). Cedo ou tarde demais: Ren leva o primeiro golpe.
- **Golpe com retrato (estilo KOF):** ao usar Fúria, Jade, Carmesim e no Corte da Tempestade, a tela congela meio segundo com o rosto do Ren e o nome do golpe.
- **Luke ao resgate:** uma vez por fase, quando Ren cairia, o Luke morde o inimigo (atordoa) e Ren volta com 3 de vida.
- **Lista de golpes** no menu de pausa.
- **Música de cada chefe:** Baku (taiko furioso) e Xui (valsa grotesca), PixelLab; cai na música geral de chefe se faltar.

## v0.15 (17/11) — música por fase, chutes legíveis, curativo do Luke, menino em tamanho real
- **Música própria por fase** (PixelLab, 1ª tomada de cada): Ferreiros (cidade em chamas), Vale das Torii (Ira), Palácio (Gula) e a Memória do portão. Links na variável secreta MUSIC_URLS_3; se faltar, cai na música geral de fase.
- **Chutes:** o quadro do impacto fica mais tempo na tela (0,6–0,7 s por chute em vez de ~0,3 s) e um arco branco marca o pé no acerto. A rasteira com a perna (PixelLab) saiu deformada e não entrou.
- **Luke:** o último chute do soldado abre um corte no pescoço (gotas discretas). Ren rasga um pedaço da faixa vermelha, ajoelha ao lado e amarra como curativo; é isso que vira o lenço dele. Falas reescritas.
- **Aldeões em altura real:** menino ~1,38 m (118 px), adultos 136–144 px, idosa 130, carregador 150.

## v0.14 (17/11) — som de volta, chutes e combos, aldeões novos, transformação com explicação (DEC-027)
- **Som:** a v0.13 ficou muda na web. Causa medida no Chrome (sinal zero na v0.13, sinal na v0.12): o filtro passa-baixa do barramento novo de música. Removido; a "música que reage" agora só muda o volume.
- **Chute:** botão novo (pé), à esquerda da espada; teclado U/Z, controle B (defesa foi para RB/RT). Cadeia de 3 chutes (alto, giratório, voadora) animada no PixelLab com esqueleto, também na Forma Carmesim.
- **Combos misturados:** espada-chute-espada = Lâmina Giratória; espada-espada-chute = Chute Ascendente; chute-chute-espada = Investida do Ferreiro; chute-espada-chute = Pisão do Trovão.
- **Aldeões:** 10 personagens novos no estilo do Ren, das fichas do dono (erveira, duas moças do arroz, carregador, idosa, mãe com bebê, mendigo, menino, pescador, velho de verde), com andar animado. Usados na fuga do portão, nos libertos das jaulas (andam embora), no Refúgio (alguns passeiam) e nos fantasmas da memória.
- **Barreiras naturais:** emboscada fechada por barricadas de toras com talismãs que caem do alto (e caem de novo no fim); névoa da Gula saindo de uma fenda, suave, com poste de aviso; selo de sangue com estacas, correntes e talismã. Dica aparece ao chegar perto (diz qual poder abre).
- **Vilão em vulto:** retrato do "???" e a abertura usam as artes do dono (vulto e montanha); memória do portão mostra a pintura do eixo partido; fim da demo mostra Ren e Luke diante do demônio.
- **Transformação:** Ren passa mal (coração acelerando, veias vermelhas saindo da marca, ajoelha), Xui reconhece "a vida de Arashi, a oferenda daquela noite" dentro dele, e o vermelho explode. Tetsu aprofunda no Refúgio (vale nas duas ordens de chefes).
- **Fúria:** sem fogo preso na mão; brasas sobem do chão em volta do corpo e o corte deixa rastro de fogo.
- **Primeiro plano:** sem colunas escuras de cima a baixo (pareciam defeito); agora galhos/cordões pendendo do alto e arbustos baixos.

## v0.13 (17/11) — peso no golpe, leitura, golpes novos, postura, flow e história amarrada (DEC-026)
- **Golpe:** pausa de impacto que cresce com a sequência, faíscas na direção do corte, corpo do inimigo tremendo, contador "N GOLPES" (estilo KOF).
- **Golpes novos:** cima + ATAQUE = corte anti-aéreo (joga o inimigo para cima); agachado + ATAQUE = rasteira (derruba); **segurar ATAQUE** depois do corte = golpe carregado (nível 1 dourado; nível 2 vermelho = **Corte da Tempestade**, com onda que viaja).
- **Postura do chefe:** barra dourada sob a vida; enche com golpes seguidos, aparos (muito) e esquivas perfeitas; cheia = chefe atordoado 2,4 s e dano +50%.
- **Leitura:** contorno escuro e luz de recorte nos personagens; fundo 18% mais escuro; inimigos inclinam o corpo para trás no aviso do golpe.
- **Profundidade:** primeiro plano em paralaxe por terra (postes com lanterna, bambus com corda sagrada, pilares com estandarte, pinheiros) e capim escuro na beira de baixo.
- **Bocarra de Jade:** efeito novo (mandíbula de dragão de jade com presas douradas, escamas girando, vórtice sugando, 8 contas); morde quando absorve.
- **Flow:** volta em ~1 s depois de cair; botão PULAR ▶▶ nos diálogos; música abafa quando está calmo e abre no combate; **emboscada** no meio do Vale e do Palácio (paredes de selo, 2 ondas, depois respiro com cura e Ruptura).
- **História:** silhueta do Shin-Oni na abertura; sussurro dele depois de cada chefe (ainda "???"); **memória jogável** da noite do portão depois do primeiro chefe; Tetsu explica a origem da Forma Carmesim na volta ao Refúgio; Luke **fareja** paredes secretas; cenário conta o pecado (servos acorrentados no Palácio, santuário quebrado e armas partidas no Vale).
- Correção: vencer o Xui primeiro não mostra mais o "fim da demo"; o fim só vem com os dois chefes.

## v0.12 (17/11) — combate estilo KOF: encostar não fere (DEC-025)
- Fim do dano por contato em todos os inimigos e chefes. Só golpes, projéteis, ondas e pisões ferem.
- Caixas de empurrão: Ren e inimigos não se atravessam; andando contra o inimigo, os corpos se empurram (chefes são mais pesados). Rolamento passa por baixo; pulo passa por cima.
- Baku e Xui: cair em cima de Ren virou um golpe ("pisão") com o mesmo aviso do salto.
- Espírito (palácio) antes só feria por contato e quase nunca acordava; agora acorda, brilha em aviso e dá um "toque gelado" (1 de dano), depois recua.
- "Esquiva perfeita" agora só vale contra golpes de verdade (antes atravessar o inimigo rolando contava).

## v0.11 (17/11) — proporção real em todos os assets
- Casas (~560 px), barracas e forja (~235–265), torii do Refúgio (~360, portas mais espaçadas), mesas do palácio na altura real; tabela na bíblia visual.
- Imagem desproporcional e de baixa qualidade (Ren com Luke enorme) substituída: `humildes` (soldados levando o povo, na abertura) e `ren_luke_estrada` (Ren e Luke pequeno deixando a cidade, na história do meio).

## v0.10 (17/11) — abertura explicada, música épica, Luke ganindo, caixas quebráveis, cidade mais viva
- Abertura: a seita dos mais ricos, a energia vital roubada (juventude, sorte, sucesso, poder) e o domínio sobre as mentes; 2 imagens novas (`riqueza`, `dominio`).
- Música épica nova na abertura (PixelLab), baixada no build como as outras (variável secreta `MUSIC_URLS_2`).
- Cena do cão: o soldado diz que gente ou cachorro tanto faz para o selo; Luke só gane e chora (efeitos PixelLab via `SFX_URLS`).
- Caixas quebráveis (podem soltar vigor ou Ruptura); cidade de Arashi com casas, barracas, forja, barris, carroça e cercas no plano do meio.

## v0.9 (16/11, 23h) — bíblia visual, escopo enxuto e história jogável (DEC-023, T-021)
- Chão de cada fase recortado do próprio fundo e alinhado com o piso pintado: personagens pisam no mesmo ambiente. Bíblia visual em `docs/BIBLIA_VISUAL.md`.
- Prisioneiros do pecado de cada terra em jaulas (3 no Vale, 3 no Palácio); libertos fogem, agradecem e aparecem no Refúgio com fala própria.
- 8 aldeões diferentes na fuga pelo portão; 4 refugiados em pose parada no Refúgio.
- Andar ou correr pelo direcional (polegar perto do centro anda; na borda corre; Shift no teclado); suporte a controle físico.
- Luke sem lenço no retrato até a cena do lenço (retrato da ficha oficial, olhos azuis); brilho azul no olho dos sprites do Luke.
- Escopo: fases curtas por terra, sem mapa conectado. Teste com 3 pessoas retirado (decisão do dono).

## v0.8 (16/11, noite) — coesão de cenário e música no título
- Pedido do dono: props desproporcionais e "flutuando", piso desconectado do fundo.
- Caixas e pedras refeitas de frente (sem perspectiva isométrica), arte sem sobras transparentes, sombras de contato sob blocos, props e personagens; piso tingido com a paleta de cada fase e névoa no pé do cenário ligando fundo e chão; altar trocado por lanterna de pedra na escala do Ren.
- Tela-título com "TOQUE PARA COMEÇAR": o navegador só libera o som após o 1º toque; a música do título (biblioteca PixelLab) toca a partir daí.
- Limite honesto: a solução definitiva é um tileset de chão feito para cada fundo (bíblia visual), ainda não feito.

## v0.7 (16/11, noite) — plano de game design (DEC-022, T-020)
- Ruptura (barra enche jogando bem), esquiva perfeita, aparo com sino, cansaço após a Forma Carmesim.
- Oni saltador e servo arremessador ensinam os chefes; 2 arranjos de inimigos sorteados por fase.
- Silêncio e impacto antes do chefe; recomeço rápido; conselho após 3 derrotas; Luke late antes do golpe perigoso.
- Altares de descanso; revisitar terras libertadas; segredos da névoa (Jade) e do selo carmesim (Forma Carmesim).
- Textos no tom do mundo; lendas do Tetsu; marcas de chefes vencidos no anel do retrato.
- Trios fixos de itens por chefe. Pôster oficial com o chefe final salvo (AV-POSTER-002).

## v0.6 (16/11, noite) — Forma Carmesim (T-018, aprovada pelo dono)
- Sprites da Forma Carmesim (cabelo prateado longo, marcas e olhos vermelhos, colete aberto) gerados como estado do mesmo Ren no PixelLab (`36f2ce1b`), 13 animações.
- Na luta contra Xui, ao chegar na metade da vida dele, a Forma Carmesim desperta sozinha (dano maior e mais velocidade até o fim da luta). Depois da vitória, Ren se perde nela; Luke late, o pingente brilha e o traz de volta. A partir daí a Forma Carmesim vira poder equipável (custa o ki cheio, dura 12 s).
- Corrigido: a chuva de comida e os espíritos da fase 2 do Xui não funcionavam (referência quebrada).
- Pôster com o novo chefe final: 2 versões geradas no Fenaky, aguardando escolha do dono (T-019).

## v0.5 (16/11, noite) — T-019a, terceiro retorno do dono (DEC-020)
- Abertura reescrita (maldição, sete pecados, selos em sete regiões, seita das Sete Casas, portões fechados para o sacrifício); legendas só avançam por toque.
- Prólogo jogável novo: Ren foge da cerca dos marcados, Luke (cão de rua com pingente) late e guia, soldado agride o cão e Ren o salva; cena do lenço; Ren abre o portão (sprite do portão aberto) e o povo foge; luta impossível contra a Ira; a luz do pingente repele Baku.
- Câmera mais próxima (zoom 1,2), tela-título inteira no celular, telhado flutuante virou toldo apoiado, esquiva com dois toques em DEFESA, queda do Ren deitada no chão, corrida com 10 quadros.
- Poderes sem trocar a cor da roupa: aura discreta + mão em chamas (Fúria) / contas de jade (Jade).
- Pendentes de aprovação do dono: Forma Carmesim (T-018) e pôster com o novo chefe final (T-019, DEC-021).

## v0.4 (16/11, noite) — T-017, segundo retorno do dono
- Chão das fases corrigido (metade das emendas não aparecia e ficava um vão escuro "pisável"); buracos agora têm borda de penhasco, escuridão e névoa; caixas assentadas no chão.
- Troca de cena protegida contra duplicação (fase/chefe duplicados); arenas menores e enquadradas inteiras na tela; menos chuva de comida e espíritos na luta do Xui.
- Morte de chefe com destruição: câmera lenta, explosões, corpo se desfazendo em brasas e a essência voltando ao selo (vaga para cutscene "fim_<chefe>").
- Combo de 5 golpes (corte, ascendente, estocada, corte rápido, golpe final) com 3 animações novas do Ren; andar enquanto defende.
- Botões ilustrados (PixelLab), direcional dourado, placa do poder com ícone, nome e "toque para trocar".
- Falas do Baku reescritas (mais curtas e marciais). Fundo do refúgio refeito sem pessoas.
- Pendente de decisão do dono: sprites da transformação (Forma Carmesim) — arte final de personagem, pede aprovação.

## v0.3 (16/11, tarde) — T-016, retorno do dono sobre a v0.2
- Câmera mais próxima (zoom 1,0). Botão **DEFESA** com aparo. Caixas, plataformas, blocos, chãos, portais e o Grande Portão com arte do PixelLab; coletáveis e itens com ícones; fogo/vapor/acertos com efeitos do PixelLab (VFX).
- História em escala de mundo (Sete Terras, sete selos, aldeia de Arashi, Refúgio) e falas épicas (DEC-019). 7 quadros novos de história em pixel art; Ren abre o Grande Portão jogando, no fim do tutorial.

## Novo nesta sessão (16/11) — T-015
- Jogo refeito em `godot/src/` com **sprites PixelLab fiéis às fichas (proporção adulta, DEC-017)**; protótipo desenhado por código arquivado em `godot/legacy/` (ignorado pelo Godot) → resolve DEC-010/T-005.
- Fluxo: tela-título (arte oficial) → 3 telas de texto + **storyboard** de imagens (vaga para a cutscene Higgsfield: `res://assets/video/abertura.ogv` toca no lugar se existir) → **Prólogo/tutorial no Distrito dos Ferreiros** (andar, pular, agachar sob a viga, combo, plataformas, salvar o Luke, Baku aparece e vence o Ren) → storyboard "cicatriz" → **Fase 1 Vale das Torii + chefe Baku** → vitória (poder + 1 de 3 itens) → **Vila de Arashi** (hub com Tetsu e 7 portais; só o Palácio de Xui abre) → **Fase 2 Palácio de Xui + chefe Xui** (parede rachada com segredo) → storyboard "dois chefes" + fim da demonstração.
- Poderes estilo Mega Man: **Golpe da Fúria** (Baku; investida que quebra parede) e **Bocarra de Jade** (Xui; engole projéteis e cura). Equipar troca as cores da roupa do Ren (shader) e acende uma aura. Itens: 6 no total, escolhe 1 de 3 por chefe; salvam em `user://`.
- HUD aprovado (v7) mantido + botão **PODER** em arco acima de ATACAR/PULAR (some sem poderes), retrato e barras estilo jogo de luta, barra do chefe, pausa.
- Cenários: 4 fundos PixelLab (`assets/bg`). Inimigos novos: Guarda das Sete Famílias, Oni de Brasa, Servo do Banquete, Espírito do Incenso; NPC mestre Tetsu. Créditos: `godot/assets/CREDITOS.md`.
- Som: SFX do Oculus Audio Pack 1 (CC BY 4.0, crédito na tela). Músicas (título, fase, chefe, vila) feitas no PixelLab; no link Web são baixadas no build do Vercel por variável secreta `MUSIC_URLS` (DEC-018).

## Implementado e confirmado
- Kit visual v1 (59 arquivos + prancha oficial do Ren) importado e verificado por script: `assets/`, `docs/09_AUDITORIA_KIT_v1.md` (EXECUTADO).
- Ajustes narrativos aprovados: `docs/02` e DEC-005.
- Protótipo Godot 4.4.1 Web (v7), `godot/`: andar, pular, agachar/andar agachado, atacar, Luke seguidor, 4 bonecos de treino, túnel baixo, controles de toque (direcional único deslizante + PULAR/ATACAR). Render conferido em Xvfb (EXECUTADO (EMULADO)); **dono jogou e aprovou a dinâmica** em 15/11.
- Documentos de controle do método criados (este arquivo, DECISOES, TAREFAS, HANDOFF, TESTES, APRENDIZADOS, MANIFESTO_ASSETS) e `docs/CONTROLES_E_CONVENCOES.md`.

## Em andamento
- T-003 (Portão V): GDD v0 pronto; cenário do distrito dos ferreiros gerado no Fenaky e aprovado pelo dono ("gostei"). Tela de título com o Ren foi **recusada pelo Fenaky** (rosto realista); próximo passo: dono gera fichas e telas do Ren no ChatGPT e envia.
- T-014 (acervo V4.4): 56 arquivos no Drive (7 como cópia sem perda); `kit.zip` redundante; cenário do Fenaky **pendente** (dono baixa e envia). Ver `docs/ACERVO_DRIVE.md`.

## Pendente / bloqueado
- Lote-piloto de animação do Ren (T-004): PixelLab conectado (avaliação de 40 gerações, nada gasto); aguarda ficha limpa do Ren (ChatGPT) e o "ok" do dono. Plano de ferramentas e custos: `docs/11_PLANO_DE_PRODUCAO_E_CUSTOS.md`.
- Personagens desenhados por código violam o método (DEC-010): substituir antes do Portão 1 (T-005).
- Sem menu, introdução, testes automáticos nem GitHub Actions (T-006, T-007).
- Botão de magia/poder e combos: pedidos do dono, sem especificação (T-008).
- Chefes com padrão fixo (estilo Mega Man) e itens que mudam a dificuldade sem combinação melhor: princípios aprovados (DEC-013), rascunho em `docs/10_CHEFES_E_BALANCEAMENTO.md`, especificação e planilha em T-013.
- Regra do dono (DEC-012): consultar e seguir o método geral (`PROMPT-MESTRE-CRIACAO-DE-GAMES-GAMES`) antes de criar.
- Sem revisão independente de T-001 e T-002.

## Testes recentes
- 2026-11-15, `88b1634`: headless sem erros; render Xvfb OK; dono aprovou no celular. FPS/carga/áudio NÃO TESTADOS. Detalhes em `docs/TESTES.md`.

## Próxima ação objetiva (16/11)
- Dono: jogar o link v0.2 no celular e dizer o que ajustar (dificuldade, tamanho dos personagens, controles, textos).
- IA: corrigir pelo retorno; cutscenes Higgsfield quando o dono assinar; vozes depois (ElevenLabs).

## Próxima ação objetiva (anterior, 15/11)
- Dono: baixar o cenário do Fenaky e enviar ao Drive (`03_CENARIOS_UI`); gerar no ChatGPT a ficha (frente/lado/costas) do Ren e mandar. IA: conferir a ficha, registrar no Drive (`01`) e no manifesto, e então propor o Ren piloto no PixelLab (custo antes).

## Atenção
Este arquivo não comprova conclusão sozinho. Fotos do dono e de Luke não entram no repositório público.
