"""Áudio do comercial v3: música + sons das lutas gravadas; com --narracao põe as falas do jogo."""
import subprocess, numpy as np, json, sys
SR = 48000; AD = "/tmp/ad"
SFX = "/home/claude/arashi-vanguard-game/godot/assets/sfx"
V = "/home/claude/arashi-vanguard-game/godot/assets/voz"
CS = "/home/claude/arashi-vanguard-game/assets/cutscenes"
T = json.load(open(f"{AD}/tempos.json")); TR = json.load(open(f"{AD}/trechos.json"))
I = T["inicio"]; s = lambda k: I[k] / 30
N = int(T["total"] / 30 * SR)
NARR = "--narracao" in sys.argv
def ler(p, ss=None, dur=None):
    cmd = ["ffmpeg", "-loglevel", "error"] + (["-ss", str(ss)] if ss is not None else []) + (["-t", str(dur)] if dur else []) + ["-i", p, "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"]
    return np.frombuffer(subprocess.run(cmd, capture_output=True).stdout, dtype=np.float32).reshape(-1, 2).copy()
def bordas(x, ms=12):
    k = int(ms / 1000 * SR)
    if len(x) > 2 * k:
        r = np.linspace(0, 1, k)[:, None]; x[:k] *= r; x[-k:] *= r[::-1]
    return x
jogo = np.zeros((N, 2), np.float32); voz = np.zeros((N, 2), np.float32); ativo = np.zeros(N, np.float32)
def por(buf, x, t, g=1.0):
    i = int(t * SR); x = x[:max(0, N - i)]; buf[i:i + len(x)] += x * g; return i, len(x)
def rec(k, t, g=0.75):
    v = TR[k]; por(jogo, bordas(ler(f"{AD}/rec/{v['src']}.avi", v['a'] / 30, (v['b'] - v['a']) / 30), 15), t, g)
    return t + (v['b'] - v['a']) / 30
def fala(x, t):
    x = bordas(x) / (np.abs(x).max() + 1e-6) * 0.9
    i, n = por(voz, x, t); ativo[i:i + n] = 1

por(jogo, bordas(ler(f"{CS}/c1_abertura_viral/video.mp4", 0, 198 / 30), 200), 0.0, 0.7)
t = s("s3_pecados")
for k in ['baku', 'xui', 'wu', 'kairen', 'mei', 'shuyin', 'seiran']:
    por(jogo, ler(f"{SFX}/hit_big.ogg"), t, 0.3); t = rec(k, t)
t = s("s4_poderes")
for k in ['pw1', 'pw2', 'pw3']:
    por(jogo, ler(f"{SFX}/power.ogg"), t + 0.15, 0.5); t = rec(k, t)
rec('shin', s("s5_shin"), 0.8)
por(jogo, ler(f"{SFX}/impact.ogg"), s("s6_fim"), 0.8)
por(jogo, ler(f"{SFX}/sino.ogg"), s("s6_fim") + 26 / 30, 0.5)
if NARR:
    fala(ler(f"{V}/abertura_0.ogg"), 0.4)
    PAL = [(4.40, 4.77), (4.77, 5.21), (5.21, 5.88), (5.88, 6.59), (6.59, 7.21), (7.21, 7.81), (7.81, 8.65)]
    for k, (a, b) in enumerate(PAL):
        fala(ler(f"{V}/abertura_2.ogg", a, b - a), s("s3_pecados") + k * 36 / 30 + 0.1)
    fala(ler(f"{V}/sete_chefes_2.ogg", 3.72, 3.4), s("s5_shin") + 0.05)
mus = ler(f"{AD}/mus/titulo.mp3", 42.0, N / SR + 0.1)[:N]
if len(mus) < N: mus = np.pad(mus, ((0, N - len(mus)), (0, 0)))
k = int(0.2 * SR); env = np.convolve(ativo, np.ones(k) / k, "same")
fade = np.ones(N); fl = int(1.5 * SR); fade[-fl:] = np.linspace(1, 0, fl); fi = int(0.3 * SR); fade[:fi] = np.linspace(0, 1, fi)
mix = mus * ((0.72 - 0.42 * env) * fade)[:, None] + jogo * ((1 - 0.45 * env) * fade)[:, None] + voz
mix = mix / max(1.0, np.abs(mix).max() / 0.97)
mix.astype(np.float32).tofile(f"{AD}/mix3{'_narr' if NARR else ''}.f32"); print("ok", N / SR)
