# Recomendações deste jogo — ARASHI VANGUARD (luta / ação / metroidvania)

> Tirado de `aprendizados/APRENDIZADOS-GAME-DEV.md` e `RECOMENDACOES-POR-GENERO.md` do repositório do método (base de 20/12/2026).
> Regra: aplicar **uma recomendação por entrega**, testada no Android pelo dono, e registrar em `docs/DECISOES.md` o que entrou ou por que não.

| # | Recomendação (em ordem de prioridade) | Situação no jogo (22/12/2026) |
|---|---|---|
| 1 | **Os 5 do acerto** (clarão, faíscas na direção, som no quadro, empurrão + recuo, tremida com congelamento) | Já existe nos golpes (hitstop, shake, faísca, número de dano). Aplicado também à Corrente do Ferreiro (v0.28). |
| 2 | **Toque guardado** (~100–150 ms) para golpe, pulo e esquiva | Golpe seguinte (fila do combo) e pulo (jump buffer 0,12 s + coyote 0,1 s) já existem. Esquiva também, desde a v0.41 (0,15 s). |
| 3 | **Brecha própria por chefe** que o jogador aprende | Existe (docs/10). Na v0.43 cada chefe ganhou um jeito próprio de abrir. A corrente ganhou uma brecha diferente por chefe (Seiran no alto, Mei preparando o espelho, Shuyin dançando, Shin carregando o golpe). |
| 4 | **Entrada de chefe em 7 passos** (tranca a arena, espera, revela devagar, nome enorme, barra enchendo, tambores, rugido) | Parcial: nome e barra existem; falta a barra encher do zero e a revelação lenta. Próxima candidata. |
| 5 | **Som que nunca se repete igual** (2–3 versões + tom sorteado ±5–10%) | Golpe sorteia entre 2 sons; falta o tom sorteado. |
| 6 | **Recompensa de chefe com revelação** (treme, brilho, anel de luz, faíscas) | Tela de recompensa existe; falta o momento de revelação animado. |
| 7 | **Crítico muda a forma** (golpe forte com efeito diferente) | Feito na v0.43: golpe final com ideograma, chão que racha. |
| 8 | **Escala inteira e sem "mixel"** ao misturar ChatGPT e PixelLab | Conferir cada sprite novo que vier do ChatGPT (ex.: folha da corrente, P01). |
| 9 | **Teste de regressão por bug** + FPS medido no Android a cada marco | Bateria automática `tools/testes/tudo.sh` desde a v0.41; FPS no Android ainda não medido. |
| 10 | **Ajuda honesta depois de 3 derrotas** no mesmo chefe | Não existe. |
