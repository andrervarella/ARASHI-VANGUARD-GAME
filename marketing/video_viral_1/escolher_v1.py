"""Escolhe os trechos do short 1 nas gravações (/tmp/ad/rec): chefe atacando e Ren usando poder."""
import json, sys
import os
sys.path.insert(0, os.path.dirname(__file__))
import escolher_base as E

def comum(n, dur, poder=False, evitar=()):
    L, off = E.carregar(n)
    usos = [i for i in range(1, len(L)) if float(L[i][4]) < float(L[i - 1][4]) - 20]
    if poder and usos:
        cand = [u for u in usos if 60 < u < len(L) - dur and all(abs(u - 6 - e) > dur for e in evitar)]
        if cand:
            a = cand[len(cand) // 2] - 6
            return {"src": n, "a": a + off, "cx": E.centro(L, a, a + dur)}
    a = max(60, (len(L) - dur) // 2)
    return {"src": n, "a": a + off, "cx": E.centro(L, a, a + dur)}

def chefe(n, dur, poder=False, evitar=()):
    r = E.melhor(n, dur, evitar=evitar, poder=poder)
    return {"src": n, "a": r["a"], "cx": r["cx"]}

T = {}
T["corrida"] = comum("corrida", 100)
T["baku"] = chefe("baku", 104)
T["wu_pw"] = chefe("wu", 64, poder=True)
T["seiran"] = chefe("seiran", 66)
off_s = 750 - len(E.carregar("seiran")[0])
T["seiran2"] = chefe("seiran", 35, evitar=[T["seiran"]["a"] - off_s])
T["shin"] = chefe("shin", 40, poder=True)
off_sh = 750 - len(E.carregar("shin")[0])
T["shin2"] = chefe("shin", 35, evitar=[T["shin"]["a"] - off_sh])
T["rua_pw"] = comum("rua", 23, poder=True)
off_b = 750 - len(E.carregar("baku")[0])
b0 = T["baku"]["a"] - off_b
T["baku_pw"] = chefe("baku", 26, poder=True, evitar=[b0 + k * 20 for k in range(-1, 7)])
json.dump(T, open("/tmp/v1/trechos.json", "w"), indent=1)
for k, v in T.items():
    print(k, v)
