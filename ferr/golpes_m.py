# pecas dos golpes, esculpidas por distancia com sinal: forma + relevo fino + pintura com luz, sombra de contato e quina clara gravadas na textura (mesmo jeito dos monstros)
import sys,os,json,math,time,numpy as np;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import leve,xatlas;from glb import *;from skimage import measure;import fast_simplification as fs
from multiprocessing import Pool
PI=math.pi;hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)],np.float32)/255.
_G=np.random.RandomState(4).rand(32,32,32).astype(np.float32)
def ru(P): # ruido macio, repete a cada 32
    i=np.floor(P).astype(np.int32);f=(P-i).astype(np.float32);f=f*f*(3-2*f);i&=31;j=(i+1)&31;x,y,z=f[...,0],f[...,1],f[...,2]
    a=_G[i[...,0],i[...,1],i[...,2]]*(1-x)+_G[j[...,0],i[...,1],i[...,2]]*x;b=_G[i[...,0],j[...,1],i[...,2]]*(1-x)+_G[j[...,0],j[...,1],i[...,2]]*x
    c=_G[i[...,0],i[...,1],j[...,2]]*(1-x)+_G[j[...,0],i[...,1],j[...,2]]*x;d=_G[i[...,0],j[...,1],j[...,2]]*(1-x)+_G[j[...,0],j[...,1],j[...,2]]*x
    return (a*(1-y)+b*y)*(1-z)+(c*(1-y)+d*y)*z
def fr(P,n=3):s=0;a=.5;P=np.asarray(P,np.float32)
def fbm(P,n=3):
    s=0;a=.55;P=np.asarray(P,np.float32)
    for _ in range(n):s=s+a*ru(P);P=P*2.03+7.1;a*=.5
    return s
