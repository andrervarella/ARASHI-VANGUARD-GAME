# final bom: marreta original + clarao -> pintura aprovada do portao (sem rosto gerado em video)
import cv2,numpy as np,sys
sys.argv=['x']; exec(open('ed.py').read())
I=cv2.cvtColor(cv2.imread('/home/claude/arashi-vanguard-game/godot/assets/story/bom_portao.jpg'),cv2.COLOR_BGR2RGB); ih,iw=I.shape[:2]
A=ler(V+'c6b.mp4'); o=Out('fim.mp4'); br=np.full((H,W,3),(255,244,205),np.uint8)
for i in range(124): k=s(4.75,5.1,i/24); o.w(cv2.addWeighted(A[i],1-k,br,k,0))
N=84
for i in range(N):
    z=1.10-.10*s(0,N-1,i); h=ih/z; w=h*W/H; cx=iw/2-90*(z-1)/.10; cy=ih/2-30*(z-1)/.10
    cx=min(max(cx,w/2),iw-w/2); cy=min(max(cy,h/2),ih-h/2)
    M=np.float32([[W/w,0,-(cx-w/2)*W/w],[0,H/h,-(cy-h/2)*H/h]]); g=cv2.warpAffine(I,M,(W,H),flags=cv2.INTER_AREA if 0 else cv2.INTER_CUBIC)
    k=1-s(0,16,i); o.w(cv2.addWeighted(g,1-k,br,k,0))
o.fim()
