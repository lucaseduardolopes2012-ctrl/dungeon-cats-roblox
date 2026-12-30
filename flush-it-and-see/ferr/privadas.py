# privadas mutantes: corpo + tampa (mandibula de cima, gira no pino de tras). Frente = -Y, ~5.5 studs
from util import *
import util
E_=np.diag([1,1.22,1.])
PINO=(0,1.05,3.10)
def tor(p,c,pr,m,M=None,seg=28): torno(p,c,pr,m,E_ if M is None else M@E_,seg)
def olho(p,c,r,iris,M=None,pal=None,bravo=1,s=1): # olho saltado, com palpebra pesada
    M=np.eye(3) if M is None else M;c=np.array(c,float);bola(p,c,(r,r,r),'k#fffdf2',M,2);bola(p,c+M@V3(0,-r*.62,-r*.02),(r*.56,r*.48,r*.56),iris,M,2);bola(p,c+M@V3(0,-r*.98,0),(r*.27,r*.18,r*.30),'k#140c1c',M,2);bola(p,c+M@V3(-r*.22,-r*1.10,r*.26),(r*.13,r*.08,r*.14),'luz_b',M,1)
    if pal:
        V,F=ico(2);W=(V*V3(r*1.14,r*1.12,r*1.12))@(M@eul(-6,-s*bravo*22)).T+c;f=[q for q in F if all(V[i][2]>.18 for i in q)];p.add(W,f,pal,V);p.add(W*1.,[q[::-1] for q in f],pal,V)
def dentes(p,z,r,n,h,mat,desce,a0=-65,a1=65,torto=.25,rr=.17):
    for k in range(n):
        a=math.radians(a0+(a1-a0)*k/(n-1));d=V3(math.sin(a),-math.cos(a)*1.22,0)*r;q=h*(1+R.uniform(-torto,torto));u=V3(R.uniform(-.1,.1),R.uniform(-.1,.05),-1 if desce else 1);c=d+V3(0,-.30,z);tubo(p,[c-u*.12,c+u*q*.55,c+u*q],[rr,rr*.82,.03],mat,seg=6,n=4,rug=0)
def base_(n,cor,cor2,met,boca='k#5a1030',ling='k#ff5a86',dente='k#fff3cf',nd=7,hd=.52,tanque=True,rasga=None):
    p=nova(n);o=(0,-.30,0);tor(p,o,[(1.22,0),(1.28,.22),(.92,.55),(.78,1.25),(1.02,1.85),(1.52,2.42),(1.76,2.86),(1.78,3.02),(1.66,3.10),(1.46,3.04),(1.30,2.80)],cor);tor(p,(0,-.30,2.78),[(1.34,.06),(.9,-.25),(.001,-.35)],boca)
    if tanque:caixa(p,(0,1.92,3.75),(3.0,1.15,2.6),cor,None,.28,meio=False);caixa(p,(0,1.92,5.15),(3.25,1.38,.36),cor2,None,.14,meio=False);tubo(p,[(-1.05,1.30,4.55),(-1.05,1.12,4.55),(-1.45,1.05,4.35)],.09,met,seg=7,n=6,rug=0);bola(p,(-1.48,1.05,4.33),(.15,.15,.15),met,n=2);caixa(p,(0,1.55,2.55),(1.7,1.2,.7),cor,None,.2,meio=False)
    dentes(p,3.02,1.55,nd,hd,dente,False)
    if ling:tubo(p,[(0,-.6,2.75),(.05,-1.7,3.12),(.15,-2.45,2.95),(.28,-2.75,2.25),(.22,-2.72,1.65)],[.50,.52,.50,.46,.20],ling,seg=9,n=15,rug=0,ach=.38)
    q=nova(n+'_t',PINO);tor(q,(0,-.30,3.20),[(.001,-.02),(1.35,-.02),(1.62,-.08),(1.84,-.04),(1.90,.10),(1.82,.26),(1.45,.46),(.8,.60),(.001,.64)],cor2);tor(q,(0,-.30,3.15),[(1.30,-.02),(.6,.05),(.001,.05)],boca);dentes(q,3.22,1.58,nd-1,hd*.9,dente,True,-56,56);return p,q
