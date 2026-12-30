# monstros do Olimpo, esculpidos: volumes fundidos (remesh), musculos, pelo, couro, bronze e marmore. Frente = -Y
from forma import *
import bpy
P={};J={}
def nova(n,j=(0,0,0)): P[n]=Peca(n);J[n]=np.array(j,float);return P[n]
def elip(c,s,M=None): return ('e',np.array(c,float),np.array(s,float),np.eye(3) if M is None else M)
def cap(a,b,ra,rb=None,m=None): return ('c',np.array(a,float),np.array(b,float),ra,ra if rb is None else rb,m)
def esculpe(p,L,mat,vox=.045,lisa=6,ruga=.012,esc=2.2,alvo=9000): # funde os volumes numa pele so
    t=Peca('t')
    for q in L:
        if q[0]=='e':V,F=ico(3);t.add((V*q[2])@q[3].T+q[1],F,mat,V)
        else:
            a,b,ra,rb,m=q[1:];pts=[a,b] if m is None else [a,np.array(m,float),b];tubo(t,pts,[ra,(ra+rb)/2*1.0,rb],mat,seg=16,n=10,rug=0,bisel=.0001)
            for c,r in ((a,ra),(b,rb)):V,F=ico(2);t.add(V*r+c,F,mat,V)
    me=bpy.data.meshes.new('t');me.from_pydata(np.vstack(t.V).tolist(),[],t.F);me.update();o=bpy.data.objects.new('t',me);bpy.context.collection.objects.link(o)
    m=o.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=vox;m=o.modifiers.new('s','SMOOTH');m.factor=.6;m.iterations=lisa
    if ruga:tx=bpy.data.textures.new('n','CLOUDS');tx.noise_scale=1/esc;tx.noise_depth=4;m=o.modifiers.new('d','DISPLACE');m.texture=tx;m.strength=ruga*4;m.mid_level=.5;m.texture_coords='GLOBAL'
    m=o.modifiers.new('k','DECIMATE');bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();n=sum(len(f.vertices)-2 for f in o.evaluated_get(dg).data.polygons);m.ratio=min(1,alvo/max(n,1));bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg).to_mesh();V=np.array([v.co[:] for v in e.vertices]);F=[list(f.vertices) for f in e.polygons];p.add(V,F,mat,V,(.5,.5,.5));bpy.data.objects.remove(o);return V,F
def pelo(p,pts,dirs,l,r,mat,n=5,var=.35): # tufos
    for c,d in zip(pts,dirs):
        d=nz(np.array(d,float)+R.normal(size=3)*var*.5);h=l*R.uniform(.65,1.25);g=V3(0,0,-.35*h);c=np.array(c,float);tubo(p,[c-d*h*.12,c+d*h*.5+g*.25,c+d*h*.95+g],[r*.55,r,r*.05],mat,seg=5,n=n,rug=0,ach=.5,fecha=False)
def lados(f):
    for s in (-1,1):f(s,'E' if s>0 else 'D')
def rebite(p,c,r,mat='bronze'):bola(p,c,(r,r,r),mat,n=1)
def meandro(p,c,rx,ry,z,n,h,mat='ouro'): # faixa grega
    for i in range(n):
        a=2*np.pi*i/n;w=2*np.pi*rx/n;M=eul(0,0,math.degrees(a)+90);o=np.array([math.cos(a)*rx,math.sin(a)*ry,z])+np.array(c,float);[caixa(p,o+M@V3(x*w,-.012,y*h),(sx*w,.03,sy*h),mat,M,.008,0,meio=False) for x,y,sx,sy in ((0,.42,.98,.16),(-.36,0,.17,.95),(.02,-.30,.60,.16),(.24,-.05,.17,.52),(.06,.12,.40,.15))]
def cinto_couro(p,c,rx,ry,h,mat='couro',M=None):
    cinta(p,c,rx,ry,h,mat,M,seg=40,esp=.045,pregos=0)
