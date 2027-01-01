# PEDIDOS DE IMAGEM — ARASHI VANGUARD (22/12/2026)

> **01/01/2027: nenhum pedido aberto.** P57 recebido, aprovado e no jogo (v0.45).
> **28/12/2026: nenhum pedido aberto.** As 5 correções de rosto de `PEDIDO_ROSTO_REN.md` foram entregues e integradas (v0.39).

> Ponte de imagens (regra do dono, 17/12): o Claude escreve aqui tudo o que falta; o dono manda o ChatGPT ler este arquivo, gerar e deixar no Drive; depois avisa o Claude, que confere e põe no jogo.
> Este arquivo substitui `docs/PROMPTS_IMAGENS_FINAL_E_HISTORIA.md` (29/11) para tudo o que ainda não foi feito.

Repositório: `andrervarella/ARASHI-VANGUARD-GAME`, branch **`dev`**. Todos os caminhos abaixo são desse repositório.

## Para o ChatGPT: como entregar
1. Gere **uma imagem por pedido**, na ordem da lista (P01, P02…). Se não der para fazer todas numa conversa, pare e diga até qual número chegou.
2. Salve cada imagem no Google Drive do dono, na pasta **`GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_22-12/`** (crie a pasta se não existir), com o **nome de arquivo exato** do pedido.
3. No fim, escreva a lista do que salvou e do que ficou faltando.

## Regras para TODAS as imagens (leia antes de gerar)
- **Ren Arashi** (protagonista): siga fielmente `assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png` — homem adulto de cabelo preto preso, barba curta, **cicatriz no rosto**, manto/quimono preto rasgado com faixa vermelha na cintura, katana. Proporção adulta realista.
- **Luke** (o cão do Ren): siga `assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png` e `assets/recortes-referencia/luke/Luke_pingente.png` — cão pequeno branco e caramelo, **olhos azuis**, lenço vermelho no pescoço, **medalhão DOURADO** (nunca verde, nunca jade).
- **Mestre Tetsu**: o velho ferreiro de cabelos e barba brancos de `godot/assets/story/tetsu_morte.jpg` (mas com o medalhão/pingente corrigido, ver P03).
- **Estilo das ilustrações de história**: pintura cinematográfica, a mesma de `godot/assets/story/esperanca.jpg`, `godot/assets/story/cerco.jpg` e `godot/assets/story/revelacao.jpg`. **Formato paisagem 16:9** (de preferência 1672x941).
- Personagens **inteiros** (sem cortar cabeça nem pés), **sem sangue**, **sem texto** escrito na imagem, sem marca d'água.
- Nada de arquitetura europeia/gótica: o mundo é feudal do leste asiático (madeira, telhados curvos, torii, lanternas).

---

## Prioridade 1 — o poder novo (Corrente do Ferreiro)

### P01 · `ren_corrente_folha.png` — sprite do Ren lançando a corrente (pixel art)
**Para que serve:** animação do Ren quando usa o poder novo "Corrente do Ferreiro" (ele lança uma corrente com gancho que puxa os inimigos). O jogo desenha a corrente longa por código; o sprite só precisa do Ren e do pedaço da corrente na mão.
**Referências:** `godot/assets/sprites/ren/attack_02.png` e `godot/assets/sprites/ren/idle_00.png` (o tamanho e o estilo de pixel art que o jogo usa) + a prancha oficial do Ren.
```
Crie uma folha de sprites em pixel art do personagem Ren Arashi, no MESMO estilo, mesma paleta, mesmo contorno e mesma densidade de pixel dos sprites godot/assets/sprites/ren/attack_02.png e godot/assets/sprites/ren/idle_00.png do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev), e com o visual da prancha assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png. Vista de lado, Ren virado para a DIREITA, corpo inteiro, pés no chão na mesma altura em todos os quadros. Ação: lançar uma corrente de ferro com um gancho de ferreiro na ponta (uma fita vermelha de talismã amarrada perto do gancho), em 4 quadros lado a lado, cada quadro num quadrado do mesmo tamanho: 1) Ren gira a corrente para trás, braço direito recuado, a katana embainhada na cintura; 2) passo à frente, braço indo para a frente, lançando; 3) braço todo estendido para a direita, a corrente saindo da mão e cortada na borda direita do quadro (o resto da corrente o jogo desenha); 4) Ren puxa de volta com força, corpo inclinado para trás, mão fechada segurando a corrente. Personagem grande ocupando quase toda a altura do quadro. Fundo verde chapado #00FF00 em todos os quadros, sem sombra no chão, sem texto.
```

### P02 · `forja_corrente.jpg` — cena de história: Ren forja a corrente
**Para que serve:** a cena em que o Ren ganha o poder. Depois do Cerco, com o mestre Tetsu morto, ele forja na bigorna do mestre uma corrente feita com as correntes dos selos que as Sete Casas cravaram em volta do Refúgio.
**Referências:** prancha oficial do Ren, ficha do Luke, `godot/assets/story/tumulo.jpg` (túmulo do Tetsu), `godot/assets/story/forja.jpg`.
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg e godot/assets/story/tumulo.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena noturna na forja do Refúgio das montanhas, depois do incêndio: Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) ajoelhado diante da bigorna do falecido mestre Tetsu, martelando com força uma longa corrente de ferro em brasa; ao lado dele, um monte de correntes velhas e estacas de madeira com talismãs vermelhos rasgados (as correntes de selo que os inimigos usaram para cercar a vila); na ponta da corrente nova, um gancho de ferreiro e uma fita vermelha de talismã. Faíscas laranjas iluminam o rosto determinado dele (com a cicatriz). Ao fundo, o túmulo de pedras do mestre com o martelo e a faixa vermelha. O cãozinho Luke (referência fiel: assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, olhos azuis, lenço vermelho, medalhão dourado) sentado olhando. Personagens inteiros. Sem sangue, sem texto.
```

---

## Prioridade 2 — correção e quadros das cutscenes em vídeo
Estas imagens também servem de quadro inicial/final para os vídeos que o dono faz no Google Flow (prompts de vídeo no fim deste arquivo).

### P03 · `tetsu_morte.jpg` — corrigir a imagem que já existe
**Para que serve:** a cena da morte do mestre Tetsu. A imagem atual (`godot/assets/story/tetsu_morte.jpg`) está boa, mas o pingente do Luke está verde; no jogo ele é **dourado**.
```
Refaça a imagem godot/assets/story/tetsu_morte.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev) mantendo TUDO igual (mesma composição, mesmas pessoas, mesma luz, mesmo estilo de pintura, formato 16:9 1672x941), mudando só uma coisa: o pingente do cãozinho Luke passa a ser um medalhão DOURADO redondo, como em assets/recortes-referencia/luke/Luke_pingente.png. Nada verde no pescoço do cão. Sem texto.
```

### P04 · `c3_ren_derrotado_inicio.jpg` — quadro inicial da cutscene "Ren derrotado pela Ira"
**Para que serve:** começo do vídeo da derrota do Ren para o Baku (o quadro final já existe: `godot/assets/story/pingente_luz.jpg`).
**Referências:** prancha do Ren, `assets/referencias-aprovadas/chefes/Baku_Ira_original.png`, ficha do Luke, `godot/assets/story/pingente_luz.jpg` (para combinar luz e cenário).
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo, mesmo cenário e mesma luz de godot/assets/story/pingente_luz.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: noite de chuva, campo de batalha sob torii vermelhos; Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) caído de costas na lama, ferido e sem forças, a katana fora da mão; de pé sobre ele, o demônio Baku, General da Fúria (referência fiel: assets/referencias-aprovadas/chefes/Baku_Ira_original.png), enorme, erguendo a lâmina para o golpe final, olhos em brasa. Mais atrás, o cãozinho Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, medalhão dourado ainda apagado) correndo na direção deles. Lâmina limpa, sem sangue. Personagens inteiros. Sem texto.
```

