# Lobby: vila de banheirinhos ao sol. local y = profundidade (0 = fundo/loja, 136 = portao)
from util import *
BR='k#fffaf4';OU='ouro_m';AZ='k#6ac4ff';AZC='k#d8f2ff';RS='k#ff8ab8';AM='k#ffd23a';VM='k#ff5a5a';MD='madeirac'
g=np.random.RandomState(51)
def moita(p,x,y,z,r,m='gra_e'):[bola(p,(x+math.cos(a)*r*.5,y+math.sin(a)*r*.4,z+r*.2*(k%2)),(r*.62,r*.58,r*.56),m if k%2 else 'gra_c',None,2) for k,a in enumerate(np.arange(5)*1.2566)];bola(p,(x,y,z+r*.4),(r*.7,r*.66,r*.6),m,None,2)
def flores(p,x,y,z,n,r,C=(VM,AM,'k#ff8ae0','k#ffffff')):
    for k in range(n):a=g.uniform(0,6.28);q=V3(x+math.cos(a)*g.uniform(.2,1)*r,y+math.sin(a)*g.uniform(.2,1)*r*.7,z+g.uniform(.6,1.4));tubo(p,[q*V3(1,1,0)+V3(0,0,z),q],[.10,.08],'gra_e',seg=4,n=3,rug=0);c=C[k%len(C)];[bola(p,q+V3(math.cos(b)*.34,math.sin(b)*.34,0),(.26,.26,.12),c,None,0) for b in np.arange(5)*1.2566];bola(p,q+V3(0,0,.06),(.2,.2,.14),AM if c!=AM else BR,None,1)
def lote(): # banheirinho aberto. frente -y, 28 de largura por 38 de fundo; centro na privada
    p=nova('c_lote');cx(p,(0,-1,-.1),(28,38,.9),BR,.25)
    for i in range(7):
        for j in range(9):x=-12+i*4;y=-17+j*4;cx(p,(x,y,.38),(3.8,3.8,.24),AZC if (i+j)%2 else 'k#a4dcff',.1)
    # parede do fundo: azulejo, friso, janela redonda
    cx(p,(0,17,10),(28,1.4,20),AZC,.2)
    for i in range(7):
        for j in range(3):cx(p,(-12+i*4,16.2,2.6+j*4),(3.8,.5,3.8),AZ if (i+j)%2 else BR,.2)
    cx(p,(0,15.9,14.6),(28,1.6,.8),OU,.15);cx(p,(0,17,20.6),(29.4,2.6,1.4),BR,.35)
    for s in(-1,1): # muretas laterais em degrau
        cx(p,(s*13.6,8.6,5),(1.2,16,10),AZC,.2);cx(p,(s*13.6,8.6,10.3),(1.9,16.8,.9),BR,.25);cx(p,(s*13.6,-9.4,2.2),(1.2,20,4.4),AZC,.2);cx(p,(s*13.6,-9.4,4.7),(1.9,20.8,.8),BR,.25);[cx(p,(s*12.9,2.6+k*4,2.6+j*4),(.4,3.8,3.8),AZ if (k+j)%2 else BR,.15) for k in range(4) for j in range(2)];[bola(p,(s*13.6,y,z),(1.1,1.1,1.1),OU,None,2) for y,z in((-19.4,5.9),(.8,11.6))]
        tubo(p,[(s*10.4,16,0),(s*10.4,16,24)],.7,BR,seg=10,n=3,rug=0);tubo(p,[(s*12.4,3,.4),(s*12.4,3,20.6)],.7,BR,seg=10,n=3,rug=0);[anel(p,(s*12.4,3,z),.9,.9,.24,OU,None,14,5) for z in(1.4,19.8)]
    anel(p,(7.4,15.9,15.4+3),2.6,2.6,.5,BR,eul(90),28,7);torno(p,(7.4,16.1,18.4),[(2.4,0),(.001,.1)],'luz_j',eul(90),24) if 0 else None
    # espelho, prateleira, toalha, plantinha, tapete
    o=V3(-7.6,15.8,12.4);C=[o+V3(math.cos(a)*2.4,-.4,math.sin(a)*3.0) for a in np.arange(25)*.2618];placa(p,[(math.cos(a)*2.3,math.sin(a)*2.9) for a in np.arange(24)*.2618],.2,o+V3(0,-.1,0),eul(90),'k#c8f0ff');tubo(p,C,.4,OU,seg=7,n=40,rug=0);cx(p,(-7.6,14.8,7.4),(6,2.4,.6),BR,.2);torno(p,(-9.2,14.8,7.7),[(.7,0),(.8,1.4),(.4,1.8),(.4,2.4),(.001,2.4)],RS,None,14);torno(p,(-7,14.8,7.7),[(.6,0),(.6,1.6),(.001,1.6)],AM,None,14);[tubo(p,[(-7,14.8,9.2),(-7+q*.8,14.7,11.4)],[.13,.16],c,seg=5,n=3,rug=0) for q,c in((-1,VM),(1,'k#4a9aff'))]
    tubo(p,[(4.4,15.6,10.4),(10.4,15.6,10.4)],.25,OU,seg=7,n=3,rug=0);[cx(p,(x,15.2,8.3),(2.4,.5,4.4),c,.2) for x,c in((6,RS),(8.9,AM))]
    torno(p,(11,12.6,.5),[(1.2,0),(1.6,1.9),(1.8,2),(1.7,2.5),(.001,2.3)],'k#e8784a',None,18);[tubo(p,[(11,12.6,2.8),(11+math.cos(a)*1.2,12.6+math.sin(a)*1.2,5.8),(11+math.cos(a)*2.6,12.6+math.sin(a)*2.6,5.6+(k%2))],[.4,.6,.04],'gra_e',seg=5,n=8,rug=0,ach=.3) for k,a in enumerate(np.arange(8)*.7854)]
    torno(p,(0,-1,.5),[(8.4,0),(8.4,.22),(8,.3),(.001,.3)],RS,None,44);[anel(p,(0,-1,.78),r,r,.3,c,None,44,5,ach=.4) for r,c in((7.6,BR),(5.6,AM),(3.6,BR))]
    for s in(-1,1):flores(p,s*11.4,-19.6,.2,5,1.7);moita(p,s*11.2,-18.4,.6,1.7)