def minotauro():
    p=nova('mino_corpo',(0,0,2.0));T=[elip((0,.02,2.55),(.74,.54,.62)),elip((0,.10,3.28),(1.02,.62,.62)),elip((0,.02,2.02),(.62,.48,.36)),cap((-.55,.12,3.72),(.55,.12,3.72),.42),elip((0,.36,3.55),(.80,.42,.52)),cap((0,-.02,3.70),(0,-.42,3.98),.50,.40)]
    for s in (-1,1):
        T+=[elip((s*.40,-.40,3.26),(.44,.26,.34),eul(0,s*12,s*-12)),elip((s*.78,.26,3.05),(.34,.36,.62),eul(0,s*14)),elip((s*.98,.02,3.52),(.36,.38,.40))]
        T+=[elip((s*.17,-.47,2.92-k*.25),(.165,.13,.125)) for k in range(4)]+[elip((s*(.52-.03*k),-.32+.05*k,2.86-k*.20),(.14,.13,.13),eul(0,s*30)) for k in range(4)]
    esculpe(p,T,'pele_touro',.05,4,.010,3.,11000)
    C=[];D=[]
    for i in range(330): # juba nos ombros, costas e peito
        a=R.uniform(-2.7,2.7);z=R.uniform(0,1);r=.52+.40*z;c=V3(math.sin(a)*(.50+.52*z),-math.cos(a)*(.44+.10*z)+.10,4.02-z*.60)
        if abs(a)<.75 and z>.75:continue
        C.append(c);D.append((math.sin(a)*.8,-math.cos(a)*.7,-.9))
    pelo(p,C,D,.40,.062,'pelo_escuro')
    for k in range(46):a=R.uniform(-.5,.5);z=R.uniform(3.05,3.5);pelo(p,[(a*.55,-.60-.05*(3.4-abs(z-3.3)-3.3),z)],[(a*.4,-.5,-1)],.24,.04,'pelo_escuro')
    # cinto, saiote de couro e placas
    cinto_couro(p,(0,.0,2.16),.70,.57,.24);cinta(p,(0,0,2.29),.70,.57,.045,'bronze',None,40,.055,0);cinta(p,(0,0,2.03),.70,.57,.045,'bronze',None,40,.055,0);[rebite(p,(math.cos(a)*.755,math.sin(a)*.625,2.16),.035) for a in np.arange(22)*2*np.pi/22]
    torno(p,(0,-.62,2.16),[(.001,.13),(.10,.12),(.13,.06),(.21,.06),(.25,.02),(.25,-.04)],'ouro',eul(90),30);[tubo(p,[(s*.05,-.76,2.18),(s*.12,-.77,2.22),(s*.15,-.76,2.31)],[.022,.02,.004],'bronze',seg=6,n=7,fecha=False) for s in (-1,1)];bola(p,(0,-.76,2.14),(.05,.03,.07),'bronze')
    for i in range(17):
        a=2*np.pi*(i+.5)/17;d=V3(math.cos(a)*.72,math.sin(a)*.60,0);M=eul(0,0,math.degrees(math.atan2(d[1],d[0]))+90)@eul(-14+R.uniform(-4,4),R.uniform(-3,3));caixa(p,d+V3(0,0,1.70)+M@V3(0,0,0),(.22,.045,.66),'couro',M,.018,.006);caixa(p,d+V3(0,0,1.72)+M@V3(0,-.03,-.24),(.18,.03,.12),'bronze',M,.012,meio=False);[rebite(p,d+V3(0,0,1.70)+M@V3(0,-.03,q),.022) for q in (.02,.16)]
    tubo(p,[(.62,.42,3.72),(.30,-.56,3.30),(-.25,-.60,2.72),(-.62,-.30,2.30)],[.075,.075,.075,.075],'couro',seg=8,n=24,ach=.35,rug=0);[rebite(p,suave([(.62,.42,3.72),(.30,-.60,3.30),(-.25,-.64,2.72),(-.62,-.34,2.30)],9)[k],.03) for k in range(2,8)]
    # cabeca
    p=nova('mino_cabeca',(0,-.30,3.92));H=V3(0,-.72,4.12);L=[elip(H,(.40,.46,.40)),cap(H+V3(0,-.18,-.04),H+V3(0,-.62,-.26),.32,.255),elip(H+V3(0,-.72,-.30),(.285,.17,.20)),elip(H+V3(0,-.42,-.42),(.20,.34,.12)),cap(H+V3(0,.30,-.05),H+V3(0,.05,-.10),.42,.36),elip(H+V3(0,-.20,.18),(.20,.30,.14))]
    for s in (-1,1):L+=[elip(H+V3(s*.22,-.34,.15),(.17,.13,.075),eul(0,s*18,s*-15)),elip(H+V3(s*.29,-.14,-.12),(.15,.24,.19)),elip(H+V3(s*.15,-.80,-.24),(.10,.085,.085))]
    esculpe(p,L,'pele_touro',.028,4,.007,5.,8500)
    for s in (-1,1):
        o=H+V3(s*.235,-.365,.045);bola(p,o,(.082,.062,.062),'olho_brasa',n=2);bola(p,o+V3(s*.004,-.055,0),(.020,.014,.046),'preto',n=1);tubo(p,[o+V3(-s*.10,-.055,-.005),o+V3(-s*.02,-.075,.065),o+V3(s*.10,-.02,.06)],[.018,.034,.016],'pele_touro',seg=7,n=9);tubo(p,[o+V3(-s*.09,-.05,-.03),o+V3(0,-.058,-.062),o+V3(s*.09,-.01,-.02)],[.012,.022,.012],'pele_touro',seg=6,n=8)
        bola(p,H+V3(s*.155,-.872,-.235),(.045,.025,.052),'preto',eul(0,s*25,s*20),2);anel(p,H+V3(s*.155,-.868,-.235),.055,.062,.020,'pele_touro',eul(80,0,s*25),16,6)
        e=[H+V3(s*.36,.02,.10),H+V3(s*.62,.05,.10),H+V3(s*.88,-.02,-.02)];tubo(p,e,[.07,.145,.012],'pele_touro',seg=10,n=11,ach=.42);tubo(p,[q+V3(0,-.035,0) for q in e],[.03,.095,.006],'carne',seg=8,n=10,ach=.3)
        h=[H+V3(s*.26,.02,.30),H+V3(s*.72,.05,.42),H+V3(s*1.12,-.12,.62),H+V3(s*1.20,-.42,1.02),H+V3(s*1.06,-.60,1.34)];C=suave(h,40);rr=[.185*(1-u)**.75*(1+.045*math.sin(u*105)*(u<.6))+.008 for u in np.linspace(0,1,40)];tubo(p,C,rr,'chifre',seg=16,n=40,rug=.012,anel=False);anel(p,C[3],.185,.185,.035,'bronze',base(C[4]-C[2]),22,7);anel(p,C[7],.175,.175,.022,'ouro',base(C[8]-C[6]),22,6)
        [espinho_(p,H+V3(s*(.05+.055*k),-.80+.05*k,-.40),(0,-.1,1 if k%2 else -1),.09,.02) for k in range(3)]
    C=[];D=[]
    for i in range(150):a=R.uniform(-1.,1.);b=R.uniform(0,1);C.append(H+V3(a*.26,-.26+b*.62,.36+.05*math.cos(a*2)-b*.06));D.append((a*.7,-.75+b*1.5,.35))
    pelo(p,C,D,.26,.042,'pelo_escuro')
    for i in range(70):a=R.uniform(-1,1);b=R.uniform(0,1);C=H+V3(a*.16,-.52+b*.42,-.50);pelo(p,[C],[(a*.4,-.25,-1)],.32,.036,'pelo_escuro')
    anel(p,H+V3(0,-.90,-.40),.115,.13,.024,'ouro',eul(78),26,8)
    def br(s,l):
        p=nova('mino_braco'+l,(s*.95,.05,3.50));A,B,C=V3(s*1.02,.05,3.50),V3(s*1.42,.16,2.66),V3(s*1.46,-.44,2.10);L=[elip(A+V3(s*.08,0,.04),(.40,.40,.42)),cap(A,B,.27,.22),elip((A+B)/2+V3(s*.02,-.14,.03),(.20,.19,.32),base(B-A)),elip((A+B)/2+V3(s*.04,.15,.02),(.19,.18,.34),base(B-A)),cap(B,C,.235,.14),elip(B+(C-B)*.28+V3(s*.05,0,.03),(.21,.21,.32),base(C-B))]
        d=nz(C-B);M=base(d,(0,0,1));h=C+d*.20;L+=[elip(h,(.17,.12,.19),M)];esculpe(p,L,'pele_touro',.04,4,.009,3.5,6500)
        for k in range(4):q=h+M@V3((k-1.5)*.088,0,.12);x=M@V3(0,-1,0)*1.0;tubo(p,[q,q+d*.15+x*.02,q+d*.17+x*.16,q+d*.04+x*.21],[.056,.055,.05,.034],'pele_touro',seg=9,n=11);bola(p,q+d*.03+x*.225,(.03,.02,.035),'chifre',n=1)
        q=h+M@V3(-s*.15,-.02,.0);tubo(p,[q,q+d*.08+M@V3(-s*.05,-.10,0),q+d*.10+M@V3(.02,-.20,0)],[.062,.058,.036],'pele_touro',seg=9,n=8)
        M2=base(C-B);c=B+(C-B)*.70;torno(p,c,[(.205,-.22),(.225,-.24),(.235,-.20),(.19,.16),(.20,.20),(.185,.22),(.16,.20)],'bronze',M2,26);[anel(p,c+M2@V3(0,0,z),r,r,.016,'ouro',M2,24,6) for z,r in ((-.17,.232),(.13,.198))];[rebite(p,c+M2@V3(math.cos(a)*.215,math.sin(a)*.215,-.03),.024,'ouro') for a in np.arange(8)*np.pi/4]
        C2=[];D2=[]
        for i in range(60):a=R.uniform(0,6.28);u=R.uniform(.02,.42);q=B+(C-B)*u+M2@V3(math.cos(a)*.21,math.sin(a)*.21,0);C2.append(q);D2.append(nz(q-(B+(C-B)*u))*.6+d)
        pelo(p,C2,D2,.17,.030,'pelo_escuro')
        if s<0: # ombreira de bronze em camadas e machado duplo
            for k in range(4):
                e=1-.02*k;V,F=ico(3);W=V*V3(.50+.02*k,.50+.02*k,.46);z=.16-.20*k;ok=[(v[2]>z/.46 and v[2]<(z+.34)/.46 and v[0]*s>-.55) for v in V];W=W@eul(0,-s*28).T+A+V3(s*.07,0,-.02);f=[q for q in F if all(ok[i] for i in q)];p.add(W,f,'bronze',V);p.add(W*1.0-V*.02,[q[::-1] for q in f],'bronze',V)
            torno(p,A+eul(0,-s*28)@V3(0,0,.46)+V3(s*.05,0,0),[(.001,.13),(.05,.10),(.09,.03),(.14,.01),(.15,-.03)],'ouro',eul(0,-s*28),20)
        return h,d,M
    m={};lados(lambda s,l:m.__setitem__(l,br(s,l)));h,d,M=m['D'];p=P['mino_bracoD'] # labrys
    e=nz(V3(-.10,-.55,.83));g=h+M@V3(0,-.13,.02);a,b=g-e*1.25,g+e*1.75;tubo(p,[a,g,b],[.052,.056,.05],'madeira_real',seg=12,n=14,rug=.02);[anel(p,g+e*q,.066,.066,.018,'couro',base(e),14,5) for q in np.arange(-.28,.30,.055)];torno(p,a,[(.001,-.10),(.05,-.08),(.085,0),(.06,.06)],'bronze',base(e),16)
    c=g+e*1.42;x=nz(np.cross(e,V3(1,.25,0)));y=np.cross(e,x)
    for s in (-1,1):
        O=[(.05,-.16),(.22,-.13),(.46,-.42),(.60,-.50),(.72,-.26),(.77,0),(.72,.26),(.60,.50),(.46,.42),(.22,.13),(.05,.16)];n=len(O);V=[];G=[]
        for q,t in ((1.,0),(.86,.055),(.70,.062)):
            for sg in (-1,1):
                for (u,v) in O:ce=V3(.34,0,0);uu=ce[0]+(u-ce[0])*q;vv=v*q;V.append(c+x*s*uu+e*vv+y*sg*t);G.append((uu*3,vv*3,sg))
        F=[]
        for k in range(2):
            for sg in range(2):
                A0=(k*2+sg)*n;B0=((k+1)*2+sg)*n
                for i in range(n):f=[A0+i,A0+(i+1)%n,B0+(i+1)%n,B0+i];F.append(f if (sg==1)==(s>0) else f[::-1])
        for sg in range(2):f=[(4+sg)*n+i for i in range(n)];F.append(f if (sg==1)==(s>0) else f[::-1])
        p.add(V,F,['aco']*(n*2)+['bronze']*(len(F)-n*2),G)
        for sg in (-1,1):q=c+x*s*.33+y*sg*.066;anel(p,q,.10,.10,.016,'ouro',np.stack([x,e,y],1),18,5);rebite(p,q,.045,'ouro')
    torno(p,c,[(.075,-.22),(.10,-.20),(.10,.20),(.075,.22)],'bronze',base(e),16);torno(p,c+e*.22,[(.075,0),(.05,.10),(.001,.30)],'aco',base(e),12)
    def pe(s,l):
        p=nova('mino_perna'+l,(s*.36,0,1.95));A,B,C,D=V3(s*.36,.02,1.92),V3(s*.52,-.30,1.18),V3(s*.54,.24,.66),V3(s*.56,-.02,.20);L=[elip(A+V3(s*.04,.02,-.12),(.36,.40,.46)),cap(A,B,.33,.21),elip(A+(B-A)*.45+V3(s*.05,-.10,0),(.24,.22,.34)),cap(B,C,.20,.115),elip(B+(C-B)*.35+V3(0,.10,0),(.16,.18,.24)),cap(C,D,.105,.115),elip(B+V3(0,-.05,0),(.17,.17,.18)),elip(C,(.115,.14,.13))];esculpe(p,L,'pele_touro',.04,3,.008,3.5,5000)
        for k in (-1,1):torno(p,D+V3(k*.085,-.06,-.20),[(.001,.02),(.12,0),(.135,.03),(.105,.20),(.08,.24),(.001,.24)],'casco',np.diag([.85,1.35,1]),16)
        C2=[];D2=[]
        for i in range(150):
            u=R.uniform(0,1);a=R.uniform(0,6.28);t=u*2;q,w,r=(A,B,.30-.09*t) if t<1 else (B,C,.21-.08*(t-1));f=t%1;o=q+(w-q)*f;n=V3(math.cos(a),math.sin(a),0);C2.append(o+n*r);D2.append(n*.5+nz(w-q)*1.0)
        for i in range(46):a=R.uniform(0,6.28);n=V3(math.cos(a),math.sin(a),0);C2.append(D+V3(0,0,.06)+n*.10);D2.append(n*.9+V3(0,0,-.9))
        pelo(p,C2,D2,.23,.040,'pelo_escuro')
    lados(pe)
