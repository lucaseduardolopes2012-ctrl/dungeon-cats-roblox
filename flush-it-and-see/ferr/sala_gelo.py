# Banheiro congelado: caverna de gelo engolindo um banheiro azul
from util import *
GA='gelo_a';GE='gelo_e';NE='neve';AZ='k#5a9ce8';AC='k#d4ecff'
g=np.random.RandomState(12)
def cristal(p,o,d,r,h,mat,n=6): # prisma de gelo com ponta
    M=base(nz(d));o=np.array(o,float);t=g.uniform(0,6);A=[t+k*6.283/n for k in range(n)];q=[g.uniform(.8,1.15) for _ in range(n)];V=[o+M@V3(math.cos(a)*r*.8*q[i],math.sin(a)*r*.8*q[i],0) for i,a in enumerate(A)]+[o+M@V3(math.cos(a)*r*q[i],math.sin(a)*r*q[i],h*(.68+.1*math.sin(a+t))) for i,a in enumerate(A)]+[o+M@V3(r*.2,r*.1,h)]
    F=[[i,(i+1)%n,n+(i+1)%n,n+i] for i in range(n)]+[[n+i,n+(i+1)%n,2*n] for i in range(n)];W=[];G=[]
    for f in F:k=len(W);W+=[V[i] for i in f];G.append(list(range(k,k+len(f))))
    p.add(np.array(W),G,mat,np.array(W)*.3)
def pingos(p,x0,x1,y,z,n,l0,l1,mat=GA):
    for x in np.linspace(x0,x1,n):l=g.uniform(l0,l1);r=.16*l**.75+.12;tubo(p,[(x+g.uniform(-.3,.3),y+g.uniform(-.3,.3),z+.4),(x,y,z-l*.45),(x,y,z-l)],[r,r*.55,.02],mat,seg=6,n=5,rug=0)
def monte(p,c,s,n=5):
    c=np.array(c,float);bola(p,c,s,NE,None,3)
    for k in range(n):a=g.uniform(0,6.28);bola(p,c+V3(math.cos(a)*s[0]*.75,math.sin(a)*s[1]*.75,-s[2]*.1),(s[0]*g.uniform(.3,.5),s[1]*g.uniform(.3,.5),s[2]*g.uniform(.4,.7)),NE,None,2)
def _parede(n,tipo):
    p=nova(n);cx(p,(0,.6,23),(20,1,46),'k#7ab4f0',.02);moldura(p,1.4,2.8,1.0,AC,20.02)
    for j in range(5):
        for i in range(5):
            x,z=-8+i*4,5+j*4;cx(p,(x,-.14,z),(3.76,.5,3.76),AC if (i+j)%2 else AZ,.2)
            if (i,j) in((1,2),(3,3)):[tubo(p,[(x,-.42,z),(x+math.cos(a)*1.4,-.42,z+math.sin(a)*1.4)],.13,'k#ffffff',seg=4,n=3,rug=0) for a in np.arange(6)*1.047]
    moldura(p,24.2,1.0,1.4,'k#3a7ad0',20.02)
    # penhasco de gelo por cima
    for k in range(9 if tipo else 7):
        x=-9+k*(18/(8 if tipo else 6));h=g.uniform(15,24);cristal(p,(x,g.uniform(.2,1.2),45.5),(g.uniform(-.12,.12),g.uniform(-.28,-.12),-1),g.uniform(2.2,3.6),h,GA if k%2 else GE,6)
    [cristal(p,(x,.4,-.5),(g.uniform(-.3,.3),-.35,1),r,h,GE if h>7 else GA) for x,r,h in((-8.4,1.8,9),(-6.2,1.2,6),(8.2,1.7,8),(6.4,1.0,4.6))+(((0,2.6,17),(2.6,1.7,11),(-2.4,1.5,9)) if tipo else ())]
    for x in(-7,-2.4,2.6,7.4):bola(p,(x,-1.6,45.6),(3.6,3.2,1.9+g.uniform(0,.8)),NE,None,2)
    pingos(p,-9,9,-3.0,45,9,2,6.5);[bola(p,(x,-1.2,.2),(3.4,2.4,1.5+g.uniform(0,.9)),NE,None,2) for x in(-7.6,-3,1.6,6.8)]
