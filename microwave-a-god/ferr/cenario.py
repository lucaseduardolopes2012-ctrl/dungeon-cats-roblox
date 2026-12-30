# Olimpo: kit de pecas (coluna, templo, braseiro, arvore, nuvem...) + micro-ondas. 1 unidade = 2 studs
from forma import *
from monstros import P,J,nova,elip,cap,esculpe,dobra,rebite,pena,meandro,booleana
def ST(m='marmore_l'):return m
def fuste(p,z0,z1,r0,r1,mat='marmore_l',nf=18,topo=None): # coluna canelada
    n=nf*4;k=9;V=[];G=[]
    for j in range(k):
        u=j/(k-1);r=(r0+(r1-r0)*u)*(1+.035*math.sin(u*3.14))
        for i in range(n):a=2*np.pi*i/n;q=r*(1-.085*abs(math.sin(a*nf/2))**.7);z=z0+(z1-z0)*u+(topo(a)*u**3 if topo else 0);V.append((math.cos(a)*q,math.sin(a)*q,z));G.append((a*2,z,0))
    F=[[j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i] for j in range(k-1) for i in range(n)];V.append((0,0,z1-(.5 if topo else 0)));G.append((0,0,0));F+=[[(k-1)*n+i,(k-1)*n+(i+1)%n,n*k] for i in range(n)];p.add(V,F,mat,G)
def basecol(p,r):
    caixa(p,(0,0,.22),(r*2.9,r*2.9,.44),'marmore_l',None,.05,.01,meio=False);torno(p,(0,0,.44),[(r*1.36,0),(r*1.42,.10),(r*1.36,.22),(r*1.16,.27),(r*1.12,.38),(r*1.24,.44),(r*1.26,.54),(r*1.18,.62),(r*1.0,.68)],'marmore_l',None,40)
def coluna():
    p=nova('coluna');r=.92;basecol(p,r);fuste(p,1.1,9.4,r,r*.84);torno(p,(0,0,9.35),[(r*.84,0),(r*.95,.06),(r*.95,.16),(r*.86,.22),(r*1.08,.55),(r*1.1,.62),(.01,.64)],'marmore_l',None,40);anel(p,(0,0,9.47),r*.95,r*.95,.055,'ouro_m',None,40,6);caixa(p,(0,0,10.22),(r*2.7,r*2.5,.26),'marmore_l',None,.05,meio=False);caixa(p,(0,0,10.42),(r*2.9,r*2.9,.18),'marmore_l',None,.04,meio=False)
    for y in (-1,1):
        for s in (-1,1): # volutas
            c=V3(s*r*1.12,y*r*1.16,9.88);tubo(p,[c+V3(s*math.cos(a)*q,0,math.sin(a)*q) for a,q in zip(np.linspace(1.57,1.57-12.0,34),np.linspace(.44,.07,34))],np.linspace(.10,.05,34),'marmore_l',seg=6,n=34,rug=0);bola(p,c+V3(0,y*.05,0),(.10,.09,.10),'ouro_m')
        dobra(p,[(-r*1.12,y*r*1.16,10.32),(0,y*r*1.16,10.22),(r*1.12,y*r*1.16,10.32)],.10,'marmore_l')
def hera(p,z0,z1,r,n):
    for q in range(3):
        a0=q*2.1;C=[(math.cos(a0+t*2.4)*r*1.02,math.sin(a0+t*2.4)*r*1.02,z0+(z1-z0)*t*(.6+.2*q)) for t in np.linspace(0,1,9)];tubo(p,C,[.05,.04,.015],'galho',seg=5,n=20,rug=0)
        for c in suave(C,n):
            for _ in range(2):o=c+R.normal(size=3)*.10;no=nz(V3(o[0],o[1],0));pena(p,o,nz(no*.5+V3(R.uniform(-1,1),R.uniform(-1,1),-.6)),no,R.uniform(.30,.48),.15,'folha_h',.2,4)
