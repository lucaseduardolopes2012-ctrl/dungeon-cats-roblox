# Banheiro espacial: ponte de comando de uma nave, com janelao pro planeta e coisas flutuando
from util import *
N='nave';E='nave_e';R_='nave_r';C='luz_c';M_='luz_m';Y='luz_y';PRE='k#1c1836';BR='k#f4f6ff'
g=np.random.RandomState(31)
def fita(p,Q,m,w=.22):tubo(p,Q,w,m,seg=6,n=max(3,len(Q)*2),rug=0)
def oct_(w,h,c=.22): # contorno chanfrado
    a,b=w/2,h/2;k=min(w,h)*c;return [(-a+k,-b),(a-k,-b),(a,-b+k),(a,b-k),(a-k,b),(-a+k,b),(-a,b-k),(-a,-b+k)]
def _parede(n,tipo):
    p=nova(n);cx(p,(0,.8,23),(20,1,46),E,.02);cx(p,(0,-.6,2.2),(20,2.2,4.4),R_,.4);fita(p,[(-10,-1.8,3.2),(10,-1.8,3.2)],C,.24);cx(p,(0,-.7,44),(20,2.6,4),R_,.5);fita(p,[(-10,-2.05,42.6),(10,-2.05,42.6)],M_,.24)
    [cx(p,(s*9.5,-.5,23),(1.4,1.8,38),N,.3) for s in(-1,1)]
    if tipo==0:
        placa(p,oct_(15.6,16),.7,(0,-.1,14),eul(90),N,.14);placa(p,oct_(15.6,16.4),.7,(0,-.1,32),eul(90),N,.14);placa(p,oct_(11,6),.5,(0,-.5,17.6),eul(90),PRE,.1)
        for k in range(3): # telinhas com grafico
            x=-3.4+k*3.4;Q=[V3(x-1.3+i*.52,-.85,16.4+g.uniform(0,2.6)) for i in range(6)];fita(p,Q,[C,'luz_g',M_][k],.11)
        [bola(p,(-5.4+i*1.8,-.7,10.2),(.5,.3,.5),[Y,C,M_,'luz_g','luz_r',C,Y][i],None,2) for i in range(7)];[cx(p,(0,-.55,26.6+k*1.3),(9,.5,.55),PRE,.1) for k in range(4)];anel(p,(0,-.6,35.4),3.0,3.0,.45,R_,eul(90),28,7);torno(p,(0,-.45,35.4),[(2.6,0),(2.2,.25),(.001,.35)],C,eul(90),26);[cx(p,(s*6,-.5,35.4),(1.4,.5,6),E,.15) for s in(-1,1)]
    else: # nicho com tubos de energia
        placa(p,oct_(15.6,34.6,.12),.7,(0,-.1,23),eul(90),N,.14);placa(p,oct_(12.6,31,.12),.4,(0,-.42,23),eul(90),PRE,.08)
        for x,m in((-3.8,C),(0,M_),(3.8,C)):
            torno(p,(x,-1.8,8.6),[(1.25,0),(1.25,28.6)],m,None,18);[torno(p,(x,-1.8,z),[(.001,-.9),(1.9,-.9),(2.0,-.4),(2.0,.4),(1.9,.9),(.001,.9)],R_,None,20) for z in(8.4,15.4,23,30.6,37.4)];[tubo(p,[(x+s*1.0,-2.9,9),(x+s*1.0,-2.9,37)],.16,N,seg=5,n=3,rug=0) for s in(-1,1)]
