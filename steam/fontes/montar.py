#!/usr/bin/env python3
"""Monta as 10 imagens da Steam a partir das 5 camadas. Uso: montar.py PASTA_CAMADAS PASTA_SAIDA [numeros]
Camadas: A.png B.png C1.png C2.png D.png e A4.png (A ampliada 4x). Cada peça tem composição própria."""
import sys,os
import numpy as np, cv2
from PIL import Image
ENT,SAI=sys.argv[1],sys.argv[2]; QUAIS=[int(x) for x in sys.argv[3:]] or list(range(1,13))
AQUI=os.path.dirname(os.path.abspath(__file__)); os.makedirs(SAI,exist_ok=True)
S=2  # tudo é desenhado em dobro e reduzido no fim

def le(n): return np.array(Image.open(f"{ENT}/{n}.png"))
def limpa(im):
    """tira a sujeira quase invisível em volta do recorte e deixa o corpo 100% opaco"""
    a=im[...,3].astype(np.float32); a=np.clip((a-26)/(238-26),0,1)
    n,l,st,_=cv2.connectedComponentsWithStats((a>0).astype(np.uint8),connectivity=8)
    ok=np.zeros(n,bool); ok[1:]=st[1:,4]>=120; a*=ok[l]
    o=im.copy(); o[...,3]=(a*255+.5).astype(np.uint8)
    ys,xs=np.where(o[...,3]>8); return o[ys.min():ys.max()+1,xs.min():xs.max()+1]
A=le("A")[...,:3]; A4=le("A4")[...,:3] if os.path.exists(f"{ENT}/A4.png") else None
B=le("B")[...,:3]; REN=limpa(le("C1")); LUKE=limpa(le("C2")); LOGO=limpa(le("D"))

def f(x): return x.astype(np.float32)/255
def fundo(src,x,y,w,W,H):
    """recorte de src começando em (x,y) com largura w, na proporção da peça"""
    h=w*H/W; M=np.float32([[W/w,0,-x*W/w],[0,W/w,-y*W/w]])
    if w>W: # reduzindo: média por área
        c=src[int(round(y)):int(round(y+h)),int(round(x)):int(round(x+w))]; return f(cv2.resize(c,(W,H),interpolation=cv2.INTER_AREA))
    return f(cv2.warpAffine(src,M,(W,H),flags=cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_REPLICATE))
def borra(m,s): return cv2.GaussianBlur(m,(0,0),s)
def tela(a,b): return 1-(1-a)*(1-b)
def radial(W,H,cx,cy,rx,ry):
    y,x=np.mgrid[0:H,0:W].astype(np.float32); d=np.sqrt(((x-cx)/rx)**2+((y-cy)/ry)**2); return np.clip(1-d,0,1)**1.4
def rampa(n,a,b): return np.clip((np.arange(n,dtype=np.float32)-a)/(b-a),0,1)
def por(can,spr,x,y,h,luz=1.0,cor=(1,1,1),borda=None,lado=-1,contato=0.0,espelha=False,sombra_y=None,esc_baixo=0.0,contra=1.0):
    """põe um recorte com altura h, topo em (x,y). borda=(cor,força): luz de recorte vinda do lado da lua"""
    H,W=can.shape[:2]; s=h/spr.shape[0]; w=int(round(spr.shape[1]*s)); h=int(round(h))
    p=spr[:,::-1] if espelha else spr; q=f(p); q[...,:3]*=q[...,3:]
    q=cv2.resize(q,(w,h),interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_LANCZOS4).clip(0,1)
    if s<1: q=np.clip(q+0.35*(q-borra(q,1.0)),0,1)
    al=q[...,3]; q=q[...,:3]/np.maximum(al,1e-3)[...,None]
    q=np.clip((q-.35)*contra+.35,0,1)*luz*np.float32(cor)
    if esc_baixo: q*=(1-esc_baixo*np.linspace(0,1,h,dtype=np.float32)**1.6)[:,None,None]
    if borda:
        d=max(2,int(h*0.006)); M=np.float32([[1,0,lado*-d],[0,1,d*.7]]); dentro=cv2.warpAffine(al,M,(w,h))
        r=borra(np.clip(al-dentro,0,1),d*.5)*al; q=tela(np.clip(q,0,1),np.clip(r[...,None]*np.float32(borda[0])*borda[1],0,1))
    x,y=int(round(x)),int(round(y))
    if contato:
        # sombra de contato no chão, só embaixo dos pés
        base=np.zeros((H,W),np.float32); fy=y+h; cv2.ellipse(base,(x+int(w*(.5 if not espelha else .5)),fy-int(h*.012)),(int(w*.42),max(2,int(h*.022))),0,0,360,1,-1)
        can*= (1-contato*borra(base,h*.016))[...,None]
    x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,W),min(y+h,H)
    a=al[y0-y:y1-y,x0-x:x1-x,None]; can[y0:y1,x0:x1]=can[y0:y1,x0:x1]*(1-a)+q[y0-y:y1-y,x0-x:x1-x].clip(0,1)*a
    return (x,y,w,h)
