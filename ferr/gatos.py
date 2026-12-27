import sys;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
from glb import *
# BIGODE e todos os outros: cores e armas saem direto do codigo do jogo
import re,glb
FG=open('/home/claude/gatos/jogo/felino.gd').read()
OLHO={k:[a,b] for k,a,b in re.findall(r'(\w+)=\["(#\w+)","(#\w+)"\]',re.search(r'const O:=\{(.*?)\}',FG,re.S).group(1))}
PALP=dict(re.findall(r'(\w+)="(#\w+)"',re.search(r'const PALP:=\{(.*?)\}',FG,re.S).group(1)))
ARMA=dict(re.findall(r'(\w+)="(\w+)"',re.search(r'const ARMA:=\{(.*?)\}',FG,re.S).group(1)))
glb.AS='/tmp/rbt/';glb.SOM=np.array([.115,.10,.13]);glb.LUZ=np.array([.98,.95,.92])
hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def lin(t):return np.tile(np.arange(t),(t,1))
def olho(k,t=512):
    y,x=np.mgrid[0:t,0:t];px=(x+.5)/t*2-1;py=1-(y+.5)/t*2;d=np.hypot(px,py);a=np.arctan2(py,px);r=np.random.RandomState(3)
    def n1(q,s):
        v=np.random.RandomState(s).rand(400);i=np.floor(q).astype(int);f=q-i;f=f*f*(3-2*f);return v[i%400]*(1-f)+v[(i+1)%400]*f
    a2=a+np.pi;fib=n1(a2*14,1)*.5+n1(a2*37,2)*.35+n1(a2*80,3)*.25;X=d/1.04;i1,i2=hx(OLHO[k][0]),hx(OLHO[k][1]);w=sm(.45,.95,X+.12*(fib-.5))[...,None];c=i1*(1-w)+i2*w
    c=c*((.42+.62*fib*sm(1.,.45,X)+.1)*(1-.66*sm(.72,1.,X)))[...,None];c+=i1*(.22*np.clip(1-np.abs(X-.62)/.25,0,1)*fib)[...,None];c*=(.78+.55*sm(.6,-.7,py))[...,None]
    pu=np.hypot(px*1.10,py*.98)/.60;w=sm(.94,1.08,pu+.05*(fib-.5))[...,None];c=np.array([.012,.010,.016])*(1-w)+c*w;c*=(1-.55*sm(.35,.95,py))[...,None];c*=1.25
    j=np.hypot((px+.30)/.24,(py-.34)/.24);c=c*(1-sm(1.,.78,j)[...,None]*.96)+sm(1.,.78,j)[...,None]*.96;j2=np.hypot((px-.32)/.2,(py+.40)/.13);c+=np.array([.6,.65,.75])*(sm(1.,.2,j2)*.5)[...,None]
    return (np.clip(c,0,1)[...,::-1]*255).astype(np.uint8)
def esfera(c,r,l,seg=28,an=14,cap=np.pi):
    V=[];N=[];U=[];I=[];g=np.array([l*.10,-.02,1.]);g/=np.linalg.norm(g);R=np.cross([0,1,0],g);R/=np.linalg.norm(R);W=np.cross(g,R)
    for i in range(an+1):
        th=cap*i/an
        for j in range(seg+1):
            ph=2*np.pi*j/seg;n=g*np.cos(th)+(R*np.cos(ph)+W*np.sin(ph))*np.sin(th);V.append(np.array(c)+n*r);N.append(n);s=np.sin(min(th,np.pi/2));U.append([.5+.5*np.cos(ph)*s*.985,.5-.5*np.sin(ph)*s*.985])
    for i in range(an):
        for j in range(seg):
            a=i*(seg+1)+j;b=a+seg+1;I+=[[a,b,a+1],[a+1,b,b+1]]
    V=np.array(V);N=np.array(N);I=np.array(I);p=V[I];f=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);k=(f*N[I[:,0]]).sum(1)<0;I[k]=I[k][:,::-1];return dict(V=V,N=N,U=np.array(U),I=I,K=np.ones_like(V))
