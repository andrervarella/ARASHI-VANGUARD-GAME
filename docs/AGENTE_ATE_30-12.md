# Agente automático — período fechado até 30/12/2026

Decisão do dono (28/11/2026). Vale **só até 30/12/2026**. Depois disso o portão do workflow
desliga tudo sozinho e o projeto volta ao fluxo normal (dono + chat com Claude/Codex).

## Objetivo
Avançar o ARASHI VANGUARD rumo ao jogo completo (chefes 3 a 8, fases, final) usando os créditos
de API incluídos no plano Max do dono, sem gastar mais nada.

## Como funciona (`.github/workflows/arashi-agente.yml`)
1. **Portão de data:** depois de 30/12/2026 (Brasília) nenhuma etapa roda.
2. **Construtor** (Claude Sonnet): 1 rodada por dia (03:17) ou pelo botão "Run workflow".
   Faz UMA tarefa pequena numa branch `agente/AAAAMMDD-N`, a partir de `dev`.
3. **Testes automáticos** (sem IA): Godot 4.4.1 headless; erro de script = reprovado.
4. **Revisor** (outro agente, só lê): dá `VEREDITO: APROVADO` ou `REPROVADO`.
5. **Integrar:** aprovado + testes OK → merge no `dev` e nova versão no link de teste
   (`web-build` → Vercel), marcada como `-teste`. Reprovado → issue `revisao-reprovada`,
   que o construtor corrige primeiro na rodada seguinte.

## Regras do período
- Construtor e revisor são agentes diferentes (regra do dono).
- Só assets que já estão no repositório. **Proibido** gerar arte ou gastar crédito
  (PixelLab, Fenaky, Higgsfield etc.). Nada de personagem desenhado por código (DEC-010).
- Faltou arte → issue `pedido-de-arte` com prompt completo para o dono gerar no ChatGPT
  (o GitHub avisa o dono por e-mail). O agente segue com outra parte enquanto isso.
- A branch `main` não é tocada pelo agente. Nada é dito "testado" sem teste.
- Em 30/12 o agente só escreve `registro/agente/RELATORIO_FINAL.md`.

## Para o dono
- Jogar o link de teste: https://arashi-vanguard-prototipo.vercel.app
- Relatório de cada dia: `registro/agente/`.
- Pausar antes da hora: GitHub → Actions → "ARASHI — agente até 30/12" → ⋯ → Disable workflow.
- Custo: só a API (créditos do Max). Sem cartão na conta da API, não há cobrança extra.
