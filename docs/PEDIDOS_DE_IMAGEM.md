# PEDIDOS DE IMAGEM — ARASHI VANGUARD (22/12/2026)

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