def placa_():
    p=nova('c_placa')
    # entrada: dois postes com placa
    for s in(-1,1):tubo(p,[(s*8.6,-19,0),(s*8.6,-19,13.6)],.5,MD,seg=9,n=3,rug=0);bola(p,(s*8.6,-19,14.2),(.8,.8,.8),OU,None,2)
    cx(p,(0,-19,12.0),(18.6,1.0,3.8),MD,.35);cx(p,(0,-19.5,12.0),(16.8,.4,2.8),BR,.15)
def toldo(): # telhadinho listrado (o jogo pinta de uma cor por casa)
    p=nova('c_toldo')
    for k in range(9):
        x=-12.8+k*3.2;m=BR if k%2 else 'k#c4c4cc';C=[(18,21.6),(9.6,24.6),(1.6,20.6)]
        for a,b in zip(C,C[1:]):d=math.degrees(math.atan2(b[1]-a[1],a[0]-b[0]));cx(p,(x,(a[0]+b[0])/2,(a[1]+b[1])/2),(3.2,math.hypot(a[0]-b[0],a[1]-b[1])+.3,.7),m,.12,eul(-d))
        bola(p,(x,1.5,19.9),(1.6,.36,1.5),m,None,2)
def vaga():
    p=nova('c_vaga');torno(p,(0,0,0),[(2.6,0),(2.6,.35),(2.1,.6),(1.9,1.0),(2.2,1.25),(2.2,1.55),(2.0,1.65),(.001,1.65)],BR,None,30);[anel(p,(0,0,z),r,r,.13,OU,None,30,5) for z,r in((.42,2.55),(1.4,2.22))];torno(p,(0,0,1.62),[(1.75,0),(1.7,.09),(.001,.09)],AZ,None,26)
def piso(): # calcada de 36 x 17
    p=nova('c_piso');cx(p,(0,0,-.55),(36,17,.9),'k#d8b89a',.01);r=2.34;C=['k#ffeeda','k#ffe2c4','k#fff6ea','k#ffd8c0']
    for j in range(6):
        for i in range(10):
            x=-18+i*4.05+(j%2)*2.02;y=-7.1+j*2.84*1.0;hx_=[(math.cos(a)*r*.94,math.sin(a)*r*.94*.7*1.17) for a in np.arange(6)*1.0472+.5236]
            if abs(x)<16.4:placa(p,hx_,.34,(x,y,-.06),np.eye(3),C[(i*3+j*5)%4],.1)
    [cx(p,(s*17.4,y,.1),(1.2,2.0,.8),BR,.25) for s in(-1,1) for y in np.arange(-7.4,8,2.12)]
