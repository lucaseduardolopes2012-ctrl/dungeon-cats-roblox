# Posto de gasolina: banheiro sujo de beira de estrada, por do sol
from util import *
BR='k#f4f0e6';PRE='borr'
def tufos(p,x,z,r,y=-.6):
    for i in range(3):bola(p,(x+math.cos(i*2.1)*r*.4,y,z+math.sin(i*2.1)*r*.3),(r*.5,.25,r*.4),'conc',None,1)
def _parede(n,graf):
    p=nova(n);g=np.random.RandomState(3+graf);cx(p,(0,.5,23),(20,1,46),'reb_s',.02);moldura(p,1.4,2.8,1.0,'conc',20.02)
    furo={(1,1),(2,1),(2,2)} if graf==0 else {(3,2),(4,2),(0,0)}
    for j in range(4):
        for i in range(5):
            x=-8+i*4;z=5.+j*4.
            if (i,j) in furo:
                for r in range(3):
                    for q in range(3 if r%2 else 2):xx=x+(q-(1 if r%2 else .5))*(1.35 if r%2 else 1.95);cx(p,(xx,-.02,z-1.32+r*1.32),(1.2 if r%2 else 1.8,.3,1.15),'tij',.12)
                [placa(p,[(-.7,-.6),(.8,-.2),(.1,.9)],.35,(x+s*1.45,-.12,z-1.5+k),eul(90,g.uniform(-30,30)),'cre_s') for s,k in((-1,.2),(1,2.7))];continue
            m='azu_s' if (i+j)%2 else 'cre_s';M=eul(g.uniform(-3,3) if g.rand()<.2 else 0,g.uniform(-4,4) if g.rand()<.15 else 0);cx(p,(x,-.14,z),(3.74,.5,3.74),m,.2,M)
            if g.rand()<.22:tubo(p,[(x-1.6,-.42,z+g.uniform(-1,1.4)),(x-.3,-.42,z+g.uniform(-.6,.6)),(x+.5,-.42,z+.3),(x+1.7,-.42,z+g.uniform(-1.4,1))],[.07,.10,.08,.04],PRE,seg=4,n=8,rug=0,ach=.5)
    moldura(p,20.1,1.0,1.2,'lata_v',20.02);moldura(p,20.9,.5,.8,BR,20.02)
    # reboco descascado mostrando tijolo
    for cx_,cz,rr in (((4.5,37,4.2),(-6,27,2.6)) if graf==0 else ((-5,38,3.6),)):
        for r in range(-4,5):
            for q in range(-3,4):
                x=cx_+q*2.3+(r%2)*1.15;z=cz+r*1.15
                if ((x-cx_)/1.5)**2+(z-cz)**2<rr**2 and abs(x)<9.1:cx(p,(x,-.02,z),(2.1,.34,1.0),'tij',.12)
        A=[(math.cos(a)*rr*1.62*g.uniform(.9,1.12),math.sin(a)*rr*1.08*g.uniform(.9,1.12)) for a in np.arange(16)*.3927];C=[V3(np.clip(cx_+x,-9.7,9.7),-.12,cz+z) for x,z in A];tubo(p,C+[C[0]],.32,'cre_s',seg=5,n=40,rug=.2)
    if graf==0: # cano com valvula
        tubo(p,[(-9.0,-1.1,21),(-9.0,-1.1,45)],.5,'cano_c',seg=9,n=3,rug=0);[anel(p,(-9,-1.1,z),.62,.62,.2,'cano_c',None,14,6) for z in(24,33,42)];anel(p,(-9,-2.4,33),1.2,1.2,.2,'lata_v',eul(90),16,6);tubo(p,[(-9,-1.1,33),(-9,-2.5,33)],.25,'aco_s',seg=6,n=3,rug=0)
    else: # pichacao: coroa, olho bravo, raio, setas
        t=lambda C,m,w=.42:tira(p,[V3(x,-.14,z) for x,z in C],w,m,.25)
        t([(-7,24),(-7,29),(-4.8,26.4),(-2.6,30),(-.4,26.4),(1.8,29),(1.8,24),(-7,24)],'k#ff3a8a');t([(4,36),(7.6,31.5),(5.0,31.3),(8.2,25)],'k#2ad0ff',.5);t([(-6,33),(-3,35),(0,33),(-3,31.4),(-6,33)],'k#5aff4a',.36);bola(p,(-3,-.1,33.2),(.9,.16,1.0),'k#1a1420',None,2);t([(2.4,42),(4,39),(5.6,42),(7.2,39)],'k#ffd21a',.45);[tubo(p,[(x,-.16,24),(x,-.16,22.4+k)],[.18,.05],'k#ff3a8a',seg=4,n=3,rug=0) for x,k in((-6,0),(-2.2,-.9),(1.2,.2))]
    moldura(p,43.8,1.2,1.4,'conc',20.02);moldura(p,45.2,1.6,2.6,'lata_v',20.02);[cx(p,(-7.5+k*5,-1.5,45.2),(2.4,2.35,1.3),BR,.1) for k in range(4)]