def palpebra(k,t=256):
    y,x=np.mgrid[0:t,0:t];px=(x+.5)/t*2-1;py=(y+.5)/t*2-1;r=np.random.RandomState(2).rand(t,t).astype(np.float32);r=cv2.GaussianBlur(r,(3,31),0);r=(r-r.mean())/r.std();c=hx(PALP[k])[None,None]*(.80+.20*sm(-.9,.5,py)+.045*r)[...,None]
    d=np.abs(py-(.30-.34*px**2*1.3));w=.055*(1-np.abs(px)**2.2*.75);m=sm(w+.02,w-.02,d)*(np.abs(px)<.86);c=c*(1-m[...,None]*.88);e=sm(.80,.99,np.hypot(px,py));c=c*(1-.72*e)[...,None];return (c.clip(0,1)[...,::-1]*255).astype(np.uint8)
def fitas():
    V=[];I=[];of=np.array([0,.075,-.415])
    def fio(a,b,c,e):
        N=6;o=len(V)
        for i in range(N+1):
            u=i/N;p=(a*(1-u)+b*u)*(1-u)+(b*(1-u)+c*u)*u;g=e*(1-u)+.0008;V.extend([p+[0,g,0],p-[0,g,0]])
        for i in range(N):
            q=o+i*2;I.extend([[q,q+1,q+2],[q+2,q+1,q+3],[q,q+2,q+1],[q+2,q+3,q+1]])
    for l in (-1,1):
        for j in range(7):
            a=np.array([l*(.085+.013*(j%3)),.905-.014*(j%4),.812-.012*(j%3)])+of;ab=-.35+j*.13;c=np.array([l*(.30+.03*np.sin(j*2.)),.02+ab*.16,-.02+.05*np.cos(j*3.)]);fio(a,a+c*.55+[0,.022,.04],a+c+[l*.03,-.035-.02*(j%2),-.05],.0019)
        for j in range(3):a=np.array([l*(.125+.02*j),1.115,.705-.01*j])+of;fio(a,a+[l*.05,.09,.05],a+[l*(.10+.02*j),.15,.01],.0019)
    V=np.array(V);return dict(V=V,N=np.tile([0,.6,.8],(len(V),1)),U=np.tile([.5,.5],(len(V),1)),I=np.array(I),K=np.ones_like(V))
def dire(m): # para onde o pelo deita, em pixels da textura, triangulo por triangulo
    I=m['I'];V,U=m['V'],m['U'];F=m['C'][:,:3]*2-1;e1,e2=V[I[:,1]]-V[I[:,0]],V[I[:,2]]-V[I[:,0]];d1,d2=U[I[:,1]]-U[I[:,0]],U[I[:,2]]-U[I[:,0]]
    n=np.cross(e1,e2);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12;f=F[I].mean(1);f=f-n*(f*n).sum(1,keepdims=True);f/=np.linalg.norm(f,axis=1,keepdims=True)+1e-9
    g11,g12,g22=(e1*e1).sum(1),(e1*e2).sum(1),(e2*e2).sum(1);D=g11*g22-g12*g12+1e-14
    def uv(x):b1,b2=(x*e1).sum(1),(x*e2).sum(1);a,b=(g22*b1-g12*b2)/D,(g11*b2-g12*b1)/D;return d1*a[:,None]+d2*b[:,None] # quanto a textura anda por metro naquela direcao
    return uv(f),uv(np.cross(n,f)),f,n