A_=lambda *v:np.array(v,np.float32)
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def smin(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def cap(P,a,b,ra,rb=None):rb=ra if rb is None else rb;a,b=A_(*a),A_(*b);w=b-a;t=np.clip(((P-a)@w)/max(float(w@w),1e-9),0,1);return np.linalg.norm(P-a-t[...,None]*w,axis=-1)-(ra+(rb-ra)*t)
def eli(P,c,r):r=A_(*r);q=(P-A_(*c))/r;l=np.linalg.norm(q,axis=-1);g=np.linalg.norm(q/r,axis=-1);return l*(l-1)/np.maximum(g,1e-4)
def cx(P,c,h,r):q=np.abs(P-A_(*c))-A_(*h)+r;return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def tubo(P,pts,rr_,k=0):
    d=None
    for i in range(len(pts)-1):q=cap(P,pts[i],pts[i+1],rr_[i],rr_[i+1]);d=q if d is None else (smin(d,q,k) if k else np.minimum(d,q))
    return d
def toro(P,c,R,r,e=1):q=P-A_(*c);o=[i for i in range(3) if i!=e];l=np.sqrt(q[...,o[0]]**2+q[...,o[1]]**2)-R;return np.sqrt(l*l+q[...,e]**2)-r
def cil(P,c,h,R,r=.02,e=1):q=P-A_(*c);o=[i for i in range(3) if i!=e];a=np.sqrt(q[...,o[0]]**2+q[...,o[1]]**2)-R+r;b=np.abs(q[...,e])-h+r;return np.sqrt(np.maximum(a,0)**2+np.maximum(b,0)**2)+np.minimum(np.maximum(a,b),0)-r
mix=lambda a,b,t:a+(b-a)*t[...,None]
# ---------- materiais: relevo (altura) e cor
def eixo(P,s):return P*A_(*s)
MAT={}
def mat(n,cor,rel=None,br=.25,pot=18,lum=0.,rim='#bfe4ff'):MAT[n]=(cor,rel,br,pot,lum,hx(rim))
def madeira(c1,c2,s):
    def g(P):q=fbm(eixo(P,s),3);return .5+.5*np.sin(q*34)
    return (lambda P,N:mix(hx(c1),hx(c2),np.clip(g(P)*.75+.35*fbm(P*3,2),0,1))),(lambda P:.006*g(P)+.010*fbm(eixo(P,s)*2.2,2))
def liso(c1,c2,f=2.5,e=1.):
    a,b=hx(c1),hx(c2);return lambda P,N:mix(a,b,np.clip((fbm(P*f,3)-.45)*2.2*e+.5-.35*N[...,1],0,1))
def pelo(c1,c2,s,am=.020):
    a,b=hx(c1),hx(c2);t=lambda P:np.abs(np.sin(fbm(eixo(P,s),3)*26))
    return (lambda P,N:mix(a,b,np.clip(.25+.85*t(P)-.25*fbm(P*2,2),0,1))),(lambda P:am*t(P))
c,h=madeira('#3a1f2e','#7a4a52',(9,9,1.1));mat('cabo',c,h,.22,14)
mat('ouro',liso('#ffd257','#c77a14',4),lambda P:.003*fbm(P*18,2),.95,26,0,'#fff2c0')
def lamina(P,N):
    x=np.sqrt(P[...,0]**2+(P[...,2]-.62)**2);v=.5+.5*np.sin(fbm(P*A_(3,1,3),2)*22+x*9);return mix(mix(hx('#4a2a9a'),hx('#8a5cf0'),v),hx('#efe2ff'),ss(.55,.95,v)*.35)
mat('lamina',lamina,lambda P:.004*np.sin(fbm(P*A_(3,1,3),2)*22),.95,34,0,'#e6c8ff')
mat('fio',lambda P,N:mix(hx('#d8c4ff'),hx('#ffffff'),fbm(P*9,2)),None,1.1,30,.35)
mat('runa',lambda P,N:np.broadcast_to(hx('#ff9af2'),P.shape),None,.2,10,1.0)
mat('pano',liso('#7a2350','#b03a6a',7),lambda P:.010*np.sin(P[...,2]*120+P[...,0]*30),.12,8)
mat('aco',lambda P,N:mix(hx('#8fa2bd'),hx('#eef5ff'),np.clip(.5+.5*np.sin(P[...,1]*40+fbm(P*6,2)*6)*.35+.35*N[...,0],0,1)),lambda P:.0015*np.sin(P[...,1]*260),1.2,40)
mat('vidro',lambda P,N:mix(hx('#1c8f5a'),hx('#8affc0'),np.clip(ss(.15,.75,P[...,1])*.6+.5*fbm(P*7,3),0,1)),None,1.3,46,.30,'#d8ffe8')
mat('verde',liso('#1f9a62','#0d5a3c',4),lambda P:.004*np.sin(np.arctan2(P[...,2],P[...,0])*26),.5,20)
mat('chao_',lambda P,N:mix(hx('#6a6478'),hx('#b8b0c4'),fbm(P*8,3)),lambda P:.03*fbm(P*9,3),.1,6)
mat('gengiva',lambda P,N:mix(hx('#b01e48'),hx('#ff7a92'),np.clip(1.4*fbm(P*A_(5,5,5),3)-.1+.3*N[...,1],0,1)),lambda P:.012*fbm(P*11,3),.95,30,0,'#ffd8e0')
mat('labio',lambda P,N:mix(hx('#2a1220'),hx('#6a3044'),fbm(P*6,3)),lambda P:.010*fbm(P*14,2),.7,22)
def dente(y0,y1):return lambda P,N:mix(mix(hx('#b07a3a'),hx('#f3e2b4'),ss(y0,y0+(y1-y0)*.35,P[...,1])),hx('#fffdf2'),ss(y0+(y1-y0)*.3,y1,P[...,1]))
mat('dente',dente(.16,-.14),lambda P:.003*np.sin(np.arctan2(P[...,2],P[...,0])*90),.9,34)
def agua(P,N):
    f=fbm(np.stack([np.sin(P[...,0]*2*PI)*.8+3,np.cos(P[...,0]*2*PI)*.8+3,P[...,1]*1.3-P[...,2]*.9],-1)*2.2,3);t=ss(.0,1.05,P[...,1]);c=mix(mix(hx('#0b3f8a'),hx('#1c86d8'),ss(0,.5,t)),hx('#6fe0ff'),ss(.45,1,t));r=np.abs(np.sin(f*15+P[...,1]*3));return mix(c,hx('#e6fbff'),(1-ss(.0,.24,r))*.85)
mat('agua',agua,lambda P:.02*np.sin(fbm(np.stack([np.sin(P[...,0]*2*PI)*.8+3,np.cos(P[...,0]*2*PI)*.8+3,P[...,1]*1.3-P[...,2]*.9],-1)*2.2,3)*15+P[...,1]*3),1.0,30,.12,'#dff8ff')
mat('espuma',lambda P,N:mix(hx('#9adcf5'),hx('#ffffff'),np.clip(.35+.5*N[...,1]+.7*fbm(P*9,3),0,1)),lambda P:.02*fbm(P*13,3),.35,14,.18)
c,h=pelo('#5a3a22','#b98a55',(16,2.0,16));mat('pelo_c',c,h,.18,10,0,'#ffe2b8')
c,h=pelo('#8a6238','#e0b884',(15,5,15),.016);mat('pelo_d',c,h,.18,10,0,'#ffe8c8')
mat('almofada',liso('#4a2530','#8a4a58',6),lambda P:.012*fbm(P*22,2),.55,20)
mat('garra',lambda P,N:mix(hx('#efe2c0'),hx('#3a2a26'),ss(.34,.05,P[...,1])),lambda P:.003*np.sin(P[...,1]*90),1.0,34)
def sombra(P,N):v=np.abs(np.sin(fbm(P*A_(5,2.2,5),3)*13));return mix(mix(hx('#160a2a'),hx('#4b2a86'),np.clip(.3+.6*fbm(P*4,3)+.25*N[...,1],0,1)),hx('#c07aff'),(1-ss(0,.10,v))*.9*ss(1.3,.2,P[...,1]))
mat('sombra',sombra,lambda P:.014*fbm(P*A_(16,5,16),3),.55,18,.10,'#d9a0ff')
mat('unha',lambda P,N:mix(hx('#6a3ab8'),hx('#f4e6ff'),fbm(P*10,2)),None,1.1,30,.2,'#f0d8ff')
def raio_(P,N):return mix(hx('#ff7a00'),hx('#ffe54a'),np.clip(.35+1.1*(fbm(P*A_(6,3,6),3)-.4)+.55*N[...,2],0,1))
mat('raio',raio_,lambda P:.012*fbm(P*10,2),.9,20,.45,'#ffffff')
def osso_(P,N):f=np.abs(np.sin(fbm(P*A_(3,9,9),3)*12));return mix(mix(hx('#cdb283'),hx('#fff6dc'),np.clip(.35+.9*fbm(P*4,3),0,1)),hx('#7a5a3a'),(1-ss(0,.05,f))*.7)
mat('osso',osso_,lambda P:.014*fbm(P*9,3),.45,18)
c,h=madeira('#4a2417','#a8643a',(10,1.0,10));mat('porta_a',c,h,.28,16)
c,h=madeira('#35170f','#7d4427',(10,1.1,10));mat('porta_b',c,h,.24,14)
mat('ferro',lambda P,N:mix(hx('#1d1826'),hx('#6b6280'),np.clip(.2+.9*fbm(P*9,3),0,1)),lambda P:.010*fbm(P*24,2),.8,22)
mat('olho',lambda P,N:mix(mix(hx('#ffb81f'),hx('#fff59a'),ss(.16,.0,np.hypot(P[...,0],P[...,1]-1.42))),hx('#160810'),ss(.040,.026,np.abs(P[...,0])+np.abs(P[...,1]-1.42)*.16)),None,1.3,40,.55)
def tecido(c1,c2,f,e=1):return (lambda P,N:mix(hx(c1),hx(c2),ss(.44,.56,.5+.5*np.sin(P@A_(*f))))),(lambda P:+.03*np.sin(fbm(P*3.4,2)*14))
for n,a,b,f in (('pan1','#e8445a','#fff2ea',(24,9,3)),('pan2','#2f74d0','#7fc4ff',(4,26,12)),('pan3','#ffd04a','#ff9a2a',(8,3,26)),('pan4','#38b07a','#d6ffe4',(18,20,2))):
    c,h=tecido(a,b,f);mat(n,c,h,.10,8,0,'#fff0e0')
mat('terra',lambda P,N:mix(mix(hx('#2e1a10'),hx('#7d512c'),np.clip(1.5*fbm(P*6,3)-.2,0,1)),hx('#6fae3a'),ss(.55,.8,N[...,1])*ss(.52,.66,fbm(P*5+3,2))*.8),lambda P:.05*fbm(P*12,3),.08,6)
mat('pedra',lambda P,N:mix(hx('#5c5866'),hx('#b9b2c0'),np.clip(1.4*fbm(P*7,3)-.1,0,1)),lambda P:.03*fbm(P*13,3),.2,10)
mat('verm',liso('#d8322f','#7d1022',3),lambda P:.002*fbm(P*30,2),1.2,36,0,'#ffd0c0')
mat('borracha',liso('#2a2630','#13111a',6),lambda P:.012*np.sin(P[...,0]*70),.35,12)
mat('mang',lambda P,N:mix(hx('#39465c'),hx('#8fa6c4'),np.clip(.35+.55*N[...,1]+.3*fbm(P*8,2),0,1)),lambda P:.004*fbm(P*20,2),.9,26)
def jato_(P,N):f=np.arctan2(P[...,2],P[...,1])*2+P[...,0]*2*PI;g=.5+.5*np.sin(f*2);r=np.abs(np.sin(f*1.0+1.2*np.sin(P[...,0]*4*PI)));return mix(mix(hx('#1a7ad6'),hx('#7fe6ff'),g),hx('#ffffff'),(1-ss(0,.26,r))*.9)
mat('jato',jato_,None,1.0,24,.30,'#f0fdff')
mat('onda_s',lambda P,N:mix(mix(hx('#ff4a3a'),hx('#ffc23a'),ss(.0,.30,P[...,1])),hx('#fffbe0'),ss(.24,.44,P[...,1])),lambda P:.02*fbm(P*A_(8,3,8),2),.6,18,.55,'#ffffff')
mat('feixe',lambda P,N:mix(hx('#ffffff'),hx('#d8d8e8'),np.abs(np.sin(np.arctan2(P[...,2],P[...,1])*2+P[...,0]*2*PI))),None,.5,14,.9,'#ffffff')
# ---------- formas: lista de (distancia, material, emenda)
F={}
# foice: cabo torto de madeira com faixas, colar de ouro com caveirinha de gato, lamina larga com runas e um dente atras
def foice(P):
    s=[(.05*math.sin(t*3.2),0,t*2.05) for t in np.linspace(0,1,9)];cb=tubo(P,s,[.062,.055,.05,.05,.052,.055,.056,.058,.06],.02);L=[(cb,'cabo',0)]
    a=np.linspace(.02,1.78,14);C=[(-1.50*math.sin(q)-.04,0,1.98-1.18*(1-math.cos(q))) for q in a];w=np.interp(a,[0,.25,.9,1.5,1.78],[.17,.205,.18,.10,.012])
    Q=P*A_(1,4.6,1);l=tubo(Q,C,w,.03)/1.9;ce=A_(-.04,0,.80);r=np.linalg.norm((P-ce)*A_(1/1.50,0,1/1.18),axis=-1);L.append((l,'lamina',0));L.append((np.maximum(l-.004,(r-.955)*1.1),'fio',0))
    for i,q in enumerate((.42,.68,.94,1.18)):
        x,z=-1.50*math.sin(q)*1.02-.04,1.98-1.18*(1-math.cos(q))+.045;d=np.minimum(cap(P,(x-.045,0,z-.03),(x+.045,0,z+.03),.011),cap(P,(x,0,z-.055),(x+.02*(-1)**i,0,z+.05),.011));L.append((np.maximum(d-.004,np.abs(P[...,1])-.058),'runa',0))
    L.append((tubo(P*A_(1,2.6,1),[(.05,0,1.98),(.27,0,2.06),(.40,0,2.24)],[.10,.065,.008])/1.4,'lamina',0));z0=1.99
    L+=[(toro(P,(.03,0,1.80),.066,.024,2),'ouro',0),(eli(P,(.02,.0,z0),(.135,.115,.13)),'ouro',.02),(cap(P,(-.05,.05,z0+.09),(-.085,.075,z0+.20),.045,.008),'ouro',.02),(cap(P,(.09,.05,z0+.09),(.125,.075,z0+.20),.045,.008),'ouro',.02),(eli(P,(-.03,.105,z0+.03),(.030,.025,.036)),'runa',0),(eli(P,(.07,.105,z0+.03),(.030,.025,.036)),'runa',0)]
    for z in (.42,.47,.52,.57,.62,1.08,1.13,1.18,1.23):x=.05*math.sin(z/2.05*3.2);L.append((toro(P,(x,0,z),.052,.021,2),'pano',.004))
    L+=[(eli(P,(0,0,-.03),(.085,.085,.10)),'ouro',0),(cap(P,(0,0,-.10),(0,0,-.24),.035,.004),'ouro',.02),(tubo(P,[(.045,-.03,1.05),(.16,-.05,.98),(.20,-.02,.86),(.28,-.03,.78)],[.030,.034,.030,.012],.02),'pano',.02)];return L
F['g_foice']=(foice,(-1.72,-.2,-.3),(.5,.24,2.32),.020,3400,1024)
# injecao: agulha comprida, tambor com liquido, abas e embolo
def agulha(P):
    y=P[...,1];L=[(cap(P,(0,.92,0),(0,1.92,0),.030,.004),'aco',0),(cil(P,(0,.90,0),.05,.062),'aco',.02),(cap(P,(0,.80,0),(0,.90,0),.13,.055),'verde',.02),(cil(P,(0,.50,0),.30,.165,.03),'vidro',0),(toro(P,(0,.80,0),.155,.030),'verde',0),(toro(P,(0,.21,0),.165,.034),'verde',0)]
    for i in range(5):L.append((np.maximum(np.abs(np.hypot(P[...,0],P[...,2])-.170)-.008,np.maximum(np.abs(y-(.32+i*.09))-.009,-P[...,2]+(.05 if i%2 else .0))),'ouro',0))
    L+=[(cx(P,(0,.17,0),(.30,.035,.12),.034),'verde',.01),(cil(P,(0,.06,0),.12,.05),'aco',0),(cil(P,(0,-.05,0),.035,.17,.03),'verde',.01)];return L
F['g_agulha']=(agulha,(-.36,-.12,-.24),(.36,1.96,.24),.016,1700,768)
# estaca do chao: agulhao que rasga o piso, com lascas em volta
def espinho(P):
    L=[(tubo(P,[(0,-.1,0),(.02,.55,.02),(-.02,1.1,-.01),(0,1.62,0)],[.17,.12,.065,.006],.02)-.012*np.sin(np.arctan2(P[...,2],P[...,0])*5+P[...,1]*7),'aco',0)]
    for i in range(3):a=i*2.1+.4;L.append((tubo(P,[(math.cos(a)*.14,-.05,math.sin(a)*.14),(math.cos(a)*.30,.30,math.sin(a)*.30),(math.cos(a)*.34,.52,math.sin(a)*.34)],[.075,.05,.005]),'aco',.02))
    for i in range(8):a=i*.785+.2;r=.36+.05*math.sin(i*5);L.append((cx(P@np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]],np.float32).T,(r,.03,0),(.11,.055,.075),.02)+.02*(P[...,1]-.05),'chao_',0))
    return L
