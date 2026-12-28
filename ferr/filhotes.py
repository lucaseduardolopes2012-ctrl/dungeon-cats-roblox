# filhotes para colecionar: o mesmo gatinho sentado, com pelo, cara e enfeite de cada um; vira filhotes.glb (uma peça por filhote) e as versões douradas
import sys,os,json,math,time;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import golpes_m as G;from golpes_m import *
Fi={};ORD=[]
def C(P,*c):return np.broadcast_to(hx(c[0]),P.shape).copy()
def pinta(base,cor,m):return base+(hx(cor)-base)*np.clip(m,0,1)[...,None]
def pelo(P):q=P*A_(38,11,38);return .55*fbm(q,2)+.45*fbm(P*A_(80,26,80)+5,2)
hp=lambda P:.009*pelo(P)
def fofo(f): # cor do pelo com fiapos claros e escuros
    def c(P,n):b=f(P,n);v=pelo(P)[...,None];return np.clip(b*(.80+.42*v),0,1)
    return c
def manchas(P,s,seed,a,b):return ss(a,b,fbm(P*s+seed,3))
def rosto(b,P,claro='#fff6ea'): # focinho e peito claros
    x,y,z=P[...,0],P[...,1],P[...,2];m=ss(.17,.09,np.hypot(x,(y-.525)*1.25))*ss(.15,.25,z);p=ss(.15,.07,np.abs(x))*ss(.50,.40,y)*ss(.06,.14,z);pa=ss(.085,.055,y)
    return pinta(b,claro,np.maximum(np.maximum(m,p),pa*.95))
def orelha(b,P,n,c='#ff9fb4'):x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];return pinta(b,c,ss(.855,.885,y)*ss(.35,.62,n[...,2])*ss(.070,.045,np.abs(x-.222-(y-.88)*.35))*ss(1.0,.95,y))
def bochecha(b,P,c='#ff8fa0'):x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];return pinta(b,c,.55*ss(.055,.015,np.hypot(x-.235,(y-.525)*1.3))*ss(.1,.2,z))
def boca(b,P,c='#5a2a30'):
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];d=np.abs(np.hypot(x-.034,y-.520)-.034);m=ss(.0085,.0045,d)*(y<.522)*(z>.2);return pinta(b,c,m*.95)
def listras(P,f=17,am=.6):x,y,z=P[...,0],P[...,1],P[...,2];w=np.sin((y*1.0+.16*np.abs(x)+.35*z)*f+1.6*fbm(P*5,2));cab=np.sin(np.abs(x)*42)*ss(.72,.80,y)*ss(0,.1,z);return ss(am,am+.28,np.where(y>.72,np.maximum(cab,w*.0),w*(1-ss(.40,.46,y)*ss(-.02,.10,z))))
def corpo(P,m='pelo',rabo=True,cab=True):
    x=np.abs(P[...,0]);Q=np.stack([x,P[...,1],P[...,2]],-1);L=[(eli(P,(0,.26,-.02),(.250,.285,.245)),m,0),(eli(Q,(.17,.14,.05),(.125,.14,.165)),m,.05)]
    L+=[(cap(Q,(.085,.30,.15),(.085,.055,.235),.070,.060),m,.03),(eli(Q,(.088,.045,.262),(.074,.050,.088)),m,.02)]
    if rabo:L.append((tubo(P,[(0,.11,-.20),(.25,.075,-.24),(.385,.075,-.02),(.33,.095,.17)],[.062,.066,.062,.040],.05),m,.03))
    L+=[(eli(P,(0,.625,.05),(.335,.285,.295)),m,.05),(eli(Q,(.12,.545,.205),(.145,.105,.12)),m,.05)]
    e=P*A_(1,1,1.7)-A_(0,0,.03);e[...,0]=np.abs(e[...,0]);L.append((cap(e,(.195,.80,0),(.262,1.0,0),.112,.022)*.75,m,.035))
    L+=[(eli(P,(0,.530,.315),(.088,.058,.055)),m,.04),(eli(P,(0,.562,.366),(.030,.020,.018)),'nariz',0),(eli(Q,(.138,.632,.292),(.080,.096,.050)),'olho_',0)]
    return L
def olho(iris,brilho='#ffffff'):
    def c(P,n):
        x=np.abs(P[...,0])-.138;y=P[...,1]-.632;sx=P[...,0]-np.sign(P[...,0])*.138;r=np.hypot(x/.080,y/.096);b=np.broadcast_to(hx('#170d18'),P.shape).copy();ir=hx(iris);g=np.clip(.62-y*4.2,.25,1.1)[...,None]
        b=b+(np.clip(ir*g*1.15,0,1)-b)*ss(.86,.78,r)[...,None];b=pinta(b,'#0a060c',ss(.055,.047,np.hypot(x*1.05,y*.80)));b=pinta(b,brilho,ss(.026,.020,np.hypot(sx+.022,y-.036)));return pinta(b,brilho,.85*ss(.014,.009,np.hypot(sx-.024,y+.034)))
    return c
Z3=(0,0,0)
def novo(n,nome,rar,d,f,iris='#ffb52e',extra=None,mats=None,nariz='#f07a8c',so=None,tri=2300,rabo=True,hi=None,lo=None):
    ORD.append((n,nome,rar,d));M_={'pelo':(fofo(f),hp,.10,9,0,'#5a4a5a'),'nariz':(lambda P,n:C(P,nariz),None,.7,40,0,'#ffc0c8'),'olho_':(olho(iris),None,1.0,70,.35,'#8090b0')};M_.update(mats or {})
    Fi[n]=(lambda P:(so(P) if so else corpo(P,rabo=rabo)+(extra(P) if extra else [])),lo or (-.50,-.02,-.50),hi or (.50,1.12,.50),.0165,tri,512,M_)