### P05 · `c4_tetsu_inicio.jpg` — quadro inicial da cutscene "Morte do Mestre Tetsu"
**Para que serve:** começo do vídeo do Cerco do Refúgio; o quadro final será a `tetsu_morte.jpg` corrigida (P03).
**Referências:** `godot/assets/story/tetsu_morte.jpg` (Tetsu e o lugar), `assets/referencias-aprovadas/chefes/Executor_Sete_Casas_ficha.png`, `godot/assets/story/cerco.jpg`.
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de godot/assets/story/cerco.jpg e godot/assets/story/tetsu_morte.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: a vila do Refúgio em chamas à noite; o velho mestre ferreiro Tetsu (o mesmo de godot/assets/story/tetsu_morte.jpg, cabelos e barba brancos) de pé na frente de crianças e aldeões assustados, segurando o martelo de forja em guarda; diante dele avança o Executor das Sete Casas (referência fiel: assets/referencias-aprovadas/chefes/Executor_Sete_Casas_ficha.png) com a arma erguida, soldados com tochas atrás. Tensão antes do golpe, sem mostrar o golpe nem sangue. Personagens inteiros. Sem texto.
```

### P06 · `c5_carmesim_inicio.jpg` — quadro inicial da cutscene "Forma Carmesim"
**Para que serve:** começo do vídeo da transformação; o quadro final é o P13 (`forma_carmesim.jpg`).
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/baku2.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: no salão do palácio do demônio Xui (referência: assets/referencias-aprovadas/chefes/Xui_Gula_original.png, ao fundo, gigante e ameaçador), Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) ajoelhado e ofegante, uma mão no chão e a outra no peito, a cicatriz do rosto começando a brilhar vermelho como a lua e a primeira faísca de aura vermelha surgindo nos ombros; o cãozinho Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, medalhão dourado) recuando assustado. Personagens inteiros. Sem sangue, sem texto.
```

---

## Prioridade 3 — trocar as cenas de história que ainda estão em pixel art provisória
Hoje estas cenas usam imagens provisórias em pixel art (`godot/assets/story/<nome>.png`). A versão pintada entra no lugar delas. Os textos de cada cena estão em `godot/src/stories.gd`, se precisar do contexto.

### P07 · `bom_portao.jpg` — final bom (também quadro final do vídeo do final bom)
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/esperanca.jpg e godot/assets/story/bom_reforja.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: amanhecer dourado, o grande portão da cidade de Arashi aberto e em paz; o povo voltando para casa com trouxas e crianças; Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) caminhando com o povo, o rosto agora SEM cicatriz, sereno; o cãozinho Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, lenço vermelho, medalhão dourado) pulando feliz ao lado. Personagens inteiros. Sem texto.
```

### P08 · `bom_epilogo.jpg` — epílogo do final bom
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/forja.jpg e godot/assets/story/esperanca.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena de epílogo, tarde tranquila: Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png), sem cicatriz, ensina duas crianças a segurar o martelo numa forja simples; ao lado, o túmulo de pedras do mestre Tetsu com o martelo e a fita vermelha, agora coberto de flores; o cãozinho Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, medalhão dourado) dorme ao sol. Personagens inteiros. Sem texto.
```

### P09 · `ruim_luke.jpg` — final ruim (também quadro final do vídeo do final ruim)
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/fortaleza.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: o cãozinho Luke (referência fiel: assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, olhos azuis, lenço vermelho) sozinho numa estrada de montanha à noite, olhando para trás, para a fortaleza de sete torres acesas sob a lua vermelha; o medalhão dourado no pescoço dele está apagado, sem brilho. Folhas vermelhas ao vento. Triste e silencioso. Corpo inteiro. Sem texto.
```

### P10 · `ruim_ciclo.jpg` — fim do final ruim
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/cerco.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: muitos anos depois, em outra cidade, soldados das Sete Casas fecham um grande portão de madeira sob a lua vermelha e marcam a testa do povo; no meio da multidão, um jovem ferreiro desconhecido (não é o Ren) olha para cima com raiva, e aos pés dele late um cãozinho branco e caramelo com um medalhão dourado brilhando. O ciclo recomeça. Personagens inteiros. Sem texto.
```

### P11 · `shin_memoria.jpg` — a lembrança do Shin-Oni
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, com cores desbotadas em tons de sépia e vermelho, como uma lembrança muito antiga, no estilo de godot/assets/story/portao_eixo.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: séculos atrás, um jovem ferreiro de cabelos escuros (parecido com o Ren, com a mesma cicatriz, mas com roupas de época mais antigas) força com correntes as engrenagens de um grande portão de cidade sob a lua vermelha; ao lado dele, um cãozinho branco e caramelo com um medalhão dourado no pescoço, igual ao do Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png). Corpo inteiro. Sem texto.
```

### P12 · `tetsu_forja.jpg` — o mestre na forja
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/forja.jpg e godot/assets/story/tetsu_morte.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: o velho mestre ferreiro Tetsu (o mesmo velho de cabelos e barba brancos de godot/assets/story/tetsu_morte.jpg) trabalhando sozinho na forja do Refúgio das montanhas à noite, martelando uma lâmina incandescente, olhar sábio e cheio de segredos; faíscas, pinheiros ao fundo. Corpo inteiro. Sem texto.
```

### P13 · `forma_carmesim.jpg` — a Forma Carmesim (também quadro final do vídeo da transformação)
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/baku2.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev), no mesmo salão de c5_carmesim_inicio (palácio do demônio Xui). Cena: Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) de pé, transformado na Forma Carmesim: aura vermelha como a lua envolvendo o corpo, a cicatriz do rosto brilhando, veias rubras pelos braços, olhos vermelhos, a katana em brasa vermelha. Corpo inteiro. Sem sangue, sem texto.
```

### P14 · `selos_forjados.jpg` — a lenda dos selos
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/forja.jpg e godot/assets/story/familias.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena lendária, há muito tempo: gente simples do povo forja os sete selos — ferreiros batendo correntes de aço consagrado, fundidores derramando um sino de bronze, tecelãs tecendo um véu, canteiros talhando pedras, um polidor de espelho; sacerdotes erguem um torii ao fundo. Sete brilhos de cores diferentes. Sem texto.
```

### P15 · `seita.jpg` — as Sete Casas
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/familias.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: salão secreto à luz de velas; sete nobres ricos das Sete Casas, com quimonos luxuosos e máscaras de meia-face, reunidos em círculo em volta de um selo de pedra brilhando vermelho, sorrindo com ganância. Sombrio. Sem texto.
```

### P16 · `luke_grades.jpg` — Luke encontra o Ren preso
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/cerco.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena noturna numa masmorra de pedra: Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) preso atrás das grades de uma cela de madeira e ferro, com uma marca de sacrifício pintada na testa; do lado de fora, um cãozinho de rua branco e caramelo, magro e sem lenço, Luke (assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png, olhos azuis, medalhão dourado começando a brilhar), com um molho de chaves na boca. Personagens inteiros. Sem texto.
```

### P17 · `selos_rompidos.jpg` — os selos se partem
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/demonios.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: sete selos de pedra espalhados por um vale de montanhas se partem ao mesmo tempo, cada um soltando um raio de luz de cor diferente (vermelho, jade, violeta, dourado, esmeralda, rosa, roxo) que sobe ao céu sob a lua vermelha. Sem personagens. Sem texto.
```

### P18 · `reconstrucao.jpg` — depois do incêndio
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/esperanca.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: manhã cinzenta depois do incêndio; os sobreviventes do Refúgio das montanhas reerguem barracas queimadas, carregam madeira e água, uma criança segura a faixa vermelha do mestre Tetsu. Luto e força. Personagens inteiros. Sem texto.
```