def parede():_parede('g_parede',0);_parede('g_penhasco',1)
def coluna():
    p=nova('g_coluna');[cristal(p,(x,y,-.5),(x*.02,y*.02,1),r,h,m) for x,y,r,h,m in((0,0,4.2,46,GE),(2.8,-1.6,2.6,31,GA),(-2.8,-1.2,2.4,24,GA),(.6,-3.4,2.0,16,GE),(-1.8,-3.4,1.5,9,GA),(3.6,-3.2,1.3,8,GE))];monte(p,(0,-1.4,.2),(6.2,5,2.2));[bola(p,V3(*c),s,NE,None,2) for c,s in(((2.8,-1.6,29),(1.9,1.9,1.4)),((-2.8,-1.2,22.6),(1.8,1.8,1.2)),((.6,-3.4,14.8),(1.4,1.4,1.0)))]
def arco():
    p=nova('g_arco')
    for s in(-1,1):
        for k in range(9):a=k/8;x=s*(20.5-4.5*math.sin(a*1.5708)**3+g.uniform(-.8,.8));cristal(p,(x+s*1.6,g.uniform(-.6,1.0),a*30-1),(-s*(.05+a*.35),g.uniform(-.15,.05),1),g.uniform(2.8,4.2)*(1-.25*a),14,GE if k%2 else GA)
        monte(p,(s*21,-1.6,.6),(6.4,4.2,3.4));[cristal(p,(s*x,.6,-1),(s*.1,-.1,1),3.0,h,GA) for x,h in((25.4,30),(28.4,24))]
    cx(p,(0,.6,42),(60,1.6,9),GE,.4);cx(p,(0,-1.4,40.4),(34,3.4,7.4),GA,.9);cx(p,(0,-3.0,40.4),(30,.5,5.2),'k#3a7ad0',.5);[bola(p,(x,-1.6,44.4+.5*math.cos(x*.4)),(4.4,2.8,2.0),NE,None,2) for x in(-15,-9,-3,3,9,15)];pingos(p,-15,15,-2.0,37,15,1.6,7.5)
    for x,h in((-7,13),(0,18),(7,12)):cristal(p,(x,.4,43),(x*.03,0,1),2.6,h,GA)
def porta():
    p=nova('g_porta');cx(p,(7.4,0,17.6),(14.8,1.4,35.2),GA,.5)
    for y in(-1,1):[cx(p,(7.4,y*.7,z),(11,.6,h),'k#3a7ad0',.4) for z,h in((9.5,13),(25.5,15))];[tubo(p,[V3(7.4,y*1.1,z),V3(7.4+math.cos(a)*3.6,y*1.1,z+math.sin(a)*3.6)],.34,'k#ffffff',seg=5,n=3,rug=0) for z in(9.5,25.5) for a in np.arange(6)*1.047+.52];[tubo(p,[V3(7.4+math.cos(a)*2.2,y*1.1,z+math.sin(a)*2.2),V3(7.4+math.cos(a+b)*3.4,y*1.1,z+math.sin(a+b)*3.4)],.24,'k#ffffff',seg=5,n=3,rug=0) for z in(9.5,25.5) for a in np.arange(6)*1.047+.52 for b in(-.34,.34)];bola(p,(13.4,y*1.4,17.5),(1,1,1),'k#ffc83a',None,2)