def vovo():
    p,q=base_('vovo','k#ff9fc6','k#ffd9e8','k#ffd24a',ling='k#e0305a')
    for i in range(16):a=i*.3927;bola(q,(math.sin(a)*1.86,-.30-math.cos(a)*2.26,3.34),(.24,.24,.15),'k#ffffff',n=1)
    lad(lambda s:(olho(q,(s*.72,-1.25,4.15),.60,'k#4ab0ff',eul(0,0,s*6),'k#c98af0',.6,s),anel(q,(s*.72,-1.95,4.10),.62,.62,.085,'k#ffcf3a',eul(90),22,6)));tubo(q,[(-.12,-1.96,4.15),(.12,-1.96,4.15)],.07,'k#ffcf3a',seg=6,n=3,rug=0)
    for x,z,y in((-1.05,5.55,1.7),(0,5.75,1.6),(1.05,5.55,1.7)):bola(p,(x,y+.25,z),(.72,.62,.55),'k#e9e4f4',n=2);torno(p,(x-.5,y-.05,z+.22),[(.001,0),(.30,0),(.33,.12),(.33,.88),(.30,1.0),(.001,1.0)],'k#b45af0',eul(0,90),14)
    for i in range(9):a=math.radians(-62+i*15.5);bola(p,(math.sin(a)*1.72,-.30-math.cos(a)*2.05,2.35+abs(i-4)*.05-.12),(.20,.20,.20),'k#fff8ec',n=1)
def posto():
    p,q=base_('posto','k#d8c48a','k#c4a860','k#9a9aa8',dente='k#e8d06a',nd=5,hd=.72,boca='k#2a1a10',ling='k#b0503a');olho(q,(-.72,-1.15,4.15),.66,'k#ff9a2e',eul(0,0,-6),'k#a88a48',1,-1);olho(q,(.80,-1.20,4.02),.46,'k#ff9a2e',eul(0,0,8),'k#a88a48',1,1)
    for c,s_ in(((1.15,-1.35,1.95),.42),((-1.2,-.9,2.35),.5),((.9,1.32,4.3),.5),((-.9,1.32,3.2),.42),((.2,-1.30,.75),.35)):bola(p,c,(s_,.16+s_*.35,s_*.8),'k#9a4a1e',eul(0,0,R.uniform(-50,50)),2)
    torno(p,(0,1.75,5.30),[(1.30,0),(1.28,.35),(1.05,.85),(.6,1.10),(.001,1.15)],'k#e0303a',None,22);caixa(p,(0,.45,5.38),(1.9,1.3,.14),'k#b01c28',eul(8),.06,meio=False);bola(p,(0,1.75,6.45),(.14,.14,.10),'k#ffffff',n=1)
    tubo(p,[(1.5,2.0,3.6),(2.5,1.9,3.2),(2.7,.8,1.8),(2.6,-.5,2.2),(2.55,-1.1,3.1)],.17,'k#2a2630',seg=8,n=18,rug=0);caixa(p,(2.55,-1.45,3.45),(.42,1.05,.55),'k#3aa84a',eul(-28),.1,meio=False);tubo(p,[(2.55,-1.85,3.65),(2.55,-2.5,3.6),(2.55,-2.75,3.25)],.10,'k#c8ccd8',seg=7,n=7,rug=0)
def esgoto():
    p,q=base_('esgoto','k#6fb04a','k#4f8a3a','k#8a7a4a',boca='k#1c2a10',ling='k#b06ae0',dente='k#e6e29a',nd=9,hd=.45);olho(q,(0,-1.15,4.42),.98,'k#ffd21e',None,'k#3f7a30',.0,1)
    for i in range(9):a=math.radians(-100+i*25);r=1.78;c=V3(math.sin(a)*r,-.30-math.cos(a)*r*1.22,2.9);h=R.uniform(.5,1.3);tubo(p,[c+V3(0,0,.15),c-V3(0,0,h*.6),c-V3(0,0,h)],[.20,.15,.19],'k#b6f04a',seg=7,n=6,rug=0)
    for s in(-1,1):C=suave([(s*1.2,.6,1.2),(s*2.3,.3,.8),(s*3.0,-.6,1.5),(s*2.8,-1.3,2.6),(s*2.2,-1.5,2.9)],14);tubo(p,C,[.42,.36,.28,.20,.08],'k#8f5ad0',seg=9,n=14,rug=0);[bola(p,C[k]+V3(0,-.22,-.05),(.13,.10,.13),'k#ffb0e8',n=1) for k in(4,6,8,10)]
    for x,y,k in((-.9,1.7,1.),(.2,1.9,1.35),(1.05,1.6,.8)):tubo(p,[(x,y,5.2),(x,y,5.2+.6*k)],.16*k,'k#f4ead0',seg=7,n=3,rug=0);torno(p,(x,y,5.2+.55*k),[(.50*k,0),(.46*k,.22*k),(.25*k,.42*k),(.001,.48*k)],'k#ff5a3a',None,14);[bola(p,(x+math.cos(a)*.3*k,y+math.sin(a)*.3*k,5.2+.85*k),(.09*k,.09*k,.06*k),'k#ffffff',n=1) for a in(0,2.1,4.2)]