def coluna_q():
    p=nova('coluna_q');r=.92;basecol(p,r);fuste(p,1.1,5.0,r,r*.93,topo=lambda a:.9*math.sin(a+1)+.35*math.sin(a*3)+.25*math.sin(a*7+2));hera(p,.7,5.4,r,26)
    for x,y,h,an in ((2.6,-1.0,1.7,18),(3.7,1.0,1.1,75)):
        q=Peca('t');fuste(q,-h/2,h/2,r*.93,r*.90);M=eul(90,0,an);p.add(np.vstack(q.V)@M.T+V3(x,y,r*.9),q.F,'marmore_l',np.vstack(q.G))
    for i in range(12):a=R.uniform(-1.4,1.6);d=R.uniform(1.6,4.6);k=R.uniform(.12,.42);pedra(p,(math.cos(a)*d,math.sin(a)*d,k*.5),(k,k*.9,k*.7),'marmore_l',n=2,cortes=9)
def templo(): # corpo; as colunas entram na montagem
    p=nova('templo');W,D=26.,18.
    for k in range(4):caixa(p,(0,0,.35+k*.7),(W+6-k*1.6,D+6-k*1.6,.7),'marmore_l',None,.06,.004,meio=False)
    z=2.8;caixa(p,(0,1.5,z+5.2),(W-7,D-7,10.4),'marmore_l',None,.08,meio=False);t=z+10.5
    caixa(p,(0,0,t+.45),(W,D,.9),'marmore_l',None,.06,meio=False);caixa(p,(0,0,t+1.5),(W-.3,D-.3,1.2),'azul_t',None,.04,meio=False);caixa(p,(0,0,t+2.3),(W+1.4,D+1.4,.4),'marmore_l',None,.08,meio=False)
    for s in (-1,1):
        for i in range(17):x=-W/2+.9+i*(W-1.8)/16;caixa(p,(x,s*(D/2-.08),t+1.5),(.75,.30,1.2),'marmore_l',None,.05,meio=False);[caixa(p,(x+q,s*(D/2+.08),t+1.5),(.12,.10,1.0),'ouro_m',None,.02,meio=False) for q in (-.2,.2)]
        for i in range(12):y=-D/2+.9+i*(D-1.8)/11;caixa(p,(s*(W/2-.08),y,t+1.5),(.30,.75,1.2),'marmore_l',None,.05,meio=False)
    h=4.6;zt=t+2.5
    for s in (-1,1):
        y=s*(D/2+.3);V=[(-W/2,y,zt),(W/2,y,zt),(0,y,zt+h)];p.add(V,[[0,1,2] if s<0 else [0,2,1]],'azul_t',np.array(V))
        for q in (-1,1):tubo(p,[(q*(W/2+.9),y-s*-.15,zt+.1),(0,y-s*-.15,zt+h+.35)],.38,'marmore_l',seg=4,n=3,rug=0,gira=.785);tubo(p,[(q*(W/2+.9),y+s*.45,zt+.35),(0,y+s*.45,zt+h+.6)],.13,'ouro_m',seg=6,n=3,rug=0)
    Y=-D/2-.35;S=eul(90);c=V3(0,Y,zt+1.75);torno(p,c,[(.01,.45),(.6,.42),(1.0,.25),(1.15,.0)],'ouro_m',S,40) # sol do frontao
    for i in range(20):a=2*np.pi*i/20;r=2.1 if i%2 else 1.65;p.add([c+S@V3(math.cos(a-.12)*1.2,math.sin(a-.12)*1.2,.05),c+S@V3(math.cos(a+.12)*1.2,math.sin(a+.12)*1.2,.05),c+S@V3(math.cos(a)*r,math.sin(a)*r,.05)],[[0,1,2]],'ouro_m',np.zeros((3,3)))
    for s in (-1,1):
        for k in range(5):dobra(p,[(s*(2.6+k*.4),Y,zt+1.9-k*.12),(s*(4.6+k*.9),Y-.1,zt+1.5-k*.25),(s*(6.8+k*.8),Y,zt+.45+.05*k)],[.16,.13,.03],'ouro_m')
        n=34;V=[(s*(W/2+.9),-D/2-.5,zt+.2),(s*(W/2+.9),D/2+.5,zt+.2),(0,D/2+.5,zt+h+.45),(0,-D/2-.5,zt+h+.45)];p.add(V,[[0,1,2,3] if s>0 else [0,3,2,1]],'telha_a',np.array(V))
        for i in range(n):y=-D/2-.4+i*(D+.8)/(n-1);tubo(p,[(s*(W/2+.95),y,zt+.25),(0,y,zt+h+.5)],.17,'telha_a',seg=6,n=9,rug=.05)
    tubo(p,[(0,-D/2-.7,zt+h+.62),(0,D/2+.7,zt+h+.62)],.32,'ouro_m',seg=10,n=4,rug=0)
    for x,zz,k in ((0,zt+h+.7,1.5),(-W/2-.8,zt+.4,.9),(W/2+.8,zt+.4,.9)):
        for i in range(7):a=(i-3)*.42;dobra(p,[(x,-D/2-.4,zz),(x+math.sin(a)*k*.7,-D/2-.4,zz+math.cos(a)*k*.8),(x+math.sin(a)*k*1.1,-D/2-.55,zz+math.cos(a)*k*1.15)],[.10*k,.16*k,.03],'ouro_m')
    y=1.5-(D-7)/2;caixa(p,(0,y,z+4.1),(6.2,.5,8.2),'ouro_m',None,.08,meio=False);caixa(p,(0,y-.16,z+3.8),(5.0,.4,7.4),'luz_ouro',None,.03,meio=False) # porta acesa
    for s in (-1,1):caixa(p,(s*1.75,y-.42,z+3.8),(1.5,.16,7.3),'bronze_m',eul(0,0,s*14),.05,meio=False);[caixa(p,(s*1.75,y-.55,z+1.2+k*1.75),(1.05,.14,1.35),'ouro_m',eul(0,0,s*14),.05,meio=False) for k in range(4)]
    for s in (-1,1):caixa(p,(s*(W/2-6.2),y-.10,z+6.),(2.0,.12,6.4),'manto',None,.02,meio=False);torno(p,(s*(W/2-6.2),y-.2,z+6.6),[(.01,.1),(.5,.08),(.6,0)],'ouro_m',S,24)