def logo(can,cx,cy,w,halo=.75,luz=1.12):
    """logo oficial sem redesenho: só escala, com sombra escura atrás para ler em qualquer fundo"""
    H,W=can.shape[:2]; s=w/LOGO.shape[1]; h=int(round(LOGO.shape[0]*s)); w=int(round(w)); q=f(LOGO); q[...,:3]*=q[...,3:]
    q=cv2.resize(q,(w,h),interpolation=cv2.INTER_AREA if s<1 else cv2.INTER_LANCZOS4).clip(0,1); q=np.clip(q+.5*(q-borra(q,1.1)),0,1)
    x,y=int(cx-w/2),int(cy-h/2); g=np.zeros((H,W),np.float32); x0,y0,x1,y1=max(x,0),max(y,0),min(x+w,W),min(y+h,H)
    g[y0:y1,x0:x1]=q[y0-y:y1-y,x0-x:x1-x,3]
    m=np.clip(borra(g,w*.006)*1.5,0,1)*.85; m2=np.clip(borra(g,w*.035)*1.5,0,1)*halo
    can*=(1-np.maximum(m,m2))[...,None]
    a=g[y0:y1,x0:x1,None]; cor=np.clip(q[y0-y:y1-y,x0-x:x1-x,:3]*luz,0,1); can[y0:y1,x0:x1]=np.clip(can[y0:y1,x0:x1]*(1-a)+np.minimum(cor,a),0,1)