def parede():_parede('s_parede',0);_parede('s_energia',1)
def janelao(): # 60 de largura: arco de vidro com planeta de aneis atras
    p=nova('s_janelao');W,H=54,32;O=oct_(W,H,.24);cx(p,(0,5.4,23),(64,.6,46),'k#120c34',.02);Q=[V3(x*1.03,-.6,25+z*1.05) for x,z in O];tubo(p,Q+[Q[0],Q[1]],1.5,N,seg=4,n=8,rug=0,bisel=.05) if 0 else [cx(p,(Q[i]+Q[(i+1)%8])/2,(np.linalg.norm(Q[(i+1)%8]-Q[i])+1.6,3.6,2.4),N,.4,eul(0,-math.degrees(math.atan2(*(Q[(i+1)%8]-Q[i])[[2,0]])))) for i in range(8)]
    fita(p,[V3(x*.985,-2.5,25+z*.98) for x,z in O]+[V3(O[0][0]*.985,-2.5,25+O[0][1]*.98)],C,.26)
    for a,b in((( -13,-16),(-13,16)),((13,-16),(13,16)),((-27,0),(27,0))):tubo(p,[(a[0],-.6,25+a[1]),(b[0],-.6,25+b[1])],.7,N,seg=8,n=3,rug=0)
    for k in range(70):x,z=g.uniform(-26,26),g.uniform(-15,15);r=g.choice([.1,.14,.2,.34],p=[.4,.3,.2,.1]);bola(p,(x,4.9,25+z),(r,.1,r),'luz_b' if k%5 else C,None,1)
    bola(p,(8,2.6,27),(8.4,2.2,8.4),'k#ff8ac0',None,4);[bola(p,(8+x,.75+abs(x)*.06,27+z),(w,.35,h),c,None,2) for x,z,w,h,c in((-1.6,3.4,4.2,.8,'k#ffb8dc'),(1.4,.4,5.4,.7,'k#ff6aa8'),(-.8,-3.0,4.6,.9,'k#ffb8dc'))];M=eul(14,16);[anel(p,(8,1.0,27),r,r*.34,w,c,M,54,5,ach=.3) for r,w,c in((11.6,.6,Y),(13.4,.42,'k#ffe6a8'),(14.8,.3,M_))]
    bola(p,(-17,3.4,33),(3.2,1.4,3.2),'k#8ad8ff',None,3);[bola(p,(-17+x,2.2,33+z),(r,.4,r),'k#6ab8e8',None,2) for x,z,r in((-1,.9,.8),(1.1,-.4,1.0),(-.4,-1.6,.6))];C2=[(-22,3.6,16),(-17,3.6,18.4),(-10,3.6,19)];tubo(p,C2,[.05,.4,.9],'luz_b',seg=6,n=14,rug=0,ach=.4)
    cx(p,(0,-.8,3.4),(64,3.0,6.8),R_,.6);fita(p,[(-32,-2.5,5),(32,-2.5,5)],C,.26);cx(p,(0,-.8,44.6),(64,3,3.6),R_,.6)
def coluna():
    p=nova('s_coluna');torno(p,(0,0,0),[(4.2,0),(4.2,1.6),(3.4,2.6),(2.4,4),(2.4,40),(3.4,41.4),(4.4,42.6),(4.4,46)],N,None,8);[torno(p,(0,0,z),[(2.6,-.7),(3.1,-.5),(3.1,.5),(2.6,.7)],R_,None,24) for z in(9,17,25,33)];[torno(p,(0,0,z),[(2.6,-1.3),(2.62,1.3)],C if z!=21 else M_,None,24) for z in(13,21,29)];[anel(p,(0,0,z),3.7,3.7,.22,C,None,26,5) for z in(2.6,41.4)]
