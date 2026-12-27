import cv2,numpy as np,math,sys
from PIL import Image,ImageDraw,ImageFont
D='/home/claude/gatos/fonte_bichana/';W,H=1800,1180
def letras(txt,z,cx,cy,arco,espr): # cada letra com seu lugar no arco, sua inclinação e seu tamanho
    f=ImageFont.truetype(D+'Bichana-Titulo.ttf',z);w=[f.getlength(c) for c in txt];T=sum(w);x=cx-T/2;L=[]
    J=[(-2,6,1.12),(3,-8,1),(-3,10,1.02),(2,-4,1.04),(-3,8,1),(2,-6,1.06),(-2,6,1.02)]
    for i,c in enumerate(txt):
        a,dy,e=J[i%7];u=(x+w[i]/2-cx)/(T/2);P=Image.new('L',(W,H),0);ff=ImageFont.truetype(D+'Bichana-Titulo.ttf',int(z*e));ImageDraw.Draw(P).text((x+w[i]/2,cy+dy*espr+arco*u*u),c,255,ff,anchor='ms')
        m=np.array(P);M=cv2.getRotationMatrix2D((x+w[i]/2,cy-z*.25),a-u*arco*.055,1);L.append((c,cv2.warpAffine(m,M,(W,H),flags=cv2.INTER_CUBIC),x+w[i]/2));x+=w[i]
    return L
def hx(h):return np.array([int(h[i:i+2],16) for i in(1,3,5)],np.float32)
def grad(y0,y1,cs):
    t=np.clip((np.arange(H)-y0)/(y1-y0),0,1);k=np.linspace(0,1,len(cs));C=np.array([hx(c) for c in cs]);return np.repeat(np.stack([np.interp(t,k,C[:,i]) for i in range(3)],1)[:,None],W,1).astype(np.float32)
def el(r):return cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*r+1,2*r+1))
def cobre(im,al,m,cor):
    m=(m.astype(np.float32)/255)[...,None] if m.dtype==np.uint8 else m[...,None];im[:]=im*(1-m)+cor*m;al[:]=np.maximum(al,m[...,0])
L1=letras('Dungeon',400,W/2,450,56,1.);L2=letras('Cats',520,W/2+10,905,-26,1.)
im=np.zeros((H,W,3),np.float32);al=np.zeros((H,W),np.float32)
# rabo que sai do S e passa por baixo
s_=2;ra=np.zeros((H,W),np.uint8);pts=[]
def bz(P,n=2600):
    t=np.linspace(0,1,n)[:,None];P=np.array(P,float);return (1-t)**3*P[0]+3*t*(1-t)**2*P[1]+3*t*t*(1-t)*P[2]+t**3*P[3]
C=np.vstack([bz([(1390,950),(1500,1090),(1120,1040),(860,1050)]),bz([(860,1050),(600,1060),(380,1150),(310,1010)])[1:],bz([(310,1010),(270,900),(420,880),(425,975)])[1:]])
n=len(C)
for i,(x,y) in enumerate(C):
    r=14+22*math.sin(math.pi*min(1,i/n*1.08))**.7+6*(i/n);cv2.circle(ra,(round(x*16),round(y*16)),round(r*16),255,-1,cv2.LINE_AA,4)
todas=np.max([m for _,m,_ in L1+L2],0)
def bloco(M,g,listra=.0,sombra=34):
    borda=cv2.dilate(M,el(19));fora=cv2.dilate(M,el(29));ext=fora.copy()
    for k in range(0,sombra,3):ext=np.maximum(ext,np.roll(fora,k,0))
    cobre(im,al,ext,hx('#16062b'));cobre(im,al,cv2.dilate(M,el(24)),grad(100,1000,['#9a5be0','#5a2ea0']));cobre(im,al,borda,hx('#2c0f4e'))
    B=(M>127).astype(np.uint8);dt=cv2.distanceTransform(B,cv2.DIST_L2,5);h=np.sqrt(np.clip(1-(1-np.clip(dt/30,0,1))**2,0,1))*30;h=cv2.GaussianBlur(h,(0,0),3.2);gx=cv2.Sobel(h,cv2.CV_32F,1,0,scale=1/8);gy=cv2.Sobel(h,cv2.CV_32F,0,1,scale=1/8);N=np.stack([-gx,-gy,np.ones_like(gx)*.9],-1);N/=np.linalg.norm(N,axis=-1,keepdims=True)
    lz=np.array([-.42,-.72,.55]);lz/=np.linalg.norm(lz);dif=N@lz;ha=np.array([-.25,-.62,.75]);ha/=np.linalg.norm(ha);esp=np.clip(N@ha,0,1)**46
    c=g.copy()
    if listra>0: # listras de gato malhado, que nascem na beirada e afinam
        yy,xx=np.mgrid[0:H,0:W].astype(np.float32);on=np.sin((yy+22*np.sin(xx/47)+.35*xx)/15.5);bd=np.clip(1-dt/34,0,1);l=np.clip((on-1.12+bd*1.0)*5,0,1)*listra;c=c*(1-l[...,None])+c*np.array([.80,.46,.30])*l[...,None]
    c=c*(.60+.52*np.clip(dif,0,1))[...,None]+np.array([255,250,225])*(esp*.85)[...,None]+np.array([255,120,170])*(np.clip(gy,0,1)*.0)[...,None];cobre(im,al,M,np.clip(c,0,255))
    return dt