F['g_espinho']=(espinho,(-.55,-.1,-.55),(.55,1.68,.55),.020,1500,768)
# dentada: beico escuro, gengiva com calombos e dentes de tamanhos diferentes
def dentes(P):
    arc=lambda a,R=.62,z=1.0:(math.sin(a)*R,-.32*z+math.cos(a)*R*1.05);T=np.linspace(-1.62,1.62,17);g=[(arc(a)[0],.17,arc(a)[1]) for a in T]
    L=[(tubo(P,[(x*1.13,.24,z*1.10+.03) for x,_,z in g],[.105+.02*math.sin(i*2.2) for i in range(17)],.03),'labio',0),(tubo(P,g,[.115]*17,.02),'gengiva',.02)]
    for i,a in enumerate(np.linspace(-1.42,1.42,11)):
        h=[.17,.20,.25,.40,.20,.16,.20,.40,.25,.20,.17][i];w=[.075,.08,.08,.088,.062,.058,.062,.088,.08,.08,.075][i];x,z=arc(a);L+=[(eli(P,(x,.12,z),(w*1.25,.085,w*1.25)),'gengiva',.03),(tubo(P,[(x,.15,z),(x*.99,.12-h*.5,z*.985),(x*.95,.12-h,z*.95-.02)],[w,w*.80,.010],.02),'dente',0)]
    return L
