# chefe 1: caranguejo-eremita com um farol naufragado nas costas. Frente = -Y, altura = Z, ~14 m
from forma import *
import gigante as gg
P={};J={}
def nova(n,j): P[n]=Peca(n);J[n]=np.array(j,float);return P[n]
def massa(p,c,s,mat,f=None,Rm=None,n=4,t=None):
    V,F=ico(n);Rm=np.eye(3) if Rm is None else Rm;W=V*np.asarray(s,float)
    if f:W=np.array([f(v,w) for v,w in zip(V,W)])
    p.add(W@Rm.T+np.asarray(c,float),F,mat,W,t);return p
def espinho(p,c,d,h,r,mat='osso'): c=np.asarray(c,float);d=nz(d);q=nz(np.cross(d,V3(.3,.2,1)));tubo(p,[c-d*h*.2,c+d*h*.45+q*h*.05,c+d*h],[r,r*.72,r*.06],mat,seg=9,n=6,rug=.03)
def craca(p,c,d,r):
    B=base(d);k=[(r*1.0,-r*.2),(r*.92,r*.3),(r*.62,r*.85),(r*.5,r*.88),(r*.42,r*.6),(.001,r*.5)];torno(p,c,k,'craca',B,9)
def alga(p,c,l,w=.16,dy=0.):
    c=np.asarray(c,float);f=R.uniform(0,6);n=8;V=[];G=[]
    for i in range(n):
        u=i/(n-1);x=c+V3(math.sin(u*5+f)*.14*u,dy*u-.05*math.sin(u*6+f),-l*u);ww=w*(1-.75*u*u)*(1+.25*math.sin(u*16+f))
        for s in (-1,1):V.append(x+V3(s*ww*math.cos(f),s*ww*math.sin(f),0));G.append([s*ww,u*l,0])
    F=[[2*i,2*i+1,2*i+3,2*i+2] for i in range(n-1)];p.add(V,F,'alga',G)
