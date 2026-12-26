import os;os.environ['OPENCV_IO_ENABLE_OPENEXR']='1'
import sys;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
from glb import *
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));IM='/home/claude/gatos/roblox/imagens/'
S=json.load(open(F+'sala.json'));rs=np.random.RandomState(5)
def limpa(m,K=None):r={k:m[k] for k in 'VNUI'};r['K']=np.ones_like(m['V']) if K is None else K;return r
def srgb(x):x=np.clip(x,0,1);return np.where(x<.0031308,x*12.92,1.055*x**(1/2.4)-.055)
def pbr(n,t=512):
    c=tex(n+'_cor.png',t);a=cv2.resize(tex(n+'_masc.png',t),c.shape[1::-1]).astype(np.float32)/255;mr=np.zeros_like(c);mr[...,0]=a[...,0]*255;mr[...,1]=a[...,2]*255;g=a[...,1:2];d=dict(cor=c,mr=mr,normal=tex(n+'_normal.png',t))
    if g.max()>.5:d['emi']=(c*np.clip(g*1.3,0,1)).astype(np.uint8)
    return d
def velho(n,t=512):return limpa(le(n)),pbr(n,t)
def objetos():
    P=[];M={}
    m=le('s_arvore');c=tex('r_s_arvore.png',1024)
    def janela(p):
        ar=np.where(p[:,1]>2.3,np.hypot(p[:,0],(p[:,1]-2.3)*.9),np.abs(p[:,0]));return (sm(.58,.50,ar)*sm(.98,.70,p[:,2])*sm(-.2,-.05,p[:,2])*sm(.50,.60,p[:,1])).astype(np.float32)
    e=raster(m,1024,janela);e=(c*np.array([.40,.80,1.])*e[...,None]*.85).astype(np.uint8);P.append(('arvore',limpa(m),'arvore'));M['arvore']=dict(cor=c,emi=e,rug=.9)
    for n in ('cogu','flor','fonte','tronco'):
        m=le('s_'+n);c=tex('r_s_%s.png'%n,512);d=dict(cor=c,rug=.8)
        if n=='cogu':d['emi']=(c*np.array([1.,.62,.36])*(c[...,1:2]/255.)*.8).astype(np.uint8)
        P.append((n,limpa(m),n));M[n]=d
    for n in ('portal','arbusto','caixote','velaf'):
        m,d=velho('o_'+n,512);P.append((n,m,n));M[n]=d
    for n in ('moeda','coracao'):m,d=velho(n,256);P.append((n,m,n));M[n]=d
    def anel(r0,r1,a0,a1,N,ponta):
        V=[];I=[]
        for i in range(N+1):
            u=i/N;a=a0+(a1-a0)*u;g=(np.sin(np.pi*u)**.6 if ponta else 1.);mm=r1-(r1-r0)*g;V+= [[np.sin(a)*mm,0,np.cos(a)*mm],[np.sin(a)*r1,0,np.cos(a)*r1]]
        for i in range(N):q=i*2;I+=[[q,q+1,q+2],[q+2,q+1,q+3],[q,q+2,q+1],[q+2,q+3,q+1]]
        V=np.array(V,float);return dict(V=V,N=np.tile([0.,1.,0.],(len(V),1)),U=np.tile([.5,.5],(len(V),1)),I=np.array(I),K=np.ones_like(V))
    br=dict(cor=np.full((8,8,3),255,np.uint8),rug=.5);M['branco']=br;P.append(('corte',anel(.62,1.,-1.25,1.25,28,True),'branco'));P.append(('anel',anel(.88,1.,0,2*np.pi,48,False),'branco'))
    return salva('objetos',P,M)
def bichos():
    m=le('s_pepino');c=tex('r_s_pepino.png',1024);f=c.astype(np.float32)/255;b,g,r=f[...,0],f[...,1],f[...,2];e=(sm(.55,.85,g-b)*sm(.4,.7,r))[...,None]
    P=[('pepino',limpa(m),'pepino')];M=dict(pepino=dict(cor=c,rug=.55,emi=(c*e).astype(np.uint8)));m,d=velho('borrifador',768);P.append(('borrifador',m,'borrifador'));M['borrifador']=d;return salva('bichos',P,M)
