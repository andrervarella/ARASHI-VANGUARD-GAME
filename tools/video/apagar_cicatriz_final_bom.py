# apaga a cicatriz do Ren no amanhecer do final bom (a história diz que ela sumiu)
import cv2,numpy as np,sys
sys.argv=['x']; exec(open('ed.py').read())
F=[f[:,::-1].copy() for f in ler(V+'c6b.mp4')[168:]]; N=len(F)
S=[[(626,118),(613,127),(606,142),(602,158),(605,170),(613,184),(622,196),(629,207)],[(604,170),(606,186),(602,204)],[(612,182),(606,200)],
   [(579,238),(584,250),(592,262),(602,275),(610,283),(622,291)],[(579,250),(590,268)],[(582,262),(600,258)],[(624,268),(612,279),(605,290),(598,309)],
   [(753,190),(744,198),(741,207),(742,214)],[(738,198),(730,208)],[(773,259),(777,270)],[(765,277),(765,279)]]
G=[cv2.cvtColor(f,cv2.COLOR_RGB2GRAY) for f in F]
A=np.eye(3); As={N-1:A}
def pts(g,A):
    q=np.float32([[585,150],[770,150],[775,300],[740,360],[640,360],[580,320]]); q=cv2.transform(q[None],A[:2])[0]
    m=np.zeros_like(g); cv2.fillPoly(m,[np.int32(q)],255); return cv2.goodFeaturesToTrack(g,160,.008,5,mask=m)
fim=0
for i in range(N-1,0,-1):
    p=pts(G[i],A)
    if p is None or len(p)<12: fim=i;break
    q,st,_=cv2.calcOpticalFlowPyrLK(G[i],G[i-1],p,None,winSize=(25,25),maxLevel=4)
    b,s2,_=cv2.calcOpticalFlowPyrLK(G[i-1],G[i],q,None,winSize=(25,25),maxLevel=4)
    ok=(st[:,0]==1)&(np.linalg.norm(b-p,axis=2)[:,0]<1)
    M,inl=cv2.estimateAffine2D(p[ok],q[ok],ransacReprojThreshold=1.5) if ok.sum()>8 else (None,None)
    if M is None: fim=i;break
    A=np.vstack([M,[0,0,1]])@A; As[i-1]=A
print('N',N,'ultimo rastreado',min(As),'escala',[(k,round(As[k][0,0],2),As[k][:2,2].round().tolist()) for k in sorted(As)[::8]])
o=Out('c6t2.mp4')
for i,f in enumerate(F):
    if i in As:
        A=As[i]; sc=abs(np.linalg.det(A[:2,:2]))**.5; m=np.zeros((H,W),np.uint8)
        for s_ in S:
            q=cv2.transform(np.float32(s_)[None],A[:2])[0]; cv2.polylines(m,[np.int32(q.round())],False,255,max(5,int(round(9*sc))))
        # escuro/avermelhado em volta dos traços
        band=cv2.dilate(m,np.ones((9,9),np.uint8)); bh=cv2.morphologyEx(G[i],cv2.MORPH_BLACKHAT,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(13,13)))
        m|=cv2.dilate(((bh>14)&(band>0)).astype(np.uint8)*255,np.ones((3,3),np.uint8))
        # preserva sobrancelha e cabelo
        g=cv2.inpaint(f,m,5,cv2.INPAINT_TELEA); s1=cv2.GaussianBlur(g,(0,0),2.2); mm=cv2.GaussianBlur(m,(0,0),1.5)
        f=mix(f,cv2.addWeighted(g,.4,s1,.6,0),mm)
    o.w(f); F[i]=f
o.fim()
for k,ts in (('a',np.linspace(12,N-1,12)),):
    cv2.imwrite('/tmp/sh/cic2.jpg',cv2.vconcat([cv2.hconcat([cv2.cvtColor(F[int(t)][20:440,420:880],cv2.COLOR_RGB2BGR) for t in ts[r*6:r*6+6]]) for r in range(2)]))

R=[]
for t in range(0,36,3):
    x=As[t]@np.array([680,240,1]); cx,cy=int(max(110,x[0])),int(max(110,x[1])); R.append(cv2.resize(cv2.cvtColor(F[t][cy-110:cy+110,cx-110:cx+110],cv2.COLOR_RGB2BGR),(400,400)))
cv2.imwrite('/tmp/sh/cic4.jpg',cv2.vconcat([cv2.hconcat(R[:6]),cv2.hconcat(R[6:])]))