def arco(): # eclusa hexagonal
    p=nova('s_arco');H=[(-15,0),(-19,17),(-11,34),(11,34),(19,17),(15,0)]
    for a,b in zip(H,H[1:]):
        a,b=V3(a[0]*1.17,0,a[1]*1.07),V3(b[0]*1.17,0,b[1]*1.07);d=b-a;cx(p,(a+b)/2,(np.linalg.norm(d)+2.0,5.4,3.6),N,.7,eul(0,-math.degrees(math.atan2(d[2],d[0]))))
        for t in(.25,.75):cx(p,a+d*t+V3(0,-2.8,0),(3.0,.6,2.2),R_,.2,eul(0,-math.degrees(math.atan2(d[2],d[0]))))
    fita(p,[(x*1.06,-2.8,z*1.02) for x,z in H],C,.34);cx(p,(0,.8,42),(60,1.4,9),E,.1);[cx(p,(s*25,.8,21),(9.6,1.4,43),E,.1) for s in(-1,1)];[placa(p,oct_(7,16,.2),.6,(s*26,-.1,z),eul(90),N,.14) for s in(-1,1) for z in(11,31)]
    cx(p,(0,-1.2,41.6),(31,3.0,6.6),PRE,.8);O=oct_(30.4,6.0,.3);fita(p,[(x,-2.9,41.6+z) for x,z in O]+[(O[0][0],-2.9,41.6+O[0][1])],M_,.24);[(torno(p,(s*19.6,-1,43),[(1.6,0),(1.6,.6)],N,None,18),bola(p,(s*19.6,-1,44.4),(1.4,1.4,1.7),'luz_r',None,2)) for s in(-1,1)]
def porta():
    p=nova('s_porta');cx(p,(7.4,0,17.6),(14.8,1.4,35.2),N,.3)
    for y in(-1,1):
        placa(p,oct_(12,12,.2),.5,(7.4,y*.8,8.4),eul(90),R_,.12);placa(p,oct_(12,12,.2),.5,(7.4,y*.8,27.4),eul(90),R_,.12);anel(p,(7.4,y*1.1,27.4),3.4,3.4,.5,N,eul(90),26,7);torno(p,(7.4,y*.95,27.4),[(3.0,0),(.001,.2)],C,eul(90*y),24);fita(p,[(1,y*.9,17.8),(14,y*.9,17.8)],Y,.3);[cx(p,(2.2+k*2.6,y*.82,17.8),(1.4,.4,2.2),PRE,.06,eul(0,30)) for k in range(5)]
def console(): # painel de comando com telas holograficas e poltrona-privada
    p=nova('s_console');placa(p,[(-13,-4),(13,-4),(10,4),(-10,4)],5.6,(0,0,3.4),np.eye(3),E,.4);M=eul(-24);cx(p,(0,-1.2,7.4),(23,7.4,1.4),N,.4,eul(24));cx(p,(0,-1.4,8.1),(21,6.2,.5),PRE,.2,eul(24));q=lambda x,y,z=0:V3(x,-1.4,8.4)+eul(24)@V3(0,y,z)
    for i in range(12):
        for j in range(3):x=-9.6+i*1.72;(abs(x)>2.6) and bola(p,q(x,-2+j*1.7),(.52,.52,.34),[C,M_,Y,'luz_g','luz_r'][(i*3+j)%5] if (i+j)%3 else BR,None,2)
    anel(p,q(0,0),2.2,2.2,.3,R_,eul(24),24,6);bola(p,q(0,0),(1.5,1.5,.9),'luz_r',None,2);[(tubo(p,[q(s*7.0,2.6),q(s*7.0,1.9,2.4)],.24,'aco_s',seg=7,n=3,rug=0),bola(p,q(s*7.0,1.9,2.6),(.6,.6,.6),'k#ff4a6a',None,2)) for s in(-1,1)]
    for x,w,a in((-8.6,7,-16),(0,8,0),(8.6,7,16)):Z=eul(90,0,a);placa(p,oct_(w,5.4,.14),.14,(x,2.6+abs(x)*-.12,15),Z,'k#2a4a9a',.02);Q=[V3(x,2.5-abs(x)*.12,15)+Z@V3(u,v,.1) for u,v in oct_(w,5.4,.14)];fita(p,Q+[Q[0]],C,.12)
    [bola(p,V3(-8.6,1.3,15)+eul(0,0,-16)@V3(u,0,v),(r,.14,r),m,None,1) for u,v,r,m in((-1,.4,1.3,M_),(1.6,-.8,.6,Y),(2,1.4,.4,C))];Q=[V3(-3+i*.75,2.3,14+g.uniform(0,2.6)) for i in range(9)];fita(p,Q,'luz_g',.14);tubo(p,[(7.4,1.3,14),(7.6,1.3,16.4),(9.8,1.5,16.4),(9.6,1.5,14.2),(8.4,1.4,13)],.16,Y,seg=5,n=16,rug=0)