### P19 · `marcas_ren.jpg` — as marcas dos pecados no Ren
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/ren_luke.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: plano de meio corpo de Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) à noite junto a uma fogueira, olhando o próprio braço e peito, onde marcas de cinco pecados brilham em cores diferentes (vermelho, jade, violeta, dourado, esmeralda); expressão preocupada; o cãozinho Luke (lenço vermelho, medalhão dourado) encosta a cabeça na perna dele. Sem texto.
```

### P20 · `shin_trono.jpg` — Shin-Oni observa
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/shin_sombra.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: dentro da fortaleza, o demônio Shin-Oni (referência fiel: assets/referencias-aprovadas/chefes/Shin_Oni_corpo_AV-FIC-013.png) sentado num trono negro no escuro, sorrindo, olhando uma bacia de água onde aparece a imagem pequena do Ren; sete chamas coloridas em volta. Corpo inteiro. Sem texto.
```

### P21 · `aliados_selos.jpg` — os aliados trazem os selos
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/esperanca.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: na entrada do Refúgio das montanhas, aliados chegam trazendo objetos dos selos: uma tecelã com um véu de seda, um canteiro com uma pedra gravada de nomes, um velho cordoeiro com uma corrente, uma moça com um pequeno sino de bronze, uma mulher com um caco de espelho (veja assets/referencias-aprovadas/npcs/grade_sacerdotisa_velho_ferreiro_mercadora.png e assets/referencias-aprovadas/npcs/velho_sino_cajado_ficha.png). Ren Arashi (prancha oficial) os recebe com o cãozinho Luke. Personagens inteiros. Sem texto.
```

### P22 · `sete_marcas.jpg` — as sete marcas
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no estilo de godot/assets/story/demonios.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev). Cena: Ren Arashi (referência fiel: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png) de pé no alto de um penhasco à noite, de frente, com sete marcas brilhando no peito em sete cores (vermelho, jade, violeta, dourado, esmeralda, rosa, roxo); atrás dele, as silhuetas fantasmagóricas dos sete demônios vencidos (veja assets/referencias-aprovadas/chefes/AV-POSTER-002_chefes_chefe_final_v3.png). Corpo inteiro. Sem texto.
```

---

## Lote 2 (25/12/2026) — as 12 cenas que ainda estão em pixel art
**Para que serve:** deixar todas as cenas da história no mesmo estilo pintado (hoje 12 ainda são pixel art provisória e destoam das outras). Salvar no Drive em **`GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_25-12/`**, com o nome exato.

> **Regra deste lote:** quando a descrição da cena disser uma luz, um céu ou uma roupa diferente das regras gerais do começo do arquivo, **vale a descrição da cena** (revisado em 27/12/2026).

### P23 · `mapa.jpg` — o mapa das Sete Terras
**Onde entra:** Abertura: "Houve um tempo em que as trevas cobriram as Sete Terras."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, penumbra com luz de brasa, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: um mapa antigo pintado em pergaminho escuro, visto de cima e um pouco em perspectiva, mostrando sete regiões (montanhas com torii, um palácio, um mosteiro na montanha, um porto, uma cidade de lâminas, um deserto de lanternas, uma corte sob lua roxa), com uma névoa negra e vermelha avançando sobre ele e sete pontos de brasa marcando as terras. Sem nenhum nome ou letra escrita no mapa.
```

### P24 · `ritual.jpg` — o ritual de sacrifício
**Onde entra:** Abertura: "Do coração corrompido dos homens nasceu uma maldição... Sacrificando vidas diante dos selos, eles bebiam a força dos sacrificados."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: um grande selo de pedra com cordas sagradas (shimenawa) e correntes num pátio de templo à noite; sete figuras encapuzadas de túnicas escuras com brasões dourados das Sete Casas estendem as mãos; um brilho vermelho sobe do selo; ao redor, silhuetas de prisioneiros ajoelhados vistos de longe, sem violência explícita.
```

### P25 · `sete_silhuetas.jpg` — os sete demônios
**Onde entra:** Abertura: "Eram sete. Cada um trazia na carne um pecado: Ira, Gula, Preguiça, Avareza, Inveja, Luxúria e Soberba."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: sete silhuetas gigantes de demônios lado a lado contra um céu de lua vermelha, só em contraluz com contornos de brilho, cada uma com uma cor de aura (vermelho da Ira, verde da Gula, violeta da Preguiça, dourado da Avareza, verde-espelho da Inveja, rosa da Luxúria, roxo da Soberba). Use as silhuetas dos chefes do pôster godot/assets/story/demonios.jpg como guia de forma. Formato que funcione também como fundo de tela (centro um pouco mais escuro).
```

### P26 · `riqueza.jpg` — a riqueza das Sete Casas
**Onde entra:** Abertura: "Quanto mais vidas ofereciam, mais ricos ficavam. E maior se tornava a sua fome."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: um salão luxuoso de uma das Sete Casas, mesas com ouro, joias e banquete exagerado, nobres de quimonos ricos com brasões dourados rindo; pelas janelas de papel, ao fundo, a cidade pobre e escura sob a lua vermelha.
```

### P27 · `dominio.jpg` — o domínio sobre as mentes
**Onde entra:** Abertura: "A energia roubada lhes deu domínio sobre as mentes. O povo obedecia de olhos baixos, sem saber por quê."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: uma rua de cidade feudal, o povo em fila de cabeça baixa e olhar vazio, fios finos de luz vermelha saindo das testas e subindo até uma varanda alta onde um senhor das Casas observa com o brasão dourado no peito.
```

### P28 · `humildes.jpg` — os humildes que desaparecem
**Onde entra:** Abertura: "Em noites sem lua, os humildes desapareciam. O povo chamava aquilo de lenda. Não era lenda."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite fechada SEM lua no céu, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: um beco pobre de casas de madeira numa noite sem lua, uma lanterna caída e apagada no chão, uma porta aberta, sombras encapuzadas levando silhuetas para a névoa ao fundo, sem violência explícita; clima de medo e silêncio.
```

### P29 · `aldeia.jpg` — a cidade de Arashi e o ferreiro
**Onde entra:** Abertura: "Na cidade de Arashi, ao pé das montanhas, vivia Ren, o ferreiro. Seu pai forjou as engrenagens dos portões."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, entardecer dourado, SEM lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Ren Arashi fiel a assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png (homem adulto, cabelo preto preso, barba curta; nesta cena ainda SEM a cicatriz no rosto, porque ele só a ganha depois; roupa simples de ferreiro com avental de couro, sem manto rasgado e sem katana). Cena: entardecer na cidade de Arashi ao pé das montanhas, Ren trabalhando na bigorna de uma forja aberta para a rua, faíscas; ao fundo, os grandes portões da cidade com engrenagens de ferro enormes. Pessoas simples passando. Clima de paz antes da tragédia.
```

### P30 · `lua_vermelha.jpg` — a noite da Lua Vermelha
**Onde entra:** Abertura: "Até que, numa noite de Lua Vermelha, as Casas decidiram oferecer ao selo da Ira uma cidade inteira." (também é o quadro do vídeo da abertura)
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: a cidade de Arashi vista do alto à noite, uma lua vermelha enorme no céu, tochas das tropas das Sete Casas cercando os muros, estandartes com brasões dourados; os portões começando a fechar.
```

### P31 · `portao_trancado.jpg` — os portões trancados
**Onde entra:** Abertura: "Os portões foram fechados. O povo foi arrastado para a praça e marcado na testa para o sacrifício."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: os grandes portões de madeira e ferro de Arashi fechados com correntes por soldados das Sete Casas; na praça, o povo reunido de joelhos com uma marca vermelha brilhando na testa; lua vermelha no céu; sem violência explícita.
```

### P32 · `fuga.jpg` — o povo foge para as montanhas
**Onde entra:** História depois da primeira luta: "Enquanto Ren enfrentava a Ira, o povo de Arashi fugia rumo às montanhas."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite, lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: uma longa fila de pessoas (famílias, idosos, crianças, artesãos) saindo pelos portões abertos de Arashi e subindo uma trilha de montanha com lanternas e trouxas, a cidade com brilho vermelho ao fundo, lua vermelha; sensação de esperança e urgência.
```