F['g_dentes']=(dentes,(-.92,-.34,-.62),(.92,.42,.56),.020,3400,1024)
# onda: crista que enrola, espuma rendada; emenda certinho em X. A ponta afina para o lado
def onda_(ponta):
    r_=np.random.RandomState(5);BO=[(-.5+(i+.5)/9,.93+.07*r_.rand(),.60+.07*r_.rand(),.085+.05*r_.rand()) for i in range(9)];BB=[(-.5+(i+.5)/6,.04+.03*r_.rand(),.30+.10*r_.rand(),.09+.05*r_.rand()) for i in range(6)]
    def f(P):
        x=P[...,0];w=.045*np.sin(x*2*PI)+.025*np.sin(x*4*PI+1);Q=P.copy();Q[...,2]=P[...,2]-w;Q[...,0]=0;afi=ss(.5,-.45,x) if ponta else np.ones_like(x);e=np.maximum(.10+.90*afi**.6,.1);Q=Q/e[...,None]
        c=[(0,-.05,-.40),(0,.30,-.27),(0,.62,-.12),(0,.90,.08),(0,1.04,.30),(0,1.00,.50),(0,.86,.62)];b=tubo(Q,c,[.40,.34,.26,.18,.12,.085,.05],.08);b=np.maximum(b,-(np.hypot(Q[...,1]-.50,Q[...,2]-.50)-.36));b=smin(b,tubo(Q,[(0,0,-.1),(0,.02,.25),(0,-.02,.45)],[.16,.10,.03]),.10);L=[(b*e,'agua',0)]
        def bol(lst):
            d=None
            for bx,by,bz,br in lst:
                for o in (-1,0,1):
                    if ponta and o:continue
                    q=np.linalg.norm(np.stack([(x-bx-o)/e if ponta else x-bx-o,Q[...,1]-by,Q[...,2]-bz],-1),axis=-1)-br;d=q if d is None else smin(d,q,.05)
            return d*e
        L+=[(bol(BO),'espuma',0),(bol(BB),'espuma',0)];return [(np.maximum(np.maximum(q[0],-P[...,1]-.04),np.abs(x)-.5),q[1],q[2]) for q in L]
    return f
