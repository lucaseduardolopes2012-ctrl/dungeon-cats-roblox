# as coisas que entram no micro-ondas (frente = -Y, base no chao, ~2 m de altura) + pecas de rosto e pernas
from forma import *
P={};J={};A={} # A: onde vao rosto, topo e pernas de cada coisa
def nova(n): P[n]=Peca(n);J[n]=np.zeros(3);return P[n]
def anc(n,rosto,topo,larg=.45,esc=1.,perna=.35): A[n]=dict(rosto=rosto,topo=topo,larg=larg,esc=esc,perna=perna)
def massa(p,c,s,mat,f=None,M=None,n=4):
    n={4:3,3:2,2:1}.get(n,n);
    V,F=ico(n);W=V*np.asarray(s,float);W=np.array([f(v,w) for v,w in zip(V,W)]) if f else W;M=np.eye(3) if M is None else M;p.add(W@M.T+np.asarray(c,float),F,mat,W,(.5,.5,.5))
def tub(p,pts,r,mat,capa=None,**k): k.setdefault('rug',0);k.setdefault('t',(.5,.5,.5));tubo(p,pts,r,mat,capa,**k)
def tor(p,c,pf,mat,M=None,seg=28): torno(p,c,pf,mat,M,seg,(.5,.5,.5))
AM,LA,VE,PR,BR='k#ffd21f','k#ff7a1a','k#ef2f36','k#2a2733','k#fbf6ec'
def pato():
    p=nova('pato');massa(p,(0,.12,.62),(.82,1.02,.62),AM,lambda v,w:w+V3(0,0,.42*max(v[1]-.45,0)**1.5*1.6))
    massa(p,(0,-.42,1.42),(.58,.56,.55),AM);[massa(p,(s*.74,.18,.72),(.18,.55,.34),'k#ffbf12',lambda v,w:w+V3(0,0,.18*max(v[1],0)),eul(0,s*-14,0),3) for s in (-1,1)]
    for z,h in ((1.36,.07),(1.25,.055)):massa(p,(0,-1.0,z),(.30,.26,h),LA,lambda v,w:w*V3(1-.12*(-v[1]),1,1),None,3)
    tub(p,[(0,-.36,1.92),(.03,-.28,2.10),(.10,-.12,2.16)],[.09,.07,.02],AM,seg=9,n=8);anc('pato',(0,-.93,1.55),(0,-.42,1.93),.24,.8,.36)
def pimenta():
    p=nova('pimenta');tub(p,[(0,0,1.78),(0,-.02,1.35),(.03,.02,.75),(.18,.0,.28),(.42,.0,.06)],[.50,.60,.46,.24,.03],VE,seg=22,n=26,bisel=.35);[massa(p,(math.cos(a)*.24,math.sin(a)*.24,1.78),(.31,.31,.24),VE,None,None,3) for a in np.arange(5)*1.257]
    tor(p,(0,0,1.86),[(.001,.16),(.12,.15),(.30,.06),(.42,-.06),(.40,-.10),(.001,-.02)],'k#3faa3a',None,16);tub(p,[(0,0,1.95),(.02,0,2.2),(.16,0,2.42)],[.09,.08,.10],'k#338f30',seg=9,n=9);anc('pimenta',(0,-.60,1.30),(0,0,2.0),.24,.9,.2)
def banana():
    p=nova('banana');pts=[(.55,0,2.15),(.18,0,1.85),(-.05,0,1.25),(-.02,0,.65),(.28,0,.14),(.50,0,.0)];C=5;tub(p,pts,[.12,.32,.46,.45,.28,.08],AM,seg=20,n=28,lados=0.0,bisel=.3)
    tub(p,[(.53,0,2.13),(.68,0,2.32),(.78,0,2.36)],[.13,.10,.11],'k#8a6a2a','k#5a4320',seg=9,n=6);massa(p,(.54,0,-.01),(.10,.10,.07),'k#5a4320',None,None,2)
    for x,z,r in ((-.44,1.4,.05),(-.40,.8,.07),(-.2,1.75,.05)):massa(p,(x,-.18,z),(.03,r,r*1.5),'k#a9791c',None,None,2)
    anc('banana',(-.05,-.46,1.32),(.15,0,2.02),.22,.85,.22)
