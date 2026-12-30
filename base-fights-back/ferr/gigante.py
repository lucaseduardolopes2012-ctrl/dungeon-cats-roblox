# o gigante: uma base de madeira que levantou. Frente = -Y, altura = Z, ~11,5 m
from forma import *
def juntas(): return dict(quadril=(0,0,4.3),torso=(0,0,4.9),cabeca=(0,-.15,8.55),boca=(0,-1.35,8.95),bracoE=(2.75,0,7.55),anteE=(3.55,-.05,5.45),maoE=(3.72,-.45,3.55),bracoD=(-2.75,0,7.55),anteD=(-3.55,-.05,5.45),maoD=(-3.72,-.45,3.55),coxaE=(1.15,0,4.1),canelaE=(1.35,-.1,2.55),peE=(1.42,0,.85),coxaD=(-1.15,0,4.1),canelaD=(-1.35,-.1,2.55),peD=(-1.42,0,.85))
J={k:np.array(v,float) for k,v in juntas().items()}
P={}
def nova(n): P[n]=Peca(n);return P[n]
def prego(p,c,nor=(0,-1,0),r=.05): bola(p,c,(r,r,r),'ferro',n=1)
def tabuas(p,c,Rm,larg,alt,n,esp=.12,mat='tabua',rug=.015,irr=.12,pr=True): # painel de tabuas em pe
    w=larg/n
    for i in range(n):
        x=-larg/2+w*(i+.5);h=alt*R.uniform(1-irr,1);q=np.asarray(c,float)+Rm@V3(x,R.uniform(-.02,.02),R.uniform(-.5,.5)*(alt-h));M=Rm@eul(0,R.uniform(-1.5,1.5),0);caixa(p,q,(w*.94,esp,h),mat,M,.03,rug)
        if pr:
            for s in (-.36,.36):prego(p,q+M@V3(0,-esp/2-.01,h*s),r=.04)