### P33 · `ren_luke_estrada.jpg` — Ren apontado como culpado
**Onde entra:** História: "E as Sete Casas, para esconder o próprio crime, apontaram um único culpado: Ren Arashi."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, amanhecer cinzento, SEM lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Ren Arashi fiel a assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png (homem adulto, cabelo preto preso, barba curta, cicatriz no rosto, manto preto rasgado, faixa vermelha, katana). Luke fiel a assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png e assets/recortes-referencia/luke/Luke_pingente.png (cão pequeno branco e caramelo, olhos azuis, lenço vermelho, medalhão DOURADO). Cena: Ren e Luke caminhando sozinhos numa estrada de montanha ao amanhecer cinzento, de costas para a câmera em três quartos; num poste à beira da estrada, um cartaz de procurado com o rosto do Ren desenhado (sem letras legíveis) e o brasão dourado das Sete Casas.
```

### P34 · `refugio.jpg` — o Refúgio nas montanhas
**Onde entra:** História: "Nas montanhas, os sobreviventes de Arashi ergueram um refúgio entre os pinheiros."
```
Crie uma ilustração cinematográfica 16:9 (1672x941) do jogo ARASHI VANGUARD, no mesmo estilo de pintura de godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg do repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev): pintura digital cinematográfica, noite de lua clara comum, SEM lua vermelha, cores ricas com vermelho e dourado em pontos focais, mundo feudal do leste asiático (madeira, telhados curvos, torii, lanternas). Sem texto, sem sangue, sem marca d'água, personagens inteiros. Cena: um pequeno vilarejo improvisado entre pinheiros nas montanhas, cabanas de madeira, fogueiras, lanternas, pessoas trabalhando juntas, uma forja simples com fumaça ao fundo (a forja do mestre Tetsu), neblina e lua clara no céu; clima de recomeço.
```

> Para o Claude: quando chegarem, apagar o `.png` provisório do mesmo nome em `godot/assets/story/` (o jogo procura o `.png` antes do `.jpg`) e trocar `demo_fim.gd` para o fundo `sete_silhuetas.jpg`.

---

## Lote 3 (27/12/2026) — P35 a P49, da auditoria completa
**Situação do Lote 2 em 27/12:** recebidas **0 de 12**. A pasta `pedidos_25-12/` está vazia (o ChatGPT teve erro 503) e os arquivos não estão em outro lugar do Drive nem do repositório. Primeiro entregar, depois gerar.

Salvar em **`GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_27-12/`**. O jogo já procura os nomes abaixo; enquanto não chegam, mostra a imagem antiga.

| Pedido | Arquivo | Por que é preciso |
|---|---|---|
| P35 | `bom_reforja.jpg` (edição) | mostra 5 fragmentos; a história diz sete. Também é o quadro inicial do vídeo C6 |
| P36 | `ren_luke_juntos.jpg` | a atual corta o Luke, e a frase é sobre ele |
| P37 | `luke_traz_de_volta.jpg` | a atual corta a cabeça do Ren |
| P38 | `selos_adormecidos.jpg` | recorte de baixa resolução, sem nenhum selo |
| P39 | `dois_selos.jpg` | mostra o Xui bebendo, com o texto dizendo que ele caiu |
| P40–P44 | `selo_preguica`, `selo_avareza`, `selo_inveja`, `selo_luxuria`, `selo_soberba` (.jpg) | hoje são pôsteres em pé com título escrito e laterais borradas |
| P45 | `casas_fogem.jpg` | hoje mostra um banquete, com o texto dizendo que fugiram |
| P46 | `forja_refugio.jpg` | baixa resolução e lugar errado |
| P47 | `povo_ergue_olhar.jpg` | hoje repete o povo de cabeça baixa, o contrário do texto |
| P48 | `heranca_ren.jpg` | recorte de pôster com um rosto cortado ao fundo |
| P49 | `guarda.jpg` (retrato 1024x1024) | único falante sem retrato |

**Entrega conferida em 27/12, 18h:** P35 a P46 recebidas, aprovadas e no jogo (originais no Drive, `pedidos_27-12/`). Faltam P47, P48, P49 e todo o Lote 2 (P23 a P34). Ressalva pequena: no P41 a faixa da roupa do Kairen tem rabiscos parecidos com letras, sem leitura; não pede refação.

### Prompt único (Lote 2 + Lote 3)
```
Você é o artista de imagens do meu jogo ARASHI VANGUARD. Repositório: andrervarella/ARASHI-VANGUARD-GAME, branch dev. Todos os caminhos de referência abaixo são desse repositório: abra cada um antes de gerar. Se não conseguir abrir algum, pare e me peça o arquivo; não invente a aparência. Gere uma imagem por vez, na ordem, sem perguntar entre uma e outra. Se não couber tudo, pare e diga até qual número chegou.

=== PARTE A — ENTREGAR AS 12 QUE VOCÊ JÁ GEROU (P23 a P34) ===
Nenhuma chegou ao Drive (deu erro 503). NÃO gere de novo as que já existem nesta conversa: entregue os arquivos originais.
Destino: Drive, GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_25-12/
Nomes exatos: P23 mapa.jpg | P24 ritual.jpg | P25 sete_silhuetas.jpg | P26 riqueza.jpg | P27 dominio.jpg | P28 humildes.jpg | P29 aldeia.jpg | P30 lua_vermelha.jpg | P31 portao_trancado.jpg | P32 fuga.jpg | P33 ren_luke_estrada.jpg | P34 refugio.jpg
Se o Drive falhar de novo, entregue aqui na conversa um link de download para cada arquivo, com o nome certo (ou um .zip com todos). Só diga "salvo" depois de abrir a pasta e ver o arquivo lá. Se alguma tiver se perdido, refaça só ela com o prompt do mesmo número em docs/PEDIDOS_DE_IMAGEM.md.

Antes de entregar, corrija por EDIÇÃO (mantendo o resto da imagem igual):
- P27 dominio.jpg: um fio de energia vermelha está interrompido. Cada fio deve ir, sem falha, da testa de uma pessoa até a varanda do senhor das Casas.
- P29 aldeia.jpg: uma mão do Ren está escondida na bigorna. Mostre as duas: uma segura o martelo, a outra segura a peça em brasa com uma tenaz; cinco dedos em cada, a peça apoiada na bigorna. Ren SEM cicatriz, roupa de ferreiro com avental, sem katana.
- P29 e P33: compare o Ren com assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png (rosto, cabelo preto preso, barba, proporção adulta). Corrija se estiver diferente. No P33 ele TEM a cicatriz.
- P33: compare o Luke com assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png e assets/recortes-referencia/luke/Luke_pingente.png (tamanho pequeno, focinho, pelo desgrenhado branco com manchas caramelo, olhos azuis, lenço vermelho, medalhão dourado). Corrija se estiver diferente.
- P29, P30, P31 e P32 mostram o MESMO portão: folhas de madeira avermelhada com ferragens, engrenagens de ferro grandes, telhado de telhas curvas, muros de pedra com reboco. Referências: godot/assets/story/portao_eixo.jpg e godot/assets/props/portao.png. Aberto só no P32. Corrija a que destoar.
Exceções que devem continuar: P28 sem lua; P33 amanhecer cinzento; P34 lua clara comum.

=== PARTE B — 15 IMAGENS (P35 a P49) ===
Destino: Drive, GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_27-12/
Formato: JPG de qualidade máxima, 16:9, 1672x941. Exceção: P49, quadrado, 1024x1024.

