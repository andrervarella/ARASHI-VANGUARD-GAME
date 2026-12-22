# Luz HD-2D leve — só USO PONTUAL (dono, 22/12/2026) — DEC-033

**APROVADO pelo dono.** Visual inspirado em Octopath Traveler (luz de verdade em cima da pixel art), sem cenário 3D: o jogo roda no celular pelo navegador. O dono gostou do teste no PROTOCOLO ZERO, mas quer a luz **pontual**: o agente aplica só onde for muito necessário, nunca como padrão.

## Quando usar
- O **fogo/luz é a cena**: vila em chamas, masmorra à luz de tocha, blecaute.
- Perigo que se lê pela luz (inimigo com tocha chegando no escuro).
- Momento marcante em que a luz conta a história.

## Quando NÃO usar
- Fases de dia/abertas, Refúgio em paz, menus, histórias (imagens/vídeos).
- Fases que já têm clima forte pintado (ex.: Fortaleza, toda vermelha) — luz a mais vira exagero.
- Se o celular do dono perder fluidez. Desempenho vem antes do visual.

## Como está feito (`godot/src/luz_hd2d.gd`, campo `"luz"` da fase em `levels.gd`)
- Fundo: escurece um pouco e as chamas **pintadas** ganham luz que tremula (no máximo 6, as maiores; posições medidas na pintura 688×384).
- Mundo: ambiente escurecido + focos de fogo ao longo da fase iluminando Ren, Luke, chão e inimigos (só os perto da tela ficam acesos).
- Guardas com tocha carregam a luz junto.
- Luz suave acompanhando o Ren (nunca some no escuro). Sem sombras dinâmicas. `--sem-luz` desliga para comparar.

## Onde está aplicado
| Fase | Por quê |
|---|---|
| `cerco` (Fase 5 — O Cerco do Refúgio) | a vila está em chamas; guardas com tocha |
| `masmorra` (Prólogo) | fuga no escuro, só a luz das tochas; é a primeira impressão do jogo |