def pelagem(k,m,t=1024): # fios penteados: ruido arrastado no sentido do pelo, em duas grossuras, por cima da cor da pelagem
    du,_,_,_=dire(m);I=m['I'];P=np.round(m['U'][I]*t*16).astype(np.int32);D=np.zeros((t,t,2),np.float32);d=du/(np.linalg.norm(du,axis=1,keepdims=True)+1e-9);L=np.zeros((t,t),np.float32);l=m['C'][:,3][I].mean(1)*.2
    for q,v,c in zip(P,d,l):cv2.fillConvexPoly(D,q,(float(v[0]),float(v[1])),8,4);cv2.fillConvexPoly(L,q,float(c),8,4)
    M=(np.abs(D).sum(-1)>0).astype(np.float32);D=cv2.GaussianBlur(D,(0,0),4);D/=np.linalg.norm(D,axis=-1,keepdims=True)+1e-6;y,x=np.mgrid[0:t,0:t].astype(np.float32);r=np.random.RandomState(4)
    def penteia(z,n):
        w=r.rand(t,t).astype(np.float32);w=cv2.GaussianBlur(w,(0,0),z) if z>0 else w;s=np.zeros((t,t),np.float32)
        for sg in (-1,1):
            px,py=x.copy(),y.copy()
            for i in range(n):
                s+=cv2.remap(w,px,py,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT);v=cv2.remap(D,px,py,cv2.INTER_LINEAR);px+=v[...,0]*sg;py+=v[...,1]*sg
        s=(s-s.mean())/s.std();return s
    f=penteia(.55,9)*.62+penteia(1.7,15)*.55;f=np.clip(f,-2.2,2.2)
    c=[cv2.resize(cozido('g_%s_%s'%(k,q)),(t,t),interpolation=cv2.INTER_AREA).astype(np.float32) for q in ('base','ponta')];g=np.clip(L/.028,0,1)[...,None] # focinho e patas quase lisos
    lis=c[0]*.60+c[1]*.42;ci=lis.mean(-1,keepdims=True);lis=(ci+(lis-ci)*1.14).clip(0,255);fo=cv2.GaussianBlur(lis,(0,0),2.2);cor=lis*(1-g*.6)+fo*g*.6;h=(1+f[...,None]*.115*(.25+.75*g))*(1-.03*g);return (cor*h).clip(0,255).astype(np.uint8)
def forma(N,C): # luz de cima e da frente ja na malha: o jogo so tem luz ambiente e sem isto o gato fica chapado
    N=N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9);d=N@np.array([-.28,.78,.56]);return np.clip(.80+.24*np.clip(d,-.6,1)+.05*np.clip(N[:,2:3].mean(1),0,1),.62,1.08)[:,None]*np.ones((1,3))
