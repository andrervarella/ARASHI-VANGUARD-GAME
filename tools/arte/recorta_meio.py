#!/usr/bin/env python3
"""P57: recorta as folhas do plano do meio (fundo magenta) em peças transparentes, sem desfoque.
uso: recorta_meio.py PASTA_DAS_FOLHAS  (porto.png, zafir.png, luaroxa.png, fortaleza.png, 3840x2160)
O desenho vem ampliado 4x. Aqui ele volta ao pixel nativo e é reduzido pela metade escolhendo, em cada bloco 2x2,
um pixel que JÁ existe (nunca uma média), para o pixel ficar do tamanho do pixel dos fundos do jogo."""
import sys, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd
NOMES = {"porto": ["mastro", "guindaste", "poste_redes", "proa"], "zafir": ["coluna_seda", "palmeira", "biombo", "arco"],
         "luaroxa": ["cerejeira", "coluna_dragao", "pagode", "leao"], "fortaleza": ["pilar_corrente", "braseiro", "pilar_mascara", "torre"]}
SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../godot/assets/meio")

def metade(c, o):
    h, w = o.shape[0] // 2 * 2, o.shape[1] // 2 * 2
    C = c[:h, :w].reshape(h // 2, 2, w // 2, 2, 3).transpose(0, 2, 1, 3, 4).reshape(h // 2, w // 2, 4, 3).astype(float)
    O = o[:h, :w].reshape(h // 2, 2, w // 2, 2).transpose(0, 2, 1, 3).reshape(h // 2, w // 2, 4)
    n = O.sum(2)
    med = (C * O[..., None]).sum(2) / np.maximum(n, 1)[..., None]
    d = np.abs(C - med[:, :, None]).sum(3) + np.where(O, 0, 1e9)
    i = d.argmin(2)
    return np.take_along_axis(C, i[:, :, None, None], 2)[:, :, 0].astype(np.uint8), n >= 2

for folha, nomes in NOMES.items():
    a = np.array(Image.open(os.path.join(sys.argv[1], folha + ".png")).convert("RGB"))[2::4, 2::4]
    o = ~((a[..., 0] > 240) & (a[..., 1] < 20) & (a[..., 2] > 240))
    l, n = nd.label(nd.binary_dilation(o, iterations=6))
    caixas = sorted([s for i, s in enumerate(nd.find_objects(l)) if (l[s] == i + 1).sum() > 2000], key=lambda s: s[1].start)
    assert len(caixas) == 4, (folha, len(caixas))
    for nome, s in zip(nomes, caixas):
        c, m = a[s].copy(), o[s].copy()
        if nome == "cerejeira":   # furinhos entre as flores viravam pontos soltos
            f, k = nd.label(~m)
            for j in range(1, k + 1):
                if (f == j).sum() <= 14: m[f == j] = True
            idx = nd.distance_transform_edt(~o[s], return_distances=False, return_indices=True)
            c = np.where((m & ~o[s])[..., None], c[idx[0], idx[1]], c)
        ys, xs = np.where(m); c, m = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        if m.shape[0] % 2: c, m = np.pad(c, ((1, 0), (0, 0), (0, 0))), np.pad(m, ((1, 0), (0, 0)))
        c, m = metade(c, m)
        rgba = np.dstack([np.where(m[..., None], c, 0), np.where(m, 255, 0).astype(np.uint8)])
        Image.fromarray(rgba).save(os.path.join(SAIDA, f"{folha}_{nome}.png"), optimize=True)
        r, g, b = [rgba[..., i].astype(int) for i in range(3)]
        print(folha, nome, rgba.shape[1::-1], "magenta:", int((m & (r - g > 150) & (b - g > 150)).sum()))

# a proa veio cortada reta atrás: fica amarrada a um poste com redes, que cobre o corte
b, p = [Image.open(os.path.join(SAIDA, f"porto_{n}.png")).copy() for n in ("proa", "poste_redes")]
p = p.transpose(Image.FLIP_LEFT_RIGHT)
S = Image.new("RGBA", (70 + b.width, max(b.height, p.height)))
S.alpha_composite(b, (70, S.height - b.height)); S.alpha_composite(p, (0, S.height - p.height))
S.save(os.path.join(SAIDA, "porto_barco.png"), optimize=True)
os.remove(os.path.join(SAIDA, "porto_proa.png"))   # sozinha não vai para o jogo
