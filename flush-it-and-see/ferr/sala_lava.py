# Banheiro de lava: ilha de basalto no meio de um lago, canos derretendo e um portal de boca de privada
from util import *
BA='basal';BL='basal_l';LV='luz_f';FE='k#3a3038';VE='k#c8402a'
g=np.random.RandomState(21)
def hexa(p,x,y,z,r,h,mat,top=None): # coluna de basalto
    t=g.uniform(0,1);O=[(math.cos(a)*r,math.sin(a)*r) for a in np.arange(6)*1.0472+t];placa(p,O,h,(x,y,z),np.eye(3),mat,.12)
def rocha(p,c,s,mat=BA,n=2,c_=9):pedra(p,c,s,mat,n=n,cortes=c_)
def fenda(p,C,w): # rachadura acesa
    tubo(p,C,w,LV,seg=5,n=len(C)*3,rug=0,ach=.35)
def _parede(n,tipo):
    p=nova(n);cx(p,(0,1.2,21),(20,1,50),'k#2c1c22',.02)
    for r,(zt,yy) in enumerate(((46,-.2),(34,-1.6),(22,-2.8),(11,-4.0))):
        for k in range(6):
            x=-8.6+k*3.45+(r%2)*.9
            if abs(x)>9.6 or (tipo and abs(x)<4.4 and r>0 and zt>9):continue
            h=zt+g.uniform(-3.4,2.2);O=[(math.cos(a)*2.05,math.sin(a)*2.05) for a in np.arange(6)*1.0472+g.uniform(-.1,.1)];placa(p,O,h+6,(x,yy,h/2-3),np.eye(3),BA if (k+r)%3 else BL,.16)
    for x0,z0 in((-6.8,30),(6.4,26)) if tipo else ((-5,33),(3.4,27),(7.6,38)):C=[V3(x0,-2.0,z0)];[C.append(C[-1]+V3(g.uniform(-1.6,1.6),-.35,-g.uniform(2,3.4))) for _ in range(5)];fenda(p,C,[.12,.36,.42,.3,.2,.05])
    if tipo: # cascata de lava saindo de uma carranca
        V=[];nx,ny=9,16
        for j in range(ny):
            t=j/(ny-1);z=30-33*t**1.25;y=-3.0-2.6*min(1,t*4)-1.4*t
            for i in range(nx):u=i/(nx-1)*2-1;V.append((u*(2.7+.5*math.sin(t*7)+1.4*max(0,t-.75)*3),y-.8*(1-u*u)-.25*math.sin(u*8+t*9),z))
        V=np.array(V);F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];p.add(V,F,LV,V*.2)
        o=V3(0,-3.0,33);[rocha(p,o+V3(*c),s,m) for c,s,m in(((0,.6,4),(5.4,3.4,4.2),BL),((-4.2,-.4,1),(2.2,2.8,3),BA),((4.2,-.4,1),(2.2,2.8,3),BA),((0,-1.6,5.6),(4.6,2,1.4),BA))];lad(lambda s:(bola(p,o+V3(s*2,-2.6,3.6),(1.1,.7,.9),'luz_y',None,2),bola(p,o+V3(s*1.9,-3.2,3.5),(.35,.25,.7),FE,None,1),tubo(p,[o+V3(s*3.4,-.6,6),o+V3(s*5.4,-1.2,8),o+V3(s*5.2,-1.6,11)],[1.0,.7,.05],'osso',seg=8,n=8,rug=0)));[tubo(p,[o+V3(x,-2.4,1.4),o+V3(x,-3.0,-1.4)],[.55,.05],'osso',seg=7,n=3,rug=0) for x in(-3,-1.6,1.6,3)]
    [rocha(p,(x,g.uniform(-1.4,.4),46+g.uniform(-.6,1.4)),(3.4,2.8,2.4),BL if k%2 else BA) for k,x in enumerate((-8,-4,.2,4.4,8.4))]
