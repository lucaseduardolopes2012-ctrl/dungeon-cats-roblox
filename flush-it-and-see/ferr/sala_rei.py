# Trono Real: salao de veludo, vitrais e ouro, com a privada-rei no alto da escadaria
from util import *
OU='ouro_m';MA='marmore_l';VE='velu';VS='velu_e';BR='k#fff8ea';AZ='k#3a4ad0'
g=np.random.RandomState(41)
def flor(p,c,r,M=None): # florao dourado
    M=eul(90) if M is None else M;c=np.array(c,float);[bola(p,c+M@V3(math.cos(a)*r*.55,math.sin(a)*r*.55,.1),(r*.38,r*.38,r*.16),OU,M,2) for a in np.arange(6)*1.0472];bola(p,c+M@V3(0,0,.16),(r*.32,r*.32,r*.24),'k#ff3a5a',M,2)
def _parede(n,tipo):
    p=nova(n);cx(p,(0,.5,23),(20,1,46),VE,.02);moldura(p,1.6,3.2,1.6,MA,20.02);moldura(p,3.5,.6,1.9,OU,20.02);moldura(p,14.2,1.0,1.6,MA,20.02);moldura(p,15,.5,1.8,OU,20.02)
    for x in(-5,5):cx(p,(x,-.2,8.8),(8.6,.8,8.2),MA,.3);C=[(x-3.5,5.4),(x+3.5,5.4),(x+3.5,12.2),(x-3.5,12.2),(x-3.5,5.4)];tubo(p,[(a,-.7,b) for a,b in C],.24,OU,seg=6,n=40,rug=0);flor(p,(x,-.6,8.8),1.9)
    if tipo==0: # tecido com estampa de coroinhas
        for r in range(5):
            for q in range(4):
                x=-7.5+q*5+(r%2)*2.5;z=18.4+r*4.7
                if x>9:continue
                o=V3(x,-.1,z);placa(p,[(-.95,-.6),(.95,-.6),(1.2,.7),(.5,.1),(0,1.1),(-.5,.1),(-1.2,.7)],.22,o,eul(90),OU);[bola(p,o+V3(a,-.12,b),(.2,.14,.2),OU,None,1) for a,b in((-1.2,.8),(0,1.2),(1.2,.8))]
    else: # vitral em arco
        A=[(math.cos(a)*7,math.sin(a)*7) for a in np.linspace(0,3.1416,17)];O=[(7,-15)]+A+[(-7,-15)];placa(p,O,.3,(0,-.2,33),eul(90),'k#241430');Q=[V3(x,-.6,33+z) for x,z in O];tubo(p,Q+[Q[0]],.8,OU,seg=8,n=70,rug=0)
        def vid(P_,m):P_=np.array(P_,float);c=P_.mean(0);placa(p,[tuple(c+(v-c)*.93) for v in P_],.24,(0,-.55,33),eul(90),m,.04)
        n=12
        for i in range(n): # roseta
            a,b=i*6.283/n,(i+1)*6.283/n;vid([(math.cos(a)*2.4,math.sin(a)*2.4),(math.cos(a)*6.2,math.sin(a)*6.2),(math.cos((a+b)/2)*6.4,math.sin((a+b)/2)*6.4),(math.cos(b)*6.2,math.sin(b)*6.2),(math.cos(b)*2.4,math.sin(b)*2.4)],['luz_r','luz_y','luz_z'][i%3])
        vid([(math.cos(a)*2.3,math.sin(a)*2.3) for a in np.arange(12)*.5236],'luz_b')
        for x0,x1,m in((-6.4,-2.3,'luz_z'),(2.3,6.4,'luz_z')):
            for k,(z0,z1) in enumerate(((-14.4,-11.4),(-11.4,-8.6),(-8.6,-6.0))):vid([(x0,z0),(x1,z0),(x1,z1),(x0,z1)],[m,'luz_m','luz_z'][k])
        vid([(-2.1,-14.4),(2.1,-14.4),(2.1,-12.6),(-2.1,-12.6)],'luz_y');vid([(-.4,-12.4),(.4,-12.4),(.4,-9.4),(-.4,-9.4)],'luz_y');vid([(-2,-9.3),(2,-9.3),(1.3,-6.9),(-1.3,-6.9)],'luz_r');[placa(p,q,.2,(0,-.4,33),eul(90),'luz_m',.03) for q in([(-2.1,-12.4),(-.6,-12.4),(-.6,-9.5),(-2.1,-9.5)],[(.6,-12.4),(2.1,-12.4),(2.1,-9.5),(.6,-9.5)])];cx(p,(0,-1.4,17.4),(17,3,1.2),MA,.3)
    moldura(p,41.8,.8,1.6,OU,20.02);moldura(p,43.6,2.6,2.6,MA,20.02);moldura(p,45.5,1.2,3.4,OU,20.02);[cx(p,(-8.5+k*3.4,-2.7,43.4),(1.6,1.2,1.8),BR,.2) for k in range(6)]
