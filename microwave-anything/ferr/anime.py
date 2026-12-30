# personagens originais estilo anime chibi. Frente = -Y, ~3 m de altura
from forma import *
P={};J={}
AX,AY,AZ=.96,.90,.92;HC=V3(0,0,2.02) # cabeca
def afina(vz):q=max(-vz,0);return 1-.40*q**1.9,1-.22*q**2.0
def cab(v,e=1.):kx,ky=afina(v[2]);return HC+V3(v[0]*AX*kx,v[1]*AY*ky+(-.05*max(-v[2],0) if v[1]<0 else 0),v[2]*AZ)*e
def sup(x,z,d=0.): # ponto na pele do rosto
    vz=max(-.985,min(.985,z/AZ));kx,ky=afina(vz);vx=x/(AX*kx);vy=-max(1-vx*vx-vz*vz,.0004)**.5;return HC+V3(x,vy*AY*ky-.05*max(-vz,0)-d,z)
def massa(p,c,s,mat,f=None,M=None,n=3):
    V,F=ico(n);W=V*np.asarray(s,float);W=np.array([f(v,w) for v,w in zip(V,W)]) if f else W;M=np.eye(3) if M is None else M;p.add(W@M.T+np.asarray(c,float),F,mat,W,(.5,.5,.5))
def tub(p,pts,r,mat,capa=None,**k): k.setdefault('rug',0);k.setdefault('t',(.5,.5,.5));tubo(p,pts,r,mat,capa,**k)
def tor(p,c,pf,mat,M=None,seg=26): torno(p,c,pf,mat,M,seg,(.5,.5,.5))
def adesivo(p,pts,mat,d): # desenho colado no rosto (contorno 2D x,z)
    pts=np.array(pts,float);m=pts.mean(0);n=len(pts);V=[sup(*m,d)];F=[]
    for k in (.5,1.):V+=[sup(*(m+(q-m)*k),d) for q in pts]
    s=1 if sum(pts[i][0]*pts[(i+1)%n][1]-pts[(i+1)%n][0]*pts[i][1] for i in range(n))>0 else -1
    F+=[[0,1+i,1+(i+1)%n][::s] for i in range(n)]+[[1+i,1+n+i,1+n+(i+1)%n,1+(i+1)%n][::s] for i in range(n)];p.add(V,F,mat,np.zeros((len(V),3)),(.5,.5,.5))
def oval(cx,cz,a,b,n=28,f=None):return [(cx+math.cos(t)*a,cz+math.sin(t)*b*(f(t) if f else 1)) for t in np.linspace(0,2*np.pi,n,endpoint=False)]
def traco(p,L,w,mat,d): # linha com grossura variavel: L pontos, w grossuras
    C=suave([(x,z,0) for x,z in L],16)[:,:2];W=np.interp(np.linspace(0,1,16),np.linspace(0,1,len(w)),w);D=np.gradient(C,axis=0);N_=np.stack([-D[:,1],D[:,0]],1);N_/=np.linalg.norm(N_,axis=1)[:,None];A,B=C+N_*W[:,None],C-N_*W[:,None];V=[sup(*q,d) for q in A]+[sup(*q,d) for q in B];F=[]
    for i in range(15):
        f=[i,i+1,i+17,i+16];a,b,c=[np.array(V[k]) for k in f[:3]];F.append(f if np.cross(b-a,c-a)[1]<0 else f[::-1])
    p.add(V,F,mat,np.zeros((32,3)),(.5,.5,.5))