def braseiro():
    p=nova('braseiro');torno(p,(0,0,0),[(1.0,0),(1.0,.25),(.8,.35),(.8,.55),(.6,.65),(.001,.65)],'marmore_l',None,28)
    for i in range(3):a=i*2.094+.5;d=V3(math.cos(a),math.sin(a),0);tubo(p,[d*.62+V3(0,0,.6),d*.34+V3(0,0,1.5),d*.60+V3(0,0,2.5),d*.86+V3(0,0,2.75)],[.10,.075,.08,.10],'bronze_m',seg=8,n=14,rug=0);bola(p,d*.62+V3(0,0,.70),(.17,.17,.12),'ouro_m')
    torno(p,(0,0,2.45),[(.001,0),(.5,.03),(.95,.28),(1.2,.72),(1.32,.80),(1.32,.92),(1.18,.92),(1.0,.62),(.001,.55)],'bronze_m',None,40);anel(p,(0,0,3.32),1.30,1.30,.07,'ouro_m',None,40,6);anel(p,(0,0,1.5),.36,.36,.05,'ouro_m',None,24,6)
    for i in range(12):a=i*.5236;rebite(p,(math.cos(a)*1.10,math.sin(a)*1.10,2.95),.075,'ouro_m')
    for i in range(16):a=R.uniform(0,6.28);r=R.uniform(0,.8);pedra(p,(math.cos(a)*r,math.sin(a)*r,3.15),(.24,.2,.18),'brasa',n=1,cortes=5)
    for i in range(15):
        a=i*2.4;r=.72*math.sqrt(i/15);h=(2.3-1.6*r)*R.uniform(.8,1.15);o=V3(math.cos(a)*r,math.sin(a)*r,3.1);w=R.uniform(-.2,.2);tubo(p,[o,o+V3(w,.1,h*.35),o*V3(.6,.6,1)+V3(-w,0,h*.7),o*V3(.35,.35,1)+V3(w*.6,0,h)],[.20,.27,.14,.01],'fogo',seg=7,n=12,rug=0)