def capsula(): # tubo de clonagem com bicho verde dentro
    p=nova('s_capsula');torno(p,(0,0,0),[(6,0),(6.2,1),(5.4,2.4),(4.8,3.2),(4.8,4),(.001,4)],N,None,30);torno(p,(0,0,22),[(.001,0),(4.8,0),(4.8,.8),(5.4,1.8),(5.4,3.6),(3.4,5),(.001,5)],N,None,30);[anel(p,(0,0,z),4.9,4.9,.34,C,None,32,6) for z in(4,22)];[tubo(p,[(math.cos(a)*4.7,math.sin(a)*4.7,3.6),(math.cos(a)*4.7,math.sin(a)*4.7,22.4)],.42,R_,seg=7,n=3,rug=0) for a in(-.6,.9,2.24,3.74)];torno(p,(0,0,4),[(4.0,0),(4.0,.1),(.001,.16)],'luz_g',None,28)
    esc(p,[elip((0,0,11),(2.4,2.1,3.0)),elip((0,-.1,15),(2.7,2.3,2.2)),cap((-2,0,12),(-3.2,-.4,9),.6,.4),cap((2,0,12),(3.2,-.4,14),.6,.4),cap((-1,0,9),(-1.4,0,6.4),.8,.5),cap((1,0,9),(1.2,0,6.2),.8,.5)],'k#8adf4a',1600,.24);[(tubo(p,[(s*1.2,0,16.6),(s*2,0,19)],.22,'k#8adf4a',seg=6,n=4,rug=0),bola(p,(s*2,0,19.3),(.6,.6,.6),M_,None,2)) for s in(-1,1)];bola(p,(0,-2.0,15.4),(1.4,.7,1.5),BR,None,3);bola(p,(.1,-2.6,15.3),(.7,.35,.85),'k#8a3ae0',None,2);bola(p,(.1,-2.9,15.3),(.3,.18,.5),PRE,None,1);tubo(p,[(-1,-2.1,13.4),(0,-2.25,13.0),(1,-2.1,13.5)],.16,PRE,seg=5,n=8,rug=0);[bola(p,(g.uniform(-3,3),g.uniform(-3,3),g.uniform(5,21)),(r,r,r),C,None,1) for r in g.uniform(.2,.5,14)]
    tubo(p,[(0,5,3),(0,8,8),(0,8,20),(0,5,24)],.8,R_,seg=9,n=16,rug=0);cx(p,(0,-5.6,2.6),(4,.8,1.8),PRE,.2,eul(20));[bola(p,(x,-6,2.7),(.34,.3,.34),m,None,1) for x,m in((-1.1,'luz_r'),(0,Y),(1.1,'luz_g'))]
def reator(): # anel holografico no chao com papel higienico planetario
    p=nova('s_reator');torno(p,(0,0,0),[(9,0),(9,.4),(8,.55),(7.8,.3),(.001,.3)],N,None,48);[anel(p,(0,0,.45),r,r,.2,m,None,48,5,ach=.5) for r,m in((7.0,C),(4.8,M_),(2.6,C))];[cx(p,(math.cos(a)*5.9,math.sin(a)*5.9,.4),(1.4,.5,.2),C,.05,eul(0,0,math.degrees(a))) for a in np.arange(12)*.5236]