TI='s#2b1a2e'
def olhos(p,ir,cl,jeito='vivo',cil=False,br='#ffffff'):
    for s in (-1,1):
        x,z=s*.385,-.10;h=.30 if jeito!='serio' else .235;w=.215
        adesivo(p,oval(x,z,w,h,28,lambda t:1. if math.sin(t)<0 else (1. if jeito!='serio' else .72)),'s#ffffff',.012)
        ix=x-s*.015;hh=h*.93;ir2='s'+ir;adesivo(p,oval(ix,z-.005,w*.80,hh*.95,26,lambda t:1. if math.sin(t)<0 else (1. if jeito!='serio' else .70)),'s'+esc(ir,.42),.022);adesivo(p,oval(ix,z-.045,w*.68,hh*.76),ir2,.028);adesivo(p,oval(ix,z-.145 if jeito!='serio' else z-.11,w*.50,hh*.40),'s'+cl,.034);adesivo(p,oval(ix,z+.0,w*.33,hh*.42),'s'+esc(ir,.22),.040)
        adesivo(p,oval(ix-.065,z+hh*.40,w*.30,hh*.24),'s#ffffff',.048);adesivo(p,oval(ix+.07,z-hh*.38,w*.15,hh*.12),'s#ffffff',.048)
        if jeito=='serio':traco(p,[(x-s*.245,z+.115),(x-s*.05,z+.185),(x+s*.16,z+.185),(x+s*.29,z+.145)],[.018,.042,.05,.012],TI,.05)
        else:traco(p,[(x-s*.225,z+.17),(x-s*.10,z+h*.98),(x+s*.09,z+h*.99),(x+s*.225,z+.17),(x+s*.285,z+.10)],[.012,.036,.046,.042,.006],TI,.05)
        if cil:[traco(p,[(x+s*q,z+a),(x+s*(q+.09),z+a+b)],[.022,.004],TI,.05) for q,a,b in ((.20,.19,.055),(.235,.10,.03))]
        traco(p,[(x-s*.10,z-h*.99),(x+s*.05,z-h*1.02),(x+s*.15,z-h*.86)],[.004,.013,.004],TI,.03)
        so={'vivo':((-.17,.40),(.02,.465),(.21,.42)),'bravo':((-.21,.335),(.0,.42),(.22,.50)),'serio':((-.20,.30),(.02,.345),(.23,.355)),'doce':((-.13,.44),(.03,.475),(.19,.42))}[jeito];traco(p,[(x+s*a,z+b) for a,b in so],[.014,.026,.010],TI,.02)
def esc(h,k):c=[int(int(h[i:i+2],16)*k+(43 if i==1 else 26 if i==3 else 60)*(1-k)*.55) for i in (1,3,5)];return '#%02x%02x%02x'%tuple(min(255,q) for q in c)
def boca(p,t):
    z=-.505
    if t=='sorriso':traco(p,[(-.13,z+.025),(-.05,z-.025),(.05,z-.025),(.13,z+.025)],[.005,.014,.005],TI,.012)
    elif t=='lado':traco(p,[(-.08,z-.01),(.05,z-.012),(.15,z+.045)],[.005,.015,.006],TI,.012)
    elif t=='aberta':adesivo(p,[(-.15,z+.05),(-.05,z+.035),(.05,z+.035),(.15,z+.05),(.125,z-.05),(.06,z-.115),(-.06,z-.115),(-.125,z-.05)][::-1],'s#7a1f35',.012);adesivo(p,oval(0,z-.075,.07,.035,14),'s#ff7d8e',.02);adesivo(p,[(-.125,z+.044),(0,z+.036),(.125,z+.044),(.10,z+.012),(-.10,z+.012)][::-1],'s#ffffff',.022)
def mecha(p,a,b,c,r,mat,ach=.42,r0=.6): # mecha de cabelo do ponto a, passando em b, ate a ponta c
    tub(p,[a,b,c],[r*r0,r,r*.82,r*.45,.006],mat,seg=9,n=11,ach=ach,fecha=True,bisel=.1)
