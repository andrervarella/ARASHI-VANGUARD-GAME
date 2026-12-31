#!/bin/bash
# campanha.sh [--final bom|ruim] [--fechar nunca|recompensa|cena] [--ordem a,b,...]
# Joga a campanha inteira sem imagem, com jogo salvo próprio (não toca no seu).
AQUI=$(cd "$(dirname "$0")" && pwd); GODOT=${GODOT:-/home/claude/godot_bin/Godot_v4.4.1-stable_linux.x86_64}
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export XDG_DATA_HOME=$TMP
cd "$AQUI/../../godot" && timeout "${LIMITE_S:-900}" "$GODOT" --headless --fixed-fps 60 -- --lang pt --autostory --diretor "$AQUI/${ROTEIRO:-campanha}.gd" "$@" 2>&1 < /dev/null | grep -vE "^Godot|^$|OpenGL|QUADRO|leaked|still in use" 
exit "${PIPESTATUS[0]}"