# ---------------- TORSO: palicada em barril, fornalha no peito, varanda nas costas
def torso():
    p=nova('torso');n=21
    perf=lambda z:np.interp(z,[4.7,5.3,6.2,7.2,7.9,8.35],[1.32,1.55,1.98,2.32,2.22,1.8])
    for i in range(n):
        a=2*np.pi*(i+.5)/n;fr=abs(((a-1.5*np.pi+np.pi)%(2*np.pi))-np.pi)
        z0=4.72+R.uniform(-.12,.12);z1=8.28+R.uniform(-.2,.32);zs=np.linspace(z0,z1,5)
        if fr<.42:zs=np.linspace(z0,5.75,3)
        pts=[V3(math.cos(a)*perf(z),math.sin(a)*perf(z)*.76,z) for z in zs]
        rr=[.27*perf(z)/2.0+.045 for z in zs];tubo(p,pts,rr,'tora','corte',seg=11,n=8 if fr>=.42 else 4,rug=.035,bisel=.22)
        if fr<.42:
            zs=np.linspace(7.45,z1,3);tubo(p,[V3(math.cos(a)*perf(z),math.sin(a)*perf(z)*.76,z) for z in zs],[.27*perf(z)/2.0+.045 for z in zs],'tora','corte',seg=11,n=4,rug=.035,bisel=.22)
    torno(p,(0,0,0),[(1.0,4.75),(1.5,5.5),(2.0,6.9),(1.95,7.9),(1.3,8.3),(.001,8.4)],'escuro',np.diag([1,.72,1.]),18)
    for z,l in ((5.12,.2),(7.98,.2)):cinta(p,(0,0,z),perf(z)+.27,perf(z)*.76+.27,l,seg=34,pregos=14,Rm=eul(R.uniform(-2,2),R.uniform(-2,2)))
    corda(p,(0,0,5.62),perf(5.62)+.27,perf(5.62)*.76+.27,.075,3)
    # fornalha (coracao)
    f=V3(0,-1.72,6.6);Rf=eul(90);torno(p,f+V3(0,.0,0),[(.95,-.35),(1.05,.0),(1.05,.16),(.98,.24),(.80,.24),(.74,.16),(.74,-.3)],'ferro',Rf,28)
    for i in range(12):a=2*np.pi*i/12;bola(p,f+V3(math.cos(a)*.92,-.25,math.sin(a)*.92),(.065,)*3,'cobre',n=1)
    torno(p,f,[(.001,-.22),(.4,-.2),(.76,-.22)],'fogo',Rf,20)
    for i in range(6):a=i*1.05+.2;bola(p,f+V3(math.cos(a)*.42,.05,math.sin(a)*.3-.28),(.2,.13,.17),'brasa',eul(i*40,i*25),n=1,rug=.15)
    for x in (-.42,0,.42):h=(.74**2-x*x)**.5;tubo(p,[f+V3(x,-.16,-h),f+V3(x,-.24,0),f+V3(x,-.16,h)],.05,'ferro',seg=6,n=5,fecha=False,rug=0)
    tubo(p,[f+V3(-.74,-.2,0),f+V3(0,-.29,0),f+V3(.74,-.2,0)],.05,'ferro',seg=6,n=6,fecha=False,rug=0)
    # pedras em volta da fornalha
    for i in range(15):
        a=2*np.pi*i/15+R.uniform(-.05,.05);r=1.27+R.uniform(-.03,.05);pedra(p,f+V3(math.cos(a)*r,.02+.16*abs(math.cos(a))-.05*max(math.sin(a),0),math.sin(a)*r),(.27*R.uniform(.9,1.15),.25,.24*R.uniform(.9,1.15)),'pedra',eul(0,-math.degrees(a),0),n=2,cortes=8)
    # remendos de tabua
    for c,ang,w in (((-1.36,-1.32,5.95),(0,24,-38),1.25),((1.42,-1.30,7.5),(0,-14,38),1.15),((1.22,-1.23,5.72),(0,-32,34),1.15)):
        M=eul(*ang);caixa(p,c,(w,.12,.3),'tabua',M,.035,.02);[prego(p,np.array(c)+M@V3(s*w*.41,-.08,o)) for s in (-1,1) for o in (-.07,.07)]
    # ombreiras: discos de tabua com guarda-corpo; torre pequena no ombro direito (-x)
    for s in (-1,1):
        o=V3(s*2.05,0,8.18);M=eul(0,s*13)
        for i in range(6):w=.29;x=(i-2.5)*w;l=2*(1.08**2-min(abs(x)+.05,1)**2)**.5;caixa(p,o+M@V3(x,0,0),(w*.95,l,.14),'tabua',M,.03,.012)
        cinta(p,o-M@V3(0,0,.04),1.0,1.05,.1,Rm=M,seg=22,pregos=8,esp=.05)
        if s>0:
            pts=[]
            for i in range(9):
                a=-2.3+i*.575;q=o+M@V3(math.cos(a)*.95,math.sin(a)*.98,.05);tubo(p,[q,q+M@V3(0,0,.55)],[.07,.06],'galho','corte',seg=7,n=3);pts.append(q+M@V3(0,0,.5))
            tubo(p,pts,.055,'galho',seg=6,n=20)
            caixa(p,o+M@V3(.25,.42,.33),(.5,.5,.5),'tabua',M@eul(0,0,20),.04);barril(p,o+M@V3(.3,-.42,.07),.27,.62,M)
        else: # torrinha com janela e telhado
            t=o+M@V3(-.05,.05,.06);M2=eul(0,-5)
            for i in range(11):a=2*np.pi*i/11;tubo(p,[t+M2@V3(math.cos(a)*.62,math.sin(a)*.62,0),t+M2@V3(math.cos(a)*.6,math.sin(a)*.6,1.25)],.185,'tora','corte',seg=8,n=4)
            cinta(p,t+M2@V3(0,0,.95),.77,.77,.12,Rm=M2,seg=22,pregos=8,esp=.04)
            for a in (-90,90):
                d=eul(0,0,a);torno(p,t+M2@V3(math.cos(math.radians(a))*.74,math.sin(math.radians(a))*.74,.55),[(.001,.06),(.21,.06),(.21,.12),(.30,.12),(.30,-.1)],'moldura',M2@eul(0,0,a+90)@eul(90),14);torno(p,t+M2@V3(math.cos(math.radians(a))*.75,math.sin(math.radians(a))*.75,.55),[(.001,.075),(.2,.075)],'luz',M2@eul(0,0,a+90)@eul(90),12)
            cone(p,t+M2@V3(0,0,1.18),1.02,1.25,M2,5,15)
            bandeira(p,t+M2@V3(0,0,2.35),.9,.62)
    # costas: varanda, porta acesa, escada, barris
    b=V3(0,1.98,6.05)
    for i in range(7):caixa(p,b+V3((i-3)*.33,.22,0),(.31,.95,.12),'tabua',eul(0,0,R.uniform(-1.5,1.5)),.03,.012)
    for s in (-1,1):tubo(p,[b+V3(s*.95,.45,-.05),b+V3(s*.8,-.35,-.95)],.09,'galho','corte',seg=8,n=4);tubo(p,[b+V3(s*1.1,.62,-.1),b+V3(s*1.1,.62,.85)],.08,'galho','corte',seg=8,n=4)
    for z in (.4,.78):tubo(p,[b+V3(-1.12,.62,z),b+V3(0,.65,z-.03),b+V3(1.12,.62,z)],.055,'galho','corte',seg=7,n=6)
    for x in (-.7,-.35,.35,.7):tubo(p,[b+V3(x,.62,.02),b+V3(x,.62,.78)],.04,'galho',seg=6,n=2)
    pt=V3(0,1.93,6.85);tabuas(p,pt+V3(0,.06,0),eul(0,0,180),.86,1.45,4,.1);
    for s in (-1,1):caixa(p,pt+V3(s*.52,.05,0),(.17,.25,1.62),'moldura',None,.04,.01)
    caixa(p,pt+V3(0,.06,.86),(1.35,.32,.2),'moldura',None,.05,.015);torno(p,pt+V3(0,.13,.33),[(.001,.02),(.17,.02),(.17,.07),(.24,.07),(.24,-.06)],'moldura',eul(-90),12);torno(p,pt+V3(0,.14,.33),[(.001,.04),(.165,.04)],'luz',eul(-90),12);bola(p,pt+V3(.28,.16,-.1),(.055,)*3,'cobre',n=1)
    lanterna(p,pt+V3(.88,.34,.75),.5);tubo(p,[pt+V3(.86,-.1,.7),pt+V3(.88,.2,.86),pt+V3(.88,.34,.77)],.035,'ferro',seg=5,n=6)
    barril(p,b+V3(-.78,.22,.06),.24,.56,eul());escada(p,V3(.55,2.55,5.95),V3(.62,2.25,4.35),.5,6)
    # manto vermelho no pescoco e musgo
    pano(p)
    for a in (.4,2.2,2.9,3.8,5.6):
        z=8.22;tufo(p,(math.cos(a)*perf(8)*.9,math.sin(a)*perf(8)*.7,z),.3,n=9,alt=.34)
    cogu(p,(1.95,-1.12,5.55),.34,(.7,-.6,.4));cogu(p,(2.12,-.95,5.75),.24,(.8,-.4,.5));cogu(p,(-2.15,.75,6.4),.36,(-.8,.4,.4))
