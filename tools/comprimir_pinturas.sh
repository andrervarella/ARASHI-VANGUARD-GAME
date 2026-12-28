#!/bin/bash
# Rodar antes de TODO export: pinturas (.jpg de story/portraits) em WebP 0.85 e sem registros órfãos.
# Os .import não vão para o Git; sem isto cada pintura nova pesa ~2,6 MB no jogo em vez de ~0,4 MB.
GODOT=${GODOT:-/home/claude/godot_bin/Godot_v4.4.1-stable_linux.x86_64}
cd "$(dirname "$0")/../godot" || exit 1
"$GODOT" --headless --import >/dev/null 2>&1
sed -i 's/^compress\/mode=0/compress\/mode=1/; s/^compress\/lossy_quality=.*/compress\/lossy_quality=0.85/' assets/story/*.jpg.import assets/ui/title.jpg.import
sed -i 's/^mipmaps\/generate=false/mipmaps\/generate=true/' assets/ui/logo_alpha.png.import
"$GODOT" --headless --import >/dev/null 2>&1
# registro órfão (.import sem o arquivo) faz o jogo abrir a imagem velha: avisa em vez de deixar passar
r=0; for i in assets/story/*.import assets/portraits/*.import; do [ -f "${i%.import}" ] || { echo "ORFAO: $i (apagar)"; r=1; }; done
echo "sem compressao: $(grep -l '^compress/mode=0' assets/story/*.import | wc -l)"; exit $r