def grama_():p=nova('c_grama');cx(p,(0,0,-.5),(40,34,1.0),'gra_c',.02);0
def fonte(): # pato gigante jorrando
    p=nova('c_fonte');torno(p,(0,0,0),[(9,0),(9.2,.6),(8.6,1),(8.6,2.4),(9.2,2.9),(9.2,3.5),(8.2,3.6),(7.9,2.6),(.001,2.4)],BR,None,48);[anel(p,(0,0,z),r,r,.2,OU,None,48,6) for z,r in((1.0,8.75),(3.0,9.3))];torno(p,(0,0,2.9),[(8.0,0),(.001,.06)],'agu_c',None,40);[anel(p,(0,0,3.0),r,r,.12,'k#ffffff',None,40,4,ach=.5) for r in(6.6,5.0)];[cx(p,(math.cos(a)*8.7,math.sin(a)*8.7,1.7),(.5,2.0,1.2),AZ if k%2 else RS,.15,eul(0,0,math.degrees(a))) for k,a in enumerate(np.arange(20)*.31416)]
    torno(p,(0,0,2.8),[(3.6,0),(2.2,1.0),(1.6,3.0),(2.4,4.2),(5.0,5.0),(5.3,5.6),(4.7,5.8),(.001,5.2)],BR,None,34);torno(p,(0,0,8.3),[(4.7,0),(.001,.1)],'agu_c',None,30);o=V3(0,.4,8.2);esc(p,[elip(o+V3(0,.6,2),(3.7,4.5,2.7)),elip(o+V3(0,-1.8,6.4),(2.6,2.6,2.6)),cap(o+V3(0,4.2,3),o+V3(0,5.8,5),1.3,.2)],'k#ffd62a',3200,.2,12);tubo(p,[o+V3(0,-4.0,6.1),o+V3(0,-5.9,5.8)],[1.4,.9],'k#ff7a1e',seg=11,n=4,rug=0,ach=.45);lad(lambda s:(bola(p,o+V3(s*1.35,-3.8,7.4),(.56,.38,.76),'k#17122a',None,2),bola(p,o+V3(s*1.22,-4.16,7.8),(.2,.12,.24),'luz_b',None,1),bola(p,o+V3(s*3.4,1.4,2.6),(.8,2.5,1.7),'k#ffc31e',None,3),bola(p,o+V3(s*2.0,-3.4,6.2),(.5,.3,.32),'k#ff9a6a',None,2)));torno(p,o+V3(0,-1.8,8.6),[(2.0,0),(1.7,1.2),(1.0,1.8),(.001,2)],RS,None,20)
    for k in range(8):a=k*.7854;tubo(p,[(math.cos(a)*r,math.sin(a)*r,z) for r,z in((4.6,8.4),(5.8,9.0),(6.8,7.0),(7.2,3.0))],[.3,.34,.36,.5],'agu_c',seg=7,n=12,rug=0);bola(p,(math.cos(a)*7.2,math.sin(a)*7.2,3.0),(.8,.8,.35),'k#ffffff',None,1)
def poste(): # poste-chuveiro
    p=nova('c_poste');torno(p,(0,0,0),[(1.6,0),(1.6,.6),(.7,1.3),(.42,2)],AZ,None,18);tubo(p,[(0,0,1.6),(0,0,15.4),(0,-1.0,17.6),(0,-3.4,18),(0,-4.4,16.8)],.42,AZ,seg=10,n=26,rug=0);torno(p,(0,-4.5,15.2),[(.4,1.7),(.8,1.4),(2.2,.5),(2.4,0),(2.1,-.2)],AZ,None,24);torno(p,(0,-4.5,14.9),[(2.0,0),(1.8,-.6),(.001,-1.0)],'luz_q',None,22);[anel(p,(0,0,z),.6,.6,.2,OU,None,16,5) for z in(3.4,13.4)]
