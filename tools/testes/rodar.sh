#!/bin/bash
# rodar.sh fase x quadros [opções]   ex.: rodar.sh torii 6000 900 --teste iframes
AQUI=$(cd "$(dirname "$0")" && pwd); GODOT=${GODOT:-/home/claude/godot_bin/Godot_v4.4.1-stable_linux.x86_64}
f=$1; x=$2; q=$3; shift 3
cd "$AQUI/../../godot" && timeout 200 "$GODOT" --headless --fixed-fps 60 --quit-after "$q" -- --lang pt --go level "$f" --x "$x" --nodlg --semduelo --diretor "$AQUI/teste_combate.gd" "$@" 2>&1 < /dev/null | grep -vE "^Godot|^$|OpenGL|at: |leaked|still in use"
