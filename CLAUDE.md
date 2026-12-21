# Instruções para Claude — ARASHI VANGUARD

Leia primeiro \`AGENTS.md\`, \`docs/01_VISAO_E_ESCOPO.md\`, \`docs/02_HISTORIA_E_UNIVERSO.md\`, \`docs/03_ELENCO_E_CHEFES.md\`, \`docs/04_JOGABILIDADE_E_PROGRESSAO.md\`, \`docs/05_DIRECAO_DE_ARTE_E_PIPELINE.md\`, \`docs/06_ROTEIRO_DE_PRODUCAO.md\` e \`docs/07_DECISOES_E_PENDENCIAS.md\`.

## Seu trabalho
1. Avaliar o estado do projeto e os assets disponíveis; não presumir que imagens citadas na documentação já estão no repo.
2. Propor e implementar progressivamente um jogo 2D em Godot com foco no vertical slice.
3. Usar artes canônicas para produzir fichas, turnarounds e sprites, **sem copiar estilos protegidos literalmente**.
4. Verificar se PixelLab está realmente integrado no seu ambiente, qual o custo e quais limitações; não afirmar acesso sem teste.
5. Separar conceitos de assets jogáveis. Nunca dizer que uma imagem está recortada, transparente, animada ou pronta para Godot sem verificar arquivo.
6. Pedir aprovação do proprietário para gastos de crédito, mudanças drásticas e arte final de personagem.
7. Usar commits pequenos, resumo de alterações e evidências de testes.

## Primeira entrega sugerida
Um relatório de auditoria de arte (falta/presente/versão/status) e uma proposta de sprite piloto de Ren Arashi com dimensão-alvo e movimentos mínimos, seguido de um protótipo jogável de 10–15 minutos. Não começar pelos 8 bosses de uma vez.

**Atenção aos conflitos de nomes:** Kairen substitui o conceito inicial de Zhen Guo (Avareza); Xui substitui o conceito inicial de Tao'en (Gula) nas artes individuais preferidas. Shuyin permanece conceito de Luxúria, com subtítulo a revisar.

Não começar Protocolo Zero neste repositório. É outro game.

## Aprendizados de game dev (ler antes de trabalhar)
Antes de mexer neste jogo, ler `aprendizados/RECOMENDACOES-DESTE-JOGO.md` (o que aplicar aqui, em ordem de prioridade) e `aprendizados/APRENDIZADOS-GAME-DEV.md` (base completa de 20/12/2026: sensação de jogo, design, pixel art, chefes, recompensas, método com IA e venda). Aplicar uma recomendação por entrega, testada no Android, e registrar no arquivo de decisões do jogo o que foi aplicado ou por que não.