def corpo():
    p=nova('corpo',(0,-.6,3.3));c=V3(0,-1.5,3.35)
    def f(v,w):
        x,y,z=v;q=w.copy();q[2]*=1.0 if z>0 else .62;q[0]*=1+.10*(y<0)*(-y);q[2]+=.22*max(z,0)*math.exp(-(abs(x)-.42)**2*14)-.18*max(z,0)*math.exp(-x*x*50);q=q*(1+.028*math.sin(x*17)*math.sin(y*15+1)*max(z,0)+.018*math.sin(x*31+y*23))
        if abs(z)<.18:q[:2]*=1+.05*(1-abs(z)/.18)
        return q
    massa(p,c,(3.0,2.15,1.35),'quitina',f,n=5)
    for i in range(17): # serrilhado da borda
        a=math.radians(180+8+i*(164/16));d=V3(math.cos(a),math.sin(a),.08);h=.62 if i%4==0 else .4;espinho(p,c+V3(math.cos(a)*2.98,math.sin(a)*2.12,.02),d,h,.17,'quitina')
    for _ in range(26):
        a,b=R.uniform(0,6.28),R.uniform(.25,1.1);v=V3(math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b));q=c+v*V3(2.98,2.12,1.42)
        if q[1]<-3.1 and abs(q[0])<1.2:continue
        (bola(p,q,(.13*R.uniform(.7,1.5),)*3,'quitclara',n=2) if R.rand()<.65 else craca(p,q,v,R.uniform(.14,.24)))
    # cara: testa, orbitas, placas da boca
    massa(p,c+V3(0,-1.72,.28),(1.35,.62,.62),'quitina',lambda v,w:w*(1+.06*math.sin(v[0]*14)),n=3)
    for s in (-1,1):
        anel(p,c+V3(s*.86,-2.02,.42),.40,.34,.13,'quitclara',eul(70,0,s*12),18,7)
        espinho(p,c+V3(s*.28,-2.25,.55),(s*.12,-1,.55),.62,.15,'quitclara')
        tubo(p,[c+V3(s*.34,-2.2,.18),c+V3(s*.75,-3.1,.9),c+V3(s*1.5,-3.9,1.35),c+V3(s*2.6,-4.3,1.0)],[.10,.07,.045,.015],'quitclara',seg=7,n=16,rug=.02)
        for k in range(3):caixa(p,c+V3(s*(.24+k*.05),-2.12-k*.08,-.32-k*.23),(.42,.26,.34),'quitclara',eul(20,s*10,s*14),.09,.02)
    massa(p,c+V3(0,-1.55,-.55),(1.0,.75,.62),'carne',None,n=3)
    for i in range(7):x=(i-3)*.21;espinho(p,c+V3(x,-2.2,-.12),(x*.2,-.25,-1),.38,.085,'osso')
    # barriga segmentada que entra no casco
    for k in range(5):torno(p,c+V3(0,1.2+k*.42,.1+k*.16),[(.001,-.2),(1.9-k*.18,-.24),(2.02-k*.18,0),(1.84-k*.18,.26),(.001,.3)],'carne',eul(-90)@np.diag([1,.62,1.]),22)
    for s in (-1,1): # mandibulas moveis
        q=nova('mand'+('E' if s>0 else 'D'),c+V3(s*.5,-2.05,-.45));o=J[q.nome];tubo(q,[o,o+V3(s*.32,-.42,-.32),o+V3(s*.16,-.62,-.75),o+V3(-s*.18,-.62,-1.0)],[.24,.25,.17,.03],'quitclara',seg=11,n=11,rug=.03)
        for k in range(3):espinho(q,o+V3(s*(.10-k*.05),-.52-.03*k,-.45-k*.17),(-s,-.1,-.2),.2,.055)
        q=nova('olho'+('E' if s>0 else 'D'),c+V3(s*.86,-2.0,.42));o=J[q.nome];e=o+V3(s*.26,-.42,1.25);tubo(q,[o,o+V3(s*.05,-.28,.55),e],[.24,.18,.23],'quitina','quitclara',seg=13,n=9,rug=.03);[anel(q,o+(e-o)*u+V3(0,-.09*math.sin(u*3.1),0),.215,.215,.05,'quitclara',base(e-o),14,5) for u in (.25,.5,.75)]
        bola(q,e+V3(0,-.05,.22),(.45,.43,.47),'olhob',n=3);torno(q,e+V3(0,-.05,.22)+V3(s*-.06,-.30,-.02),[(.001,.165),(.13,.155),(.23,.095),(.27,.02)],'olho',eul(90,0,-s*8),18);caixa(q,e+V3(-s*.055,-.525,.21),(.09,.05,.36),'escuro',eul(0,s*8),.022,meio=False)
        # palpebra pesada: raiva
        def pal(v,w,s=s):return w*1.0 if v[2]>.18-s*v[0]*-.0 else np.array([w[0],w[1],.18*w[2]/max(abs(w[2]),.2)*.4+.08])
        massa(q,e+V3(0,-.03,.25),(.52,.51,.53),'quitina',pal,eul(-12,s*20,0),n=3)
        for k in range(3):espinho(q,e+V3((k-1)*.24,.06,.70),((k-1)*.4,.15,1),.3,.08,'quitclara')
