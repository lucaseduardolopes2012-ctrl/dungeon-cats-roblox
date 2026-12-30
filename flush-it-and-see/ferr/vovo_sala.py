# Banheiro da Vovo: kit do cenario. 1 unidade = 1 stud. Sala 112 x 160, parede de 46
from util import *
import util
K='k#17122a';BRC='k#fffaf4';ROSA='k#ff9cc0';ROSE='k#e85a90';CRE='k#ffeed8';DOU='ouro_m';VERD='k#8fd0b8'
def cx(p,c,s,m,b=.12,M=None):caixa(p,c,s,m,M,b,meio=False)
def moldura(p,z,h,prof,m,w,x0=0): # friso corrido
    cx(p,(x0,-prof/2,z),(w,prof,h),m,min(.25,h*.35))
def parede(): # modulo de 20: rodape, azulejo em relevo, friso, papel de parede, coroa
    p=nova('v_parede');W=20.8;cx(p,(0,.5,23),(20.,1,46),CRE,.02);moldura(p,1.2,2.4,.9,BRC,W);moldura(p,2.7,.5,1.2,ROSE,W)
    for j in range(4):
        for i in range(5):
            x=-8+i*4;z=5.+j*3.9;cor=ROSA if (i+j)%2 else BRC;cx(p,(x,-.14,z),(3.78,.5,3.68),cor,.22)
            if (i+j)%2==0 and j in(1,2):[bola(p,(x+math.cos(a)*.62,-.42,z+math.sin(a)*.62),(.42,.10,.42),'k#ff7aa8',None,1) for a in np.arange(5)*1.2566+.31];bola(p,(x,-.50,z),(.34,.10,.34),'k#ffd23a',None,1)
    moldura(p,19.4,.9,1.1,ROSE,W);moldura(p,20.3,.9,1.7,BRC,W);moldura(p,21.,.4,1.0,DOU,W)
    for i in range(5):x=-8+i*4;cx(p,(x,-.03,31.5),(2.0,.16,20.4),'k#ffd6e4',.02);[(tubo(p,[(x+2,-.12,z-1.1),(x+2.25,-.14,z)],[.07,.07],'k#5ab07a',seg=5,n=3,rug=0),[bola(p,(x+2.25+math.cos(a)*.42,-.14,z+.35+math.sin(a)*.42),(.30,.07,.30),'k#f07aa6',None,1) for a in np.arange(5)*1.2566],bola(p,(x+2.25,-.20,z+.35),(.22,.08,.22),'k#ffd23a',None,1)) for z in (24.5+(i%2)*2.6,30+(i%2)*2.6,35.5+(i%2)*2.6) if x+2.5<9.9]
    moldura(p,42.4,.7,1.0,DOU,W);moldura(p,43.6,1.7,1.9,BRC,W);moldura(p,45.2,1.6,3.0,ROSA,W)
