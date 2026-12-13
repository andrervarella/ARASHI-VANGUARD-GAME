#!/usr/bin/env python3
"""Recalcula o ponto de apoio (pés) de um conjunto de sprites: média x das 30 linhas de baixo do 1º quadro."""
import json, sys, os
from PIL import Image
for nome in sys.argv[1:]:
    d = os.path.join(os.path.dirname(__file__), '..', 'godot', 'assets', 'sprites', nome)
    m = json.load(open(os.path.join(d, nome + '.json')))
    primeiro = next(iter(m.values()))['frames'][0]
    im = Image.open(os.path.join(d, primeiro)); px = im.load(); b = im.getbbox()
    xs = [x for y in range(b[3] - 30, b[3]) for x in range(im.width) if px[x, y][3] > 0]
    ax = round(sum(xs) / len(xs), 1)
    for a in m.values():
        a['anchor'] = [ax, b[3]]
    json.dump(m, open(os.path.join(d, nome + '.json'), 'w'), indent=1)
    print(nome, ax, b[3])