def oliveira():
    p=nova('oliveira');T=[]
    for i in range(5):a=i*1.257;d=V3(math.cos(a),math.sin(a),0);tubo(p,[d*.95+V3(0,0,-.1),d*.45+V3(0,0,.6),eul(0,0,60)@d*.28+V3(.1,0,2.0),eul(0,0,120)@d*.3+V3(.1,.1,3.2)],[.24,.33,.27,.22],'casca',seg=8,n=14,rug=.09)
    C=[]
    for i in range(8):
        a=i*.785+.2;d=V3(math.cos(a),math.sin(a),0);e=V3(.1,.1,3.1)+d*R.uniform(1.7,2.9)+V3(0,0,R.uniform(1.4,3.2));tubo(p,[(.1,.1,3.0),V3(.1,.1,3.1)+d*.9+V3(0,0,.7),e],[.20,.13,.05],'casca',seg=7,n=9,rug=.06);C.append((e,R.uniform(1.25,1.7)))
    C.append((V3(.1,.1,6.3),1.7))
    for c,r in C:
        bola(p,c,(r*.72,r*.72,r*.55),'folha_e',n=2,rug=.1)
        for _ in range(170):d=nz(R.normal(size=3)*V3(1,1,.85));o=c+d*r*V3(1,1,.78)*R.uniform(.80,1.04);pena(p,o,nz(d*.6+R.normal(size=3)*.6),nz(d+V3(0,0,.5)),R.uniform(.42,.62),.135,'folha_o' if R.rand()<.85 else 'folha_e',.15,4)
    for _ in range(26):c,r=C[R.randint(9)];d=nz(R.normal(size=3));bola(p,c+d*r*.93,(.10,.10,.13),'ouro_m' if R.rand()<.6 else 'oliva',n=1)
def cipreste():
    p=nova('cipreste');tubo(p,[(0,0,0),(0,0,1.6)],[.26,.2],'casca',seg=8,n=4)
    torno(p,(0,0,1),[(.3,0),(.9,.9),(1.0,2.5),(.7,5.5),(.02,9.)],'folha_e',None,14)
    for i in range(900):u=R.uniform(0,1)**1.2;z=1.0+u*8.9;r=np.interp(u,[0,.12,.3,.65,1],[.5,1.08,1.15,.80,.05]);a=R.uniform(0,6.28);d=V3(math.cos(a),math.sin(a),0);pena(p,d*r*.88+V3(0,0,z),d*.45+V3(0,0,1),d,R.uniform(.45,.75),.14,'folha_c' if R.rand()<.7 else 'folha_e',-.1,4)
def nuvem(i):
    p=nova(f'nuvem{i}');L=[elip((0,0,0),(4.6,2.6,1.3))];
    for k in range(16):a=R.uniform(-1,1);r=R.uniform(1.1,2.1)*(1-.45*abs(a));L.append(elip((a*5.4,R.uniform(-1.4,1.4),R.uniform(.1,1.5)*(1-.5*abs(a))),(r,r*.9,r*.85)))
    esculpe(p,L,'nuvem',.20,5,.03,1.2,3800)
def balaustre():
    p=nova('balaustre');caixa(p,(0,0,.18),(9.2,1.0,.36),'marmore_l',None,.05,meio=False);caixa(p,(0,0,2.1),(9.2,.9,.30),'marmore_l',None,.07,meio=False);[tubo(p,[(-4.6,y,2.1),(4.6,y,2.1)],.045,'ouro_m',seg=6,n=3,rug=0) for y in (-.46,.46)]
    for i in range(10):torno(p,(-4.1+i*.91,0,.36),[(.17,0),(.17,.12),(.10,.2),(.22,.6),(.20,.8),(.09,1.25),(.16,1.42),(.16,1.6)],'marmore_l',None,12)