def queijo():
    p=nova('queijo');O=[(-1.0,.55),(1.0,.75),(.92,-.42),(.2,-.72),(-.95,-.62)];n=len(O);V=[];G=[]
    h=1.25;b=.09;c=np.mean(O,0);an=[(q-c)*(1-b/np.linalg.norm(q-c))+c for q in np.array(O)];L=[(an,0),(O,b),(O,h-b),(an,h)]
    for o,z in L:V+=[(x,y,z) for x,y in o];G+=[(x,z,0) for x,y in o]
    F=[[k*n+i,(k+1)*n+i,(k+1)*n+(i+1)%n,k*n+(i+1)%n] for k in range(3) for i in range(n)]+[list(range(n)),list(range(3*n,4*n))[::-1]];p.add(V,F,'k#ffc52e',G,(.5,.5,.5))
    for x,y,z,r,M in ((-.62,-.62,.3,.17,eul(90,0,4)),(.62,-.60,.28,.13,eul(90,0,22)),(.70,-.52,.98,.1,eul(90,0,22)),(-.75,-.60,1.02,.12,eul(90,0,4)),(-.5,.1,h,.2,eul()),(.4,.3,h,.26,eul()),(.1,-.25,h,.12,eul()),(.94,.2,.6,.2,eul(90,0,90)),(-.96,0,.55,.2,eul(90,0,-90))):tor(p,(x,y,z),[(r*1.05,-.03),(r*1.08,.02),(r*.92,.03),(r*.72,-.05),(.001,-.07)],'k#e79a14',M,16)
    anc('queijo',(-.18,-.70,.68),(0,.05,1.25),.28,1.,.45)
def cacto():
    p=nova('cacto');f=lambda pts,r,n=20:tub(p,pts,r,'k#46b34a',seg=30,n=n,lados=0,bisel=.6)
    def gomo(pts,r,n):
        C=suave(pts,n);V=[];G=[];sg=36;D=np.gradient(C,axis=0);B=base(D[0],(0,1,0));X=B[:,0];rr=np.interp(np.linspace(0,1,n),np.linspace(0,1,len(r)),r)
        for i in range(n):
            d=nz(D[i]);X=nz(X-d*(X@d));Y=np.cross(d,X)
            for j in range(sg):a=2*np.pi*j/sg;q=rr[i]*(1+.09*math.cos(a*9));V.append(C[i]+(X*math.cos(a)+Y*math.sin(a))*q);G.append((a,i*.1,0))
        F=[[i*sg+j,i*sg+(j+1)%sg,(i+1)*sg+(j+1)%sg,(i+1)*sg+j] for i in range(n-1) for j in range(sg)];p.add(V,F,'k#46b34a',G,(.5,.5,.5));p.add([C[0]]+V[:sg],[[0,(j+1)%sg+1,j+1] for j in range(sg)],'k#46b34a',[(0,0,0)]*(sg+1),(.5,.5,.5))
        for i in range(2,n-1,2):
            for j in range(9):a=2*np.pi*j/9;d=nz(D[i]);X2=nz(B[:,0]-d*(B[:,0]@d));o=X2*math.cos(a)+np.cross(d,X2)*math.sin(a);q=C[i]+o*rr[i]*1.07;tub(p,[q,q+o*.13],[.022,.004],BR,seg=4,n=2,fecha=False)
    gomo([(0,0,.42),(0,0,1.0),(0,0,1.7),(0,0,2.02),(0,0,2.14)],[.48,.55,.52,.34,.02],17);gomo([(.42,0,1.0),(.85,0,1.05),(.98,0,1.45),(.98,0,1.78),(.98,0,1.86)],[.20,.24,.24,.18,.02],14);gomo([(-.42,0,.85),(-.85,0,.9),(-.95,0,1.2),(-.95,0,1.42),(-.95,0,1.5)],[.18,.22,.22,.16,.02],12)
    tor(p,(0,0,0),[(.001,0),(.42,0),(.60,.42),(.70,.42),(.70,.58),(.56,.58),(.54,.48),(.001,.48)],'k#d9683a');[massa(p,(math.cos(a)*.15,math.sin(a)*.15,2.14),(.13,.09,.06),'k#ff5fa8',None,eul(0,-25,math.degrees(a)),2) for a in np.arange(6)*1.047];massa(p,(0,0,2.17),(.08,.08,.07),AM,None,None,2);anc('cacto',(0,-.58,1.42),(0,0,2.1),.23,.85,.3)