def parede():_parede('r_parede',0);_parede('r_vitral',1)
def coluna():
    p=nova('r_coluna');cx(p,(0,0,1.6),(7.6,7.6,3.2),MA,.4);torno(p,(0,0,3.2),[(3.6,0),(3.7,.7),(3.0,1.4),(2.8,2.0)],OU,None,26);n=12;[tubo(p,[(math.cos(a)*2.15,math.sin(a)*2.15,5),(math.cos(a)*2.05,math.sin(a)*2.05,37)],.62,BR if k%2 else MA,seg=7,n=3,rug=0) for k,a in enumerate(np.arange(n)*6.283/n)];torno(p,(0,0,5),[(2.2,0),(2.1,32)],MA,None,18)
    [torno(p,(0,0,z),[(2.7,-.4),(3.0,0),(2.7,.4)],OU,None,26) for z in(12,30)];torno(p,(0,0,36.6),[(2.6,0),(3.0,.6),(2.7,1.2),(3.4,3.2),(4.3,4.6)],OU,None,26);[tubo(p,[(math.cos(a)*2.8,math.sin(a)*2.8,37.6),(math.cos(a)*3.8,math.sin(a)*3.8,40),(math.cos(a)*5.0,math.sin(a)*5.0,40.6),(math.cos(a)*4.8,math.sin(a)*4.8,39.4)],[.8,.7,.45,.2],OU,seg=7,n=9,rug=0) for a in np.arange(8)*.7854];cx(p,(0,0,42.6),(9,9,2.4),MA,.4);cx(p,(0,0,45),(8,8,2.4),OU,.35)
    tubo(p,[(0,-2.6,20),(0,-5.4,19.4),(0,-5.8,21)],.36,OU,seg=8,n=9,rug=0);[(tubo(p,[(0,-5.8,20.4),(x,-5.8,19.8),(x,-5.8,21.6)],.26,OU,seg=7,n=8,rug=0),torno(p,(x,-5.8,21.6),[(.3,0),(.9,.4),(1.0,.8)],OU,None,14),torno(p,(x,-5.8,22),[(.55,0),(.55,2.2),(.001,2.3)],BR,None,12),tubo(p,[(x,-5.8,24.2),(x,-5.8,25),(x+.1,-5.8,26.2)],[.3,.45,.03],Y_,seg=7,n=6,rug=0)) for x in(-2.2,0,2.2)]
Y_='luz_y'
def arco():
    p=nova('r_arco');cx(p,(0,.8,42),(60,1.4,8),VE,.1)
    for s in(-1,1):
        cx(p,(s*18.4,0,2),(7,6,4),MA,.4);[torno(p,(s*(18.4+q*1.7),-.8,4),[(1.4,0),(1.2,1),(1.1,27),(1.5,28.4),(1.8,29)],BR if q else MA,None,20) for q in(-1,1)];cx(p,(s*18.4,0,34.4),(7.4,6.4,2.4),OU,.35);cx(p,(s*18.4,1.4,18),(6,2.4,30),MA,.3);flor(p,(s*18.4,-2.4,18),1.8)
        cx(p,(s*26,.8,21),(9,1.4,42),VE,.1);cx(p,(s*26,-.1,20),(6.4,.5,24),VS,.3);C=[(s*26-3.2,8),(s*26+3.2,8),(s*26+3.2,32),(s*26-3.2,32),(s*26-3.2,8)];tubo(p,[(a,-.5,b) for a,b in C],.3,OU,seg=6,n=40,rug=0)
    cx(p,(0,-.8,39),(45,5.4,7),MA,.5);cx(p,(0,-3.6,39),(33,.6,5),VS,.4);C=[(-16.6,36.4),(16.6,36.4),(16.6,41.6),(-16.6,41.6),(-16.6,36.4)];tubo(p,[(a,-3.9,b) for a,b in C],.36,OU,seg=7,n=60,rug=0);cx(p,(0,-.8,43),(47,6,1.2),OU,.3)
    # coroa gigante
    torno(p,(0,-.6,43.6),[(7.4,0),(7.8,.4),(7.8,3.0),(7.4,3.4),(6.8,3.0),(6.8,.2)],OU,None,34);[(tubo(p,[(math.cos(a)*7.3,-.6+math.sin(a)*7.3,46),(math.cos(a)*8.6,-.6+math.sin(a)*8.6,52)],[1.7,.3],OU,seg=7,n=3,rug=0),bola(p,(math.cos(a)*8.7,-.6+math.sin(a)*8.7,52.6),(.95,.95,.95),'k#ff3a5a' if k%2 else 'k#3aa0ff',None,2)) for k,a in enumerate(np.arange(9)*.698+.35)];[bola(p,(math.cos(a)*7.8,-.6+math.sin(a)*7.8,45.3),(.8,.8,.9),['k#ff3a5a','k#3ad07a','k#3aa0ff'][k%3],None,2) for k,a in enumerate(np.arange(12)*.5236)];torno(p,(0,-.6,46),[(6.8,0),(6.4,3),(3.8,5.4),(.001,6)],VE,None,26)
