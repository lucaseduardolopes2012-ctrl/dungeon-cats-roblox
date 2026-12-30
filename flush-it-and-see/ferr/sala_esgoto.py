# Esgoto: galeria de tijolo com rio de gosma dos dois lados, canos vazando e cogumelos acesos
from util import *
PED='tij_v';ESC='tij_e';G='luz_g'
def arco_t(p,x,z,r,h,mat,y=-.3,larg=1.5,prof=1.4,n=13): # arco de pedras
    for k in range(n):a=math.pi*(k+.5)/n;cx(p,(x+math.cos(a)*r,y,z+math.sin(a)*r),(larg,prof,math.pi*r/n*.96),mat,.18,eul(0,-math.degrees(a)))
    [cx(p,(x+s*r,y,z-h/8*(k+.5)),(larg,prof,h/8*.95),mat,.18) for s in(-1,1) for k in range(8)] if h else None
def tijolos(p,z0,z1,fora=lambda x,z:False,g=None):
    H=2.3;W=4.0;n=int((z1-z0)/H)
    for r in range(n):
        for q in range(6):
            x=-10+q*W+(0 if r%2 else 2);z=z0+(r+.5)*H;a,b=max(-10,x-W/2),min(10,x+W/2)
            if b-a<.6 or fora((a+b)/2,z):continue
            cx(p,((a+b)/2,-.12-g.uniform(0,.14),z),(b-a-.22,.6,H-.2),PED if g.rand()>.24 else ESC,.2)
def _parede(n,tipo):
    p=nova(n);g=np.random.RandomState(5+tipo);cx(p,(0,.6,23),(20,1,46),'k#2c3a34',.02);cx(p,(0,-.8,-1.6),(20.02,1.8,6.6),ESC,.3)
    if tipo==0:
        tijolos(p,2,42,g=g)
        for x,z,l in((-6,30,9),(5,36,13),(1.5,18,6)): # escorrido
            tubo(p,[(x,-.6,z),(x+.2,-.7,z-l*.5),(x,-.7,z-l)],[1.1,.55,.05],G,seg=6,n=9,rug=0,ach=.35);bola(p,(x,-.6,z),(1.6,.35,.8),G,None,1)
        [tubo(p,[(x,-.5,42),(x+g.uniform(-1,1),-1.0,42-l*.5),(x+g.uniform(-1.4,1.4),-.8,42-l)],[.22,.18,.05],'folha_e',seg=5,n=9,rug=0) for x,l in((-8.5,12),(-7.6,7),(8.2,15),(7.2,8))];[bola(p,(x+g.uniform(-1,1),-1.0,42-k*2.2),(.75,.25,.55),'folha_h',eul(0,g.uniform(-40,40)),1) for x in(-8.3,8) for k in range(5)]
    else: # boca de cano enorme jorrando
        R=6.4;tijolos(p,2,42,lambda x,z:(x*x+(z-22)**2)<(R+2.4)**2,g);arco_t(p,0,22,R+1.2,0,'cal',-.7,2.2,1.8,14);[cx(p,(math.cos(a)*(R+1.2),-.7,22+math.sin(a)*(R+1.2)),(2.2,1.8,1.6),'cal',.18,eul(0,-math.degrees(a))) for a in -np.arange(1,14)*.2244]
        torno(p,(0,-.2,22),[(R,-.4),(R+.3,4.6),(R-.7,4.6),(R-.9,-.6)],'cano_v',eul(90),34);anel(p,(0,-4.4,22),R+.1,R+.1,.62,'cano_v',eul(90),36,8);[bola(p,(math.cos(a)*(R+.1),-5.0,22+math.sin(a)*(R+.1)),(.42,.4,.42),'cano_c',None,1) for a in np.arange(12)*.5236];bola(p,(0,.0,22),(R-.6,.3,R-.6),'k#122018',None,2)
        V=[];nx,ny=11,15 # lingua de gosma caindo
        for j in range(ny):
            t=j/(ny-1);y=-1.0-5.4*min(1,t*2.6)-1.6*t;z=17.6 if t<.3 else 17.6-21.6*((t-.3)/.7)**1.5
            for i in range(nx):u=i/(nx-1)*2-1;V.append((u*(4.4-.9*math.sin(min(1,t*1.6)*3.14)+.9*max(0,t-.7)*3),y-.9*(1-u*u)-.3*math.sin(u*9+t*3),z+(.9*u*u if t<.35 else 0)))
        F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];V=np.array(V);p.add(V,F,G,V*.2);p.add(V+V3(0,.5,0),[f[::-1] for f in F],G,V*.2);[bola(p,(g.uniform(-4,4),-8.6+g.uniform(-1.4,1),-2.2),(r,r,r*.7),'k#d8ffa0',None,1) for r in g.uniform(.6,1.3,9)]
    cx(p,(0,-1.4,43.2),(20.02,3,1.6),'cal',.3);cx(p,(0,-.9,45),(20.02,2.2,2.2),ESC,.25)