def janela(): # janela em arco com cortina, no lugar de um modulo
    p=nova('v_janela');M=eul(90)
    A=[(math.cos(a)*6.2,math.sin(a)*6.2) for a in np.linspace(0,3.1416,17)];O=[(6.2,-8.5)]+A+[(-6.2,-8.5)];placa(p,O,.25,(0,-1.15,31),M,'luz_j')
    C=[V3(x,-1.45,31+z) for x,z in O];tubo(p,C+[C[0]],.62,BRC,seg=8,n=60,rug=0);tubo(p,[(0,-1.45,22.5),(0,-1.45,37.2)],.32,BRC,seg=6,n=3,rug=0);[tubo(p,[(-6.1,-1.45,z),(6.1,-1.45,z)],.32,BRC,seg=6,n=3,rug=0) for z in(27,31.2)];cx(p,(0,-2.4,22.0),(15.4,3.6,1.0),BRC,.3)
    tubo(p,[(-9.6,-3.2,39.6),(9.6,-3.2,39.6)],.34,DOU,seg=9,n=3,rug=0);lad(lambda s:bola(p,(s*9.8,-3.2,39.6),(.75,.75,.75),DOU,None,2))
    for s in(-1,1): # cortina presa no meio
        nx,ny=26,12;V=[];G=[]
        for j in range(ny):
            v=j/(ny-1);z=39.3-19*v;ab=1-.55*math.sin(min(1,v*1.55)*math.pi/2)**2+(.38*(v-.65)/.35 if v>.65 else 0)
            for i in range(nx):u=i/(nx-1);x=9.4-u*7.6*ab;V.append((s*x,-3.1-.55*math.sin(u*22+.6*v)-.25*v,z-.35*abs(math.sin(u*11))*(j==ny-1)));G.append((u*4,v*3,0))
        F=[[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i] for j in range(ny-1) for i in range(nx-1)];F=F if s>0 else [f[::-1] for f in F];V=np.array(V);p.add(V,F,'k#ff6a9e',G);p.add(V+V3(0,.12,0),[f[::-1] for f in F],'k#c83a70',G);tubo(p,[(s*9.6,-3.9,27.),(s*7.2,-4.2,26.6),(s*5.6,-3.4,27.4)],.42,DOU,seg=8,n=9,rug=0)
    nx=40;V=[(-9.8+19.6*i/(nx-1),-3.9-.45*math.sin(i*1.1),40.2-(0 if j==0 else 4.2+.9*abs(math.sin(i*.40)))) for j in range(2) for i in range(nx)];p.add(V,[[i+1,i,nx+i,nx+i+1] for i in range(nx-1)],'croche',np.array(V)*.4)
    for x in(-4,.2,4.2):torno(p,(x,-3.0,22.5),[(.75,0),(1.0,1.5),(1.12,1.55),(1.1,1.85),(.001,1.75)],'k#d86a3a',None,14);[tubo(p,[(x,-3,24.1),(x+math.cos(a)*.6,-3+math.sin(a)*.6,25.4),(x+math.cos(a)*1.25,-3+math.sin(a)*1.1,25.7)],[.13,.24,.03],'k#4ab06a',seg=5,n=6,rug=0) for a in np.arange(7)*.9];bola(p,(x,-3.1,26.2),(.62,.62,.55),['k#ff4a6a','k#ffd23a','k#b86af0'][int(x)%3],None,2)
def coluna():
    p=nova('v_coluna');cx(p,(0,0,2),(5.4,5.4,4),BRC,.3);cx(p,(0,0,4.3),(4.6,4.6,.7),ROSE,.2);cx(p,(0,0,22),(3.8,3.8,35),CRE,.35);[cx(p,(0,-1.95,z),(2.4,.25,13.),'k#ffd6e4',.1) for z in(13,30)];cx(p,(0,0,39.6),(4.8,4.8,.8),DOU,.2);cx(p,(0,0,41),(5.6,5.6,2.0),BRC,.35);cx(p,(0,0,44),(6.6,6.6,4.0),ROSA,.4)
    tubo(p,[(0,-2,24),(0,-4.4,23.4),(0,-4.8,25.2)],.28,DOU,seg=8,n=9,rug=0);torno(p,(0,-4.8,25.2),[(.4,0),(1.0,.3),(1.1,.6)],DOU,None,16);torno(p,(0,-4.8,25.9),[(2.0,0),(1.95,.12),(1.15,3.3),(1.1,3.3)],'luz_q',None,20);anel(p,(0,-4.8,25.95),2.0,2.0,.16,'croche',None,22,6);[bola(p,(math.cos(a)*2.0,-4.8+math.sin(a)*2.0,25.6),(.24,.24,.3),'croche',None,1) for a in np.arange(14)*.4488]