REGRAS DE TODAS
- Estilo: pintura digital cinematográfica igual a godot/assets/story/esperanca.jpg, godot/assets/story/selos_forjados.jpg e godot/assets/story/luke_grades.jpg. Mundo feudal do leste asiático. Nada de pixel art, anime ou arquitetura europeia.
- Sem texto, letras, logo, moldura ou marca d'água. Sem sangue. Uma cena única que ocupa a largura toda, sem laterais borradas e sem montagem.
- Personagens principais inteiros, sem cortar cabeça nem pés. Nada importante nos 15% de baixo, porque a legenda fica ali.
- REN: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png. Homem adulto, cabelo preto preso, barba curta, cicatriz no rosto (no mesmo lado da prancha), manto preto rasgado, faixa vermelha, katana.
- LUKE: assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png e assets/recortes-referencia/luke/Luke_pingente.png. Cão pequeno, branco com manchas caramelo, olhos azuis, lenço vermelho, medalhão DOURADO redondo com cruz.
- ALIADOS: iguais aos de godot/assets/story/aliados_selos.jpg. Da esquerda para a direita: Leila (véu), Goro (pedra), Jun (corrente), Yuna (sino), Hana (chapéu e espelho).
- SELOS: discos de pedra entalhada iguais aos de godot/assets/story/selos_rompidos.jpg, mas inteiros. As sete cores: vermelho, jade, violeta, dourado, esmeralda, rosa e roxo.
- Demônios vencidos aparecem só como espírito translúcido adormecido, sem ferimento.

P35 · bom_reforja.jpg (EDIÇÃO de godot/assets/story/bom_reforja.jpg)
Uso: final bom, "Ren martelou os sete fragmentos até virarem um só selo".
Problema: só aparecem 5 fragmentos. Cena: mantenha tudo igual (Ren, Luke, aliados, bigorna, forja, luz de brasa à noite) e deixe exatamente SETE fragmentos em volta do selo dourado, um de cada cor da lista, cada um com seu fio de luz. Amplie para 1672x941.
Conferir: contar 7 fragmentos; rostos iguais aos do original.

P36 · ren_luke_juntos.jpg
Uso: "Agora, ao lado de Luke, vai caçar cada um deles". A atual corta o Luke para fora do quadro.
Cena: Ren e Luke lado a lado, inteiros, de frente em três quartos, no alto de uma rocha. Ren com a mão no cabo da katana embainhada, olhar decidido; Luke em pé, alerta. Ao fundo, um vale com torii e cachoeiras e sete luzes coloridas distantes. Folhas vermelhas ao vento, noite de lua vermelha. Clima de juramento.
Referência extra: godot/assets/story/fortaleza.jpg (atmosfera).
Conferir: Luke inteiro e visível; cicatriz do Ren; 7 luzes.

P37 · luke_traz_de_volta.jpg
Uso: "Só uma presença consegue trazê-lo de volta: o pequeno cão do pingente". A atual corta a cabeça do Ren.
Cena: Ren de joelhos, inteiro, com a aura vermelha da Forma Carmesim se desfazendo em fagulhas, a katana largada no chão. Luke encosta a testa na mão dele e o medalhão brilha em dourado, empurrando o vermelho para longe. O rosto do Ren volta a ficar sereno. Penhasco enevoado à noite, metade vermelha, metade dourada.
Referência extra: godot/assets/story/forma_carmesim.jpg (aura).
Conferir: cabeça do Ren no quadro; luz sai do medalhão dourado.

P38 · selos_adormecidos.jpg
Uso: abertura, "sete selos aprisionaram os sete demônios, cada um numa região do mundo. Por gerações, houve paz".
Cena: a MESMA paisagem de godot/assets/story/selos_rompidos.jpg, gerações antes: sete selos de pedra inteiros, com cordas sagradas (shimenawa) e correntes, cada um com um brilho calmo da sua cor, sem raios subindo. Torii nas colinas, cachoeiras, amanhecer dourado e limpo. Sem lua vermelha. Sem personagens.
Conferir: 7 selos inteiros, 7 cores, clima de paz.

P39 · dois_selos.jpg
Uso: "Dois demônios caíram. Dois selos voltaram a dormir. Mas as cicatrizes de Ren se espalham".
Cena: Ren de pé, inteiro, entre dois selos de pedra: um vermelho (Ira) e um jade (Gula). Dentro do brilho de cada um dorme o espírito translúcido do demônio: Baku e Xui. Ren olha o próprio antebraço, onde duas marcas brilham, uma vermelha e uma jade. Luke ao lado. Santuário de pedra à noite, lua prateada comum.
Referências extras: assets/referencias-aprovadas/chefes/Baku_Ira_original.png e assets/referencias-aprovadas/chefes/Xui_Gula_original.png.
Conferir: só 2 selos e 2 marcas; demônios sem ferimento.

P40 · selo_preguica.jpg
Uso: "A Preguiça adormeceu de novo no seu sino".
Cena: um enorme sino de bronze no Mosteiro da montanha; dentro da sua névoa violeta, o espírito translúcido de Wu dorme sentado em meditação. A neblina se abre e entra a primeira luz do dia. Yuna, em primeiro plano, inteira, toca o sino com a palma da mão.
Referências extras: assets/referencias-aprovadas/chefes/Wu_Preguica_original.png e godot/assets/bg/mosteiro.png (lugar).
Conferir: Wu fiel e adormecido; Yuna igual à de aliados_selos.jpg.

P41 · selo_avareza.jpg
Uso: "A Avareza largou, enfim, as mãos que roubou" e "aço de ferreiro, sino de fundidor, corda de cordoeiro".
Cena: Porto de Qinglong à noite, luar esverdeado. O espírito translúcido de Kairen, com seus muitos braços agora abertos e soltos, afunda adormecido num selo de brilho dourado. Dos dedos dele se soltam pequenas luzes que voltam para trabalhadores no cais. Ren e o velho Jun, inteiros, em primeiro plano; Jun mostra no selo as marcas de martelo, sino e corda (símbolos entalhados, sem letras).
Referências extras: assets/referencias-aprovadas/chefes/Kairen_Avareza_original.png e godot/assets/bg/porto.png (lugar).
Conferir: sem mãos decepadas; símbolos sem letras.

P42 · selo_inveja.jpg
Uso: "Os espelhos da Cidade das Lâminas se partiram. A Inveja voltou a dormir no vidro que cem mãos poliram".
Cena: salão com molduras douradas de espelhos partidos no chão. No centro, um grande espelho redondo inteiro, de moldura simples, onde dorme o reflexo translúcido de Mei Shian em brilho esmeralda. Hana, inteira, pousa a mão no vidro com carinho. Ren e Luke observam ao lado, inteiros. Noite, luz violeta suave.
Referências extras: assets/referencias-aprovadas/chefes/Mei_Shian_ficha_AV-FIC-008.png e godot/assets/bg/laminas.png (lugar).
Conferir: Mei só no reflexo; reflexos coerentes; ninguém ferido.

P43 · selo_luxuria.jpg
Uso: "As lanternas de Zafir se apagaram. Pela primeira vez em anos, o povo da cidade-miragem lembrou o caminho de casa".
Cena: rua de Zafir na madrugada, com sedas e cúpulas douradas e as lanternas rosadas apagadas, com um fio de fumaça. Famílias despertam e caminham de mãos dadas rumo às dunas e ao primeiro sol. Leila, inteira, recolhe um grande véu de seda onde dorme, bordado em brilho rosa, o perfil translúcido de Shuyin.
Referências extras: assets/referencias-aprovadas/chefes/Shuyin_visual_AV-FIC-010.png (rosto e adornos) e godot/assets/bg/zafir.png (lugar).
Conferir: todos vestidos e sem sensualidade; todas as lanternas apagadas.

