# arena da Costa dos Naufragios: chao de areia, pedras, casinhas, barcos, pier, pinheiros, postes
from forma import *
import gigante as gg, caranguejo as cc
P={};J={}
def nova(n): P[n]=Peca(n);J[n]=np.zeros(3);return P[n]
def altura(x,y):
    r=math.hypot(x,y);h=.10*math.sin(x*.31+1)*math.sin(y*.27)+.05*math.sin(x*.9+y*.7);k=min(max((r-33)/9,0),1);k=k*k*(3-2*k);cai=min(max((r-47)/16,0),1)
    return h+k*(1.5+.7*math.sin(math.atan2(y,x)*5)+.4*math.sin(math.atan2(y,x)*11+1))-cai*cai*(3-2*cai)*6.2
def chao():
    for qx in (0,1):
        for qy in (0,1):
            p=nova('chao%d%d'%(qx,qy));n=54;t=np.linspace(0,1,n+1);V=[];G=[];mp={}
            f=lambda u:np.sign(u)*(abs(u)**1.0)*64
            for i,a in enumerate(t):
                for j,b in enumerate(t):x,y=f(a if qx else a-1),f(b if qy else b-1);V.append((x,y,altura(x,y)));G.append((x,y,0))
            F=[[i*(n+1)+j,(i+1)*(n+1)+j,(i+1)*(n+1)+j+1,i*(n+1)+j+1] for i in range(n) for j in range(n)];p.add(V,F,'areia',G,(.5,.5,.5))
def rocha(n,e,k):
    p=nova(n)
    for i in range(k):
        a=2*np.pi*i/k+R.rand();r=0 if i==0 else e*R.uniform(.6,.95);s=e*(1 if i==0 else R.uniform(.35,.65));pedra(p,(math.cos(a)*r,math.sin(a)*r,s*.55),(s*.85,s*.75,s*(1.15 if i==0 else .8)),'rocha',eul(0,0,R.uniform(0,180)),n=3,cortes=15,prof=.74)
    for _ in range(7):a=R.uniform(0,6.28);cc.craca(p,(math.cos(a)*e*.8,math.sin(a)*e*.75,e*R.uniform(.2,.7)),nz([math.cos(a),math.sin(a),.4]),e*.09)
    for _ in range(4):a=R.uniform(0,6.28);tufo(p,(math.cos(a)*e*1.1,math.sin(a)*e*1.05,.05),e*.25,n=9,alt=e*.4)
def casinha(n,cor,alto):
    p=nova(n);w,d,h=1.9,1.6,1.8+alto
    for s in (-1,1):
        gg.tabuas(p,(0,s*d,h/2),eul(0,0,0 if s<0 else 180),2*w,h,9,.12,mat=cor,pr=False,irr=.02);gg.tabuas(p,(s*w,0,h/2),eul(0,0,90*s),2*d,h,8,.12,mat=cor,pr=False,irr=.02)
        for t in (-1,1):caixa(p,(s*w,t*d,h/2),(.22,.22,h+.1),'moldura',None,.04)
        for i in range(9):x=(i-4)*.42;q=1.25*(1-abs(x)/2.05);caixa(p,(x,s*(d-.02),h+q/2),(.40,.12,q+.1),cor,None,.03)
    for s in (-1,1):
        up=nz(V3(-s*2.2,0,1.35));nor=nz(V3(s*1.35,0,2.2));caixa(p,V3(s*1.12,0,h+.62)-nor*.08,(2.62,2*d+.7,.1),'escuro',np.stack([up,V3(0,1,0)*(1 if s<0 else -1)*-1,np.cross(up,V3(0,1,0)*(1 if s<0 else -1)*-1)],1),.02,meio=False)
        for l in range(6):
            for i in range(8+(l%2)):
                y=-d-.32+(2*d+.64)*(i+.5-(l%2)*.5)/8;y=min(max(y,-d-.3),d+.3);B=V3(s*2.25,y,h-.12)+up*(l*.42+.6);yd=-up;xd=np.cross(yd,nor);telha(p,B+nor*(.03+.02*R.rand()),np.stack([xd,yd,nor],1)@eul(5),.5,.62)
    tubo(p,[(0,-d-.35,h+1.36),(0,d+.35,h+1.36)],.15,'telha',seg=9,n=5)
    o=V3(-.65,-d-.08,.75);gg.tabuas(p,o,eul(0),.8,1.5,4,.1,irr=.01);caixa(p,o+V3(0,-.02,.82),(1.1,.22,.16),'moldura');[caixa(p,o+V3(s*.48,-.02,0),(.14,.2,1.6),'moldura') for s in (-1,1)];bola(p,o+V3(.26,-.1,0),(.05,)*3,'cobre',n=1)
    for q,M in ((V3(.75,-d-.06,1.15),eul(0)),(V3(w+.06,.1,1.15),eul(0,0,90)),(V3(-w-.06,.1,1.15),eul(0,0,-90)),(V3(0,d+.06,1.15),eul(0,0,180))):
        caixa(p,q,(.72,.08,.8),'luz',M,.02,meio=False);[caixa(p,q+M@V3(s*.41,-.04,0),(.12,.16,1.),'moldura',M) for s in (-1,1)];[caixa(p,q+M@V3(0,-.04,s*.45),(.98,.18,.12),'moldura',M) for s in (-1,1)];caixa(p,q+M@V3(0,-.04,0),(.05,.06,.8),'moldura',M,.015,meio=False);caixa(p,q+M@V3(0,-.04,0),(.72,.06,.05),'moldura',M,.015,meio=False)
    gg.lanterna(p,(-.1,-d-.32,1.75),.42);[pedra(p,(1.1+(k%2)*.02,.5,h+.75+k*.24),(.27,.27,.17),'pedra',eul(0,0,k*40),n=2,cortes=8) for k in range(5)]
    gg.barril(p,(1.45,-d-.45,0),.28,.62,eul());caixa(p,(.9,-d-.5,.26),(.5,.5,.5),'tabua',eul(0,0,20),.04);tufo(p,(-1.6,-d-.2,0),.35,n=12,alt=.5);tufo(p,(w+.2,-.9,0),.35,n=12,alt=.5)
