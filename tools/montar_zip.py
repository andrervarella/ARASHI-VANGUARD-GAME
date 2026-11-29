#!/usr/bin/env python3
"""Monta sprites do jogo direto do ZIP do PixelLab (/mcp/characters/<id>/download, já descompactado).
Uso: montar_zip.py <pasta_descompactada> <personagem> anim:fps:loop[:quadros] ...
quadros = lista de índices separados por vírgula (padrão: todos menos o 0 nos loops)."""
import json, os, sys, glob
from PIL import Image
src, nome = sys.argv[1], sys.argv[2]
R = os.path.join(os.path.dirname(__file__), '..', 'godot', 'assets', 'sprites', nome)
os.makedirs(R, exist_ok=True)
jp = os.path.join(R, nome + ".json")
meta = json.load(open(jp)) if os.path.exists(jp) and "--novo" not in sys.argv else {}
for spec in [a for a in sys.argv[3:] if a != "--novo"]:
    p = spec.split(':')
    an, fps, loop = p[0], int(p[1]), p[2] == '1'
    fr = sorted(glob.glob(os.path.join(src, '*', 'animations', an, 'east', 'frame_*.png')))
    use = [int(i) for i in p[3].split(',')] if len(p) > 3 else (list(range(1, len(fr))) if loop else list(range(len(fr))))
    files = []
    for k, i in enumerate(use):
        fn = f"{an}_{k:02d}.png"; Image.open(fr[i]).convert('RGBA').save(os.path.join(R, fn)); files.append(fn)
    w, h = Image.open(fr[0]).size
    meta[an] = {'frames': files, 'fps': fps, 'loop': loop, 'anchor': [0, 0], 'size': [w, h]}
    print(nome, an, len(files))
json.dump(meta, open(os.path.join(R, nome + '.json'), 'w'), indent=1)