def porta():
    p=nova('r_porta');cx(p,(7.4,0,17.6),(14.8,1.4,35.2),BR,.3)
    for y in(-1,1):
        for z,h in((9,13.6),(26,16.4)):cx(p,(7.4,y*.7,z),(11.4,.5,h),VE,.3);C=[(1.9,z-h/2+.2),(12.9,z-h/2+.2),(12.9,z+h/2-.2),(1.9,z+h/2-.2),(1.9,z-h/2+.2)];tubo(p,[(a,y*1.0,b) for a,b in C],.34,OU,seg=6,n=40,rug=0);flor(p,(7.4,y*.95,z),2.6,eul(90 if y<0 else -90))
        anel(p,(13.4,y*1.5,17.6),1.2,1.2,.3,OU,eul(90),20,6)
def escada(): # estrado do chefe: 3 degraus largos. topo em z=3
    p=nova('r_estrado')
    for k,(w,d,z) in enumerate(((52,40,.5),(46,35,1.5),(40,30,2.5))):cx(p,(0,(40-d)/2*.0+(k*2.2),z),(w,d,1.0),MA,.15);yf=k*2.2-d/2;cx(p,(0,yf,z+.42),(w+.3,.6,.3),OU,.1);[cx(p,(s*w/2,k*2.2,z+.42),(.6,d+.3,.3),OU,.1) for s in(-1,1)]
    [cx(p,(0,k*2.2-d/2-.0+(1.2 if k<2 else 14.2),z+.6),(13,(2.6 if k<2 else 29),.2),VE,.08) for k,(d,z) in enumerate(((40,.5),(35,1.5),(30,2.5)))];[cx(p,(s*6.3,4.4-.6,3.18),(.6,28.6,.2),OU,.06) for s in(-1,1)]
def trono(): # encosto gigante atras do rei
    p=nova('r_trono');O=[(-9,0),(9,0),(10,18),(7.6,25),(4,27),(0,31),(-4,27),(-7.6,25),(-10,18)];placa(p,O,2.4,(0,0,0),eul(90),OU,.5);placa(p,[(x*.82,1.6+z*.86) for x,z in O],1.0,(0,-1.2,0),eul(90),VE,.4)
    for r in range(5):
        for q in range(4):x=-4.8+q*3.2+(r%2)*1.6;z=5+r*4;(abs(x)<7) and bola(p,(x,-1.8,z),(.5,.3,.5),OU,None,2)
    [(tubo(p,[(s*10,0,0),(s*10.6,0,18),(s*12.6,-.4,23),(s*11,-.8,25.6),(s*9.6,-.6,23.6)],[1.4,1.2,1.0,.8,.5],OU,seg=10,n=22,rug=0),bola(p,(s*10,0,1),(2.2,2.2,1.6),OU,None,2),bola(p,(s*7.6,-.4,26.4),(1.1,1.1,1.1),'k#3aa0ff',None,2)) for s in(-1,1)];bola(p,(0,-1.2,29),(1.9,1.2,2.2),'k#ff3a5a',None,3);[tubo(p,[(math.cos(a)*3,.6,28+math.sin(a)*3),(math.cos(a)*(13 if k%2 else 10.4),.8,28+math.sin(a)*(13 if k%2 else 10.4))],[.6,.05],Y_,seg=5,n=3,rug=0) for k,a in enumerate(np.linspace(.1,3.04,11))]
