# deuses esculpidos, no nivel do minotauro. Frente = -Y
from forma import *
from monstros import P,J,nova,elip,cap,esculpe,dobra,rebite,cinta,meandro
from mathutils.bvhtree import BVHTree
from mathutils import Vector
import cenario
def mecha(p,c,d,l,r,mat,cur=.25): # mecha ondulada de cabelo
    d=nz(d);x=nz(np.cross(d,R.normal(size=3)));c=np.array(c,float);tubo(p,[c-d*l*.08,c+d*l*.3+x*l*cur*.35,c+d*l*.65-x*l*cur*.35,c+d*l+x*l*cur*.2],[r*.7,r,r*.75,r*.05],mat,seg=6,n=9,rug=0,ach=.7,fecha=False)
def zeus():
    S_='pele_z';p=nova('zeus_corpo',(0,0,2.0));T=[elip((0,.02,2.60),(.66,.46,.60)),elip((0,.08,3.24),(.95,.54,.58)),elip((0,.02,2.06),(.58,.44,.34)),cap((-.55,.10,3.64),(.55,.10,3.64),.33),cap((0,.04,3.70),(0,-.10,4.05),.29,.25),elip((0,.30,3.45),(.70,.33,.46))]
    for s in (-1,1):
        T+=[elip((s*.37,-.37,3.27),(.41,.19,.29),eul(0,s*10,s*-12)),elip((s*.72,.22,3.02),(.28,.30,.56),eul(0,s*14)),elip((s*.93,.02,3.46),(.31,.33,.36)),cap((s*.10,-.34,3.68),(s*.55,-.22,3.73),.065)]
        T+=[elip((s*.15,-.41+.01*k,2.90-k*.23),(.14,.09,.10)) for k in range(4)]+[elip((s*(.49-.03*k),-.27+.04*k,2.84-k*.19),(.12,.10,.10),eul(0,s*30)) for k in range(4)]
    VF=esculpe(p,T,S_,.042,3,.003,4,11000);B=BVHTree.FromPolygons([tuple(v) for v in VF[0]],VF[1])
    n,k=120,26;V=[];G=[] # saia longa da toga
    for j in range(k):
        v=j/(k-1);z=2.24-1.98*v
        for i in range(n):a=2*np.pi*i/n;f=(math.sin(a*17+v*1.5)+.45*math.sin(a*31+1+v*3))*(.018+.060*v);rx=.66+.30*v**.8+f;ry=.53+.26*v**.8+f;V.append((math.cos(a)*rx,math.sin(a)*ry+.02,z-.05*math.sin(a*5)*v));G.append((a*3,v*3,0))
    F=[[j*n+i,(j+1)*n+i,(j+1)*n+(i+1)%n,j*n+(i+1)%n] for j in range(k-1) for i in range(n)];V=np.array(V);p.add(V,F,'toga',G);p.add(V*V3(.97,.97,1),[f[::-1] for f in F],'toga',G);dobra(p,np.vstack([V[(k-1)*n::4],V[(k-1)*n:(k-1)*n+1]]),.035,'ouro_m')
    for q in range(9): # faixa diagonal, dobras coladas no peito e nas costas
        o=(q-4)*.105
        for lado in (-1,1):
            C=[]
            for u in np.linspace(0,1,13):
                x=.60-1.16*u+o*.79;z=3.74-1.50*u-o*.61;h=B.ray_cast(Vector((x,lado*3,z)),Vector((0,-lado,0)),6)[0];C.append((x,(h[1] if h else lado*.18)+lado*(.045+.012*(q%2)),z))
            C=np.array(C);C[1:-1]=(C[:-2]+C[1:-1]*2+C[2:])/4;dobra(p,C,.075,'toga' if q not in(0,8) else 'ouro_m',ach=.7) if q not in(0,8) else dobra(p,C,.036,'ouro_m')
    for q in range(9):
        o=(q-4)*.105;C=[]
        for a in np.radians(np.linspace(-105,105,13)):
            c=V3(.60+o*.8,.05,3.42);w=V3(0,math.sin(a),math.cos(a));h=B.ray_cast(Vector(c+w*3),Vector(-w),6)[0];C.append((np.array(h) if h else c+w*.3)+w*(.045+.012*(q%2)))
        C=np.array(C);C[1:-1]=(C[:-2]+C[1:-1]*2+C[2:])/4;dobra(p,C,.036 if q in(0,8) else .075,'ouro_m' if q in(0,8) else 'toga',ach=1 if q in(0,8) else .7)
    torno(p,(.56,-.47,3.56),[(.001,.10),(.07,.08),(.11,.04),(.155,.03),(.165,-.03)],'ouro_m',eul(82,0,20),30)
    cinta(p,(0,.02,2.18),.665,.53,.17,'ouro_m',None,48,.05,0);cinta(p,(0,.02,2.18),.70,.565,.08,'azul_t',None,48,.05,0);torno(p,(0,-.58,2.18),[(.001,.09),(.17,.08),(.23,.03),(.25,-.04)],'ouro_m',eul(90),36);cenario.raio_(p,(0,-.70,2.18),.34,'luz_azul',.05)
    # cabeca
    p=nova('zeus_cabeca',(0,-.05,4.0));H=V3(0,-.14,4.44);L=[elip(H+V3(0,.03,.04),(.33,.37,.37)),elip(H+V3(0,-.15,-.20),(.22,.21,.19)),cap(H+V3(0,-.345,.07),H+V3(0,-.445,-.075),.040,.058),elip(H+V3(0,-.35,-.205),(.085,.035,.022)),elip(H+V3(0,-.352,-.245),(.075,.040,.026)),cap(H+V3(0,.08,-.2),H+V3(0,.10,-.5),.24,.27)]
    for s in (-1,1):L+=[elip(H+V3(s*.135,-.325,.105),(.135,.070,.042),eul(0,s*-16)),elip(H+V3(s*.185,-.24,-.085),(.080,.075,.085)),elip(H+V3(s*.042,-.415,-.072),(.034,.036,.028)),elip(H+V3(s*.335,.02,-.01),(.035,.07,.10))]
    VF=esculpe(p,L,S_,.018,2,0,3,6500);C=BVHTree.FromPolygons([tuple(v) for v in VF[0]],VF[1])
    for s in (-1,1):
        o=H+V3(s*.130,-.312,.045);o=o-V3(0,-.004,.012);bola(p,o,(.060,.042,.025),'luz_azul',eul(0,s*-12),2);dobra(p,[o+V3(-s*.074,-.030,-.006),o+V3(0,-.050,.026),o+V3(s*.076,-.014,.022)],.022,S_);dobra(p,[o+V3(-.066,-.018,-.008),o+V3(0,-.040,-.034),o+V3(.068,-.012,-.006)],.010,S_)
        for i in range(16):u=i/15;mecha(p,H+V3(s*(.035+.20*u),-.400+.10*u*u,.078+.095*u-.03*u*u),V3(s*1,-.22,.55-.5*u),.15,.034,'cabelo_z',.12) # sobrancelha
        for i in range(12):u=i/11;mecha(p,H+V3(s*(.01+.03*u),-.385,-.165-.012*u),V3(s*(.9-.3*u),-.18,-.30-.7*u),.23,.028,'cabelo_z',.2) # bigode
    for i in range(150): # barba cheia e ondulada
        a=R.uniform(-1.25,1.25);u=R.uniform(0,1);c=H+V3(math.sin(a)*(.255-.04*u),-.10-math.cos(a)*(.25-.02*u),-.10-.22*u)
        if abs(a)<.45 and u<.72:continue
        mecha(p,c,V3(math.sin(a)*.32,-.38*math.cos(a),-1),R.uniform(.34,.52)*(1.25-.35*abs(a)),.040,'cabelo_z',.24)
    for i in range(46):x=R.uniform(-.13,.13);mecha(p,H+V3(x,-.35-.02*R.rand(),-.29-.08*R.rand()),V3(x*1.2,-.30,-1),R.uniform(.42,.66),.042,'cabelo_z',.24)
    V_,F_=ico(4);W_=V_*V3(.355,.395,.395)+H+V3(0,.045,.045);ok=[v[2]>.62 or (v[1]>.05 and v[2]>-.75) or (v[2]>.25 and v[1]>-.55) for v in V_];p.add(W_,[f for f in F_ if all(ok[k] for k in f)],'cabelo_z',V_)
    for i in range(430):
        d=nz(R.normal(size=3))
        if d[2]<-.55 or (d[2]<.58 and d[1]<-.05) or (d[2]<.70 and d[1]<-.62):continue
        c=H+V3(0,.045,.045)+d*V3(.345,.385,.385);g=V3(d[0]*.35,.95,-.25) if d[2]>.45 else V3(d[0]*.30,.22,-1.);g=nz(g-d*np.dot(g,d));mecha(p,c,g+d*.10-V3(0,0,.10),R.uniform(.24,.36) if d[2]>.45 else R.uniform(.36,.62),.050,'cabelo_z',.16)
    anel(p,H+V3(0,.03,.215),.345,.395,.022,'ouro_m',eul(-10),44,8)
    for s in (-1,1): # louros de ouro
        for i in range(11):
            a=.18+i*.245;c=H+V3(s*math.sin(a)*.352,.03-math.cos(a)*.405,.215+.07*-math.cos(a)*-1*.0+.045*math.cos(a)*-1);t=V3(s*math.cos(a),math.sin(a),0)
            for up in (1,-.35):d=nz(-t*s*s*.75+V3(s*math.sin(a)*.25,-math.cos(a)*.25,up));tubo(p,[c,c+d*.075,c+d*.17],[.010,.040,.003],'ouro_m',seg=6,n=6,rug=0,ach=.35)
    def br(s,l,B_,C_):
        p=nova('zeus_braco'+l,(s*.93,.05,3.46));A=V3(s*.98,.05,3.46);B,C=B_,C_;d=nz(C-B);L=[elip(A+V3(s*.05,0,.02),(.35,.35,.37)),cap(A,B,.235,.185),elip((A+B)/2+V3(0,-.12,.03),(.175,.165,.29),base(B-A)),elip((A+B)/2+V3(s*.03,.12,.02),(.17,.16,.31),base(B-A)),cap(B,C,.20,.12),elip(B+(C-B)*.28,(.185,.185,.29),base(C-B))];M=base(d,(0,-1,.2));h=C+d*.18;L.append(elip(h,(.145,.10,.17),M));esculpe(p,L,S_,.035,3,.002,4,6500);return p,B,C,d,M,h
    def dedos(p,h,d,M,s):
        for k in range(4):q=h+M@V3((k-1.5)*.076,0,.10);x=M@V3(0,-1,0);tubo(p,[q,q+d*.13+x*.02,q+d*.15+x*.14,q+d*.04+x*.19],[.048,.047,.043,.030],S_,seg=9,n=11,rug=0)
        q=h+M@V3(-s*.13,-.02,0);tubo(p,[q,q+d*.07+M@V3(-s*.04,-.10,0),q+d*.09+M@V3(.03,-.18,0)],[.053,.049,.031],S_,seg=9,n=8,rug=0)
    def pulso(p,B,C):
        M=base(C-B);c=B+(C-B)*.72;torno(p,c,[(.17,-.20),(.205,-.20),(.21,-.15),(.185,.12),(.195,.16),(.18,.19),(.14,.18)],'ouro_m',M,36);[anel(p,c+M@V3(0,0,z),r,r,.022,'azul_t',M,36,6) for z,r in ((-.10,.206),(.08,.19))];cenario.raio_(p,c+V3(0,-.21,-.01),.20,'luz_azul',.03)
    p,B,C,d,M,h=br(-1,'D',V3(-1.62,-.02,3.62),V3(-1.56,-.32,4.42));dedos(p,h,d,M,-1);pulso(p,B,C) # braco erguido com o raio
    e=nz(V3(.62,-.42,.30));g=h+M@V3(0,-.12,.03);x=nz(np.cross(e,V3(0,-1,.2)));z_=[(-1.55,0),(-1.05,.20),(-.98,-.10),(-.45,.14),(-.38,-.10),(.0,.0),(.38,.10),(.45,-.14),(.98,.10),(1.05,-.20),(1.55,0)]
    W=[g+e*a+x*b for a,b in z_];K=np.array([.004,.07,.085,.095,.10,.10,.10,.095,.085,.07,.004])
    for i in range(10):tubo(p,[W[i],W[i+1]],[K[i],K[i+1]],'luz_raio',seg=6,n=2,rug=0)
    [bola(p,W[i],(K[i],)*3,'luz_raio',n=1) for i in range(1,10)]
    for i in range(16): # faiscas
        c=W[R.randint(1,10)];q=[c]
        for _ in range(4):q.append(q[-1]+nz(R.normal(size=3))*R.uniform(.10,.22))
        for i in range(4):tubo(p,[q[i],q[i+1]],[.018-.004*i,.014-.004*i],'luz_azul',seg=4,n=2,rug=0)
    p,B,C,d,M,h=br(1,'E',V3(1.36,.0,2.70),V3(1.28,-.52,2.40));pulso(p,B,C) # mao aberta
    for k in range(4):q=h+M@V3((k-1.5)*.078,0,.10);v=d+M@V3((k-1.5)*.22,-.10-.03*k,0);tubo(p,[q,q+v*.15,q+v*.27+M@V3(0,-.03,0),q+v*.35+M@V3(0,-.08,0)],[.047,.044,.038,.024],S_,seg=9,n=10,rug=0)
    q=h+M@V3(-.12,-.02,-.03);tubo(p,[q,q+d*.10+M@V3(-.09,-.06,0),q+d*.21+M@V3(-.12,-.12,0)],[.052,.046,.026],S_,seg=9,n=8,rug=0)
    p=nova('zeus_pes',(0,0,0))
    for s in (-1,1):
        C=V3(s*.36,-.10+.12*s,.30);esculpe(p,[cap(C+V3(0,.02,.7),C,.17,.115),elip(C+V3(s*.02,-.17,-.16),(.145,.30,.10)),elip(C+V3(0,.04,-.10),(.12,.13,.16))]+[elip(C+V3(s*.02+(q-2)*.060,-.45+abs(q-2+s)*.02,-.20),(.034,.065,.045)) for q in range(5)],S_,.028,2,0,3,2200);caixa(p,C+V3(s*.02,-.17,-.285),(.35,.70,.06),'ouro_m',None,.03,0)
        for y in (-.32,-.18,-.04):tubo(p,[C+V3(-.15,y,-.25),C+V3(s*.02,y-.02,-.035+.18*(y+.17)),C+V3(.18,y,-.25)],.026,'ouro_m',seg=7,n=11,rug=0)
    L=[elip((math.cos(a)*r,math.sin(a)*r*.85,-.20+R.uniform(-.08,.06)),(k,k,k*.62)) for a,r,k in [(i*.63,R.uniform(.75,1.05),R.uniform(.38,.56)) for i in range(10)]]+[elip((0,0,-.18),(1.1,.95,.22))];esculpe(p,L,'nuvem',.06,5,.012,2,4200)
