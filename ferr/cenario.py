import os;os.environ['OPENCV_IO_ENABLE_OPENEXR']='1'
import sys;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
from glb import *
HF=lambda h:h
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));IM='/home/claude/gatos/roblox/imagens/'
S=json.load(open(F+'sala.json'));HX=lambda h:lin([int(h[i:i+2],16)/255. for i in (0,2,4)]);AMB=HX(S['cor']['amb'])*.50;LZ=HX(S['cor']['lz'])*.55;BOR=HX(S['cor']['bor'])*.55;FOG=lin([.10,.40,.52])*.72;rs=np.random.RandomState(5)
def limpa(m,K=None):r={k:m[k] for k in 'VNUI'};r['K']=np.ones_like(m['V']) if K is None else K;return r
def srgb(x):x=np.clip(x,0,1);return np.where(x<.0031308,x*12.92,1.055*x**(1/2.4)-.055)
def pbr(n,t=512):
    c=tex(n+'_cor.png',t);a=cv2.resize(tex(n+'_masc.png',t),c.shape[1::-1]).astype(np.float32)/255;mr=np.zeros_like(c);mr[...,0]=a[...,0]*255;mr[...,1]=a[...,2]*255;g=a[...,1:2];d=dict(cor=c,mr=mr,normal=tex(n+'_normal.png',t))
    if g.max()>.5:d['emi']=(c*np.clip(g*1.3,0,1)).astype(np.uint8)
    return d
def velho(n,t=512):return limpa(le(n)),pbr(n,t)
RIN=.62
def objetos():
    P=[];M={}
    m=le('s_arvore');c=tex('r_s_arvore.png',1024)
    def janela(p):
        ar=np.where(p[:,1]>2.3,np.hypot(p[:,0],(p[:,1]-2.3)*.9),np.abs(p[:,0]));return (sm(.58,.50,ar)*sm(.98,.70,p[:,2])*sm(-.2,-.05,p[:,2])*sm(.50,.60,p[:,1])).astype(np.float32)
    e=raster(m,1024,janela);e=(c*np.array([.40,.80,1.])*e[...,None]*.85).astype(np.uint8);P.append(('arvore',limpa(m),'arvore'));jn=raster(m,1024,janela)[...,None];cb=assa(c,m,AMB*1.15,LZ*.6,BOR*1.6,1.,f=lambda p,n:(.45+.55*sm(3.8,.6,p[...,1:2]))+np.array([3.4,1.55,.45])*np.exp(-((p[...,:1]/1.15)**2+((p[...,1:2]-1.3)/1.5)**2))*sm(.1,1.0,p[...,2:3])*1.5+np.array([2.4,1.1,.35])*sm(.75,.05,p[...,1:2])*sm(.2,1.3,p[...,2:3])*1.3)
    ql=lin(c[...,::-1]/255.)*np.array([1.75,1.12,.42])+np.array([.50,.185,.018]);cq=(enc(ql/NIV)[...,::-1]*255);cb=(cb*(1-jn)+cq*jn).astype(np.uint8);e=(np.clip(ql,0,1)[...,::-1]*jn*255).astype(np.uint8);M['arvore']=dict(cor=cb,emi=e,rug=.95)
    for n in ('cogu','flor','fonte','tronco'):
        m=le('s_'+n);c=tex('r_s_%s.png'%n,512);d=dict(cor=assa(c,m,AMB*1.2,LZ,BOR,1.5 if n=='cogu' else 1.1),rug=.9)
        if n=='cogu':d['emi']=(c*np.array([1.,.62,.36])*(c[...,1:2]/255.)*.8).astype(np.uint8)
        P.append((n,limpa(m),n));M[n]=d
    for n in ('portal','arbusto','caixote','velaf'):
        m,d=velho('o_'+n,512);d['cor']=assa(d['cor'],m,AMB*(1.6 if n=='portal' else 1.15),LZ*(1.5 if n=='portal' else 1.),BOR,1.15);P.append((n,m,n));M[n]=d
    # portal: DOURA a borda de dentro e deixa o topo rosado, como no jogo
    m,d=velho('o_portal',512);n_,p_=atrib(m,512);rI=np.where(p_[...,1]>1.3,np.hypot(p_[...,0],p_[...,1]-1.3),np.abs(p_[...,0]))[...,None];b_=sm(RIN+.13,RIN+.01,rI)*sm(-.6,.05,p_[...,2:3]);c_=lin(d['cor'][...,::-1]/255.)
    up=np.clip(n_[...,1:2]*.6+n_[...,2:3]*.55+.25,0,1.3);cp=c_*(AMB*1.5+np.array([1.05,.62,.62])*up*1.15+np.array([.35,.30,.75])*.35)+np.array([.10,.045,.05])*up;cp=cp*(1-b_*.85)+np.array([1.,.52,.10])*b_;M['portal']=dict(cor=(enc(cp/NIV)[...,::-1]*255).astype(np.uint8),emi=(np.array([.10,.52,1.])*b_*255).astype(np.uint8),rug=.9)
    for n in ('moeda','coracao'):m,d=velho(n,256);P.append((n,m,n));M[n]=d
    def anel(r0,r1,a0,a1,N,ponta):
        V=[];I=[]
        for i in range(N+1):
            u=i/N;a=a0+(a1-a0)*u;g=(np.sin(np.pi*u)**.6 if ponta else 1.);mm=r1-(r1-r0)*g;V+= [[np.sin(a)*mm,0,np.cos(a)*mm],[np.sin(a)*r1,0,np.cos(a)*r1]]
        for i in range(N):q=i*2;I+=[[q,q+1,q+2],[q+2,q+1,q+3],[q,q+2,q+1],[q+2,q+3,q+1]]
        V=np.array(V,float);return dict(V=V,N=np.tile([0.,1.,0.],(len(V),1)),U=np.tile([.5,.5],(len(V),1)),I=np.array(I),K=np.ones_like(V))
    br=dict(cor=np.full((8,8,3),255,np.uint8),rug=.5);M['branco']=br;P.append(('corte',anel(.62,1.,-1.25,1.25,28,True),'branco'));P.append(('anel',anel(.88,1.,0,2*np.pi,48,False),'branco'))
    FIC=('moeda','coracao','corte','anel');P=[p for p in P if p[0] in FIC];us={p[2] for p in P}
    for k in us:M[k].pop('emi',None);M[k].pop('mr',None);M[k].pop('normal',None)
    return salva('objetos',P,{k:v for k,v in M.items() if k in us})