def espinho_(p,c,d,h,r):c=np.array(c,float);d=nz(d);tubo(p,[c-d*h*.2,c+d*h*.5,c+d*h],[r,r*.8,.002],'dente',seg=6,n=4,rug=0)
from mathutils.bvhtree import BVHTree
from mathutils import Vector
def pena(p,o,d,nor,l,w,mat,curva=.10,n=6): # pena com haste e ponta redonda
    d=nz(d);x=np.cross(d,nor);x=nz(x);nor=np.cross(x,d);V=[];G=[]
    for i in range(n):
        u=i/(n-1);ww=w*(.45+.55*min(u*3,1))*(1 if u<.6 else math.sqrt(max(1-((u-.6)/.4)**2,.004)));c=np.array(o,float)+d*l*u-nor*l*curva*u*u
        for k,z in ((-1,-.16),(0,.12),(1,-.16)):V.append(c+x*ww*k+nor*w*z-d*abs(k)*w*.35);G.append((k*w*6,u*l*4,0))
    V=np.array(V);p.add(V,[[i*3+j,i*3+j+1,(i+1)*3+j+1,(i+1)*3+j] for i in range(n-1) for j in range(2)],mat,G);p.add(V-nor*.006,[[(i+1)*3+j,(i+1)*3+j+1,i*3+j+1,i*3+j] for i in range(n-1) for j in range(2)],mat,G)