def barril(p,c,r,h,M):
    torno(p,c,[(.001,.02),(r*.84,.02),(r*.86,0),(r*1.,h*.3),(r*1.03,h*.5),(r*1.,h*.7),(r*.86,h),(r*.78,h),(r*.77,h-.05),(.001,h-.05)],'tabua',M,14)
    for z in (.18,.82):cinta(p,np.asarray(c,float)+M@V3(0,0,h*z),r*.95,r*.95,h*.1,Rm=M,seg=14,esp=.025,pregos=0)
def escada(p,a,b,w,n):
    a,b=np.asarray(a,float),np.asarray(b,float)
    for s in (-1,1):tubo(p,[a+V3(s*w/2,0,0),(a+b)/2+V3(s*w/2,.03,0),b+V3(s*w/2,0,0)],.05,'galho','corte',seg=7,n=6)
    for i in range(n):q=a+(b-a)*(i+.5)/n;tubo(p,[q-V3(w/2+.08,0,0),q+V3(w/2+.08,0,R.uniform(-.03,.03))],.042,'galho','corte',seg=6,n=2)
def telha(p,c,M,w,l,mat='telha'):
    k=[(-.5,-.02),(.5,.0),(.5,.62),(.40,.86),(.16,1.),(-.14,.99),(-.38,.88),(-.5,.64)];placa(p,[(x*w*R.uniform(.96,1.),y*l*R.uniform(.96,1.04)) for x,y in k],.085,c,M@eul(R.uniform(-3,3),R.uniform(-2,2),R.uniform(-3,3)),mat,.03)
def cone(p,c,r,h,M,lin,n0): # telhado redondo de telhas, pontas para baixo
    c=np.asarray(c,float);pf=lambda f:(r*(1-f)**1.15+.02,h*f);torno(p,c,[(pf(f)[0]*.9,pf(f)[1]) for f in (0,.25,.5,.75,1)],'escuro',M,14)
    for l in range(lin):
        f0=l/lin*.94;f1=min(f0+1.55/lin,1);(r0,z0),(r1,z1)=pf(f0),pf(f1);n=max(5,int(n0*(1-f0*.78)))
        for i in range(n):
            a=2*np.pi*(i+(l%2)*.5)/n;d=V3(math.cos(a),math.sin(a),0);A=d*r1+V3(0,0,z1);B=d*(r0+.06)+V3(0,0,z0-.05);yd=nz(B-A);nor=nz(d*(z1-z0)+V3(0,0,r0-r1));Q=np.stack([nz(np.cross(yd,nor)),yd,nor],1)
            telha(p,c+M@(A+nor*.05),M@Q@eul(4),2*np.pi*r0/n*1.02+.02,np.linalg.norm(B-A))
    bola(p,c+M@V3(0,0,h*1.02),(.1,.1,.14),'cobre',M,1)
def bandeira(p,c,h,w):
    c=np.asarray(c,float);tubo(p,[c,c+V3(0,0,h)],[.04,.03],'galho',seg=6,n=3);bola(p,c+V3(0,0,h),(.06,)*3,'cobre',n=1);V=[];G=[];F=[];nx,ny=9,4
    for i in range(nx):
        for j in range(ny):u,v=i/(nx-1),j/(ny-1);V.append(c+V3(u*w*.25,u*w,h*.96-v*.42*(1-u*.35)-u*.06)+V3(math.sin(u*7+v)*.07*u,0,math.sin(u*6)*.03));G.append([u*w,v*.4,0])
    for i in range(nx-1):
        for j in range(ny-1):a=i*ny+j;F.append([a,a+1,a+ny+1,a+ny])
    p.add(V,F+[f[::-1] for f in F] if False else F,'pano',G)