def casca(p,mat,frente=.40,nuca=-.62,e=1.075): # couro cabeludo
    V,F=ico(4);W=np.array([cab(v,e) for v in V]);ok=[(v[2]>(frente if v[1]<-.15 else nuca+(frente-nuca)*max(0,(-v[1]+.25)/.40)*(v[1]<.25))) for v in V];p.add(W,[f for f in F if all(ok[i] for i in f)],mat,V,(.5,.5,.5))
def ponto(a,b,e=1.07): # angulo em volta (0=frente), altura
    a,b=math.radians(a),math.radians(b);return cab(V3(math.sin(a)*math.cos(b),-math.cos(a)*math.cos(b),math.sin(b)),e)
def corpo(p,pele,ro): # ro: dict com cores e tipo da roupa
    # pernas e botas
    for s in (-1,1):
        q=V3(s*.22,0,0);tub(p,[q+V3(0,0,.80),q+V3(s*.03,-.02,.45),q+V3(s*.05,0,.16)],[.165,.15,.14],ro['perna'],seg=12,n=8)
        tor(p,q+V3(s*.05,0,0),[(.001,.02),(.17,.02),(.185,.10),(.17,.36),(.205,.40),(.20,.46),(.001,.45)],ro['bota']);massa(p,q+V3(s*.06,-.12,.10),(.185,.27,.13),ro['bota'],lambda v,w:w*V3(1,1,1 if v[2]>0 else .75));massa(p,q+V3(s*.06,-.12,.03),(.20,.29,.05),ro['sola']);tor(p,q+V3(s*.05,0,.40),[(.205,-.03),(.225,0),(.205,.04)],ro['det'])
    # tronco
    tor(p,(0,0,0),[(.001,.72),(.34,.74),(.36,.86),(.31,1.0),(.33,1.14),(.29,1.26),(.13,1.34),(.001,1.35)],ro['blusa'],np.diag([1,.80,1]));tor(p,(0,0,0),[(.365,.84),(.385,.86),(.385,.93),(.35,.95)],ro['det'],np.diag([1,.82,1]));massa(p,(0,-.315,.895),(.075,.035,.06),'s#ffd84a',None,None,2);tub(p,[(0,0,1.28),(0,0,1.45)],.13,pele,seg=12,n=3)
def braco(p,s,pts,pele,manga,luva,mao=True):
    a=V3(s*.33,0,1.20);pts=[a]+[np.array(q,float)*V3(s,1,1) for q in pts];tub(p,pts,[.125,.115,.10],manga,seg=12,n=11);d=nz(pts[-1]-pts[-2]);m=pts[-1];tor(p,m-d*.03,[(.10,-.03),(.135,0),(.135,.06),(.10,.08)],luva,base(d),16);massa(p,m+d*.14,(.125,.115,.135),pele if mao else luva,None,base(d));return m+d*.14