def casco():
    p=nova('casco',(0,1.2,3.6));eixo=nz(V3(0,.42,1));B=base(eixo,(0,1,0));o=V3(0,1.55,3.2)
    n=74;T=np.linspace(0,1,n);an=T*2*np.pi*2.9+1.9;ra=2.72*(1-T)**1.05+.05;rt=(1.62*(1-T)**.92+.12)*np.clip((np.arange(n)+.4)/6,0,1)**.5;h=4.6*(1-(1-T)**1.25)
    C=[o+B@V3(math.cos(a)*r*.62,math.sin(a)*r*.62,z) for a,r,z in zip(an,ra,h)];V=[];G=[];F=[];sg=22;L=0
    for i in range(n):
        if i:L+=np.linalg.norm(C[i]-C[i-1])
        a=an[i];ex=B@V3(math.cos(a),math.sin(a),0);ez=eixo
        for j in range(sg):
            q=2*np.pi*j/sg;k=1+.10*math.cos(q*7)*.45+.07*abs(math.sin(L*2.1))+.16*math.exp(-((q-.95)**2)*9);V.append(C[i]+(ex*math.cos(q)*1.12+ez*math.sin(q)*.98)*rt[i]*k);G.append([q*rt[i],L,0])
    for i in range(n-1):
        for j in range(sg):A_,B_=i*sg+j,i*sg+(j+1)%sg;F.append([A_,A_+sg,B_+sg,B_])
    p.add(V,F,'concha',G,(.5,.5,.5))
    for i in range(3,58,5): # espinhos no ombro da espiral
        a=an[i];ex=B@V3(math.cos(a),math.sin(a),0);d=nz(ex*.75+eixo*.75);espinho(p,C[i]+d*rt[i]*1.12,d,rt[i]*.62,rt[i]*.24,'concha')
    # rochedo e coral
    for q,s in (((-1.9,2.6,4.1),(1.05,.95,.85)),((1.95,2.4,4.4),(.95,.9,.9)),((.5,3.9,4.2),(1.15,.85,.8)),((-.7,1.8,6.7),(1.05,1.0,.55)),((.65,2.1,6.75),(.95,.95,.55)),((0,2.9,6.6),(1.1,.8,.6)),((0,1.35,6.95),(.9,.65,.4))):pedra(p,q,s,'rocha',eul(0,0,R.uniform(0,90)),n=3,cortes=13,prof=.76)
    for q,d in (((-2.5,2.0,4.8),(-.8,-.2,.6)),((2.5,1.7,5.2),(.8,-.3,.6)),((-1.4,.6,6.4),(-.5,-.5,.8)),((1.9,3.2,5.0),(.6,.6,.6))):coral(p,V3(*q),nz(d),1.15)
    for _ in range(30):
        i=R.randint(2,46);a=an[i];q=R.uniform(-.3,1.6);ex=B@V3(math.cos(a),math.sin(a),0);d=ex*math.cos(q)+eixo*math.sin(q);craca(p,C[i]+d*rt[i]*1.05,d,R.uniform(.13,.27))
    for _ in range(18):a=R.uniform(0,6.28);alga(p,(math.cos(a)*2.1,1.6+math.sin(a)*1.7,R.uniform(3.9,5.6)),R.uniform(1.,2.),.15)
    farol(p);barco(p)
def coral(p,c,d,h,k=0):
    B=base(d);e=c+d*h*.55;tubo(p,[c-d*.1,(c+e)/2+B@V3(R.normal()*.05,R.normal()*.05,0),e],[h*.15,h*.11,h*.09],'coral','coral',seg=8,n=5,rug=.08)
    if k<2:
        for i in range(3):a=i*2.1+R.rand();coral(p,e-d*.03,nz(d+B@V3(math.cos(a),math.sin(a),0)*.75),h*.62,k+1)