def gelo():
    p,q=base_('gelo','k#a6e2ff','k#d8f4ff','k#5a9ae0',boca='k#1a3f8a',ling='k#5a8aff',dente='k#ffffff',nd=8,hd=.75);lad(lambda s:olho(q,(s*.72,-1.15,4.05),.56,'k#2a6aff',eul(0,0,s*6),'k#6ab8f0',1,s))
    for i in range(12):a=math.radians(-150+i*27);c=V3(math.sin(a)*1.75,-.30-math.cos(a)*2.12,2.85);tubo(p,[c,c-V3(0,0,R.uniform(.5,1.2))],[.17,.02],'k#eefaff',seg=5,n=3,rug=0)
    for x,y,r in((-.9,1.9,.75),(.3,1.8,.95),(1.2,2.0,.6)):bola(p,(x,y,5.35),(r,r*.75,r*.42),'k#ffffff',n=2)
    torno(p,(.2,1.8,5.6),[(1.05,0),(1.12,.12),(1.05,.38),(.98,.42),(.86,1.0),(.45,1.45),(.001,1.55)],'k#ff4a5a',None,20);torno(p,(.2,1.8,5.55),[(1.10,0),(1.20,.18),(1.10,.40)],'k#ffffff',None,20);bola(p,(.2,1.8,7.2),(.34,.34,.34),'k#ffffff',n=2)
    anel(p,(0,-.25,1.35),1.02,1.22,.28,'k#ff4a5a',None,24,7,ach=1.);tubo(p,[(.5,-1.45,1.35),(.75,-1.75,.9),(.8,-1.7,.3)],[.26,.24,.28],'k#ff4a5a',seg=7,n=6,rug=0,ach=.45)
def lava():
    p,q=base_('lava','k#4a343c','k#5e4048','k#ff8a2a',boca='luz_l',ling='luz_l',dente='k#ffe0a0',nd=7,hd=.7);lad(lambda s:olho(q,(s*.72,-1.10,4.05),.55,'k#ff3a1e',eul(0,0,s*6),'k#33222a',1.3,s))
    for k in range(9):
        a=math.radians(-120+k*30);d=lambda z,r,da=0:V3(math.sin(a+da)*r,-.30-math.cos(a+da)*r*1.22,z);tubo(p,[d(2.85,1.76),d(2.3,1.44,.10),d(1.8,1.05,-.05),d(1.2,.84,.08)],[.09,.07,.06,.02],'luz_l',seg=5,n=8,rug=0)
    for c,k in(((1.45,-.6,.4),.5),((-1.4,-1.1,.35),.6),((-1.3,.8,.4),.55),((1.4,.9,.35),.5),((1.55,1.9,4.9),.5),((-1.55,2.0,3.2),.45)):pedra(p,c,(k,k,k),'k#2f2028',n=1,cortes=6)
    lad(lambda s:tubo(q,[(s*1.35,-.4,3.6),(s*2.1,-.5,4.2),(s*2.2,-.6,5.1),(s*1.8,-.7,5.7)],[.36,.30,.20,.03],'k#ffe0a0',seg=9,n=12,rug=0))
    for x,h in((-.95,1.3),(-.3,2.0),(.4,1.7),(1.0,1.2)):tubo(p,[(x,1.9,5.2),(x+.12,1.9,5.2+h*.5),(x-.05,1.9,5.2+h)],[.36,.26,.02],'luz_l',seg=7,n=8,rug=0)