def telha(*a): gg.telha(*a)
def navio():
    p=nova('navio');L=6.5
    M=eul(0,24,0);o=V3(0,0,.4);forma_=lambda u:max(.05,math.sin(min(max(u*1.15+.06,0),1)*1.57))*(1-.35*max(u-.6,0)/.4)
    for s in (-1,1):
        for k in range(8):
            pts=[o+M@V3(s*(.25+2.0*forma_(u)*(.42+.58*(k/7)**.6)),-L+2*L*u,-.3+k*.42+1.5*(abs(u-.45)*1.9)**2.4) for u in np.linspace(0,1,14)]
            i=0
            while i<13:
                j=min(i+R.randint(2,5),13)
                if not (s>0 and 5<=i<=8 and 2<=k<=5) and R.rand()<.93:
                    for a,b in zip(pts[i:j],pts[i+1:j+1]):d=b-a;z=nz(np.cross(nz(np.cross(d,V3(0,0,1))),d));caixa(p,(a+b)/2,(.12,np.linalg.norm(d)*1.03,.42),'tinta' if k==7 else 'tabua',np.stack([nz(np.cross(d,z)),nz(d),z],1),.035,.012,meio=False)
                i=j
        for u in np.linspace(.12,.92,9):tubo(p,[o+M@V3(s*.1,-L+2*L*u,-.35),o+M@V3(s*(1.7*forma_(u)),-L+2*L*u,.8),o+M@V3(s*(2.05*forma_(u)),-L+2*L*u,2.6+R.uniform(0,.5))],[.13,.12,.08],'moldura','corte',seg=7,n=7)
    tubo(p,[o+M@V3(0,-L-.2,3.6),o+M@V3(0,-L+.3,.3),o+M@V3(0,0,-.45),o+M@V3(0,L,-.2)],.2,'moldura','corte',seg=9,n=16)
    for y,h in ((-2.0,6.2),(2.4,3.4)):
        tubo(p,[o+M@V3(0,y,-.2),o+M@V3(.05,y,h*.5),o+M@V3(.12,y+.1,h)],[.24,.2,.14],'galho','corte',seg=11,n=9);c=o+M@V3(.09,y+.05,h*.82);tubo(p,[c+M@V3(-2.0,0,.12),c+M@V3(2.0,0,-.2)],.1,'galho','corte',seg=8,n=5);corda(p,c,.24,.24,.05,3,M,seg=14)
        V=[];G=[]
        for j in range(10):
            for i in range(9):u,v=i/8-.5,j/9;V.append(c+M@V3(u*3.6*(1-.2*v),-.55*math.sin(v*3)-.10*math.sin(u*17+v*4),-.05-v*2.3*(1-.35*((i*7+3)%4)/3*(v>.6))));G.append([u*3.4,v*2.3,0])
        p.add(V,[[j*9+i,j*9+9+i,j*9+10+i,j*9+1+i] for j in range(9) for i in range(8) if (j,i) not in ((3,2),(3,3),(4,3),(6,6))],'vela',G)
    for _ in range(16):a=R.uniform(-5.5,5.5);cc.craca(p,o+M@V3(R.choice([-1,1])*1.75,a,R.uniform(.1,1.2)),(R.choice([-1,1]),0,.2),R.uniform(.12,.25))
    for _ in range(12):cc.alga(p,o+M@V3(R.choice([-1,1])*2.1*forma_(.4),R.uniform(-4,4),R.uniform(1.2,2.6)),R.uniform(.7,1.6),.15)