F['g_onda']=(onda_(False),(-.5,-.08,-.85),(.5,1.22,.86),.0245,2600,1024);F['g_ondap']=(onda_(True),(-.5,-.08,-.85),(.52,1.22,.86),.026,2200,768)
F['g_ondaq']=(lambda P:onda_(True)(P*A_(-1,1,1)),(-.52,-.08,-.85),(.5,1.22,.86),.026,2200,768)
# pata do cachorro: braco peludo comprido (sai por cima da tela), dedos gordos, garras e almofadas
def pata(P):
    a=np.arctan2(P[...,2]+.2,P[...,0]);b=smin(eli(P,(0,.60,.02),(.60,.44,.60)),tubo(P,[(0,.70,-.12),(0,1.35,-.30),(0,2.4,-.45),(0,4.6,-.62)],[.42,.35,.37,.50],.1),.16);L=[(b-.016*np.sin(a*9+P[...,1]*5),'pelo_c',0)]
    for x,z,k in((-.46,.32,.92),(-.165,.55,1.05),(.165,.55,1.05),(.46,.32,.92)):L+=[(eli(P,(x,.34,z),(.225*k,.27*k,.29*k)),'pelo_d',.06),(tubo(P,[(x*1.04,.30,z+.22*k),(x*1.10,.20,z+.37*k),(x*1.12,.02,z+.46*k)],[.085,.062,.008],.02),'garra',.012),(eli(P,(x,.085,z+.02),(.125,.07,.14)),'almofada',.01)]
    L.append((smin(eli(P,(-.13,.13,-.05),(.21,.10,.20)),eli(P,(.13,.13,-.05),(.21,.10,.20)),.08),'almofada',.01));return L
F['g_pata']=(pata,(-.82,-.02,-1.25),(.82,4.6,1.12),.040,3400,1024)
# mao de sombra: ossuda, dedos com juntas, veias acesas, rasga o chao
def mao(P):
    L=[(smin(eli(P,(0,.60,0),(.27,.26,.13)),tubo(P,[(0,-.12,-.06),(.02,.22,-.04),(0,.46,0)],[.20,.125,.15],.05),.10),'sombra',0)]
    for x,h,a,k in ((-.235,.46,-.30,.92),(-.085,.62,-.10,1.05),(.075,.60,.08,1.03),(.225,.46,.27,.90)):
        p0=(x*.95,.74,0);p1=(x+a*.22,.74+h*.42,.06);p2=(x+a*.36,.74+h*.74,.17);p3=(x+a*.42,.74+h*.88,.34);L+=[(tubo(P,[p0,p1,p2,p3],[.066*k,.052*k,.046*k,.034*k],.015),'sombra',.05),(eli(P,p1,(.068*k,)*3),'sombra',.03),(eli(P,p2,(.058*k,)*3),'sombra',.03),(tubo(P,[p3,(p3[0],p3[1]-.03,p3[2]+.12),(p3[0]*1.02,p3[1]-.14,p3[2]+.20)],[.032*k,.022*k,.004]),'unha',.008)]
    p=[(.20,.52,.03),(.38,.66,.10),(.46,.80,.24)];L+=[(tubo(P,p,[.075,.056,.036],.02),'sombra',.06),(eli(P,p[1],(.066,)*3),'sombra',.03),(tubo(P,[p[2],(.47,.80,.36),(.45,.72,.44)],[.034,.022,.004]),'unha',.008)]
    for i in range(7):a=i*.9;L.append((tubo(P,[(math.cos(a)*.20,-.08,math.sin(a)*.20),(math.cos(a+.5)*.29,.09,math.sin(a+.5)*.29),(math.cos(a+1)*.30,.22+.05*(i%3),math.sin(a+1)*.30)],[.075,.045,.006]),'sombra',.05))
    return L
