"""Short 1 — "Fiz um jogo inteiro pelo celular" (1080x1920, 30 fps, ~30,5 s).
Narração ElevenLabs (voz Marcio - Viral Hook Narrator) com tempos por palavra; gameplay gravado do jogo."""
import os, sys, json, math, subprocess, cv2, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H, FPS = 1080, 1920, 30
REPO = "/home/claude/arashi-vanguard-game"
STORY = f"{REPO}/godot/assets/story"
REC = "/tmp/ad/rec"
OUT = "/tmp/v1/build"
os.makedirs(OUT, exist_ok=True)
F_SANS = "/usr/share/fonts/opentype/noto/NotoSansCJK-Black.ttc"
F_SERIF = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"
CREME = (255, 241, 214); OURO = (255, 196, 64); VERM = (235, 40, 30); ESCURO = (20, 5, 5)
WORDS = json.load(open("/tmp/v1/words.json"))
TR = json.load(open("/tmp/v1/trechos.json"))
TOTAL = 30.6
NF = int(TOTAL * FPS)
CY = 940  # centro da janela do jogo

# ---------------- texto ----------------
_tc = {}
def texto_img(txt, tam, cor, fonte=F_SANS, contorno=9):
    k = (txt, tam, cor, fonte, contorno)
    if k in _tc:
        return _tc[k]
    f = ImageFont.truetype(fonte, tam)
    bb = f.getbbox(txt, stroke_width=contorno)
    im = Image.new("RGBA", (bb[2] - bb[0] + 30, bb[3] - bb[1] + 30), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.text((15 - bb[0] + 4, 15 - bb[1] + 7), txt, font=f, fill=(0, 0, 0, 160), stroke_width=contorno, stroke_fill=(0, 0, 0, 160))
    d.text((15 - bb[0], 15 - bb[1]), txt, font=f, fill=cor, stroke_width=contorno, stroke_fill=ESCURO)
    _tc[k] = im
    return im

def colar(base, im, cx, cy, esc=1.0, alfa=1.0):
    if esc != 1.0:
        im = im.resize((max(1, int(im.width * esc)), max(1, int(im.height * esc))), Image.LANCZOS)
    if alfa < 1.0:
        im = im.copy(); im.putalpha(im.getchannel("A").point(lambda v: int(v * alfa)))
    base.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))

def pop(dt):
    if dt >= 0.27:
        return 1.0
    x = dt / 0.27
    return 1.0 + 0.32 * (1 - x) ** 2 * math.cos(x * 3.0)

# legendas: blocos de até 3 palavras, quebrando na pontuação; palavra falada em dourado
blocos, cur = [], []
for w in WORDS:
    cur.append(w)
    if len(cur) == 3 or w[0][-1] in ".,…" or w[0].endswith("..."):
        blocos.append(cur); cur = []
if cur:
    blocos.append(cur)
for i, b in enumerate(blocos):
    b_ini = b[0][1]
    b_fim = blocos[i + 1][0][1] if i + 1 < len(blocos) else TOTAL
    blocos[i] = (b_ini, min(b_fim, b[-1][2] + 0.7), b)

def limpa(p):
    return p.strip(".,…").upper()

def legenda(base, t, cy, tam=78):
    for (a, b, ws) in blocos:
        if a <= t < b:
            partes = [limpa(w[0]) for w in ws]
            ims = []
            for w, p in zip(ws, partes):
                ativo = w[1] <= t
                cor = OURO if (w[1] <= t < w[2] + 0.12) else (CREME if ativo else (150, 140, 130))
                ims.append((texto_img(p, tam, cor), ativo, w))
            esp = tam * 0.42
            larg = sum(im.width - 30 for im, _, _ in ims) + esp * (len(ims) - 1)
            esc = min(1.0, 1000 / max(1, larg))
            x = W / 2 - larg * esc / 2
            fila = []
            for im, ativo, w in ims:
                pw = (im.width - 30) * esc
                e = esc * (1 + (pop(t - w[1]) - 1) * 0.45 if ativo and t - w[1] < 0.27 else 1.0)
                fila.append((t - w[1] if ativo else 99, im, x + pw / 2, e))
                x += pw + esp * esc
            for _, im, cx, e in sorted(fila, key=lambda f: -f[0]):
                colar(base, im, cx, cy, e)
            return

