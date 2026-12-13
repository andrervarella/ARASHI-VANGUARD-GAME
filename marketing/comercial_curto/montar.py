"""Comercial ARASHI VANGUARD (1080x1920, 30 fps): cutscenes + gameplay gravado + narração do jogo."""
import os, sys, math, subprocess, cv2, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

AD = "/tmp/ad"
REPO = "/home/claude/arashi-vanguard-game"
CS = f"{REPO}/assets/cutscenes"
OUT = f"{AD}/build3"
os.makedirs(OUT, exist_ok=True)
W, H, FPS = 1080, 1920, 30
FONTE = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"
CREME = (255, 241, 214)
OURO = (255, 196, 64)
VERM = (235, 40, 30)
ESCURO = (25, 6, 6)
CY = 960            # centro da janela do jogo
TOPO, BAIXO = 262, 1660

# ---------------- textos ----------------
_cache = {}
def texto_img(txt, tam, cor=CREME, contorno=8, larg_max=1000):
    k = (txt, tam, cor, contorno)
    if k in _cache:
        return _cache[k]
    f = ImageFont.truetype(FONTE, tam, index=0)
    while f.getbbox(txt)[2] > larg_max and tam > 20:
        tam -= 4
        f = ImageFont.truetype(FONTE, tam, index=0)
    bb = f.getbbox(txt, stroke_width=contorno)
    im = Image.new("RGBA", (bb[2] - bb[0] + 30, bb[3] - bb[1] + 30), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.text((15 - bb[0] + 5, 15 - bb[1] + 8), txt, font=f, fill=(0, 0, 0, 170), stroke_width=contorno, stroke_fill=(0, 0, 0, 170))
    d.text((15 - bb[0], 15 - bb[1]), txt, font=f, fill=cor, stroke_width=contorno, stroke_fill=ESCURO)
    _cache[k] = im
    return im

def colar(base, im, cx, cy, escala=1.0, alfa=1.0, girar=0.0):
    if escala != 1.0:
        im = im.resize((max(1, int(im.width * escala)), max(1, int(im.height * escala))), Image.LANCZOS)
    if girar:
        im = im.rotate(girar, resample=Image.BICUBIC, expand=True)
    if alfa < 1.0:
        a = im.getchannel("A").point(lambda v: int(v * alfa))
        im = im.copy(); im.putalpha(a)
    base.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))

def pop(t):
    if t >= 8:
        return 1.0
    x = t / 8
    return 1.0 + 0.35 * (1 - x) ** 2 * math.cos(x * 3.0)

# ---------------- fontes de quadro ----------------
class Fonte:
    """lê um vídeo em sequência; quadro(i) com i crescente"""
    def __init__(self, path):
        self.cap = cv2.VideoCapture(path); self.i = -1; self.f = None
    def quadro(self, i):
        if i < self.i:
            self.cap.set(cv2.CAP_PROP_POS_FRAMES, i); self.i = i - 1
        while self.i < i:
            ok, f = self.cap.read()
            if not ok:
                break
            self.f = f; self.i += 1
        return self.f

def fundo_de(src):
    h, w = src.shape[:2]
    p = cv2.resize(src, (480, int(480 * h / w)), interpolation=cv2.INTER_AREA)
    p = cv2.GaussianBlur(p, (0, 0), 9)
    esc = H / p.shape[0]
    p = cv2.resize(p, (int(p.shape[1] * esc), H), interpolation=cv2.INTER_LINEAR)
    x0 = (p.shape[1] - W) // 2
    return cv2.convertScaleAbs(p[:, x0:x0 + W], alpha=0.36, beta=0)

def janela(src, cx, lado, zoom=1.0):
    h, w = src.shape[:2]
    lado = lado / zoom
    x0 = int(max(0, min(w - lado, cx - lado / 2)))
    y0 = int((h - lado) / 2) if h < 1000 else max(0, int(h - lado - 5))
    rec = src[y0:y0 + int(lado), x0:x0 + int(lado)]
    return cv2.resize(rec, (W, W), interpolation=cv2.INTER_AREA if lado > W else cv2.INTER_CUBIC)

def compor(src, cx, lado, zoom=1.0):
    base = fundo_de(src)
    jan = janela(src, cx, lado, zoom)
    y0 = CY - W // 2
    base[y0:y0 + W] = jan
    for yy in (y0 - 6, y0 + W):
        base[yy:yy + 6] = (40, 170, 230)
    return base

def para_pil(bgr):
    return Image.fromarray(cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)).convert("RGBA")

# ---------------- linha do tempo ----------------
# cada cena: (nome, lista de (fonte, quadro_origem, centro_x, lado, zoom))
c1 = f"{CS}/c1_abertura_viral/video.mp4"
c2 = f"{CS}/c2_lua_vermelha/video.mp4"
def cut(fonte, n, t0, fps_src=24, cx=640, lado=720, z0=1.0, z1=1.08):
    return [(fonte, int((t0 + k / FPS) * fps_src), cx, lado, z0 + (z1 - z0) * k / max(1, n - 1)) for k in range(n)]