bloco(ra,grad(880,1080,['#ff9a3c','#c8481e']),.95,20)
bloco(np.max([m for _,m,_ in L1],0),grad(150,470,['#fff6b8','#ffcf4a','#ff8f2e']),.0)
bloco(np.max([m for _,m,_ in L2],0),grad(480,930,['#ffe9a0','#ffae3a','#ee5a2a']),.85)
# o "o" é um olho de gato
def olho(c,m):
    q=cv2.bitwise_not(m);cc,lb,st,ce=cv2.connectedComponentsWithStats((q>127).astype(np.uint8));k=max([i for i in range(1,cc) if st[i][2]<W*.5 and st[i][4]>900],key=lambda i:st[i][4],default=None)
    if k is None:return
    x,y,w,h,_=st[k];bur=cv2.GaussianBlur(cv2.dilate((lb==k).astype(np.uint8)*255,el(4)),(0,0),1);yy,xx=np.mgrid[0:H,0:W].astype(np.float32);cx,cy=x+w/2,y+h/2;r=np.hypot((xx-cx)/(w/2),(yy-cy)/(h/2));t=np.clip(r,0,1)[...,None];ir=hx('#e9ff8a')*(1-t)+hx('#1fae7a')*t;ir*=(.88+.12*np.sin(np.arctan2(yy-cy,xx-cx)*26))[...,None];ir*=np.clip(.45+(yy-y)/h*1.6,0,1)[...,None]
    cobre(im,al,bur,ir);pu=np.clip((1-(np.abs(xx-cx)/(w*.17*np.sqrt(np.clip(1-((yy-cy)/(h*.44))**2,0,1))+1e-3)))*9,0,1)*(np.abs(yy-cy)<h*.44);cobre(im,al,(pu*bur/255).astype(np.float32),hx('#12051f'))
    for a,b,R in((-.20,-.24,.13),(.18,.2,.06)):cobre(im,al,np.clip((R*w-np.hypot(xx-cx-a*w,yy-cy-b*h))/1.5,0,1).astype(np.float32),hx('#ffffff'))
for c,m,_ in L1:
    if c=='o':olho(c,m)
# brilhos e patinhas
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
for x,y,r in((120,640,30),(1640,250,58),(1560,700,38),(230,560,40),(1480,110,26)):
    d=np.abs(xx-x)**.55+np.abs(yy-y)**.55;cobre(im,al,np.clip((r**.55-d)*1.2,0,1).astype(np.float32),hx('#fff0b0'))
o=np.dstack([im[...,::-1],al*255]).clip(0,255).astype(np.uint8);ys,xs=np.where(al>.02);o=o[max(0,ys.min()-6):ys.max()+6,max(0,xs.min()-6):xs.max()+6];cv2.imwrite(D+'logo.png',o);print(o.shape)
bg=np.zeros((o.shape[0]+120,o.shape[1]+160,3),np.float32);Y,X=np.mgrid[0:bg.shape[0],0:bg.shape[1]];d=np.hypot((X-bg.shape[1]/2)/bg.shape[1],(Y-bg.shape[0]/2)/bg.shape[0]);bg[:]=np.array([120,52,74])*np.clip(1-d*1.5,.12,1)[...,None];a=o[...,3:]/255.;s=bg[60:60+o.shape[0],80:80+o.shape[1]];s[:]=s*(1-a)+o[...,:3]*a;cv2.imwrite('/tmp/logo_f.jpg',bg)