def parede():_parede('l_parede',0);_parede('l_cascata',1)
def lago(): # margem do lago: x local 0 = parede, 16 para dentro
    p=nova('l_lago');nx,ny=9,11;V=[(i/(nx-1)*15.6,-10+j*2,-2.4+.22*math.sin(i*1.3+j*.628)+.14*math.cos(i*2.4-j*1.2566)) for j in range(ny) for i in range(nx)];V=np.array(V);p.add(V,[[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i] for j in range(ny-1) for i in range(nx-1)],LV,V*.2)
    for k in range(6):r=g.uniform(1.6,2.6);rocha(p,(14.8+g.uniform(-.8,.8),-8.4+k*3.3,-1.4),(r*1.05,2.1,2.3),BL if k%2 else BA)
    for x,y,r in((4,-5,1.9),(8.4,3.4,2.3),(3.6,6.4,1.4)):rocha(p,(x,y,-2.3),(r,r*.9,.7),BA)
    for x,y,r in((7,-2,1.),(10.6,-7,.7),(6,8.6,.7)):bola(p,(x,y,-2.3),(r,r,r*.7),'luz_y',None,2);anel(p,(x,y,-2.2),r*1.5,r*1.4,.14,'luz_y',None,18,4)
def coluna(): # pilar de banheiro meio derretido com braseiro
    p=nova('l_coluna');[rocha(p,(x,y,z),(r,r*.95,r*.8),m) for x,y,z,r,m in((0,0,0,5.4,BA),(2.6,-2,1.4,3,BL),(-2.8,-1.6,1,2.8,BA))]
    for k in range(9):cx(p,(g.uniform(-.25,.25),g.uniform(-.2,.2),5.4+k*4),(5.2-(k%2)*.7,5.2-(k%2)*.7,3.8),VE if k%3==1 else 'k#5a444c',.35,eul(0,0,g.uniform(-4,4)))
    fenda(p,[(-.6,-2.9,8),(.8,-2.95,12),(-.4,-2.95,16),(1,-2.9,20),(.2,-2.8,25)],[.08,.4,.46,.34,.05]);rocha(p,(0,0,42.4),(4.6,4.6,3.6),BL);torno(p,(0,-5,17.4),[(.5,-2),(1.0,-.6),(2.2,.6),(2.4,1.4),(1.9,1.4),(.001,.7)],FE,None,20);tubo(p,[(0,-2.4,16),(0,-5,15.6)],.5,FE,seg=7,n=3,rug=0);[tubo(p,[(x,-5+y,18.4),(x*1.5,-5+y*1.4,20.6),(x*.4,-5+y*.4,h)],[.9,.75,.03],m,seg=7,n=7,rug=0) for x,y,h,m in((0,0,24.4,'luz_y'),(.9,.3,22.8,LV),(-.9,.2,23.2,LV),(.2,-.8,22,LV))]
def arco(): # portal: privada monstro gigante de boca aberta
    p=nova('l_arco');C='k#4a3840'
    for q in range(13): # aro da boca = assento
        a=math.pi*q/12;x,z=math.cos(a)*19.4,17+math.sin(a)*19;rocha(p,(x,.2,z),(3.7,3.2,3.7),BA if q%2 else BL,2,7)
    [rocha(p,(s*19.6,.2,z),(3.9,3.4,3.8),BA if k%2 else BL,2,7) for s in(-1,1) for k,z in enumerate((1,6,11.5))]
    tubo(p,[(s_[0],-2.8,s_[1]) for s_ in [(-19.6,0),(-19.4,9)]+[(-math.cos(a)*18.8,17+math.sin(a)*18.4) for a in np.linspace(0,3.1416,13)]+[(19.4,9),(19.6,0)]],.62,LV,seg=7,n=60,rug=0)
    for q in range(9):a=.42+q*.2875;x,z=math.cos(a)*16.4,17+math.sin(a)*16.4;d=V3(-math.cos(a)*.35,-.25,-1)*(4.6 if q%2==0 else 3);tubo(p,[(x,-1.6,z+1.6),V3(x,-1.8,z+1.6)+d*.6,V3(x,-1.4,z+1.6)+d*1.15],[1.35,.95,.04],'osso',seg=9,n=6,rug=0)
    for s in(-1,1):bola(p,(s*9.4,-1.6,41.6),(4.4,3.0,4.6),'k#fff2c8',None,3);bola(p,(s*8.8,-3.9,41),(2.4,1.2,2.6),'luz_y',None,2);bola(p,(s*8.7,-4.9,41),(.8,.5,2.0),'k#1a0c10',None,2);rocha(p,(s*9.8,-2.4,45.4),(5.6,3.2,2.2),BA);tubo(p,[(s*15,0,42),(s*20,-.6,46),(s*20.6,-1.2,53)],[2.6,1.8,.06],'osso',seg=11,n=12,rug=0);[anel(p,(s*(15.6+k*1.6),-.1-k*.2,42.6+k*1.3),2.3-k*.3,2.3-k*.3,.3,'k#c8a060',eul(0,s*50),16,5) for k in range(3)]
    cx(p,(0,1.0,42),(60,1.4,8),BA,.3);cx(p,(0,-1.8,39.4),(9.6,2.6,5.6),C,.8)
    [rocha(p,(s*x,.6,h/2),(3.6,2.6,h/2+2),m,2,7) for s in(-1,1) for x,h,m in((25.4,26,BA),(29,34,BL))]
