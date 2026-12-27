# ampliação 4x (Real-ESRGAN x4plus) em CPU, por ladrilhos
# precisa de: pip install ncnn e os arquivos realesrgan-x4plus.param/.bin (release do Real-ESRGAN) na pasta ESRGAN_DIR; uso: ampliar.py ENTRADA SAIDA
import ncnn,numpy as np,os,sys,time
from PIL import Image
def net():
    n=ncnn.Net(); n.opt.num_threads=2; n.opt.use_fp16_packed=n.opt.use_fp16_storage=n.opt.use_fp16_arithmetic=n.opt.use_bf16_storage=False; m=os.path.join(os.environ.get('ESRGAN_DIR','.'),'realesrgan-x4plus'); n.load_param(m+'.param'); n.load_model(m+'.bin'); return n
def up(rgb,T=192,P=12):
    N=net(); h,w,_=rgb.shape; out=np.zeros((h*4,w*4,3),np.uint8); src=np.pad(rgb,((P,P),(P,P),(0,0)),'reflect').astype(np.float32)/255
    for y in range(0,h,T):
        for x in range(0,w,T):
            t=src[y:min(y+T,h)+2*P,x:min(x+T,w)+2*P]
            arr=np.ascontiguousarray(t.transpose(2,0,1)).astype(np.float32); m=ncnn.Mat(arr).clone(); ex=N.create_extractor(); ex.input('data',m)
            _,o=ex.extract('output'); o=np.array(o).transpose(1,2,0)[P*4:-P*4,P*4:-P*4]
            out[y*4:y*4+o.shape[0],x*4:x*4+o.shape[1]]=(o.clip(0,1)*255+.5).astype(np.uint8)
    return out
if __name__=='__main__':
    t=time.time(); i=np.array(Image.open(sys.argv[1]).convert('RGB'))
    if len(sys.argv)>3: a,b,c,d=map(int,sys.argv[3].split(',')); i=i[b:d,a:c]
    Image.fromarray(up(i)).save(sys.argv[2]); print(sys.argv[2],time.time()-t)