def parede():_parede('p_parede',0);_parede('p_pichada',1)
def janela(): # basculante quebrado, com luz do entardecer
    p=nova('p_janela');cx(p,(0,-.7,32),(15,1.6,12),'aco_s',.2);cx(p,(0,-1.3,32),(13.4,.8,10.4),PRE,.1)
    for i in range(3):
        for j in range(2):
            x,z=-4.4+i*4.4,29.5+j*5
            if (i,j)==(1,0):[placa(p,o,.15,(x,-1.75,z),eul(90),'luz_y') for o in([(-2,-2.2),(.4,-2.2),(-1.2,.6),(-2,1.6)],[(2,2.2),(.4,2.2),(1.3,-.4),(2,-1.0)])]
            else:cx(p,(x,-1.75,z),(4.0,.2,4.5),'luz_y',.04)
    [cx(p,(x,-2,32),(.45,.7,10.4),'aco_s',.08) for x in(-2.2,2.2)];cx(p,(0,-2,32),(13.4,.7,.45),'aco_s',.08);cx(p,(0,-1.6,25.6),(16,3,.8),'conc',.15)
    [cx(p,(-1+k*.7,-2.4,33+k*2.8),(8.5,.3,1.5),'madeirac',.12,eul(0,-20+k*32)) for k in range(2)]
def coluna(): # viga de aco com faixa de perigo
    p=nova('p_coluna');cx(p,(0,0,2),(6,6,4),'conc',.4);cx(p,(0,0,23),(1.3,4,42),'aco_s',.1);[cx(p,(0,y,23),(4.4,.8,42),'aco_s',.12) for y in(-1.9,1.9)]
    for k in range(7):placa(p,[(-2.1,-.9),(2.1,.5),(2.1,1.6),(-2.1,.2)],.15,(0,-2.32,5.6+k*2),eul(90),'k#ffc81e' if k%2==0 else PRE)
    [bola(p,(sx*1.6,-2.35,z),(.34,.2,.34),'aco_s',None,1) for sx in(-1,1) for z in range(21,43,3)];cx(p,(0,0,44.2),(6.4,6.4,3.6),'lata_v',.35)
    cx(p,(0,-3.1,27),(2.6,1.4,1.2),PRE,.2);torno(p,(0,-3.4,25.6),[(1.5,-1.6),(1.6,-1.2),(1.0,.4),(.6,.9),(.001,1.0)],'aco_s',None,18);bola(p,(0,-3.4,24.1),(1.0,1.0,.8),'luz_y',None,2)