sm=lambda c,b=.25,p=20,l=0,r='#706070',h=None:((lambda P,n:C(P,c)),h,b,p,l,r)
face=lambda b,P,n,cl='#fff6ea',o='#ff9fb4':boca(bochecha(orelha(rosto(b,P,cl) if cl else b,P,n,o),P),P)
# ---------- comuns
novo('laranjinha','Laranjinha','comum','Só tem um neurônio, e hoje ele tirou folga.',lambda P,n:face(pinta(C(P,'#f79a3c'),'#c9591a',listras(P)),P,n))
novo('frajola','Frajolinha','comum','De smoking para um jantar que é ração.',lambda P,n:face(C(P,'#2b2832'),P,n),iris='#7be36a')
novo('fumaca','Fumaça','comum','Aparece do nada e some com o seu lanche.',lambda P,n:face(pinta(C(P,'#9aa3b2'),'#565e70',listras(P,19,.5)),P,n,'#eef2f7'),iris='#ffd23a')
def cal(P,n):b=C(P,'#fff3e4');b=pinta(b,'#ee8b34',manchas(P,3.1,3.,.50,.55));return face(pinta(b,'#352c33',manchas(P,3.0,21.,.54,.59)),P,n,None)
novo('malhada','Malhadinha','comum','Três cores e zero paciência.',cal,iris='#8fd64a')
novo('branquelo','Floquinho','comum','Branquinho por fora. Já rolou na lama hoje.',lambda P,n:face(C(P,'#fbf7f2'),P,n,None),iris='#58b8ff')
def siam(P,n):x,y,z=P[...,0],P[...,1],P[...,2];b=C(P,'#f3e2c8');m=np.maximum.reduce([ss(.20,.08,np.hypot(x,(y-.56)*1.1))*ss(.12,.24,z),ss(.80,.87,y),ss(.16,.05,y),ss(.27,.33,np.abs(x))*ss(.3,.2,y)]);return boca(orelha(pinta(b,'#5b3c35',m),P,n,'#a8685c'),P,'#2a1612')
novo('biscoito','Biscoito','comum','Deixou no forno um minutinho a mais.',siam,iris='#4fb4ff',nariz='#3a2320')
# ---------- raros
def pao(P):
    q=P-A_(0,.20,-.04);L=[(cx(P,(0,.225,-.05),(.30,.225,.33),.15),'casca',0)]
    for i in range(3):L.append((cap(P,(-.13,.445,-.20+i*.14),(.13,.445,-.12+i*.14),.030,.030)*.9,'miolo',.01))
    c=corpo(P,rabo=False);return L+c[4:]+[(eli(np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1),(.13,.05,.285),(.075,.052,.06)),'pelo',.02)]
crosta=lambda P,n:pinta(pinta(C(P,'#e09a48'),'#8a4212',ss(.22,.42,P[...,1])*(.60+.6*fbm(P*7,2))),'#ffdf9f',np.maximum(ss(.16,.03,P[...,1])*.8,ss(.022,.010,np.abs(((P[...,2]+.10+P[...,0]*.35)*7.5)%1-.5)*.13)*(P[...,1]>.33)*.85))
novo('pao','Pãozinho','raro','Quentinho, macio e não deixa ninguém passar manteiga.',lambda P,n:face(pinta(C(P,'#eeb068'),'#c67a30',listras(P)*.7),P,n),so=pao,mats={'casca':(crosta,lambda P:.012*fbm(P*16,3),.45,16,0,'#c08850'),'miolo':sm('#ffe9bd',.05,8,.1,h=lambda P:.012*fbm(P*30,2))})
def sushi(P):
    L=[(cx(P,(0,.205,-.05),(.29,.20,.34),.14),'arroz',0),(cx(P-np.stack([0*P[...,0],-.10*P[...,0]**2*4,0*P[...,0]],-1),(0,.455,-.07),(.31,.065,.37),.06),'salmao',0),(cx(P,(0,.27,-.12),(.335,.275,.075),.05),'nori',0)]
    return L+corpo(P,rabo=False)[4:]+[(eli(np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1),(.13,.05,.30),(.075,.052,.06)),'pelo',.02)]
novo('sushi','Sushizinho','raro','Peixe em cima, gato embaixo. Todo mundo sai ganhando.',lambda P,n:face(C(P,'#fffaf2'),P,n,None),iris='#ff9a3a',so=sushi,mats={'arroz':sm('#fbf8ee',.25,14,.05,h=lambda P:.020*np.abs(fbm(P*22,2)-.5)*2),'salmao':((lambda P,n:pinta(C(P,'#ff7a45'),'#ffd2b0',ss(.55,.9,np.sin(P[...,2]*46+P[...,0]*14)))),None,.8,34,.05,'#ffb090'),'nori':sm('#1f3a2c',.4,18,0,'#407058',h=lambda P:.006*fbm(P*26,2))})
def caixa(P):
    ax,az=np.abs(P[...,0]),np.abs(P[...,2]);cx1=np.maximum(cx(P,(0,.19,0),(.36,.19,.32),.02),-cx(P,(0,.27,0),(.325,.24,.285),.02));L=[(cx1,'papel',0)]
    for s in(-1,1):L.append((tubo(P*A_(1,1,.34),[(s*.35,.375,0),(s*.475,.30,0)],[.018,.014])-.012 if 0 else cx((P-A_(s*.42,.335,0))@np.array([[math.cos(s*.65),-math.sin(s*.65),0],[math.sin(s*.65),math.cos(s*.65),0],[0,0,1]],np.float32),(0,0,0),(.085,.014,.30),.01),'papel',0))
    c=[(d,m,k) for d,m,k in corpo(P-A_(0,.13,0),rabo=False)];Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return L+[c[0]]+c[4:]+[(eli(Q,(.17,.385,.325),(.072,.055,.062)),'pelo',0)]