def titulo_topo(base, t):
    if 1.55 <= t < 18.3:
        k = t - 1.55
        colar(base, texto_img("FIZ UM JOGO INTEIRO", 70, CREME, F_SANS, 8), W / 2, 215, pop(k))
        if k >= 0.25:
            colar(base, texto_img("SÓ PELO CELULAR", 84, OURO, F_SANS, 9), W / 2, 315, pop(k - 0.25))

# ---------------- fontes de imagem ----------------
class Video:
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
_vid = {}
def vid(p):
    if p not in _vid:
        _vid[p] = Video(p)
    return _vid[p]
_img = {}
def img(p):
    if p not in _img:
        _img[p] = cv2.imread(p)
    return _img[p]

def fundo(src):
    h, w = src.shape[:2]
    p = cv2.resize(src, (360, int(360 * h / w)), interpolation=cv2.INTER_AREA)
    p = cv2.GaussianBlur(p, (0, 0), 7)
    e = H / p.shape[0]
    p = cv2.resize(p, (int(p.shape[1] * e), H))
    x0 = (p.shape[1] - W) // 2
    return cv2.convertScaleAbs(p[:, x0:x0 + W], alpha=0.33)

def janela(src, cx, lado, zoom=1.0, fundo_y=None):
    h, w = src.shape[:2]
    lado = lado / zoom
    x0 = int(max(0, min(w - lado, cx - lado / 2)))
    y0 = int((h - lado) / 2) if fundo_y is None else int(max(0, min(h - lado, fundo_y - lado)))
    rec = src[y0:y0 + int(lado), x0:x0 + int(lado)]
    return cv2.resize(rec, (W, W), interpolation=cv2.INTER_AREA if lado > W else cv2.INTER_CUBIC)

def compor(src, cx, lado, zoom=1.0, fundo_y=None):
    base = fundo(src)
    jan = janela(src, cx, lado, zoom, fundo_y)
    y0 = CY - W // 2
    base[y0:y0 + W] = jan
    for yy in (y0 - 5, y0 + W):
        base[yy:yy + 5] = (30, 30, 160)
    return base

def bgr2pil(b):
    return Image.fromarray(cv2.cvtColor(b, cv2.COLOR_BGR2RGB)).convert("RGBA")