def arvore():
    p=nova('c_arvore');tubo(p,[(0,0,0),(.4,0,5),(-.3,0,10),(.2,0,15)],[1.8,1.2,1.1,.8],MD,seg=11,n=12,rug=.04);[tubo(p,[(math.cos(a)*.8,math.sin(a)*.8,1),(math.cos(a)*2.8,math.sin(a)*2.8,-.2)],[.8,.3],MD,seg=7,n=4,rug=0) for a in(.4,2.2,4)]
    for x,y,z,r,m in((0,0,19.4,6.4,'gra_c'),(4.8,-1,16.6,4.6,'gra_e'),(-4.8,-1.4,17,4.8,'gra_c'),(1,4,17,4.6,'gra_e'),(-1.4,-3.6,21.4,4.2,'gra_c'),(2.8,-2.6,22.4,3.8,'gra_e')):bola(p,(x,y,z),(r,r,r*.86),m,None,3,)
    for x,y,z in((-5.6,-4.6,13),(4.6,-5,12.4),(0,-6.6,14.6),(7.6,-2,13.6)):tubo(p,[(x,y,z+3),(x,y,z+.9)],.09,MD,seg=4,n=3,rug=0);torno(p,(x,y,z-.9),[(.4,0),(1.1,0),(1.15,.2),(1.15,1.6),(1.1,1.8),(.4,1.8),(.4,0)],BR,None,16)
def loja(): # loja de desentupidores, no fundo. frente -y
    p=nova('c_loja');cx(p,(0,5,11),(34,12,22),RS,.4);cx(p,(0,5,.7),(37,15,1.4),BR,.3);[cx(p,(s*16.6,-1,11),(2,2,22),BR,.3) for s in(-1,1)];cx(p,(0,-1.2,10.4),(30,.6,12.4),'k#5a3a6a',.1);cx(p,(0,-3.4,4.6),(30,4,7),MD,.3);cx(p,(0,-3.6,8.4),(32,5.4,1),BR,.3);[cx(p,(-12+k*6,-5.5,4.6),(5,.4,5),AM if k%2 else RS,.2) for k in range(5)]
    for k in range(9):x=-16+k*4;cx(p,(x,-4,19.0),(4,8.6,.6),BR if k%2 else VM,.12,eul(24));bola(p,(x,-8,16.9),(2,.4,1.6),BR if k%2 else VM,None,2)
    def des(x,y,z,c,e=1.,M=None): M=np.eye(3) if M is None else M;o=V3(x,y,z);tubo(p,[o,o+M@V3(0,0,5*e)],.26*e,'k#e8a850',seg=8,n=3,rug=0);torno(p,o,[(.4*e,0),(1.0*e,-.5*e),(1.4*e,-1.5*e),(1.2*e,-1.5*e),(.001,-.7*e)],c,M,20)
    [des(-11+k*4.4,-2.4,12.6,c) for k,c in enumerate((VM,'k#4a9aff',AM,'k#5ad07a','k#b86af0',OU))];torno(p,(-9,-3.8,8.9),[(2,0),(2,2.2),(1.8,2.2),(.001,.6)],AZ,None,20);[des(-9+a,-3.8+b,11,c,.6,eul(180+a*14,b*14)) for a,b,c in((-.7,0,VM),(.7,.3,AM),(0,-.6,'k#5ad07a'))];[torno(p,(8+a,-3.8,8.9+b),[(.4,0),(1.1,0),(1.1,1.7),(.4,1.7),(.4,0)],BR,None,16) for a,b in((-1.2,0),(1.2,0),(0,1.8))]
    cx(p,(0,1.2,26),(26,2,7),AZ,.8);cx(p,(0,.0,26),(23.6,.6,5),BR,.4);des(0,3,32.8,VM,3.0,eul(0,14));[bola(p,(-12.4+k*3.1,-.1,y),(.42,.42,.42),'luz_y',None,1) for k in range(9) for y in(23.0,29.0)]