def cub(f,dy):return lambda P,n:f(P-A_(0,dy,0),n)
papel=lambda P,n:pinta(pinta(C(P,'#c99a62'),'#8a5a2c',ss(.02,.008,np.abs(P[...,0]))*(np.abs(P[...,2])>.31)*.0),'#e9d9a8',ss(.055,.045,np.abs(P[...,0]))*(P[...,2]>.29)*ss(.38,.36,P[...,1])*.8)
ol13=(cub(olho('#8fe06a'),.13),None,1.0,70,.35,'#8090b0')
novo('caixinha','Encaixotado','raro','O brinquedo custou caro. Ele preferiu a caixa.',cub(lambda P,n:face(pinta(C(P,'#b98a62'),'#6e4526',listras(P)),P,n),.13),so=caixa,mats={'papel':(papel,lambda P:.004*np.sin(P[...,0]*150),.08,8,0,'#907050'),'olho_':ol13},hi=(.55,1.25,.50),lo=(-.55,-.02,-.50))
def lixo(P):
    a=np.arctan2(P[...,2],P[...,0]);r=np.hypot(P[...,0],P[...,2]);L=[(np.maximum(np.maximum(r-(.295+.075*P[...,1])-.010*np.cos(a*16),np.abs(P[...,1]-.20)-.20),-np.maximum(r-(.265+.07*P[...,1]),.05-P[...,1]))*.8,'lata',0),(toro(P,(0,.40,0),.330,.024),'lata',0)]
    p=(P-A_(0,1.135,.0))@np.array([[1,0,0],[0,1,-.12],[0,.12,1]],np.float32);L+=[(np.maximum(np.hypot(p[...,0],p[...,2])-.245,np.abs(p[...,1]+.05*(np.hypot(p[...,0],p[...,2])/.245)**2)-.018)*.8,'lata',0),(toro(p,(0,.045,0),.045,.016,2),'lata',0)]
    c=corpo(P-A_(0,.13,0),rabo=False);Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return L+[c[0]]+c[4:]+[(eli(Q,(.17,.405,.320),(.070,.055,.060)),'pelo',0)]
def guax(P,n):x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];b=pinta(C(P,'#8d8f98'),'#5c5e6a',listras(P)*.6);b=pinta(b,'#f4f2ee',ss(.30,.22,np.hypot(x-.13,(y-.66)*.95))*ss(.1,.2,z));return face(pinta(b,'#26242c',ss(.145,.115,np.hypot((x-.150)*.92,(y-.615)*1.25))*ss(.1,.2,z)),P,n,None)
novo('lixeirinha','Lixeirinha','raro','Revirou o lixo e achou um lar.',cub(guax,.13),so=lixo,mats={'lata':sm('#8fa3a8',.8,30,.02,'#c0d8e0',h=lambda P:.004*fbm(P*12,2)),'olho_':(cub(olho('#ffcf3a'),.13),None,1.0,70,.35,'#8090b0')},hi=(.50,1.26,.50))
def melan(P,n):x,y,z=P[...,0],P[...,1],P[...,2];a=np.arctan2(z,x);b=pinta(C(P,'#6fcf5a'),'#1f7a35',ss(.1,.5,np.sin(a*7+2.2*fbm(P*6,2))));b=np.where((y<.42)[...,None],b,C(P,'#ff6474'));cc=((x*9)%1-.5)**2+((y*7+.5*np.floor(x*9))%1-.5)**2*.5;b=pinta(b,'#2a1420',ss(.030,.012,cc)*(y>.70)*(z<.24));b=pinta(b,'#eafbd0',ss(.030,.012,np.abs(y-.425)));return face(b,P,n,'#fff0ee','#2f9a45')
novo('melancia','Melancinha','raro','Refrescante. Cuidado com os caroços.',melan,iris='#5fdc6a')
# ---------- épicos
def abelha(P):
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);r=Q-A_(.24,.48,-.24);return [(eli(r@np.array([[.82,.57,0],[-.57,.82,0],[0,0,1]],np.float32),(0.03,.03,0),(.115,.20,.028)),'asa',0),(tubo(Q,[(.07,.88,.10),(.10,1.03,.14),(.145,1.075,.18)],[.014,.013,.013]),'preto',0),(eli(Q,(.150,1.075,.185),(.036,.036,.036)),'preto',0),(cap(P,(0,.12,-.24),(0,.12,-.36),.05,.005),'preto',0)]
novo('abelhinha','Abelhinha','epico','Faz mel, faz zum-zum e faz birra.',lambda P,n:face(pinta(C(P,'#ffc928'),'#2c2020',ss(.2,.4,np.sin(P[...,1]*30+.4))*(P[...,1]<.40)),P,n,'#fff3c4'),iris='#ff9a2a',extra=abelha,rabo=False,mats={'asa':((lambda P,n:pinta(C(P,'#dff6ff'),'#8fd0f0',ss(.35,.65,fbm(P*14,2)))),None,.9,30,.45,'#ffffff'),'preto':sm('#2a1f26',.5,24)})
def cacto(P):
    a=np.arctan2(P[...,2]+.02,P[...,0]);r=np.hypot(P[...,0],P[...,2]);L=[(np.maximum(r-(.235+.13*P[...,1]),np.abs(P[...,1]-.13)-.13)-.02,'vaso',0),(toro(P,(0,.265,0),.285,.040),'vaso',0),(cil(P,(0,.265,0),.02,.27),'terra_',0)]
    c=corpo(P-A_(0,.12,0),rabo=False);b=eli(P,(0,.40,-.02),(.235,.25,.225))+.012*np.cos(a*10);L+=[(b,'pelo',0)]+c[4:]
    for s in(-1,1):L.append((tubo(P,[(s*.20,.40,0),(s*.36,.42,.02),(s*.385,.56,.03)],[.055,.06,.050],.03),'pelo',.02))
    for i in range(6):k=i*PI/3;L.append((eli(P,(math.cos(k)*.055+.13,1.045,math.sin(k)*.055+.06),(.045,.030,.045)),'flor',.01))
    L.append((eli(P,(.13,1.065,.06),(.035,.03,.035)),'miolo',0));R_=np.random.RandomState(5)
    for i in range(26):
        t=R_.rand()*2*PI;y=.36+R_.rand()*.58;q=(y-.74)/.285;rr=(.335*math.sqrt(max(0,1-q*q)) if y>.56 else .225);x,z=math.cos(t)*rr,math.sin(t)*rr*.88+.04
        if z>.12 and y>.5:continue
        L.append((cap(P,(x*.95,y,z*.95),(x*1.16,y+.015,z*1.16),.011,.002),'espinho',0))
    return L