def flutua(): # rolo de papel planeta, com aneis. origem no centro
    p=nova('s_rolo');M=eul(20,24);torno(p,(0,0,0),[(1.2,-2.4),(3.4,-2.4),(3.6,-2.1),(3.6,2.1),(3.4,2.4),(1.2,2.4),(1.2,-2.4)],BR,M,28);anel(p,(0,0,0),6.0,6.0,.34,Y,M@eul(12),44,6,ach=.4);anel(p,(0,0,0),7.2,7.2,.2,M_,M@eul(12),44,5,ach=.5);tubo(p,[M@V3(3.4,-1,0),M@V3(5.4,-3,.6),M@V3(7.4,-3.6,-.8),M@V3(9.6,-5,.4)],1.9,BR,seg=6,n=14,rug=0,ach=.04)
    p=nova('s_astro');esc(p,[elip((0,0,0),(1.8,1.5,2.0)),cap((-1.4,0,.6),(-3.2,-.4,1.8),.7,.6),cap((1.4,0,.6),(3.0,-.8,-.4),.7,.6),cap((-.7,0,-1.4),(-1.4,-.6,-3.6),.8,.7),cap((.7,0,-1.4),(1.8,.2,-3.4),.8,.7)],BR,1100,.2);bola(p,(0,-.1,3.0),(2.1,2.0,2.0),BR,None,3);bola(p,(0,-.95,3.0),(1.6,1.3,1.35),'k#ff9a3a',None,3);bola(p,(-.6,-2.1,3.6),(.4,.14,.3),'luz_b',None,1);cx(p,(0,1.6,.4),(2.6,1.2,3),R_,.3);cx(p,(0,-1.5,.2),(1.6,.4,1.0),PRE,.12);[bola(p,(x,-1.75,.2),(.18,.1,.18),m,None,1) for x,m in((-.45,'luz_r'),(0,'luz_g'),(.45,C))];tubo(p,[(0,2.2,0),(1,5,-2),(-2,8,-1),(-1,11,2)],.2,Y,seg=6,n=20,rug=0)
def rochas():p=nova('s_meteoro');pedra(p,(0,0,0),(4.4,3.8,3.8),'basal_l',n=3,cortes=12);[torno(p,nz(d)*3.4,[(1.3,-.2),(1.1,.4),(.7,.4),(.5,-.2),(.001,-.3)],'basal',base(nz(d)),14) for d in((.3,-1,.3),(-.8,-.5,.4),(.9,.1,.2),(-.1,.2,1),(.2,-.6,-1))];[tubo(p,[nz(d)*3,nz(d)*5.2],[.7,.04],M_,seg=6,n=3,rug=0) for d in((-.4,-.8,.9),(.7,-.6,-.1),(-1,.3,-.2),(.5,.4,.9))]
def robo(): # robozinho-lixeira
    p=nova('s_robo');torno(p,(0,0,1.8),[(2.6,0),(3.4,1),(3.6,5),(3.0,6.6),(.001,6.6)],BR,None,28);anel(p,(0,0,4.4),3.6,3.6,.26,C,None,30,5);torno(p,(0,0,8.6),[(2.4,0),(2.9,.8),(2.8,2.6),(1.8,3.8),(.001,4.1)],R_,None,26);cx(p,(0,-2.3,10.2),(4,1.4,2),PRE,.6);lad(lambda s:(bola(p,(s*.95,-3.0,10.3),(.55,.2,.65),C,None,2),tubo(p,[(s*3.2,0,6.6),(s*5,-.8,5),(s*5,-2.6,5.4)],.45,'aco_s',seg=8,n=10,rug=0),bola(p,(s*5,-3,5.5),(.9,.9,.9),R_,None,2),bola(p,(s*2.6,0,1.3),(1.1,1.9,1.3),PRE,None,2)));tubo(p,[(0,0,12.6),(0,0,14.4)],.16,'aco_s',seg=5,n=3,rug=0);bola(p,(0,0,14.8),(.6,.6,.6),'luz_r',None,2);tubo(p,[(5,-3,5.4),(5,-3,11)],.24,'k#e8a850',seg=7,n=3,rug=0);torno(p,(5,-3,5.0),[(.5,0),(1.2,-.8),(1.4,-1.8)],'k#ff4a5a',None,18)