def kaen(p): # pimenta: heroi do fogo
    pe='s#ffd3b0';V,F=ico(4);p.add(np.array([cab(v) for v in V]),F,pe,V,(.5,.5,.5));A,B='k#e3262e','k#ff5a2a'
    olhos(p,'#ff8a1f','#ffd766','bravo');boca(p,'lado');[adesivo(p,oval(s*.53,-.36,.09,.045,16),'s#ffab92',.008) for s in (-1,1)];casca(p,A,.42)
    for a,b,l,h,r in ((-62,22,-.52,.0,.20),(-38,34,-.40,-.05,.21),(-14,40,-.34,.02,.21),(10,40,-.42,.05,.22),(33,36,-.36,.02,.21),(58,24,-.54,.0,.20)):o=ponto(a*.75,b+30,1.05);m=ponto(a,b-2,1.17);t=ponto(a*1.06+4,b-34,1.10);mecha(p,o,m,t,r,A if int(a)%4 else B)
    for a,b,L,r in ((0,78,1.0,.30),(-40,62,.95,.29),(42,62,1.0,.29),(-82,46,.95,.29),(84,46,.95,.29),(-120,40,1.0,.31),(122,40,1.0,.31),(160,48,1.1,.32),(-160,48,1.1,.32),(180,14,.85,.30),(-138,4,.75,.27),(138,4,.75,.27),(-100,12,.62,.24),(100,12,.62,.24),(172,74,1.1,.30)):
        o=ponto(a,b,.98);d=nz(o-HC);u=nz(d+V3(0,.28,.62));m=o+d*L*.42;t=o+u*L*.95+V3(0,.05,0);mecha(p,o,m,t,r,A,.62,1.);mecha(p,o+(m-o)*.7,m+(t-m)*.42,t+nz(t-m)*.10,r*.50,B,.62)
    ro=dict(perna='k#2c2a44',bota='k#3a3350',sola='k#f7f1e6',det='k#ffb52e',blusa='k#fff4e4');corpo(p,pe,ro)
    tor(p,(0,0,0),[(.40,.70),(.415,.76),(.39,.90),(.355,1.04),(.365,1.16),(.31,1.28),(.20,1.35)],'k#d92a34',np.diag([1,.86,1]));caixa(p,(0,-.325,1.03),(.24,.10,.62),'k#fff4e4',None,.04,0,(.5,.5,.5))
    braco(p,1,[(.62,-.10,1.02),(.50,-.36,.90)],pe,'k#d92a34','k#ffb52e');f=braco(p,-1,[(.66,-.16,1.04),(.80,-.46,1.42)],pe,'k#d92a34','k#ffb52e')
    for i,(x,y,h,r,m) in enumerate(((0,0,.62,.20,'k#ff4a1c'),(.10,.04,.44,.14,'k#ff4a1c'),(-.11,.03,.46,.14,'k#ff4a1c'),(0,-.07,.42,.125,'k#ffc02e'),(.02,-.12,.24,.07,'s#fff2b0'))):tub(p,[f+V3(x,y,-.05),f+V3(x*1.5,y,h*.45),f+V3(x*.6+.05*(-1)**i,y,h)],[r*.7,r,r*.55,.008],m,seg=11,n=11)
    V=[];anel(p,(0,.0,1.40),.27,.25,.115,'k#3fae48',None,24,8,1.,t=(.5,.5,.5));tub(p,[(.18,.24,1.38),(.42,.56,1.36),(.66,.98,1.56),(.98,1.28,1.44)],[.10,.17,.19,.10],'k#3fae48',seg=10,n=16,ach=.30);tub(p,[(.05,.26,1.36),(.16,.62,1.20),(.42,.98,1.24),(.62,1.24,1.02)],[.10,.15,.16,.08],'k#349a40',seg=10,n=16,ach=.30)