def arco(): # portico de conveniencia com letreiro
    p=nova('p_arco');cx(p,(0,0,41),(60,3,10),'reb_s',.1)
    for s in(-1,1):
        cx(p,(s*17.4,0,18),(4.6,4.6,36),'lata_v',.3);cx(p,(s*17.4,0,1.6),(6.4,6.2,3.2),'conc',.35);[cx(p,(s*17.4,0,z),(5.0,5.0,1.4),BR,.15) for z in(12,24)];cx(p,(s*17.4,0,35.6),(6,6,1.2),BR,.2)
        torno(p,(s*24,-2.6,20),[(1.2,-5),(1.6,-4.4),(1.6,4.4),(1.2,5)],'luz_r',None,16);[torno(p,(s*24,-2.6,z),[(2.0,-.4),(2.0,.4),(.001,.4)],'aco_s',None,16) for z in(14.7,25.3)]
    cx(p,(0,-.6,38.4),(42,5.6,6.4),'lata_a',.5);C=[(-20,-3.6,35.8),(20,-3.6,35.8),(20,-3.6,41),(-20,-3.6,41),(-20,-3.6,35.8)];tubo(p,C,.24,'luz_c',seg=6,n=60,rug=0)
    # toldo listrado
    for k in range(12):x=-19.25+k*3.5;cx(p,(x,-4.6,34.0),(3.5,.3,5.2),BR if k%2 else 'lata_v',.06,eul(-52));bola(p,(x,-6.6,32.3),(1.75,.25,1.3),BR if k%2 else 'lata_v',None,1)
    # privada de neon no topo
    N=[(-4,52),(-4,58),(1,58),(1,53),(6,53),(5.4,50.4),(3,48.8),(3,46.6),(-2.6,46.6),(-2.6,49),(-4,52)];tubo(p,[(x,-1.6,z) for x,z in N],.34,'luz_m',seg=7,n=60,rug=0);tubo(p,[(1.2,-1.6,53.9),(6.8,-1.6,55.8)],.34,'luz_m',seg=7,n=3,rug=0);[bola(p,(x,-1.7,z),(.55,.4,.7),'luz_y',None,1) for x,z in((-2.6,55.6),(-.4,55.6))];[tubo(p,[(x,.3,46),(x,.3,57)],.3,'aco_s',seg=6,n=3,rug=0) for x in(-3,4)];tubo(p,[(-5,.3,51),(6,.3,51)],.26,'aco_s',seg=6,n=3,rug=0)
def porta(): # porta de aco amassada com respiro
    p=nova('p_porta');cx(p,(7.4,0,17.6),(14.8,1.0,35.2),'lata_a',.25)
    for y in(-1,1):
        [cx(p,(7.4,y*.6,z),(12.6,.4,.5),'aco_s',.1) for z in(1.6,33.6)];cx(p,(7.4,y*.65,5.2),(12.4,.35,5.4),'aco_s',.1);[cx(p,(7.4,y*.72,24.5+k*1.2),(8.6,.5,.5),PRE,.08,eul(y*30)) for k in range(6)];tubo(p,[(12.8,y*.5,14),(12.8,y*1.7,14.6),(12.8,y*1.7,19.4),(12.8,y*.5,20)],.38,'aco_s',seg=8,n=12,rug=0)
        for a in(-.35,.35):cx(p,(7,y*.68,15),(7.4,.2,1.2),'k#ffc81e',.06,eul(0,math.degrees(a)*y))
def cabine(): # 3 cabines: uma aberta, uma interditada, uma arrombada
    p=nova('p_cabine');D=9.
    for i in range(4):x=-15+i*10;cx(p,(x,-1,12.5),(.9,17,21),'lata_a',.15);[cx(p,(x,y,1.2),(1.1,1.1,2.4),'aco_s',.12) for y in(-8.6,6)];cx(p,(x,-9.4,13),(1.4,1.4,23),'aco_s',.15)
    cx(p,(0,-9.4,24.2),(32,1.6,1.4),'aco_s',.2)
    def folha(x,g,z=0,r=0):
        M=eul(0,r,g);o=V3(x,-9.4,12.4+z);q=lambda a,b,c:o+M@V3(a,b,c);cx(p,q(4.3,0,0),(8.4,.7,19),'lata_v',.15,M);cx(p,q(4.3,-.45,3),(5.6,.3,8),'k#c83a28',.1,M);anel(p,q(7.4,-.7,-1),.6,.6,.16,'aco_s',M@eul(90),14,6)
    folha(-14.5,-62);folha(-4.5,0);folha(5.6,-18,-2.4,9)
    [cx(p,(-.2,-10.1,12+k),(9.6,.4,1.4),'k#ffc81e',.08,eul(0,a)) for k,a in((3,22),(-1,-24))]
    cx(p,(-.4,-10.4,17.6),(5.6,.4,3.4),BR,.1,eul(0,-6));tira(p,[(-2.2,-10.7,18.6),(1.4,-10.7,16.4)],.3,'k#e8203a');tira(p,[(-2.2,-10.7,16.6),(1.4,-10.7,18.8)],.3,'k#e8203a')
    for x in(-10,0,10): # privadas comuns, sujas
        o=V3(x,0,0);torno(p,o+V3(0,-.6,0),[(1.6,0),(1.4,.8),(1.1,2.2),(2.0,4.0),(2.5,5.2),(2.5,5.8),(1.8,5.8),(1.5,4.8),(.001,4.4)],'cre_s',np.diag([1,1.25,1]),22);cx(p,o+V3(0,3.6,8),(5,2.2,5),'cre_s',.3);cx(p,o+V3(0,3.6,10.8),(5.6,2.7,.8),BR,.25);tubo(p,[o+V3(1.6,2.3,9.6),o+V3(2.4,2.1,9.4)],.2,'aco_s',seg=6,n=3,rug=0)
    placa(p,[(math.cos(a)*2.4,math.sin(a)*3.0) for a in np.arange(20)*.314],.4,(-10,1.9,8.8),eul(98),BR);torno(p,(10,-.8,5.6),[(1.9,0),(1.4,.5),(.001,.9)],'luz_g',None,16);[bola(p,(10+math.cos(a)*2.6,-1+math.sin(a)*3.2,.2+3.5*(k%2)),(.8,.8,.5+.6*(k%2)),'luz_g',None,1) for k,a in enumerate(np.arange(6)*1.05)]
    [tira(p,[(-7+k,-4+k*.9,.12),(-5+k*1.2,-6+k*.6,.12),(-3.4+k,-9-k,.14)],1.1,BR,.05) for k in(0,1)]
