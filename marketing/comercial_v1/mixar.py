import subprocess, numpy as np, json
SR = 48000
AD = "/tmp/ad"
V = "/home/claude/arashi-vanguard-game/godot/assets/voz"
SFX = "/home/claude/arashi-vanguard-game/godot/assets/sfx"
CS = "/home/claude/arashi-vanguard-game/assets/cutscenes"
T = json.load(open(f"{AD}/tempos.json"))
I = T["inicio"]; s = lambda k: I[k] / 30
N = int(T["total"] / 30 * SR)

def ler(p, ss=None, dur=None, filtro=None):
    cmd = ["ffmpeg", "-loglevel", "error"] + (["-ss", str(ss)] if ss is not None else []) + (["-t", str(dur)] if dur else []) + ["-i", p]
    cmd += (["-af", filtro] if filtro else []) + ["-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(cmd, capture_output=True).stdout, dtype=np.float32).reshape(-1, 2).copy()

def bordas(x, ms=12):
    k = int(ms / 1000 * SR)
    if len(x) > 2 * k:
        r = np.linspace(0, 1, k)[:, None]; x[:k] *= r; x[-k:] *= r[::-1]
    return x

jogo = np.zeros((N, 2), np.float32); voz = np.zeros((N, 2), np.float32)
ativo = np.zeros(N, np.float32)
def por(buf, x, t, g=1.0):
    i = int(t * SR); x = x[:max(0, N - i)]; buf[i:i + len(x)] += x * g
    return i, len(x)
def fala(x, t):
    x = bordas(x) / (np.abs(x).max() + 1e-6) * 0.9
    i, n = por(voz, x, t); ativo[i:i + n] = 1

# --- sons das cutscenes e do jogo ---
por(jogo, bordas(ler(f"{CS}/c1_abertura_viral/video.mp4", 0, 7.0), 200), 0.0, 0.55)
por(jogo, bordas(ler(f"{CS}/c2_lua_vermelha/video.mp4", 3.4, 4.4), 150), s("s2_lua"), 0.55)
def gp(nome, a, b, t, g=0.75):
    por(jogo, bordas(ler(f"{AD}/{nome}.avi", a / 30, (b - a) / 30), 15), t, g)
PEC = [('baku', 100, 32), ('xui', 140, 32), ('wu', 145, 32), ('kairen', 178, 32), ('mei', 98, 32), ('shuyin', 183, 32), ('seiran', 105, 44)]
t = s("s3_pecados")
for nome, a, n in PEC:
    gp(nome, a, a + n, t); t += n / 30
t = s("s4_cacada")
for nome, a, b in [('corrida', 45, 150), ('baku', 160, 215), ('wu', 225, 290), ('kairen', 180, 219)]:
    gp(nome, a, b, t, 0.6); t += (b - a) / 30
gp('shin', 195, 300, s("s5_shin"), 0.7)
# impactos nos cortes dos pecados e no cartão final
for k in range(7):
    por(jogo, ler(f"{SFX}/hit_big.ogg"), s("s3_pecados") + k * 32 / 30, 0.35)
por(jogo, ler(f"{SFX}/impact.ogg"), s("s6_fim"), 0.8)
por(jogo, ler(f"{SFX}/sino.ogg"), s("s6_fim") + 26 / 30, 0.5)

# --- narração (MiniMax, do próprio jogo) ---
fala(ler(f"{V}/abertura_0.ogg"), 0.4)
fala(ler(f"{V}/abertura_2.ogg", 0, 4.30), s("s2_lua") + 0.1)
PAL = [(4.40, 4.77), (4.77, 5.21), (5.21, 5.88), (5.88, 6.59), (6.59, 7.21), (7.21, 7.81), (7.81, 8.65)]
for k, (a, b) in enumerate(PAL):
    fala(ler(f"{V}/abertura_2.ogg", a, b - a), s("s3_pecados") + k * 32 / 30 + 0.12)
fala(ler(f"{V}/cicatriz_5.ogg"), s("s4_cacada") + 0.15)
fala(ler(f"{V}/sete_chefes_2.ogg", 3.72, 3.4), s("s5_shin") + 0.1)

# --- música (tema do título, trecho que cresce até o fim) ---
mus = ler(f"{AD}/mus/titulo.mp3", 36.0, N / SR + 0.1)[:N]
if len(mus) < N: mus = np.pad(mus, ((0, N - len(mus)), (0, 0)))
k = int(0.2 * SR); env = np.convolve(ativo, np.ones(k) / k, "same")
g = 0.50 - 0.28 * env
fade = np.ones(N); fl = int(1.5 * SR); fade[-fl:] = np.linspace(1, 0, fl)
fi = int(0.4 * SR); fade[:fi] = np.linspace(0, 1, fi)
mix = mus * (g * fade)[:, None] + jogo * (1 - 0.5 * env)[:, None] * fade[:, None] + voz * 1.0
mix = mix / max(1.0, np.abs(mix).max() / 0.97)
mix.astype(np.float32).tofile("/tmp/ad/mix.f32")
print("ok", N / SR)