def mimi(p): # pato: garota elétrica do patinho
    pe='s#ffe0c8';V,F=ico(4);p.add(np.array([cab(v) for v in V]),F,pe,V,(.5,.5,.5));A,B='k#ffd23c','k#ffe682'
    olhos(p,'#1fa9e8','#9df0ff','vivo',True);boca(p,'aberta');[adesivo(p,oval(s*.53,-.36,.115,.055,16),'s#ff9fae',.008) for s in (-1,1)];casca(p,A,.40)
    for a,b,r,t in ((-66,16,.17,-46),(-45,30,.20,-36),(-20,38,.21,-31),(5,40,.21,-29),(28,36,.20,-32),(50,26,.19,-40),(69,14,.16,-48)):o=ponto(a*.6,b+38,1.05);mecha(p,o,ponto(a,b,1.17),ponto(a*1.03,b+t,1.10),r,A if a!=5 else B,.42)
    for s in (-1,1):
        mecha(p,ponto(s*66,24,1.05),ponto(s*78,-22,1.16),ponto(s*70,-58,1.20),.17,A,.5);o=ponto(s*112,26,1.10);anel(p,o,.16,.16,.075,'k#ff7a2a',base(nz(o-HC)),16,7,t=(.5,.5,.5))
        for dx,dy,k,r in ((0,0,1.,.33),(.20,.12,.86,.25),(-.14,.16,.90,.25)):tub(p,[o,o+V3(s*(.42+dx*.6),.10+dy,.16),o+V3(s*(.66+dx),.16+dy,-.45*k),o+V3(s*(.50+dx),.10+dy,-1.05*k),o+V3(s*(.78+dx),.02+dy,-1.42*k)],[.12,r,r*1.05,r*.72,.01],A if dx!=.20 else B,seg=12,n=22,ach=.72)
    # boina de patinho
    M=eul(-16,14,0);c=HC+V3(.16,-.06,.98);massa(p,c,(.52,.50,.22),'k#fff6df',None,M);tor(p,c-M@V3(0,0,.13),[(.40,-.05),(.44,0),(.40,.06)],'k#ff7a2a',M);massa(p,c+M@V3(0,-.50,-.01),(.18,.16,.05),'k#ff8a2a',None,M);[massa(p,c+M@V3(s*.17,-.43,.10),(.05,.035,.065),TI,None,M,2) for s in (-1,1)];mecha(p,c+M@V3(0,0,.18),c+M@V3(.04,0,.36),c+M@V3(.18,0,.42),.05,'k#fff6df',.8)
    ro=dict(perna='k#fff6ea',bota='k#ff8a2a',sola='k#fff6ea',det='k#ffd23c',blusa='k#fff6ea');corpo(p,pe,ro)
    O=[];n=18
    for k in range(n): # saia de pregas
        a=2*np.pi*k/n;b=2*np.pi*(k+1)/n;m=(a+b)/2;f=lambda q,r,z:V3(math.cos(q)*r,math.sin(q)*r*.86,z);p.add([f(a,.35,.94),f(b,.35,.94),f(b,.60,.60),f(m,.66,.59),f(a,.58,.60)],[[0,4,3],[0,3,1],[1,3,2]],'k#28a7e0' if k%2 else 'k#3cb8ee',np.zeros((5,3)),(.5,.5,.5));p.add([f(a,.35,.93),f(b,.35,.93),f(b,.585,.60),f(m,.645,.59),f(a,.565,.60)],[[0,3,4],[0,1,3],[1,2,3]],'k#1b7fb4',np.zeros((5,3)),(.5,.5,.5))
    for s in (-1,1):placa(p,[(0,0),(.34,.02),(.30,-.24),(.05,-.30)][::1],.05,(s*.02,-.30,1.30),np.stack([V3(s,.35,0)/1.06,V3(0,.1,1),nz(np.cross(V3(s,.35,0),V3(0,.1,1)))],1),'k#28a7e0',.02,(.5,.5,.5));massa(p,(s*.11,-.37,1.13),(.12,.06,.085),'k#ff7a2a',None,eul(0,s*18,0))
    massa(p,(0,-.39,1.13),(.05,.05,.05),'k#ffd23c');braco(p,1,[(.60,-.08,1.36),(.72,-.24,1.78)],pe,'k#fff6ea','k#28a7e0');braco(p,-1,[(.62,-.12,1.02),(.42,-.36,.92)],pe,'k#fff6ea','k#28a7e0')