def pano(p): # cachecol/manto do gigante
    n=44;V=[];G=[];F=[];k=9;f=R.uniform(0,6,5)
    for i in range(n):
        a=2*np.pi*i/n;d=.5+.5*math.cos(a+np.pi/2)
        for j in range(k):
            q=2*np.pi*j/k;w=.1*math.sin(a*9+q*2+f[0])+.06*math.sin(a*5-q+f[1]);r=.34+w*.55
            V.append(V3(math.cos(a)*(2.12+math.cos(q)*r),math.sin(a)*(1.78+math.cos(q)*r)-.05,8.40-.42*d+math.sin(q)*r*.85));G.append([a*1.7,q*.34,0])
    for i in range(n):
        for j in range(k):A,B=i*k+j,i*k+(j+1)%k;C,D=((i+1)%n)*k+j,((i+1)%n)*k+(j+1)%k;F.append([A,C,D,B])
    p.add(V,F,'pano',G)
    bola(p,(1.2,-1.78,7.98),(.36,.3,.33),'pano',eul(0,20),2,.08)
    for x0,l,w,dx in ((1.28,2.3,.62,.35),(1.05,1.6,.5,.02)):
        V=[];G=[];F=[];nx,ny=6,11
        for j in range(ny):
            v=j/(ny-1)
            for i in range(nx):
                u=i/(nx-1)-.5;ww=w*(.55+.55*v);z=7.9-l*v-(.09 if (i%2 and j==ny-1) else 0);V.append(V3(x0+u*ww+dx*v,-1.98-.30*math.sin(min(v*1.6,1)*1.57)*(1-.7*max(v-.5,0))+.07*math.sin(u*13+v*3+x0*5)-.03*math.sin(v*9),z));G.append([u*w,v*l,0])
        for j in range(ny-1):
            for i in range(nx-1):a=j*nx+i;F.append([a,a+nx,a+nx+1,a+1])
        o=np.array(V)+V3(0,.07,0);m=len(V);bo=[(i,i+1) for i in range(nx-1)]+[(j*nx+nx-1,j*nx+2*nx-1) for j in range(ny-1)]+[((ny-1)*nx+i+1,(ny-1)*nx+i) for i in range(nx-1)[::-1]]+[((j+1)*nx,j*nx) for j in range(ny-1)[::-1]]
        p.add(np.vstack([V,o]),F+[[x+m for x in f[::-1]] for f in F]+[[a,b,b+m,a+m] for a,b in bo],'pano',G+G)
