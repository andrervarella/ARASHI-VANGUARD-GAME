# Gameplay gravada para o reel do estúdio (AV Games)

Gravado em 26/12/2026 na versão **v0.31** (a atual da branch `dev`). 1280x720, 30 fps, H.264 + AAC.
Só os efeitos sonoros do jogo: sem música e sem narração.

| Arquivo | Duração | O que tem |
|---|---|---|
| `ren_combate.mp4` | 8,9 s | Vale das Torii. Ren de katana cercado: sequência de 21 golpes, espada e chute, 8 inimigos derrotados, golpe duplo no fim. |
| `chefe_entrada.mp4` | 7,3 s | Entrada do Baku: faixas de cinema, nome na tela, barra enchendo. Ele ataca, Ren apara e acerta 5 golpes. |
| `poder_roubado.mp4` | 8,8 s | Cidade das Lâminas. Ren troca para a Queda do Monarca e despenca no bando; troca para o Reflexo do Ferreiro e luta com a cópia ao lado. |
| `corrente.mp4` | 8,9 s | Palácio de Xui. Corrente do Ferreiro 4 vezes (dois lados): gira, lança, puxa e emenda golpes diferentes. |
| `luke.mp4` | 6,1 s | Prólogo. Ren golpeia o Baku sem efeito; o Baku o derruba, o Luke se põe na frente, late, o pingente brilha e o Baku recua. |
| `plataforma.mp4` | 8,5 s | Corte da Lua Roxa. Ren sobe de plataforma em plataforma, com a lua e os pagodes em paralaxe. |

## O que é encenado
- É o jogo rodando de verdade, mas quem joga é um script (`diretor.gd`), pelos mesmos comandos do jogador.
- Os inimigos foram posicionados para a gravação. No clipe da corrente a energia é reposta.
- Na luta do prólogo a vida do Ren é baixada na hora certa, para a cena do Luke começar.
- Saíram do quadro: botões de toque, pausa, itens e caixas, e os enfeites chapados do alto da tela. No `plataforma.mp4` o Luke foi escondido, porque ele segue o Ren pelo ar.

## Limites
- Os poderes **não trocam a roupa** do Ren no jogo atual: mudam a aura, um adereço e a cor do painel.
- Os inimigos não têm animação de cair: são arremessados e se desfazem em vermelho.
- O giro da corrente dura só 0,13 s antes do lançamento; para aparecer melhor no reel, usar câmera lenta nesse trecho.

## Regravar
`GODOT=/caminho/do/godot ./gravar.sh` (ou `./gravar.sh corrente` para um só).
