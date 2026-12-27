#!/bin/bash
# Monta a versão de PC (Windows e Linux) numa cópia do projeto, com músicas e vídeos dentro (na web eles vêm do site).
# Uso: exportar_pc.sh PASTA_DE_SAIDA    Precisa de: godot 4.4.1 (GODOT=...), modelos de exportação de Windows/Linux, ffmpeg.
set -e
AQUI=$(cd "$(dirname "$0")/.." && pwd); SAI=$(mkdir -p "$1" && cd "$1" && pwd); GODOT=${GODOT:-godot}; B=https://arashi-vanguard-prototipo.vercel.app
T=$(mktemp -d); cp -r "$AQUI/godot" "$T/godot"; rm -rf "$T/godot/build"; mkdir -p "$T/godot/assets/music" "$T/godot/assets/video"
for m in titulo fase chefe memoria vila abertura fase_{ferreiros,torii,palacio,mosteiro,porto,cerco,laminas,zafir,luaroxa,fortaleza} chefe_{baku,xui,wu,kairen,executor,mei,shuyin,seiran,shin}; do
	curl -fsS -o "$T/godot/assets/music/$m.mp3" "$B/music/$m.mp3"
done
for v in intro abertura final_bom; do   # final_ruim: vídeo C7 ainda não feito
	curl -fsS -o "$T/$v.mp4" "$B/video/$v.mp4"; ffmpeg -v error -y -i "$T/$v.mp4" -c:v libtheora -q:v 8 -c:a libvorbis -q:a 5 "$T/godot/assets/video/$v.ogv"
done
cd "$T/godot"; "$GODOT" --headless --import >/dev/null 2>&1 || true
for par in "Windows:windows:ARASHI VANGUARD.exe" "Linux:linux:ARASHI_VANGUARD.x86_64"; do
	IFS=: read -r pre pasta arq <<< "$par"; mkdir -p "$SAI/$pasta"; "$GODOT" --headless --export-release "$pre" "$SAI/$pasta/$arq" 2>&1 | grep -i "error" || true; ls -la "$SAI/$pasta"
done
rm -rf "$T"
