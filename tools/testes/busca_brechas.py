#!/usr/bin/env python3
"""Prova por busca: todo golpe de chefe pode ser evitado só com a esquiva de tempo fixo?
Roda a luta sem imagem; a cada golpe que entra, tenta rolar um pouco antes (vários instantes, dois lados)
e fica com a melhor. O que sobrar é golpe que a esquiva sozinha não resolve (pulo/defesa/andar podem resolver)."""
import subprocess,re,sys
from collections import Counter
import os
A=os.path.dirname(os.path.abspath(__file__))
FASE={"baku":("torii",7150,[1,2]),"xui":("palacio",7200,[1,2]),"wu":("mosteiro",7200,[1,2]),"kairen":("porto",7200,[1,2]),"executor":("cerco",6650,[1,2]),
"mei":("laminas",7200,[1,2]),"shuyin":("zafir",7200,[1,2]),"seiran":("luaroxa",7600,[1,2]),"shin":("fortaleza",8950,[1,2,3])}
def roda(ch,fz,rolas,ate,piso=None):
    f,x,_=FASE[ch]
    r=subprocess.run([A+"/rodar.sh",f,str(x),str(int(ate*60)+900),"--teste","chefe","--fase_chefe",str(fz),"--ate",str(ate),"--rolas",",".join("%.3f:%d"%q for q in rolas)]+(['--piso',str(piso)] if piso is not None else [])+EXTRA,capture_output=True,text=True).stdout
    if "FIM" not in r: print("NAO TERMINOU",ch,fz,r[-300:]); 
    return [(float(a),b) for a,b in re.findall(r"GOLPE ([\d.]+) (\w+)",r)], r
EXTRA=[]
def busca(ch,fz,dur=20.0):
    rolas=[];ruim=[];piso=0.0
    base,r=roda(ch,fz,[],dur)
    ex=[(float(a),b) for a,b in re.findall(r"ESTADO ([\d.]+) (\w+)",r)]
    while True:
        g,_=roda(ch,fz,rolas,dur,piso)
        g=[q for q in g if q[0]>piso+1e-6]
        if not g: break
        T,st=g[0]; best=None
        for d in (0.05,0.12,0.2,0.3,0.37):
            for lado in (1,-1):
                q=T-d
                if rolas and q<rolas[-1][0]+0.5: continue
                h,_=roda(ch,fz,rolas+[(q,lado)],min(dur,T+4),piso)
                h=[k for k in h if k[0]>piso+1e-6]
                prox=h[0][0] if h else 1e9
                if best is None or prox>best[0]: best=(prox,q,lado)
                if prox>=T+3.9: break
            if best and best[0]>=T+3.9: break
        if best and best[0]>T+0.05: rolas.append((best[1],best[2]))
        else: ruim.append((T,st)); piso=T+0.02
    print("%s fase %d | parado: %d golpes | rolando: %d evitados com %d rolamentos, %d nao evitados %s"%(ch,fz,len(base),len(rolas),len(rolas),len(ruim),ruim),flush=True)
if __name__=="__main__":
    # uso: busca_brechas.py baku xui:2 ...   (chefe, ou chefe:fase)
    for c in sys.argv[1:]:
        c,_,z=c.partition(":")
        for fz in ([int(z)] if z else FASE[c][2]): busca(c,fz)
