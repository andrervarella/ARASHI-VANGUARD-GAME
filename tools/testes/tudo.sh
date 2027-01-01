#!/bin/bash
# tudo.sh — bateria automática: jogo salvo + campanha inteira (dois finais, ordens diferentes, celular fechando) + demo.
AQUI=$(cd "$(dirname "$0")" && pwd); falhou=0; LOG=$(mktemp)
roda() { # nome, roteiro, opções...
  local nome=$1 rot=$2; shift 2
  ROTEIRO=$rot "$AQUI/campanha.sh" "$@" > "$LOG" 2>&1
  if grep -qE "SCRIPT ERROR|Parse Error|^ERRO |^FALHA" "$LOG" || ! grep -qE "$OK" "$LOG"; then
    echo "FALHOU  $nome"; grep -E "SCRIPT ERROR|Parse Error|^ERRO |^FALHA|x=" "$LOG" | head -12; falhou=1
  else echo "passou  $nome ($(grep -c '^CENA ' "$LOG") cenas)"; fi
}
OK="RESULTADO:? PASSOU"
roda "sensação de impacto (queda, esmagamento, rastro, foco, cor)" impacto --go level torii --x 900 --nodlg --vistos intro_torii
roda "chefes: fraqueza, brecha própria e golpe final" chefes
roda "novidades: fases, itens, famílias, Luke, última noite" novidades
roda "arenas que mudam, luz dos poderes e plano do meio" arenas
roda "regressões da revisão" regressoes
roda "jogo salvo (arquivo estragado, cópia, jogo preso)" salvamento
roda "campanha, final bom" campanha --final bom
roda "campanha, final ruim, fechando na recompensa" campanha --final ruim --fechar recompensa
roda "campanha, outra ordem, fechando em toda cena" campanha --fechar cena --ordem luaroxa,zafir,porto,laminas,mosteiro
OK="etapa=demo_fim"
roda "demo até o fim, fechando na recompensa" campanha --demo --fechar recompensa
rm -f "$LOG"; exit $falhou