def parede():_parede('e_parede',0);_parede('e_boca',1)
def costela(): # arco de pedra atravessando a galeria, com lampada
    p=nova('e_costela');n=30
    for s in(-1,1):
        cx(p,(s*53,0,-1),(7.4,7.4,8),'cal',.4);[cx(p,(s*53.4,0,3+k*3.7),(5,5.4,3.5),ESC if k%2 else PED,.3) for k in range(9)];cx(p,(s*52.8,0,36.6),(7,6.6,2.4),'cal',.35)
        tubo(p,[(s*50.4,0,28),(s*47.6,0,28.6),(s*47.2,0,27)],.32,'cano_c',seg=7,n=8,rug=0);torno(p,(s*47.2,0,24.6),[(1.1,-.6),(1.2,.2),(1.2,2.4),(.5,3.0)],'luz_y',None,14);[tubo(p,[(s*47.2+math.cos(a)*1.4,math.sin(a)*1.4,23.6),(s*47.2+math.cos(a)*1.4,math.sin(a)*1.4,27.2)],.14,'cano_c',seg=5,n=3,rug=0) for a in np.arange(4)*1.57];anel(p,(s*47.2,0,23.8),1.4,1.4,.2,'cano_c',None,14,5)
    A=np.linspace(0,math.pi,400);Q=np.stack([np.cos(A)*51.5,37+np.sin(A)*19],1);S=np.append(0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1)));n=34;W=S[-1]/n;pt=lambda u:np.array([np.interp(u,S,Q[:,0]),np.interp(u,S,Q[:,1])])
    for k in range(n):
        if 11<k<15:continue # pedaco que caiu
        a,b=pt(k*W),pt((k+1)*W);c=(a+b)/2;d=b-a;cx(p,(c[0],0,c[1]),(math.hypot(*d)*.97,4.6,3.4),ESC if k%2 else PED,.35,eul(0,-math.degrees(math.atan2(d[1],d[0]))))
    [tubo(p,[(x,0,z),(x+.6,0,z-l*.5),(x,0,z-l)],[.8,.3,.04],G,seg=6,n=8,rug=0) for x,z,l in((-22,53,9),(26,52,7),(8,55,10))]