# ---------------- CABECA: cabana de toras; janelas = olhos, porta = boca, telhado = cabelo
def cabeca():
    p=nova('cabeca');z0=8.62;L,D=1.72,1.32;r=.215;n=5;c0=V3(0,-.12,0)
    for k in range(n): # toras deitadas, cruzadas nas quinas
        z=z0+k*r*1.83
        for s in (-1,1):
            if s<0 and k<2: # frente: vao da boca
                for t in (-1,1):tubo(p,[c0+V3(t*(L+.34+R.uniform(-.06,.08)),-D,z),c0+V3(t*1.02,-D,z)],r,'tora','corte',seg=12,n=4,rug=.03)
            else:tubo(p,[c0+V3(-L-.36+R.uniform(-.08,.08),s*D,z),c0+V3(L+.36+R.uniform(-.08,.08),s*D,z)],r*R.uniform(.95,1.05),'tora','corte',seg=12,n=8,rug=.03)
            tubo(p,[c0+V3(s*L,-D-.36+R.uniform(-.08,.08),z+r*.9),c0+V3(s*L,D+.36+R.uniform(-.08,.08),z+r*.9)],r*R.uniform(.95,1.05),'tora','corte',seg=12,n=7,rug=.03)
    caixa(p,c0+V3(0,.1,9.5),(3.1,2.2,1.9),'escuro',None,.1)
    zt=z0+n*r*1.83-.05;H=1.62 # empenas (triangulos) de tabua
    for s in (-1,1):
        for i in range(11):
            x=(i-5)*.325;h=H*(1-abs(x)/2.12)-.05;M=eul(0,0,0 if s<0 else 180);q=c0+V3(x,s*(D-.02),zt+h/2-.1);caixa(p,q,(.31,.14,h+.2),'tabua',M,.03,.012);prego(p,q+M@V3(0,-.09,-h/2+.12),r=.04)
        caixa(p,c0+V3(0,s*(D+.08),zt-.04),(3.7,.2,.22),'moldura',None,.05,.012)
    # telhado em duas aguas com beiral curvo
    prof=lambda u:V3(u*2.62,0,zt+H*1.08*(1-u)**1.0-.02-.10*math.sin(u*np.pi)+.24*max(u-.72,0)/.28*max(u-.72,0)/.28)
    for s in (-1,1):
        us=np.linspace(0,1,9)
        for a,b in zip(us[:-1],us[1:]):
            A,B=prof(a),prof(b);A[0]*=s;B[0]*=s;an=math.degrees(math.atan2(B[2]-A[2],(B[0]-A[0])));caixa(p,c0+(A+B)/2+V3(0,0,-.07),(np.linalg.norm(B-A)+.05,3.72,.1),'escuro',eul(0,-an),.03,meio=False)
        nl=8
        for l in range(nl):
            u=1-l/nl*.99;A,B=prof(min(u,1)),prof(max(u-.13,0));A[0]*=s;B[0]*=s;up=nz(B-A);nor=nz(np.cross(V3(0,1,0),up));nor=nor if nor[2]>0 else -nor
            nc=9
            for i in range(nc+(l%2)):
                y=-1.93+3.86*(i+.5-(l%2)*.5)/nc;y=min(max(y,-1.88),1.88);yd=-up;xd=np.cross(yd,nor);M=np.stack([xd,yd,nor],1);telha(p,c0+B+V3(0,y,0)+up*.16+nor*(.045+.02*R.rand()),M@eul(5),.45,.62)
    for i in range(8):y=-1.9+3.8*(i+.5)/8;M=eul(0,0,90)@eul(R.uniform(-3,3));tubo(p,[c0+V3(0,y-.27,zt+H*1.08+.02),c0+V3(0,y+.27,zt+H*1.08+.05)],[.15,.175],'telha',seg=10,n=3,rug=.02,bisel=.1)
    for s in (-1,1): # tabua de beiral (sobrancelha do telhado)
        for f in (-1,1):
            pts=[prof(u)*V3(s,1,1)+V3(0,f*1.92,-.12) for u in np.linspace(0,1.03,8)];tubo(p,[c0+q for q in pts],.105,'moldura','corte',seg=7,n=12,rug=.02)
    # olhos: janelas redondas acesas com moldura grossa e pala (sobrancelha) de tabua
    for s in (-1,1):
        o=c0+V3(s*.80,-D-.2,9.93);M=eul(90)
        torno(p,o,[(.001,.0),(.42,.0)],'olho',M,24);torno(p,o,[(.40,-.05),(.40,.10),(.45,.15),(.55,.15),(.60,.09),(.60,-.2)],'moldura',M,24)
        caixa(p,o+V3(0,-.05,0),(.07,.07,.82),'ferro',eul(0,s*4),.02,meio=False);caixa(p,o+V3(0,-.05,0),(.82,.07,.07),'ferro',eul(0,s*4),.02,meio=False)
        for i in range(8):a=i*np.pi/4+.39;bola(p,o+V3(math.cos(a)*.505,-.15,math.sin(a)*.505),(.042,)*3,'cobre',n=1)
        caixa(p,o+V3(s*.02,-.26,.50),(1.24,.30,.2),'tabua',eul(-14,-s*17,0),.05,.03);[prego(p,o+V3(s*.02,-.43,.50)+eul(0,-s*17)@V3(q,0,0),r=.045) for q in (-.48,.48)]
    # nariz: viga; janela redonda da empena
    tubo(p,[c0+V3(0,-D+.1,9.42),c0+V3(0,-D-.62,9.36)],[.2,.23],'tora','corte',seg=12,n=5);anel(p,c0+V3(0,-D-.45,9.375),.235,.235,.045,'ferro',eul(90),16,5)
    o=c0+V3(0,-D-.11,zt+.62);torno(p,o,[(.001,0),(.2,0)],'luz',eul(90),16);torno(p,o,[(.19,-.03),(.19,.06),(.29,.06),(.31,-.05)],'moldura',eul(90),16)
    # boca por dentro: fogo; dentes de cima
    caixa(p,c0+V3(0,-D+.45,8.86),(1.95,.12,.8),'fogo',None,.03,meio=False)
    for s in (-1,1):caixa(p,c0+V3(s*1.05,-D-.05,8.83),(.16,.5,.95),'moldura',None,.04,.01)
    for i in range(6):x=(i-2.5)*.31;h=.27+.07*(i in (1,4));tubo(p,[c0+V3(x,-D-.13,9.20),c0+V3(x,-D-.17,9.18-h)],[.135,.03],'osso',seg=7,n=4,rug=.04)
    # chamine de pedra, cata-vento, lanternas de brinco
    ch=c0+V3(1.12,.55,zt+.4)
    for k in range(6):
        for i in range(5):a=2*np.pi*(i+(k%2)*.5)/5;pedra(p,ch+V3(math.cos(a)*.26,math.sin(a)*.26,k*.27),(.22,.2,.155),'pedra',eul(0,0,math.degrees(a)),n=2,cortes=8)
    anel(p,ch+V3(0,0,1.52),.36,.36,.1,'pedra',None,14,6);torno(p,ch+V3(0,0,1.42),[(.001,0),(.3,0)],'fogo',None,10)
    for s in (-1,1):q=c0+V3(s*2.5,-1.55,zt+.1);tubo(p,[q,q+V3(0,0,-.22)],.02,'ferro',seg=5,n=2);lanterna(p,q+V3(0,0,-.2),.66)
    cv=c0+V3(0,1.2,zt+H*1.08);tubo(p,[cv,cv+V3(0,0,1.0)],.035,'ferro',seg=6,n=3);tubo(p,[cv+V3(0,-.5,.72),cv+V3(0,.45,.72)],.03,'cobre',seg=6,n=3);placa(p,[(-.0,-.16),(.3,0),(0,.16)],.05,cv+V3(0,-.42,.72),np.stack([V3(0,-1,0),V3(0,0,1),V3(-1,0,0)],1),'cobre',.01)
    placa(p,[(0,-.18),(.32,-.22),(.24,0),(.32,.22),(0,.18)],.05,cv+V3(0,.35,.72),np.stack([V3(0,1,0),V3(0,0,1),V3(1,0,0)],1),'cobre',.01);bola(p,cv+V3(0,0,1.02),(.08,)*3,'cobre',n=1)
    # costas da cabeca: janela acesa com floreira
    o=c0+V3(0,D+.2,9.75);caixa(p,o,(.92,.06,.92),'luz',None,.02,meio=False)
    for s in (-1,1):caixa(p,o+V3(s*.52,.03,0),(.15,.18,1.16),'moldura',None,.04);caixa(p,o+V3(0,.03,s*.52),(1.2,.18,.15),'moldura',None,.04);tabuas(p,o+V3(s*.92,.05,0),eul(0,0,180+s*8),.56,1.1,2,.08)
    caixa(p,o+V3(0,.05,0),(.06,.08,.92),'moldura',None,.02,meio=False);caixa(p,o+V3(0,.05,0),(.92,.08,.06),'moldura',None,.02,meio=False)
    caixa(p,o+V3(0,.24,-.72),(1.25,.34,.26),'tabua',None,.04,.01);tufo(p,o+V3(-.3,.26,-.6),.22,n=12,alt=.32);tufo(p,o+V3(.3,.26,-.6),.22,n=12,alt=.32)
    for x in (-.42,-.1,.2,.45):
        q=o+V3(x,.3,-.32+R.uniform(-.05,.08));[bola(p,q+V3(math.cos(a)*.075,.02,math.sin(a)*.075),(.055,.03,.055),'flor',n=1) for a in np.arange(5)*1.257];bola(p,q+V3(0,.04,0),(.04,)*3,'creme',n=1)
    # musgo no telhado
    for _ in range(9):s=R.choice([-1,1]);u=R.uniform(.25,.9);q=prof(u)*V3(s,1,1)+V3(0,R.uniform(-1.6,1.7),.07);tufo(p,c0+q,.22,n=7,alt=.24,nor=(s*.5,0,.85))
    cogu(p,c0+prof(.55)*V3(-1,1,1)+V3(0,-.9,.06),.42,(-.4,0,.9));cogu(p,c0+prof(.62)*V3(-1,1,1)+V3(0,-.62,.06),.28,(-.5,0,.85))
    p=nova('boca');c=c0+V3(0,-D-.1,0) # queixo: porta de tabuas que abre para baixo
    tabuas(p,c+V3(0,-.02,8.62),eul(6),1.86,.5,6,.2,irr=.05);caixa(p,c+V3(0,-.12,8.42),(2.0,.2,.2),'ferro',None,.05)
    for i in range(5):x=(i-2)*.33;tubo(p,[c+V3(x,-.03,8.82),c+V3(x,-.02,9.05+.05*(i%2))],[.125,.03],'osso',seg=7,n=4,rug=.04)
    caixa(p,c+V3(0,.32,8.45),(1.9,.75,.14),'tabua',None,.04);anel(p,c+V3(0,-.27,8.52),.12,.12,.035,'cobre',eul(80),14,5)