# celular deitado com o jogo na tela (desenhado uma vez)
PH_W, PH_H = 1064, 532
SCR = (40, 30, PH_W - 40, PH_H - 30)  # área da tela dentro do aparelho
def faz_celular():
    s = 2
    im = Image.new("RGBA", (PH_W * s, PH_H * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, PH_W * s - 1, PH_H * s - 1), radius=70 * s, fill=(18, 18, 22, 255), outline=(90, 90, 100, 255), width=5 * s)
    d.rounded_rectangle((SCR[0] * s - 4, SCR[1] * s - 4, SCR[2] * s + 4, SCR[3] * s + 4), radius=26 * s, fill=(0, 0, 0, 0))
    d.ellipse((14 * s, (PH_H // 2 - 9) * s, 32 * s, (PH_H // 2 + 9) * s), fill=(40, 40, 50, 255))  # câmera
    d.rounded_rectangle(((PH_W // 2 - 70) * s, -6 * s, (PH_W // 2 + 70) * s, 0), radius=4, fill=(60, 60, 70, 255))
    return im.resize((PH_W, PH_H), Image.LANCZOS)
CELULAR = faz_celular()
MASC = Image.new("L", (SCR[2] - SCR[0], SCR[3] - SCR[1]), 0)
ImageDraw.Draw(MASC).rounded_rectangle((0, 0, MASC.width - 1, MASC.height - 1), radius=26, fill=255)

def cena_celular(src, k, n, entrada=False):
    # fundo escuro avermelhado, celular no centro com o jogo rodando
    base = cv2.convertScaleAbs(fundo(src), alpha=0.8)
    im = bgr2pil(base)
    sw, sh = SCR[2] - SCR[0], SCR[3] - SCR[1]
    tela = cv2.resize(src, (sw, sh), interpolation=cv2.INTER_AREA)
    tel = bgr2pil(tela); tel.putalpha(MASC)
    ph = CELULAR.copy(); ph.alpha_composite(tel, (SCR[0], SCR[1]))
    esc = 1.0 + 0.05 * k / max(1, n)
    if entrada and k < 9:
        x = k / 9
        esc *= 0.55 + 0.45 * (1 - (1 - x) ** 3)
    colar(im, ph, W / 2, CY, esc)
    # brilho no vidro
    return im

# ---------------- linha do tempo ----------------
def gp(key, n, zoom0=1.04, zoom1=1.10, lado=900):
    v = TR[key]; a = v["a"]
    return [("gp", f"{REC}/{v['src']}.avi", a + k, v["cx"], lado, zoom0 + (zoom1 - zoom0) * k / max(1, n - 1)) for k in range(n)]
def pintura(nome, n, cx=None, z0=1.0, z1=1.08):
    return [("img", f"{STORY}/{nome}.jpg", cx, z0 + (z1 - z0) * k / max(1, n - 1)) for k in range(n)]
def cel(key, n, entrada=False):
    v = TR[key]
    return [("cel", f"{REC}/{v['src']}.avi", v["a"] + k, k, n, entrada) for k in range(n)]
C1 = f"{REPO}/assets/cutscenes/c1_abertura_viral/video.mp4"

def seg(t0, t1):
    return int(round(t1 * FPS)) - int(round(t0 * FPS))

TL = []
TL += [("preto",)] * seg(0.0, 1.55)
TL += cel("corrida", seg(1.55, 4.9), entrada=True)
TL += [("c1", int((0.6 + k / FPS) * 24), 1.0 + 0.06 * k / 80) for k in range(seg(4.9, 7.6))]
TL += gp("baku", seg(7.6, 11.05))
n1 = seg(11.05, 13.2); n2 = seg(13.2, 15.4)
TL += gp("wu_pw", n1, 1.0, 1.0, lado=1000) + cel("seiran", n2)
TL += gp("shin", seg(15.4, 16.75), 1.0, 1.06)
TL += gp("rua_pw", seg(16.75, 17.5), 1.05, 1.12)
TL += pintura("forma_carmesim", seg(17.5, 18.3), 900)
TL += [("logo",)] * seg(18.3, 20.25)
TL += pintura("forja_corrente", seg(20.25, 21.12), None, 1.04, 1.1)
TL += pintura("pingente_luz", seg(21.12, 21.95))
TL += pintura("sete_marcas", seg(21.95, 23.3), None, 1.0, 1.1)
TL += gp("seiran2", seg(23.3, 24.45), 1.0, 1.06) + gp("shin2", seg(24.45, 25.6), 1.0, 1.06)
FIM0 = len(TL)
TL += [("fim",)] * (NF - len(TL))
CORTES = {int(round(t * FPS)) for t in (1.55, 4.9, 7.6, 11.05, 13.2, 15.4, 16.75, 17.5, 20.25, 21.12, 21.95, 23.3, 24.45)}

# logo do jogo (recorte da tela de título) e da AV Games
def logos():
    tit = cv2.imread(f"{REPO}/marketing/titulo_com_logo_v1.jpg")
    lg = Image.open(f"{REPO}/marketing/titulo_com_logo_v1.jpg").convert("RGB").crop((412, 22, 888, 224))
    lum = np.asarray(lg).astype(int).max(axis=2)
    logo = lg.convert("RGBA"); logo.putalpha(Image.fromarray(np.clip((lum - 70) * 2.2, 0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(0.8)))
    logo = logo.resize((960, int(logo.height * 960 / logo.width)), Image.LANCZOS)
    av = Image.open("/home/claude/8-segundos-game/godot/assets/sprites/ui/av_games_fim.png").convert("RGB").crop((262, 60, 700, 392))
    ava = np.asarray(av).astype(int).max(axis=2)
    avr = av.convert("RGBA"); avr.putalpha(Image.fromarray(np.clip((ava - 40) * 3, 0, 255).astype("uint8")))
    avr = avr.resize((380, int(avr.height * 380 / avr.width)), Image.LANCZOS)
    return cv2.convertScaleAbs(fundo(tit), alpha=1.3), logo, avr
FUNDO_T, LOGO, AVL = logos()

def quadro(g):
    t = g / FPS
    item = TL[g]
    kind = item[0]
    cap_y, cap_tam, mostra_cap = 1640, 76, True
    if kind == "preto":
        im = Image.new("RGBA", (W, H), (6, 2, 3, 255))
        # vinheta vermelha pulsando no gancho
        r = 0.5 + 0.5 * math.sin(t * 7)
        glow = Image.new("RGBA", (W, H), (120, 10, 10, int(30 + 25 * r)))
        im.alpha_composite(glow)
        cap_y, cap_tam = 960, 110
    elif kind == "cel":
        _, p, i, k, n, ent = item
        im = cena_celular(vid(p).quadro(i), k, n, ent)
    elif kind == "gp":
        _, p, i, cx, lado, z = item
        im = bgr2pil(compor(vid(p).quadro(i), cx, lado, z, fundo_y=1078))
    elif kind == "c1":
        _, i, z = item
        im = bgr2pil(compor(vid(C1).quadro(i), 640, 720, z))
    elif kind == "img":
        _, p, cx, z = item
        src = img(p); h, w = src.shape[:2]
        e = 1080 / h
        src2 = cv2.resize(src, (int(w * e), 1080), interpolation=cv2.INTER_AREA)
        im = bgr2pil(compor(src2, (cx or w / 2) * e, 1080, z))
    elif kind == "logo":
        im = bgr2pil(FUNDO_T)
        k = t - 19.15
        if k >= 0:
            colar(im, LOGO, W / 2, CY, pop(k))
    else:  # fim
        im = bgr2pil(FUNDO_T)
        k = (g - FIM0) / FPS
        colar(im, LOGO, W / 2, 520, pop(k) if k < 0.3 else 1.0 + 0.01 * math.sin(k * 3))
        if k >= 0.6:
            colar(im, texto_img("EM BREVE", 130, OURO, F_SERIF, 9), W / 2, 830, pop(k - 0.6))
        if k >= 1.3:
            pul = 1.0 + 0.05 * math.sin((k - 1.3) * 7)
            bot = texto_img("SEGUE @_avgames", 76, CREME, F_SANS, 7)
            caixa = Image.new("RGBA", (bot.width + 70, bot.height + 36), (0, 0, 0, 0))
            ImageDraw.Draw(caixa).rounded_rectangle((0, 0, caixa.width - 1, caixa.height - 1), radius=40, fill=(170, 22, 18, 235), outline=OURO + (255,), width=6)
            caixa.alpha_composite(bot, (35, 18))
            colar(im, caixa, W / 2, 1060, pop(k - 1.3) * pul)
        if k >= 1.0:
            colar(im, AVL, W / 2, 1360, alfa=min(1.0, (k - 1.0) / 0.4))
        cap_y, cap_tam = 1700, 64
    if kind in ("cel", "gp", "c1", "img"):
        titulo_topo(im, t)
    if mostra_cap:
        legenda(im, t, cap_y, cap_tam)
    for c in CORTES:
        if 0 <= g - c < 3:
            im = Image.blend(im, Image.new("RGBA", im.size, (255, 245, 235, 255)), 0.35 * (1 - (g - c) / 3))
            break
    return im.convert("RGB")

if __name__ == "__main__":
    so = [int(x) for x in sys.argv[1:]]
    if so:
        for g in so:
            quadro(g).save(f"{OUT}/prev_{g:04d}.jpg", quality=88)
        sys.exit()
    tmp = f"{OUT}/video.tmp.mp4"
    p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                          "-c:v", "libx264", "-crf", "19", "-preset", "veryfast", "-pix_fmt", "yuv420p", tmp], stdin=subprocess.PIPE)
    for g in range(NF):
        p.stdin.write(quadro(g).tobytes())
    p.stdin.close(); assert p.wait() == 0
    os.replace(tmp, f"{OUT}/video.mp4")
    print("ok", NF)