F['g_mao']=(mao,(-.62,-.14,-.42),(.72,1.52,.66),.0205,3000,1024)
def raio(P):
    p=[(.04,4.6,0),(-.30,3.62,.02),(.12,3.46,.03),(-.24,2.45,0),(.22,2.28,-.02),(-.12,1.22,0),(.16,1.08,.02),(0,0,0)];q=P*A_(1,1,1.35)
    d=tubo(q,p,[.16,.15,.17,.145,.155,.12,.12,.012]);L=[(d,'raio',0)]
    for a,b,c in (((-.30,3.62,0),(-.62,3.20,.04),(-.70,2.82,0)),((.22,2.28,0),(.56,1.92,0),(.60,1.55,.03)),((-.12,1.22,0),(-.40,.92,0),(-.44,.62,0))):L.append((tubo(q,[a,b,c],[.09,.065,.008]),'raio',.02))
    return L
F['g_raio']=(raio,(-.85,-.02,-.22),(.75,4.75,.22),.030,1500,512)
F['g_osso']=(lambda P:[(tubo(P,[(-.40,0,0),(0,.0,0),(.40,0,0)],[.115,.085,.115],.05),'osso',0)]+[(eli(P,(s*.46,.02*t,t*.125),(.165,.15,.16)),'osso',.06) for s in(-1,1) for t in(-1,1)],(-.70,-.2,-.35),(.70,.2,.35),.018,1200,512)
# porta: arco, tabuas, molduras, dobradicas de ferro, argola e o olho mágico de gato
def porta(P):
    x,y=P[...,0],P[...,1];ar=np.where(y>1.45,np.hypot(x,(y-1.45)*1.0)-.50,np.abs(x)-.50);cor=np.maximum(np.maximum(ar,-y+.0),np.abs(P[...,2])-.065);tb=.010*(np.abs(((x*5.0)%1)-.5)<.05);L=[(cor+tb-.006,'porta_a',0)]
    ar2=np.where(y>1.45,np.hypot(x,y-1.45),np.abs(x));L.append((np.maximum(np.maximum(np.abs(ar2-.485)-.055,-y),np.abs(P[...,2])-.105)-.012,'porta_b',0));L.append((cx(P,(0,.05,0),(.50,.06,.10),.02),'porta_b',0));L.append((cx(P,(0,.86,.02),(.46,.055,.085),.02),'porta_b',0))
    for y0 in (.42,1.22):L+=[(np.maximum(tubo(P*A_(1,1,.6),[(-.50,y0,.055),(-.10,y0,.055),(.10,y0+.07,.055)],[.055,.040,.008]),-P[...,2]),'ferro',0),(tubo(P*A_(1,1,.6),[(-.10,y0,.055),(.10,y0-.07,.055)],[.040,.008]),'ferro',0)]+[(eli(P,(q,y0,.105),(.022,.022,.018)),'ouro',0) for q in(-.42,-.28,-.14)]
    L+=[(eli(P,(0,1.42,.075),(.185,.125,.055)),'ferro',.01),(eli(P,(0,1.42,.095),(.145,.092,.055)),'olho',0),(cil(P,(.33,.98,.085),.02,.075,.01,2),'ouro',0),(toro(P,(.33,.90,.125),.070,.016,2),'ouro',0)];return L
F['g_porta']=(porta,(-.60,-.05,-.15),(.60,2.05,.22),.0195,3400,1024)
# trouxa: montinho de roupa torcida, com meia pendurada
def trouxa(P):
    r_=np.random.RandomState(8);L=[(eli(P,(0,0,0),(.33,.29,.33)),'pan2',0)]
    for i in range(7):a=i*.9;y=-.20+.065*i;q=[(math.cos(a+k*.62)*(.33-.05*abs(k-1.5)),y+.07*k*(-1)**i,math.sin(a+k*.62)*(.33-.05*abs(k-1.5))) for k in range(4)];L.append((tubo(P,q,[.07,.115,.105,.05],.03),('pan1','pan3','pan4','pan2')[i%4],.02))
    L+=[(tubo(P,[(.12,.22,.18),(.30,.30,.30),(.46,.18,.36),(.50,.02,.44),(.60,-.03,.54)],[.06,.075,.075,.075,.06],.03),'pan1',.02),(tubo(P,[(-.15,.24,-.1),(-.32,.34,-.2),(-.46,.24,-.24)],[.06,.07,.05],.03),'pan3',.02)];return L