def peixe():
    p=nova('peixe');massa(p,(0,0,.95),(.42,1.0,.72),'k#2f9be8',lambda v,w:w*V3(1,1,1-.35*max(v[1],0)));massa(p,(0,-.06,.72),(.40,.90,.46),'k#d6f0ff',lambda v,w:w*V3(1,1,1-.35*max(v[1],0)))
    pl=lambda O,c,M:placa(p,O,.12,c,M,'k#ff8a2a',.04,(.5,.5,.5));pl([(-.1,-.12),(.15,-.2),(.62,-.55),(.70,-.35),(.52,0),(.70,.35),(.62,.55),(.15,.2),(-.1,.12)],(0,.95,.95),np.stack([V3(0,1,0),V3(0,0,1),V3(1,0,0)],1));pl([(-.5,0),(.35,0),(.45,.28),(.1,.45),(-.3,.28)],(0,.1,1.55),np.stack([V3(0,1,0),V3(0,0,1),V3(1,0,0)],1))
    for s in (-1,1):pl([(0,-.12),(.35,-.28),(.50,0),(.35,.22),(0,.12)],(s*.40,-.1,.72),np.stack([nz(V3(s*.5,.8,-.1)),V3(0,-.1,1),nz(V3(s*.8,-.5,0))],1))
    massa(p,(0,-1.0,.78),(.20,.10,.13),'k#ff9fb0',None,None,3);anc('peixe',(0,-.90,1.15),(0,-.25,1.6),.25,.85,.28)
def sorvete():
    p=nova('sorvete');tor(p,(0,0,0),[(.001,0),(.05,.02),(.52,1.05),(.60,1.08),(.60,1.24),(.50,1.26),(.001,1.2)],'k#e0a052')
    for k in range(7):
        for s in (-1,1):a0=k*2*np.pi/7;pts=[(math.cos(a0+s*u*1.3)*(.06+.455*u+.012),math.sin(a0+s*u*1.3)*(.06+.455*u+.012),.04+1.0*u) for u in np.linspace(.08,1,7)];tub(p,pts,.022,'k#b8742c',seg=5,n=9,fecha=False)
    for z,r,c in ((1.42,.60,'k#ff9ccb'),(1.95,.46,'k#8fe3d0'),(2.35,.30,BR)):massa(p,(0,0,z),(r,r,r*.80),c,lambda v,w:w*(1+.045*math.sin(v[0]*9+v[2]*5)*math.sin(v[1]*8)));
    for k in range(9):a=k*.7;massa(p,(math.cos(a)*.56,math.sin(a)*.56,1.20-.06*(k%3)),(.14,.14,.14+.05*(k%2)),'k#ff9ccb',None,None,2)
    for k in range(26):a=R.uniform(0,6.28);z=R.uniform(.1,.8);d=nz(V3(math.cos(a),math.sin(a),z));q=V3(0,0,1.95)+d*V3(.47,.47,.38);caixa(p,q,(.03,.03,.11),['k#ff4f6d',AM,'k#5a7bff'][k%3],base(d)@eul(90,0,R.uniform(0,180)),.012,meio=False)
    massa(p,(0,0,2.66),(.13,.13,.13),VE,None,None,3);tub(p,[(0,0,2.75),(.05,0,2.92),(.14,0,2.99)],.022,'k#4a7a2c',seg=6,n=6);anc('sorvete',(0,-.60,1.48),(0,0,2.55),.24,.9,.1)
def foguete():
    p=nova('foguete');tor(p,(0,0,.25),[(.001,0),(.34,0),(.46,.12),(.60,.7),(.58,1.25),(.42,1.72)],BR);tor(p,(0,0,.25),[(.42,1.70),(.44,1.74),(.24,2.10),(.06,2.34),(.001,2.38)],VE);tor(p,(0,0,.25),[(.615,.50),(.635,.54),(.635,.62),(.615,.66)],VE);tor(p,(0,0,0),[(.001,.05),(.36,.0),(.28,.26),(.001,.26)],'k#5a6072')
    for k in range(3):a=k*120+30;D=eul(0,0,a);placa(p,[(.38,.35),(.60,1.0),(1.0,.55),(1.05,.02),(.85,.05),(.62,.35)],.14,(0,0,0),D@np.stack([V3(1,0,0),V3(0,0,1),V3(0,-1,0)],1),VE,.05,(.5,.5,.5))
    M=eul(90);tor(p,(0,-.54,1.72),[(.001,.02),(.17,.02),(.17,.07),(.25,.07),(.26,-.08)],'k#3a4a70',M,22);massa(p,(0,-.55,1.72),(.165,.05,.165),'k#7fd8ff',None,None,3);anc('foguete',(0,-.62,1.05),(0,0,2.5),.24,.85,.2)