def chuveiro(): # jato congelado no ar, com pato preso dentro
    p=nova('g_chuveiro');tubo(p,[(0,4,0),(0,4,30),(0,2,33),(0,-2.4,32)],.7,'aco_s',seg=11,n=20,rug=0);torno(p,(0,-2.6,30.4),[(.8,1.6),(3.8,.6),(4.0,-.2),(3.6,-.5),(.001,-.5)],'aco_s',None,28);[(tubo(p,[(0,4,13),(s*2.4,3,13)],.45,'aco_s',seg=8,n=3,rug=0),torno(p,(s*2.6,2.8,13),[(1.3,-.4),(1.3,.4),(.001,.6)],'k#ff5a5a' if s<0 else 'k#4a8aff',eul(90),16)) for s in(-1,1)]
    for k in range(17):a=k*2.39996;r=3.3*math.sqrt((k+.5)/17);x,y=math.cos(a)*r,-2.6+math.sin(a)*r;h=g.uniform(20,28.5);tubo(p,[(x,y,30),(x*1.15,(y+2.6)*1.15-2.6,30-h*.5),(x*1.3,(y+2.6)*1.3-2.6,30-h)],[.55,.5,.05],GA if k%3 else GE,seg=6,n=6,rug=0)
    [cristal(p,(math.cos(a)*r,-2.6+math.sin(a)*r,-.3),(math.cos(a)*.7,math.sin(a)*.7,1),1.3,h,GA) for a,r,h in zip(np.arange(12)*.5236,g.uniform(3.4,5.0,12),g.uniform(3,7.5,12))];monte(p,(0,-2.6,.1),(7,6.4,1.7),7);cx(p,(0,5,16),(12,1,30),AC,.2);[cx(p,(-4+i*4,4.4,4+j*4),(3.7,.5,3.7),AZ if (i+j)%2 else AC,.15) for i in range(3) for j in range(7)]
def bloco(): # privada presa num bloco de gelo rachado
    p=nova('g_bloco');cristal(p,(0,.6,-.4),(0,0,1),6.0,3.4,GE,8);o=V3(0,0,2.6);torno(p,o,[(2.2,0),(1.9,1.0),(1.6,2.6),(2.8,5.0),(3.4,6.2),(3.4,7.0),(2.5,7),(2.1,5.8),(.001,5.4)],'k#f4fbff',np.diag([1,1.25,1]),26);cx(p,o+V3(0,4.8,9.4),(6.6,3,6),'k#f4fbff',.5);cx(p,o+V3(0,4.8,12.8),(7.4,3.6,1),'k#5ab4ff',.4);placa(p,[(math.cos(a)*3.2,math.sin(a)*4.0) for a in np.arange(22)*.2856],.5,o+V3(0,3.3,10.6),eul(99),'k#5ab4ff')
    for a,r,h,t in((.3,5.6,15,.18),(1.3,6.4,18,.05),(2.6,6.0,14,.15),(3.6,5.6,8,.3),(4.4,5.4,5,.4),(5.3,5.6,7,.3),(5.9,6,11,.2)):cristal(p,(math.cos(a)*r,1+math.sin(a)*r,-.5),(math.cos(a)*t,math.sin(a)*t,1),2.5,h,GA)
    pingos(p,-3,3,3.0,14.8,6,1,3);bola(p,o+V3(0,4.8,13.6),(3.6,1.9,1.1),NE,None,2);monte(p,(0,-1,0),(8.6,7,1.6),8);bola(p,o+V3(0,-.2,6.4),(2.4,2.9,.7),GE,None,2)
def banheira():
    p=nova('g_banheira');M=np.diag([2.0,1,1]);torno(p,(0,0,2),[(.001,0),(3.6,.3),(4.6,2.4),(5.2,6.4),(5.8,6.9),(5.9,7.4),(5.3,7.6),(4.8,6.8),(.001,6.6)],AZ,M,36);[bola(p,(x,y,1.2),(1,1,1.3),'k#ffc83a',None,2) for x in(-7,7) for y in(-2.6,2.6)];cx(p,(0,0,8.8),(17.4,8,1.0),GA,.7);monte(p,(4.6,.6,9.4),(4.6,3,2.4));pingos(p,-10,10,-5.8,9,13,1.4,4.6);tubo(p,[(10.8,0,8),(10.8,0,14),(8.4,0,14.6),(8,0,13)],.7,'aco_s',seg=10,n=14,rug=0);tubo(p,[(8,0,13.2),(8,0,11),(8,0,9)],[.6,.45,.9],GA,seg=7,n=5,rug=0)
    # pinguim de borracha de cachecol
    o=V3(-4,0,9);esc(p,[elip(o+V3(0,0,3.2),(2.5,2.3,3.4)),elip(o+V3(0,-.1,6.6),(2.0,1.9,1.9))],'k#2a3560',900,.2);esc(p,[elip(o+V3(0,-1.0,3.0),(1.9,1.6,2.7)),elip(o+V3(0,-.95,6.5),(1.45,1.2,1.35))],'k#ffffff',600,.2);torno(p,o+V3(0,0,5.0),[(1.9,-.4),(2.2,0),(1.9,.4)],'k#ff5a6a',None,22);tubo(p,[o+V3(1,-1.8,5),o+V3(1.5,-2.6,3.2)],[.7,.6],'k#ff5a6a',seg=7,n=4,rug=0,ach=.35);tubo(p,[o+V3(0,-1.9,6.4),o+V3(0,-3.1,6.2)],[.6,.1],'k#ffa21e',seg=8,n=3,rug=0,ach=.6);lad(lambda s:(bola(p,o+V3(s*.75,-1.9,7.2),(.3,.2,.4),'k#17122a',None,2),bola(p,o+V3(s*2.5,0,3.6),(.5,1.2,2.1),'k#2a3560',eul(0,s*18),2),bola(p,o+V3(s*1.1,-1.3,.3),(1,1.4,.4),'k#ffa21e',None,2)))