def porta(): # porta de ferro em brasa
    p=nova('l_porta');cx(p,(7.4,0,17.6),(14.8,1.4,35.2),FE,.3)
    for y in(-1,1):[cx(p,(7.4,y*.7,z),(14,.6,2),'k#5a4a54',.2) for z in(3,13,23,32)];[bola(p,(x,y*1.05,z),(.55,.4,.55),'k#c8a060',None,1) for z in(3,13,23,32) for x in(1.6,5.4,9.4,13)];[fenda(p,C,.34) for C in([(3,y*.8,5),(5,y*.8,8),(4,y*.8,11)],[(11,y*.8,15),(9,y*.8,18),(10.6,y*.8,21)],[(4,y*.8,25),(7,y*.8,27.6),(5.6,y*.8,30)])];anel(p,(12.4,y*1.4,18),1.3,1.3,.3,'k#c8a060',eul(90),20,6)
def vulcao():
    p=nova('l_vulcao')
    for r,(R_,z,h) in enumerate(((9.4,1.6,4.6),(7.4,5,4.4),(5.6,8.6,4.2),(4.2,12,3.6))):
        n=int(R_*1.5);[rocha(p,(math.cos(a)*R_*.78,math.sin(a)*R_*.78,z),(R_*.42,R_*.42,h*.8),BA if (k+r)%3 else BL,2,7) for k,a in enumerate(np.arange(n)*6.283/n+r*.3)]
    torno(p,(0,0,0),[(8,0),(3.2,13.6),(.001,13.6)],BA,None,14);bola(p,(0,0,13.9),(3.4,3.4,1.0),'luz_y',None,2)
    for a in(-1.9,-.9,.6,2.4,3.6):C=[V3(math.cos(a)*r,math.sin(a)*r,z) for r,z in((3.4,14.4),(5.0,12.6),(7.0,8.6),(8.6,4.6),(11.0,.3))];tubo(p,C,[.7,1.0,.8,1.0,1.7],LV,seg=8,n=14,rug=0,ach=.55)
    [bola(p,(x,y,z),(r,r,r),LV,None,1) for x,y,z,r in((1,1,17.6,.8),(-1.6,0,19.6,.6),(.6,-1.4,21.4,.5),(2.6,.4,19.8,.4))]