P44 · selo_soberba.jpg
Uso: "A lua roxa desceu do céu e virou só uma lua. Debaixo do trono caído, cem nomes voltaram à luz".
Cena: terraço do palácio da Lua Roxa. Um trono de pedra tombado; as pedras viradas mostram fileiras de entalhes que brilham (marcas abstratas, sem letra legível). Goro, inteiro, ajoelhado, passa a mão nos entalhes, emocionado. A lua no céu é prateada e comum, com um último halo roxo. O espírito translúcido de Seiran dorme dentro de um selo roxo ao fundo. Ren e Luke, inteiros, em respeito.
Referências extras: assets/referencias-aprovadas/chefes/Seiran_corpo_AV-FIC-012.png e godot/assets/bg/luaroxa.png (lugar).
Conferir: lua prateada; entalhes sem letras; Goro igual ao de aliados_selos.jpg.

P45 · casas_fogem.jpg
Uso: "Sem a Soberba para servir, as Sete Casas fugiram para a fortaleza do seu verdadeiro senhor".
Cena: comitiva dos sete senhores das Casas, assustados, com quimonos ricos e máscaras, subindo às pressas uma ponte de pedra com liteiras, baús de ouro caindo e soldados com estandartes. No alto, a fortaleza negra de Shin-Oni entre penhascos, com as torres ainda APAGADAS. Noite de tempestade, luz de tochas.
Referências extras: godot/assets/story/seita.jpg (os senhores) e godot/assets/story/fortaleza.jpg (a fortaleza).
Conferir: 7 senhores; torres apagadas; Ren não aparece.

P46 · forja_refugio.jpg
Uso: "Se o povo forjou os selos, o povo pode reforjá-los. A forja do Refúgio voltou a acender". A atual é de baixa resolução e mostra outro lugar.
Cena: a forja simples do Refúgio, entre pinheiros na montanha, ao anoitecer. Ren, inteiro, ergue o martelo do mestre Tetsu (faixa vermelha amarrada no cabo) enquanto as chamas reacendem. Yuna, Jun, Hana, Leila e Goro alimentam o fogo e trazem ferramentas. Luke sentado perto do calor. Clima de esperança. Tetsu já morreu: NÃO aparece.
Referências extras: godot/assets/story/esperanca.jpg (martelo e Refúgio) e godot/assets/story/tetsu_forja.jpg (forja).
Conferir: 5 aliados, Ren e Luke; nenhum Tetsu.

P47 · povo_ergue_olhar.jpg
Uso: final bom, "As Sete Casas perderam o domínio sobre as mentes. O povo olhou para cima pela primeira vez".
Cena: a MESMA rua e a MESMA varanda do P27 dominio.jpg, agora de manhã. Os fios vermelhos se rompem e viram pétalas. O povo ergue o rosto para o sol, com espanto e lágrimas de alívio; uma criança aponta para o céu. A varanda está vazia, com um estandarte dourado caído.
Referência extra: sua imagem P27 dominio.jpg.
Conferir: mesma rua do P27; ninguém de cabeça baixa; nenhum fio preso.

P48 · heranca_ren.jpg
Uso: depois da morte do mestre, "Ren já não carrega a culpa. Carrega uma herança. E três terras ainda esperam por ele".
Cena: Ren, inteiro, parte do Refúgio ao amanhecer, de lado em três quartos, com um pequeno saco de ferramentas de ferreiro no ombro e a katana na cintura. Luke caminha à frente. Atrás, o túmulo de pedras com o martelo e a faixa vermelha. No horizonte, três terras distintas: uma cidade de lâminas e espelhos, dunas com cúpulas e um palácio sob halo roxo. Céu claro, sem lua vermelha.
Referência extra: godot/assets/story/tumulo.jpg (túmulo; o martelo continua lá).
Conferir: três terras visíveis; martelo no túmulo, não com o Ren.

P49 · guarda.jpg (retrato quadrado, 1024x1024)
Uso: caixa de diálogo do soldado das Sete Casas que ameaça o Luke no começo do jogo.
Cena: busto de um soldado comum, de frente em três quartos, expressão cruel e debochada, capacete e armadura escuros de laminado com detalhes vermelhos e brasão dourado simples, luz de tocha de um lado, fundo escuro desfocado. Rosto grande, legível mesmo pequeno.
Referências: os soldados de assets/cutscenes/c4_morte_tetsu/quadro_inicial.jpg e o estilo de godot/assets/portraits/executor.jpg.
Conferir: mesma armadura dos soldados; não pode parecer o Executor.

=== CONTROLE DE QUALIDADE (em cada imagem, antes de salvar) ===
1. Nome e tamanho exatos. 2. Rosto, cabelo, barba, cicatriz e roupa do Ren iguais à prancha. 3. Luke pequeno, olhos azuis, lenço vermelho, medalhão dourado. 4. Mãos com cinco dedos, armas e ferramentas bem seguradas. 5. Quantidades certas (selos, fragmentos, senhores, aliados). 6. Lua, luz e hora do dia como no pedido. 7. Sem texto, sangue, corte de cabeça ou lateral borrada. Se falhar em algo, corrija antes de entregar.

=== NO FIM ===
Mande uma tabela com P23 a P49: número, nome do arquivo, situação (salvo no Drive e conferido / link aqui / faltou) e o que foi corrigido.
```

> Para o Claude: conferir cada arquivo, guardar o original no Drive, pôr em `godot/assets/story/` (P49 em `godot/assets/portraits/`, 256x256) e apagar o `.png` provisório de mesmo nome.

---

## Lote 4 (27/12/2026, 22h) — P50 a P53, da auditoria com tudo integrado
**Lotes 2 e 3 encerrados:** P23 a P49 recebidas (27 de 27), conferidas e no jogo. Originais no Drive (`pedidos_25-12/` e `pedidos_27-12/`).

Os dois arquivos `_corrigid*` entram no jogo com o nome original (`fuga.jpg`, `bom_portao.jpg`). O jogo já procura `nasce_maldicao.jpg` e `mapa_paz.jpg`; enquanto não chegam, usa `ritual.jpg` e `mapa.jpg`.

```
Você é o artista de imagens do meu jogo ARASHI VANGUARD. Repositório: andrervarella/ARASHI-VANGUARD-GAME, branch dev. Os caminhos abaixo são desse repositório: abra cada referência antes de gerar. Se não conseguir abrir alguma, pare e me diga qual.

As imagens P23 a P49 foram recebidas. NÃO refaça nenhuma outra. Faltam só estas 4, sendo 3 por EDIÇÃO.

Destino: Google Drive andrervarella@gmail.com, GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_27-12/
Formato: JPG de qualidade máxima, 16:9, 1672x941. Nomes exatos.

REGRAS DAS 4
- Mesma pintura digital cinematográfica das P23 a P48. Sem texto, letras, logo, moldura, marca d'água ou sangue.
- Mãos com cinco dedos. Personagens principais inteiros.
- FLOR DA CIDADE DE ARASHI: dourada, cheia, com 12 pétalas (a do portão em godot/assets/story/portao_trancado.jpg).
- FLOR DAS SETE CASAS: dourada, com 5 pétalas (a dos mantos em godot/assets/story/ritual.jpg). Não troque uma pela outra.

P50 · fuga_corrigida.jpg (EDIÇÃO de godot/assets/story/fuga.jpg)
Uso: "Enquanto Ren enfrentava a Ira, o povo de Arashi fugia rumo às montanhas".
Problema: as pessoas sorriem e riem no meio de uma fuga, com a cidade cercada.
Mude SÓ as expressões: medo, cansaço e urgência, com um fio de esperança no homem da lanterna. Uma ou duas pessoas olham para trás, para a cidade. Ninguém sorri nem mostra os dentes. A mãe segura firme a mão do menino.
Mantenha iguais: composição, roupas, portão aberto, lanternas, chuva, lua vermelha e luz.
Conferir: nenhum sorriso, nem nas pessoas menores da fila.

