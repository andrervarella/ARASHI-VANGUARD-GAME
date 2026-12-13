import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
SRC = "/home/claude/arashi-vanguard-game/assets/cutscenes/c1_abertura_viral/quadro_final.png"
FONTE = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"
OURO = (255, 196, 64); CREME = (255, 241, 214)
img = Image.open(SRC).convert("RGB")
lg = Image.open("/tmp/ad/title.jpg").convert("RGB").crop((412, 22, 888, 224))
lum = np.asarray(lg).astype(int).max(axis=2)
logo = lg.convert("RGBA"); logo.putalpha(Image.fromarray(np.clip((lum - 70) * 2.2, 0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(0.8)))
av = Image.open("/home/claude/8-segundos-game/godot/assets/sprites/ui/av_games_fim.png").convert("RGB").crop((262, 60, 700, 392))
ava = np.asarray(av).astype(int).max(axis=2); avr = av.convert("RGBA"); avr.putalpha(Image.fromarray(np.clip((ava - 40) * 3, 0, 255).astype("uint8")))

def texto(d, txt, tam, cor, cx, cy, base):
    f = ImageFont.truetype(FONTE, tam)
    bb = f.getbbox(txt, stroke_width=6); w = bb[2] - bb[0]
    sh = Image.new("RGBA", base.size, (0, 0, 0, 0)); ImageDraw.Draw(sh).text((cx - w / 2 + 4, cy - tam / 2 + 6), txt, font=f, fill=(0, 0, 0, 200), stroke_width=6, stroke_fill=(0, 0, 0, 200))
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4)))
    ImageDraw.Draw(base).text((cx - w / 2, cy - tam / 2), txt, font=f, fill=cor, stroke_width=6, stroke_fill=(25, 6, 6))

def faz(W, H, topo, cx_src, logo_y, breve_y, av_y, nome):
    ih = H - topo; esc = ih / img.height; cw = W / esc
    x0 = int(cx_src - cw / 2)
    rec = img.crop((x0, 0, x0 + int(cw), img.height)).resize((W, ih), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2, 60, 2))
    base = Image.new("RGBA", (W, H), (10, 2, 4, 255))
    # faixa de cima: céu borrado continuando a imagem
    ext = rec.crop((0, 0, W, 60)).resize((W, topo + 60)).filter(ImageFilter.GaussianBlur(18))
    base.paste(ext, (0, 0)); base.paste(rec, (0, topo))
    g = np.zeros((H, W), np.uint8)
    for y in range(H):
        top = 248 if y < topo + 30 else (max(0.0, 1 - (y - (topo + 30)) / 360) * 248)
        bot = min(1, max(0, (y - (breve_y - 240)) / 300)) * 200
        g[y] = int(min(235, max(top, bot)))
    base.alpha_composite(Image.merge("RGBA", (Image.new("L", (W, H), 8), Image.new("L", (W, H), 2), Image.new("L", (W, H), 4), Image.fromarray(g))))
    lw = int(W * 0.8); l = logo.resize((lw, int(logo.height * lw / logo.width)), Image.LANCZOS)
    glow = Image.new("RGBA", base.size, (0, 0, 0, 0)); glow.alpha_composite(l, (int(W / 2 - lw / 2), int(logo_y - l.height / 2)))
    sombra = Image.new("RGBA", base.size, (0, 0, 0, 0)); sombra.putalpha(glow.getchannel("A").filter(ImageFilter.GaussianBlur(14)).point(lambda v: min(255, v * 2)))
    base.alpha_composite(sombra); base.alpha_composite(glow)
    texto(None, "EM BREVE", int(W * 0.1), OURO, W / 2, breve_y, base)
    if av_y:
        a = avr.resize((int(W * 0.17), int(avr.height * W * 0.17 / avr.width)), Image.LANCZOS)
        base.alpha_composite(a, (int(W / 2 - a.width / 2), int(av_y - a.height / 2)))
    base.convert("RGB").save(f"/tmp/ad/capa/{nome}.jpg", quality=94)

faz(1080, 1920, 300, 760, 300, 1690, 1835, "ARASHI_capa_reels_1080x1920")
faz(1080, 1350, 230, 760, 165, 1215, None, "ARASHI_post_feed_1080x1350")