def farol(p):
    M=eul(7,9,0);o=V3(-.1,1.85,6.9);H=4.3;r=lambda z:1.12-.44*(z/H)
    n=9
    for k in range(n): # faixas pintadas vermelho/branco com reboco gasto
        a,b=H*k/n,H*(k+1)/n;torno(p,o,[(r(a)+(.015 if k%2 else 0),a),(r(b)+(.015 if k%2 else 0),b)],'tinta' if k%2 else 'cal',M,26)
    for _ in range(30): # tijolos aparecendo
        a=R.uniform(0,6.28);z=R.uniform(.1,H*.95);z=round(z/.17)*.17;caixa(p,o+M@V3(math.cos(a)*(r(z)-.03),math.sin(a)*(r(z)-.03),z),(.13,.34,.15),'tijolo',M@eul(0,0,math.degrees(a)),.025,.01,meio=False)
    for k in range(9):a=2*np.pi*k/9;pedra(p,o+M@V3(math.cos(a)*1.17,math.sin(a)*1.17,.05),(.38,.34,.32),'rocha',M@eul(0,0,math.degrees(a)),n=2,cortes=8)
    for z,a in ((1.15,-90),(2.35,-60),(2.0,100)): # janelinhas
        q=o+M@V3(math.cos(math.radians(a))*(r(z)-.02),math.sin(math.radians(a))*(r(z)-.02),z);Q=M@eul(0,0,a+90);caixa(p,q,(.36,.12,.52),'luz',Q,.03,meio=False)
        for s in (-1,1):caixa(p,q+Q@V3(s*.22,-.04,0),(.10,.18,.66),'moldura',Q,.03)
        caixa(p,q+Q@V3(0,-.05,.33),(.58,.22,.12),'moldura',Q,.03);caixa(p,q+Q@V3(0,-.05,-.32),(.62,.26,.10),'moldura',Q,.03);caixa(p,q+Q@V3(0,-.07,0),(.05,.05,.5),'moldura',Q,.015,meio=False)
    # galeria, lanterna e cupula
    t=o+M@V3(0,0,H);torno(p,t,[(.6,-.35),(.8,-.12),(1.12,-.04),(1.15,.08),(1.1,.12),(.001,.12)],'ferro',M,26);pts=[]
    for k in range(14):a=2*np.pi*k/14;q=t+M@V3(math.cos(a)*1.06,math.sin(a)*1.06,.1);tubo(p,[q,q+M@V3(0,0,.46)],.028,'ferro',seg=5,n=2,fecha=False,rug=0)
    anel(p,t+M@V3(0,0,.56),1.06,1.06,.035,'ferro',M,28,5);anel(p,t+M@V3(0,0,.34),1.06,1.06,.022,'ferro',M,28,4)
    for k in range(8):a=2*np.pi*k/8;q=t+M@V3(math.cos(a)*.62,math.sin(a)*.62,.1);tubo(p,[q,q+M@V3(0,0,1.0)],.045,'cobre',seg=6,n=2,fecha=False,rug=0)
    torno(p,t,[(.66,.10),(.70,.16),(.66,.24)],'cobre',M,20);torno(p,t,[(.60,.24),(.60,.9)],'vidro',M,16)
    torno(p,t+M@V3(0,0,1.08),[(.62,-.04),(.84,.0),(.82,.08),(.66,.34),(.38,.60),(.12,.74),(.09,.86),(.001,.88)],'telha',M,22);[tubo(p,[t+M@V3(math.cos(a)*q,math.sin(a)*q,1.08+z) for q,z in ((.83,.06),(.68,.36),(.4,.62),(.13,.76))],.03,'cobre',seg=5,n=7,fecha=False,rug=0) for a in np.arange(8)*np.pi/4]
    bola(p,t+M@V3(0,0,2.03),(.13,)*3,'cobre',n=2);tubo(p,[t+M@V3(0,0,2.05),t+M@V3(0,0,2.75)],[.035,.012],'ferro',seg=5,n=3)
    q=nova('lampada',t+M@V3(0,0,.58));torno(q,J['lampada'],[(.001,-.32),(.25,-.28),(.40,0),(.25,.28),(.001,.32)],'fogo',M,14)
    # corrente enrolada
    for k in range(34):
        a=k*.42;z=.5+k*.045;q=o+M@V3(math.cos(a)*(r(z)+.08),math.sin(a)*(r(z)+.08),z);anel(p,q,.15,.09,.033,'ferro',M@eul(0,0,math.degrees(a)+90)@eul(90 if k%2 else 25,0,0),9,5)