def carro():
    p=nova('carro');caixa(p,(0,0,.62),(1.25,2.2,.55),'k#28b36a',None,.2,0,(.5,.5,.5));massa(p,(0,.12,1.0),(.60,.80,.52),'k#28b36a',lambda v,w:np.sign(w)*np.minimum(abs(w),np.array([.56,.72,.44])))
    massa(p,(0,.12,1.03),(.62,.70,.36),'k#9fe4ff',lambda v,w:np.sign(w)*np.minimum(abs(w),np.array([.58,.62,.28])),None,3);massa(p,(0,-.02,1.02),(.52,.86,.35),'k#9fe4ff',lambda v,w:np.sign(w)*np.minimum(abs(w),np.array([.46,.78,.26])),None,3)
    for s in (-1,1):
        for y in (-.68,.72):M=eul(0,90,0);tor(p,(s*.60,y,.36),[(.001,-.13),(.30,-.13),(.36,-.08),(.36,.08),(.30,.13),(.001,.13)],PR,M,22);tor(p,(s*.74,y,.36),[(.001,.02),(.19,.01),(.21,-.02)],'k#d8dde6',eul(0,s*90,0),16)
        massa(p,(s*.42,-1.10,.70),(.13,.06,.12),'k#fff3b8',None,None,3);massa(p,(s*.45,1.10,.70),(.12,.05,.08),VE,None,None,2)
    for y in (-1.1,1.1):caixa(p,(0,y,.42),(1.3,.14,.18),'k#d8dde6',None,.06,0,(.5,.5,.5))
    anc('carro',(0,-1.12,.80),(0,.12,1.44),.28,1.,.40)
def privada():
    p=nova('privada');tor(p,(0,-.05,0),[(.001,0),(.44,0),(.46,.06),(.32,.30),(.36,.55),(.62,.92),(.68,1.02),(.66,1.10),(.50,1.10),(.46,1.0),(.30,.78),(.001,.72)],BR,np.diag([1,1.18,1]));anel(p,(0,-.05,1.14),.56,.68,.10,'k#ffd9ea',None,30,8,.95,t=(.5,.5,.5));massa(p,(0,-.05,.90),(.42,.50,.05),'k#59c8f5',None,None,3)
    caixa(p,(0,.86,1.35),(1.15,.45,.95),BR,None,.14,0,(.5,.5,.5));caixa(p,(0,.86,1.87),(1.25,.54,.14),BR,None,.06,0,(.5,.5,.5));caixa(p,(0,.55,.55),(.6,.6,1.0),BR,None,.12,0,(.5,.5,.5));tor(p,(.36,.60,1.68),[(.001,.10),(.08,.09),(.09,0)],'k#ffc53d',eul(90),14);tub(p,[(.36,.50,1.68),(.18,.46,1.64)],.045,'k#ffc53d',seg=8,n=3);placa(p,[(math.cos(a)*.52,math.sin(a)*.62) for a in np.linspace(0,2*np.pi,24,endpoint=False)],.10,(0,.60,1.72),eul(80),'k#ffd9ea',.04,(.5,.5,.5));anc('privada',(0,-.80,.86),(0,.86,1.95),.27,1.,.35)
def abacaxi():
    p=nova('abacaxi');massa(p,(0,0,.85),(.68,.68,.85),'k#ffb21f')
    for k in range(9):
        z=.14+k*.175;r=.68*max(1-((z-.85)/.85)**2,0)**.5;m=max(6,int(14*r/.68))
        for i in range(m):a=2*np.pi*(i+(k%2)*.5)/m;d=nz(V3(math.cos(a)*r,math.sin(a)*r,(z-.85)*.65));M=base(d);torno(p,(math.cos(a)*r*.985,math.sin(a)*r*.985,z),[(.165,-.03),(.11,.05),(.03,.06),(.001,.11)],'k#f39a12',M@eul(0,0,45),4,(.5,.5,.5))
    for l,(n,h,o) in enumerate(((9,.75,1.0),(7,.95,.6),(5,1.05,.28))):
        for i in range(n):a=2*np.pi*(i+l*.4)/n;d=V3(math.cos(a),math.sin(a),0);tub(p,[V3(0,0,1.62)+d*.12,V3(0,0,1.62+h*.55)+d*(.16+o*.22),V3(0,0,1.62+h*(1-o*.35))+d*(.2+o*.60)],[.13,.10,.008],'k#3fa845',seg=7,n=8,ach=.45,fecha=False)
    anc('abacaxi',(0,-.74,1.0),(0,0,1.75),.27,1.,.3)