def caixas():
    p=nova('s_caixas')
    for x,y,z,s,a in((0,0,2.6,5.2,6),(5.6,1,2.2,4.4,-14),(1.4,.6,7.2,4.0,22)):
        M=eul(0,0,a);o=V3(x,y,z);cx(p,o,(s,s,s),N,.3,M);[cx(p,o+M@V3(sx*s*.42,sy*s*.42,0),(s*.22,s*.22,s*1.05),R_,.15,M) for sx in(-1,1) for sy in(-1,1)];cx(p,o+M@V3(0,-s*.5,0),(s*.44,.3,s*.3),PRE,.08,M);fita(p,[o+M@V3(-s*.15,-s*.54,0),o+M@V3(s*.15,-s*.54,0)],Y,.16)
def piso():
    p=nova('s_piso');cx(p,(0,0,-.6),(24,24,.9),PRE,.01)
    for i in range(3):
        for j in range(3):
            x,y=-8+i*8,-8+j*8;ce=(i,j)==(1,1);placa(p,oct_(7.5,7.5,.2),.4,(x,y,-.06),np.eye(3),E if ce else (N if (i+j)%2 else R_),.12)
            if ce:[cx(p,(x,y+k*1.1,.16),(5,.5,.16),'aco_s',.05) for k in range(-2,3)]
            else:[bola(p,(x+sx*2.6,y+sy*2.6,.13),(.26,.26,.12),'aco_s',None,1) for sx in(-1,1) for sy in(-1,1)]
    [fita(p,Q,C,.16) for Q in([(-12,-4,-.02),(12,-4,-.02)],[(-12,4,-.02),(12,4,-.02)],[(-4,-12,-.02),(-4,12,-.02)],[(4,-12,-.02),(4,12,-.02)])]
KIT=(parede,janelao,coluna,arco,porta,console,capsula,reator,flutua,rochas,robo,caixas,piso)
def tudo():
    for f in KIT:f()
    return P
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('s_piso',-48+i*24,12+j*24) for i in range(5) for j in range(7)]
    for s in(-1,1):
        J=(40,100) if s<0 else (60,120)
        for k in range(8):y=10+k*20;(J[0]<y<J[1]) or poe('s_energia' if k%3==1 else 's_parede',s*W/2,y,0,-s*90)
        poe('s_janelao',s*W/2,sum(J)/2,0,-s*90);[poe('s_coluna',s*(W/2-1.5),k*40 if k not in(1,2) or 1 else 0,0,-s*90) for k in range(5) if not J[0]<k*40<J[1]]
    portais(poe,'s_arco','s_parede','s_porta')
    poe('s_console',-46,70,0,90,1.1);poe('s_console',46,90,0,-90,1.);poe('s_capsula',-45,22,0,70,1.1);poe('s_capsula',45,36,0,-70,1.1);poe('s_capsula',44,136,0,-80,1.1);poe('s_robo',-38,112,0,60,1.2);poe('s_robo',38,18,0,-50,1.);poe('s_caixas',-45,134,0,60,1.2);poe('s_caixas',40,62,0,-60,1.);poe('s_reator',0,64,.1,0,1.5);poe('s_reator',0,136,.1,0,1.5)
    poe('s_rolo',-18,96,34,20,1.1);poe('s_astro',22,72,30,-30,1.3);poe('s_meteoro',28,112,36,0,1.);poe('s_meteoro',-30,44,38,80,.8);poe('s_astro',-24,132,34,40,1.);poe('s_rolo',14,28,42,-40,.8);return L
SOLIDO=('s_console','s_capsula','s_robo','s_caixas');FLUTUA=('s_rolo','s_astro','s_meteoro')
LUZ=[[-44,18,70,'#8ad8ff',50,1.],[44,18,90,'#8ad8ff',50,1.],[0,34,50,'#c8b0ff',64,1.],[0,34,110,'#c8b0ff',64,1.],[0,8,64,'#6af0ff',34,.8],[0,20,150,'#ff8ae8',46,1.],[-42,12,22,'#a0ff6a',28,1.],[42,12,36,'#a0ff6a',28,1.]]
CEU=('#4a3a9a',.9,2.6,'#e0d8ff')