def barco(p): # proa de um barquinho quebrado encalhada no lado
    M=eul(-12,16,-58);o=V3(2.05,1.9,5.7);n=9
    for s in (-1,1):
        for k in range(5):
            pts=[]
            for i in range(6):u=i/5;x=s*(.10+(.85-.12*(4-k)*.6)*math.sin(min(u*1.25,1)*1.57));pts.append(o+M@V3(x,1.5-u*2.3,-.55+k*.27+.35*(1-u)**2))
            l=R.uniform(.72,1.);q=suave(pts,12)[:int(12*l)]
            for a,b in zip(q[:-1:2],q[2::2]):d=b-a;caixa(p,(a+b)/2,(.075,np.linalg.norm(d)*1.04,.265),'tinta' if k==4 else 'tabua',np.stack([nz(np.cross(d,M[:,2])),nz(d),nz(np.cross(np.cross(d,M[:,2]),d))],1),.025,.01,meio=False)
    tubo(p,[o+M@V3(0,1.35,-.75),o+M@V3(0,1.62,-.1),o+M@V3(0,1.75,.95)],[.12,.13,.09],'moldura','corte',seg=8,n=8);tubo(p,[o+M@V3(0,.1,-.4),o+M@V3(.06,.05,1.1),o+M@V3(.1,.15,2.1)],[.11,.09,.07],'galho','corte',seg=8,n=8)
    c=o+M@V3(.09,.1,1.75);tubo(p,[c+M@V3(-.75,0,.05),c+M@V3(.75,0,-.08)],.05,'galho','corte',seg=7,n=3);V=[];G=[]
    for j in range(8):
        for i in range(6):u,v=i/5-.5,j/7;V.append(c+M@V3(u*1.35*(1-.35*v),-.32*math.sin(v*3)-.05*math.sin(u*14),-.02-v*1.45*(1-.25*(i%2)*(j==7))));G.append([u*1.3,v*1.4,0])
    F=[[j*6+i,j*6+6+i,j*6+7+i,j*6+1+i] for j in range(7) for i in range(5) if not (j in(3,4) and i==3)];p.add(V,F,'vela',G);p.add(np.array(V)+M[:,1]*.03,[f[::-1] for f in F],'vela',G)