def arco(): # porta de entrada: arco com cortina de tampa e placa
    p=nova('v_arco');cx(p,(0,0,41),(60,3,10),CRE,.1)
    for s in(-1,1):cx(p,(s*17.5,0,18),(5,4.6,36),'madeira_v',.35);cx(p,(s*17.5,0,1.8),(6.2,5.8,3.6),'madeira_e',.4);cx(p,(s*17.5,-2.5,19),(2.6,.5,26),'madeira_e',.2);cx(p,(s*17.5,0,35.6),(6.4,6.0,1.6),DOU,.3)
    cx(p,(0,0,38.6),(43,5.4,5.0),'madeira_v',.5);cx(p,(0,-2.9,38.6),(33,.7,3.4),'madeira_e',.3);tubo(p,[(-21,-.0,41.6),(-10,0,43.6),(0,0,47.2),(10,0,43.6),(21,0,41.6)],[.9,1.2,1.7,1.2,.9],'madeira_v',seg=10,n=24,rug=0);tor_=[(.001,.9),(1.6,.8),(2.6,.3),(2.9,-.2)];torno(p,(0,-1.2,45.0),tor_,DOU,eul(90),26);bola(p,(0,-2.0,45.0),(1.5,.7,1.5),'k#ff4a7a',None,2)
def porta(): # uma folha, dobradica em x=0, igual dos dois lados
    p=nova('v_porta');cx(p,(7.4,0,17.6),(14.8,1.2,35.2),'k#ffb6d0',.3)
    for y in(-1,1):[cx(p,(7.4,y*.7,z),(10.6,.6,h),'k#ffd6e4',.4) for z,h in((9.5,13),(25.5,15))];bola(p,(13.4,y*1.4,17.5),(.95,.95,.95),DOU,None,2);[bola(p,(7.4,y*1.0,z),(1.8,.3,2.2),ROSE,None,2) for z in(9.5,25.5)]
def penteadeira():
    p=nova('v_pente');cx(p,(0,0,10.6),(26,9.5,1.3),BRC,.4);cx(p,(0,0,9.7),(25,9,.7),DOU,.2)
    for s in(-1,1):
        cx(p,(s*9.4,0,5.4),(6.6,8.4,8),'k#ffb6d0',.4);[(cx(p,(s*9.4,-4.3,z),(5.6,.6,2.2),BRC,.2),bola(p,(s*9.4,-4.9,z),(.42,.42,.42),DOU,None,2)) for z in(3.0,5.5,8.0)];[tubo(p,[(s*(9.4+q*2.7),y,1.6),(s*(9.4+q*3.1),y*1.05,.0)],[.55,.32],DOU,seg=8,n=4,rug=0) for q in(-1,1) for y in(-3.4,3.4)]
    M=eul(90);T=[(math.cos(a)*6.2,math.sin(a)*8.0) for a in np.arange(40)*.15708];placa(p,T,.3,(0,3.4,21),M,'k#c4ecff');C=[V3(x,3.1,21+z) for x,z in T];tubo(p,C+[C[0]],.85,DOU,seg=9,n=60,rug=0);[bola(p,V3(math.cos(a)*7.1,2.9,21+math.sin(a)*8.9),(.62,.62,.62),'luz_q',None,2) for a in np.linspace(-.35,3.49,11)];[tubo(p,[(math.cos(a)*1.0*s,3.0,29.6),(s*(2.2+q),3.0,31.2+q*.4),(s*(1.2+q*2),3.0,32.4-q)],[.5,.42,.05],DOU,seg=7,n=9,rug=0) for s in(-1,1) for q in(0,1.3) for a in(0,)];tubo(p,[(-3.4,3.0,24.6),(-1.0,3.0,17.4)],[.5,.5],'luz_j',seg=5,n=3,rug=0,ach=.2)
    def frasco(x,y,c,h,r,c2=DOU):torno(p,(x,y,11.2),[(r*.8,0),(r,.2),(r,h*.6),(r*.4,h*.72),(.001,h*.72)],c,None,16);bola(p,(x,y,11.2+h*.86),(r*.5,r*.5,r*.5),c2,None,2)
    frasco(-9.6,-1.4,'k#b86af0',4.4,1.5);frasco(-6.4,-2.2,'k#5ad0c0',3.2,1.2);frasco(-7.4,1.2,'k#ff7ab0',5.4,1.3);torno(p,(7.0,-1.6,11.2),[(1.1,0),(1.1,2.6),(.95,2.6),(.95,3.0),(.001,3.0)],DOU,None,18);torno(p,(7.0,-1.6,14.2),[(.8,0),(.8,1.6),(.45,2.5),(.001,2.6)],'k#e8203a',None,16)
    cx(p,(10.6,.8,12.9),(3.2,2.6,3.4),'k#ffd6e4',.3);[tubo(p,[(10.6+q*.5,.8,14.5),(10.6+q*1.6,.4,16.6)],[.5,.2],'croche',seg=6,n=3,rug=0) for q in(-1,0,1)];tubo(p,[(2.0,-2.0,11.6),(5.0,-2.8,11.6)],[.34,.34],'madeira_v',seg=8,n=3,rug=0);cx(p,(.4,-1.6,11.9),(3.6,2.0,.9),'madeira_v',.4);[tubo(p,[(-.9+i*.5,-2.2+j*.6,12.2),(-.9+i*.5,-2.2+j*.6,13.1)],[.08,.06],BRC,seg=4,n=3,rug=0) for i in range(6) for j in range(3)]
    p2=nova('v_banco');torno(p2,(0,0,0),[(2.6,5.2),(3.4,5.4),(3.6,6.0),(3.3,6.7),(1.5,7.1),(.001,7.2)],ROSE,None,24);[bola(p2,(math.cos(a)*3.5,math.sin(a)*3.5,5.3),(.4,.4,.6),'croche',None,1) for a in np.arange(18)*.349];[tubo(p2,[(math.cos(a)*2.2,math.sin(a)*2.2,5.3),(math.cos(a)*2.0,math.sin(a)*2.0,2.6),(math.cos(a)*3.0,math.sin(a)*3.0,0)],[.45,.34,.42],DOU,seg=8,n=8,rug=0) for a in np.arange(4)*1.5708+.785]