def penugem(p,VF,eixo,linhas,passo,l,w,mat,lev=.18,ok=None): # veste a pele esculpida com penas, de baixo para cima
    T=BVHTree.FromPolygons([tuple(v) for v in VF[0]],VF[1]);E=np.array(eixo,float);C=suave(E,60)
    for k in range(linhas):
        u=k/(linhas-1);q=C[int(u*59)];t=nz(C[min(int(u*59)+1,59)]-C[max(int(u*59)-1,0)]);M=base(t);h=T.ray_cast(Vector(q+M[:,0]*2),Vector(-M[:,0]),4)[0];r=np.linalg.norm(np.array(h)-q) if h else .3;n=max(7,int(6.28*r/passo))
        for i in range(n):
            a=6.2832*(i+(k%2)*.5)/n;d=M[:,0]*math.cos(a)+M[:,1]*math.sin(a);hh,no,_,_=T.ray_cast(Vector(q+d*2.2),Vector(-d),4)
            if hh is None:continue
            hh=np.array(hh);no=np.array(no)
            if np.dot(no,d)<0:no=-no
            if ok and not ok(hh):continue
            g=-t-no*np.dot(-t,no);g=nz(g);mt=mat(hh,u) if callable(mat) else mat;ll=l(hh,u) if callable(l) else l;pena(p,hh+no*.012-g*ll*.25,g+no*lev,no,ll*R.uniform(.88,1.12),w*(ll/.3)**.5,mt,.10)
def booleana(p,A,B,mat,op='DIFFERENCE'):
    O=[]
    for V,F in (A,B):
        me=bpy.data.meshes.new('b');me.from_pydata([tuple(map(float,v)) for v in V],[],F);me.update();o=bpy.data.objects.new('b',me);bpy.context.collection.objects.link(o);O.append(o)
        import bmesh;b=bmesh.new();b.from_mesh(me);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(me);b.free()
    m=O[0].modifiers.new('b','BOOLEAN');m.operation=op;m.object=O[1];m.solver='EXACT';bpy.context.view_layer.update();e=O[0].evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();V=np.array([v.co[:] for v in e.vertices]);F=[list(t.vertices) for t in e.loop_triangles];p.add(V,F,mat,V,(.5,.5,.5));[bpy.data.objects.remove(o) for o in O]
def dobra(p,C,r,mat,**k): tubo(p,C,r,mat,seg=8,n=16,rug=0,**k)
def lamina(p,c,M,perfis,mat,seg=40): # placas curvas sobrepostas (ombreira)
    for q in perfis:torno(p,c,q,mat,M,seg)