def gp(nome, a, b, cx, z=1.0):
    return [(f"{AD}/{nome}.avi", i, cx, 860, z) for i in range(a, b)]

CENTRO = {'baku': 1222, 'xui': 1400, 'wu': 1295, 'kairen': 1142, 'mei': 1300, 'shuyin': 1500, 'seiran': 1329, 'shin': 1252}
PECADOS = [('IRA', 'baku', 100), ('GULA', 'xui', 140), ('PREGUIÇA', 'wu', 145), ('AVAREZA', 'kairen', 178),
           ('INVEJA', 'mei', 98), ('LUXÚRIA', 'shuyin', 183), ('SOBERBA', 'seiran', 105)]
import json as _j
TR = _j.load(open(f"{AD}/trechos.json"))
def _cxs(src, a, b, fixo):
    # centro da janela quadro a quadro (meio entre Ren e o chefe), suavizado
    L = [l.split() for l in open(f"{AD}/rec/{src}.txt")]
    off = 750 - len(L)
    xs = []
    for i in range(a, b):
        l = L[min(len(L) - 1, max(0, i - off))]
        bx, px = float(l[2]), float(l[3])
        xs.append((bx + px) / 2 * 1920 if 0 <= bx <= 1 and 0 <= px <= 1 else fixo)
    sm = []
    for k in range(len(xs)):
        jan = xs[max(0, k - 12):k + 13]
        sm.append(sum(jan) / len(jan))
    return sm
def rec(k, zoom=1.0):
    v = TR[k]
    cx = _cxs(v['src'], v['a'], v['b'], v['cx'])
    return [(f"{AD}/rec/{v['src']}.avi", i, cx[j], 860, zoom) for j, i in enumerate(range(v['a'], v['b']))]
CORTE = 36
CENAS = []
CENAS.append(("s1_gancho", cut(c1, 198, 0.0)))
s3 = []
for pec, boss, a in PECADOS:
    s3 += rec(boss)
CENAS.append(("s3_pecados", s3))
CENAS.append(("s4_poderes", rec('pw1') + rec('pw2') + rec('pw3')))
CENAS.append(("s5_shin", rec('shin')))
FIM_N = 150

inicio, t = {}, 0
for nome, qs in CENAS:
    inicio[nome] = t; t += len(qs)
inicio["s6_fim"] = t
TOTAL = t + FIM_N

S3 = inicio["s3_pecados"]
TEXTOS = [
    (8, 140, "7 DEMÔNIOS", 150, VERM, TOPO),
    (140, 170, "1 FERREIRO", 140, CREME, TOPO),
    (170, 198, "E UM CÃO", 150, OURO, TOPO),
]
for k, (pec, boss, a) in enumerate(PECADOS):
    a0 = S3 + k * CORTE
    TEXTOS.append((a0, a0 + CORTE, pec, 160, VERM if k % 2 == 0 else OURO, TOPO))
TEXTOS.append((S3, inicio["s4_poderes"], "7 PECADOS. 7 CHEFES.", 70, CREME, BAIXO))
S4 = inicio["s4_poderes"]
TEXTOS += [(S4 + 2, inicio["s5_shin"], "USE O PODER DELES", 110, OURO, TOPO)]
for k, (nome_p, dono) in enumerate([("QUEDA DO MONARCA", "PODER DE SEIRAN"), ("REFLEXO DO FERREIRO", "PODER DE MEI SHIAN"), ("BOCARRA DE JADE", "PODER DE XUI")]):
    TEXTOS.append((S4 + k * 45 + 3, S4 + (k + 1) * 45, nome_p, 84, OURO, BAIXO - 30))
    TEXTOS.append((S4 + k * 45 + 8, S4 + (k + 1) * 45, dono, 54, CREME, BAIXO + 62))
S5 = inicio["s5_shin"]
TEXTOS += [
    (S5 + 2, inicio["s6_fim"], "O SENHOR DOS 7", 100, VERM, TOPO),
    (S5 + 30, inicio["s6_fim"], "TE ESPERA", 110, OURO, BAIXO),
]
CORTES = {inicio[n] for n, _ in CENAS} | {S3 + k * CORTE for k in range(7)} | {S4 + 45, S4 + 90}