def altar(): # base de cada jogador
    p=nova('altar')
    for k,(r,z) in enumerate(((6.6,.0),(6.0,.35),(5.4,.70))):torno(p,(0,0,z),[(r+.12,0),(r+.12,.06),(r,.12),(r,.35),(.001,.35)],'marmore_l',None,64)
    anel(p,(0,0,1.05),5.1,5.1,.09,'ouro_m',None,64,6);anel(p,(0,0,1.05),2.6,2.6,.07,'ouro_m',None,48,6);meandro(p,(0,0,0),6.03,6.03,.54,44,.26,'ouro_m')
    for i in range(6):
        a=math.radians(20+i*28);c=V3(math.cos(a)*4.25,math.sin(a)*4.25,1.05);torno(p,c,[(.85,0),(.85,.18),(.68,.26),(.60,1.1),(.76,1.25),(.76,1.42),(.001,1.42)],'marmore_l',None,28);anel(p,c+V3(0,0,1.34),.77,.77,.045,'ouro_m',None,28,6);torno(p,c+V3(0,0,1.42),[(.55,0),(.50,.03),(.001,.03)],'luz_ouro',None,24)
def ilha():
    p=nova('ilha');pedra(p,(0,0,-6.5),(9,7.5,7),'rocha_o',n=4,cortes=30,prof=.62);torno(p,(0,0,-.6),[(.01,.6),(5.5,.55),(7.4,.3),(7.9,-.3),(7.2,-.9)],'grama',None,40)
    for i in range(16):a=R.uniform(0,6.28);k=R.uniform(1.2,2.8);pedra(p,(math.cos(a)*7.0,math.sin(a)*6.0,-1.6-k*.8),(k,k,k*1.6),'rocha_o',n=2,cortes=10)
    V=[];G=[] # cachoeira
    for j in range(16):
        for i in range(5):V.append((7.4+.9*min(j,3)/3+.05*math.sin(i*2+j),(i-2)*.55*(1+.03*j),-.05-(max(j-1,0)*1.4)));G.append((i*1.5,j*.35,0))
    p.add(V,[[j*5+i,(j+1)*5+i,(j+1)*5+i+1,j*5+i+1] for j in range(15) for i in range(4)],'agua',G)
def tufog():
    p=nova('tufog')
    for i in range(11):a=R.uniform(0,6.28);d=V3(math.cos(a),math.sin(a),0);h=R.uniform(.35,.70);pena(p,d*R.uniform(0,.22),d*.45+V3(0,0,1),d,h,.045,'grama_l',.35,4)
def flor():
    p=nova('flor_')
    for i in range(4):
        o=V3(R.uniform(-.4,.4),R.uniform(-.4,.4),0);h=R.uniform(.4,.7);tubo(p,[o,o+V3(.03,0,h)],.018,'grama_l',seg=4,n=3,rug=0);c=o+V3(.03,0,h);m=['petala_r','petala_b','petala_a'][i%3]
        for k in range(6):a=k*1.047;d=V3(math.cos(a),math.sin(a),0);pena(p,c,d+V3(0,0,.35),V3(0,0,1),.17,.06,m,.2,4)
        bola(p,c+V3(0,0,.03),(.05,.05,.04),'ouro_m',n=1)
def chao():
    p=nova('chao_o');n=128;RR=[0]+list(np.linspace(1.5,76,52));V=[(0,0,0)];
    for r in RR[1:]:V+=[(math.cos(2*np.pi*i/n)*r,math.sin(2*np.pi*i/n)*r,0) for i in range(n)]
    for r,z in ((77,-.3),(77,-2),(75.5,-3.4),(72,-5)):V+=[(math.cos(2*np.pi*i/n)*(r+(.6*math.sin(i*1.7) if z<-1 else 0)),math.sin(2*np.pi*i/n)*(r+(.6*math.sin(i*2.3) if z<-1 else 0)),z) for i in range(n)]
    k=len(RR)+3;F=[[0,1+i,1+(i+1)%n] for i in range(n)]+[[1+j*n+i,1+(j+1)*n+i,1+(j+1)*n+(i+1)%n,1+j*n+(i+1)%n] for j in range(k-1) for i in range(n)];p.add(V,F,'piso',np.array(V,float))