novo('cacto','Espetinho','epico','Quer carinho. Ninguém tem coragem.',cub(lambda P,n:face(pinta(C(P,'#58b95a'),'#2c7f46',ss(.2,.8,np.sin(np.arctan2(P[...,2]+.02,P[...,0])*10))*.6),P,n,'#c9f0a8','#ff9fb4'),.12),so=cacto,mats={'vaso':sm('#d9703c',.3,16,0,'#ffb080',h=lambda P:.004*fbm(P*14,2)),'terra_':sm('#5a3a28',.05,8,h=lambda P:.02*fbm(P*24,2)),'flor':sm('#ff6fb0',.3,16,.12,'#ffd0e8'),'miolo':sm('#ffd83a',.2,14,.2),'espinho':sm('#fff6d0',.2,12,.2),'olho_':(cub(olho('#ffd23a'),.12),None,1.0,70,.35,'#8090b0')},hi=(.50,1.20,.50),tri=2900)
def bruxo(P):
    L=[(np.maximum(np.hypot(P[...,0],P[...,2]-.02)-.37,np.abs(P[...,1]-.865-.05*np.sin(np.arctan2(P[...,2],P[...,0])*3))-.016)*.75,'chapeu',0),(tubo(P,[(0,.86,.0),(.02,1.02,-.02),(.10,1.17,-.05),(.21,1.20,-.03)],[.235,.150,.075,.030],.05),'chapeu',.03),(toro(P,(0,.905,.0),.212,.030),'fita',0),(cx(P,(0,.915,.222),(.045,.040,.018),.01),'ouro',0),(eli(P,(.225,1.185,-.02),(.036,.036,.036)),'ouro',0)]
    return L
novo('bruxinho','Bruxinho','epico','Transformou a ração em ração. Ficou igual.',lambda P,n:face(C(P,'#4a4458'),P,n,'#8f86a8'),iris='#c07aff',extra=bruxo,mats={'chapeu':((lambda P,n:pinta(C(P,'#5a2fa8'),'#ffe27a',ss(.022,.012,np.hypot(((P[...,0]*7+.3)%1-.5),((P[...,1]*7)%1-.5))*.14))),lambda P:.006*fbm(P*18,2),.2,14,.04,'#a080e0'),'fita':sm('#ff8a2a',.3,16)},hi=(.50,1.27,.50))
def astro(P):
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);c=corpo(P,'roupa',rabo=True);c[5:]=[(d,'pelo' if m=='roupa' else m,k) for d,m,k in c[5:]];L=[(toro(P,(0,.405,.02),.245,.050),'metal',0),(cx(P,(0,.31,-.27),(.15,.17,.075),.05),'metal',0),(cx(P,(0,.27,.225),(.085,.055,.028),.02),'metal',0),(eli(P,(-.040,.275,.258),(.018,.018,.012)),'verm_',0),(eli(P,(.005,.275,.258),(.018,.018,.012)),'ouro',0),(eli(P,(.05,.275,.258),(.018,.018,.012)),'azul_',0),(tubo(P,[(.20,.88,0),(.23,1.02,0)],[.012,.012]),'metal',0)]
    a=np.arctan2(P[...,1]-.63,P[...,0]);L+=[(np.maximum(np.abs(np.linalg.norm((P-A_(0,.66,.03))/A_(1,.98,1),axis=-1)-.445)-.018,P[...,2]+.06),'metal',0),(toro(P,(0,.66,-.02),.425,.032,2),'metal',0)];return c+L
novo('astronauta','Astronautinha','epico','Foi à Lua conferir se era de queijo.',lambda P,n:face(pinta(C(P,'#f0a050'),'#c0682a',listras(P)),P,n),iris='#5ac8ff',so=astro,mats={'roupa':sm('#f2f4fa',.3,16,.03,'#b0c0e0',h=lambda P:.010*fbm(P*13,2)),'metal':sm('#c4cede',.9,34,.04,'#ffffff'),'verm_':sm('#ff4050',.5,20,.5),'azul_':sm('#3aa8ff',.5,20,.5)},hi=(.52,1.14,.50),lo=(-.52,-.02,-.52),tri=2900)
# ---------- lendários
def dragao(P):
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);L=[(tubo(Q,[(.10,.86,.03),(.125,1.0,-.03),(.10,1.10,-.11)],[.040,.028,.006],.02),'chifre',.01)]
    e=Q-A_(.18,.36,-.20);w=e@np.array([[.80,0,.60],[0,1,0],[-.60,0,.80]],np.float32);u,v=w[...,0],w[...,1];bd=np.maximum.reduce([-u,v-.32+.45*np.maximum(u-.12,0),-v-.10+.22*np.abs(np.sin(u*17))*(u>.03)+(-.55*(.0-u))*0+.35*u*0,u-.34]);L+=[(np.maximum(bd,np.abs(w[...,2])-.012)*.7-.004,'asad',0),(tubo(w,[(0,0,0),(.12,.30,0),(.34,.16,0)],[.026,.022,.008]),'pelo',0)]
    for i in range(5):t=i/4;L.append((cap(P*A_(2.2,1,1),(0,.88-.60*t,-.20-.02*math.sin(t*3)-(.03 if i>1 else .04)),(0,.955-.60*t,-.31-.03*math.sin(t*3)),.050,.005)*.45,'chifre',0))
    L.append((cap(P,(.33,.095,.17),(.30,.13,.31),.062,.004),'chifre',.0));return L