def tapete():
    p=nova('r_tapete');cx(p,(0,0,.12),(15,20,.3),VE,.06);[cx(p,(s*6.7,0,.26),(.7,20,.16),OU,.04) for s in(-1,1)];[cx(p,(s*5.6,0,.24),(.3,20,.14),OU,.04) for s in(-1,1)];placa(p,[(0,-6),(3.6,0),(0,6),(-3.6,0)],.16,(0,0,.24),np.eye(3),VS,.03);C=[(0,-6),(3.6,0),(0,6),(-3.6,0),(0,-6)];tubo(p,[(a,b,.34) for a,b in C],.2,OU,seg=5,n=24,rug=0,ach=.6)
def lustre():
    p=nova('r_lustre');[anel(p,(0,0,60-k*1.6),.5,.8,.18,OU,eul(90,0,90*(k%2)),12,5) for k in range(12)];torno(p,(0,0,30),[(.001,-2.6),(1,-2),(1.6,-.4),(.8,1.4),(.7,4),(1.8,6),(.8,8),(.6,11)],OU,None,22)
    for R_,z,n in((9.4,33,10),(5.6,37.6,7)):
        for i in range(n):
            a=i*6.283/n;d=V3(math.cos(a),math.sin(a),0);tubo(p,[d*.8+V3(0,0,z-.6),d*R_*.5+V3(0,0,z-2.6),d*R_+V3(0,0,z)],[.42,.34,.3],OU,seg=7,n=12,rug=0);torno(p,d*R_+V3(0,0,z),[(.4,0),(1.2,.5),(1.3,.9)],OU,None,14);torno(p,d*R_+V3(0,0,z+.5),[(.6,0),(.6,2.2),(.001,2.3)],BR,None,10);tubo(p,[d*R_+V3(0,0,z+2.7),d*R_+V3(0,0,z+3.5),d*R_+V3(0,0,z+4.8)],[.34,.52,.03],Y_,seg=7,n=6,rug=0);bola(p,d*R_+V3(0,0,z-1.5),(.4,.4,.8),'k#c8ecff',None,2);b=a+3.1416/n;Q=[d*R_+V3(0,0,z+.2),V3(math.cos(b)*R_*.93,math.sin(b)*R_*.93,z-1.9),V3(math.cos(a+6.283/n)*R_,math.sin(a+6.283/n)*R_,z+.2)];S=suave(Q,9);[bola(p,q,(.27,.27,.27),'k#e8f8ff',None,1) for q in S[1:-1]]
def armadura(): # guarda com desentupidor
    p=nova('r_guarda');A='aco_s';cx(p,(0,0,1),(6.4,6.4,2),MA,.3);cx(p,(0,0,2.2),(5.4,5.4,.5),OU,.12);lad(lambda s:(torno(p,(s*1.15,0,2.6),[(1.1,0),(.9,1),(.8,2.6),(1.1,3.6),(1.1,5.6)],A,None,16),bola(p,(s*1.15,-.7,3.0),(1.0,1.6,.7),A,None,2),bola(p,(s*1.15,-.6,6.2),(.8,.7,.8),OU,None,2),bola(p,(s*2.9,0,13.2),(1.7,1.6,1.5),A,None,2)));torno(p,(0,0,8),[(1.9,0),(1.6,1.4),(2.5,4.4),(2.3,5.8),(1.0,6.6)],A,None,24);torno(p,(0,0,7.8),[(2.7,-1.6),(2.0,.6)],VE,None,22);cx(p,(0,-2.2,11.4),(1.6,.6,2.0),OU,.25);torno(p,(0,0,14.4),[(1.2,0),(1.7,.6),(1.7,2.6),(1.2,3.8),(.001,4.3)],A,None,22);cx(p,(0,-1.4,16),(2.6,.8,.5),'k#1a1420',.12);[cx(p,(x,-1.6,14.9),(.16,.4,.8),'k#1a1420',.04) for x in(-.6,0,.6)];tubo(p,[(0,.2,18.4),(0,.8,20.4),(0,2.6,20.2),(0,3.4,18)],[.4,.9,1.0,.2],VE,seg=8,n=12,rug=0)
    tubo(p,[(-2.9,0,12.6),(-3.9,-.8,10.4),(-3.6,-2.6,9.4)],[.9,.7,.7],A,seg=10,n=9,rug=0);tubo(p,[(2.9,0,12.6),(3.8,-.4,10),(3.0,-1.8,8)],[.9,.7,.7],A,seg=10,n=9,rug=0);bola(p,(-3.6,-2.9,9.4),(.9,.9,.9),OU,None,2);bola(p,(2.9,-2.0,7.8),(.9,.9,.9),OU,None,2);tubo(p,[(-3.6,-2.9,2.4),(-3.6,-2.9,20)],.32,'k#e8a850',seg=8,n=3,rug=0);torno(p,(-3.6,-2.9,20),[(.5,0),(1.8,.8),(2.2,2.2),(1.9,2.2),(.001,1)],'k#ff3a4a',None,22)