def canos(): # feixe de canos na parede com valvula e manometro. 40 de largura
    p=nova('e_canos');A='cano_c';B='cano_v'
    for z,r,m in((33,1.7,B),(29,1.1,A)):tubo(p,[(-20,-2.6,z),(20,-2.6,z)],r,m,seg=14,n=3,rug=0);[anel(p,(x,-2.6,z),r+.2,r+.2,.42,m,eul(0,90),18,7) for x in(-18,-6,6,18)]
    tubo(p,[(-6,-2.6,29),(-6,-2.6,12),(-4,-2.6,9),(3,-2.6,9),(5,-2.6,7),(5,-2.6,-2)],1.0,A,seg=11,n=26,rug=0);[anel(p,(-6,-2.6,z),1.25,1.25,.34,A,None,16,6) for z in(25,14)];[anel(p,(x,-2.6,9),1.25,1.25,.34,A,eul(0,90),16,6) for x in(-2.6,2)]
    anel(p,(-6,-5.4,20),2.6,2.6,.42,'lata_v',eul(90),26,7);[tubo(p,[(-6,-5.4,20),(-6+math.cos(a)*2.6,-5.4,20+math.sin(a)*2.6)],.26,'lata_v',seg=6,n=3,rug=0) for a in np.arange(5)*1.2566];tubo(p,[(-6,-2.6,20),(-6,-5.8,20)],.5,'aco_s',seg=8,n=3,rug=0)
    torno(p,(9,-3.4,21),[(3.0,0),(3.2,.6),(3.2,1.4),(2.7,1.5),(2.7,1.1),(.001,1.1)],A,eul(90),26);torno(p,(9,-4.5,21),[(2.6,0),(.001,.1)],'k#fffbe8',eul(90),24);[cx(p,(9+math.cos(a)*2.1,-4.7,21+math.sin(a)*2.1),(.6,.12,.2),'borr',.03,eul(0,-math.degrees(a))) for a in np.arange(-.5,3.8,.6)];tira(p,[(9,-4.8,21),(10.6,-4.8,19.8)],.22,'k#e8203a',.5);tubo(p,[(9,-3,23.8),(9,-2.8,28)],.4,A,seg=7,n=3,rug=0)
    tubo(p,[(14,-2.6,33),(14,-4.2,36),(14,-6.4,36.4),(14,-7.4,34.5)],1.2,B,seg=11,n=14,rug=0);tubo(p,[(14,-7.5,34.4),(14,-7.8,20),(14,-7.8,-3.6)],[.85,.6,1.0],G,seg=8,n=12,rug=0)
def rio(): # canal lateral de 14 x 20: margem de pedra, gosma e espuma. x local 0 = parede, +x p dentro
    p=nova('e_rio');g=np.random.RandomState(3);cx(p,(7,0,-4.2),(14,20,.6),'k#2c3a34',.05);nx,ny=8,11;V=[(i/(nx-1)*13.4,-10+j*2,-2.4+.18*math.sin(i*1.4+j*.628)+.12*math.cos(i*2.2-j*1.2566)) for j in range(ny) for i in range(nx)];p.add(np.array(V),[[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i] for j in range(ny-1) for i in range(nx-1)],G,np.array(V)*.2)
    [cx(p,(13.9,-8.75+k*2.5,-1.9+g.uniform(-.05,.05)),(2.0,2.36,4.3+g.uniform(0,.3)),'cal' if k%3 else PED,.3) for k in range(8)]
    for x,y,r in((3,-5,1.3),(8,3,1.0),(5,7,.8),(10,-8,.7)):bola(p,(x,y,-2.3),(r,r,r*.75),'k#c8ff7a',None,2);bola(p,(x-r*.3,y-r*.3,-2.3+r*.55),(r*.25,r*.25,r*.16),'k#ffffff',None,1)
    [anel(p,(x,y,-2.2),r,r*.8,.13,'k#d8ffa0',None,20,4) for x,y,r in((6,-1,1.8),(10,6,1.4))]
def ponte(): # deque quebrado sobre o rio, com lampiao
    p=nova('e_ponte');g=np.random.RandomState(2);[cx(p,(1+k*1.75,g.uniform(-.3,.3),.35),(1.55,9+g.uniform(-.8,.6),.6),'madeirac' if k%3 else 'tabua',.12,eul(g.uniform(-2,2),0,g.uniform(-3,3))) for k in range(8)];[tubo(p,[(0,y,-.2),(14,y,-.2)],.45,'tora',seg=7,n=3,rug=0) for y in(-3.4,3.4)]
    for y in(-4.4,4.4):[tubo(p,[(x,y,-3.6),(x,y,4.6)],.5,'tora',seg=8,n=4,rug=.05) for x in(1,13)];tubo(p,[(1,y,4.0),(7,y,2.9),(13,y,4.0)],.22,'corda',seg=6,n=12,rug=0)
    lanterna(p,(13,-4.4,5.6),1.6)