novo('dragaozinho','Dragãozinho','lendario','Cuspiu fogo uma vez. Foi soluço.',lambda P,n:face(pinta(C(P,'#e23b3b'),'#8f1a34',.8*ss(.5,.8,np.sin(P[...,1]*60)*np.sin(P[...,0]*50+np.floor(P[...,1]*9.5)*3.14))),P,n,'#ffd98a','#ffb04a'),iris='#ffd23a',extra=dragao,mats={'chifre':sm('#ffe2a0',.5,22,.06,'#fff0d0'),'asad':((lambda P,n:pinta(C(P,'#ff9a3a'),'#d8472a',ss(.2,.7,np.sin(np.abs(P[...,0])*40)))),None,.3,16,.15,'#ffd080')},hi=(.62,1.14,.42),lo=(-.62,-.02,-.62),tri=2900)
def uni(P):
    a=np.arctan2(P[...,2]-.20,P[...,0]);L=[(cap(P,(0,.86,.19),(0,1.13,.30),.050,.008)+.006*np.sin(P[...,1]*85+a),'ouro',0)]
    for i in range(6):t=i/5;x=.05*(-1)**i;L.append((tubo(P,[(x,.91-.42*t*t,.04-.30*t+.0),(x*2.8,.97-.52*t,-.08-.30*t),(x*4.2,.82-.60*t,-.16-.24*t)],[.050,.062,.012],.03),'crina',.01))
    L.append((tubo(P,[(-.03,.89,.16),(-.15,.90,.27),(-.215,.80,.315)],[.050,.050,.008],.03),'crina',.01));return L
RB=np.stack([hx(c) for c in('#ff7ab0','#ffb35a','#ffe867','#7be3a0','#6fc4ff','#b48cff')])
def arco(P,n):t=(P[...,1]*3.2-P[...,2]*2.2+P[...,0]*1.2)%6;i=np.floor(t).astype(int)%6;f=ss(.25,.75,t-np.floor(t))[...,None];return RB[i]*(1-f)+RB[(i+1)%6]*f
novo('unicornio','Unicorninha','lendario','Brilha no escuro. Dorme no claro.',lambda P,n:face(pinta(C(P,'#fff8ff'),'#f3d0ff',ss(.45,.1,P[...,1])*.7),P,n,None,'#ff9fd8'),iris='#c07aff',extra=uni,mats={'crina':(arco,lambda P:.010*np.sin(P[...,0]*90+P[...,1]*40),.5,22,.14,'#ffffff')},hi=(.50,1.17,.50),tri=2900)
def fant(P):
    a=np.arctan2(P[...,2],P[...,0]);r=np.hypot(P[...,0],P[...,2]);y=P[...,1];s=np.maximum(r-(.275+.085*ss(.55,.0,y)+.030*np.sin(a*7)*ss(.45,.05,y)),np.maximum(-(y-.045-.035*np.sin(a*7+1.2)),y-.62));c=corpo(P,rabo=False);L=[(smin(s*.8,c[4][0],.09),'pelo',0)]+[c[6]]
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);L+=[(eli(Q,(.30,.40,.12),(.095,.065,.075)),'pelo',.05),c[-1]];return L
def fantc(P,n):y=P[...,1];b=pinta(C(P,'#f4f8ff'),'#9fc4ff',ss(.45,.0,y)*.85);b=bochecha(b,P,'#ff9fc8');d=np.hypot(P[...,0]/.032,(y-.515)/.040);return pinta(b,'#2a2444',ss(1.05,.9,d)*(P[...,2]>.2))
novo('fantasminha','Buuuzinho','lendario','Tem medo de aspirador, mesmo já estando morto.',fantc,iris='#7ae0ff',so=fant,mats={'pelo':(fantc,lambda P:.006*fbm(P*A_(16,5,16),2),.25,14,.28,'#d0e4ff')})
# ---------- secretos
def gala(P,n):
    v=fbm(P*4.2+9,4);w=fbm(P*3.1+31,3);b=pinta(pinta(C(P,'#1a1246'),'#7a2fc0',ss(.42,.66,v)),'#2f8ae0',ss(.5,.72,w)*.85);b=pinta(b,'#ff7ad0',ss(.62,.74,v)*.7);q=P*24;c=np.floor(q);h=np.sin(c@A_(12.9,78.2,37.7))*43758.5;h=h-np.floor(h);d=np.linalg.norm(q-c-.5,axis=-1);b=pinta(b,'#ffffff',ss(.34,.12,d)*(h>.80));return orelha(b,P,n,'#ffb0f0')
