#!/bin/sh
# Build do Vercel: copia o jogo para dist/ e baixa músicas e efeitos (biblioteca PixelLab do dono)
# listados nas variáveis secretas MUSIC_URLS, MUSIC_URLS_2, MUSIC_URLS_3, MUSIC_URLS_4, MUSIC_URLS_5, MUSIC_URLS_6 e SFX_URLS ("nome|url;nome|url").
# Os links não ficam no repositório.
set -e
mkdir -p dist/music dist/sfx dist/video
cp index.* dist/
baixar() {
  lista="$1"; pasta="$2"; ext="$3"
  [ -z "$lista" ] && return 0
  echo "$lista" | tr ';' '\n' | while IFS='|' read -r nome url; do
    [ -z "$nome" ] && continue
    curl -fsSL "$url" -o "dist/$pasta/$nome.$ext" && echo "ok: $pasta/$nome" || echo "falhou: $pasta/$nome"
  done
}
baixar "$MUSIC_URLS" music mp3
baixar "$MUSIC_URLS_2" music mp3
baixar "$MUSIC_URLS_3" music mp3
baixar "$MUSIC_URLS_4" music mp3
baixar "$MUSIC_URLS_5" music mp3
baixar "$MUSIC_URLS_6" music mp3
baixar "$MUSIC_URLS_7" music mp3
baixar "$SFX_URLS" sfx wav
# (v0.23) cutscenes curtas dos finais (Higgsfield), em VIDEO_URLS ("nome|url;nome|url")
baixar "$VIDEO_URLS" video mp4
# (v0.26) vídeos que o dono gerou no Flow ficam no próprio branch web-build
cp video/*.mp4 dist/video/ 2>/dev/null || true
ls -la dist dist/music dist/sfx dist/video