def sabo(p): # cacto: espadachim calado
    pe='s#f7c9a0';V,F=ico(4);p.add(np.array([cab(v) for v in V]),F,pe,V,(.5,.5,.5));A,B='k#2f9e58','k#5cc878'
    olhos(p,'#b04be0','#f0b4ff','serio');boca(p,'sorriso');traco(p,[(.30,-.44),(.47,-.30)],[.006,.014,.006],'s#d98a72',.014);casca(p,A,.42)
    for a,b,r,t in ((-70,14,.18,-52),(-50,30,.22,-50),(-26,38,.24,-56),(-2,40,.22,-44),(20,38,.21,-38),(44,28,.20,-42),(68,14,.17,-50)):mecha(p,ponto(a*.55-10,b+36,1.05),ponto(a,b,1.18),ponto(a*1.02+9,b+t,1.12),r,A,.42)
    for a,b,L,r in ((-20,74,.55,.26),(25,66,.55,.26),(-70,50,.55,.27),(72,50,.55,.27),(-115,34,.62,.29),(115,34,.62,.29),(160,40,.62,.30),(-160,40,.62,.30),(180,8,.6,.29),(-140,-6,.62,.27),(140,-6,.62,.27),(-104,0,.5,.23),(104,0,.5,.23),(180,72,.5,.28),(160,-28,.55,.25),(-160,-28,.55,.25)):o=ponto(a,b,.98);d=nz(o-HC);mecha(p,o,o+d*L*.42+V3(0,0,-.03),o+nz(d+V3(0,.1,-.22))*L,r,A if (a+b)%3 else B,.6,1.)
    o=ponto(58,44,1.24);[massa(p,o+base(nz(o-HC))@V3(math.cos(q)*.13,math.sin(q)*.13,0),(.11,.085,.045),'k#ff6fb5',None,base(nz(o-HC))@eul(0,-20,math.degrees(q))) for q in np.arange(5)*1.257];massa(p,o+nz(o-HC)*.05,(.065,.065,.05),'k#ffd84a')
    ro=dict(perna='k#3a3f5c',bota='k#5a3a2c',sola='k#2e2230',det='k#d9683a',blusa='k#2c3350');corpo(p,pe,ro)
    n=30;V=[];F=[];L=[(.22,1.40),(.40,1.30),(.58,1.08),(.68,.84)] # poncho
    for q,(r,z) in enumerate(L):
        for i in range(n):a=2*np.pi*i/n;w=1+.05*math.sin(a*7)*q/3;V.append((math.cos(a)*r*w,math.sin(a)*r*w*.88,z-(.10*(i%2) if q==3 else 0)))
    F=[[q*n+i,(q+1)*n+i,(q+1)*n+(i+1)%n,q*n+(i+1)%n] for q in range(3) for i in range(n)];M=[['k#e8a23a','k#d9683a','k#2f9e58'][q] for q in range(3) for i in range(n)];p.add(V,F,M,np.zeros((len(V),3)),(.5,.5,.5));p.add(np.array(V)*V3(.97,.97,1),[f[::-1] for f in F],'k#8a4a2a',np.zeros((len(V),3)),(.5,.5,.5));anel(p,(0,0,1.41),.24,.22,.075,'k#d9683a',None,24,8,t=(.5,.5,.5))
    h=braco(p,1,[(.70,-.14,1.00),(.78,-.34,.80)],pe,'k#2c3350','k#d9683a');braco(p,-1,[(.68,-.06,.98),(.62,-.18,.74)],pe,'k#2c3350','k#d9683a')
    d=nz(V3(.42,-.10,1));B=base(d);tub(p,[h-d*.30,h+d*.20],.062,'k#5a3a2c',seg=10,n=4);tor(p,h+d*.22,[(.001,-.03),(.19,-.03),(.21,0),(.19,.03),(.001,.03)],'k#ffd84a',B,18);tub(p,[h+d*.24,h+d*.9,h+d*1.75,h+d*2.0],[.12,.17,.16,.01],'k#46b860',seg=12,n=18,ach=.45)
    for q in np.arange(.42,1.8,.17):
        for s in (-1,1):e=h+d*q+B[:,0]*s*.15;tub(p,[e,e+B[:,0]*s*.13+d*.05],[.035,.004],'k#fbf6ec',seg=5,n=3)
def tudo():
    for n,f in (('kaen',kaen),('mimi',mimi),('sabo',sabo)):p=P[n]=Peca(n);J[n]=np.zeros(3);f(p)
    return P
if __name__=='__main__':tudo();print({n:p.tris() for n,p in P.items()})