def cogu_():
    p=nova('e_cogu');g=np.random.RandomState(6)
    for x,y,h,r,c in((0,0,13,5.2,'k#b45af0'),(5.4,-2,8,3.4,'k#8a4ae0'),(-4.6,-2.4,6,2.8,'k#d86af0'),(2.6,-5,3.6,1.7,'k#b45af0'),(-2.2,-5.4,2.6,1.2,'k#8a4ae0')):
        tubo(p,[(x,y,0),(x+.4,y,h*.5),(x,y,h)],[r*.34,r*.22,r*.26],'k#f4ead0',seg=12,n=8,rug=0);torno(p,(x,y,h-r*.16),[(.001,.22*r),(r*.6,.10*r),(r*.98,-.06*r),(r*1.03,.1*r),(r*.9,.46*r),(r*.55,.78*r),(.001,.92*r)],c,None,28);torno(p,(x,y,h-r*.16),[(r*.9,-.04*r),(r*.3,.14*r)],'luz_v',None,24)
        for k in range(7):a=k*.9+x;e=.35+.4*(k%2);q=V3(math.cos(a)*r*(.97-e*.42),math.sin(a)*r*(.97-e*.42),h+r*(.14+e*.75));bola(p,V3(x,y,0)+q,(r*.15,r*.15,r*.13),'luz_v',None,2)
        anel(p,(x,y,h*.72),r*.36,r*.36,r*.07,'k#fff8e0',None,16,6)
    [tubo(p,[(x,y,0),(x+g.uniform(-1,1),y,2.4)],[.25,.04],'folha_h',seg=4,n=4,rug=0,ach=.4) for x,y in g.uniform(-7,7,(12,2))]
def arco(): # manilha gigante de saida
    p=nova('e_arco');cx(p,(0,.8,42),(60,1.6,8),ESC,.1);arco_t(p,0,19,19.2,19,'cal',0,3.6,5.2,17);arco_t(p,0,19,22.4,0,PED,.4,2.6,3.6,19);[cx(p,(s*22.4,.4,2+k*3.4),(2.6,3.6,3.2),PED,.25) for s in(-1,1) for k in range(5)]
    for s in(-1,1):[cx(p,(s*(22+q*4.0),.6,28+r*2.3),(3.8,1.2,2.1),PED if (q+r)%3 else ESC,.2) for r in range(8) for q in range(3) if (22+q*4-1.5)**2+(9+r*2.3)**2>24.4**2]
    cx(p,(0,-1.4,40.6),(30,2.4,6.4),'madeirac',.4,eul(0,-2));[cx(p,(0,-2.7,40.6+z),(28.4,.4,.5),'tabua',.1,eul(0,-2)) for z in(-2.6,2.6)];[bola(p,(s*13.6,-2.9,40.6-s*.4),(.6,.4,.6),'aco_s',None,1) for s in(-1,1)];[tubo(p,[(s*11,-1.4,43.5),(s*9,-1,50)],.3,'corda',seg=6,n=4,rug=0) for s in(-1,1)]
    for x,l in((-14,8),(-6,5),(9,10),(15,6)):z=19+math.sqrt(max(0,17.4**2-x*x));tubo(p,[(x,-1.4,z),(x,-1.6,z-l*.6),(x,-1.5,z-l)],[1.0,.5,.05],G,seg=7,n=8,rug=0)
def porta(): # grade redonda de ferro
    p=nova('e_porta');[tubo(p,[(x,0,.6),(x,0,19+math.sqrt(max(1,17**2-(15-x)**2)) if x>0 else 27)],.5,'aco_s',seg=8,n=3,rug=0) for x in(.8,3.6,6.4,9.2,12,14.6)];[cx(p,(7.6,0,z),(14.6,1.0,1.4),'aco_s',.2) for z in(3,14,24)];C=[(15-math.cos(a)*14.6,0,19+math.sin(a)*17) for a in np.linspace(.15,1.5708,9)];tubo(p,C,.7,'aco_s',seg=8,n=16,rug=0);cx(p,(13.4,0,14),(2.8,2,3.6),'lata_v',.3);bola(p,(13.4,-1.1,14.2),(.5,.2,.7),'borr',None,1);bola(p,(13.4,1.1,14.2),(.5,.2,.7),'borr',None,1)
def olhos(): # toca com olhos espiando
    p=nova('e_toca');torno(p,(0,0,0),[(5.4,-.3),(5.6,.8),(4.6,.9),(4.4,.2)],'cal',eul(90),26);bola(p,(0,.2,0),(4.7,.4,4.7),'k#0c1410',None,2);[(bola(p,(x,-.4,z),(r,.35,r*1.15),'luz_y',None,2),bola(p,(x+.1,-.75,z),(r*.35,.2,r*.7),'k#100c14',None,1)) for x,z,r in((-1.6,.8,.85),(.5,1.0,.75),(-.6,-1.6,.5),(.7,-1.5,.5),(2.4,-.6,.4),(3.2,-.5,.4))]