def halo(P):p=(P-A_(0,.62,.02))@np.array([[1,0,0],[0,.93,-.36],[0,.36,.93]],np.float32);r=np.hypot(p[...,0],p[...,2]);return [(np.maximum(np.abs(r-.465)-.050,np.abs(p[...,1])-.012),'anel_',0),(eli(p,(.36,.03,.34),(.055,.055,.055)),'lua_',0)]
novo('galaxia','Via Láctea','secreto','Tem um universo inteiro na barriga. E ainda pede ração.',gala,iris='#ffe27a',extra=halo,nariz='#ff9ae0',mats={'pelo':(gala,None,.55,26,.45,'#b090ff'),'anel_':((lambda P,n:pinta(C(P,'#ffd98a'),'#ff9ad0',ss(.3,.7,np.sin(np.linalg.norm(P*A_(1,0,1),axis=-1)*160)))),None,.5,20,.45,'#ffffff'),'lua_':sm('#fff2c0',.4,18,.5)},hi=(.56,1.10,.56),lo=(-.56,-.02,-.56),tri=2800)
def aspi(P):
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);L=[(smin(eli(P,(0,.24,-.10),(.32,.22,.36)),cx(P,(0,.12,-.10),(.29,.10,.33),.08),.06),'verm_',0),(np.maximum(np.abs(P[...,1]-.155)-.022,eli(P,(0,.24,-.10),(.335,.24,.375))),'metal',0)]
    L+=[(cil(Q,(.315,.12,-.22),.05,.12,.03,0),'preto',0),(cil(Q,(.355,.12,-.22),.025,.055,.01,0),'metal',0),(tubo(P,[(0,.36,-.34),(.05,.62,-.46),(.34,.74,-.36),(.45,.46,-.10),(.44,.12,.18)],[.045]*5)+.006*np.sin((P[...,1]+P[...,0]+P[...,2])*110),'preto',0),(cx(P,(.42,.045,.26),(.10,.045,.075),.03),'verm_',0),(eli(P,(-.17,.375,-.20),(.045,.03,.045)),'ouro',0)]
    c=corpo(P,rabo=False);return L+c[4:]+[(cap(P,(0,.40,-.02),(0,.50,.02),.17,.17),'pelo',.04)]
novo('aspiradorzinho','Aspiradorzinho','secreto','Ninguém desconfia dele. Aja naturalmente.',lambda P,n:face(pinta(C(P,'#8c8478'),'#4c453e',listras(P)),P,n),iris='#ffcf3a',so=aspi,mats={'verm_':sm('#d8283a',.9,34,.02,'#ff9090'),'metal':sm('#c4cede',.9,34,.04,'#ffffff'),'preto':sm('#2a2630',.5,24)},lo=(-.52,-.02,-.62),hi=(.56,1.10,.46),tri=2900)
# ---------- objetos: caixinhas, casa, quintal e pote
OB=[]
def obj(n,f,lo,hi,z,tri,T,mats):OB.append(n);Fi[n]=(f,lo,hi,z,tri,T,mats)
def patinha(x,y,s):x,y=x/s,y/s;return np.minimum.reduce([np.hypot(x,(y+.25)*1.15)-.42]+[np.hypot(x-a,y-b)-.17 for a,b in((-.47,.28),(-.17,.55),(.17,.55),(.47,.28))])
def cxs(c1,c2,c3,al): # caixa surpresa com orelhas, laço e pata na frente
    def f(P):
        Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);L=[(cx(P,(0,.30,0),(.36,.30,.33),.035),'cxa',0),(cx(P,(0,.60,0),(.385,.055,.355),.03),'cxb',0),(np.maximum(cx(P,(0,.34,0),(.392,.325,.075),.02),-1-P[...,1]),'cxl',0),(np.maximum(cx(P,(0,.34,0),(.075,.325,.362),.02),-1-P[...,1]),'cxl',0)]
        e=Q*A_(1,1,1.6)-A_(0,0,.0);L.append((cap(e,(.24,.64,.10),(.30,.86,.10),.095,.018)*.75,'cxb',.03))
        q=Q-A_(.0,.70,.0);L+=[(np.maximum(np.abs(eli(q,(.135,.055,0),(.135,.088,.075)))-.018,-1+0*P[...,0]),'cxl',.01),(eli(P,(0,.715,0),(.060,.050,.058)),'cxl',0)];return L
    def ca(P,n):b=C(P,c1);return pinta(b,al,ss(.02,-.02,patinha(P[...,0]-.215*0,P[...,1]-.27,.0001+.20))*0+ss(.012,-.012,patinha(P[...,0]-np.sign(P[...,0])*.215,P[...,1]-.27,.115)*.115)*(np.abs(P[...,2])>.30))
    return f,{'cxa':(ca,lambda P:.003*fbm(P*18,2),.25,14,.04,'#ffffff'),'cxb':sm(c2,.3,18,.04,'#ffffff'),'cxl':sm(c3,.7,28,.06,'#ffffff')}
for n,cs in (('cx_simples',('#c99a62','#b07f48','#ff6a7a','#f4dcae')),('cx_boa',('#4a86e8','#3566c4','#ffd84a','#cfe4ff')),('cx_ouro',('#ffc63a','#e89a1c','#e23a8a','#fff2b8'))):
    f_,m_=cxs(*cs);obj(n,f_,(-.45,-.02,-.42),(.45,.92,.42),.0165,2200,384,m_)
