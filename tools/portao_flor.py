# 27/12/2026: aproxima o portão da fase das pinturas P29–P32 (folhas avermelhadas e flor dourada de 12 pétalas).
# Rodar uma vez sobre o portao.png original (histórico do Git); não é repetível.
from PIL import Image
import math, colorsys
P='assets/props/'
def flor(px,cx,cy,W,H):
    esc,med,cla=(120,72,20),(196,134,38),(238,184,78)
    for y in range(int(cy)-15,int(cy)+16):
        for x in range(int(cx)-15,int(cx)+16):
            d=math.hypot(x-cx,y-cy); r,g,b,a=px[x,y]
            verm = a>0 and r>70 and r>g*1.7 and r>b*1.7
            if d>13.6 or (d>12.4 and not verm): continue
            t=((math.atan2(y-cy,x-cx)/math.tau*12)+.5)%1     # 0..1 dentro da pétala
            q=abs(t-.5)*2
            if d<2.2: c=cla
            elif d<3.3: c=esc
            elif d>12.2: c=(38,24,16)
            elif d>10.8 and q>.45: c=(38,24,16)
            elif q>.80 - (0 if d>7 else .12): c=esc
            else: c=cla if (y-cy)<-2 and q<.5 else med
            px[x,y]=c+(255,)
for n in ('portao','portao_aberto'):
    im=Image.open(P+n+'.png').convert('RGBA'); px=im.load()
    if n=='portao':
        for y in range(105,226):
            for x in range(68,188):
                r,g,b,a=px[x,y]
                h,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
                # só a madeira: ferragens são azuladas (b>=r), engrenagem e cantos são laranja vivo
                if a==0 or b>=r or v<.10: continue
                canto=(x<81 or x>174 or 113<x<142) and (y<117 or y>214)
                engr=(100<x<156 and 149<y<204) or ((91<x<99 or 156<x<164) and 155<y<188)
                if (canto or engr) and r>b*1.45: continue
                px[x,y]=(min(255,int(r*1.55+10)),int(min(g,r*.72)*.62),int(b*.62),a)
    flor(px,126.5,82.5,*im.size); im.save(P+n+'.png')