def pier():
    p=nova('pier')
    for i in range(22):
        if i in (9,15):continue
        caixa(p,(R.uniform(-.06,.06),-5.4+i*.5,1.25),(3.0*R.uniform(.92,1),.44,.14),'tabua',eul(R.uniform(-2,2),0,R.uniform(-3,3)),.035,.015)
    for y in (-5,-2.5,0,2.5,5):
        for s in (-1,1):h=R.uniform(1.9,2.5);tubo(p,[(s*1.35,y,-2.2),(s*1.35,y,0),(s*1.38,y,h)],[.2,.19,.17],'galho','corte',seg=10,n=7);corda(p,(s*1.36,y,1.45),.2,.2,.045,3,seg=13)
        tubo(p,[(-1.6,y,1.08),(1.6,y,1.08)],.12,'galho','corte',seg=8,n=4)
    for s in (-1,1):
        for y in (-5,-2.5,0,2.5):tubo(p,[(s*1.37,y,1.85),(s*1.4,y+1.25,1.5),(s*1.37,y+2.5,1.85)],.045,'corda',seg=6,n=9)
    gg.lanterna(p,(1.38,-5,2.95),.6);tubo(p,[(1.38,-5,2.2),(1.38,-5,2.95)],.05,'ferro',seg=5,n=2);gg.barril(p,(-.8,3.6,1.32),.32,.75,eul());caixa(p,(.6,3.9,1.62),(.6,.6,.6),'tabua',eul(0,0,14),.05)
def pinheiro(n,h):
    p=nova(n);tubo(p,[(0,0,-.2),(.08,.05,h*.45),(0,0,h*.92)],[.34,.24,.07],'casca','corte',seg=11,n=9,rug=.07)
    for a in range(5):q=a*1.257;tubo(p,[(math.cos(q)*.15,math.sin(q)*.15,.35),(math.cos(q)*.6,math.sin(q)*.6,.02)],[.15,.04],'casca',seg=6,n=4)
    for l in range(7):
        u=l/7;z=h*(.24+.70*u);r=(1-u)**.9*h*.30+.22;m=int(13-6*u)
        for i in range(m):
            a=2*np.pi*(i+(l%2)*.5)/m+R.uniform(-.08,.08);d=V3(math.cos(a),math.sin(a),0);rr=r*R.uniform(.88,1.1);A=V3(0,0,z+rr*.42);B=d*rr+V3(0,0,z-rr*.18);yd=nz(B-A);xd=nz(np.cross(yd,V3(0,0,1)));w=rr*.36;ln=np.linalg.norm(B-A)
            placa(p,[(-.12*w,0),(.12*w,0),(.8*w,.45*ln),(.95*w,.72*ln),(.45*w,.86*ln),(0,1.05*ln),(-.45*w,.86*ln),(-.95*w,.72*ln),(-.8*w,.45*ln)],.10,A,np.stack([xd,yd,np.cross(xd,yd)],1),'agulha',.03,curva=.35/w)
    for i in range(3):cogu(p,(R.uniform(-.6,.6),-.55+R.uniform(-.1,.1),0),.3)
def poste():
    p=nova('poste');tubo(p,[(0,0,-.2),(.04,0,1.6),(-.02,0,3.2)],[.16,.12,.10],'galho','corte',seg=9,n=7);tubo(p,[(0,0,2.95),(.5,0,3.1),(.85,0,2.95)],.06,'galho','corte',seg=7,n=5);lanterna(p,(.8,0,2.92),.75);corda(p,(0,0,2.9),.13,.13,.04,3,seg=12);tufo(p,(0,.1,0),.3,n=10,alt=.45);[pedra(p,(math.cos(a)*.3,math.sin(a)*.3,.08),(.18,.16,.13),'pedra',n=2,cortes=8) for a in (0,1.5,2.8,4.4)]
def miudos():
    p=nova('miudos') # ancora e caixas
    tubo(p,[(0,0,.2),(.3,0,2.4)],.12,'ferro',seg=9,n=4);anel(p,(.33,0,2.62),.24,.24,.07,'ferro',eul(90),16,6);tubo(p,[(-.35,0,2.0),(.95,0,2.15)],.09,'ferro',seg=8,n=3);tubo(p,[(-1.15,0,1.05),(-.75,0,.35),(0,0,.12),(.75,0,.4),(1.2,0,1.15)],[.05,.13,.16,.13,.05],'ferro',seg=9,n=14)
    for s in (-1,1):placa(p,[(-.22,0),(.22,0),(0,.42)],.09,(s*1.12,0,1.0),np.stack([V3(0,1,0),nz(V3(s*.5,0,1)),nz(np.cross(V3(0,1,0),nz(V3(s*.5,0,1))))],1),'ferro',.02)
    gg.barril(p,(1.6,1.1,0),.36,.85,eul());gg.barril(p,(2.2,.4,.3),.36,.85,eul(90,0,30));caixa(p,(-1.6,.9,.42),(.85,.85,.85),'tabua',eul(0,0,15),.05);caixa(p,(-1.3,1.0,1.1),(.6,.6,.6),'tabua',eul(0,0,40),.05);cc.coral(p,V3(.4,1.6,0),nz(V3(.1,0,1)),1.3);tufo(p,(-.6,1.6,0),.5,n=14,alt=.6)
def tudo():
    chao();rocha('rochaA',2.4,5);rocha('rochaB',1.3,4);casinha('casaA','tabua',0);casinha('casaB','azulm',.5);navio();pier();pinheiro('pinA',7.5);pinheiro('pinB',5.2);poste();miudos();return P
if __name__=='__main__':
    tudo();[print(n,p.tris()) for n,p in P.items()]