def tufos(m,tri,n,rs,infla,cor,comp=1.):
    # fios soltos que mostram a mesma textura que esta embaixo deles: por cima do corpo somem, no contorno viram penugem
    I=m['I'][tri];V,N,U,C=m['V'],m['N'],m['U'],m['C'];A=np.linalg.norm(np.cross(V[I[:,1]]-V[I[:,0]],V[I[:,2]]-V[I[:,0]]),axis=1)*.5;L3=C[:,3][I].mean(1)*.2
    w=A*(L3>.012)*np.clip(.035/np.maximum(L3,.012),.75,2.2)
    if w.sum()<=0 or n<=0:return None
    du,dv,_,_=dire(m);du,dv=du[tri],dv[tri];lm=np.percentile(np.linalg.norm(du,axis=1),70);du=du*np.minimum(1,lm/(np.linalg.norm(du,axis=1,keepdims=True)+1e-9))
    t=rs.choice(len(I),n,p=w/w.sum());a=np.sqrt(rs.rand(n));b=rs.rand(n);W=np.stack([1-a,a*(1-b),a*b],1)[...,None];q=lambda X:(X[I[t]]*W).sum(1)
    p=q(V);nn=q(N);nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9;uv=q(U);f=q(C[:,:3]*2-1);L=q(C[:,3:4])*.2*comp
    f=f-nn*(f*nn).sum(1,keepdims=True);f/=np.linalg.norm(f,axis=1,keepdims=True)+1e-6;f+=np.cross(nn,f)*(rs.randn(n,1)*.22);f/=np.linalg.norm(f,axis=1,keepdims=True)+1e-6
    s=np.cross(nn,f);z=rs.rand(n,1);l=L*(.50+.55*z);sob=.16+.36*rs.rand(n,1)
    wd=np.clip(l*.16,.0036,.0072)*(.8+.5*rs.rand(n,1));p0=p+nn*(L*infla-.004);m1=p0+(f*.55+nn*sob)*l*.60;tip=p0+(f*1.0+nn*sob*.85+[0,-.12,0])*l
    VV=np.stack([p0-s*wd,p0+s*wd,m1-s*wd*.75,m1+s*wd*.75,tip],1).reshape(-1,3);NN=np.repeat(nn,5,0);DU,DV=du[t]*l,dv[t]*wd;h_=cor.shape[0];am=lambda x:cor[np.clip((x[:,1]*h_).astype(int),0,h_-1),np.clip((x[:,0]*h_).astype(int),0,h_-1)].astype(float).mean(1);c0=am(uv);ru=(np.abs(am(uv+DU*.33)-c0)>26)|(np.abs(am(uv+DU*.62)-c0)>26)|(am(uv+DU*.62)<24);DU=np.where(ru[:,None],0,DU);DV=np.where(ru[:,None],0,DV)
    UU=np.stack([uv-DV,uv+DV,uv+DU*.33-DV*.75,uv+DU*.33+DV*.75,uv+DU*.62],1).reshape(-1,2);tom=(.985+.03*z)
    K=np.stack([tom*.95,tom*.95,tom,tom,tom*1.06],1).reshape(-1,1)*forma(NN,None);o=np.arange(n)[:,None]*5
    T=np.concatenate([o+[0,1,2],o+[2,1,3],o+[2,3,4]],1).reshape(-1,3);g=np.cross(VV[T[:,1]]-VV[T[:,0]],VV[T[:,2]]-VV[T[:,0]]);k=(g*NN[T[:,0]]).sum(1)<0;T[k]=T[k][:,::-1];return dict(V=VV,N=NN,U=np.clip(UU,.001,.999),K=K,I=T)