def tesouro(): # pilha de moedas, joias, papel de ouro
    p=nova('r_tesouro');esc(p,[elip((0,0,.2),(7.6,5.6,3.0)),elip((-2,.6,1.6),(4,3.4,3.4)),elip((4,-1,.6),(4.4,3.4,2.0))],OU,900,.35)
    for k in range(70):a=g.uniform(0,6.28);r=g.uniform(0,1)**.6;x,y=math.cos(a)*7.8*r,math.sin(a)*5.8*r;z=3.4*math.sqrt(max(0,1-r*r))+(1.2 if x<0 else 0)*(1-r);torno(p,(x,y,z),[(.001,0),(.85,0),(.9,.1),(.85,.22),(.001,.22)],OU,eul(g.uniform(-40,40),g.uniform(-40,40)),12)
    for x,y,z,r,m in((-3,-3,3.8,.9,'k#ff3a5a'),(3.4,-3.4,2.2,.8,'k#3ad07a'),(.6,-4.2,1.8,1.0,'k#3aa0ff'),(6,-.6,2.2,.7,'k#c85af0')):bola(p,(x,y,z),(r,r,r*1.1),m,None,1)
    M=eul(58,0,24);torno(p,(1.4,-1,4.2),[(.9,-1.6),(2.4,-1.6),(2.4,1.6),(.9,1.6),(.9,-1.6)],Y_ if 0 else BR,M,24);torno(p,(-3.4,1,5.6),[(1.8,0),(2,.3),(2,1.4),(1.6,1.5)],OU,eul(14,10),24);[tubo(p,[(-3.4+math.cos(a)*1.9,1+math.sin(a)*1.9,6.6),(-3.6+math.cos(a)*2.3,.8+math.sin(a)*2.3,8.8)],[.55,.1],OU,seg=6,n=3,rug=0) for a in np.arange(7)*.8976]
    cx(p,(6.4,2.6,2.6),(7,4.6,4.4),'madeira_real',.3,eul(0,0,-14));cx(p,(6.8,4.6,6.2),(7,1.2,4.4),'madeira_real',.3,eul(-18,0,-14));[cx(p,(6.4+s*2.6,2.6-s*.6,2.6),(.8,4.9,4.7),OU,.12,eul(0,0,-14)) for s in(-1,1)]
def estandarte():
    p=nova('r_bandeira');tubo(p,[(-5,-.9,0),(5,-.9,0)],.36,OU,seg=8,n=3,rug=0);[bola(p,(s*5.3,-.9,0),(.7,.7,.7),OU,None,2) for s in(-1,1)];nx,ny=11,13;V=[]
    for j in range(ny):
        t=j/(ny-1)
        for i in range(nx):u=i/(nx-1)*2-1;V.append((u*4.4,-1.1-.35*math.sin(u*4+t*3),-t*(18+3.6*(1-abs(u))) ))
    V=np.array(V);F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];p.add(V,F,AZ,V*.3);p.add(V+V3(0,.14,0),[f[::-1] for f in F],AZ,V*.3);[tubo(p,[V[j*nx+i]+V3(0,-.1,0) for j in range(ny)],.2,OU,seg=5,n=24,rug=0) for i in(0,nx-1)];tubo(p,[V[(ny-1)*nx+i]+V3(0,-.1,0) for i in range(nx)],.24,OU,seg=5,n=20,rug=0)
    o=V3(0,-1.7,-9.6);cx(p,o+V3(0,0,2),(3.4,.4,2.6),BR,.2);bola(p,o+V3(0,-.05,-.4),(2.3,.35,1.3),BR,None,2);bola(p,o+V3(0,0,-2.2),(1.3,.3,1.4),BR,None,2);placa(p,[(-1.5,0),(1.5,0),(1.9,1.8),(.8,.9),(0,2.2),(-.8,.9),(-1.9,1.8)],.4,o+V3(0,0,3.8),eul(90),OU)
