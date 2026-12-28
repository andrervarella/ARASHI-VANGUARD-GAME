import cv2,numpy as np,subprocess,sys
V='/home/claude/vid/';W,H=1344,768
def ler(f):
    p=subprocess.run(['ffmpeg','-v','error','-i',f,'-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout
    return np.frombuffer(p,np.uint8).reshape(-1,H,W,3)
class Out:
    def __init__(s,n):
        s.p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','24','-i','-','-c:v','libx264','-crf','14','-preset','fast','-pix_fmt','yuv420p',n],stdin=subprocess.PIPE)
    def w(s,f): s.p.stdin.write(np.ascontiguousarray(f).tobytes())
    def fim(s): s.p.stdin.close(); s.p.wait()
def elipse(cx,cy,rx,ry,blur):
    m=np.zeros((H,W),np.uint8); cv2.ellipse(m,(int(cx),int(cy)),(int(rx),int(ry)),0,0,360,255,-1)
    return cv2.GaussianBlur(m,(0,0),blur)
def mix(a,b,m):
    m=m.astype(np.float32)[...,None]/255; return (a*(1-m)+b*m).astype(np.uint8)
def crop(f,x,y,w):
    h=w*H/W; M=np.float32([[W/w,0,-x*W/w],[0,W/w,-y*W/w]])
    g=cv2.warpAffine(f,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
    return cv2.addWeighted(g,1.25,cv2.GaussianBlur(g,(0,0),1.4),-.25,0)
s=lambda a,b,t:(lambda k:k*k*(3-2*k))(min(1,max(0,(t-a)/(b-a))))
def c3():
    o=Out('c3.mp4')
    for i,f in enumerate(ler(V+'c3b.mp4')):
        t=i/24
        if t<2.9:
            f=mix(f,(f*.45).astype(np.uint8),elipse(150,435,55,50,22))
        elif t<5.15:
            f=crop(f,345,25+50*s(3.0,3.7,t),999)
        else:
            k=(t-5.16)/2.84; f=crop(f,0,32+60*k,1040)
        o.w(f)
    o.fim()
def c4():
    o=Out('c4.mp4'); T=[4.6,5.2,5.6,6.4,7.2,8]; X=[255,275,292,336,333,331]; Y=[190,190,186,152,155,143]
    for i,f in enumerate(ler(V+'c4b.mp4')):
        t=i/24
        if t>=4.45:
            x,y=np.interp(t,[4.6,5.2,5.6,6.4,8],[255,280,292,336,333]),np.interp(t,[4.6,5.2,5.6,6.4,8],[260,235,186,152,145])
            f=mix(f,cv2.GaussianBlur(f,(0,0),2.2),elipse(x-20,y+100,140,200,30))
            z=s(5.3,6.7,t); f=crop(f,395*z,220*z,W-395*z) if z>0 else f
        o.w(f)
    o.fim()
def c5():
    o=Out('c5.mp4')
    for i,f in enumerate(ler(V+'c5b.mp4')):
        t=i/24
        if t>6.05:
            r=f[60:250,450:590].astype(np.int16)
            m=((r[...,0]>95)&(r[...,0]-r[...,1]>62)&(r[...,0]-r[...,2]>40)&(r[...,1]<90)).astype(np.uint8)*255
            lim=int(np.interp(t,[6.05,6.3,8],[100,100,102])); m[:,lim:]=0
            k=cv2.dilate(m,np.ones((11,11),np.uint8)); k[:,lim+4:]=0; f=f.copy()
            f[60:250,450:590]=cv2.inpaint(f[60:250,450:590].copy(),k,7,cv2.INPAINT_TELEA)
        z=s(6.0,7.7,t)
        if z>0:
            w=W-(W-800)*z; f=crop(f,(665-400)*z,20*z,w)
        o.w(f)
    o.fim()
def c6():
    A=ler(V+'c6b.mp4'); o=Out('c6a.mp4'); br=np.full((H,W,3),(255,244,205),np.uint8)
    for i in range(0,124):
        t=i/24; f=A[i]; k=s(4.75,5.1,t); o.w(cv2.addWeighted(f,1-k,br,k,0))
    o.fim()
    o=Out('c6t.mp4')
    for f in A[168:]: o.w(f[:,::-1])
    o.fim()
    subprocess.run(['ffmpeg','-v','error','-y','-i','c6t.mp4','-vf','setpts=1.4*PTS,minterpolate=fps=24:mi_mode=mci:mc_mode=aobmc:vsbmc=1,fade=t=in:st=0:d=0.7:color=0xFFF4CD','-c:v','libx264','-crf','14','-pix_fmt','yuv420p','c6u.mp4'],check=True)
    open('l','w').write("file c6a.mp4\nfile c6u.mp4\n")
    subprocess.run('ffmpeg -v error -y -f concat -i l -c copy c6.mp4',shell=True,check=True)
for n in sys.argv[1:]: globals()[n]()