def banheira(): # banheira fervendo com esqueleto de pato
    p=nova('l_banheira');M=np.diag([2.0,1,1]);torno(p,(0,0,2.4),[(.001,0),(3.4,.2),(4.6,2.2),(5.2,6.2),(5.9,6.8),(6,7.4),(5.4,7.6),(4.8,6.6),(.001,6.2)],FE,M,36);torno(p,(0,0,2.4),[(4.9,6.5),(.001,6.9)],LV,M,30);[anel(p,(0,0,z),0,0,0.01,FE) for z in()];[bola(p,(x,y,9.2),(r,r,r*.8),'luz_y',None,2) for x,y,r in((-6,1,1.0),(-3,-2,.7),(2,1.6,1.2),(5.6,-1,.9),(7.4,1,.6))]
    for sx in(-1,1):
        for sy in(-1,1):o=V3(sx*6.4,sy*3,0);tubo(p,[o+V3(0,0,4),o+V3(sx*1.0,sy*.8,2.2),o+V3(sx*1.2,sy*.9,.4)],[1.1,.8,1.1],'k#c8a060',seg=9,n=8,rug=0)
    o=V3(-1,-.4,9.2);bola(p,o+V3(0,0,3.4),(2.1,2.0,1.9),'osso',None,3);tubo(p,[o+V3(0,-1.6,3),o+V3(0,-3.6,2.6)],[1.0,.5],'osso',seg=9,n=4,rug=0,ach=.45);lad(lambda s:bola(p,o+V3(s*.85,-1.6,3.9),(.6,.5,.75),'k#1a0c10',None,2));[bola(p,o+V3(s*.8,-2.0,3.9),(.2,.16,.2),LV,None,1) for s in(-1,1)]
    tubo(p,[(-4,-5,7.6),(-4.4,-6.0,4),(-4.2,-6.2,.3)],[1.0,.6,1.4],LV,seg=8,n=9,rug=0,ach=.5);tubo(p,[(11,0,9),(11,0,14),(9,0,15),(8.4,0,13)],.75,'k#c8a060',seg=10,n=14,rug=0);tubo(p,[(8.4,0,13.2),(8.4,0,9)],[.55,.8],LV,seg=7,n=4,rug=0)
def cano(): # cano derretendo sobre a parede. frente -y
    p=nova('l_cano');A='k#c8703a';tubo(p,[(-12,-2,30),(-2,-2,30),(1,-2,27),(1.4,-2.6,20),(3.6,-3.4,15),(3.2,-4,9)],[1.7,1.7,1.7,1.5,1.2,.7],A,seg=14,n=30,rug=0);[anel(p,(x,-2,30),2.0,2.0,.5,A,eul(0,90),20,7) for x in(-11,-4)];[tubo(p,[(x,-3,z),(x+.2,-3.4,z-l*.6),(x,-3.4,z-l)],[.9,.4,.55],A if k%2 else LV,seg=7,n=6,rug=0) for k,(x,z,l) in enumerate(((-8,28.6,5),(-6,28.6,8),(-1.4,28,4),(2,20,7),(3.2,10,8)))];torno(p,(3.2,-4.2,-.2),[(2.6,0),(2.4,.5),(.001,.8)],LV,None,18)
    anel(p,(-6.4,-4.6,30),2.4,2.4,.4,VE,eul(90),24,7);[tubo(p,[(-6.4,-4.6,30),(-6.4+math.cos(a)*2.4,-4.6,30+math.sin(a)*2.4)],.25,VE,seg=6,n=3,rug=0) for a in np.arange(5)*1.2566]
def pedras():p=nova('l_pedras');[rocha(p,c,s,m) for c,s,m in(((0,0,2),(4.6,4,4.4),BA),((4.4,-1.6,1),(3,2.6,2.6),BL),((-4,-1.4,1),(2.6,2.4,2.4),BL),((1,2.4,5),(2.6,2.4,4),BA),((-2,-4,.4),(1.6,1.4,1.2),BA))];fenda(p,[(-1.4,-4.0,1),(-.4,-3.9,3),(-1.2,-3.6,4.4),(.2,-3,6)],[.1,.4,.34,.05])
def espetos(): # cristais de obsidiana
    p=nova('l_obsid')
    for a,r,t,w,h,m in((0,0,0,2.4,16,'k#4a2a5a'),(.6,2.6,.36,1.8,11,'k#6a3a7a'),(2.2,2.6,.4,1.7,9.6,'k#4a2a5a'),(3.6,2.6,.36,1.9,12,'k#6a3a7a'),(5,2.8,.5,1.4,7,LV)):
        o=V3(math.cos(a)*r,math.sin(a)*r,-.4);tubo(p,[o,o+V3(math.cos(a)*t,math.sin(a)*t,1)*h*.7,o+V3(math.cos(a)*t,math.sin(a)*t,1)*h],[w*.8,w,.05],m,seg=6,n=2,rug=0)