def casa(P): # casinha com cara de gato
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];Q=np.stack([x,y,z],-1);b=cx(P,(0,.62,0),(.86,.62,.62),.26);oca=np.maximum(np.where(y>.52,np.hypot(P[...,0],y-.52)-.33,x-.33),-(z-.05));corpo_=np.maximum(b,-np.maximum(oca,0-z+.0-.3))
    L=[(corpo_,'parede',0),(np.maximum(np.maximum(np.abs(np.where(y>.52,np.hypot(P[...,0],y-.52),x)-.365)-.050,np.abs(z-.60)-.07),-y)*.9-.012,'moldura',0)]
    e=Q*A_(1,1,1.0);L.append((np.maximum(cap(e*A_(1,1,1.5)-A_(0,0,0),(.52,1.16,0),(.68,1.66,0),.30,.035)*.66,-9+0*y),'telha',.05))
    L.append((smin(np.maximum(eli(P,(0,1.12,0),(.98,.40,.76)),1.05-y),cx(P,(0,1.09,0),(.93,.065,.70),.06),.05),'telha',.02))
    for s in(-1,1):L.append((eli(P,(s*.33,1.28,.655),(.105,.125,.05)),'olho_c',0))
    L+=[(eli(P,(0,1.155,.745),(.055,.038,.035)),'nariz',0),(cil(P,(0,.02,.72),.03,.36,.02),'tapete',0),(cap(P,(.56,1.35,-.35),(.56,1.78,-.35),.095,.095),'moldura',0),(cil(P,(.56,1.80,-.35),.035,.13,.02),'telha',0)]
    for s in(-1,1):
        for k in(-1,0,1):L.append((cap(P,(s*.42,1.17+.02*k,.72),(s*.70,1.19+.055*k,.70),.012,.006),'preto',0))
    return L
telha=lambda P,n:pinta(pinta(C(P,'#ff9a5a'),'#e2682f',ss(.35,.9,np.abs(np.sin(P[...,1]*24+.35*np.abs(np.sin(P[...,0]*13)))))*.55),'#ffb8c6',ss(1.30,1.36,P[...,1])*ss(.4,.7,n[...,2])*ss(.13,.08,np.abs(np.abs(P[...,0])-.575-(P[...,1]-1.3)*.3))*ss(1.60,1.52,P[...,1]))
obj('casa',casa,(-1.05,-.02,-.85),(1.05,1.90,1.10),.031,3400,768,{'parede':((lambda P,n:pinta(pinta(C(P,'#fff0da'),'#e9cfa8',ss(.030,.010,np.abs((P[...,1]*5.2)%1-.5)*.19)*.8),'#1c1230',ss(.62,.50,np.abs(P[...,0])*0+P[...,2])*(np.abs(P[...,0])<.345)*(P[...,1]<.87)*(np.abs(P[...,2])<.56))),lambda P:.004*np.abs(np.sin(P[...,1]*16.3)),.15,12,0,'#ffe8c8'),'moldura':sm('#c07a4a',.3,16,0,'#ffc890',h=lambda P:.004*fbm(P*A_(14,40,14),2)),'telha':(telha,lambda P:.010*np.abs(np.sin(P[...,1]*12)),.35,18,.02,'#ffd0a0'),'olho_c':((lambda P,n:pinta(pinta(C(P,'#1a1020'),'#ffd24a',ss(.055,.075,np.hypot((np.abs(P[...,0])-.33)*2.0,(P[...,1]-1.28)*.62))),'#ffffff',ss(.032,.022,np.hypot(P[...,0]-np.sign(P[...,0])*.33+.03,P[...,1]-1.32)))),None,1.0,60,.4,'#ffffff'),'nariz':sm('#f07a8c',.7,30,0,'#ffc0c8'),'tapete':((lambda P,n:pinta(C(P,'#7a5ad0'),'#ffe08a',ss(.03,.01,np.abs(np.hypot(P[...,0],P[...,2]-.72)-.27)))),None,.1,8,.05,'#c0a0ff'),'preto':sm('#3a2a34',.4,18)})
def lote(P): # quintal de tábuas com beirada de pedrinhas
    r_=np.random.RandomState(7);L=[(cx(P,(0,.0,0),(1.72,.055,1.52),.045),'deque',0)];per=[]
    for a in np.arange(-1.62,1.63,.27):per+=[(a,-1.52),(a,1.52)]
    for a in np.arange(-1.32,1.33,.27):per+=[(-1.72,a),(1.72,a)]
    for(x,z) in per:L.append((eli(P,(x+r_.uniform(-.02,.02),.03,z),(.15,.085+.03*r_.rand(),.125)),'pedra%d'%r_.randint(3),0))
    return L
def deque(P,n):k=np.floor(P[...,2]/.30);v=np.sin(k*37.7)*.5+.5;b=pinta(C(P,'#c98f58'),'#a86a3a',v*.7);b=pinta(b,'#6a3f22',ss(.030,.012,np.abs(P[...,2]/.30-k-.5)*0+np.minimum(P[...,2]/.30-k,1-P[...,2]/.30+k)*.30));b=pinta(b,'#8a5530',ss(.55,.75,fbm(P*A_(3,1,26)+k[...,None]*3,3))*.5);d=patinha(P[...,0],-(P[...,2]-.10)-0,.62)*.62;return pinta(b,'#ffe6bd',ss(.015,-.015,d)*.45)
obj('lote',lote,(-1.92,-.08,-1.72),(1.92,.14,1.72),.030,2600,768,{'deque':(deque,None,.15,12,0,'#e0b080'),'pedra0':sm('#b8b4c4',.2,12,0,'#e0e0f0',h=lambda P:.02*fbm(P*9,2)),'pedra1':sm('#9a9cb4',.2,12,0,'#d0d8f0',h=lambda P:.02*fbm(P*9,2)),'pedra2':sm('#d2c6c0',.2,12,0,'#fff0e0',h=lambda P:.02*fbm(P*9,2))})
def pote(P):
    y=P[...,1];r=np.hypot(P[...,0],P[...,2]);r_=np.random.RandomState(3);L=[(np.maximum(np.maximum(r-(.36-.22*(y-.0)),np.abs(y-.13)-.13),-np.maximum(r-.255,.12-y))*.85-.012,'louca',0)]
    for i in range(26):a=i*2.4;d=.225*math.sqrt(i/26);Rm=np.linalg.qr(np.eye(3)+.45*r_.randn(3,3))[0].astype(np.float32);q=(P-A_(math.cos(a)*d,.235+.10*(1-d/.225)+.02*r_.rand(),math.sin(a)*d))@Rm;L.append((cil(q,(0,0,0),.012,.075,.008),'ouro',0))
    return L