def h1(p):p=np.modf(p*np.array([.1031,.1130]))[0];d=(p*(p[:,::-1]+33.33)).sum(1,keepdims=True);p=p+d;return np.modf((p[:,0]+p[:,1])*p[:,0]*43.7)[0]
def ns(p):
    i=np.floor(p);f=p-i;f=f*f*(3-2*f);q=lambda a,b:h1(i+[a,b]);return (q(0,0)*(1-f[:,0])+q(1,0)*f[:,0])*(1-f[:,1])+(q(0,1)*(1-f[:,0])+q(1,1)*f[:,0])*f[:,1]
def chao():
    P=[];M={};c=cv2.imread(F+'piso.png').astype(np.float32)/255;c=cv2.resize(c,(2048,1152),interpolation=cv2.INTER_AREA);c=srgb(c*1.55);rel=np.fromfile(F+'rel.f32',np.float32).reshape(576,1024,3)
    n=np.stack([rel[...,0],-rel[...,1],np.ones_like(rel[...,0])],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True);nm=((n*.5+.5)*255)[...,::-1].astype(np.uint8)
    w,h,cx,cz=24.,13.5,0.,-.4;V=[];U=[];I=[]
    xs=np.linspace(-12,12,13);faixas=[(cz-h/2+h*i/8,cz-h/2+h*(i+1)/8,i/8,(i+1)/8) for i in range(8)];z=cz-h/2;v=0.;d=.18
    for i in range(6):faixas.insert(0,(z-h*d,z,(d if i%2==0 else 0.),(0. if i%2==0 else d)));z-=h*d
    z=cz+h/2
    for i in range(3):faixas.append((z,z+h*d,(1. if i%2==0 else 1-d),(1-d if i%2==0 else 1.)));z+=h*d
    X=[(-12-6*(i+1),-12-6*i,(.25 if i%2==0 else 0.),(0. if i%2==0 else .25)) for i in (1,0)]+[(a,b,(a+12)/24,(b+12)/24) for a,b in zip(xs[:-1],xs[1:])]+[(12+6*i,18+6*i,(1. if i%2==0 else .75),(.75 if i%2==0 else 1.)) for i in (0,1)]
    for z0,z1,v0,v1 in faixas:
        for x0,x1,u0,u1 in X:
            o=len(V);V+=[[x0,0,z0],[x1,0,z0],[x0,0,z1],[x1,0,z1]];U+=[[u0,v0],[u1,v0],[u0,v1],[u1,v1]];I+=[[o,o+2,o+1],[o+1,o+2,o+3]]
    V=np.array(V,float);P.append(('chao',dict(V=V,N=np.tile([0.,1.,0.],(len(V),1)),U=np.clip(np.array(U),.002,.998),I=np.array(I),K=np.ones_like(V)),'chao'));M['chao']=dict(cor=(c*255).astype(np.uint8),q=94,normal=nm,rug=.92)
    # grama: cada folha com 3 faces; cor numa paleta (coluna = tom, linha = altura)
    gA,gB=np.array([0x0f,0x3a,0x33])/255.,np.array([0x2f,0x8f,0x62])/255.;NC=64;pal=np.zeros((32,NC,3));r2=np.random.RandomState(9);ids=r2.rand(NC)
    for i in range(NC):
        for y in range(32):
            h_=1-y/31.;q=(gA*(1-h_)+gB*h_)*(.80+.55*ids[i]);
            if ids[i]>.84:q=q*(1-h_*.6)+gB*np.array([1.7,1.05,.7])*h_*.6
            pal[y,i]=q*(.55+.95*h_)
    for i,k in ((NC-1,(.35,.85,1.)),(NC-2,(1.,.42,.75)),(NC-3,(1.,.82,.35))):pal[:12,i]=np.array(k)
    M['grama']=dict(cor=cv2.resize((np.clip(pal,0,1)[...,::-1]*255).astype(np.uint8),(256,128),interpolation=cv2.INTER_NEAREST),rug=.7)
    N=26000;o=np.stack([rs.uniform(-11.5,11.5,N),rs.uniform(-7.6,6.2,N)],1);X0,Z0,rr=S['X'],S['Z'],S['rr'];r=np.hypot(o[:,0],o[:,1]*1.08)+(ns(o*2.+40)-.5)*.35;m=sm(rr-.02,rr+.35,r)
    m*=sm(.5,1.25,np.hypot(o[:,0],o[:,1]+Z0));bo=sm(X0-1.2,X0+1.4,np.abs(o[:,0]))+sm(-Z0+.6,-Z0-1.4,o[:,1])+sm(Z0,Z0+1.5,o[:,1])*.6;m*=1+1.4*np.minimum(1,bo);k=m>.12;o=o[k];m=m[k];n_=len(o)
    al=rs.uniform(.15,.30,n_)*m;lg=rs.uniform(.034,.058,n_);an=rs.uniform(-1.0,1.0,n_);rl=rs.uniform(-.35,.35,n_);base=np.array([[-.5,0,0],[.5,0,0],[-.4,.5,.09],[.4,.5,.09],[0,1,.35]])
    B=np.repeat(base[None],n_,0)*np.stack([lg,al,al],1)[:,None];x=B[...,0]*np.cos(rl)[:,None]-B[...,1]*np.sin(rl)[:,None];y=B[...,0]*np.sin(rl)[:,None]+B[...,1]*np.cos(rl)[:,None];zz=B[...,2];x2=x*np.cos(an)[:,None]+zz*np.sin(an)[:,None];z2=-x*np.sin(an)[:,None]+zz*np.cos(an)[:,None]
    V=np.stack([x2+o[:,:1],y,z2+o[:,1:]],-1);cl=rs.randint(0,NC-3,n_);fl=rs.rand(n_)<.02;cl[fl]=rs.randint(NC-3,NC,fl.sum());uu=(cl+.5)/NC;vv=np.array([.97,.97,.5,.5,.03]);U=np.stack([np.repeat(uu[:,None],5,1),np.repeat(vv[None],n_,0)],-1)
    nn=np.stack([(rs.rand(n_)-.5)*.6,np.ones(n_),.35+(rs.rand(n_)-.5)*.5],1);NN=np.repeat(nn[:,None],5,1);T=np.array([[0,1,2],[2,1,3],[2,3,4]]);qx=np.clip(((o[:,0]+11.5)/23*4).astype(int),0,3);qz=np.clip(((o[:,1]+7.6)/13.8*3).astype(int),0,2)
    for i in range(4):
        for j in range(3):
            k=np.where((qx==i)&(qz==j))[0]
            if len(k)==0:continue
            I=(np.arange(len(k))[:,None,None]*5+T).reshape(-1,3);P.append(('grama%d%d'%(i,j),dict(V=V[k].reshape(-1,3),N=NN[k].reshape(-1,3),U=U[k].reshape(-1,2),I=I,K=np.ones((len(k)*5,3))),'grama'))
    for q,(nm_,L) in enumerate(S['miudo']):
        b=le(nm_);pend=len(L)>100;fo=nm_=='d_folha';mt=nm_ if not pend else 'cipo'
        if mt not in M:
            c2=tex('r_%s.png'%nm_,128)
            if pend:c2=(c2*np.array([.42,.92,.50])).clip(0,255).astype(np.uint8)
            tons=[np.array([int(x[12][i:i+2],16) for i in (0,2,4)])/255. for x in L[::max(1,len(L)//4)]][:4] if not pend else [np.full(3,v) for v in (.7,.8,.9,1.)]
            fz=lambda c:np.clip(c2*np.clip(c*1.15,0,1)[::-1],0,255).astype(np.uint8);c2=np.vstack([np.hstack([fz(tons[0]),fz(tons[1])]),np.hstack([fz(tons[2]),fz(tons[3])])])
            M[mt]=dict(cor=c2,rug=.75)
            br={'d_cogu':.35,'d_flor':.25}.get(nm_,0)
            if br:M[mt]['emi']=(c2*br).astype(np.uint8)
        por=60
        for a in range(0,len(L),por):
            G=[]
            for t in L[a:a+por]:
                O_,BX,BY,BZ=[np.array(t[i:i+3]) for i in (0,3,6,9)];R=np.stack([BX,BY,BZ],1);co=np.array([int(t[12][i:i+2],16) for i in (0,2,4)])/255.;co=np.clip(co*1.15,0,1) if not pend else np.full(3,.7+.3*rs.rand());vv=b['V']@R.T+O_;nv=b['N']@R.T;I=b['I']
                qd=rs.randint(0,4);uq=np.clip(b['U'],.01,.99)*.5+np.array([.5*(qd%2),.5*(qd//2)]);g=dict(V=vv,N=nv,U=uq,I=I,K=np.ones_like(vv));G.append(g)
                if fo:G.append(dict(V=vv-nv/np.linalg.norm(nv,axis=1,keepdims=True)*.001,N=-nv,U=uq,I=I[:,::-1],K=g['K']*.8))
            P.append(('%s_%d'%(mt,a//por),junta(G),mt))
    return salva('chao',P,M)
def imagens():
    def alfa(a,n,cor=(255,255,255)):im=np.zeros(a.shape+(4,),np.uint8);im[...,:3]=cor;im[...,3]=np.clip(a,0,1)*255;cv2.imwrite(IM+n+'.png',im)
    r=cv2.imread(P+'m_runa.png',-1);r=(r if r.ndim==2 else r[...,2]).astype(np.float32)/255;b=cv2.GaussianBlur(r,(0,0),9);alfa(np.maximum(r,b*.9),'runa')
    t=512;y,x=np.mgrid[0:t,0:t];X=(x+.5)/t*2-1;Y=(y+.5)/t*2-1;d=np.hypot(X,Y);a=np.arctan2(Y,X)
    for n,(k,f,e) in dict(espiral1=(3,7.5,1.6),espiral2=(2,-5.5,2.6)).items():alfa((.5+.5*np.sin(a*k+np.log(d+.05)*f))**e*sm(1.,.72,d)*sm(.02,.25,d),n)
    alfa(sm(1.,0.,d)**2.,'brilho');alfa(sm(1.,.55,d)*.8,'sombra',(0,0,0))
    s=np.maximum(np.clip(1-np.abs(X)*np.abs(Y)*90-d*1.02,0,1),sm(.30,.0,d));alfa(s,'estrela')
    f=cv2.imread(P+'m_fundo.png').astype(np.float32)/255;cv2.imwrite(IM+'fundo.jpg',(np.clip(f,0,1)*255).astype(np.uint8),[1,92])
    L='/home/claude/gatos/jogo/l/'
    for n in ('patinha','s_unhas','s_moeda','carimbo','fita','s_mola','s_g_caramelo','s_g_mistica','s_g_pelado','s_g_nuvem'):
        if os.path.exists(L+n+'.png'):
            q=cv2.imread(L+n+'.png',-1);k=512/max(q.shape[:2]);q=cv2.resize(q,None,fx=min(1,k),fy=min(1,k),interpolation=cv2.INTER_AREA);cv2.imwrite(IM+n+'.png',q)
if __name__=='__main__':
    try:man=json.load(open(O+'mapa.json'))
    except Exception:man={}
    for n,f in dict(objetos=objetos,bichos=bichos,chao=chao).items():
        if len(sys.argv)<2 or n in sys.argv:man[n]=f();print(n,sum(x['tri'] for x in man[n].values()),os.path.getsize(O+n+'.glb')//1024,'KB',{a:b['tri'] for a,b in man[n].items()})
    imagens();json.dump(man,open(O+'mapa.json','w'))
