#!/bin/bash
# Regrava os clipes desta pasta. Uso: GODOT=/caminho/do/godot ./gravar.sh [nome do clipe]   (sem nome = todos)
# SO_CORTE=1 só recorta os .avi que já existem em $TMPD. Precisa de xvfb e ffmpeg.
set -u
AQUI=$(cd "$(dirname "$0")" && pwd); JOGO="$AQUI/../../godot"
GODOT=${GODOT:-godot}; TMPD=${TMPD:-/tmp/gameplay-reel}; mkdir -p "$TMPD"
TODOS=baku,xui,wu,kairen,mei,shuyin,seiran
ALVO=${1:-}

# clipe nome cena fase x quadros semente quadro_inicial quadro_final [opções do jogo]
clipe() {
	local n=$1 c=$2 f=$3 x=$4 q=$5 s=$6 a=$7 b=$8; shift 8
	[ -n "$ALVO" ] && [ "$ALVO" != "$n" ] && return
	if [ -z "${SO_CORTE:-}" ]; then
		(cd "$JOGO" && xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --rendering-driver opengl3 --resolution 1280x720 \
			--write-movie "$TMPD/$n.avi" --fixed-fps 30 --quit-after "$q" -- --lang pt --go level "$f" --x "$x" --nodlg --semduelo \
			--diretor "$AQUI/diretor.gd" --cena "$c" --semente "$s" --diario "$TMPD/$n.txt" "$@" > "$TMPD/$n.log" 2>&1 < /dev/null)
	fi
	local ini dur fim
	ini=$(awk "BEGIN{printf \"%.4f\", $a/30}"); dur=$(awk "BEGIN{printf \"%.4f\", ($b-$a)/30}"); fim=$(awk "BEGIN{printf \"%.4f\", ($b-$a)/30-0.2}")
	ffmpeg -v error -y -i "$TMPD/$n.avi" -ss "$ini" -t "$dur" -af "afade=t=in:d=0.04,afade=t=out:st=$(awk "BEGIN{print $ini+$fim}"):d=0.2" \
		-c:v libx264 -preset veryfast -crf 20 -pix_fmt yuv420p -r 30 -c:a aac -b:a 192k -ar 48000 -movflags +faststart "$AQUI/$n.mp4"
	echo "$n.mp4 pronto"
}

clipe ren_combate   combate    torii     6750 330 20 26 292 --power furia --vencidos baku
clipe chefe_entrada chefe      torii     7120 260 1  20 238 --power furia
clipe poder_roubado poder      laminas   5250 290 1  23 288 --power furia --vencidos $TODOS
clipe corrente      corrente   palacio   6750 315 1  22 290 --power corrente --vencidos $TODOS --gravar
clipe luke          luke       ferreiros 5700 690 1  456 638 --vistos luke_salvo,cao --gravar
clipe plataforma    plataforma luaroxa   2330 300 1  28 284 --power furia --itens pena --vencidos $TODOS --gravar \
	--rota "2370:0.4:0.36,2835:0.4:-1,3225:0.4:0.45,4085:0.3:0.35,4850:0.4:-1,5230:0.4:-1,5620:0.4:0.35"