def estatua():
    MT='rachado';p=nova('est_corpo',(0,0,2.0));T=[elip((0,.02,2.60),(.70,.48,.60)),elip((0,.08,3.24),(.98,.56,.60)),elip((0,.02,2.06),(.58,.44,.34)),cap((-.55,.10,3.66),(.55,.10,3.66),.34),cap((0,.04,3.70),(0,-.10,4.05),.33,.29),elip((0,.30,3.45),(.72,.34,.48))]
    for s in (-1,1):
        T+=[elip((s*.37,-.38,3.28),(.42,.20,.31),eul(0,s*10,s*-12)),elip((s*.74,.22,3.02),(.30,.32,.58),eul(0,s*14)),elip((s*.95,.02,3.48),(.33,.35,.38)),cap((s*.10,-.36,3.70),(s*.55,-.24,3.74),.075)]
        T+=[elip((s*.155,-.42+.01*k,2.90-k*.23),(.145,.10,.105)) for k in range(4)]+[elip((s*(.50-.03*k),-.28+.04*k,2.84-k*.19),(.13,.11,.11),eul(0,s*30)) for k in range(4)]
    esculpe(p,T,MT,.042,3,0,3,13000)
    cinta(p,(0,.02,2.10),.665,.525,.20,'bronze_m',None,48,.045,0);[cinta(p,(0,.02,z),.675,.535,.035,'ouro_m',None,48,.055,0) for z in (2.21,1.99)];meandro(p,(0,.02,0),.725,.585,2.10,22,.12,'ouro_m')
    torno(p,(0,-.57,2.10),[(.001,.10),(.10,.09),(.13,.05),(.19,.05),(.215,.02),(.21,-.05)],'ouro_m',eul(90),36)
    for l,(z,h,n,r) in enumerate(((1.68,.74,17,.63),(1.76,.52,16,.70))): # saiote pteruges de pedra
        for i in range(n):
            a=2*np.pi*(i+l*.5)/n;d=V3(math.cos(a)*r,math.sin(a)*(r-.13),0);M=eul(0,0,math.degrees(math.atan2(d[1],d[0]))+90)@eul(-13+R.uniform(-3,3),R.uniform(-2,2));caixa(p,d+V3(0,0,z),(.215,.06,h),'marmore_l' if l else MT,M,.024,.004)
            caixa(p,d+V3(0,0,z)+M@V3(0,-.02,-h*.36),(.16,.05,.085),'bronze_m',M,.015,meio=False);rebite(p,d+V3(0,0,z)+M@V3(0,-.045,-h*.36),.026,'ouro_m');rebite(p,d+V3(0,0,z)+M@V3(0,-.035,-h*.06),.02,'bronze_m')
    nx,ny=44,20;V=[];G=[] # manto pesado com dobras
    for j in range(ny):
        v=j/(ny-1)
        for i in range(nx):u=i/(nx-1)-.5;w=.86+.38*v;a=u*2.6;f=.075*math.sin(u*40+math.sin(v*3)*1.2)*(.25+.9*v);V.append((math.sin(a)*(w+f*.3),.28+math.cos(a)*(.28+.30*v)+f,3.74-3.05*v-.10*math.cos(a*1.2)-(.30*R.rand()**2 if j==ny-1 else 0)));G.append((u*3,v*3,0))
    F=[[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i] for j in range(ny-1) for i in range(nx-1) if not(j>14 and i in(9,10,30,31) and j>14+i%2)];V=np.array(V);p.add(V,F,'manto',G);p.add(V-V3(0,.03,0),[f[::-1] for f in F],'manto',G)
    for s in (-1,1):torno(p,(s*.60,-.24,3.66),[(.001,.07),(.07,.06),(.11,.03),(.15,.03),(.16,-.02)],'ouro_m',eul(78,0,s*18),26)
    # cabeca: rosto de pedra barbudo dentro do elmo
    p=nova('est_cabeca',(0,-.05,4.0));H=V3(0,-.14,4.42);L=[elip(H+V3(0,.02,.02),(.31,.34,.36)),elip(H+V3(0,-.16,-.20),(.21,.20,.18)),cap(H+V3(0,-.33,.06),H+V3(0,-.40,-.09),.045,.062),elip(H+V3(0,-.33,-.215),(.10,.05,.028)),elip(H+V3(0,-.335,-.265),(.085,.05,.030))]
    for s in (-1,1):L+=[elip(H+V3(s*.13,-.30,.10),(.12,.05,.04),eul(0,s*14)),elip(H+V3(s*.17,-.25,-.07),(.09,.08,.07)),elip(H+V3(s*.045,-.375,-.085),(.035,.035,.03))]
    esculpe(p,L,MT,.020,2,0,3,5000)
    for s in (-1,1):bola(p,H+V3(s*.125,-.295,.035),(.058,.045,.030),'luz_azul',eul(0,s*10),2)
    pf=[(.40,.02),(.36,.20),(.26,.35),(.10,.435),(-.05,.45),(-.22,.44),(-.36,.45),(-.50,.50)] # elmo corintio: contorno liso cortado
    def tor(d,f=1.):
        A=[(max(r*f,.02),z+(d if z>.3 else 0)) for z,r in pf];n=56;V=[];
        for r,z in A:V+=[H+V3(math.sin(2*np.pi*i/n)*r*.86,math.cos(2*np.pi*i/n)*r*1.0,z) for i in range(n)]
        return V,n,len(A)
    Vo,n,k=tor(.04);Vi,_,_=tor(0,.90);V=Vo+Vi;F=[];o=n*k
    for j in range(k-1):
        for i in range(n):a,b=j*n+i,j*n+(i+1)%n;F+=[[a,b,b+n,a+n],[o+a,o+a+n,o+b+n,o+b]]
    F+=[[(k-1)*n+i,(k-1)*n+(i+1)%n,o+(k-1)*n+(i+1)%n,o+(k-1)*n+i] for i in range(n)]+[list(range(n))[::-1],[o+i for i in range(n)]]
    D=[(.03,.13),(.12,.165),(.24,.13),(.27,.07),(.22,-.01),(.13,-.05),(.115,-.10),(.15,-.28),(.22,-.52)];P2=D+[(-x,z) for x,z in D[::-1]];m=len(P2);VB=[H+V3(x,-1,z) for x,z in P2]+[H+V3(x,-.05,z) for x,z in P2];FB=[[i,(i+1)%m,m+(i+1)%m,m+i] for i in range(m)]+[list(range(m)),list(range(m,2*m))[::-1]];booleana(p,(V,F),(VB,FB),'bronze_m')
    sup=lambda x,z,f=1.02:H+V3(x,-math.sqrt(max((np.interp(z,[q[0] for q in pf[::-1]],[q[1] for q in pf[::-1]])*f)**2-(x/.86)**2,.001)),z)
    for s in (-1,1):dobra(p,[sup(s*x,z) for x,z in [(.0,.135)]+D[1:]],.022,'ouro_m')
    dobra(p,[sup(0,.30),sup(0,.12),sup(0,-.02)+V3(0,-.03,0),sup(0,-.12)+V3(0,-.05,0)],[.03,.045,.045,.03],'bronze_m');dobra(p,[sup(math.sin(a)*.34,.20+.05*math.cos(a*2)) for a in np.linspace(-1.35,1.35,13)],.024,'ouro_m')
    for s in (-1,1):
        rebite(p,H+V3(s*.385,.02,.02),.06,'ouro_m')
        for t in range(3):dobra(p,[H+V3(s*(.375-.01*t),-.02-.05*t,.05+.05*t),H+V3(s*(.34),.12+.03*t,.22+.05*t),H+V3(s*.24,.26,.26+.07*t)],[.016,.02,.004],'ouro_m')
    for i in range(46): # crista
        a=math.radians(-58+i*4.4);r=np.interp(abs(a),[0,.6,1.2,2.6],[.45,.46,.47,.47]);o=H+V3(0,math.sin(a)*r,math.cos(a)*r);d=nz(V3(0,math.sin(a)+.15,math.cos(a)))
        for x in (-.05,-.017,.017,.05):h=.40*(1-.25*abs(i/45-.35))*R.uniform(.9,1.1);tubo(p,[o+V3(x,0,0),o+d*h*.55+V3(x*1.5,.02,0),o+d*h+V3(x*1.9+R.uniform(-.015,.015),.09,-.02)],[.024,.032,.004],'crina',seg=5,n=5,fecha=False,rug=0)
    dobra(p,[H+V3(0,math.sin(a)*.46,math.cos(a)*.455) for a in np.radians(np.linspace(-62,142,10))],.062,'ouro_m')
    for s in (-1,1): # barba em cachos de pedra
        for r_ in range(4):
            for q in range(4):
                x=s*(.03+q*.062);z=-.29-r_*.10;o=H+V3(x,-.315-.02*r_+q*.028,z);tubo(p,[o,o+V3(s*.022,-.055,-.07),o+V3(-s*.012,-.035,-.15),o+V3(s*.02,-.06,-.21+.02*q)],[.045,.052,.042,.008],'marmore_l',seg=7,n=9,rug=0)
        tubo(p,[H+V3(s*.01,-.36,-.185),H+V3(s*.09,-.36,-.20),H+V3(s*.15,-.31,-.29)],[.03,.036,.006],'marmore_l',seg=7,n=9,rug=0)
    def br(s,l):
        p=nova('est_braco'+l,(s*.93,.05,3.46));A=V3(s*1.0,.05,3.46);B,C=(V3(-1.40,.10,2.66),V3(-1.42,-.50,2.22)) if s<0 else (V3(1.40,-.02,2.68),V3(1.12,-.62,2.62));L=[elip(A+V3(s*.06,0,.02),(.37,.37,.39)),cap(A,B,.25,.20),elip((A+B)/2+V3(s*.02,-.13,.03),(.185,.175,.30),base(B-A)),elip((A+B)/2+V3(s*.04,.13,.02),(.18,.17,.32),base(B-A)),cap(B,C,.215,.13),elip(B+(C-B)*.28+V3(s*.04,0,.03),(.195,.195,.30),base(C-B))];d=nz(C-B);M=base(d,(0,0,1));h=C+d*.19;L.append(elip(h,(.155,.11,.18),M));esculpe(p,L,MT,.036,3,0,3,7000)
        for k in range(4):q=h+M@V3((k-1.5)*.082,0,.11);x=M@V3(0,-1,0);tubo(p,[q,q+d*.14+x*.02,q+d*.16+x*.15,q+d*.04+x*.20],[.052,.051,.047,.033],MT,seg=9,n=11,rug=0)
        q=h+M@V3(-s*.14,-.02,0);tubo(p,[q,q+d*.08+M@V3(-s*.05,-.10,0),q+d*.10+M@V3(.02,-.19,0)],[.057,.053,.034],MT,seg=9,n=8,rug=0)
        N_=eul(0,s*30);c=A+V3(s*.05,0,.02) # ombreira de placas
        for k in range(4):
            r0=.46+.012*(3-k);a0,a1=(0.02,.62) if k==0 else (.50+.30*(k-1),.92+.30*(k-1));pr=[(math.sin(a)*r0,math.cos(a)*r0) for a in np.linspace(a0,a1,6)];pr+=[(pr[-1][0]+.030,pr[-1][1]-.005),(pr[-1][0]+.02,pr[-1][1]-.03),(pr[-1][0]-.03,pr[-1][1]-.01)];torno(p,c,pr,'bronze_m',N_,44);anel(p,c+N_@V3(0,0,pr[6][1]-.012),pr[6][0],pr[6][0],.017,'ouro_m',N_,44,6)
        torno(p,c+N_@V3(0,0,.46),[(.001,.08),(.06,.07),(.10,.03),(.15,.02),(.16,-.03)],'ouro_m',N_,24)
        M2=base(C-B);c=B+(C-B)*.66;torno(p,c,[(.20,-.24),(.235,-.25),(.24,-.20),(.215,-.02),(.185,.18),(.20,.21),(.185,.24),(.15,.22)],'bronze_m',M2,36);[anel(p,c+M2@V3(0,0,z),r,r,.017,'ouro_m',M2,36,6) for z,r in ((-.20,.245),(.17,.195))];[tubo(p,[c+M2@V3(math.cos(a+w)*r,math.sin(a+w)*r,z) for w,r,z in ((-.18,.225,-.13),(0,.222,.02),(.18,.205,-.13))],.013,'ouro_m',seg=6,n=9,rug=0) for a in np.arange(9)*2*np.pi/9]
        if s<0: # lanca pesada
            e=nz(V3(-.05,-.16,1));g=h+M@V3(0,-.12,0);tubo(p,[g-e*1.7,g,g+e*2.3],[.045,.05,.045],'madeira_real',seg=12,n=14,rug=.015);[anel(p,g+e*q,.058,.058,.016,'couro',base(e),14,5) for q in np.arange(-.26,.28,.05)]
            K=base(e,(0,-1,0));o=g+e*2.28;torno(p,o,[(.05,-.22),(.07,-.18),(.06,.0),(.075,.05),(.05,.10)],'ouro_m',K,18);O=[(0,.0),(.05,.10),(.17,.24),(.16,.40),(.08,.70),(0,.98),(-.08,.70),(-.16,.40),(-.17,.24),(-.05,.10)];V=[o+K@V3(x,y_*0,z) for x,z in O for y_ in (0,)]+[o+K@V3(0,q,z) for z in (.10,.32,.70) for q in (-.045,.045)];
            for sg in (0,1):m1,m2,m3=10+sg,12+sg,14+sg;Q=[[0,1,m1],[1,2,m2],[1,m2,m1],[2,3,m2],[3,4,m3],[3,m3,m2],[4,5,m3],[5,6,m3],[6,7,m3],[7,m2,m3],[7,8,m2],[8,9,m2],[9,m1,m2],[9,0,m1]];p.add(V,Q if sg==0 else [q[::-1] for q in Q],'bronze_m',np.array(V))
            torno(p,g-e*1.7,[(.001,-.34),(.05,-.05),(.065,.0),(.05,.08)],'bronze_m',base(e),14)
        else: # escudo do sol
            o=V3(1.02,-.98,2.60);S=eul(90,0,20);torno(p,o,[(.001,.25),(.30,.23),(.58,.15),(.76,.05),(.80,.01),(.92,.02),(.95,-.02),(.92,-.06),(.76,-.06),(.001,.05)],'bronze_m',S,64);[anel(p,o+S@V3(0,0,z),r,r,w,'ouro_m',S,64,7) for r,z,w in ((.86,.022,.030),(.77,.05,.018),(.50,.185,.018))]
            for i in range(32):a=2*np.pi*i/32;rebite(p,o+S@V3(math.cos(a)*.86,math.sin(a)*.86,.05),.026,'bronze_m')
            zz=lambda r:.255-.36*r*r
            for i in range(16):
                a=2*np.pi*i/16;r1=.72 if i%2==0 else .60;f=lambda r,q,h=0:o+S@V3(math.cos(a+q)*r,math.sin(a+q)*r,zz(r)+h);p.add([f(.18,-.17),f(.18,.17),f(r1,0,.008),f(.30,0,.045)],[[0,3,1],[0,2,3],[3,2,1]],'ouro_m',np.zeros((4,3)))
            torno(p,o+S@V3(0,0,.20),[(.001,.14),(.10,.13),(.17,.09),(.21,.04),(.22,-.02)],'ouro_m',S,36)
    lados(br)
    def pe(s,l):
        p=nova('est_perna'+l,(s*.34,0,1.95));f=-.18 if s>0 else .10;A,B,C=V3(s*.34,.02,1.95),V3(s*.46,f-.08,1.08),V3(s*.50,f+.06,.30);esculpe(p,[elip(A+V3(s*.03,.02,-.14),(.33,.35,.44)),cap(A,B,.30,.20),elip(A+(B-A)*.5+V3(s*.07,-.10,0),(.20,.19,.32)),elip(A+(B-A)*.62+V3(-s*.09,-.10,0),(.15,.15,.22)),elip(B+V3(0,-.06,.02),(.15,.13,.14)),cap(B,C,.18,.115),elip(B+(C-B)*.32+V3(0,.09,0),(.17,.18,.26)),elip(C+V3(s*.02,-.16,-.17),(.16,.30,.11)),elip(C+V3(0,.04,-.10),(.13,.14,.17))]+[elip(C+V3(s*.02+(q-2)*.062,-.44+abs(q-2+s)*.02,-.21),(.036,.07,.05)) for q in range(5)],MT,.032,2,0,3,6500)
        g=base(B-C,(0,1,0));G=(B+C)/2+V3(0,-.01,0);V=[];Q=[];n1,n2=22,12
        for j in range(n2):
            v=j/(n2-1);z=.40-.80*v;r=np.interp(v,[0,.12,.45,1],[.215,.20,.225,.155])
            for i in range(n1):a=math.radians(-118+236*i/(n1-1));ri=.035*math.exp(-(a/.16)**2);V.append(G+g@V3(math.sin(a)*r,-math.cos(a)*(r+ri),z));Q.append((a,v*2,0))
        F=[[j*n1+i,(j+1)*n1+i,(j+1)*n1+i+1,j*n1+i+1] for j in range(n2-1) for i in range(n1-1)];p.add(V,F,'bronze_m',Q);p.add(np.array(V)*1.0,[q[::-1] for q in F],'bronze_m',Q)
        for j in (0,n2-1):dobra(p,[V[j*n1+i] for i in range(0,n1,3)],.020,'ouro_m')
        for sg in (0,n1-1):dobra(p,[V[j*n1+sg] for j in range(0,n2,2)],.016,'ouro_m')
        torno(p,B+V3(0,-.17,.0),[(.001,.10),(.07,.085),(.12,.03),(.16,.02),(.17,-.04)],'ouro_m',eul(90),24)
        caixa(p,C+V3(s*.02,-.17,-.295),(.36,.70,.07),'couro',None,.04,0)
        for y in (-.30,-.17,-.04):tubo(p,[C+V3(-.15,y,-.26),C+V3(s*.02,y-.02,-.035+.18*(y+.17)),C+V3(.18,y,-.26)],.026,'couro',seg=7,n=11,rug=0)
    lados(pe)