def espaco():
    p,q=base_('espaco','k#b8a4f0','k#8a6af0','k#5affd0',boca='k#160a3a',ling='k#5affb0',dente='k#d8fff0',nd=9,hd=.5)
    for x,z,r in((-.95,4.75,.42),(0,5.35,.52),(.95,4.75,.42)):tubo(q,[(x*.6,-.6,3.6),(x*.9,-.7,4.2),(x,-.9,z-.2)],.13,'k#8a6af0',seg=7,n=8,rug=0);olho(q,(x,-.95,z),r,'k#1affb0',None,'k#5a3ad0',.4,1 if x>0 else -1)
    anel(p,(0,-.30,1.45),1.75,1.95,.13,'luz_v',eul(14,10),34,6);torno(p,(0,-.3,0),[(1.4,.1),(1.55,-.0),(1.55,.35),(1.25,.45)],'k#4a4a6a',E_,26);[bola(p,(math.cos(a)*1.52,-.3+math.sin(a)*1.85,.18),(.15,.15,.12),'luz_v',n=1) for a in np.arange(8)*.785]
    for s in(-1,1):tubo(p,[(s*1.0,1.9,5.3),(s*1.4,1.9,6.3)],.07,'k#d0d4e8',seg=6,n=3,rug=0);bola(p,(s*1.42,1.9,6.45),(.24,.24,.24),'luz_v',n=2)
    caixa(p,(0,1.32,3.9),(1.9,.12,1.0),'k#1a1440',None,.05,meio=False);[bola(p,(-.6+.4*k,1.24,3.75),(.13,.07,.13),['luz_v','luz_l','luz_o','luz_v'][k],n=1) for k in range(4)];tubo(p,[(-.75,1.24,4.2),(-.4,1.24,4.05),(-.1,1.24,4.3),(.3,1.24,4.05),(.75,1.24,4.2)],.035,'luz_v',seg=5,n=9,rug=0)
def rei():
    p,q=base_('rei','ouro_m','k#ffd84a','k#e0263f',boca='k#5a0a24',ling='k#e0304a',dente='k#ffffff',nd=8,hd=.55);lad(lambda s:(olho(q,(s*.74,-1.15,4.10),.58,'k#b03af0',eul(0,0,s*6),'k#e0a42a',1.2,s),tubo(q,[(s*.08,-2.55,3.62),(s*.7,-2.55,3.45),(s*1.3,-2.25,3.75),(s*1.55,-2.05,4.15)],[.20,.24,.15,.03],'k#5a2a14',seg=8,n=10,rug=0)))
    c=V3(0,1.9,5.35);torno(p,c,[(1.25,0),(1.32,.05),(1.32,.5),(1.22,.5),(1.15,.05)],'ouro_m',None,28)
    for k in range(8):a=k*.785-1.571;d=V3(math.cos(a),math.sin(a),0);tubo(p,[c+d*1.27+V3(0,0,.4),c+d*1.45+V3(0,0,1.35)],[.36,.05],'ouro_m',seg=5,n=3,rug=0,ach=.45);bola(p,c+d*1.46+V3(0,0,1.45),(.19,.19,.19),['k#ff2a4a','k#2a8aff','k#2ad06a'][k%3],n=2)
    bola(p,c+V3(0,0,.55),(1.1,1.1,.75),'k#b01c38',n=2);nx,ny=19,9;V=[];G=[]
    for j in range(ny):
        v=j/(ny-1)
        for i in range(nx):u=i/(nx-1)*2-1;a=u*1.3;r=1.75+.9*v;V.append((math.sin(a)*r,1.45+math.cos(a)*r*.75+.13*math.sin(u*13)*v,4.6-4.45*v));G.append((u*3,v*3,0))
    F=[[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i] for j in range(ny-1) for i in range(nx-1)];V=np.array(V);p.add(V,F,'k#d01c3a',G);p.add(V-V3(0,.07,0),[f[::-1] for f in F],'k#7a0f28',G);tubo(p,V[(ny-1)*nx:],.26,'k#ffffff',seg=7,n=nx,rug=0);tubo(p,V[:nx],.24,'k#ffffff',seg=7,n=nx,rug=0)
def tudo():
    for f in(vovo,posto,esgoto,gelo,lava,espaco,rei):f()
    return P