def barris():
    p=nova('e_barris')
    for x,y,g_,m in((0,0,0,1),(4.6,1.2,0,1),(-1.2,-5.2,1,0)):
        M=np.eye(3) if m else eul(0,90,30);o=V3(x,y,0 if m else 2.1);pr=[(.001,0),(2.0,0),(2.1,.3),(2.0,2.0),(2.2,2.2),(2.0,2.4),(2.0,4.4),(2.2,4.6),(2.0,4.8),(2.1,6.4),(1.9,6.6),(1.7,6.3),(.001,6.3)];torno(p,o,pr,'k#ffb81e' if g_==0 else 'k#4ab8a0',M,26);f=base(V3(0,-1,0));q=o+(V3(0,-2.0,3.4) if m else V3(0,0,0))
        if m:placa(p,[(-1.2,-1.0),(1.2,-1.0),(0,1.2)],.16,q,eul(90),'borr');bola(p,q+V3(0,-.14,-.3),(.36,.08,.42),'k#ffd23a',None,1);torno(p,o,[(1.7,6.35),(.001,6.6)],G,None,18);tubo(p,[o+V3(1.2,-1.4,6.5),o+V3(1.4,-1.9,4.6),o+V3(1.3,-1.9,2.6)],[.6,.4,.1],G,seg=7,n=8,rug=0)
    torno(p,(4.6,-7.6,0),[(4.2,0),(4.0,.2),(.001,.3)],G,np.diag([1.3,.8,1]),26);[bola(p,(4+k*1.4,-7.4+k*.5,.4),(r,r,r*.7),'k#d8ffa0',None,1) for k,r in enumerate((.7,.45,.6))]
def pato(): # pato de borracha navegando com lampiao
    p=nova('e_pato');esc(p,[elip((0,.6,1.6),(3.4,4.2,2.4)),elip((0,-1.8,5.6),(2.4,2.4,2.4)),cap((0,4,2.4),(0,5.4,4),1.2,.2)],'k#ffd62a',2200,.2);tubo(p,[(0,-3.8,5.4),(0,-5.4,5.2)],[1.3,.8],'k#ff7a1e',seg=10,n=4,rug=0,ach=.45);lad(lambda s:(bola(p,(s*1.25,-3.7,6.5),(.5,.34,.66),'k#17122a',None,2),bola(p,(s*1.15,-4.0,6.8),(.17,.1,.2),'luz_b',None,1),bola(p,(s*3.2,1.4,2.2),(.7,2.3,1.5),'k#ffc31e',None,2)));torno(p,(0,-1.6,7.6),[(2.6,0),(2.5,.3),(1.6,.5),(1.4,2.2),(.001,2.4)],'k#2a2440',None,24);torno(p,(0,-1.6,8.1),[(1.65,0),(1.6,.7)],'k#ff4a6a',None,22);[tubo(p,[(-.6,1.6,3.4),(-1,2.4,9.4)],.26,'tora',seg=7,n=3,rug=0)];lanterna(p,(-1.6,2.4,8.4),1.3)
def rato(): # montinho com queijo e ratinho
    p=nova('e_lixo');g=np.random.RandomState(4);[esc(p,[elip((x,y,z),(r,r*.9,r*.85))],m,260,.35) for x,y,z,r,m in((0,0,2,3.2,'borr'),(3.4,-.6,1.5,2.4,'k#4a6a8a'),(-3,-1,1.6,2.2,'k#5a4a70'))];[cx(p,(x,y,z),(3.2,2.4,2.4),'madeirac',.15,eul(a,b,c)) for x,y,z,a,b,c in((-2,2.6,4.6,12,20,30),(4.6,-3.6,1.2,0,0,20))];placa(p,[(-2,-1),(2,-1),(2,1.4)],1.4,(0,-3.2,1.3),eul(90,0,10),'k#ffd23a');esc(p,[elip((1.2,-.6,5.4),(1.2,1.5,1.0)),elip((1.0,-2.0,6.0),(.8,.9,.75))],'k#9a8aa0',420,.12);lad(lambda s:(bola(p,(1+s*.62,-1.7,6.8),(.5,.14,.5),'k#ff9ab0',None,1),bola(p,(1+s*.34,-2.76,6.3),(.17,.12,.22),'k#17122a',None,1)));bola(p,(1,-2.98,5.9),(.16,.14,.13),'k#ff6a8a',None,1);tubo(p,[(1.4,.8,5.2),(2.6,1.8,5.4),(3.6,1.2,6.4)],[.2,.15,.05],'k#ff9ab0',seg=6,n=9,rug=0)
