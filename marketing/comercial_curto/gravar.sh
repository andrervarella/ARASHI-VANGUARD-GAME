#!/bin/bash
cd /home/claude/arashi-vanguard-game/godot
G=/home/claude/godot_bin/Godot_v4.4.1-stable_linux.x86_64
while read n lv x pw; do
  timeout 400 xvfb-run -a -s "-screen 0 1920x1080x24" $G --rendering-driver opengl3 --resolution 1920x1080 --write-movie /tmp/ad/rec/$n.avi --fixed-fps 30 --quit-after 750 -- --go level $lv --x $x --nodlg --comercial --semduelo --gravar --lang pt --power $pw --log /tmp/ad/rec/$n.txt >/dev/null 2>&1
  echo "$n feito $(wc -l < /tmp/ad/rec/$n.txt)"
done <<LISTA
baku torii 7450 aereo

wu mosteiro 7500 reflexo



seiran luaroxa 7850 jade
shin fortaleza 9250 furia
LISTA
echo TUDO