def neves(): # boneco de neve com desentupidor na cabeca
    p=nova('g_boneco');monte(p,(0,0,0),(6,5.4,1.4),7);[bola(p,(0,0,z),(r,r,r*.93),NE,None,3) for z,r in((3.8,4.2),(9.4,3.1),(14,2.4))];lad(lambda s:(bola(p,(s*.85,-2.05,14.7),(.4,.3,.5),'k#17122a',None,2),tubo(p,[(s*2.6,0,10),(s*5.6,-.6,12),(s*7.6,-.4,14.4)],[.35,.25,.12],'galho',seg=6,n=8,rug=.1),tubo(p,[(s*6.3,-.5,12.8),(s*7.8,-1,12.6)],[.18,.06],'galho',seg=5,n=3,rug=0)));tubo(p,[(0,-2.2,14),(0,-5,13.6)],[.5,.05],'k#ff8a1e',seg=9,n=4,rug=0);[bola(p,(x,-2.2+.2*abs(x),12.9+.24*x*x),(.2,.16,.2),'k#17122a',None,1) for x in(-1,-.5,0,.5,1)];[bola(p,(0,-3.05+abs(z-9.4)*.12,z),(.38,.22,.38),'k#17122a',None,1) for z in(8.2,9.7,11)]
    torno(p,(0,0,15.6),[(2.7,-.4),(2.9,.1),(2.3,1.4),(1.2,2.6),(.6,3.0),(.001,3.1)],'k#ff3a3a',None,26);tubo(p,[(0,0,18.4),(.3,0,24)],.42,'k#e8a850',seg=9,n=3,rug=0);torno(p,(0,0,11.8),[(2.1,-.5),(2.6,0),(2.1,.6)],'k#4ab87a',None,24);tubo(p,[(1.2,-2.2,11.6),(1.8,-3.3,8.6)],[.8,.7],'k#4ab87a',seg=7,n=4,rug=0,ach=.35)
def cristais():p=nova('g_cristais');[cristal(p,(math.cos(a)*r,math.sin(a)*r,-.5),(math.cos(a)*t,math.sin(a)*t,1),w,h,m) for a,r,t,w,h,m in((0,0,0,2.8,17,GE),(.5,2.6,.3,2.0,12,GA),(1.9,2.6,.34,1.9,10,'luz_c'),(3.1,2.8,.4,1.9,11,GA),(4.2,2.8,.4,1.7,8,GE),(5.2,2.8,.36,2.0,9,GA),(5.9,4.4,.6,1.2,5,'luz_c'),(2.5,4.4,.6,1.2,5.5,GE))];monte(p,(0,0,0),(6.4,6,1.3),8)
def luminaria(): # lustre de gelo
    p=nova('g_lustre');tubo(p,[(0,0,60),(0,0,42)],.18,'aco_s',seg=5,n=3,rug=0);torno(p,(0,0,40),[(4.4,.2),(4.8,.9),(4.4,1.6),(3.9,.9),(4.4,.2)],'aco_s',None,30);[tubo(p,[(math.cos(a)*4.4,math.sin(a)*4.4,41),(0,0,44)],.16,'aco_s',seg=5,n=3,rug=0) for a in np.arange(6)*1.047];[(tubo(p,[(math.cos(a)*r,math.sin(a)*r,40.4),(math.cos(a)*r,math.sin(a)*r,40.4-l)],[.7,.03],GA if k%2 else 'luz_c',seg=6,n=4,rug=0)) for k,(a,r,l) in enumerate([(i*.4488,4.4,3.2+1.6*(i%2)) for i in range(14)]+[(i*1.047,2.2,5.6) for i in range(6)]+[(0,0,8)])]