def gato(k,nt=13500):
    m=le(k);u=m['U2'];I=m['I'];leg=np.floor(u[:,0]);t=u[:,0]-leg;c=np.maximum(u[:,1],0);e=np.maximum(-u[:,1],0);g=lambda x:x[I].mean(1);L=np.round(np.median(leg[I],axis=1)).astype(int);T=g(t);Cc=g(c);E=g(e)
    cab=Cc>.5;rab=(E>.02)&~cab;br=(T>.08)&(L<2)&~cab&~rab;pn=(T>.25)&(L>=2)&~cab&~rab;tor=~(cab|rab|br|pn)
    P=dict(torso=tor|((T>.0)&(T<.45)&(L<2)&~cab)|((Cc>.0)&(Cc<.85))|((T<.45)&(L>=2)&~cab)|((E>0)&(E<.12)),cabeca=Cc>.30,rabo1=rab&(E<.42),rabo2=rab&(E>.36)&(E<.75),rabo3=rab&(E>.69))
    for i,n in ((0,'E'),(1,'D')):P['braco'+n]=(L==i)&(T>.06)&(T<.58)&~cab&~rab;P['mao'+n]=(L==i)&(T>=.46)&~cab&~rab
    for i,n in ((2,'E'),(3,'D')):P['perna'+n]=(L==i)&(T>.20)&~cab&~rab
    rs=np.random.RandomState(7);A=np.linalg.norm(np.cross(m['V'][I[:,1]]-m['V'][I[:,0]],m['V'][I[:,2]]-m['V'][I[:,0]]),axis=1)*(g(m["C"][:,3])*.2>.012);S=[];tot=sum(A[p].sum() for p in P.values())
    lonly=g(m['C'][:,3])*.2;print(k,'pelo medio',round(float(lonly.mean()),4),'max',round(float(lonly.max()),4),{q:int(p.sum()) for q,p in P.items()})
    cor=pelagem(k,m)
    for q,p in P.items():
        inf=.34 if q=='cabeca' else .26 if q[:4]=='rabo' else .10;z={**m,'V':m['V']+m['N']*(m['C'][:,3:4]*.2*np.where(c[:,None]>.5,.34,np.where(e[:,None]>.10,.26,.10))),'K':forma(m['N'],None)};b=sub(z,p);b={x:b[x] for x in 'VNUIK'};n=int(nt*A[p].sum()/max(tot,1e-9)) if tot>0 else 0;n=min(n,(19500-len(b['I']))//3);f=tufos(m,p,n,rs,inf,cor)
        S.append((q,junta([b,f]) if f else b,'pelo'))
    of=np.array([0,.075,-.415])
    for l,n in ((1,'E'),(-1,'D')):
        o=np.array([l*.158,.990,.655])+of;S.append(('olho'+n,esfera(o,.129,l,28,12,np.pi*.62),'olho'));p=esfera(o,.1345,l,22,9,np.pi*.52);S.append(('palp'+n,p,'palp'))
    S.append(('bigode',fitas(),'fio'));M=dict(pelo=dict(cor=cor,rug=.86),olho=dict(cor=olho(k),rug=.12),palp=dict(cor=palpebra(k),rug=.8),fio=dict(cor=np.full((8,8,3),228,np.uint8),rug=.5))
    for n,q in (('capa','capa_'+k),)+((('arma',ARMA[k]),) if k in ARMA else ())+((('cinto','cinto'),) if k!='nuvem' else ()):
        b=le(q);b['V']=b['V']*(1.25 if k=='bolota' and n=='arma' else 1.);met=b['C'][:,3];x={y:b[y] for y in 'VNUI'};x['K']=np.ones_like(b['V'])
        mt=raster({**b},512,lambda p:np.ones(len(p),np.float32)) if False else None
        M[n]=dict(cor=cozido('r_%s_%s'%(k,q),256 if n=='cinto' else 1024),rug=.55 if n=='arma' else .8,metal=.35 if n=='arma' else 0.,dupla=n=='capa')
        if n=='capa': # dois lados: o Roblox so desenha a frente
            y={z:v.copy() for z,v in x.items()};y['I']=y['I'][:,::-1];y['N']=-y['N'];y['V']=y['V']-x['N']*.002;x=junta([x,y])
        S.append((n,x,n))
    def bola(p,z,n):
        b=esfera([0,0,0],1.,0,18,10);b['V']=b['V']*z+p;b['N']=b['N']/np.array(z);S.append((n,b,'ouro'))
    M['ouro']=dict(cor=np.full((8,8,3),(70,190,245),np.uint8))
    bola(np.array([0,.770,.232]),np.array([.036,.036,.022]),'broche')
    if k!='nuvem':bola(np.array([0,.475,.290 if k!='bolota' else .325]),np.array([.052,.046,.014]),'fivela')
    r=salva('g_'+k,S,M);E1=np.maximum(-u[:,1],0);J={}
    for n,(a_,b_) in dict(rabo1=(.005,.05),rabo2=(.36,.42),rabo3=(.69,.75)).items():J[n]=[round(float(x),4) for x in m['V'][(E1>a_)&(E1<b_)].mean(0)]
    r['_juntas']=J;print(J);return r
if __name__=='__main__':
    try:man=json.load(open(O+'mapa.json'))
    except Exception:man={}
    for k in sys.argv[1:] or list(PALP):man['g_'+k]=gato(k);print(sum(x['tri'] for a,x in man['g_'+k].items() if a[0]!='_'))
    json.dump(man,open(O+'mapa.json','w'))
