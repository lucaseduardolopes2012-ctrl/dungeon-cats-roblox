# desenha os efeitos com as MESMAS contas dos shaders brilho, m_raio e chao. Cada figura vira duas camadas: base (recebe a cor) e brilho branco por cima
import numpy as np,cv2
IM='/home/claude/gatos/roblox/imagens/';Z=128;SS=3;PI=np.pi;TAU=2*PI
def st(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def grade(z=Z):
    n=z*SS;u=(np.arange(n)+.5)/n;U,V=np.meshgrid(u,u);return U,V
U,V=grade();X=(U-.5)*2;Y=-(V-.5)*2;D=np.hypot(X,Y);G=st(1,0,D);L=np.hypot
def seg(px,py,ax,ay,bx,by):ex,ey=bx-ax,by-ay;q=np.clip(((px-ax)*ex+(py-ay)*ey)/(ex*ex+ey*ey),0,1);return L(px-ax-ex*q,py-ay-ey*q)
def cx(px,py,b,r):b=np.broadcast_to(np.array(b,float),(2,));qx,qy=abs(px)-b[0]+r,abs(py)-b[1]+r;return L(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
def estr(px,py,n,R,kk):a=np.arctan2(px,py);h=PI/n;a=np.mod(a+h,2*h)-h;l=L(px,py);qx,qy=l*np.sin(abs(a)),l*np.cos(a);bx,by=R*kk*np.sin(h),R*kk*np.cos(h);ex,ey=bx,by-R;return (ex*(qy-R)-ey*qx)/np.hypot(ex,ey)
def base(w,esc=1.,a=None): # c*esc*(1-w)+branco*w  -> base cinza 'esc', brilho com alfa w
    return dict(b=np.dstack([np.broadcast_to(esc,X.shape)]*3),w=np.broadcast_to(w,X.shape),wc=None,a=a)
def fig(f):
    p,q=X,Y;c=None;w=0.;E=1.
    if f==0:l=.26*np.sqrt(np.maximum(0,1-p*p*1.35))*st(-1,-.2,p);s=np.maximum(abs(q)-l,abs(p)-.85);w=np.clip(st(.06,.02,abs(q))+.25*(q>0),0,1)
    elif f==1:l=np.where(p<.25,.42*st(-.85,.3,p),.42*np.sqrt(np.maximum(0,1-(abs(p-.25)/.5)**2)));s=np.maximum(abs(q)-l,abs(p)-.8);w=st(.3,0,L(p-.3,q))*.8
    elif f==2:s=np.minimum(L(p-.5,q)-.24,np.maximum(abs(q)-(.5+(.12-.5)*st(-.8,.4,p)),abs(p+.2)-.58));w=(np.sin(np.arctan2(q,p-.9)*26)>=0)*.7;c=np.where((p>.3)[...,None],np.array([.95,.2,.3]),-1.)
    elif f==3:s=estr(p,q,5.,.86,.46);w=st(-.1,-.42,s)*.8
    elif f==4:s=np.minimum(np.minimum(L((p+.22)*.85,(q+.42)*1.15)-.26,seg(p,q,.03,-.4,.03,.62)-.07),seg(p,q,.03,.6,.42,.28)-.1);w=st(-.02,-.2,s)*.6
    elif f==5:s=cx(p,q,.56,.16);d=np.minimum(L(abs(p)-.28,abs(q)-.28),L(p,q));k=st(.09,.13,d)[...,None];c=np.array([.92,.15,.25])*(1-k)+np.array([1,.97,.92])*k
    elif f==6:s=cx(p,q,(.42,.56),.06);k=((np.sin(q*22)>=.55)&(abs(p)<=.3))[...,None];c=np.where(k,np.array([.55,.48,.65]),np.array([1,.96,.84]))
    elif f==7:a=np.mod(np.arctan2(q,p)+PI/6,PI/3)-PI/6;l=L(p,q);qx,qy=l*np.cos(a),l*abs(np.sin(a));s=np.minimum(seg(qx,qy,0,0,.8,0)-.075,seg(qx,qy,.45,0,.66,.24)-.06);w=.7
    elif f==8:
        qx,qy=abs(p)*1.25,(q+.05)*1.25;s=np.where(qx+qy>.55,L(qx-.4,qy-.32)-.42,np.maximum(-9,(qx-qy-.63)*.707));s=np.where((qy>.3)&(qx<.4)&(qx+qy<=.55),-.05,s);s=np.minimum(s,np.where(qx+qy>.55,s,(qx-qy-.72)*.707));w=st(.2,.05,L(p+.24,q-.24))*.9
    elif f==9:s=D-.74;w=(np.sin(np.arctan2(q,p)*4+D*3)>=0)*1.;E=1-.4*st(.05,.03,abs(D-.6));w=w*(1-st(.05,.03,abs(D-.6)));k=st(.22,.18,D);c=np.where((k>.5)[...,None],np.array([1,.85,.3]),-1.)
    elif f==10:s=cx(p,q,.52,.1);w=np.clip(.35+.4*(p+q>=0)+st(.05,.02,abs(cx(p,q,.36,.05))),0,1)
    elif f==11:s=np.minimum(np.minimum(seg(p,q,-.55,0,.6,0)-.09,seg(p,q,.3,-.32,.3,.32)-.07),np.maximum(abs(L(p+.05,q)-.58)-.1,p+.2));s=np.minimum(s,abs(L(p-.68,q)-.12)-.05);w=st(0,-.08,s)*.5
    else:s=D-.76;E=.7+.3*st(-.7,.4,q);w=st(.34,.1,L(p+.26,q-.3))*.85
    a=st(.1,.05,s);k=st(.02,-.05,s) # contorno: c*.18
    bb=(.18*(1-k)+E*k);W=w*k;return bb,W,c,k,a
def cel(bb,W,c,k,a): # duas camadas RGBA
    bb=np.broadcast_to(bb,X.shape);W=np.broadcast_to(W,X.shape);A=np.dstack([bb,bb,bb,a]);O=np.dstack([np.ones(X.shape)]*3+[W*a])
    if c is not None:c=np.broadcast_to(c,X.shape+(3,));m=(c[...,0]>=0);O=O.copy();O[m,:3]=c[m];O[m,3]=(k*a)[m]
    return [cv2.resize(np.dstack([x[...,:3]*x[...,3:],x[...,3]]).astype(np.float32),(Z,Z),interpolation=cv2.INTER_AREA) for x in (A,O)]
C=[]
b=st(.62,.5,D);C.append(cel(1.,st(.4,0,D)*.6*b,None,None,np.maximum(b,G*G)))
b=st(.56,.51,D);i=st(.46,.41,D);n=st(.3,.2,D);C.append(cel(1-b+b*(.22*(1-i)+i),b*i*n*.9,None,None,np.maximum(b,G*G*.9)))
m=np.maximum(L(X,Y)-.78,.6-L(X-.4,Y));C.append(cel(.25+.75*st(.02,-.03,m),.55*st(-.05,-.22,m)*st(.02,-.03,m),None,None,st(.09,.04,m)))
r=L(X+1.1,Y);f=st(.75,.2,abs(Y));C.append(cel(1.,.45,None,None,np.clip(f*(st(.13,0,abs(r-1.75))*.95+st(.09,0,abs(r-1.4))*.6+st(.06,0,abs(r-1.1))*.4),0,1)))
e=st(.13,0,abs(D-.84));h=st(.2,.1,L((X+.34),(Y-.36)*1.4));C.append(cel(1.,np.maximum(e*.5,h),None,None,np.clip(np.maximum(st(.95,.88,D)*(.22+.3*D*D)+e*.75,h),0,1)))
C.append(C[0])
for f in range(13):C.append(cel(*fig(f)))
ct=cv2.imread('/home/claude/gatos/jogo/p/m_carta.png',-1).astype(np.float32)/255.;print('carta',ct.shape);ct=ct if ct.shape[2]==4 else np.dstack([ct,np.ones(ct.shape[:2])]);ct=ct[...,[2,1,0,3]];ct[...,:3]*=ct[...,3:];hh=Z-8;ww=int(hh*ct.shape[1]/ct.shape[0]*(1 if ct.shape[1]<ct.shape[0] else .68));q=np.zeros((Z,Z,4),np.float32);q[4:4+hh,(Z-ww)//2:(Z-ww)//2+ww]=cv2.resize(ct,(ww,hh),interpolation=cv2.INTER_AREA);C.append([q*0,q])
def poe(arq,lado,L_):
    A=np.zeros((lado,lado,4),np.float32)
    for x,y,im in L_:A[y:y+im.shape[0],x:x+im.shape[1]]=im
    al=A[...,3:];c=np.where(al>.004,A[...,:3]/np.maximum(al,.004),0)
    v=(al[...,0]<.02).astype(np.uint8);_,lb=cv2.distanceTransformWithLabels(v,cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL);ys,xs=np.where(v==0);t=np.zeros((lb.max()+1,3),np.float32);t[lb[ys,xs]]=c[ys,xs];c=np.where(v[...,None]>0,t[lb],c)
    cv2.imwrite(IM+arq,(np.dstack([c[...,::-1],al]).clip(0,1)*255).round().astype(np.uint8))
poe('fx_fig.png',1024,[(i%8*Z,i//8*Z,c[0]) for i,c in enumerate(C)]+[(i%8*Z,512+i//8*Z,c[1]) for i,c in enumerate(C)]);print(len(C),'figuras')
def solto(arq,z,f): # imagem inteira
    global U,V,X,Y,D
    U,V=grade(z);X=(U-.5)*2;Y=-(V-.5)*2;D=np.hypot(X,Y);c,a=f();A=np.dstack([np.broadcast_to(c,X.shape+(3,))*np.clip(a,0,1)[...,None],np.clip(a,0,1)]).astype(np.float32);poe(arq,z,[(0,0,cv2.resize(A,(z,z),interpolation=cv2.INTER_AREA))])
rs=np.random.RandomState(3);h1=rs.rand(400)
def n1(x):i=np.floor(x).astype(int)%399;k=x-np.floor(x);k=k*k*(3-2*k);return h1[i]*(1-k)+h1[i+1]*k
def corte(): # o arco de fogo visto de cima; +Y = para frente do golpe, varre de b=1.5 ate -1
    b=np.arctan2(X,Y);u=(1.5-b)/2.5;v=(D-.52)/.48;ok=(u>=0)&(u<=1)&(v>=0)&(v<=1);u=np.clip(u,0,1);v=np.clip(v,0,1);s=n1(v*46+3)*.6+n1(v*110)*.4
    ca=st(0,.55,u)*st(1,.93,u);nu=st(0,.62,v)*st(1,.86,v);a=ca*nu*(.35+1.1*s*s)*1.8*ok;k=st(.25,.8,v*u)[...,None];q=np.array([1,.20,.04])*(1-k)+np.array([1,.62,.16])*k;k=st(.62,.95,nu*u*(.5+s*.7))[...,None];q=(q*(1-k)+np.array([1,.95,.70])*k+np.array([0,.33,.15])).clip(0,1);return q,a
solto('fx_corte.png',512,corte)
solto('fx_anel.png',512,lambda:(np.ones(3),st(.10,0,abs(D-.9))));solto('fx_aviso.png',512,lambda:(np.ones(3),st(1,.96,D)*.30+st(.06,0,abs(D-.95))))
def poca():
    an=np.arctan2(Y,X);e=D+.055*np.sin(an*5+3)+.035*np.sin(an*9);a=st(.90,.84,e)*(.60+.40*st(.55,.86,e));k=st(.60,.86,e);l=.62+(1.-.62)*k;bx,by=X*4.5,Y*4.5;fx,fy=bx-np.floor(bx)-.5,by-np.floor(by)-.5;h=np.mod(np.sin(np.floor(bx)*12.9+np.floor(by)*78.2)*43758.5,1);l=l+.38*st(.06,0,abs(L(fx,fy)-.12-.22*h))*(h>.45)*st(.8,.6,e)+.38*st(.10,0,L((X+.35),(Y-.4)*2));return np.dstack([np.clip(l,0,1)]*3),a
solto('fx_poca.png',512,poca)
solto('fx_feixe.png',256,lambda:(np.ones(3),st(0,.35,U)*st(1,.65,U)*st(1,.35,V)*st(0,.12,V)));solto('fx_chuva.png',64,lambda:(np.ones(3),st(.5,.0,abs(X)*3)*st(0,.5,V)*st(1,.7,V)))
solto('fx_ponto.png',128,lambda:(np.ones(3),np.maximum(st(.62,.5,D),st(1,0,D)**2)))
def vinheta():v=st(1.05,.30,np.hypot(X*.5*1.05,Y*.5*1.18));return np.zeros(3),1-(.5+.5*v)
solto('fx_vinheta.png',256,vinheta);solto('fx_dor.png',256,lambda:(np.ones(3),1.35*(1-st(1.05,.30,np.hypot(X*.5*1.05,Y*.5*1.18)))))
def garra(): # tres garras, como no botao do APK (Ra = metade da imagem)
    a=np.zeros(X.shape)
    for q in (-1.,0.,1.):f=np.clip(-Y+.5,0,1);c=q*.30+(.30-.55*f)+.10*np.sin(f*PI);w=.085*np.sin(f*PI);a=np.maximum(a,((abs(X-c)<w)&(-Y>-.5)&(-Y<.5))*1.)
    return np.array([1,.957,.863]),a
solto('fx_garra.png',256,garra)
cc=[]
U,V=grade(256);X=(U-.5)*2;Y=-(V-.5)*2;D=np.hypot(X,Y)
for n in (1,2,3):ang=np.mod(np.arctan2(X,Y),TAU);a=((abs(D-.88)<.07)&(ang>.08)&(ang<TAU/n-.08))*1.;cc.append(((n-1)%2*256,(n-1)//2*256,cv2.resize(np.dstack([a,a,a,a]).astype(np.float32),(256,256),interpolation=cv2.INTER_AREA)))
poe('fx_arco.png',512,cc)
