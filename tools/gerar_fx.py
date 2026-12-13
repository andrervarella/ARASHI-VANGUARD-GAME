#!/usr/bin/env python3
"""Gera texturas de efeito lisas (brancas, alfa em degradê) para tingir no Godot com mistura aditiva.
Acabamento do "Ataque 1/Ataque 2" da ficha AV-FIC-001: arco com núcleo claro e brilho que se apaga."""
import numpy as np
from PIL import Image
import os
OUT = os.path.join(os.path.dirname(__file__), '..', 'godot', 'assets', 'fx')
os.makedirs(OUT, exist_ok=True)

def save(a, n):
    a = np.clip(a, 0, 1)
    img = np.zeros(a.shape + (4,), np.uint8)
    img[..., :3] = 255
    img[..., 3] = (a * 255).astype(np.uint8)
    Image.fromarray(img, 'RGBA').save(os.path.join(OUT, n))

S = 512
y, x = np.mgrid[0:S, 0:S].astype(float)
cx, cy = S * 0.5, S * 0.5
r = np.hypot(x - cx, y - cy) / (S * 0.5)
ang = np.arctan2(y - cy, x - cx)

# arco de corte: meia-lua à direita (de -80° a +80°), afinando nas pontas, borda externa nítida
span = np.deg2rad(80)
t = np.clip(1 - np.abs(ang) / span, 0, 1)          # 1 no meio, 0 nas pontas
espessura = 0.08 + 0.38 * np.sin(t * np.pi / 2) ** 1.2
d = (0.92 - r) / espessura                          # 0 na borda externa, 1 na interna
core = np.exp(-((d - 0.10) / 0.16) ** 2) * (t > 0)
glow = np.clip(1 - d, 0, 1) ** 1.1 * (d > -0.05) * (t > 0)
fora = np.clip(1 - (r - 0.92) / 0.03, 0, 1)
arco = np.maximum(core, glow * 0.75) * fora * np.clip(t * 3, 0, 1)
save(arco, 'arco.png')

# brilho radial
save(np.clip(1 - r, 0, 1) ** 2.2, 'brilho.png')
# anel suave (onda sonora / choque)
save(np.exp(-((r - 0.82) / 0.07) ** 2) + 0.25 * np.exp(-((r - 0.82) / 0.18) ** 2), 'anel.png')
# faísca de 4 pontas
st = np.maximum(np.exp(-np.abs(x - cx) / 6) * np.clip(1 - np.abs(y - cy) / (S * 0.5), 0, 1),
                np.exp(-np.abs(y - cy) / 6) * np.clip(1 - np.abs(x - cx) / (S * 0.5), 0, 1))
save(np.maximum(st ** 1.3, np.clip(1 - r * 2.5, 0, 1) ** 2), 'faisca.png')
# estocada: feixe horizontal afinando para a ponta
W, H = 512, 96
yy, xx = np.mgrid[0:H, 0:W].astype(float)
u = xx / W
larg = (1 - u) ** 0.5 * 0.9 + 0.03
dy = np.abs(yy - H / 2) / (H / 2)
feixe = np.exp(-(dy / (larg * 0.45)) ** 2) + 0.4 * np.exp(-(dy / larg) ** 2)
feixe *= np.clip(u * 8, 0, 1)
save(feixe, 'estocada.png')
print('ok')