def album(): # livro gigante dos bichos
    p=nova('c_album');cx(p,(0,2,.6),(16,9,1.2),BR,.3);[tubo(p,[(s*5,3.4,1),(s*5,1,8)],.6,MD,seg=8,n=3,rug=0) for s in(-1,1)];M=eul(-20);o=V3(0,-.4,9);[cx(p,o+M@V3(s*4.6,.5,0),(9,.7,11.4),'k#8a4ae0',.3,M) for s in(-1,1)];[cx(p,o+M@V3(s*4.4,-.1,.1),(8.2,.8,10.4),BR,.3,M@eul(0,0,s*4)) for s in(-1,1)]
    def bi(x,z,c,r=1.5):q=o+M@V3(x,-.7,z);bola(p,q,(r,.3,r),c,M,2);[(bola(p,q+M@V3(s*.5*r,-.25,.3*r),(.34*r,.15,.38*r),BR,M,1),bola(p,q+M@V3(s*.45*r,-.4,.28*r),(.15*r,.08,.2*r),'k#17122a',M,1)) for s in(-1,1)];tubo(p,[q+M@V3(-.5*r,-.3,-.4*r),q+M@V3(0,-.34,-.6*r),q+M@V3(.5*r,-.3,-.4*r)],.1,'k#17122a',seg=5,n=6,rug=0)
    bi(-4.4,2.4,'k#8adf4a');bi(-4.4,-2.4,'k#c88a5a');bi(4.4,2.4,'k#6ab8ff');q=o+M@V3(4.4,-.7,-2.6);tira(p,[q+M@V3(-1,0,1),q+M@V3(0,0,1.7),q+M@V3(1,0,.8),q+M@V3(0,0,-.2),q+M@V3(0,0,-.8)],.34,'k#17122a',.4);bola(p,q+M@V3(0,0,-1.7),(.4,.2,.4),'k#17122a',None,1);tubo(p,[o+M@V3(0,0,5),o+M@V3(.6,-1,-7)],.7,VM,seg=5,n=5,rug=0,ach=.15)
def portal(): # entrada das salas: privada gigante sorrindo em cima de dois desentupidores
    p=nova('c_portal')
    for s in(-1,1):torno(p,(s*19,0,0),[(5.2,0),(5.4,.8),(4.8,1.2),(4.4,4),(2.8,6.6),(1.6,7.6),(1.5,8.4)],VM,None,34);tubo(p,[(s*19,0,8),(s*19,0,37)],1.5,'k#e8a850',seg=14,n=3,rug=0);[anel(p,(s*19,0,z),1.75,1.75,.4,OU,None,20,6) for z in(10,34)]
    cx(p,(0,0,38.4),(50,6,6.6),AZ,.9);cx(p,(0,-3.2,38.4),(38,.7,4.8),BR,.5);[bola(p,(s*22,-3.1,38.4),(1.5,.7,1.5),OU,None,2) for s in(-1,1)]
    o=V3(0,0,41.4);torno(p,o,[(5.0,0),(4.4,1.2),(4.4,2.6),(7.6,5.6),(9.0,8.0),(9.0,9.4),(7,9.4),(.001,8)],BR,np.diag([1,.72,1]),40);cx(p,o+V3(0,4.4,13.6),(15,5,10),BR,1.2);cx(p,o+V3(0,4.4,19.2),(17,6.6,1.6),AZ,.6);lad(lambda s:(bola(p,o+V3(s*3.3,-3.6,8.0),(2.2,1.6,2.8),BR,None,3),bola(p,o+V3(s*3.0,-5.0,8.0),(1.2,.6,1.8),'k#17122a',None,2),bola(p,o+V3(s*2.6,-5.5,8.9),(.4,.2,.5),'luz_b',None,1),bola(p,o+V3(s*6.4,-4.2,5.6),(1.2,.5,.8),'k#ff9ac0',None,2)));tubo(p,[o+V3(-2.6,-4.6,4.8),o+V3(0,-5.4,3.2),o+V3(2.6,-4.6,4.8)],.42,'k#17122a',seg=7,n=12,rug=0)
    for x,h,m in((-7.4,9,'agu_c'),(-4,12,'agu_c'),(0,14,'agu_c'),(4,12,'agu_c'),(7.4,9,'agu_c')):tubo(p,[o+V3(x*.6,-1,9),o+V3(x*.9,-2,9+h*.5),o+V3(x*1.7,-3,9+h*.35),o+V3(x*2.0,-3.4,5)],[1.0,1.1,.9,.2],m,seg=9,n=14,rug=0)
def muro(): # 20 de largura: mureta de azulejo com cerca viva
    p=nova('c_muro');cx(p,(0,0,4),(20,2.4,8),AZC,.2);[cx(p,(-8+i*4,-1.3,2.4+j*3.6),(3.7,.5,3.4),AZ if (i+j)%2 else BR,.2) for i in range(5) for j in range(2)];cx(p,(0,0,8.4),(20,3.6,1),BR,.3);[bola(p,(-8+k*4,.4,11+(k%2)*.9),(3,2.5,3.2),'gra_e' if k%2 else 'gra_c',None,2) for k in range(5)];[bola(p,(-9+k*2.6,-1.9-.2*(k%2),11.6+1.6*math.sin(k*2.)),(.44,.3,.44),[RS,BR,AM][k%3],None,1) for k in range(8)]
