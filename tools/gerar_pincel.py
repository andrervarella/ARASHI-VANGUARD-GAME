# gera godot/assets/fx/pincel.png (pincelada do golpe forte); rodar na raiz do repositorio
import numpy as np
from PIL import Image,ImageFilter
rng=np.random.default_rng(7); W,H=640,160
x=np.linspace(0,1,W)[None,:]; y=np.linspace(-1,1,H)[:,None]
# corpo: entra grosso, afina no fim, leve curva
meio=0.16*np.sin(x*np.pi)-0.05
esp=0.72*np.clip(x/0.38,0,1)**.8*np.clip((1-x)/0.62,0,1)**.8
d=(y-meio)/np.maximum(esp,1e-3)
# cerdas: faixas ao longo do traço que falham cada vez mais no fim
n=np.array(Image.fromarray((rng.random((90,W//40))*255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(float)/255
fino=np.array(Image.fromarray((rng.random((H,W//10))*255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(float)/255
seco=np.clip((x-0.05)*1.0,0,1)
a=np.clip((1-np.abs(d))*5,0,1)
falha=np.clip((n*0.75+fino*0.35-(0.15+0.62*seco*(0.45+0.55*np.abs(d))))*7,0,1)
a=a*np.where(x<0.1,1,falha)
im=Image.fromarray((a*255).astype('uint8'))
# respingos
from PIL import ImageDraw
dr=ImageDraw.Draw(im)
for _ in range(46):
    px=rng.uniform(.15,1)*W; py=H/2+rng.normal(0,.36)*H; r=rng.uniform(.8,4.2)*(1.2-px/W); dr.ellipse([px-r*1.8,py-r,px+r*1.8,py+r],fill=int(rng.uniform(150,255)))
im=im.filter(ImageFilter.GaussianBlur(.6))
out=Image.new('RGBA',(W,H),(255,255,255,0)); out.putalpha(im); out.save('godot/assets/fx/pincel.png')