def corrente(): # privada pendurada em correntes
    p=nova('l_corrente')
    for s in(-1,1):
        for k in range(16):anel(p,(s*3.2,0,60-k*2.0),.75,1.15,.26,'k#5a4a54',eul(90,0,90*(k%2)) ,14,5)
    o=V3(0,0,18);torno(p,o,[(2.2,0),(1.8,1),(1.6,2.6),(2.8,5),(3.4,6.2),(3.4,7),(2.4,7),(.001,6)],FE,np.diag([1,1.2,1]),24);torno(p,o,[(2.4,6.9),(.001,7.4)],LV,np.diag([1,1.2,1]),20);cx(p,o+V3(0,4.4,9),(6.6,2.8,5.6),FE,.4);[tubo(p,[o+V3(x,-3.6,6.6),o+V3(x,-4.2,3),o+V3(x,-4,z)],[.7,.4,.05],LV,seg=6,n=6,rug=0) for x,z in((-.8,-2),(1,-5))]
def piso():
    p=nova('l_piso');cx(p,(0,0,-1.0),(24,24,.9),LV,.01);C=[[(-12,-12),(-4,-12),(-3,-5),(-12,-6)],[(-4,-12),(3.6,-12),(5,-4.6),(-3,-5)],[(3.6,-12),(12,-12),(12,-6),(5,-4.6)],[(-12,-6),(-3,-5),(-5.6,2.4),(-12,3.2)],[(-3,-5),(5,-4.6),(4.4,3.8),(-5.6,2.4)],[(5,-4.6),(12,-6),(12,3.2),(4.4,3.8)],[(-12,3.2),(-5.6,2.4),(-4,12),(-12,12)],[(-5.6,2.4),(4.4,3.8),(3.6,12),(-4,12)],[(4.4,3.8),(12,3.2),(12,12),(3.6,12)]]
    for k,q in enumerate(C):q=np.array(q);m=q.mean(0);e=[.5,.7,.45,.6,.95,.6,.5,.75,.45][k];placa(p,[tuple(m+(v-m)*(1-e/max(np.linalg.norm(v-m),1))) for v in q],.8,(0,0,-.2),eul(g.uniform(-.3,.4),g.uniform(-.4,.4)),BL if k%2 else BA,.18)
KIT=(parede,lago,coluna,arco,porta,vulcao,banheira,cano,pedras,espetos,corrente,piso)
def tudo():
    for f in KIT:f()
    return P
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('l_piso',-36+i*24,12+j*24,0,90*((i+j*3)%4)) for i in range(4) for j in range(7)]
    for s in(-1,1):
        for k in range(8):y=10+k*20;poe('l_cascata' if k in((1,4) if s<0 else(2,6)) else 'l_parede',s*W/2,y,0,-s*90);poe('l_lago',s*W/2,y,0,0 if s<0 else 180)
        [poe('l_coluna',s*(W/2-3),k*40,-.5,-s*90) for k in range(5)]
    portais(poe,'l_arco','l_parede','l_porta')
    poe('l_vulcao',49,70,-2.6,-90,.9);poe('l_vulcao',-49,126,-2.6,90,.8);poe('l_banheira',-32,62,0,72,1.05);poe('l_cano',-52,68,0,90,1.);poe('l_cano',52,110,0,-90,1.);poe('l_pedras',34,24,0,-60,1.);poe('l_pedras',-34,150,0,40,1.);poe('l_pedras',-33,18,0,80,.9);poe('l_obsid',34,100,0,0,1.);poe('l_obsid',-33,104,0,60,1.);poe('l_obsid',35,146,0,120,1.1);poe('l_corrente',-20,84,8,30,1.);poe('l_corrente',26,60,12,-30,.9);return L
SOLIDO=('l_banheira','l_pedras','l_obsid');BARRA=40
LUZ=[[s*46,5,y,'#ff9a4a',52,1.1] for s in(-1,1) for y in(20,60,100,140)]+[[0,28,150,'#ffb04a',46,1.],[-32,12,62,'#ff9a3a',30,1.]]
CEU=('#c88aa0',.9,3.8,'#ffd8b8')