# ---------------- BRACOS
def feixe(p,a,b,ra,rb,n,rt,nuc=True):
    a,b=np.asarray(a,float),np.asarray(b,float);B=base(b-a,(0,1,0))
    if nuc:tubo(p,[a,b],[ra*.8,rb*.8],'escuro',seg=9,n=3,rug=0)
    for i in range(n):
        an=2*np.pi*i/n+R.uniform(-.06,.06);d=B@V3(math.cos(an),math.sin(an),0);u=nz(b-a);e0,e1=R.uniform(-.13,.1),R.uniform(-.1,.13)
        tubo(p,[a+d*ra+u*e0,(a+b)/2+d*(ra+rb)*.54,b+d*rb+u*e1],[rt,rt*1.07,rt*rb/ra*.98],'tora','corte',seg=10,n=7,rug=.04,bisel=.22)
    return B
def braco(l,s):
    a,b=J['braco'+l],J['ante'+l];p=nova('braco'+l);bola(p,a,(.66,.66,.66),'tora',n=3,rug=.02);cinta(p,a,.63,.63,.17,Rm=eul(0,s*62),seg=26,pregos=10,esp=.05)
    u=nz(b-a);B=feixe(p,a+u*.42,b-u*.32,.43,.38,7,.235);corda(p,a+u*1.05,.665,.665,.072,3,B,seg=24)
    # ombreira: telhas em camadas
    for k in range(3):
        for i in range(6-k%2):
            f=(i-(5-k%2)/2)*.36;A=eul(0,0,math.degrees(f)*1.0)@eul(0,0,0);el=.95-k*.42;d=V3(s*math.cos(f)*math.cos(el),math.sin(f)*1.05*math.cos(el),math.sin(el));q=a+d*(.80+.05*(2-k));dn=nz(V3(s*math.cos(f)*math.sin(el),math.sin(f)*math.sin(el),-math.cos(el)));M=np.stack([np.cross(dn,d),dn,d],1);telha(p,q-dn*.18,M@eul(8),.42,.66)
    tufo(p,a+V3(-s*.1,0,.62),.3,n=12,alt=.3)
    # antebraco
    p=nova('ante'+l);c=J['mao'+l];u=nz(c-b);torno(p,b,[(.001,-.5),(.42,-.5),(.5,-.44),(.5,.44),(.42,.5),(.001,.5)],'madeirac',eul(0,90),18);[torno(p,b,[(.001,q*.54),(.2,q*.54),(.25,q*.48)][::q],'cobre',eul(0,90),10) for q in (-1,1)]
    B=feixe(p,b+u*.38,c-u*.28,.44,.58,8,.25);cinta(p,c-u*.55,.79,.79,.24,Rm=B,seg=30,pregos=11);corda(p,b+u*.85,.735,.735,.07,3,B,seg=26)
    if l=='E': # porta-escudo por fora do antebraco
        o=(b+c)/2+V3(s*.80,-.72,-.1);M=eul(0,0,s*38);n0=p.n;k0=len(p.V);tabuas(p,o,M,1.75,2.75,6,.17,irr=.07)
        Q=lambda x,y,z:o+M@V3(x,y,z)
        for z in (-.82,.82):caixa(p,Q(0,-.13,z),(1.86,.09,.24),'ferro',M,.03);[bola(p,Q(y,-.19,z),(.07,)*3,'cobre',n=1) for y in (-.75,-.25,.25,.75)]
        torno(p,Q(0,-.1,0),[(.62,-.05),(.62,.07),(.55,.12),(.46,.12),(.40,.2),(.2,.32),(.001,.35)],'ferro',M@eul(90),22);[bola(p,Q(math.cos(a)*.52,-.23,math.sin(a)*.52),(.055,)*3,'cobre',n=1) for a in np.arange(8)*np.pi/4]
        for y in (-.93,.93):caixa(p,Q(y,0,0),(.15,.26,2.85),'moldura',M,.04,.012)
        for z in (-1.4,1.4):caixa(p,Q(0,0,z),(1.95,.27,.16),'moldura',M,.04,.012)
        cogu(p,Q(.5,0,1.46),.36);cogu(p,Q(.75,.02,1.46),.24);tufo(p,Q(-.4,0,1.46),.35,n=14,alt=.28);tubo(p,[Q(-.5,.1,0),Q(0,.5,0),Q(.5,.1,0)],.1,'corda',seg=7,n=8)
    else: # brace de pedra amarrado
        for i in range(6):a=2*np.pi*i/6;pedra(p,b+u*1.33+B@V3(math.cos(a)*.7,math.sin(a)*.7,0),(.27,.36,.33),'pedra',B@eul(0,0,math.degrees(a)),n=2,cortes=9)
        lanterna(p,b+V3(0,.92,-.3),.5);tubo(p,[b+V3(0,.55,-.2),b+V3(0,.92,-.22)],.03,'ferro',seg=5,n=2)