def bomba():
    p=nova('bomba');massa(p,(0,0,.85),(.85,.85,.85),'k#34324a');tor(p,(0,0,1.60),[(.36,-.05),(.36,.18),(.30,.24),(.001,.24)],'k#6d7288');C=[(0,0,1.8),(.05,0,2.08),(.28,0,2.25),(.46,0,2.12)];tub(p,C,.055,'k#d9b27a',seg=8,n=12);massa(p,(.48,0,2.12),(.12,.12,.12),'fogo',None,None,2)
    for k in range(7):d=nz(V3(*R.normal(size=3)));espeto=V3(.50,0,2.13);tub(p,[espeto+d*.08,espeto+d*.27],[.035,.004],'luz',seg=5,n=2,fecha=False)
    massa(p,(-.42,-.52,1.32),(.16,.06,.09),'k#8f8db0',None,eul(0,-35,-38),2);anc('bomba',(0,-.84,.95),(0,0,1.82),.30,1.,.42)
# ---------- rosto e pernas (separados, para grudar em qualquer coisa)
def rosto():
    for i,(d,ex) in enumerate((((0,-.02),(1.,1.)),((.05,.02),(1.18,.86)),((-.05,-.03),(1.,1.)))): # 3 expressoes
        p=nova('rosto%d'%(i+1))
        for s in (-1,1):
            e=ex[0] if s<0 else ex[1];massa(p,(s*.25,-.10,.16),(.235*e,.20*e,.265*e),'k#ffffff',None,None,3);x=s*.25+(d[0] if i<2 else -s*.09);massa(p,(x,-.10-.155*e,.15+d[1]),(.125*e,.075,.15*e),PR,None,None,3);massa(p,(x+.045,-.10-.222*e,.21+d[1]),(.042,.022,.05),'k#ffffff',None,None,2)
        if i==0:tub(p,[(-.20,-.10,-.16),(-.10,-.15,-.24),(.10,-.15,-.24),(.20,-.10,-.16)],.028,PR,seg=7,n=12)
        elif i==1:massa(p,(0,-.10,-.24),(.17,.08,.15),PR,None,None,3);massa(p,(0,-.155,-.30),(.11,.05,.075),'k#ff5a78',None,None,3)
        else:
            massa(p,(0,-.10,-.20),(.21,.07,.085),PR,lambda v,w:w*V3(1,1,1 if v[2]<0 else .25),None,3);placa(p,[(-.07,-.0),(.07,-.0),(.06,-.20),(0,-.26),(-.06,-.20)],.05,(.05,-.16,-.22),np.stack([V3(1,0,0),V3(0,0,1),V3(0,-1,0)],1),'k#ff5a78',.02,(.5,.5,.5))
def membros():
    p=nova('perna');tub(p,[(0,0,.62),(.02,-.02,.35),(0,0,.12)],[.085,.075,.08],PR,seg=10,n=7);massa(p,(0,-.10,.09),(.17,.27,.12),'k#ff5a3c',lambda v,w:w*V3(1,1,1 if v[2]>0 else .7),None,3);massa(p,(0,-.10,.025),(.18,.285,.035),BR,None,None,2)
    p=nova('braco');tub(p,[(0,0,0),(.22,-.02,-.12),(.38,-.06,.05)],[.065,.06,.065],PR,seg=9,n=9);massa(p,(.44,-.07,.12),(.14,.12,.14),BR,None,None,3);[massa(p,(.44+x,-.07,.12+z),(.055,.055,.09),BR,None,eul(0,a,0),2) for x,z,a in ((-.06,.14,-15),(.05,.15,10),(.13,.06,60))]
def tudo():
    for f in (pato,pimenta,banana,queijo,cacto,peixe,sorvete,foguete,carro,privada,abacaxi,bomba,rosto,membros):f()
    return P
if __name__=='__main__':
    tudo();print({n:p.tris() for n,p in P.items()},sum(p.tris() for p in P.values()));print(len(A))