def microondas():
    p=nova('micro',(0,0,0));W,D,H=6.0,3.7,3.9;Z=1.15;c=Z+H/2;f=-D/2 # caixa oca de marmore
    for x,y,z,a,b,h in ((0,0,Z+.18,W,D,.36),(0,0,Z+H-.18,W,D,.36),(-W/2+.18,0,c,.36,D,H),(0,D/2-.15,c,W,.30,H),(W/2-.80,0,c,1.60,D-.06,H-.1)):caixa(p,(x,y,z),(a,b,h),'rachado',None,.07,meio=False)
    for z in (Z+.02,Z+H-.02):
        for y in (f,D/2):tubo(p,[(-W/2,y,z),(W/2,y,z)],.12,'bronze_m',seg=10,n=3,rug=0)
        for x in (-W/2,W/2):tubo(p,[(x,f,z),(x,D/2,z)],.12,'bronze_m',seg=10,n=3,rug=0)
    for x in (-W/2,W/2): # coluninhas nos cantos
        for y in (f,D/2):
            q=Peca('t');fuste(q,Z+.25,Z+H-.25,.21,.18,nf=10);p.add(np.vstack(q.V)*V3(1,1,1)+V3(x,y,0),q.F,'marmore_l',np.vstack(q.G));[torno(p,(x,y,z),[(.20,-.12),(.30,-.08),(.30,.08),(.20,.12)],'ouro_m',None,20) for z in (Z+.18,Z+H-.18)]
    for sx in (-1,1): # patas de leao
        for sy in (-1,1):
            o=V3(sx*(W/2-.45),sy*(D/2-.45),0);L=[cap(o+V3(0,0,1.25),o+V3(sx*.12,sy*.10,.55),.36,.22),elip(o+V3(sx*.10,sy*.30-.12*(sy>0),.26),(.34,.40,.24))]+[elip(o+V3(sx*.10+(k-1.5)*.16,sy*.62,.17),(.10,.17,.15)) for k in range(4)];esculpe(p,L,'bronze_m',.035,2,0,3,1500);[tubo(p,[o+V3(sx*.10+(k-1.5)*.16,sy*.74,.18),o+V3(sx*.10+(k-1.5)*.16,sy*.88,.14),o+V3(sx*.10+(k-1.5)*.16,sy*.93,.02)],[.05,.04,.004],'dente',seg=6,n=6,rug=0) for k in range(4)]
    x0,x1=-W/2+.36,W/2-1.6;xm=(x0+x1)/2;w=x1-x0 # dentro: brilho, prato e a bola de energia
    caixa(p,(xm,D/2-.36,c),(w,.06,H-.7),'luz_forno',None,.02,meio=False);torno(p,(xm,.05,Z+.40),[(1.5,0),(1.5,.08),(1.35,.12),(.001,.08)],'vidro_p',None,40);anel(p,(xm,.05,Z+.50),1.45,1.45,.05,'ouro_m',None,40,6)
    bola(p,(xm,.1,Z+1.75),(.62,.62,.62),'luz_ouro',n=3)
    for i in range(9):a=i*2.4;b=i*1.3;d=nz(V3(math.cos(a),math.sin(a)*.5,math.sin(b)));e=nz(np.cross(d,V3(.3,1,.2)));tubo(p,[V3(xm,.1,Z+1.75)+d*.6,V3(xm,.1,Z+1.75)+d*.85+e*.20,V3(xm,.1,Z+1.75)+d*1.05-e*.12,V3(xm,.1,Z+1.75)+d*1.35],[.05,.04,.03,.004],'luz_azul',seg=5,n=9,rug=0)
    q=nova('micro_porta',(x0,f,c));y=f-.13;hh=H-.55 # porta
    for z in (c-hh/2+.21,c+hh/2-.21):caixa(q,(xm,y,z),(w-.05,.30,.42),'bronze_m',None,.09,meio=False)
    for x in (x0+.22,x1-.22):caixa(q,(x,y,c),(.42,.30,hh),'bronze_m',None,.09,meio=False)
    a,b=w/2-.42,hh/2-.42;[dobra(q,[(xm+s*a,y-.15,c-b),(xm+s*a,y-.15,c+b)],.055,'ouro_m') for s in (-1,1)];[dobra(q,[(xm-a,y-.15,c+s*b),(xm+a,y-.15,c+s*b)],.055,'ouro_m') for s in (-1,1)];[rebite(q,(xm+sx*(w/2-.21),y-.16,c+sz*(hh/2-.21)),.085,'ouro_m') for sx in (-1,1) for sz in (-1,1)]
    caixa(q,(xm,y+.04,c),(a*2,.04,b*2),'vidro_p',None,.01,meio=False)
    raio_(q,(x1-.10,y-.42,c),2.5,'ouro_m',.16);[tubo(q,[(x1-.12,y-.1,c+s*.8),(x1-.12,y-.42,c+s*.8)],.07,'bronze_m',seg=7,n=3,rug=0) for s in (-1,1)]
    xp=W/2-.78;caixa(p,(xp,f-.04,c),(1.22,.20,H-.75),'bronze_m',None,.06,meio=False);caixa(p,(xp,f-.13,Z+H-.92),(1.0,.10,.62),'preto',None,.03,meio=False) # painel com relogio aceso
    seg={'1':'bc','8':'abcdefg'};S7=dict(a=(0,.18,1),g=(0,0,1),d=(0,-.18,1),f=(-.10,.09,0),b=(.10,.09,0),e=(-.10,-.09,0),c=(.10,-.09,0))
    for ch,x in (('1',-.12),('8',.24)):
        for s in seg[ch]:dx,dz,hz=S7[s];caixa(p,(xp+x+dx,f-.19,Z+H-.92+dz),(.17,.03,.04) if hz else (.04,.03,.15),'luz_azul',None,.008,meio=False)
    for k,(z,r) in enumerate(((Z+1.95,.43),(Z+.92,.33))): # botoes
        o=V3(xp,f-.14,z);M=eul(90);torno(p,o,[(.001,.30),(r*.6,.30),(r*.72,.24),(r*.80,.05),(r,.04),(r,-.02)],'ouro_m',M,32);[p.add([o+M@V3(math.cos(a-.16)*r*1.05,math.sin(a-.16)*r*1.05,.02),o+M@V3(math.cos(a+.16)*r*1.05,math.sin(a+.16)*r*1.05,.02),o+M@V3(math.cos(a)*r*1.32,math.sin(a)*r*1.32,.02)],[[0,1,2]],'ouro_m',np.zeros((3,3))) for a in np.arange(12)*.5236];caixa(p,o+V3(0,-.31,r*.25),(.07,.05,r*.75),'luz_forno' if k else 'preto',None,.01,meio=False)
    t=Z+H+.05;caixa(p,(0,0,t+.12),(W+.7,D+.6,.26),'marmore_l',None,.06,meio=False);h=1.55 # frontao no teto
    for s in (-1,1):
        y=s*(D/2+.05);V=[(-W/2-.1,y,t+.25),(W/2+.1,y,t+.25),(0,y,t+.25+h)];p.add(V,[[0,1,2] if s<0 else [0,2,1]],'azul_t',np.array(V));[tubo(p,[(q*(W/2+.3),y+s*.05,t+.30),(0,y+s*.05,t+.35+h)],.15,'marmore_l',seg=4,n=3,rug=0,gira=.785) for q in (-1,1)];[tubo(p,[(q*(W/2+.3),y+s*.20,t+.42),(0,y+s*.20,t+.47+h)],.055,'ouro_m',seg=6,n=3,rug=0) for q in (-1,1)]
        V=[(s*(W/2+.35),-D/2-.25,t+.33),(s*(W/2+.35),D/2+.25,t+.33),(0,D/2+.25,t+.42+h),(0,-D/2-.25,t+.42+h)];p.add(V,[[0,1,2,3] if s>0 else [0,3,2,1]],'telha_a',np.array(V))
        for i in range(12):y=-D/2-.18+i*(D+.36)/11;tubo(p,[(s*(W/2+.38),y,t+.36),(0,y,t+.45+h)],.095,'telha_a',seg=6,n=7,rug=.04)
    tubo(p,[(0,-D/2-.35,t+.5+h),(0,D/2+.35,t+.5+h)],.12,'ouro_m',seg=8,n=3,rug=0);raio_(p,(0,f-.22,t+.82),1.15,'ouro_m',.12)
    for s in (-1,1):
        for k in range(6):o=V3(s*(.55+k*.21),f-.12,t+.42+.07*k*(k<4));pena(p,o,V3(s*1,0,.8),V3(0,-1,0),.34,.085,'ouro_m',.1,5);pena(p,o,V3(s*1,0,-.25),V3(0,-1,0),.28,.07,'ouro_m',.1,5)