obj('pote',pote,(-.42,-.02,-.42),(.42,.46,.42),.0135,2400,384,{'louca':((lambda P,n:pinta(C(P,'#5ab8f0'),'#ffffff',ss(.012,-.012,patinha(((np.arctan2(P[...,2],P[...,0])/PI*3)%1-.5)*.36,P[...,1]-.115,.075)*.075)*(np.hypot(P[...,0],P[...,2])>.27))),None,.9,34,.03,'#ffffff')})
_pt=None
def vor(P,rep=True): # pedras de calçada que emendam nas pontas (x)
    global _pt
    if _pt is None:
        r=np.random.RandomState(11);nx,nz=9,7;_pt=np.array([((i+.5+r.uniform(-.28,.28))*3.95/nx-1.975,(j+.5+r.uniform(-.28,.28))*3.1/nz-1.55,r.rand()) for i in range(nx) for j in range(nz)],np.float32);_pt=np.concatenate([_pt+A_(d,0,0) for d in(-3.95,0,3.95)])
    from scipy.spatial import cKDTree;a,i=cKDTree(_pt[:,:2]).query(np.stack([P[...,0].reshape(-1),P[...,2].reshape(-1)],-1),k=2);return (a[:,1]-a[:,0]).reshape(P.shape[:-1]).astype(np.float32),_pt[i[:,0],2].reshape(P.shape[:-1])
def rua(P):e,c=vor(P);b=np.abs(P[...,2])-1.55+.06*np.sin(P[...,0]*PI*2/3.95*5);return [(np.maximum(np.maximum(P[...,1]-.045*ss(.0,.10,e)-.012*c,-.05-P[...,1]),b)*.7,'calcada',0)]
def cal_(P,n):e,c=vor(P);b=pinta(pinta(C(P,'#c9b9a8'),'#a99bb0',ss(.35,.65,c)),'#e6d3b4',ss(.7,.95,c)*.8);b=b*(.86+.28*fbm(P*A_(9,1,9),3))[...,None];return pinta(b,'#3f6a3c',ss(.075,.025,e)*.92)
obj('rua',rua,(-1.99,-.06,-1.66),(1.99,.10,1.66),.030,3000,1024,{'calcada':(cal_,None,.12,12,0,'#fff0e0')})
for n,v in Fi.items():F[n]=v[:6]
def faz1(n):MAT.update({k:v[:5]+(hx(v[5]) if isinstance(v[5],str) else v[5],) for k,v in Fi[n][6].items()});return faz(n)
def icone(M,t,T=300,az=.42,el=.20):
    V=M['V'];ca,sa=math.cos(az),math.sin(az);ce,se=math.cos(el),math.sin(el);R=np.array([[1,0,0],[0,ce,-se],[0,se,ce]])@np.array([[ca,0,-sa],[0,1,0],[sa,0,ca]]);S=T*3;Q=V@R.T;lo,hi=Q.min(0),Q.max(0);e=S*.92/max(hi[0]-lo[0],hi[1]-lo[1]);x=(Q[:,0]-(lo[0]+hi[0])/2)*e+S/2;y=S/2-(Q[:,1]-(lo[1]+hi[1])/2)*e;z=Q[:,2];im=np.zeros((S,S,4),np.float32);zb=np.full((S,S),-1e9);U=M['U'];H,W=t.shape[:2]
    for f in M['I']:
        X,Y,Zz=x[f],y[f],z[f];d=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0])
        if abs(d)<1e-9 or d>0:continue
        x0,x1,y0,y1=int(X.min()),int(X.max())+1,int(Y.min()),int(Y.max())+1;gx,gy=np.meshgrid(np.arange(max(x0,0),min(x1,S-1)+1),np.arange(max(y0,0),min(y1,S-1)+1));a=((gx-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(gy-Y[0]))/d;b=((X[1]-X[0])*(gy-Y[0])-(gx-X[0])*(Y[1]-Y[0]))/d;k=(a>=-1e-6)&(b>=-1e-6)&(a+b<=1+1e-6);zz=Zz[0]+a*(Zz[1]-Zz[0])+b*(Zz[2]-Zz[0]);s=zb[gy,gx];k&=zz>s
        if not k.any():continue
        uv=U[f];u=uv[0,0]+a*(uv[1,0]-uv[0,0])+b*(uv[2,0]-uv[0,0]);v=uv[0,1]+a*(uv[1,1]-uv[0,1])+b*(uv[2,1]-uv[0,1]);c=t[np.clip((v[k]*H).astype(int),0,H-1),np.clip((u[k]*W).astype(int),0,W-1)];zb[gy[k],gx[k]]=zz[k];im[gy[k],gx[k],:3]=c;im[gy[k],gx[k],3]=255
    return cv2.resize(im,(T,T),interpolation=cv2.INTER_AREA)
if __name__=='__main__':
    qs=[a for a in sys.argv[1:] if a in Fi] or [o[0] for o in ORD]+OB
    with Pool(2) as p:
        for n,m,t in p.imap(faz1,qs):
            np.savez('/tmp/px/%s.npz'%n,**m);cv2.imwrite('/tmp/px/%s.png'%n,t);i=icone(m,t);cv2.imwrite('/tmp/px/ic_%s.png'%n,i);print(n,len(m['I']),m['V'].min(0).round(2),m['V'].max(0).round(2),flush=True)