def dedo(p,o,M,s,k,mat):
    for i,(q,t) in enumerate(k):
        if mat=='pedra':pedra(p,o+M@np.array(q,float),t,'pedra',M@eul(R.uniform(-6,6),R.uniform(-6,6),R.uniform(-6,6)),n=2,cortes=9,prof=.74)
        else:caixa(p,o+M@np.array(q,float),np.array(t)*2,'madeirac',M@eul(R.uniform(-3,3),R.uniform(-3,3),R.uniform(-3,3)),.09,.02)
def mao(l,s):
    p=nova('mao'+l);o=J['mao'+l]+V3(0,-.05,-.75);mt='pedra' if l=='D' else 'mad'
    if mt=='pedra':
        pedra(p,o+V3(0,.1,.1),(.85,.86,.82),'pedra',n=3,cortes=16,prof=.8);k=1.
        corda(p,J['mao'+l]+V3(0,0,-.12),.66,.66,.08,2)
        anel(p,o+V3(0,.14,.05),.9,.92,.085,'ferro',eul(12,0,0),30,6)
    else:
        caixa(p,o+V3(0,.12,.1),(1.45,1.5,1.4),'madeirac',None,.2,.03)
        for q in (-.36,.36):cinta4(p,o+V3(0,.12,.1+q),.76,.79)
        torno(p,J['mao'+l],[(.6,-.2),(.68,-.1),(.68,.12),(.6,.2)],'ferro',None,22)
    g=.88 if mt=='pedra' else .8
    for i in range(4): # quatro dedos dobrados para a frente/baixo
        x=(i-1.5)*.44;f=1-.06*abs(i-1.3);dedo(p,o,np.eye(3),s,[((x,-.72,.30),(.225*g/.8,.33*f,.27)),((x,-1.0,-.12),(.215*g/.8,.24*f,.33)),((x,-.70,-.52),(.21*g/.8,.33*f,.22))],mt)
    dedo(p,o+V3(-s*.72,-.38,.02),eul(0,0,s*18),s,[((0,.05,.1),(.27,.4,.27)),((-s*-.12,-.45,-.08),(.24,.34,.25))],mt)
    if mt=='pedra':
        for q in ((.2,.35,.8),(-.35,.2,.78),(.45,-.6,.55)):tufo(p,o+V3(*q),.2,n=9,alt=.24)
        for q,d in (((.62,.35,.45),(.7,.3,.5)),((-.5,.62,.2),(-.4,.8,.3))):[cristal(p,o+V3(*q),nz(np.array(d)+R.normal(size=3)*.35),R.uniform(.28,.5)) for _ in range(4)]
def cinta4(p,c,x,y): # cinta em volta de caixa
    for s in (-1,1):caixa(p,c+V3(s*x,0,0),(.07,y*2,.16),'ferro',None,.02,meio=False);caixa(p,c+V3(0,s*y,0),(x*2,.07,.16),'ferro',None,.02,meio=False);[bola(p,c+V3(s*(x+.05),q,0),(.05,)*3,'cobre',n=1) for q in (-.5,0,.5)]
def cristal(p,c,d,h):
    B=base(d);r=h*.2;torno(p,c,[(r*.8,-.1),(r,h*.62),(.001,h)],'cristal',B,6)