def raio_(p,c,h,mat,e): # raio de Zeus em 3D
    O=np.array([(.10,.5),(-.22,.02),(-.02,.04),(-.14,-.5),(.24,.10),(.03,.08),(.26,.5)])*h;c=np.array(c,float);n=len(O);V=[c+V3(x,y,z) for y in (-e/2,e/2) for x,z in O]+[c+V3(x*.8,-e*.9,z*.86) for x,z in O]
    F=[[i,(i+1)%n,n+(i+1)%n,n+i] for i in range(n)]+[[i,14+i,14+(i+1)%n,(i+1)%n] for i in range(n)]
    for t in ((0,1,2),(0,2,5),(0,5,6),(5,2,3),(5,3,4)):F+=[[14+i for i in t],[n+i for i in t[::-1]]]
    p.add(V,F,mat,np.array(V))
def heroi(): # avatar generico de blocos, de toga (so para a foto)
    p=nova('heroi');k=.5
    for x in (-.5,.5):caixa(p,(x*k,0,1*k),(.96*k,1*k,2*k),'pele_h',None,.05,meio=False);caixa(p,(x*k,-.02,.35*k),(1.04*k,1.1*k,.5*k),'couro',None,.04,meio=False)
    caixa(p,(0,0,3*k),(2*k,1.02*k,2*k),'toga',None,.05,meio=False);caixa(p,(0,0,2.*k),(2.1*k,1.12*k,.35*k),'ouro_m',None,.04,meio=False);caixa(p,(0,0,1.6*k),(2.08*k,1.1*k,.8*k),'toga',None,.05,meio=False);caixa(p,(0,.62*k,2.5*k),(1.9*k,.12*k,3*k),'manto',eul(-6),.03,meio=False)
    caixa(p,(-1.5*k,0,3*k),(.95*k,1*k,2*k),'pele_h',None,.05,meio=False);M=eul(-70);caixa(p,V3(1.5*k,0,3.7*k)+M@V3(0,0,-.6*k),(.95*k,1*k,2*k),'pele_h',M,.05,meio=False);torno(p,(0,0,4.05*k),[(.55*k,0),(.62*k,.1*k),(.62*k,1.05*k),(.52*k,1.18*k),(.01,1.2*k)],'pele_h',None,24);torno(p,(0,.06*k,4.55*k),[(.68*k,0),(.70*k,.35*k),(.58*k,.75*k),(.2*k,.88*k),(.01,.88*k)],'casca',None,16)
    o=V3(1.5*k,-1.75*k,3.65*k);d=nz(V3(0,-.55,1));tubo(p,[o-d*.3,o+d*.25],.055,'couro',seg=8,n=3);torno(p,o+d*.27,[(.05,-.05),(.26,-.02),(.26,.05),(.05,.07)],'ouro_m',base(d),12);tubo(p,[o+d*.3,o+d*1.2,o+d*1.75],[.13,.15,.005],'aco_m',seg=4,n=7,rug=0,ach=.3)
def tudo():
    for f in (coluna,coluna_q,templo,braseiro,oliveira,cipreste,balaustre,altar,ilha,tufog,flor,chao,microondas,heroi):f()
    for i in range(3):nuvem(i)
    return P