def candelabro():
    p=nova('r_candelabro');torno(p,(0,0,0),[(2.6,0),(2.6,.5),(1.2,1.2),(.5,2.2),(.4,7),(.9,7.8),(.4,8.6),(.4,13),(.8,13.6)],OU,None,20)
    for x,z in((-3.4,14.4),(-1.8,15.6),(0,16.8),(1.8,15.6),(3.4,14.4)):(x!=0) and tubo(p,[(0,0,12.4),(x*.8,0,12),(x,0,z)],.28,OU,seg=7,n=10,rug=0);torno(p,(x,0,z),[(.3,0),(1.0,.4),(1.05,.8)],OU,None,14);torno(p,(x,0,z+.4),[(.55,0),(.55,2.4),(.001,2.5)],BR,None,12);tubo(p,[(x,0,z+2.8),(x,0,z+3.6),(x,0,z+5)],[.32,.5,.03],Y_,seg=7,n=6,rug=0)
    tubo(p,[(0,0,13),(0,0,17)],.34,OU,seg=7,n=3,rug=0)
def piso():
    p=nova('r_piso');cx(p,(0,0,-.6),(24,24,.9),OU,.01)
    for i in range(4):
        for j in range(4):x,y=-9+i*6,-9+j*6;cx(p,(x,y,-.04),(5.7,5.7,.4),MA if (i+j)%2 else 'k#c8485e',.12)
    for i in range(5):
        for j in range(5):placa(p,[(1,0),(0,1),(-1,0),(0,-1)],.12,(-12+i*6,-12+j*6,.13),np.eye(3),OU,.03) if abs(-12+i*6)<11.5 and abs(-12+j*6)<11.5 else 0
KIT=(parede,coluna,arco,porta,escada,trono,tapete,lustre,armadura,tesouro,estandarte,candelabro,piso)
def tudo():
    for f in KIT:f()
    return P
ZCHEFE=3.1
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('r_piso',-48+i*24,12+j*24) for i in range(5) for j in range(7)]
    for s in(-1,1):
        for k in range(8):y=10+k*20;poe('r_vitral' if k%2 else 'r_parede',s*W/2,y,0,-s*90);(k%4==2) and poe('r_bandeira',s*(W/2-1),y,38,-s*90)
        [poe('r_coluna',s*(W/2-3),k*40,0,-s*90) for k in range(5)];[poe('r_guarda',s*24,y,0,-s*90,1.1) for y in(14,)]
        [poe('r_guarda',s*47,y,0,-s*90,1.15) for y in(60,100)];poe('r_candelabro',s*20,106,0,0,1.1);poe('r_candelabro',s*23.5,152,0,0,1.1)
    for x in(-48,-28,28,48):poe('r_vitral' if abs(x)<40 else 'r_parede',x,160,0,0);poe('r_parede',x,0,0,180)
    poe('r_vitral',-9,160,0,0,1.);poe('r_vitral',9,160,0,0,1.);poe('r_arco',0,2.6,0,180)
    [poe('r_tapete',0,10+k*20,.1) for k in range(5)];poe('r_tapete',0,107,.08,0,1.);poe('r_estrado',0,136);poe('r_trono',0,153,3,0,1.1);[poe('r_lustre',0,y) for y in(40,92)]
    poe('r_tesouro',-42,128,0,40,1.2);poe('r_tesouro',42,126,0,-40,1.2);poe('r_tesouro',-44,38,0,70,.9);poe('r_tesouro',45,80,0,-70,.9);poe('r_tesouro',34,152,0,-10,.9);return L
SOLIDO=('r_guarda','r_tesouro','r_candelabro')
LUZ=[[0,33,40,'#ffd890',64,1.1],[0,33,92,'#ffd890',64,1.1],[0,24,146,'#ffc86a',46,1.2]]+[[s*46,22,y,'#ffcf90',36,.9] for s in(-1,1) for y in(40,80,120)]
CEU=('#ffdcc8',.65,3.6,'#ffe2b0')
CAM=dict(fundo=((0,86,12),(0,150,18),24))