def bichos():
    m=le('s_pepino');c=tex('r_s_pepino.png',1024);f=c.astype(np.float32)/255;b,g,r=f[...,0],f[...,1],f[...,2];e=(sm(.55,.85,g-b)*sm(.4,.7,r))[...,None]
    P=[('pepino',limpa(m),'pepino')];M=dict(pepino=dict(cor=cozido('m_pepino')));m,d=velho('borrifador',768);d=dict(cor=cozido('m_borrifador'));P.append(('borrifador',m,'borrifador'));M['borrifador']=d;return salva('bichos',P,M)
def h1(p):p=np.modf(p*np.array([.1031,.1130]))[0];d=(p*(p[:,::-1]+33.33)).sum(1,keepdims=True);p=p+d;return np.modf((p[:,0]+p[:,1])*p[:,0]*43.7)[0]
def ns(p):
    i=np.floor(p);f=p-i;f=f*f*(3-2*f);q=lambda a,b:h1(i+[a,b]);return (q(0,0)*(1-f[:,0])+q(1,0)*f[:,0])*(1-f[:,1])+(q(0,1)*(1-f[:,0])+q(1,1)*f[:,0])*f[:,1]
def chao():
    P=[];M={};CH=lin(np.fromfile(F+'piso_luz.f32',np.float32).reshape(1152,2048,3)[...,::-1]);
    yy,xx=np.mgrid[0:1152,0:2048];px=(xx/2048-.5)*24;pz=(yy/1152-.5)*13.5-.4 # sombra das caixas, do tronco e da fonte, pintada no chao
    for o_ in S['obst']:
        rx,rz=(1.35,.62) if 'tronco' in o_[0] else (.78,.70);d=np.hypot((px-o_[1]-.10)/rx,(pz-o_[2]-.06)/rz);CH=CH*(1-.66*sm(1.35,.55,d))[...,None]
    c=enc(CH*1.28/NIV);rel=np.fromfile(F+'rel.f32',np.float32).reshape(576,1024,3)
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
    V=np.stack([x2+o[:,:1],y,z2+o[:,1:]],-1);cl=rs.randint(0,NC-3,n_);fl=rs.rand(n_)<.02;cl[fl]=rs.randint(NC-3,NC,fl.sum());
    ix=np.clip((o[:,0]/24+.5)*2048,0,2047).astype(int);iy=np.clip(((o[:,1]+.4)/13.5+.5)*1152,0,1151).astype(int);bb=cv2.GaussianBlur(CH,(0,0),6)[iy,ix][:,::-1];idg=rs.rand(n_)
    def corg(h_):
        q=(lin(gA)*(1-h_)+lin(gB)*h_)[None]*(.7+.65*idg[:,None]);q=q+(lin(gB)*np.array([1.7,1.05,.7])-q)*(idg[:,None]>.86)*h_*.6;Lg=np.clip(bb*np.array([3.4,2.4,2.8])+.03,0,1.7);k_=q*(Lg*(.35+1.5*h_)*1.35)*np.array([1.15,1.32,1.22])*(1.0+1.15*h_);fz=(sm(-3.5,-9.5,o[:,1:2])*.95);k_=k_*(1-fz)+FOG*fz
        if h_>.5:fc=np.array([[.35,.85,1.],[1.,.42,.75],[1.,.82,.35]]);qf=fl;k_[qf]=lin(fc[cl[qf]-(NC-3)])*.8
        return k_
    F5=np.concatenate([corg(0.),corg(.5),corg(1.)],1).astype(np.float32);NP=900;cv2.setRNGSeed(3);_,lb,ce=cv2.kmeans(np.sqrt(F5),NP,None,(3,12,1e-4),1,cv2.KMEANS_PP_CENTERS);ce=ce**2;lb=lb.ravel();G=np.zeros((30,60,3,3));
    pl=np.zeros((30*8,60*8,3),np.float32)
    for i in range(NP):
        gx,gy=i%30,i//30;yy=(np.arange(8)+.5)/8;h_=np.clip(1-(yy*8-1)/6,0,1);a_,b_,c_=ce[i,:3],ce[i,3:6],ce[i,6:];col=np.where(h_[:,None]<.5,a_+(b_-a_)*(h_[:,None]*2),b_+(c_-b_)*(h_[:,None]*2-1));pl[gy*8:gy*8+8,gx*16:gx*16+16]=col[:,None]
    M['grama']=dict(cor=(cv2.resize(enc(pl/NIV),None,fx=2,fy=2,interpolation=cv2.INTER_LINEAR)[...,::-1]*255).astype(np.uint8),rug=.95);uu=(lb%30+.5)/30;v0=(lb//30)/30.;vv=np.array([.86,.86,.5,.5,.14])/30.;U=np.stack([np.repeat(uu[:,None],5,1),v0[:,None]+vv[None]],-1)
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
            def luz_de(x):
                co=lin([int(x[12][i:i+2],16)/255. for i in (0,2,4)])
                if pend:return np.array([.55,.95,.45])*(.25+.5*rs.rand())
                ix=int(np.clip((x[0]/24+.5)*2048,0,2047));iy=int(np.clip(((x[2]+.4)/13.5+.5)*1152,0,1151));fl_=cv2.blur(CH[max(0,iy-12):iy+13,max(0,ix-12):ix+13],(25,25)).mean((0,1))[::-1];return (fl_*2.6+AMB*2*.55)*co*2.0+co*{'d_cogu':.62,'d_flor':.55,'d_folha':.30,'d_pedra':.16}.get(nm_,0.)
            TT=np.array([luz_de(x) for x in L],np.float32);K_=min(16,len(L));_,lt,ct=cv2.kmeans(TT,K_,None,(3,20,1e-4),3,cv2.KMEANS_PP_CENTERS);TOM=lt.ravel();c0=lin(tex('r_%s.png'%nm_,128)[...,::-1]/255.)
            c2=np.vstack([np.hstack([(enc(np.clip(c0*ct[min(y*4+x,K_-1)]/NIV,0,1))[...,::-1]*255).astype(np.uint8) for x in range(4)]) for y in range(4)])
            M[mt]=dict(cor=c2,rug=.75)
            br={'d_cogu':.18,'d_flor':.22}.get(nm_,0)
            if br:M[mt]['emi']=(c2*br).astype(np.uint8)
        por=60
        for a in range(0,len(L),por):
            G=[]
            for it_,t in enumerate(L[a:a+por]):
                O_,BX,BY,BZ=[np.array(t[i:i+3]) for i in (0,3,6,9)];R=np.stack([BX,BY,BZ],1);co=np.array([int(t[12][i:i+2],16) for i in (0,2,4)])/255.;co=np.clip(co*1.15,0,1) if not pend else np.full(3,.7+.3*rs.rand());vv=b['V']@R.T+O_;nv=b['N']@R.T;I=b['I']
                qd=TOM[a+it_];uq=np.clip(b['U'],.02,.98)*.25+np.array([.25*(qd%4),.25*(qd//4)]);g=dict(V=vv,N=nv,U=uq,I=I,K=np.ones_like(vv));G.append(g)
                if fo:G.append(dict(V=vv-nv/np.linalg.norm(nv,axis=1,keepdims=True)*.001,N=-nv,U=uq,I=I[:,::-1],K=g['K']*.8))
            P.append(('%s_%d'%(mt,a//por),junta(G),mt))
    return salva('chao',P,M)
KB=np.array([.010,.060,.075]) # o clarao da tela do jogo (BGR)
def clareia(c,k=1.):return (255-(255-c.astype(np.float32))*(1-KB*k)).clip(0,255).astype(np.uint8)
def pecas(): # tudo que fica parado na sala, cada peca com a textura que o shader do jogo pintou NELA
    P=[];M={}
    for i,q in enumerate(S['pecas']):
        n=q[0];m=limpa(le(n));O_,BX,BY,BZ=[np.array(q[k:k+3]) for k in (1,4,7,10)];R=np.stack([BX,BY,BZ],1);m['V']=m['V']@R.T+O_;m['N']=m['N']@R.T;k='q%02d'%i;M[k]=dict(cor=cozido('p%02d_%s'%(i,n),(1024 if q[3]>-6.5 else 512) if n in('s_arvore','o_portal') else 512),q=95);M[k]['cor']=clareia(M[k]['cor'],.35);P.append((k,m,k))
    for i,(n,x,z) in enumerate((('s_tronco',3.75,1.75),('o_caixote',-4.1,1.35),('o_caixote',-3.35,2.0),('o_caixote',4.3,-1.55))):m=limpa(le(n));m['V']=m['V']*.9+[x,0,z];k='b%02d'%i;M[k]=dict(cor=clareia(cozido('b%02d_%s'%(i,n),512),.6),q=95);P.append((k,m,k))
    return salva('pecas',P,M)
def chao2():
    P=[];M={}
    def placa(n,x0,z0,sx,sz,y=0.,t='piso'):
        c=clareia(cozido(n));ys=np.linspace(0,1,1152 if False else 1024)
        if y==0.: # sombra das caixas e do tronco
            pz,px=np.mgrid[0:1024,0:1024];px=px/1024*sx+x0;pz=pz/1024*sz+z0;f=np.ones((1024,1024))
            for o_ in S['obst']:rx,rz=(1.35,.62) if 'tronco' in o_[0] else (.78,.70);f*=1-.60*sm(1.35,.55,np.hypot((px-o_[1]-.08)/rx,(pz-o_[2]-.05)/rz))
            c=(enc(lin(c/255.)*f[...,None])*255).astype(np.uint8)
        N=6;V=[];U=[];I=[]
        for i in range(N+1):
            for j in range(N+1):V.append([x0+sx*i/N,y,z0+sz*j/N]);U.append([np.clip(i/N,.001,.999),np.clip(j/N,.001,.999)])
        for i in range(N):
            for j in range(N):a=i*(N+1)+j;I+=[[a,a+1,a+N+1],[a+N+1,a+1,a+N+2]]
        P.append((n.replace('piso','solo'),dict(V=np.array(V,float),N=np.tile([0.,1.,0.],(len(V),1)),U=np.array(U,float),I=np.array(I),K=np.ones((len(V),3))),n));M[n]=dict(cor=c,q=94)
    for a in (0,1):
        for b in (0,1):placa('piso%d%d'%(a,b),-12.+12*a,-7.15+6.75*b,12.,6.75)
    placa('piso_fora',-23.,-17.,46.,30.,-.02)
    # o circulo, fotografado sozinho e de perto: um disco calmo e outro aceso por cima, que pulsa
    def disco(n,c,y):
        V=[[0,y,0]];U=[[.5,.5]];I=[];R=2.9
        for a in range(5):
            for q in range(72):t=2*np.pi*q/72;r=R*(a+1)/5;V.append([np.cos(t)*r,y,np.sin(t)*r]);U.append([(np.cos(t)*r+3)/6,(np.sin(t)*r+3)/6])
        for q in range(72):
            p=(q+1)%72;I.append([0,1+p,1+q])
            for a in range(4):o=1+a*72;I+=[[o+q,o+p,o+72+q],[o+p,o+72+p,o+72+q]]
        P.append((n,dict(V=np.array(V,float),N=np.tile([0.,1.,0.],(len(V),1)),U=np.array(U),I=np.array(I),K=np.ones((len(V),3))),n));M[n]=dict(cor=c,q=96)
    ca,cb=[cozido('circulo_'+k).astype(np.float32)/255 for k in 'ab'];yy,xx=np.mgrid[0:1024,0:1024];dentro=sm(2.88,2.74,np.hypot(xx-512,yy-512)/1024*6)[...,None];fora=clareia(cozido('circulo_a')).astype(np.float32)/255
    calma=cb*dentro+fora*(1-dentro);acesa=np.clip(cb*1.13,0,1)*dentro+fora*(1-dentro) # a do meio, sem mexer; a acesa e so 13% mais clara
    disco('circulo',(calma*255).astype(np.uint8),.012);disco('circulo_luz',(acesa*255).astype(np.uint8),.022);cv2.imwrite('/tmp/circ.jpg',np.hstack([(x*255).astype(np.uint8) for x in (calma,acesa)]))
    # grama: os 13 mil fios da versao de celular, cada um com a cor que o shader deu
    J=json.load(open(AS+'grama.json'));T=np.array(J['L'],np.float64);g=J['g'];im=cv2.flip(cv2.imread(AS+'grama.png',-1),0);W=im.shape[0]/g;n_=len(T);cx=np.arange(n_)%g;cy=np.arange(n_)//g;R_=8;tx=np.zeros((g*R_,g*R_,3),np.uint8)
    for r in range(R_):
        v=.06+.88*(1-(r+.5)/R_)if False else .06+.88*np.clip((r-.5)/(R_-2),.02,.93);xx=((cx+.5)*W).astype(int);yy=((cy+(1-0)*v if False else cy+v)*W).astype(int);c=im[np.clip(yy,0,im.shape[0]-1),np.clip(xx,0,im.shape[1]-1)][:,:3]
        for k in range(R_):tx[cy*R_+r,cx*R_+k]=c
    tx=(acaba(tx[...,::-1]/255.)[...,::-1]*255).astype(np.uint8);z=np.zeros((1024,1024,3),np.uint8);z[:tx.shape[0],:tx.shape[1]]=tx;M['grama']=dict(cor=clareia(z))
    o=T[:,:3];X0,Z0,rr=S['X']+0.,S['Z']+0.,S['rr'];r=np.hypot(o[:,0],o[:,2]*1.08)+(ns(o[:,[0,2]]*2.)-.5)*.35;m=sm(rr-.02,rr+.35,r)*sm(.5,1.25,np.hypot(o[:,0],o[:,2]+Z0));bo=sm(X0-1.2,X0+1.4,np.abs(o[:,0]))+sm(-Z0+.6,-Z0-1.4,o[:,2])+sm(Z0,Z0+1.5,o[:,2])*.6;m=m*(1+1.4*np.minimum(1,bo));k=np.where(m>.06)[0]
    base=np.array([[-.5,0,0],[.5,0,0],[-.4,.5,.09],[.4,.5,.09],[0,1,.35]]);BX,BY,BZ=T[:,3:6],T[:,6:9],T[:,9:12];V=np.stack([o+BX*b[0]+BY*b[1]+BZ*b[2] for b in base],1);V[...,1]*=m[:,None];V[...,0]=o[:,None,0]+(V[...,0]-o[:,None,0])*np.minimum(1,m*3)[:,None]
    hh=np.array([0,0,.5,.5,1.]);u=(cx+.5)*R_/1024;vv=(cy[:,None]*R_+1.+(R_-2)*(HF(hh)))/1024;U=np.stack([np.repeat(u[:,None],5,1),vv],-1);tri=np.array([[0,1,2],[2,1,3],[2,3,4]]);qx=np.clip(((o[:,0]+11)/22*4).astype(int),0,3)
    for i in range(4):
        q=k[qx[k]==i];I=(np.arange(len(q))[:,None,None]*5+tri).reshape(-1,3);P.append(('grama%d'%i,dict(V=V[q].reshape(-1,3),N=np.tile([0,.8,.6],(len(q)*5,1)),U=U[q].reshape(-1,2),I=I,K=np.ones((len(q)*5,3))),'grama'))
    for n,msh in (('x_d_folha','d_folha'),('x_d_flor','d_flor'),('x_d_cogu','d_cogu'),('x_d_pedra','d_pedra'),('x_d_folha_cipo','d_folha')):
        J=json.load(open(AS+n+'.json'));g=J['g'];M[n]=dict(cor=clareia(cozido(n),.8),q=95);b=le(msh);por=60
        for a in range(0,len(J['L']),por):
            G=[]
            for it,t in enumerate(J['L'][a:a+por]):
                it+=a;R=np.stack([t[3:6],t[6:9],t[9:12]],1);vv=b['V']@R.T+np.array(t[:3]);nv=b['N']@R.T;ce=np.array([it%g,it//g]);uq=(ce+.06+np.clip(b['U'],0,1)*.88)/g;G.append(dict(V=vv,N=nv,U=uq,I=b['I'],K=np.ones_like(vv)))
                if 'folha' in n:G.append(dict(V=vv-nv/np.linalg.norm(nv,axis=1,keepdims=True)*.001,N=-nv,U=uq,I=b['I'][:,::-1],K=np.ones_like(vv)))
            P.append(('%s_%d'%(n[2:],a//por),junta(G),n))
    return salva('chao',P,M)
def solto(): # o que se mexe: moeda, coracao, risco do golpe
    P=[];M={}
    for n in ('moeda','coracao'):m,d=velho(n,256);P.append((n,m,n));M[n]=dict(cor=d['cor'])
    return P,M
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
    for n,f in dict(objetos=objetos,bichos=bichos,chao=chao2,pecas=pecas).items():
        if len(sys.argv)<2 or n in sys.argv:man[n]=f();print(n,sum(x['tri'] for x in man[n].values()),os.path.getsize(O+n+'.glb')//1024,'KB',{a:b['tri'] for a,b in man[n].items()})
    imagens();json.dump(man,open(O+'mapa.json','w'))