def morro():p=nova('c_morro');bola(p,(0,0,-6),(46,20,30),'gra_c',None,4);[(tubo(p,[(x,-8,h),(x,-8,h+6)],[1.0,.8],MD,seg=7,n=3,rug=0),bola(p,(x,-8,h+9),(5,4.6,5),'gra_e',None,2)) for x,h in((-22,15),(-8,21),(14,20),(27,12))]
def casinha(): # vizinhanca ao fundo
    p=nova('c_casinha');cx(p,(0,0,10),(18,12,20),'k#ffe8c8',.4);[cx(p,(s*5,0,24),(13.4,15,1.4),VM,.3,eul(0,s*42)) for s in(-1,1)];placa(p,[(-9,0),(9,0),(0,8.4)],11.6,(0,0,20),eul(90),'k#ffe8c8',.1);[(cx(p,(x,-6.2,z),(4.6,.6,5),BR,.15),cx(p,(x,-6.5,z),(3.6,.4,4),AZ,.08)) for x,z in((-4.6,13),(4.6,13))];cx(p,(0,-6.3,4.4),(5,.7,8.8),'k#8a5ad0',.3);cx(p,(6,2,28),(3,3,7),'k#e8a080',.2);bola(p,(1.6,-6.9,4.4),(.4,.4,.4),OU,None,1)
KIT=(lote,placa_,toldo,vaga,piso,grama_,fonte,poste,arvore,loja,album,portal,muro,morro,casinha)
def tudo():
    for f in KIT:f()
    return P
def lugares(): # no jogo z = 136 - y
    L=[];poe=lambda n,x,y,z=0,g=0,e=1.:L.append([n,x,y,z,g,e])
    [poe('c_piso',0,8.5+k*17) for k in range(8)];[poe('c_grama',s*37,17+k*34) for s in(-1,1) for k in range(4)]
    for i in range(8):
        s=-1 if i%2==0 else 1;y=136-(20+(i//2)*31);poe('c_lote',s*38,y,.1,-s*90);poe('c_toldo',s*38,y,.1,-s*90);poe('c_placa',s*38,y,.1,-s*90)
        for v in range(8):poe('c_vaga',s*(22+(v//2)*6.4),y+(-9.6 if v%2==0 else 9.6),.6)
    poe('c_loja',0,-4,0,180);poe('c_album',-26,4.5,0,125,.72);poe('c_fonte',0,52,0,0,.72);[poe('c_poste',s*16.6,y,0,s*-90) for s in(-1,1) for y in(28,68,98,124)]
    [poe('x_treino%d'%(k+1),(-12.5 if k%2==0 else 12.5),(69.5 if k<2 else 38.5),.1,90 if k%2==0 else -90,.95) for k in range(4)]
    poe('x_missoes',-11.5,100.5,.1,62);poe('x_ranking',11.5,100.5,.1,-62);poe('x_presente',0,82,.1,0,.8)
    [poe('c_muro',s*57.5,10+k*20,0,-s*90) for s in(-1,1) for k in range(7)];[poe('c_muro',x,-1,0,180) for x in(-47,-27,27,47)];poe('c_portal',0,138);[poe('c_muro',s*x,137.4) for s in(-1,1) for x in(34,54)]
    for x,y,e in((-66,10,1.2),(68,30,1.4),(-70,58,1.5),(66,76,1.2),(-68,104,1.3),(70,122,1.5),(-36,-10,1.1),(38,-12,1.3)):poe('c_arvore',x,y,0,x*3,e)
    [poe('c_casinha',x,y,0,g_,1.4) for x,y,g_ in((-84,34,90),(86,54,-90),(-86,84,90),(86,100,-90),(-30,-30,180),(34,-32,180))];[poe('c_morro',x,y,-6,g_,1.2) for x,y,g_ in((-124,30,90),(-124,100,90),(126,40,-90),(126,110,-90),(-50,-74,180),(50,-74,180))];return L
SOLIDO=('x_treino1','x_treino2','x_treino3','x_treino4','x_missoes','x_ranking','x_presente','c_fonte','c_loja','c_album')
LUZ=[];CEU=('#9ad4ff',.75,4.6,'#fff0cc')
CAM=dict(jogo=((3,28,11),(-2,90,14),22),cima=((-40,-26,64),(2,70,0),28),canto=((8,100,11),(-40,78,8),24),outro=((4,86,11),(-6,10,13),22))