F['g_trouxa']=(trouxa,(-.62,-.45,-.55),(.72,.50,.70),.0225,2400,768)
def terra(P):
    r_=np.random.RandomState(3);L=[(np.maximum(eli(P,(0,-.02,0),(.66,.40,.66))+.05*np.sin(np.arctan2(P[...,2],P[...,0])*6),-P[...,1]-.03),'terra',0)]
    for i in range(12):a=i*2.4;d=.22+.42*r_.rand();z=.055+.075*r_.rand();L.append((cx(P@np.linalg.qr(r_.randn(3,3))[0].astype(np.float32),A_(math.cos(a)*d,.10+.30*(1-d),math.sin(a)*d)@np.eye(3),(z,z*.8,z),z*.35) if 0 else eli(P,(math.cos(a)*d,.08+.34*(1-d),math.sin(a)*d),(z*1.25,z,z)),'pedra' if i%3==0 else 'terra',.01))
    for i in range(6):a=i*1.05+.3;L.append((tubo(P,[(math.cos(a)*.40,.18,math.sin(a)*.40),(math.cos(a)*.56,.36,math.sin(a)*.56),(math.cos(a+.15)*.68,.40+.06*(i%2),math.sin(a+.15)*.68)],[.05,.032,.005]),'pedra',.02))
    return L
F['g_terra']=(terra,(-.85,-.06,-.85),(.85,.60,.85),.0235,1900,768)
def bocal(P):
    L=[(smin(cx(P,(0,.15,.14),(.44,.115,.17),.09),cx(P,(0,.24,.02),(.20,.10,.14),.08),.08),'verm',0),(cx(P,(0,.045,.16),(.42,.045,.15),.03),'borracha',0),(cx(P,(0,.20,.30),(.30,.030,.025),.02),'ouro',0),(tubo(P,[(0,.26,-.02),(0,.34,-.18),(0,.36,-.42)],[.12,.115,.125],.03),'mang',.02),(toro(P,(0,.35,-.30),.115,.028,2),'ouro',0)]
    for x in(-.36,.36):L.append((cil(P,(x,.09,.0),.05,.085,.02,0),'borracha',0))
    for i in range(12):L.append((cap(P,(-.385+i*.07,.05,.30),(-.385+i*.072,-.01,.36),.020,.010),'osso',0))
    return L
F['g_bocal']=(bocal,(-.52,-.03,-.58),(.52,.50,.42),.0205,2200,768)
def mang(P):x=P[...,0];d=np.hypot(P[...,1],P[...,2])-(.098+.022*np.abs(np.sin(x*7*PI))**.6);return [(np.maximum(d,np.abs(x)-.5),'mang',0)]
F['g_mang']=(mang,(-.5,-.14,-.14),(.5,.14,.14),.0165,900,384)
def jato(P):x=P[...,0];a=np.arctan2(P[...,2],P[...,1]);d=np.hypot(P[...,1],P[...,2])-(.42+.055*np.sin(a*3+x*2*PI)+.03*np.sin(a*5-x*4*PI));return [(np.maximum(d*.85,np.abs(x)-.5),'jato',0)]
F['g_jato']=(jato,(-.5,-.55,-.55),(.5,.55,.55),.040,900,512)
def feixe(P):x=P[...,0];a=np.arctan2(P[...,2],P[...,1]);d=np.hypot(P[...,1],P[...,2])-(.45+.05*np.sin(a*2+x*2*PI));return [(np.maximum(d*.9,np.abs(x)-.5),'feixe',0)]
F['g_feixe']=(feixe,(-.5,-.55,-.55),(.5,.55,.55),.045,500,256)
def anel(P):
    x,y,z=P[...,0],P[...,1],P[...,2];e=ss(.52,.28,np.abs(x));h=.40*e+.02+.05*np.sin(x*26)*e;d=eli(np.stack([x,y/np.maximum(h/.4,.06),z],-1),(0,.02,0),(.5,.40,.17));return [(np.maximum(d*.45,-y-.02),'onda_s',0)]
F['g_anel']=(anel,(-.52,-.04,-.22),(.52,.50,.22),.020,420,256)
L1=A_(-.42,.78,.52);L1/=np.linalg.norm(L1);LV=A_(0,.68,.73)
def campo(f,P):
    L=f(P);d=L[0][0]
    for q in L[1:]:d=smin(d,q[0],q[2]) if q[2]>0 else np.minimum(d,q[0])
    return d,L