def piso():
    p=nova('e_piso');g=np.random.RandomState(9);cx(p,(0,0,-.6),(24,24,.9),'k#2c3a34',.01);R=[(-12,-4.4),(-4.4,3.6),(3.6,12)]
    y=-12.
    for h in(5.6,4.4,6.2,4.2,3.6):
        x=-12.;k=0
        while x<11.9:
            w=min(12-x,g.uniform(4.2,7.4));w=12-x if 12-x-w<2.4 else w;cx(p,(x+w/2,y+h/2,-.05+g.uniform(-.04,.08)),(w-.3,h-.3,.5),['cal',PED,PED,ESC][g.randint(4)],.2,eul(g.uniform(-.5,.5),g.uniform(-.5,.5)));x+=w
        y+=h
    [bola(p,(g.uniform(-11,11),g.uniform(-11,11),.22),(r,r*.7,.16),'folha_h',None,1) for r in g.uniform(.5,1.3,9)]
def ralo():p=nova('e_ralo');torno(p,(0,0,0),[(6,0),(6,.4),(5,.45),(4.9,.15),(.001,.1)],'cal',None,34);torno(p,(0,0,.1),[(4.9,0),(.001,.08)],G,None,30);[cx(p,(x,0,.35),(.6,math.sqrt(max(.1,24-x*x))*2,.35),'aco_s',.08) for x in np.arange(-4,4.1,1.33)]
KIT=(parede,costela,canos,rio,ponte,cogu_,arco,porta,olhos,barris,pato,rato,piso,ralo)
def tudo():
    for f in KIT:f()
    return P
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('e_piso',-36+i*24,12+j*24,0,90*((i+j*3)%4)) for i in range(4) for j in range(7)]
    for s in(-1,1):
        for k in range(8):y=10+k*20;poe('e_boca' if k in((2,5) if s<0 else(1,6)) else 'e_parede',s*W/2,y,0,-s*90);poe('e_rio',s*W/2,y,0,0 if s<0 else 180)
        for y,z in(((30,20),(130,26)) if s<0 else((70,24),(150,18))):poe('e_toca',s*(W/2-.6),y,z,-s*90,.8)
        poe('e_canos',s*(W/2-.5),80 if s<0 else 98,2,-s*90)
        poe('e_ponte',s*W/2,72 if s<0 else 46,.2,0 if s<0 else 180)
    [poe('e_costela',0,y) for y in(20,60,100,140)];portais(poe,'e_arco','e_parede','e_porta')
    poe('e_cogu',-34,34,0,60,1.05);poe('e_cogu',36,116,0,-70,1.15);poe('e_cogu',-35,146,0,30,.8);poe('e_barris',34,22,0,-60,1.1);poe('e_barris',-33,104,0,70,1.);poe('e_lixo',34,76,0,-70,1.1);poe('e_lixo',34,148,0,-50,1.);poe('e_pato',-49,92,-2.6,30,1.);poe('e_pato',49,66,-2.6,-20,.9);poe('e_ralo',0,72,.15,0,1.2);poe('e_ralo',0,16,.15,0,.8);return L
SOLIDO=('e_cogu','e_barris','e_lixo');BARRA=42
LUZ=[[s*46,22,y,'#ffd27a',46,1.1] for s in(-1,1) for y in(20,60,100,140)]+[[-34,8,34,'#6affd8',34,1.2],[36,8,116,'#6affd8',36,1.2],[-46,6,60,'#a0ff4a',40,1.],[46,6,130,'#a0ff4a',40,1.]]
CEU=('#a8d0b0',.62,3.0,'#e8ffc8')
