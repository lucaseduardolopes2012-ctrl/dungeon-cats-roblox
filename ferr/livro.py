# corta as fotos do livro em pedaços que o Roblox aceita e monta as folhas de quadros
import cv2,numpy as np,json,glob,os,hashlib
R='/tmp/rbl/';IM='/home/claude/gatos/roblox/imagens/';X0,XM,X1,Y0,Y1=70,1036,2156,110,1034;D=json.load(open(R+'livro.json'))
for f in glob.glob(IM+'l_*.png'):os.remove(f)
def abre(f): # tira a cor pre-multiplicada e estica a cor para fora da borda
    a=cv2.imread(f,-1).astype(np.float32);k=a[...,3:]/255;c=np.where(k>.004,a[...,:3]/np.maximum(k,.004),0);v=(k[...,0]<.03).astype(np.uint8);_,lb=cv2.distanceTransformWithLabels(v,cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL);ys,xs=np.where(v==0);q=np.zeros(lb.max()+1,int);q[lb[ys,xs]]=np.arange(len(ys));c=c[ys[q[lb]],xs[q[lb]]];return np.concatenate([np.clip(c,0,255),a[...,3:]],2)
H={};T={}
def grava(im,n):
    im=np.clip(im,0,255).astype(np.uint8);h=hashlib.md5(im.tobytes()).hexdigest()
    if h in H:return H[h]
    H[h]=n;cv2.imwrite(IM+n+'.png',im,[16,9]);return n
def cabe(im,m=1024):k=min(1,m/max(im.shape[:2]));return cv2.resize(im,None,fx=k,fy=k,interpolation=cv2.INTER_AREA) if k<1 else im
for f in sorted(glob.glob(R+'t_*.png')):
    n=os.path.basename(f)[2:-4];a=abre(f);T[n]=dict(e=grava(cabe(a[Y0:Y1,X0:XM]),'l_'+n+'_e'),d=grava(cabe(a[Y0:Y1,XM:X1]),'l_'+n+'_d'),b={k:[round((v[0]-X0)/(X1-X0),4),round((v[1]-Y0)/(Y1-Y0),4),round(v[2]/(X1-X0),4),round(v[3]/(Y1-Y0),4)] for k,v in D['tel'][n].items()})
FX=[0,2200,0,1040]
def folhas(L,p):
    o=[]
    for i in range(0,len(L),2):
        s=np.zeros((1024,1024,4),np.float32)
        for j,a in enumerate(L[i:i+2]):s[j*512:j*512+484]=cv2.resize(a[FX[2]:FX[3],FX[0]:FX[1]],(1024,484),interpolation=cv2.INTER_AREA)
        o.append(grava(s,'l_%s_%d'%(p,i//2)))
    return o
V=[]
for i in range(14): # so a folha: o que muda entre a foto com ela e sem ela
    a=abre(R+'v_%02d.png'%i);b=abre(R+'w_%02d.png'%i);d=np.abs(a-b).max(2);m=(d>5).astype(np.uint8);m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((41,41),np.uint8));n,lb,st,_=cv2.connectedComponentsWithStats(m);
    if n>1:m=(lb==1+np.argmax(st[1:,4])).astype(np.uint8)
    cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);m[:]=0;cv2.drawContours(m,cs,-1,1,-1);m=cv2.erode(m,np.ones((3,3),np.uint8));a[...,3]*=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.);V.append(a)
def flutua(f):return folhas([abre(x) for x in f],'c')
J=dict(asp=(X1-X0)/(Y1-Y0),meio=(XM-X0)/(X1-X0),tel=T,vira=folhas(V,'v'),nv=14,capa=flutua(sorted(glob.glob(R+'c_*.png'))),nc=17,quad=[round((FX[0]-X0)/(X1-X0),4),round((FX[2]-Y0)/(Y1-Y0),4),round((FX[1]-FX[0])/(X1-X0),4),round((FX[3]-FX[2])/(Y1-Y0),4)],qh=[512,484],gato={k:[round((v[0]-X0)/(X1-X0),4),round((v[1]-Y0)/(Y1-Y0),4),round(v[2]/(X1-X0),4),round(v[3]/(Y1-Y0),4)] for k,v in D['gato'].items()},anim={})
for g in ('caramelo','mistica','pelado','nuvem'):
    L=[abre(R+'g_%s_%02d.png'%(g,i)) for i in range(18)];o=[]
    for s in range(2):
        z=np.zeros((1024,1024,4),np.float32)
        for i in range(9):z[(i//3)*341:(i//3)*341+340,(i%3)*341+19:(i%3)*341+19+302]=cv2.resize(L[s*9+i],(302,340),interpolation=cv2.INTER_AREA)
        o.append(grava(z,'l_g_%s_%d'%(g,s)))
    J['anim'][g]=o
json.dump(J,open('/home/claude/gatos/roblox/fonte/livro.json','w'),separators=(',',':'));F=glob.glob(IM+'l_*.png');print(len(F),'imagens',sum(os.path.getsize(f) for f in F)//1024,'KB');
p=np.hstack([cv2.imread(IM+n+'.png',-1) for n in (J['vira'][1],J['capa'][4])]);k=p[...,3:]/255.;cv2.imwrite('/tmp/x.jpg',cv2.resize((p[...,:3]*k+(1-k)*np.array([80,60,60])).astype(np.uint8),None,fx=.7,fy=.7))
