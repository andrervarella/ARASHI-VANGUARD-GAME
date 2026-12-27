#!/bin/bash
# Capturas de tela da Steam: o jogo de verdade em 1920x1080, sem botões de toque. Uso: capturas.sh IDIOMA PASTA [cena] [cada]
set -u
AQUI=$(cd "$(dirname "$0")" && pwd); GODOT=${GODOT:-godot}; L=$1; P=$2; SO=${3:-}; CADA=${4:-8}; mkdir -p "$P"
T=baku,xui,wu,kairen,mei,shuyin,seiran
foto() { # nome cena fase x quadros semente [opções]
	local n=$1 c=$2 f=$3 x=$4 q=$5 s=$6; shift 6; [ -n "$SO" ] && [[ " $SO " != *" $n "* ]] && return
	mkdir -p "$P/$n"; (cd "$AQUI/../../godot" && xvfb-run -a -s "-screen 0 1920x1080x24" "$GODOT" --rendering-driver opengl3 --resolution 1920x1080 --fixed-fps 30 --disable-vsync --audio-driver Dummy \
		--quit-after "$q" -- --lang "$L" --go level "$f" --x "$x" --nodlg --semduelo --diretor "$AQUI/../../marketing/gameplay-reel/diretor.gd" \
		--cena "$c" --semente "$s" --diario "$P/$n.txt" --fotos "$P/$n" --cada "$CADA" "$@" > "$P/$n.log" 2>&1 < /dev/null); echo "$n $(ls "$P/$n" | wc -l)"
}
foto combate combate torii 6750 300 20 --power furia --vencidos baku
foto baku chefe2 torii 7120 420 1 --power furia
foto poder poder laminas 5250 290 1 --power furia --vencidos $T
foto corrente corrente palacio 6750 300 1 --power corrente --vencidos $T --gravar
foto plataforma plataforma luaroxa 2330 290 1 --power furia --itens pena --vencidos $T --gravar --rota "2370:0.4:0.36,2835:0.4:-1,3225:0.4:0.45,4085:0.3:0.35,4850:0.4:-1,5230:0.4:-1,5620:0.4:0.35"
foto luke luke ferreiros 5700 660 1 --vistos luke_salvo,cao --gravar
foto xui chefe2 palacio 7200 460 2 --power furia --vencidos baku
foto wu chefe2 mosteiro 7200 460 2 --power furia --vencidos baku,xui
foto kairen chefe2 porto 7200 460 2 --power furia --vencidos baku,xui
foto mei chefe2 laminas 7200 460 2 --power furia --vencidos baku,xui,wu,kairen
foto shuyin chefe2 zafir 7200 460 2 --power furia --vencidos baku,xui,wu,kairen,mei
foto seiran chefe2 luaroxa 7600 460 2 --power furia --vencidos baku,xui,wu,kairen,mei
foto shin chefe2 fortaleza 8950 460 2 --power furia --vencidos $T
foto vila andar vila 700 150 1 --power furia --vencidos baku,xui --vistos intro_vila,luke_salvo