def harpia():
    cor=lambda h,u:('pr3' if h[1]<-.18 and abs(h[0])<.34 and 2.2<h[2]<3.5 else R.choice(['pr1','pr2','pr4'],p=[.55,.25,.20]))
    p=nova('har_corpo',(0,.1,1.95));T=[elip((0,-.02,2.95),(.66,.56,.58)),elip((0,.10,2.42),(.52,.50,.50)),elip((0,.20,2.02),(.50,.50,.36)),cap((-.50,.06,3.32),(.50,.06,3.32),.26),cap((0,-.02,3.30),(0,-.36,3.78),.36,.27),elip((0,-.34,3.02),(.50,.30,.42))];VF=esculpe(p,T,'pr4',.05,4,0,3,2600)
    penugem(p,VF,[(0,.22,1.72),(0,.10,2.35),(0,-.02,2.95),(0,-.06,3.35),(0,-.34,3.76)],27,.125,lambda h,u:.36-.12*u,.095,cor,.18,lambda h:not(h[1]<-.12 and abs(h[0])<.40 and 2.66<h[2]<3.24))
    for i in range(11): # cauda
        a=(i-5)*.13;pena(p,V3(math.sin(a)*.25,.55,2.02),V3(math.sin(a)*1.0,1.0,-.85),V3(0,.7,1),1.45-abs(i-5)*.05,.17,['pr1','pr2'][i%2],.12,9);pena(p,V3(math.sin(a)*.25,.56,2.10),V3(math.sin(a)*1.0,1.0,-.80),V3(0,.7,1),.80,.13,'pr3',.10,7)
    nx,ny=25,13;V=[];G=[];BT=BVHTree.FromPolygons([tuple(v) for v in VF[0]],VF[1]) # peitoral de bronze
    for j in range(ny):
        v=j/(ny-1);z=3.36-.86*v
        for i in range(nx):u=i/(nx-1)*2-1;x=u*(.50-.20*v**2);zz=z-.10*(1-u*u)*v+.10*u*u*(1-v)-.12*(1-u*u)*(1-v);h=BT.ray_cast(Vector((x,-3,zz)),Vector((0,1,0)),6)[0];y=h[1] if h else -.2;V.append(V3(x,y-.125-.03*math.exp(-(u/.10)**2),zz));G.append((x,zz,0))
    V=np.array(V)
    for _ in range(3):W=V.reshape(ny,nx,3);W[1:-1,1:-1]=(W[:-2,1:-1]+W[2:,1:-1]+W[1:-1,:-2]+W[1:-1,2:]+W[1:-1,1:-1]*2)/6
    F=[[j*nx+i,(j+1)*nx+i,(j+1)*nx+i+1,j*nx+i+1] for j in range(ny-1) for i in range(nx-1)];p.add(V,F,'bronze_m',G);p.add(V+V3(0,.03,0),[q[::-1] for q in F],'bronze_m',G);W=V.reshape(ny,nx,3)
    for Q in (W[0],W[-1],W[:,0],W[:,-1]):dobra(p,Q[::2],.026,'ouro_m')
    torno(p,W[4][12]+V3(0,-.02,0),[(.001,.09),(.08,.08),(.13,.04),(.18,.04),(.195,-.02)],'ouro_m',eul(90),30);bola(p,W[4][12]+V3(0,-.10,0),(.085,.05,.085),'luz_roxa',n=2)
    for s in (-1,1):
        for t in range(3):dobra(p,[W[4][12+s*(3)]+V3(0,-.03,-.04*t),W[3][12+s*7]+V3(0,-.03,-.05*t),W[2][12+s*10]+V3(0,-.03,.02-.07*t)],[.022,.02,.004],'ouro_m')
        dobra(p,[W[0][1 if s<0 else -2],(s*.52,-.10,3.64),(s*.44,.36,3.50),(s*.30,.60,3.0)],[.055]*4,'couro',ach=.4)
    # cabeca de aguia
    p=nova('har_cabeca',(0,-.34,3.72));H=V3(0,-.62,4.08);L=[elip(H,(.33,.40,.32)),elip(H+V3(0,.14,-.12),(.32,.34,.32)),cap(H+V3(0,.22,-.18),H+V3(0,.34,-.42),.30,.32),elip(H+V3(0,-.26,-.03),(.21,.22,.19))]
    for s in (-1,1):L+=[elip(H+V3(s*.20,-.18,.13),(.13,.22,.055),eul(10,s*22,s*-20)),elip(H+V3(s*.20,-.10,-.10),(.13,.20,.12))]
    VF=esculpe(p,L,'pr4',.03,3,0,3,2600)
    penugem(p,VF,[(0,-.16,3.62),(0,-.36,3.92),(0,-.70,4.10),(0,-.90,4.08)],22,.085,lambda h,u:.27-.17*u,.058,lambda h,u:'pr3' if h[2]<H[2]-.16 and h[1]<-.5 else R.choice(['pr1','pr2','pr4']),.12,lambda h:h[1]>H[1]-.36 and not(abs(abs(h[0])-.235)<.10 and abs(h[2]-H[2]-.03)<.075 and h[1]<H[1]-.08))
    b=H+V3(0,-.36,-.02) # bico adunco: em cima, embaixo, cera e narina
    tubo(p,[b+V3(0,.16,.02),b+V3(0,-.04,.045),b+V3(0,-.24,-.0),b+V3(0,-.37,-.14),b+V3(0,-.36,-.34)],[.185,.175,.135,.080,.004],'bico',seg=20,n=22,rug=0);tubo(p,[b+V3(0,.14,-.13),b+V3(0,-.06,-.15),b+V3(0,-.22,-.19)],[.135,.105,.010],'bico',seg=14,n=12,rug=0,ach=.6)
    tubo(p,[b+V3(0,.14,.025),b+V3(0,.02,.045),b+V3(0,-.06,.045)],[.195,.192,.168],'garra_p',seg=20,n=8,rug=0);[bola(p,b+V3(s*.135,-.03,.085),(.022,.035,.020),'preto',eul(0,0,s*20),2) for s in (-1,1)];tubo(p,[b+V3(-.17,.10,-.09),b+V3(-.10,-.16,-.115),b+V3(0,-.27,-.135),b+V3(.10,-.16,-.115),b+V3(.17,.10,-.09)],.010,'preto',seg=6,n=18,rug=0)
    for s in (-1,1):
        o=H+V3(s*.245,-.225,.035);M=eul(0,0,s*42);bola(p,o,(.105,.058,.062),'preto',M,2);bola(p,o+M@V3(0,-.024,-.008),(.070,.052,.046),'olho_ag',M,3);bola(p,o+M@V3(0,-.062,.0),(.030,.022,.034),'preto',M,2);bola(p,o+M@V3(-.018,-.078,.022),(.010,.008,.010),'luz_roxa',M,1)
        tubo(p,[H+V3(s*.075,-.43,.040),H+V3(s*.225,-.345,.092),H+V3(s*.37,-.12,.185)],[.034,.062,.012],'bico',seg=12,n=16,rug=0,ach=.75);tubo(p,[H+V3(s*.13,-.36,-.020),H+V3(s*.25,-.30,-.040),H+V3(s*.34,-.16,.01)],[.010,.022,.008],'pr4',seg=8,n=10,rug=0)
    for f in range(3): # crista de leque, tres fileiras
        for i in range(13-f*2):
            u=(i/(12-f*2)-.5)*2;o=H+V3(u*.23,-.10+.13*f+.05*abs(u),.29-.10*u*u);pena(p,o,V3(u*.85,.55+.28*f,1.05-.35*abs(u)),V3(0,-1,.45),(.62+.06*f)*(1-.22*abs(u))*R.uniform(.9,1.08),.080,['pr1','pr2','pr4'][(i+f)%3],-.10,8)
        s=-1 if i%2 else 1;u=(i//2)/12;o=H+V3(s*(.05+.17*u),-.12+.36*u,.27-.05*u);pena(p,o,V3(s*(.25+.8*u),.55+.5*u,1.1-.5*u),V3(0,-1,.4),.62*R.uniform(.85,1.1)-.10*u,.075,['pr1','pr4','pr2'][i%3],-.10,8)
    cinta(p,H+V3(0,.02,.17),.315,.36,.05,'ouro_m',eul(-14),40,.025,0);torno(p,H+V3(0,-.36,.27),[(.001,.06),(.05,.05),(.08,.01),(.085,-.03)],'ouro_m',eul(70),20);bola(p,H+V3(0,-.41,.285),(.045,.03,.045),'luz_roxa')
    def asa(s,l):
        p=nova('har_asa'+l,(s*.58,.12,3.38));A,B,C,D=V3(s*.55,.14,3.36),V3(s*1.20,.42,3.42),V3(s*1.75,.10,4.05),V3(s*2.35,.10,4.05);VF=esculpe(p,[elip(A,(.32,.30,.32)),cap(A,B,.22,.15),elip((A+B)/2,(.20,.19,.32),base(B-A)),cap(B,C,.15,.085),elip(B+(C-B)*.3,(.14,.14,.26),base(C-B)),cap(C,D,.08,.035)],'pr4',.035,3,0,3,1500);K=suave([A,B,C,D],60);N_=V3(0,-1,0)
        for cam,(n,l0,l1,w,ma,of,u0) in enumerate(((21,1.15,2.05,.165,('pr1','pr4'),.10,.04),(24,.80,1.25,.135,('pr2','pr1'),.05,.02),(27,.50,.72,.105,('pr3','pr3'),.0,.02),(30,.30,.42,.080,('pr1','pr2'),-.05,.0))):
            for i in range(n):u=u0+(1-u0)*i/(n-1);q=K[int(u*59)];an=math.radians(-100+122*u**1.7);d=V3(s*math.cos(an),.20-.18*u,math.sin(an));pena(p,q+V3(0,of+.015*(i%2),-.03),d,N_,(l0+(l1-l0)*math.sin(min(u*1.9,1.75)))*R.uniform(.96,1.04),w,ma[i%2],-.06,9 if cam<2 else 6)
        penugem(p,VF,[D,C,B,A],24,.10,.24,.07,lambda h,u:R.choice(['pr1','pr4','pr2']),.15)
        for k in range(3): # mao com garras no punho
            o=C+V3(s*(-.02+k*.09),-.06,.04);tubo(p,[o,o+V3(s*.03,-.14,.10),o+V3(s*.04,-.27,.06)],[.052,.050,.036],'garra_p',seg=9,n=9,rug=.05);t=o+V3(s*.04,-.26,.06);tubo(p,[t,t+V3(s*.01,-.11,.02),t+V3(s*.01,-.18,-.10)],[.038,.030,.003],'bico',seg=9,n=9,rug=0)
        for u in (.30,.52):q=K[int(u*59)];M=base(K[int(u*59)+1]-q);torno(p,q,[(.17,-.10),(.205,-.09),(.21,-.05),(.195,.0),(.21,.05),(.205,.09),(.17,.10)],'bronze_m',M,30);[anel(p,q+M@V3(0,0,z),.212,.212,.014,'ouro_m',M,30,6) for z in (-.07,.07)]
    lados(asa)
    def pe(s,l):
        p=nova('har_perna'+l,(s*.32,.14,1.98));A,B,C,D=V3(s*.34,.16,1.98),V3(s*.46,-.22,1.36),V3(s*.48,.22,.76),V3(s*.52,-.04,.17);VF=esculpe(p,[elip(A+V3(s*.03,-.03,-.12),(.34,.40,.44)),cap(A,B,.32,.19),cap(B,C,.18,.095)],'pr4',.04,3,0,3,1300)
        penugem(p,VF,[C+V3(0,-.06,.10),B,A],19,.105,lambda h,u:.24+.10*u,.080,lambda h,u:R.choice(['pr1','pr4','pr2'],p=[.5,.27,.23]),.20)
        tubo(p,[C+(B-C)*.35,C],[.10,.095],'garra_p',seg=14,n=6,rug=.05);bola(p,C,(.105,.115,.105),'garra_p',n=2);tubo(p,[C,(C+D)/2+V3(0,.02,0),D],[.095,.078,.10],'garra_p',seg=14,n=14,rug=.05)
        for k in range(9):u=k/9;q=C+(D-C)*u+V3(0,-.075,.0);caixa(p,q,(.125,.045,.062),'garra_p',eul(-22),.018,.004)
        q=(C+D)/2+V3(0,.012,0);M=base(D-C);torno(p,q,[(.09,-.11),(.125,-.10),(.13,-.06),(.115,0),(.13,.06),(.125,.10),(.09,.11)],'bronze_m',M,24);[anel(p,q+M@V3(0,0,z),.132,.132,.013,'ouro_m',M,24,6) for z in (-.08,.08)]
        for an,ln in ((-90+s*4,.62),(-128,.54),(-52,.54),(90,.36)): # dedos e garras
            d=V3(math.cos(math.radians(an)),math.sin(math.radians(an)),0);C_=suave([D+V3(0,0,-.02),D+d*ln*.40+V3(0,0,.08),D+d*ln*.72+V3(0,0,-.03),D+d*ln+V3(0,0,-.075)],15);tubo(p,C_,[.095,.085,.080,.070,.062],'garra_p',seg=12,n=15,rug=.04)
            for k in range(2,14,2):bola(p,C_[k]+V3(0,0,.045),(.062-.002*k,.040,.035),'garra_p',base(V3(0,0,1),d) if 0 else eul(0,0,an+90),1)
            t=C_[-1];tubo(p,[t-d*.04,t+d*.12+V3(0,0,.085),t+d*.25+V3(0,0,.03),t+d*.31+V3(0,0,-.10)],[.066,.062,.040,.003],'bico',seg=12,n=12,rug=0)
    lados(pe)
def tudo(q='meh'):
    [f() for k,f in (('m',minotauro),('e',estatua),('h',harpia)) if k in q];return P