def pias(): # bancada com 3 pias, espelhos rachados e uma vazando
    p=nova('p_pias');cx(p,(0,.6,9.4),(30,7,1.4),'conc',.25);cx(p,(0,3.6,12),(30,.8,4),'azu_s',.15);[cx(p,(x,1.4,4.4),(1.4,4.4,8.8),'conc',.15) for x in(-14,-4.8,4.8,14)]
    for i,x in enumerate((-9.6,0,9.6)):
        torno(p,(x,-.2,9.6),[(3.4,.5),(3.5,.9),(3.1,.95),(2.6,.2),(1.4,-1.0),(.001,-1.1)],BR,np.diag([1.1,.85,1]),26);tubo(p,[(x,3,10.2),(x,3,13.2),(x,1.2,13.6),(x,.5,12.6)],.42,'aco_s',seg=9,n=12,rug=0);[(tubo(p,[(x+s*1.4,3,10.2),(x+s*1.4,3,11.4)],.25,'aco_s',seg=6,n=3,rug=0),bola(p,(x+s*1.4,3,11.7),(.7,.4,.34),'aco_s',None,1)) for s in(-1,1)];tubo(p,[(x,.4,8.6),(x,.4,5.6),(x,1.6,4.6),(x,2.6,5.8),(x,4,6)],.45,'aco_s',seg=8,n=14,rug=0)
        r=3 if i==1 else 0;M=eul(90,r);cx(p,(x,3.9,22),(8.6,.8,11.4),'aco_s',.2,eul(0,r));cx(p,(x,3.45,22),(7.6,.3,10.4),'k#a8d8e0',.05,eul(0,r));o=V3(x+1.2,3.24,23+i);g=np.random.RandomState(i);[tubo(p,[o,o+V3(math.cos(a)*1.4+.2,0,math.sin(a)*1.4),o+V3(math.cos(a+.25)*3.0,0,math.sin(a+.25)*(3.0))],[.09,.06,.03],'k#f4ffff',seg=4,n=5,rug=0) for a in np.arange(7)*.9+i]
        tubo(p,[(x-3,2.6,29.6),(x+3,2.6,29.6)],.55,'luz_y' if i!=1 else BR,seg=9,n=3,rug=0);cx(p,(x,3.3,29.6),(7,1.2,1.0),'aco_s',.15)
    tubo(p,[(9.6,.5,12.5),(9.6,.4,10)],[.30,.4],'k#7ad8f0',seg=7,n=3,rug=0);tubo(p,[(9.6,-2.8,10.4),(9.6,-3.5,9),(9.7,-3.5,4),(9.6,-3.8,.3)],[.9,.7,.5,.9],'k#7ad8f0',seg=8,n=9,rug=0,ach=.45);torno(p,(9.4,-5.6,0),[(4.6,0),(4.4,.18),(.001,.24)],'k#7ad8f0',np.diag([1.2,.9,1]),26)
    cx(p,(-15.8,3.2,19),(1.2,2.6,4.6),'lata_v',.25);torno(p,(-4.8,.2,10.1),[(.9,0),(.9,1.9),(.4,2.4),(.3,3.0),(.001,3)],'k#5ae08a',None,14);tubo(p,[(-4.8,.2,13),(-4.8,.2,13.6),(-4.8,-.9,13.7)],.2,BR,seg=6,n=6,rug=0)