def monte_():p=nova('g_monte');monte(p,(0,0,0),(8,6,4.2),9);[cristal(p,(x,y,.5),(x*.1,y*.1,1),1.2,h,GA) for x,y,h in((2,-3,6),(-3,-2,5))];tubo(p,[(-5,-2,3),(-6.4,-3,8.4)],.3,'k#e8a850',seg=7,n=3,rug=0);torno(p,(-6.5,-3.1,8.6),[(1.4,1.1),(1.3,.4),(.5,0),(.001,0)],'k#ff5a6a',eul(20,-14),18)
def piso():
    p=nova('g_piso');cx(p,(0,0,-.6),(24,24,.9),GE,.01);C=[[(-12,-12),(-3.2,-12),(-4.6,-3.4),(-12,-4.8)],[(-3.2,-12),(5.6,-12),(4.4,-5.6),(-1.2,-1.6),(-4.6,-3.4)],[(5.6,-12),(12,-12),(12,-4.8),(4.4,-5.6)],[(-12,-4.8),(-4.6,-3.4),(-5.4,4.6),(-12,3.4)],[(-4.6,-3.4),(-1.2,-1.6),(4.4,-5.6),(6.8,2.2),(1.2,6.4),(-5.4,4.6)],[(4.4,-5.6),(12,-4.8),(12,3.4),(6.8,2.2)],[(-12,3.4),(-5.4,4.6),(-3.2,12),(-12,12)],[(-5.4,4.6),(1.2,6.4),(5.6,12),(-3.2,12)],[(1.2,6.4),(6.8,2.2),(12,3.4),(12,12),(5.6,12)]]
    for k,q in enumerate(C):q=np.array(q);m=q.mean(0);placa(p,[tuple(m+(v-m)*(1-.24/max(np.linalg.norm(v-m),1))) for v in q],.4,(0,0,-.06),np.eye(3),GA if k%3 else 'k#d8f0ff',.1)
    [bola(p,(x,y,.12),(r,r*.7,.16),NE,None,2) for x,y,r in((-8,-8,2.6),(8.6,8,3),(9,-8.4,1.6),(-3,9.6,2))]
KIT=(parede,coluna,arco,porta,chuveiro,bloco,banheira,neves,cristais,luminaria,monte_,piso)
def tudo():
    for f in KIT:f()
    return P
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('g_piso',-48+i*24,12+j*24,0,90*((i+j*3)%4)) for i in range(5) for j in range(7)]
    for s in(-1,1):
        [poe('g_penhasco' if k%2==(s>0) else 'g_parede',s*W/2,10+k*20,0,-s*90) for k in range(8)];[poe('g_coluna',s*(W/2-1.5),k*40,0,-s*90) for k in range(5)]
    portais(poe,'g_arco','g_penhasco','g_porta')
    poe('g_chuveiro',-46,52,0,75,1.1);poe('g_bloco',44,48,0,-70,1.15);poe('g_banheira',-45,102,0,80,1.05);poe('g_boneco',43,96,0,-60,1.1);poe('g_cristais',-42,24,0,20,1.2);poe('g_cristais',45,72,0,80,.9);poe('g_cristais',44,132,0,140,1.2);poe('g_monte',-44,134,0,60,1.2);poe('g_monte',44,18,0,-70,1.);poe('g_bloco',-30,150,0,20,.8)
    [poe('g_lustre',x,y,0,0,1.1) for x,y in((0,50),(0,100))];return L
SOLIDO=('g_chuveiro','g_bloco','g_banheira','g_boneco','g_cristais','g_monte')
LUZ=[[0,34,50,'#a8ecff',60,1.],[0,34,100,'#a8ecff',60,1.],[-40,10,30,'#6ae0ff',36,1.],[42,10,76,'#6ae0ff',36,1.],[42,10,130,'#6ae0ff',40,1.],[0,30,152,'#c0b0ff',50,.8]]
CEU=('#a8c8ff',.7,3.8,'#fff0d8')