def banheira_():
    p=nova('v_banheira');M=np.diag([2.0,1.,1.]);torno(p,(0,0,2.4),[(.001,0),(3.2,.2),(4.4,2.0),(5.0,6.0),(5.7,6.6),(5.8,7.2),(5.3,7.5),(4.7,6.6),(4.2,5.2),(.001,5.2)],BRC,M,40);torno(p,(0,0,2.4),[(4.72,3.0),(4.86,3.0),(5.0,4.4),(4.9,4.4)],ROSA,M,40)
    for sx in(-1,1):
        for sy in(-1,1):o=V3(sx*6.2,sy*2.9,0);tubo(p,[o+V3(0,0,3.8),o+V3(sx*.9,sy*.7,2.4),o+V3(sx*.4,sy*.3,.9),o+V3(sx*.9,sy*.8,.5)],[1.0,.85,.55,.75],DOU,seg=9,n=10,rug=0)
    g=np.random.RandomState(2);[bola(p,(g.uniform(-8,8),g.uniform(-3.2,3.2),8.6+g.uniform(0,1.6)),(k,k,k*.9),'k#f2fbff',None,2) for k in g.uniform(.9,2.1,30)];tubo(p,[(10.6,0,9.6),(10.6,0,13.4),(8.6,0,14.),(8.2,0,12.6)],.55,DOU,seg=10,n=14,rug=0);[(tubo(p,[(10.6,s*.4,11),(10.6,s*1.7,11)],.28,DOU,seg=7,n=3,rug=0),bola(p,(10.6,s*1.9,11),(.6,.6,.6),BRC,None,2)) for s in(-1,1)]
    tubo(p,[(10.6,0,13.4),(10.6,0,27),(9.4,0,29),(6.6,0,28.6)],.36,DOU,seg=9,n=16,rug=0);torno(p,(6.2,0,28.3),[(.4,.4),(2.0,-.3),(2.0,-.7),(.001,-.7)],DOU,None,22);C=[(math.cos(a)*11.4-.4,math.sin(a)*6.2,27.) for a in np.linspace(0,6.283,33)];tubo(p,C,.24,DOU,seg=7,n=60,rug=0)
    nx,ny=54,8;V=[];G=[] # cortina do box
    for j in range(ny):
        v=j/(ny-1)
        for i in range(nx):u=i/(nx-1);a=math.radians(100+150*u);r=1+.05*math.sin(u*64)*(.5+.7*v);V.append((math.cos(a)*11.4*r-.4,math.sin(a)*6.2*r,26.6-19.2*v));G.append((u*6,v*3,0))
    F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];V=np.array(V);p.add(V,F,'k#8fdcff',G);p.add(V*V3(.985,.985,1),[f[::-1] for f in F],'k#6ab8e8',G);[bola(p,V[j*nx+i]*V3(1.012,1.02,1),(.75,.3,.75),'k#ffffff',eul(0,0,math.degrees(math.atan2(V[j*nx+i][1],V[j*nx+i][0]))+90),1) for j in(1,3,5) for i in range(4+2*(j//2%2),nx-3,7)]
def armario(): # estante de toalhas e bibelos
    p=nova('v_estante');[cx(p,(s*7.2,0,14),(1.0,6,28),'madeira_v',.25) for s in(-1,1)];cx(p,(0,2.7,14),(14,.6,28),'madeira_e',.1);[cx(p,(0,0,z),(14.4,6.2,.9),'madeira_v',.2) for z in(1.6,8.4,15.2,22.)];cx(p,(0,0,28.4),(17,7.6,1.4),'madeira_v',.4);tubo(p,[(-8,0,29.2),(-3,0,30.2),(0,0,32),(3,0,30.2),(8,0,29.2)],[.5,.7,1.0,.7,.5],'madeira_v',seg=9,n=18,rug=0)
    for z,L in((2.1,((-4,'k#ff8ab4',3),(1.2,'k#8fd8ff',2),(4.9,'k#ffe08a',4))),(15.7,((-4.4,'k#c4a0f4',4),(4.2,'k#ff8ab4',3)))):
        for x,c,n in L:[(cx(p,(x,-.4,z+.7+k*1.25),(3.6,4.4,1.15),c if k%2==0 else BRC,.5)) for k in range(n)]
    [torno(p,(x,-.6,8.9),[(.34*1.4,.0),(1.45,0),(1.5,.2),(1.5,2.5),(1.4,2.7),(.48,2.7),(.48,0)],BRC,None,18) for x in(-5,-1.8)];torno(p,(-3.4,-.6,11.6),[(.48,.0),(1.45,0),(1.5,.2),(1.5,2.5),(1.4,2.7),(.48,2.7),(.48,0)],BRC,None,18)
    def gato(x,z,c,k): # bibelo de porcelana
        o=V3(x,-.6,z);bola(p,o+V3(0,0,1.3*k),(1.05*k,.95*k,1.35*k),c,None,2);bola(p,o+V3(0,-.25*k,3.0*k),(.95*k,.85*k,.85*k),c,None,2);lad(lambda s:(tubo(p,[o+V3(s*.55*k,-.2*k,3.5*k),o+V3(s*.72*k,-.2*k,4.3*k)],[.36*k,.03],c,seg=5,n=3,rug=0),bola(p,o+V3(s*.36*k,-1.0*k,3.1*k),(.13*k,.07*k,.17*k),K,None,1)));bola(p,o+V3(0,-1.1*k,2.82*k),(.12*k,.08*k,.09*k),'k#ff6a90',None,1);tubo(p,[o+V3(.8*k,.4*k,.6*k),o+V3(1.6*k,.2*k,1.5*k),o+V3(1.3*k,0,2.4*k)],[.25*k,.22*k,.12*k],c,seg=6,n=7,rug=0)
    gato(3.6,8.9,BRC,1.25);gato(-.2,15.7,'k#ffb84a',1.0);gato(-3.6,22.5,'k#9aa4c8',1.0);torno(p,(2.6,-.4,22.5),[(1.0,0),(1.6,1.0),(1.4,2.2),(.7,2.9),(1.0,3.5)],'k#5aa0e8',None,18);[tubo(p,[(2.6,-.4,25.6),(2.6+math.cos(a)*1.3,-.4+math.sin(a)*1.1,27.4)],[.12,.08],'k#4ab06a',seg=5,n=3,rug=0) for a in np.arange(6)*1.047]
def la(): # cesto de trico
    p=nova('v_la');torno(p,(0,0,0),[(5.2,0),(6.4,3.0),(6.9,6.2),(7.2,6.4),(6.9,6.8),(6.3,6.2),(5.8,4.0),(.001,4.0)],'madeira_v',None,30);[anel(p,(0,0,z),5.5+z*.235,5.5+z*.235,.30,'madeira_e',None,36,6) for z in(1.2,2.7,4.2,5.6)]
    for c,r,m in(((-2.2,-1.6,7.2),3.4,'la_r'),((2.9,-.6,6.9),3.0,'la_a'),((.2,2.6,7.6),2.9,'k#ffd86a')):
        c=np.array(c);bola(p,c,(r,)*3,m,None,3);g=np.random.RandomState(int(r*10));[anel(p,c,r*1.015,r*1.015,.17,m,base(nz(g.normal(size=3))),26,5) for _ in range(9)]
    [(tubo(p,[a,b],[.26,.26],DOU,seg=8,n=3,rug=0),bola(p,b,(.7,.7,.7),'k#ff4a7a',None,2)) for a,b in((V3(-3.4,-2.8,5.6),V3(5.4,1.8,15.6)),(V3(3.6,-2.2,5.6),V3(-5.0,1.4,15.2)))];tubo(p,[(-2.4,-4.6,6.0),(-4.2,-7.4,3.0),(-3.0,-9.0,.25),(1.0,-10.4,.25),(3.0,-13,.25),(-1,-15,.25),(-4,-13.4,.25)],.24,'la_r',seg=7,n=40,rug=0)
def tapete():
    p=nova('v_tapete');R0=20.;torno(p,(0,0,0),[(R0,.02),(R0,.38),(R0-.5,.5),(.001,.5)],'k#ffd0e0',None,64)
    for r,c,w in((18.6,ROSE,.55),(16.8,BRC,.75),(14.6,'k#8fd8ff',.55),(12.6,BRC,.75),(10.2,'k#ffd86a',.6),(5.0,ROSE,.6)):anel(p,(0,0,.45),r,r,w,c,None,64,6,ach=.35)
    for i in range(12):a=i*.5236;c=V3(math.cos(a)*14.6*.52,math.sin(a)*14.6*.52,.5);[bola(p,c+V3(math.cos(q)*.95,math.sin(q)*.95,0),(.72,.72,.16),'k#ff7aa8',None,1) for q in np.arange(5)*1.2566];bola(p,c+V3(0,0,.08),(.6,.6,.18),'k#ffd23a',None,1)
    for i in range(36):a=i*.17453;bola(p,(math.cos(a)*(R0+.4),math.sin(a)*(R0+.4),.22),(1.55,1.55,.24),BRC,None,1)
def varal(): # varal cruzando a sala, com roupa intima da vovo
    p=nova('v_varal');f=lambda x:43.5-4.2*(1-(x/52)**2);C=[(x,0,f(x)) for x in np.linspace(-54,54,25)];tubo(p,C,.16,'k#e8d8c0',seg=5,n=40,rug=0)
    def pano(x,w,h,c,forma=None):
        nx,ny=13,8;V=[];G=[]
        for j in range(ny):
            v=j/(ny-1)
            for i in range(nx):u=i/(nx-1)*2-1;ww=w/2*(forma(v) if forma else 1);V.append((x+u*ww,.30*math.sin(u*5+v*2),f(x+u*ww)-.1-h*v-(.5*abs(math.sin(u*9)) if j==ny-1 else 0)));G.append((u*2,v*2,0))
        F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];V=np.array(V);p.add(V,F,c,G);p.add(V+V3(0,.1,0),[q[::-1] for q in F],c,G);[cx(p,(x+s*w*.42,0,f(x+s*w*.42)+.1),(.34,.6,1.3),'madeira_v',.08) for s in(-1,1)]
    def ceroula(x,c): # calcola gigante com bolinha
        pano(x,11,4.4,c);[pano_(x+s*2.85,c,s) for s in(-1,1)]
    def pano_(x,c,s):
        z=f(x)-4.2;torno(p,(x,0,z),[(2.7,.4),(2.75,-2.2),(2.3,-4.0),(2.9,-4.8)],c,np.diag([1,.32,1]),20);torno(p,(x,0,z-4.0),[(2.35,.3),(2.5,0),(2.35,-.3)],ROSE,np.diag([1,.36,1]),18);[bola(p,(x+q,-.86,z-h),(.42,.12,.42),'k#ff6a9e',None,1) for q,h in((-1.1,.4),(1.0,.9),(-.2,2.2),(1.2,2.9),(-1.3,3.0))]
    pano(-38,9,11,'k#8fd8ff');ceroula(-23,BRC);pano(-8.5,7.5,8,'k#ffe08a');pano(6,10,12.5,'k#ff9cc0');ceroula(22,'k#ffe4ee');pano(37,8,9,'k#b8f0c8')
def lustre():
    p=nova('v_lustre');tubo(p,[(0,0,46),(0,0,37)],.22,DOU,seg=6,n=3,rug=0);torno(p,(0,0,33),[(.001,-.8),(1.0,-.3),(1.4,.8),(.6,2.0),(.4,4.2)],DOU,None,18)
    for i in range(6):a=i*1.047;d=V3(math.cos(a),math.sin(a),0);tubo(p,[d*1.0+V3(0,0,34),d*3.6+V3(0,0,32.2),d*5.4+V3(0,0,33.6)],.26,DOU,seg=7,n=10,rug=0);torno(p,d*5.4+V3(0,0,33.6),[(.6,0),(1.0,.4)],DOU,None,12);torno(p,d*5.4+V3(0,0,34.2),[(1.7,0),(1.0,2.4)],'luz_q',None,14);anel(p,d*5.4+V3(0,0,34.2),1.7,1.7,.14,'croche',None,14,5)
def quadro(): # retrato de familia: uma privada
    p=nova('v_quadro');cx(p,(0,-.3,0),(9.4,.6,11.6),'k#6ab0a0',.05);T=[(-5,-6),(5,-6),(5,6),(-5,6),(-5,-6)];[tubo(p,[(a[0],-.6,a[1]),(b[0],-.6,b[1])],.72,DOU,seg=8,n=3,rug=0) for a,b in zip(T,T[1:])];[bola(p,(x,-.8,z),(1.0,.7,1.0),DOU,None,2) for x in(-5,5) for z in(-6,6)];cx(p,(0,-.8,1.0),(4.2,.5,3.4),BRC,.4);bola(p,(0,-.95,-1.4),(3.0,.5,1.6),BRC,None,2);bola(p,(0,-.9,-3.4),(1.7,.4,1.5),BRC,None,2);lad(lambda s:(bola(p,(s*.95,-1.2,1.3),(.7,.3,.8),'luz_b',None,2),bola(p,(s*.9,-1.45,1.2),(.32,.16,.4),K,None,1)));tubo(p,[(-.9,-1.4,-1.5),(0,-1.45,-1.95),(.9,-1.4,-1.5)],.12,K,seg=5,n=7,rug=0);torno(p,(0,-1.0,3.2),[(1.9,0),(1.6,.9),(.9,1.5),(.001,1.6)],'k#b45af0',None,14)
def gosma(): # raizes mutantes subindo pela parede: conta a historia
    p=nova('v_gosma');g=np.random.RandomState(9)
    for i in range(9):
        x=g.uniform(-8,8);C=[V3(x,-2.6,0)];[C.append(C[-1]+V3(g.uniform(-2.2,2.2),0 if k else 1.4,g.uniform(2.4,4.6))) for k in range(5)];tubo(p,C,[1.1,.85,.62,.42,.25,.05],'k#7a3ad0',seg=8,n=22,rug=0);S=suave(C,14);[(bola(p,S[k]+V3(g.uniform(-.5,.5),-.5,0),(r,r*.8,r),'luz_v',None,1)) for k,r in zip(range(2,13,3),g.uniform(.3,.75,4))]
    [torno(p,(g.uniform(-9,9),g.uniform(-6,-3),0),[(r,0),(r*.92,.25),(r*.5,.45),(.001,.5)],'luz_v',np.diag([1.4,1,1]),18) for r in g.uniform(1.2,2.8,5)]
def rolo():p=nova('v_rolo');torno(p,(0,0,0),[(1.5,.2),(4.4,.2),(4.8,.7),(4.8,6.4),(4.4,6.9),(1.5,6.9),(1.5,.2)],BRC,None,30);torno(p,(0,0,0),[(1.55,6.92),(1.2,6.92),(1.2,.2)],'k#c89a6a',None,18)
def piso():
    p=nova('v_piso');L=8. # placa de 24: losango rosa e preto entre pecas brancas, com rejunte de verdade
    cx(p,(0,0,-.5),(24,24,.9),'k#c49aa8',.01)
    for i in range(3):
        for j in range(3):
            x,y=(i-1)*L,(j-1)*L;q=L/2-.12;c=1.55;placa(p,[(q-c,-q),(q,-q+c),(q,q-c),(q-c,q),(-q+c,q),(-q,q-c),(-q,-q+c),(-q+c,-q)],.30,(x,y,.0),None or np.eye(3),BRC if (i+j)%2 else 'k#ffe2ec')
            r=1.52;placa(p,[(r,0),(0,r),(-r,0),(0,-r)],.30,(x+L/2-L*(i==2)*3 if 0 else x-L/2,y-L/2,.0),np.eye(3),ROSE)
KIT=(parede,janela,coluna,arco,porta,penteadeira,banheira_,armario,la,tapete,varal,lustre,quadro,gosma,rolo,piso)
def tudo():
    for f in KIT:f()
    return P

def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('v_piso',-48+i*24,12+j*24) for i in range(5) for j in range(7)]
    for s in(-1,1):
        for k in range(8):y=10+k*20;poe('v_parede',s*W/2,y,0,-s*90);(k%4==1) and poe('v_janela',s*(W/2-.1),y,0,-s*90)
        [poe('v_coluna',s*(W/2-1.6),k*40,0,-s*90) for k in range(5)]
        [poe('v_quadro',s*(W/2-1),y,31,-s*90,1.15) for y in((70,50.5,130) if s<0 else(70,130,10.5))]
    portais(poe,'v_arco','v_parede','v_porta');[poe('v_coluna',s*30,158.4) for s in(-1,1)]
    poe('v_pente',-49,72,0,90,1.12);poe('v_banco',-39,70,0,20,1.15);poe('v_banheira',42,66,0,-74,1.2);poe('v_estante',-51,112,0,90,1.15);poe('v_estante',51.5,28,0,-90,1.1);poe('v_la',-44,24,0,40,1.05);poe('v_rolo',47,103);poe('v_rolo',39,107,0,30);poe('v_rolo',43.5,104.5,6.9,12)
    poe('v_tapete',0,60,.35,0,1.15);poe('v_tapete',0,132,.35,15,.9);poe('v_varal',0,62);poe('v_varal',0,112,0,180);[poe('v_lustre',x,y,5) for x,y in((-24,40),(24,40),(-24,92),(24,92))]
    poe('v_gosma',-28,157,0,0,1.3);poe('v_gosma',30,157,0,0,1.2);poe('v_gosma',W/2-3,122,0,-90,1.1);return L
SOLIDO=('v_pente','v_banheira','v_estante','v_la','v_rolo','v_banco');LUZ=[[x,33,y,'#ffbf7a',60,1.1] for x in(-24,24) for y in(40,92)]+[[s*49,27,y,'#ffc890',36,.8] for s in(-1,1) for y in(40,80,120)]+[[0,8,150,'#8affd0',40,1.2]]