P51 · bom_portao_corrigido.jpg (EDIÇÃO de godot/assets/story/bom_portao.jpg)
Uso: final bom, "Ao amanhecer, a cicatriz tinha sumido. E o portão de Arashi voltou a ser só um portão".
Problema: o portão é outro, diferente do resto do jogo, e os estandartes têm a flor das Sete Casas numa cidade já livre.
Troque o portão ao fundo pelo portão oficial de Arashi, ABERTO, igual ao de godot/assets/story/fuga.jpg e godot/assets/story/aldeia.jpg: telhado de telhas curvas com frontão ondulado, folhas de madeira avermelhada com ferragens, uma engrenagem de ferro em cada folha, flor dourada de 12 pétalas no alto, duas lanternas, muro de pedra com reboco claro. Estandartes: tire-os ou use a flor de 12 pétalas.
Mantenha iguais: Ren SEM cicatriz, Luke saltando, as famílias, as cerejeiras, o amanhecer e a pose de todos.
Referências: assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png e assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png.
Conferir: portão igual ao de fuga.jpg; Ren sem cicatriz; Luke com medalhão dourado e lenço vermelho.

P52 · nasce_maldicao.jpg (imagem NOVA)
Uso: segundo quadro da abertura, "Do coração corrompido dos homens nasceu uma maldição. E da maldição nasceram demônios". Hoje o jogo repete aqui a imagem do ritual das Sete Casas, que só aparecem depois na história.
Cena: tempos antigos, muito antes das Casas. Um campo de batalha abandonado ao anoitecer, com lanças e bandeiras rasgadas sem símbolo fincadas no chão. No centro, um homem comum ajoelhado, visto de costas, com as mãos no peito; de dentro dele sai uma fumaça negra e vermelha que sobe em espiral e, no alto, começa a formar chifres, garras e olhos de brasa, ainda sem corpo definido. Outras pessoas ao longe soltam fios da mesma fumaça, que se juntam no céu. Clima de lenda e pavor.
NÃO colocar: Ren, Luke, túnicas das Sete Casas, flores douradas, os sete demônios já formados, corpos ou ferimentos.
Referência de céu e cor: godot/assets/story/sete_silhuetas.jpg.
Conferir: a fumaça sai do peito do homem; nenhuma figura encapuzada.

P53 · mapa_paz.jpg (EDIÇÃO de godot/assets/story/mapa.jpg)
Uso: tela de FIM do final bom. A atual mostra a névoa da maldição avançando, com a história já resolvida.
Mude: apague toda a névoa negra e vermelha; luz quente da manhã entrando de lado; os sete pontos de brasa viram sete pequenas flores de cerejeira rosadas; a lua do palácio passa de roxa para prateada. Algumas pétalas caídas sobre a madeira. Centro um pouco mais calmo, porque a palavra FIM aparece por cima.
Mantenha iguais: o mesmo pergaminho, as sete regiões nas mesmas posições e o ângulo.
Conferir: sete regiões e sete flores; nenhuma névoa; nenhuma letra.

NO FIM: abra a pasta pedidos_27-12 e me diga quais das 4 você realmente vê lá, com nome e tamanho. Se o Drive der erro, entregue o link de download de cada uma aqui na conversa.
```

---

**Lote 4 encerrado (27/12, 23h):** P50 a P53 recebidas, conferidas e no jogo (`fuga.jpg`, `bom_portao.jpg`, `nasce_maldicao.jpg`, `mapa_paz.jpg`). Na P50 a flor do portão foi igualada para 12 pétalas.

## Lote 5 (27/12/2026, 23h) — P54 a P56, da auditoria de todas as imagens do jogo
Ao chegar: `forma_carmesim_corrigida.jpg` → `godot/assets/story/forma_carmesim.jpg`; `tela_titulo.jpg` → `godot/assets/ui/title.jpg` (pôr `logo_alpha.png` por cima em `title.gd`, no mesmo lugar do logotipo atual); `guarda_corrigido.jpg` → `godot/assets/portraits/guarda.jpg` em 256x256.

```
Você é o artista de imagens do meu jogo ARASHI VANGUARD. Repositório: andrervarella/ARASHI-VANGUARD-GAME, branch dev. Os caminhos abaixo são desse repositório: abra cada referência antes de gerar. Se não conseguir abrir alguma, pare e me diga qual.

As imagens P23 a P53 foram recebidas e estão no jogo. NÃO refaça nenhuma outra. Faltam só estas 3, todas por EDIÇÃO.

Destino: Google Drive andrervarella@gmail.com, GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_27-12/
Formato: JPG de qualidade máxima. P54 e P55 em 16:9, 1672x941. P56 quadrada, 1024x1024. Nomes exatos.

REGRAS DAS 3
- Mesma pintura digital cinematográfica das anteriores. Sem texto, letras novas, moldura, marca d'água ou sangue.
- Mãos com cinco dedos. Mude só o que está pedido; o resto da imagem fica igual.

P54 · forma_carmesim_corrigida.jpg (EDIÇÃO de godot/assets/story/forma_carmesim.jpg)
Uso: "Nas noites mais escuras, algo dentro dele quer sair". É também o quadro final do vídeo da transformação.
Problema: Ren aparece com o cabelo preto e preso. Na ficha oficial e no jogo, a Forma Carmesim tem cabelo longo e prateado.
Referência obrigatória: assets/referencias-aprovadas/protagonistas/Ren_Forma_Carmesim_ficha_AV-FIC-002.png.
Mude só o Ren: cabelo solto, muito longo, prateado, com as pontas vermelhas, agitado pela energia; olhos vermelhos brilhando; marcas vermelhas como rachaduras de luz no rosto, peito e braços; colete preto e dourado aberto, sem mangas, com a faixa vermelha e o cinto da ficha. O rosto e a barba escura continuam os mesmos: é o Ren, não outra pessoa.
Mantenha iguais: a pose, a katana em brasa, a aura vermelha, o salão, Xui ao fundo, Luke e o enquadramento.
Conferir: cabelo igual ao da ficha; barba preta; Luke com lenço vermelho e medalhão dourado.

P55 · tela_titulo.jpg (EDIÇÃO de godot/assets/ui/title.jpg)
Uso: primeira tela do jogo.
Problema: a parte de baixo tem um remendo. A partir da altura dos pés do Ren, as pedras e a água estão espelhadas e há uma emenda reta no meio.
Mude: refaça toda a faixa de baixo como uma cena contínua e natural, com a rocha molhada onde Ren e Luke estão, folhas de bordo e a água refletindo a luz do portão. Deixe essa faixa calma e escura, porque o menu fica por cima dela.
Retire o logotipo ARASHI VANGUARD e complete o céu atrás dele: o jogo coloca o logotipo oficial por cima.
Mantenha iguais: Ren de costas com o manto ao vento, Luke sentado, o eclipse vermelho, o torii com o grande portão e o símbolo dele, as lanternas, as montanhas e as cores.
Conferir: nenhuma simetria de espelho; nenhuma emenda; nenhum resto do logotipo.

P56 · guarda_corrigido.jpg (EDIÇÃO da sua P49, guarda.jpg, na mesma pasta do Drive; quadrada, 1024x1024)
Uso: retrato do soldado que ameaça o Luke. Na mesma tela aparece o boneco dele em pixel art.
Problema: o retrato usa um chapéu de ferro redondo, e o boneco usa um elmo de samurai com enfeite dourado.
Referência: godot/assets/sprites/guarda/attack_00.png.
Mude só o elmo: kabuto escuro de lâminas, com enfeite dourado em forma de chifres na testa e proteção de nuca com frisos vermelhos e dourados, como no boneco. O rosto continua descoberto.
Mantenha iguais: o rosto e o sorriso debochado, a armadura, a flor dourada de 5 pétalas, a luz de tocha e o fundo.
Conferir: o elmo inteiro cabe no quadro; não pode parecer o Executor (godot/assets/portraits/executor.jpg).

