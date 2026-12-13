"""Escolhe trechos das gravações: chefe atacando (pecados) e Ren usando poder de outro chefe."""
import json, sys
ATAQUE = {
    'baku': {'slash', 'leap_wind', 'leap', 'landed'},
    'xui': {'breath', 'slam_air', 'slam_wind'},
    'wu': {'golpe', 'golpe_wind', 'sino_wind'},
    'kairen': {'arremesso', 'arremesso_wind', 'garra', 'garra_wind', 'maos_wind', 'recolhe'},
    'mei': {'clones', 'espelho_wind', 'lamina', 'lamina_wind'},
    'shuyin': {'avanco', 'avanco_wind', 'danca', 'encanto_wind', 'leque_wind'},
    'seiran': {'mergulho', 'mira', 'tiro_wind', 'sobe'},
    'shin': {'corte', 'corte_wind', 'pecado', 'rugido_wind', 'salto'},
}
R = "/tmp/ad/rec"
def carregar(n):
    L = [l.split() for l in open(f"{R}/{n}.txt")]
    off = 750 - len(L)   # quadros do vídeo antes da fase carregar
    return L, off

def centro(L, a, b):
    xs = []
    for l in L[a:b]:
        bx, px = float(l[2]), float(l[3])
        if 0 <= bx <= 1 and 0 <= px <= 1:
            xs.append((bx + px) / 2 * 1920)
    xs.sort()
    return int(xs[len(xs) // 2]) if xs else 960

def melhor(n, dur, evitar=(), poder=False):
    L, off = carregar(n)
    atq = ATAQUE[n]
    usos = {i for i in range(1, len(L)) if float(L[i][4]) < float(L[i - 1][4]) - 20}
    best = None
    for a in range(60, len(L) - dur):
        if any(abs(a - e) < dur for e in evitar):
            continue
        sts = [l[1] for l in L[a:a + dur]]
        nat = sum(s in atq for s in sts)
        trans = sum(1 for i in range(1, dur) if sts[i] != sts[i - 1] and sts[i] in atq)
        dist = sum(abs(float(l[2]) - float(l[3])) for l in L[a:a + dur]) / dur
        pw = any(a + 4 <= u <= a + dur // 2 for u in usos)
        sc = nat + 25 * trans - 120 * max(0, dist - 0.33) + (200 if (poder and pw) else 0)
        if poder and not pw:
            continue
        if best is None or sc > best[0]:
            best = (sc, a)
    sc, a = best
    return {"src": n, "a": a + off, "b": a + off + dur, "cx": centro(L, a, a + dur), "score": round(sc, 1)}

if __name__ == "__main__":
    out = {}
    for n in ['baku', 'xui', 'wu', 'kairen', 'mei', 'shuyin', 'seiran']:
        out[n] = melhor(n, 36)
    for n in ['seiran', 'mei', 'wu', 'baku', 'shuyin', 'kairen', 'xui']:
        p = melhor(n, 40, evitar=[out[n]["a"] - (750 - len(carregar(n)[0]))], poder=True)
        out["poder_" + n] = p
    out["shin"] = melhor("shin", 75)
    json.dump(out, open("/tmp/ad/trechos.json", "w"), indent=1)
    for k, v in out.items():
        print(k, v)