def maquina(): # maquina de salgadinho tombando
    p=nova('p_maquina');cx(p,(0,0,12),(12,8,23.4),'lata_v',.5);cx(p,(-1.4,-4.1,14.4),(7.6,.5,14.6),PRE,.15);cx(p,(-1.4,-4.0,14.4),(6.9,.6,13.8),'k#fff0c8',.1)
    g=np.random.RandomState(4);C=['k#ff5a3a','k#ffd02a','k#4ab8ff','k#7ae05a','k#b86af0','k#ff8ac0']
    for j in range(4):
        cx(p,(-1.4,-4.6,8.6+j*3.5),(7,1.4,.3),'aco_s',.05)
        for i in range(4):
            if (i,j) in((1,0),(3,2)):continue
            x=-4+i*1.75;cx(p,(x,-4.7,10.0+j*3.5),(1.35,.9,2.2),C[(i*2+j)%6],.25,eul(0,g.uniform(-9,9)));bola(p,(x,-5.2,10.0+j*3.5),(.4,.12,.4),BR,None,1)
    cx(p,(4.4,-4.1,15.4),(2.0,.4,5.0),'aco_s',.12);[bola(p,(4.0+.8*(k%2),-4.4,14.2+.9*(k//2)),(.28,.15,.28),'luz_y' if k==3 else BR,None,1) for k in range(6)];cx(p,(4.4,-4.2,17.4),(1.6,.4,.8),'luz_g',.06);cx(p,(-1.2,-4.1,4.2),(7,.6,2.6),PRE,.2);cx(p,(0,-4.3,22),(10.4,.5,2),'luz_y',.12);[estrela(p,(x,-4.7,22),.8,'lata_v',eul(90)) for x in(-3.4,0,3.4)]
def lixo():
    p=nova('p_lixo');torno(p,(0,0,0),[(3.0,0),(3.4,.3),(3.7,8.4),(4.0,8.6),(4.0,9.2),(3.4,9.2),(3.2,7.4),(.001,7.2)],'aco_s',None,26);[anel(p,(0,0,z),3.2+z*.055,3.2+z*.055,.18,'aco_s',None,26,6) for z in(2.4,5.6)];g=np.random.RandomState(1)
    [esc(p,[elip((g.uniform(-1.6,1.6),g.uniform(-1.6,1.6),8.6+k*.9),(1.9,1.7,1.5))],m,240,.35) for k,m in enumerate(('borr','k#3a5a8a','borr'))];[torno(p,(x,y,z),[(.001,0),(.8,0),(1.0,2.2),(.001,2.2)],c,eul(a,b),12) for x,y,z,a,b,c in((2.6,-1.6,9.4,70,20,'k#ff5a3a'),(-2.8,-4.8,.7,88,30,'k#4ab8ff'),(4.8,-3.2,.8,90,-40,BR))];tubo(p,[(-3.4,-2.6,9),(-4.2,-3.4,7),(-4.0,-3.8,3),(-5.4,-6,.2),(-8,-8,.15)],.9,BR,seg=6,n=20,rug=0,ach=.06)
    for a in(-20,): # tampa caida
        M=eul(0,72,a);torno(p,V3(4.8,1.4,3.6),[(3.8,0),(3.8,.4),(2.6,1.0),(.001,1.2)],'aco_s',M,24)
    [tubo(p,[(x,y,0.2),(x+1.0,y+.2,2.6)],[.7,.05],'k#f0c23a',seg=5,n=4,rug=0,ach=.4) for x,y in((-5,-3),)]
def pneus():
    p=nova('p_pneus')
    for x,y,z,m in((0,0,1.4,0),(.5,.3,4.1,0),(-.3,-.1,6.8,0),(7.0,-1.4,1.4,0)):
        anel(p,(x,y,z),2.7,2.7,1.32,PRE,None,30,10,ach=1.);[cx(p,(x+math.cos(a)*3.95,y+math.sin(a)*3.95,z),(.34,.7,1.9),'borr',.08,eul(0,0,math.degrees(a))) for a in np.arange(20)*.314];anel(p,(x,y,z+.9),2.5,2.5,.16,BR,None,26,5)
    [tubo(p,[(-.3,-.1,7.5),(-.3+math.cos(a)*1.6,math.sin(a)*1.6,10.8),(-.3+math.cos(a)*3.4,math.sin(a)*3.4,11.4+(i%2))],[.5,.6,.04],'folha_h',seg=5,n=8,rug=0,ach=.3) for i,a in enumerate(np.arange(8)*.785)]
def bomba():
    p=nova('p_bomba');cx(p,(0,0,.7),(12,9,1.4),'conc',.3);cx(p,(0,0,9),(7.4,5,15),'lata_v',.6);cx(p,(0,-2.4,12.6),(6,.6,5.6),BR,.25);cx(p,(0,-2.7,13.8),(5,.4,2),PRE,.1);[cx(p,(-1.6+k*1.05,-2.95,13.8),(.75,.2,1.3),'luz_y',.05) for k in range(4)];cx(p,(0,-2.7,11.4),(5,.4,1.6),PRE,.1);[cx(p,(-1.2+k*1.2,-2.95,11.4),(.8,.2,1.0),'luz_g',.05) for k in range(3)];cx(p,(0,-2.4,5.4),(6,.5,5.4),'k#c83a28',.2);estrela(p,(0,-2.8,5.4),1.9,BR,eul(90))
    torno(p,(0,0,16.4),[(2.6,0),(2.8,.8),(1.4,1.2),(1.2,1.8)],'aco_s',None,22);torno(p,(0,.0,21.4),[(.001,-3.4),(2.6,-2.9),(3.5,0),(2.6,2.9),(.001,3.4)],'luz_q',np.diag([1,.5,1]),26);anel(p,(0,0,21.4),3.5,3.5,.4,'lata_v',eul(90),28,7);bola(p,(0,-1.9,21.8),(1.4,.3,1.1),'lata_v',None,2);tubo(p,[(-1.0,-1.9,21),(0,-2,18.8),(1,-1.9,21)],[.8,.05,.8],'lata_v',seg=6,n=5,rug=0,ach=.3)
    tubo(p,[(3.7,0,13),(6.4,0,12),(7.4,-.4,4),(5.8,-.6,2.2),(4.6,-.6,5),(4.4,-.5,9)],.42,PRE,seg=8,n=28,rug=0);cx(p,(4.3,-.5,9.8),(1.2,1.0,2.6),'aco_s',.2);tubo(p,[(4.5,-.5,10.8),(5.6,-.6,11.6),(6.2,-.8,10.6)],[.35,.3,.24],'aco_s',seg=7,n=6,rug=0)
def carro(): # caminhonete atravessada na parede. frente = -Y
    p=nova('p_carro');A='lata_a';cx(p,(0,-9,6.2),(15,17,4.4),A,.9);cx(p,(0,-9.4,9.0),(13,15,2.2),A,.9);cx(p,(0,2.4,10.6),(14.4,9,12),A,1.2);cx(p,(0,-1.6,14.0),(12,2.2,4.6),'k#a8e4f4',.4,eul(-20));[cx(p,(s*7.3,2.4,14),(.5,6,4),'k#a8e4f4',.2) for s in(-1,1)]
    cx(p,(0,-17.4,6.8),(11.4,1.0,3.4),PRE,.3);[cx(p,(-4.6+k*1.55,-17.9,6.8),(.6,.6,3.2),'aco_s',.12) for k in range(7)];cx(p,(0,-18.1,3.7),(16.4,1.8,1.9),'aco_s',.5,eul(0,3))
    for s in(-1,1):
        torno(p,(s*6.0,-17.4,7.4),[(1.5,0),(1.6,.5),(1.2,.7)],'aco_s',eul(90),20);bola(p,(s*6.0,-17.8,7.4),(1.2,.5,1.2),'luz_y' if s<0 else BR,None,2)
        for y in(-11.5,):
            anel(p,(s*7.4,y,3.0),2.1,2.1,1.0,PRE,eul(0,90),26,9);torno(p,(s*7.7,y,3.0),[(1.6,-.3),(1.4,.5),(.6,.9),(.001,.9)],'aco_s',eul(0,s*90),18);C=[(s*7.7,y+math.cos(a)*3.9,3.2+math.sin(a)*3.9) for a in np.linspace(.0,3.14,9)];tubo(p,C,.55,'aco_s',seg=7,n=20,rug=0)
        tubo(p,[(s*7.2,-3.4,11),(s*9.4,-4,12)],.25,'aco_s',seg=6,n=3,rug=0);cx(p,(s*9.8,-4.0,12.6),(1.8,.7,2.4),A,.3)
    placa(p,[(math.cos(a)*(12.4+1.6*math.sin(a*5)),math.sin(a)*(11+1.4*math.cos(a*7))) for a in np.arange(28)*.2244],.5,(0,6.4,10.4),eul(90),PRE);g=np.random.RandomState(8)
    for a in np.arange(0,3.6,.17)-.2:
        for r in(0,1):q=12.6+r*2.2+g.uniform(-.8,.8);x,z=math.cos(a)*q,10.4+math.sin(a)*q*.9;(z>.5 and g.rand()<.85-r*.25) and cx(p,(x,5.7+g.uniform(-.5,.3),z),(2.6,1.6,1.25),'tij',.2,eul(g.uniform(-20,20),g.uniform(-30,30),g.uniform(-15,15)))
    for k in range(26):a=g.uniform(-3.0,.0);q=g.uniform(9,17);cx(p,(math.cos(a)*q,3+math.sin(a)*q*.9,.6),(2.4,1.4,1.2),'tij' if k%4 else 'azu_s',.2,eul(g.uniform(-30,30),g.uniform(-30,30),g.uniform(0,180)))
def aviso(): # cavalete de piso molhado com boneco privada escorregando
    p=nova('p_aviso')
    for s in(-1,1):M=eul(s*13);placa(p,[(-2.4,-4),(2.4,-4),(1.5,4),(-1.5,4)],.3,(0,s*-1.0,4.0),eul(90+s*13),'k#ffd02a')
    o=lambda x,z:V3(x,-1.45-.23*(4-z),z);tira(p,[o(-.9,5.6),o(-.2,4.4),o(.9,3.6)],.42,PRE,.4);tira(p,[o(-.2,4.4),o(-1.2,3.4)],.36,PRE,.4);bola(p,o(-1.2,6.4),(.55,.2,.6),PRE,None,1);tira(p,[o(-1.4,1.6),o(0,1.9),o(1.4,1.6)],.3,PRE,.4)
def poca():p=nova('p_poca');torno(p,(0,0,0),[(6,0),(5.8,.14),(.001,.2)],'borr',np.diag([1.3,.8,1]),30);torno(p,(7.4,3,0),[(2,0),(1.9,.12),(.001,.16)],'borr',None,18);[anel(p,(1,.4,.16),r*1.2,r*.75,.16,c,None,26,4,ach=.4) for r,c in((3.6,'k#6a4ae0'),(2.8,'k#3ac0d0'),(2.0,'k#e8c03a'),(1.2,'k#e04a8a'))]
def lampada(): # calha fluorescente pendurada, uma ponta solta
    p=nova('p_lampada');M=eul(0,6);cx(p,(0,0,36),(16,3.4,1.0),'aco_s',.2,M);[tubo(p,[M@V3(-7,y,0)+V3(0,0,35.3),M@V3(7,y,0)+V3(0,0,35.3)],.5,'luz_y',seg=8,n=3,rug=0) for y in(-.8,.8)];[tubo(p,[V3(s*7,0,36.4-s*.7),V3(s*7.4,0,52)],.14,PRE,seg=4,n=3,rug=0) for s in(-1,1)]
def fios(): # varal de bandeirolas do posto
    p=nova('p_bandeiras');f=lambda x:44.5-5*(1-(x/54)**2);tubo(p,[(x,0,f(x)) for x in np.linspace(-54,54,25)],.14,PRE,seg=5,n=40,rug=0);C=['lata_v','k#ffd02a','lata_a',BR]
    for i in range(23):x=-50.6+i*4.6;[placa(p,[(-1.7,0),(1.7,0),(0,-4.4)],.12,(x,q,f(x)-.1),eul(90+q*30),C[i%4]) for q in(0,)]
def piso():
    p=nova('p_piso');cx(p,(0,0,-.5),(24,24,.9),'conc',.01);g=np.random.RandomState(6)
    for i in range(4):
        for j in range(4):
            x,y=-9+i*6,-9+j*6;m='cre_s' if (i+j)%2 else 'azu_s'
            if (i,j)==(2,1):[placa(p,o,.3,(x,y,0),np.eye(3),m) for o in([(-2.9,-2.9),(1,-2.9),(-.6,.4),(-2.9,1.2)],[(1.5,-2.9),(2.9,-2.9),(2.9,2),(-.1,.5)],[(-2.9,1.8),(-.6,.9),(1.2,2.9),(-2.9,2.9)])];continue
            cx(p,(x,y,-.02),(5.82,5.82,.36),m,.12,eul(g.uniform(-.6,.6),g.uniform(-.6,.6),0))
def bueiro():p=nova('p_ralo');torno(p,(0,0,0),[(4,0),(4,.35),(3.4,.4),(3.3,.2),(.001,.2)],'aco_s',None,30);[cx(p,(x,0,.3),(.5,math.sqrt(max(.1,10.6-x*x))*2,.3),'aco_s',.06) for x in np.arange(-2.7,2.8,.9)]
KIT=(parede,janela,coluna,arco,porta,cabine,pias,maquina,lixo,pneus,bomba,carro,aviso,poca,lampada,fios,piso,bueiro)
def tudo():
    for f in KIT:f()
    return P
def lugares():
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e]);W=112
    [poe('p_piso',-48+i*24,12+j*24,0,90*((i*3+j)%4)) for i in range(5) for j in range(7)]
    for s in(-1,1):
        for k in range(8):y=10+k*20;poe('p_pichada' if (k+(s>0))%3==1 else 'p_parede',s*W/2,y,0,-s*90);(k in((0,6) if s<0 else (1,5))) and poe('p_janela',s*(W/2-.1),y,0,-s*90)
        [poe('p_coluna',s*(W/2-1.8),k*40,0,-s*90) for k in range(5)]
    portais(poe,'p_arco','p_parede','p_porta');[poe('p_coluna',s*37,158) for s in(-1,1)]
    poe('p_cabine',-48.5,60,0,90,1.15);poe('p_pias',50.4,104,0,-90,1.15);poe('p_carro',49.4,60,0,-90,1.12);poe('p_maquina',-49,103,0,82,1.1);poe('p_lixo',-46,88,0,30,1.05);poe('p_pneus',45,18,0,200,1.1);poe('p_pneus',-45,136,0,20);poe('p_bomba',-42,18,0,60,1.1);poe('p_lixo',46,133,0,-60);poe('p_aviso',35,96,0,-30,1.2);poe('p_aviso',-31,40,0,40,1.2)
    [poe('p_poca',x,y,.3,g,e) for x,y,g,e in((20,52,20,1.2),(-22,112,100,1.),(6,18,0,.8))];poe('p_ralo',0,84,.2,0,1.6);[poe('p_lampada',x,y) for x,y in((-22,48),(22,82),(-22,118))];poe('p_bandeiras',0,28);poe('p_bandeiras',0,100);return L
SOLIDO=('p_cabine','p_pias','p_carro','p_maquina','p_lixo','p_pneus','p_bomba')
LUZ=[[-22,32,48,'#ffe08a',55,1.],[22,32,82,'#ffe08a',55,1.],[-22,32,118,'#ffe08a',55,.9],[0,48,150,'#ff6ad8',60,1.2],[40,20,104,'#ffe6a0',34,.8],[34,8,56,'#ffd880',30,1.]]
CEU=('#ffd2ae',.85,4.6,'#ffcf98')