def nevoa(can,y0,y1,cor,forca,sem=3):
    """faixa de névoa na frente (prende os pés ao chão e esconde cortes)"""
    H,W=can.shape[:2]; r=np.random.default_rng(sem); n=np.zeros((H,W),np.float32)
    for k,p in ((5,.5),(11,.3),(23,.2)): n+=p*cv2.resize(r.random((max(2,k*H//W+2),k)).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)
    m=rampa(H,y0,y1)[:,None]*np.clip(n*1.5-.25,0,1)*forca; can[:]=can*(1-m[...,None])+np.float32(cor)*m[...,None]
def brasas(can,n,sem,zona=(0,0,1,1),tam=1.0):
    H,W=can.shape[:2]; r=np.random.default_rng(sem); g=np.zeros((H,W),np.float32)
    for _ in range(n):
        x=int((zona[0]+r.random()*(zona[2]-zona[0]))*W); y=int((zona[1]+r.random()*(zona[3]-zona[1]))*H); t=max(1,int(r.choice([1,1,1,2,3])*W/1100*tam)); cv2.ellipse(g,(x,y),(t,max(1,int(t*.6))),r.random()*180,0,360,float(.5+.5*r.random()),-1)
    b=np.clip(borra(g,W/900)*1.0+borra(g,W/220)*1.4,0,1); can[:]=tela(can.clip(0,1),b[...,None]*np.float32((1,.38,.16)))
def vinheta(can,f_=.45):
    H,W=can.shape[:2]; y,x=np.mgrid[-1:1:H*1j,-1:1:W*1j].astype(np.float32); can*=(1-f_*np.clip((x*x*.8+y*y*.8)-.35,0,1))[...,None]
def fim(can,W,H,nome,alfa=False):
    o=(cv2.resize(can.clip(0,1),(W,H),interpolation=cv2.INTER_AREA)*255+.5).astype(np.uint8); Image.fromarray(o).save(f"{SAI}/{nome}.png"); print(nome,o.shape[1],o.shape[0])
LUA=(1,.22,.16)
def lin(H,W,cx,cy,rx,ry,k): return (1-k*radial(W,H,cx,cy,rx,ry))[...,None]

def p1():
    # Header: lua e fortaleza atrás do Ren (fundo espelhado), logo no lado calmo
    W,H=920*S,430*S; c=fundo(A[:,::-1],0,18,1290,W,H); c*=.92
    c*=lin(H,W,W*.69,H*.55,W*.5,H*.95,.5)
    c=tela(c,radial(W,H,W*.22,H*.3,W*.3,H*.7)[...,None]*np.float32((.32,.04,.03)))
    por(c,REN,W*.055,H*.045,H*1.72,luz=1.12,borda=(LUA,1.0),lado=1,contra=1.08)
    por(c,LUKE,W*.283,H*.53,H*.60,luz=.92,cor=(1,.92,.9),borda=(LUA,.8),lado=1)
    c*=(1-.55*rampa(H,H*.8,H*1.08))[:,None,None]
    logo(c,W*.735,H*.47,W*.49); brasas(c,45,1); vinheta(c,.35); fim(c,920,430,"01_header_capsule_920x430")
def p2():
    # Small: só o logo quase enchendo; lua cortada atrás do A
    W,H=462*S,174*S; c=fundo(A,1010,0,640,W,H)*.55
    c=fundo(A[:,::-1],120,20,900,W,H)*.42; c*=np.float32((1.1,.8,.85)); c=borra(c,1.5)
    c=tela(c,radial(W,H,W*.2,H*.35,W*.35,H*.9)[...,None]*np.float32((.25,.02,.02)))
    logo(c,W*.5,H*.5,W*.88,halo=.8,luz=1.25); vinheta(c,.3); fim(c,462,174,"02_small_capsule_462x174")
def p3():
    # Main: Ren grande em primeiro plano, fortaleza e lua à direita no alto, logo grande embaixo à direita
    W,H=1232*S,706*S; c=fundo(A,980,14,1192,W,H); c=np.clip(c*1.04,0,1)
    m=rampa(H,H*.42,H*.78)[:,None]*rampa(W,W*.25,W*.5)[None]; c*=(1-.72*m)[...,None]
    c*=(1-.35*(1-rampa(W,0,W*.35)))[None,:,None]
    por(c,REN,W*.03,H*.05,H*1.42,luz=1.12,borda=(LUA,1.1),lado=-1,contra=1.08)
    por(c,LUKE,W*.285,H*.60,H*.44,luz=.9,cor=(1,.92,.9),borda=(LUA,.8),lado=-1)
    c*=(1-.6*rampa(H,H*.86,H*1.05))[:,None,None]
    logo(c,W*.742,H*.735,W*.475,luz=1.18); brasas(c,70,3); vinheta(c,.35); fim(c,1232,706,"03_main_capsule_1232x706")
def p4():
    # Vertical: corpo inteiro na pedra, Luke aos pés, logo no terço de baixo
    W,H=748*S,896*S; b=B.astype(np.float32); sobe=190; m=rampa(1536-sobe,960-sobe,1050-sobe)[:,None,None]
    b2=b[:1536-sobe]*(1-m)+b[sobe:]*m   # puxa a laje de pedra para cima (a emenda some na névoa) para os dois pisarem no chão
    c=fundo(b2.astype(np.uint8),30,95,964,W,H)
    pe=H*.752
    c*=(1-.5*rampa(H,H*.76,H*.95))[:,None,None]
    h=H*.665; por(c,REN,W*.19,pe-h,h,luz=1.14,borda=(LUA,1.1),lado=-1,contato=.75,contra=1.08)
    l=H*.235; por(c,LUKE,W*.655,pe-l*.975,l,luz=.92,cor=(1,.92,.9),borda=(LUA,.8),lado=-1,contato=.7,espelha=True)
    logo(c,W*.5,H*.862,W*.70,halo=.7); brasas(c,50,4,(0,0,1,.8)); vinheta(c,.3); fim(c,748,896,"04_vertical_capsule_748x896")
def p5():
    # Fundo da página: ambiente, escuro e apagado para não brigar com o texto da loja
    W,H=1438*S,810*S; c=fundo(A4 if A4 is not None else A,887*(4 if A4 is not None else 1),0,1285*(4 if A4 is not None else 1),W,H)
    g=(c@np.float32((.3,.59,.11)))[...,None]; c=(c*.72+g*.28)*.46; c*=(1-.5*rampa(H,H*.55,H))[:,None,None]; vinheta(c,.4); fim(c,1438,810,"05_page_background_1438x810")
def p6():
    # Capa de caixa: Ren encarando, de perto, lua atrás da cabeça, Luke na frente, logo bem legível
    W,H=600*S,900*S; c=fundo(B,250,20,760,W,H); c=np.clip(c*1.02,0,1)
    por(c,REN,-W*.17,H*.085,H*1.16,luz=1.16,borda=(LUA,1.15),lado=-1,contra=1.1)
    c*=(1-.35*rampa(H,H*.5,H*.7))[:,None,None]
    por(c,LUKE,W*.53,H*.475,H*.325,luz=1.0,cor=(1,.93,.9),borda=(LUA,.8),lado=-1,espelha=True)
    c*=(1-.94*rampa(H,H*.62,H*.79))[:,None,None]
    logo(c,W*.5,H*.845,W*.93,halo=.6,luz=1.18); brasas(c,55,6,(0,0,1,.85)); vinheta(c,.3); fim(c,600,900,"06_library_capsule_600x900")
def p7():
    # Cabeçalho da biblioteca: mais perto do rosto do Ren (aqui a Steam não põe faixa de desconto)
    W,H=920*S,430*S; c=fundo(A,1130,8,1042,W,H); c*=.9
    c*=lin(H,W,W*.3,H*.5,W*.5,H*1.0,.62)
    por(c,REN,W*.505,H*.015,H*2.3,luz=1.14,borda=(LUA,1.1),lado=-1,contra=1.08)
    c*=(1-.5*rampa(H,H*.75,H*1.05))[:,None,None]
    logo(c,W*.295,H*.52,W*.53); brasas(c,45,7); vinheta(c,.3); fim(c,920,430,"07_library_header_920x430")
def p8():
    # Hero: 3840x1240, sem texto; rosto e ação no miolo 860x380 (x 1490-2350, y 430-810)
    global S
    W,H=3840,1240; e=3840/2172; src=A4 if A4 is not None else A; q=4 if A4 is not None else 1
    c=fundo(src,0,8*q,2172*q,W,H)
    pe=1052; h=600
    por(c,REN,1660,pe-h,h,luz=1.1,cor=(1,.95,.95),borda=(LUA,1.1),lado=-1,contato=.8,contra=1.05)
    l=205; por(c,LUKE,2050,pe-l+4,l,luz=.86,cor=(1,.92,.9),borda=(LUA,.8),lado=-1,contato=.7)
    brasas(c,70,8,(.3,.1,1,1),.6)
    o=(c.clip(0,1)*255+.5).astype(np.uint8); Image.fromarray(o).save(f"{SAI}/08_library_hero_3840x1240.png"); print("08 ok",o.shape)
def p9():
    w=1280; h=round(LOGO.shape[0]*w/LOGO.shape[1]); q=f(LOGO); q[...,:3]*=q[...,3:]; q=cv2.resize(q,(w,h),interpolation=cv2.INTER_AREA).clip(0,1); a=q[...,3:]
    q[...,:3]=np.where(a>1e-3,q[...,:3]/np.maximum(a,1e-3),0).clip(0,1); Image.fromarray((q*255+.5).astype(np.uint8)).save(f"{SAI}/09_library_logo_1280x{h}.png"); print("09",w,h)
def p10():
    # Evento: arte oficial de combate do jogo (Ren em guarda de ataque contra Shin-Oni) + logo
    W,H=800*S,450*S; src=np.array(Image.open(AQUI+"/../../godot/assets/story/ren_vs_shin.jpg").convert("RGB")); c=fundo(src,0,0,1280,W,H)
    m=radial(W,H,W*.76,H*.8,W*.42,H*.6)[...,None]; c*=(1-.75*np.clip(m*1.3,0,1)); 
    logo(c,W*.745,H*.77,W*.475,halo=.7,luz=1.2); vinheta(c,.3); fim(c,800,450,"10_event_cover_800x450")
def p11():
    # Extra: cabeçalho de evento (opcional), sem texto: Ren e Luke no centro, longe das bordas que a Steam corta
    W,H=1920*S,622*S; q=4 if A4 is not None else 1; src=A4 if A4 is not None else A; c=fundo(src,330*q,118*q,1842*q,W,H)
    pe=H*.90; h=H*.80; por(c,REN,W*.295,pe-h,h,luz=1.12,borda=(LUA,1.1),lado=-1,contato=.8,contra=1.06)
    l=H*.28; por(c,LUKE,W*.462,pe-l,l,luz=.9,cor=(1,.92,.9),borda=(LUA,.8),lado=-1,contato=.7); brasas(c,60,11,(.2,0,1,1),.7); vinheta(c,.3); fim(c,1920,622,"extra_event_header_1920x622")
def p12():
    # Extras: ícones. Rosto do Ren com a lua atrás, que se lê até em 32 px
    W=H=512; c=np.zeros((H,W,3),np.float32)+np.float32((.07,.012,.02)); m=fundo(B,440,10,500,W,H); c=m*np.float32((1.0,.8,.8))
    por(c,REN,-600,46,2400,luz=1.28,borda=(LUA,1.3),lado=-1,contra=1.12); vinheta(c,.4)
    o=Image.fromarray((c.clip(0,1)*255+.5).astype(np.uint8)); i=o.resize((256,256),Image.LANCZOS); i.save(f"{SAI}/extra_shortcut_icon_256x256.png"); i.save(f"{SAI}/extra_shortcut_icon_256x256.ico",sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
    o.resize((184,184),Image.LANCZOS).save(f"{SAI}/extra_app_icon_184x184.jpg",quality=95,subsampling=0); print("icones")
for i in QUAIS: globals()[f"p{i}"]()