def garra(l,s,e): # braco grande com pinca; e = tamanho
    A=V3(s*2.35,-2.35,3.3);b=A+V3(s*1.45,-.75,.55)*e;c=b+V3(s*.15,-1.75,.75)*e
    p=nova('gbraco'+l,A);bola(p,A,(.62*e,)*3,'quitclara',n=3);tubo(p,[A,(A+b)/2+V3(0,0,.2),b],[.48*e,.62*e,.5*e],'quitina','quitclara',seg=18,n=12,rug=.04);[espinho(p,A+(b-A)*u+V3(0,0,.55*e),(s*.2,.1,1),.42*e,.12*e,'quitclara') for u in (.3,.6,.9)]
    p=nova('gante'+l,b);bola(p,b,(.52*e,)*3,'quitclara',n=3);u=c-b
    def f(v,w):q=w*(1+.05*math.sin(v[2]*11+v[0]*8)*(v[1]<.5)+.02*math.sin(v[0]*25+v[1]*19));q[2]*=1+.22*max(-v[1],0);return q
    m=c+V3(s*.12,-1.05,.25)*e;p2=nova('pinca'+l,c);massa(p,(b+c)/2,(.55*e,.95*e,.6*e),'quitina',f,base(u,(0,0,1))@eul(-90),n=3)
    bola(p2,c,(.5*e,)*3,'quitclara',n=3);massa(p2,m,(.98*e,1.45*e,1.12*e),'quitina',f,eul(10,0,s*6),n=4)
    for _ in range(int(15*e)):
        a,z=R.uniform(0,6.28),R.uniform(-.2,1.);v=nz(V3(math.cos(a),math.sin(a)*.9,z));q=m+eul(10,0,s*6)@(v*V3(.98,1.45,1.12)*e*1.02);(espinho(p2,q,v,.30*e,.13*e,'quitclara') if R.rand()<.6 else craca(p2,q,v,.17*e))
    f0=m+V3(0,-.95,-.55)*e # dedo fixo (baixo)
    pts=[f0+V3(0,.35,.1)*e,f0+V3(s*.05,-.65,-.18)*e,f0+V3(0,-1.65,.12)*e,f0+V3(-s*.1,-2.25,.72)*e];tubo(p2,pts,[.68*e,.56*e,.36*e,.05*e],'quitina',seg=16,n=16,rug=.04);K=suave(pts,9)
    for i in range(1,8):espinho(p2,K[i]+V3(0,.0,.40-.035*i)*e,(0,-.15,1),(.36 if i%3 else .5)*e*(1-.05*i),.15*e*(1-.06*i))
    d=nova('dedo'+l,m+V3(0,-.85,.55)*e);o=J[d.nome] # dedo que abre
    bola(d,o,(.5*e,.5*e,.5*e),'quitclara',n=3);pts=[o+V3(0,.1,.1)*e,o+V3(s*.04,-.8,.62)*e,o+V3(0,-1.85,.42)*e,o+V3(-s*.08,-2.45,-.3)*e];tubo(d,pts,[.56*e,.55*e,.36*e,.05*e],'quitina',seg=16,n=16,rug=.04);K=suave(pts,9)
    for i in range(1,8):espinho(d,K[i]-V3(0,.0,.38-.035*i)*e,(0,-.15,-1),(.34 if i%3 else .48)*e*(1-.05*i),.14*e*(1-.06*i));
    for i in range(1,7):espinho(d,K[i]+V3(0,0,.42-.03*i)*e,(0,.1,1),.32*e,.11*e,'quitclara')
def patas():
    for s,l in ((1,'E'),(-1,'D')):
        for k in range(3):
            a=V3(s*2.45,-.95+k*.95,2.85);b=a+V3(s*(2.35-.15*k),-.55+k*.75,1.75-.2*k);c=b+V3(s*(1.15),-.25+k*.45,-4.45+.2*k);c[2]=.02
            p=nova('coxa%s%d'%(l,k+1),a);bola(p,a,(.5,)*3,'quitclara',n=2);tubo(p,[a,(a+b)/2+V3(0,0,.35),b],[.36,.47,.36],'quitina','quitclara',seg=15,n=12,rug=.04,ach=1.25);[espinho(p,a+(b-a)*u+V3(0,0,.72-.4*abs(u-.5)),(s*.2,0,1),.36,.1,'quitclara') for u in (.35,.6,.85)]
            p=nova('pata%s%d'%(l,k+1),b);bola(p,b,(.42,)*3,'quitclara',n=2);m=b+(c-b)*.45+V3(s*.32,0,.1);tubo(p,[b,m,c+V3(s*-.05,0,.7),c],[.36,.36,.2,.03],'quitina',seg=14,n=15,rug=.04);anel(p,m,.37,.37,.07,'quitclara',base(c-b),16,5);tubo(p,[c+V3(s*.02,0,1.3),c+V3(0,0,.65),c-V3(0,0,.02)],[.25,.21,.03],'osso',seg=10,n=7,rug=.04);[espinho(p,b+(m-b)*u+V3(s*.33,0,.1),(s,0,.4),.3,.09,'quitclara') for u in (.4,.75)]
            alga(p,m+V3(0,.1,-.2),.9,.12)
def tudo():
    corpo();casco();garra('D',-1,1.42);garra('E',1,.92);patas();return P
if __name__=='__main__':
    tudo();[print(n,p.tris()) for n,p in P.items()];print(sum(p.tris() for p in P.values()))