NO FIM: abra a pasta pedidos_27-12 e me diga quais das 3 você realmente vê lá, com nome e tamanho. Se o Drive der erro, entregue o link de download de cada uma aqui na conversa.
```

---

**Lote 5 encerrado (28/12):** P54 a P56 recebidas, conferidas e no jogo (`forma_carmesim.jpg`, `ui/title.jpg`, `portraits/guarda.jpg`). **Nenhum pedido de imagem em aberto: P01 a P56 atendidos.**

---

## Depois (o dono faz no Google Flow, "Frames to Video", 16:9, 8 s)
Não é para o ChatGPT. Quando as imagens chegarem, o Claude manda cada prompt de vídeo, um por vez, com os dois quadros.

| Vídeo | Quadro inicial | Quadro final | Onde entra no jogo |
|---|---|---|---|
| C3 Ren derrotado pela Ira | P04 `c3_ren_derrotado_inicio.jpg` | `pingente_luz.jpg` (já existe) | história "cicatriz", quadro do pingente |
| C4 Morte do Tetsu | P05 `c4_tetsu_inicio.jpg` | P03 `tetsu_morte.jpg` | história do luto |
| C5 Forma Carmesim | P06 `c5_carmesim_inicio.jpg` | P13 `forma_carmesim.jpg` | história da transformação |
| C6 Final bom | `bom_reforja.jpg` (já existe) | P07 `bom_portao.jpg` | final bom |
| C7 Final ruim | `ruim_trono.jpg` (já existe) | P09 `ruim_luke.jpg` | final ruim |

## Situação (o Claude atualiza) — conferido em 23/12/2026
Entrega do ChatGPT: 22 de 22, pasta do Drive `pedidos_22-12/` (originais ficam lá). No jogo, as ilustrações vão como WebP com perdas (qualidade 0,85) para o pacote ficar leve; os originais em alta ficam no Drive.

| Pedido | Arquivo | Conferência | No jogo |
|---|---|---|---|
| P01 | `ren_corrente_folha.png` | APROVADA: mesmo tamanho e pés na mesma linha dos sprites do Ren (216 px, pés em y=184). Fundo verde tirado, 4 quadros separados | `godot/assets/sprites/ren/corrente_00..03.png`, animação `corrente` (corrente do jogo sai da mão do quadro) |
| P02 | `forja_corrente.jpg` | APROVADA | pintura mostrada na cena da forja (Refúgio) |
| P03 | `tetsu_morte.jpg` | APROVADA: medalhão dourado | substituiu a antiga (história do luto) |
| P04 | `c3_ren_derrotado_inicio.jpg` | APROVADA: Baku fiel à ficha, sem sangue | guardada em `assets/cutscenes/c3_ren_derrotado/quadro_inicial.jpg` (vídeo C3) |
| P05 | `c4_tetsu_inicio.jpg` | APROVADA | `assets/cutscenes/c4_morte_tetsu/quadro_inicial.jpg` (vídeo C4) |
| P06 | `c5_carmesim_inicio.jpg` | APROVADA: mesmo salão e Xui da P13 | `assets/cutscenes/c5_forma_carmesim/quadro_inicial.jpg` (vídeo C5) |
| P07–P22 | `bom_portao`, `bom_epilogo`, `ruim_luke`, `ruim_ciclo`, `shin_memoria`, `tetsu_forja`, `forma_carmesim`, `selos_forjados`, `seita`, `luke_grades`, `selos_rompidos`, `reconstrucao`, `marcas_ren`, `shin_trono`, `aliados_selos`, `sete_marcas` (.jpg) | APROVADAS. Única incoerência: em `luke_grades` o Ren preso estava com a katana na cintura; o Claude tirou a katana (edição Seedream 5.5 no ElevenLabs, 23/12) | `godot/assets/story/*.jpg`; as 16 provisórias em pixel art (.png) foram removidas |
| Ícone `corrente.png` | PixelLab (22/12) | — | no jogo |

**Nenhum pedido de refação ao ChatGPT.**

### Ainda em pixel art provisória (não estavam neste lote)
`aldeia`, `dominio`, `fuga`, `humildes`, `lua_vermelha`, `mapa`, `portao_trancado`, `refugio`, `ren_luke_estrada`, `riqueza`, `ritual`, `sete_silhuetas` (`godot/assets/story/*.png`). Candidatas a um próximo lote, se o dono quiser tudo pintado.

## Lote 6 (01/01/2027) — P57, peças do plano do meio — RECEBIDO E NO JOGO (v0.45)

Para que serve: hoje Porto, Zafir, Lua Roxa e Fortaleza usam no plano do meio (`godot/src/plano_meio.gd`) peças emprestadas de outras terras. Estas dão peças próprias a cada uma. Não precisa anexar nada: o ChatGPT lê as referências no repositório. Depois o Claude recorta o magenta, reduz e coloca no jogo.

```
Crie 4 imagens separadas para um jogo 2D de ação em pixel art (ARASHI VANGUARD). Cada imagem é uma folha de peças de cenário que vão ficar ENTRE o fundo pintado e o chão onde o herói luta, para dar profundidade.

As referências estão no repositório público do GitHub andrervarella/ARASHI-VANGUARD-GAME, branch dev. Abra cada uma antes de gerar:
- fundo_porto: godot/assets/bg/porto.png
- fundo_zafir: godot/assets/bg/zafir.png
- fundo_lua_roxa: godot/assets/bg/luaroxa.png
- fundo_fortaleza: godot/assets/bg/fortaleza.png
Use cada uma só como referência de estilo, cores e tamanho de pixel. Não copie o fundo inteiro. Se não conseguir abrir alguma, pare e me avise antes de gerar.

Imagem 1 (referência: fundo_porto): mastro de junco com vela rasgada; guindaste de madeira com corda e gancho; poste de cais com redes de pesca penduradas; proa de barco antigo vista de lado.
Imagem 2 (referência: fundo_zafir): coluna de pavilhão com cortina de seda cor-de-rosa ao vento; palmeira do deserto; biombo alto com pintura de galhos; arco de pedra com cúpula pequena.
Imagem 3 (referência: fundo_lua_roxa): cerejeira de flores lilases inteira, com tronco e raízes; coluna de pedra com dragão esculpido; torre de pagode fina; balaustrada com leão de pedra.
Imagem 4 (referência: fundo_fortaleza): corrente gigante presa a um pilar de ferro; braseiro alto de ferro com fogo; pilar negro com máscara de demônio; torre de vigia de madeira queimada.

Regras para as 4 imagens:
- Exatamente 4 peças por imagem, lado a lado, sem encostar uma na outra, com bastante espaço entre elas.
- Cada peça inteira, da base ao topo, sem cortar nada, vista de lado, com a base reta no mesmo nível, como se estivesse no chão.
- Peças grandes e altas, ocupando quase toda a altura da imagem.
- Pixel art detalhada, contorno escuro, cores mais escuras e apagadas que as do fundo, porque ficam atrás do herói.
- Fundo liso de uma cor só, magenta puro (#FF00FF), sem sombra, sem chão, sem degradê.
- Nenhum personagem, nenhum texto, nenhuma marca.
- Estilo feudal do leste asiático. Nada europeu ou gótico.
- Formato paisagem 16:9, maior tamanho possível, PNG.
- Nomes dos arquivos: meio_porto.png, meio_zafir.png, meio_lua_roxa.png, meio_fortaleza.png.
- Salve as 4 no meu Google Drive, na pasta GAMES_IA/ARASHI VANGUARD/01_ASSETS_EM_PRODUCAO/pedidos_22-12. Se não conseguir salvar, me entregue aqui para baixar.
```