def faz(n):
    f,lo,hi,z,tri,T=F[n];lo,hi=A_(*lo),A_(*hi);k=np.ceil((hi-lo)/z).astype(int)+1
    if n in('g_onda','g_mang','g_jato','g_feixe'):lo=lo.copy();lo[0]-=z;k[0]+=2
    G=np.stack(np.meshgrid(*[lo[i]+np.arange(k[i],dtype=np.float32)*z for i in range(3)],indexing='ij'),-1).astype(np.float32);d=np.concatenate([campo(f,G[i:i+12])[0] for i in range(0,len(G),12)]);V,I,_,_=measure.marching_cubes(np.pad(d,1,constant_values=1.),0,spacing=(z,)*3);V=(V+lo-z).astype(np.float32)
    if len(I)>tri:V,I=fs.simplify(V,I.astype(np.int32),target_reduction=1-tri/len(I),agg=4)
    e=.0035;gr=lambda P,g:np.stack([g(P+np.eye(3,dtype=np.float32)[i]*e)-g(P-np.eye(3,dtype=np.float32)[i]*e) for i in range(3)],-1)
    norm=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
    fd=lambda P:campo(f,P)[0];fn=np.cross(V[I[:,1]]-V[I[:,0]],V[I[:,2]]-V[I[:,0]]);N=norm(gr(V,fd));m=(fn*N[I].mean(1)).sum(-1)<0;I[m]=I[m][:,::-1]
    vm,I2,U=xatlas.parametrize(V.astype(np.float32),I.astype(np.uint32),N.astype(np.float32)) if False else (None,None,None)
    at=xatlas.Atlas();at.add_mesh(V.astype(np.float32),I.astype(np.uint32),N.astype(np.float32));co=xatlas.ChartOptions();co.max_iterations=2;po=xatlas.PackOptions();po.padding=4;po.resolution=T;po.bilinear=True;at.generate(co,po);vm,I2,U=at[0];V,N,I=V[vm],N[vm],I2.astype(np.int64);M=dict(V=V.astype(float),N=N.astype(float),U=U.astype(float),I=I,K=np.ones((len(V),3)))
    _,P=atrib(M,T);S=P.reshape(-1,3).astype(np.float32);out=np.zeros_like(S)
    for a in range(0,len(S),160000):
        p=S[a:a+160000];_,L=campo(f,p);D=np.stack([q[0] for q in L],-1);id_=D.argmin(1);nm=[q[1] for q in L];n0=norm(gr(p,fd));p=p-n0*campo(f,p)[0][:,None].clip(-.03,.03);col=np.zeros_like(p);nb=n0.copy();br=np.zeros(len(p));pt=np.ones(len(p))*10;lu=np.zeros(len(p));ri=np.zeros_like(p)
        for u in sorted(set(nm)):
            k=np.isin(id_,[i for i,x in enumerate(nm) if x==u])
            if not k.any():continue
            c,h,b,o,l,r=MAT[u];q=p[k];n1=n0[k]
            if h is not None:g=gr(q,h)/(2*e);n1=norm(n1+0-(g-n1*(g*n1).sum(-1,keepdims=True))*-1*-1*1.0);al=h(q)
            col[k]=lin(c(q,n1));nb[k]=n1;br[k]=b;pt[k]=o;lu[k]=l;ri[k]=lin(r)
        ao=np.ones(len(p));w=1.0
        for s in (.02,.05,.11,.22):ao-=np.clip(s-fd(p+n0*s),0,s)/s*.23
        ao=np.clip(ao,.12,1);cv=np.clip((sum(fd(p+n0*0+np.eye(3,dtype=np.float32)[i]*j*.022) for i in range(3) for j in(-1,1))/6-fd(p))/.022,-.6,.6)
        df=np.clip(nb@L1*.5+.5,0,1)**1.7;up=nb[:,1]*.5+.5;H=norm(L1+LV);sp=np.clip(nb@H,0,1)**pt*br;fz=(1-np.clip(nb@LV,0,1))**3
        lz=(A_(.34,.36,.52)*(.45+.55*up)[:,None]*ao[:,None]+A_(1.18,1.06,.88)*(df*(.35+.65*ao))[:,None]);o=col*(lz*(1-lu)[:,None]+1.25*lu[:,None]);o*=(1+np.clip(cv,-.5,0)*1.1)[:,None];o+=(np.clip(cv,0,.5)*.55)[:,None]*(col*.6+.10)+(sp*.62*ao)[:,None]*(col*.35+.65)+ri*(fz*.34*ao)[:,None]
        out[a:a+160000]=o
    o=out.reshape(T,T,3);mx=o.max(-1,keepdims=True);o=np.where(mx>1,o/np.maximum(mx,1e-6)+(mx-1).clip(0,1)*.30,o);t=(enc(o)[...,::-1]*255).clip(0,255).astype(np.uint8);h_=t.astype(np.float32);g_=h_.mean(-1,keepdims=True);t=((g_+(h_-g_)*1.28)*(.80 if n not in('g_raio','g_feixe','g_anel') else .97)).clip(0,255).astype(np.uint8);t=cv2.addWeighted(t,1.35,cv2.GaussianBlur(t,(0,0),1.3),-.35,0);return n,M,t
if __name__=='__main__':
    qs=[a for a in sys.argv[1:] if a in F] or list(F);t0=time.time()
    with Pool(2) as p:R=p.map(faz,qs,chunksize=1)
    Q,K=leve.abre(O+'extras.glb');vel={q[0]:q for q in Q};nov={n for n,_,_ in R};tira={'golpes'}
    Q=[q for q in Q if q[0] not in nov and not (q[0].startswith('g_') and q[0] not in F)];K={k:v for k,v in K.items() if k not in tira and k not in nov and (not k.startswith('g_') or k in F)}
    for n,m,t in R:Q.append((n,m,n));K[n]=dict(cor=t,q=93);cv2.imwrite('/tmp/px/%s.png'%n,t);np.savez('/tmp/px/%s.npz'%n,**m);print(n,len(m['I']),m['V'].min(0).round(2),m['V'].max(0).round(2))
    Q=[q for q in Q if q[2] in K];mp=json.load(open(O+'mapa.json'));mp['extras']=salva('extras',Q,K);json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'));print('tempo',round(time.time()-t0),os.path.getsize(O+'extras.glb')//1024,'KB')