# ---------------- cartão final ----------------
def cartao():
    tit = cv2.imread(f"{AD}/title.jpg")
    fundo = cv2.convertScaleAbs(fundo_de(tit), alpha=1.25)
    # logo do jogo recortado da tela de título, com máscara pelo brilho
    lg = Image.open(f"{AD}/title.jpg").convert("RGB").crop((412, 22, 888, 224))
    a = np.asarray(lg).astype(int)
    lum = a.max(axis=2)
    m = np.clip((lum - 70) * 2.2, 0, 255).astype("uint8")
    m = Image.fromarray(m).filter(ImageFilter.GaussianBlur(0.8))
    logo = lg.convert("RGBA"); logo.putalpha(m)
    logo = logo.resize((980, int(logo.height * 980 / logo.width)), Image.LANCZOS)
    av = Image.open("/home/claude/8-segundos-game/godot/assets/sprites/ui/av_games_fim.png").convert("RGB").crop((262, 60, 700, 392))
    ava = np.asarray(av).astype(int).max(axis=2)
    mask = Image.fromarray(np.clip((ava - 40) * 3, 0, 255).astype("uint8"))
    avr = av.convert("RGBA"); avr.putalpha(mask)
    avr = avr.resize((400, int(avr.height * 400 / avr.width)), Image.LANCZOS)
    return fundo, logo, avr

def quadro_fim(k, fundo, logo, avr):
    im = para_pil(fundo)
    e = pop(k) if k < 10 else 1.0 + 0.012 * math.sin(k * 0.10)
    colar(im, logo, W / 2, 560, e)
    if k >= 26:
        colar(im, texto_img("EM BREVE", 140, OURO, 9), W / 2, 880, pop(k - 26), girar=-3)
    if k >= 52:
        pul = 1.0 + 0.05 * math.sin((k - 52) * 0.25)
        bot = texto_img("SEGUE @_avgames", 80, CREME, 8)
        caixa = Image.new("RGBA", (bot.width + 70, bot.height + 36), (0, 0, 0, 0))
        ImageDraw.Draw(caixa).rounded_rectangle((0, 0, caixa.width - 1, caixa.height - 1), radius=40,
                                                 fill=(170, 22, 18, 235), outline=OURO + (255,), width=6)
        caixa.alpha_composite(bot, (35, 18))
        colar(im, caixa, W / 2, 1120, pop(k - 52) * pul)
    if k >= 40:
        colar(im, avr, W / 2, 1450, alfa=min(1.0, (k - 40) / 12))
    if k < 4:
        im = Image.blend(im, Image.new("RGBA", im.size, (255, 245, 235, 255)), 0.3 * (1 - k / 4))
    return im

# ---------------- render ----------------
def abre_enc(nome):
    tmp = f"{OUT}/{nome}.tmp.mp4"
    p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
                          "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "18", "-preset", "veryfast",
                          "-pix_fmt", "yuv420p", "-r", str(FPS), tmp], stdin=subprocess.PIPE)
    return p, tmp

def textos_em(im, g):
    for (a, b, txt, tam, cor, y) in TEXTOS:
        if a <= g < b:
            ti = texto_img(txt, tam, cor)
            colar(im, ti, W / 2, y, min(pop(g - a), 1060 / ti.width))

def flash_em(im, g):
    for c in CORTES:
        if 0 <= g - c < 3:
            return Image.blend(im, Image.new("RGBA", im.size, (255, 245, 235, 255)), 0.4 * (1 - (g - c) / 3))
    return im

so = sys.argv[1:]  # opcional: quadros globais para prévia
fontes = {}
if so:
    alvo = sorted(int(x) for x in so)
g = 0
for nome, qs in CENAS:
    enc = None if so else abre_enc(nome)
    for (fonte, i, cx, lado, z) in qs:
        if so and g not in alvo:
            g += 1; continue
        src = fontes.setdefault(fonte, Fonte(fonte)).quadro(i)
        im = para_pil(compor(src, cx, lado, z))
        textos_em(im, g)
        im = flash_em(im, g)
        if so:
            im.convert("RGB").save(f"{OUT}/prev_{g:05d}.jpg", quality=90)
        else:
            enc[0].stdin.write(im.convert("RGB").tobytes())
        g += 1
    if enc:
        enc[0].stdin.close(); assert enc[0].wait() == 0; os.replace(enc[1], f"{OUT}/{nome}.mp4")
    print(nome, "ok", g, flush=True)

fundo, logo, avr = cartao()
enc = None if so else abre_enc("s6_fim")
for k in range(FIM_N):
    if so and g not in alvo:
        g += 1; continue
    im = quadro_fim(k, fundo, logo, avr)
    if so:
        im.convert("RGB").save(f"{OUT}/prev_{g:05d}.jpg", quality=90)
    else:
        enc[0].stdin.write(im.convert("RGB").tobytes())
    g += 1
if enc:
    enc[0].stdin.close(); assert enc[0].wait() == 0; os.replace(enc[1], f"{OUT}/s6_fim.mp4")
import json
json.dump({"inicio": inicio, "total": TOTAL, "s3": S3, "corte": CORTE}, open(f"{AD}/tempos.json", "w"))
print("total", TOTAL, TOTAL / FPS, inicio)