# ---------------- QUADRIL E PERNAS
def quadril():
    p=nova('quadril');c=J['quadril'];tubo(p,[c+V3(-1.55,0,.02),c+V3(0,0,.1),c+V3(1.55,0,.02)],[.62,.72,.62],'casca','corte',seg=18,n=10,rug=.05)
    torno(p,c+V3(0,0,.35),[(1.2,-.35),(1.42,-.1),(1.42,.28),(1.2,.45)],'madeirac',np.diag([1,.78,1.]),26);cinta(p,c+V3(0,0,.5),1.43,1.12,.3,seg=34,pregos=14)
    f=c+V3(0,-1.22,.5);torno(p,f,[(.001,.14),(.18,.14),(.3,.08),(.44,.08),(.5,.0),(.5,-.1)],'cobre',eul(90),20);[bola(p,f+V3(math.cos(a)*.37,-.1,math.sin(a)*.37),(.05,)*3,'ferro',n=1) for a in np.arange(6)*np.pi/3]
    # saia de tabuas e telhas
    for i in range(13):
        a=2*np.pi*(i+.5)/13;h=.72 if i%2 else .92;d=V3(math.cos(a)*1.42,math.sin(a)*1.13,0);M=eul(0,0,math.degrees(math.atan2(d[1],d[0]))+90);caixa(p,c+d+V3(0,0,-.05-h/2+.28),(.52,.12,h),'tabua',M@eul(-13),.035,.02);prego(p,c+d*1.07+V3(0,0,.12),r=.05)
    barril(p,c+V3(1.38,.75,.1),.24,.55,eul(20,0,0));corda(p,c+V3(1.38,.78,.32),.28,.28,.04,2,eul(20),seg=14);lanterna(p,c+V3(-1.45,.62,.42),.55)
def perna(l,s):
    a,b,c=J['coxa'+l],J['canela'+l],J['pe'+l];p=nova('coxa'+l);u=nz(b-a);bola(p,a,(.62,)*3,'madeirac',n=2)
    tubo(p,[a-u*.1,(a+b)/2+V3(s*.08,-.05,0),b+u*.05],[.62,.66,.52],'casca','corte',seg=20,n=10,rug=.06);B=base(u,(0,1,0));corda(p,a+u*.75,.7,.7,.072,3,B,seg=26)
    tabuas(p,(a+b)/2+V3(s*.25,-.68,-.05),eul(4,0,s*14),.7,.95,3,.11,irr=.18)
    p=nova('canela'+l);u=nz(c-b);bola(p,b,(.54,)*3,'madeirac',n=2)
    tubo(p,[b+u*.02,(b+c)/2,c+u*.1],[.52,.63,.78],'casca','corte',seg=20,n=10,rug=.065)
    k=b+V3(0,-.62,-.02);torno(p,k+V3(0,.1,0),[(.52,-.1),(.54,.04),(.46,.12),(.3,.17),(.12,.26),(.001,.28)],'ferro',eul(90),20);[bola(p,k+V3(math.cos(a)*.44,-.05,math.sin(a)*.44),(.05,)*3,'cobre',n=1) for a in np.arange(8)*np.pi/4]
    cinta(p,b+u*.78,.69,.69,.2,Rm=base(u,(0,1,0)),seg=26,pregos=10);tufo(p,(b+c)/2+V3(s*.55,-.25,.05),.2,n=9,alt=.28,nor=(s*.8,-.3,.5));cogu(p,(b+c)/2+V3(s*.62,.15,-.1),.3,(s*.8,.2,.4))
    p=nova('pe'+l) # pe de toco com raizes como dedos
    o=V3(c[0],c[1]-.12,0);tubo(p,[c+V3(0,0,.18),V3(c[0],c[1]-.05,.45),V3(c[0],c[1]-.12,.1)],[.76,.92,1.0],'casca','casca',seg=22,n=8,rug=.07)
    for i,(an,ln,rr) in enumerate(((-90,1.15,.34),(-128,1.0,.31),(-52,1.0,.31),(170,.62,.27),(10,.62,.27),(95,.75,.3))):
        d=V3(math.cos(math.radians(an+R.uniform(-5,5))),math.sin(math.radians(an)),0);tubo(p,[o+d*.35+V3(0,0,.62),o+d*(.62+ln*.25)+V3(0,0,.42),o+d*(.6+ln*.7)+V3(0,0,.23),o+d*(.65+ln)+V3(0,0,.09)],[rr*1.05,rr,rr*.72,rr*.26],'casca',seg=10,n=9,rug=.08)
    anel(p,c+V3(0,0,.02),.86,.84,.09,'corda',None,30,6,onda=.01);anel(p,c+V3(0,0,-.13),.9,.88,.09,'corda',None,30,6,onda=.01)
    for q in ((s*.75,-.55,.5),(-s*.6,.55,.5),(s*.35,-.85,.52)):tufo(p,o+V3(*q),.26,n=10,alt=.28)
    cogu(p,o+V3(-s*.72,-.5,.45),.34);pedra(p,o+V3(s*.95,.35,.16),(.24,.2,.17),n=2,cortes=8)
def tudo():
    torso();cabeca()
    for l,s in (('E',1),('D',-1)):braco(l,s);mao(l,s);perna(l,s)
    quadril()
    for l,e in (('D',1.42),('E',1.28)):
        c=J['mao'+l]+V3(0,0,-.05);P['mao'+l].V=[(v-c)*e+c for v in P['mao'+l].V]
    return P
if __name__=='__main__':
    tudo();[print(n,p.tris(),p.mats) for n,p in P.items()];print(sum(p.tris() for p in P.values()))
