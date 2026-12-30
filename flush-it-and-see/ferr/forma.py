# formas basicas: toras, tabuas, pedras, cordas, telhas. Cada ponto leva a coordenada do veio (gc) e uma variacao (tint)
import numpy as np, math
R=np.random.RandomState(7)
def nz(v): v=np.asarray(v,float); return v/max(np.linalg.norm(v),1e-9)
def V3(*a): return np.array(a,float)
def rot(ax,an):
    ax=nz(ax);c,s=math.cos(an),math.sin(an);x,y,z=ax
    return np.array([[c+x*x*(1-c),x*y*(1-c)-z*s,x*z*(1-c)+y*s],[y*x*(1-c)+z*s,c+y*y*(1-c),y*z*(1-c)-x*s],[z*x*(1-c)-y*s,z*y*(1-c)+x*s,c+z*z*(1-c)]])
def eul(x=0,y=0,z=0): return rot((0,0,1),math.radians(z))@rot((0,1,0),math.radians(y))@rot((1,0,0),math.radians(x))
def base(d,up=None): # eixos: x,y no corte, z ao longo
    d=nz(d);u=np.array([0,0,1.]) if up is None else nz(up)
    if abs(d@u)>.97:u=np.array([0,1.,0])
    x=nz(np.cross(u,d));return np.stack([x,np.cross(d,x),d],1)
class Peca:
    def __init__(s,nome): s.nome=nome;s.V=[];s.F=[];s.M=[];s.G=[];s.T=[];s.n=0;s.mats=[]
    def add(s,V,F,mat,G,t=None):
        V=np.asarray(V,float);G=np.asarray(G,float)
        t=np.array([R.rand(),R.rand(),R.rand()]) if t is None else np.asarray(t,float)
        s.V.append(V);s.G.append(G);s.T.append(np.repeat(t[None],len(V),0))
        ms=mat if isinstance(mat,list) else [mat]*len(F)
        for f,m in zip(F,ms):
            if m not in s.mats:s.mats.append(m)
            s.F.append([int(i)+s.n for i in f]);s.M.append(s.mats.index(m))
        s.n+=len(V)
    def tris(s): return sum(len(f)-2 for f in s.F)
def suave(P,n): # curva lisa pelos pontos
    P=np.asarray(P,float)
    if len(P)==2:
        t=np.linspace(0,1,n)[:,None];return P[0]*(1-t)+P[1]*t
    Q=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]);o=[]
    for u in np.linspace(0,len(P)-1-1e-6,n):
        i=int(u);t=u-i;a,b,c,d=Q[i:i+4];o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(o)
def tubo(p,P,r,mat,capa=None,seg=12,n=8,rug=.05,lados=None,ach=1.,gira=0.,fecha=True,anel=False,bisel=.18,t=None,torce=0):
    """tora/corda/raiz: P caminho, r raio (numero ou lista). capa: material do corte"""
    C=suave(P,n) if len(P)!=n or not anel else np.asarray(P,float);n=len(C)
    rr=np.interp(np.linspace(0,1,n),np.linspace(0,1,len(r)),r) if np.ndim(r) else np.full(n,float(r))
    D=np.gradient(C,axis=0) if not anel else (np.roll(C,-1,0)-np.roll(C,1,0))
    B=base(D[0]);X,Y=B[:,0],B[:,1];an=np.linspace(0,2*np.pi,seg,endpoint=False)+gira
    f1=R.uniform(0,6.28,6);V=[];G=[];s=0;L=[0]
    for i in range(1,n):L.append(L[-1]+np.linalg.norm(C[i]-C[i-1]))
    for i in range(n):
        d=nz(D[i]);X=nz(X-d*(X@d));Y=np.cross(d,X)
        z=L[i];w=1+rug*(np.sin(3*an+f1[0]+z*1.1)*.6+np.sin(5*an+f1[1]-z*1.7)*.4+np.sin(2*an+f1[2]+z*2.6)*.5)+rug*.6*np.sin(z*3.1+f1[3])
        if lados is not None:w=w*(1+lados*np.cos(3*an+torce*z))
        for a,q in zip(an,w):
            V.append(C[i]+(X*math.cos(a)+Y*math.sin(a)*ach)*rr[i]*q);G.append([a*rr[i],z,0])
    F=[]
    for i in range(n if anel else n-1):
        for j in range(seg):
            a,b=i*seg+j,i*seg+(j+1)%seg;c,d=((i+1)%n)*seg+j,((i+1)%n)*seg+(j+1)%seg;F.append([a,b,d,c])
    M=[mat]*len(F)
    if fecha and not anel:
        capa=capa or mat
        for e,sg in ((0,-1),(n-1,1)):
            d=nz(D[e])*sg;ring=np.array(V[e*seg:e*seg+seg]);c=C[e];o=len(V);h=bisel*rr[e]
            for k,(q,hh) in enumerate(((1-bisel*.75,h*.8),(.45,h*1.0))):
                for a,v in zip(an,ring):x=(v-c)*q;V.append(c+x+d*hh);G.append([math.cos(a)*rr[e]*q,math.sin(a)*rr[e]*q,1])
            V.append(c+d*h*.95);G.append([0,0,1]);k=len(V)-1
            for j in range(seg):
                a,b=e*seg+j,e*seg+(j+1)%seg;i1,i2=o+j,o+(j+1)%seg;i3,i4=o+seg+j,o+seg+(j+1)%seg
                q=[[a,i1,i2,b],[i1,i3,i4,i2],[i3,k,i4]]
                if sg>0:q=[f[::-1] for f in q]
                F+=q;M+=[mat,capa,capa]
    p.add(V,F,M,G,t);return p
def caixa(p,c,s,mat,Rm=None,b=.06,rug=.0,t=None,tap=(1,1),meio=True):
    """tabua/viga com quinas arredondadas; veio no lado maior"""
    h=np.asarray(s,float)/2;b=min(b,h.min()*.95);Rm=np.eye(3) if Rm is None else Rm;V=[];G=[];F=[];L=int(np.argmax(h));A=[i for i in range(3) if i!=L]
    f=R.uniform(0,6.28,6);mp={}
    def lv(i): 
        q=[-h[i],-h[i]+b,h[i]-b,h[i]]
        if i==L and meio and h[i]>4*b:q=[q[0],q[1],-h[i]*.33,h[i]*.33,q[2],q[3]]
        return q
    def pt(q,no):
        k=tuple(np.round(q,5))
        if k in mp:return mp[k]
        q=np.array(q);inn=np.clip(q,-(h-b),h-b);d=q-inn;m=np.linalg.norm(d);x=inn+(d/m*b if m>1e-9 else 0)
        z=x[L];u=z/h[L];e=x.copy()
        e[A[0]]*=1+(tap[0]-1)*(u*.5+.5);e[A[1]]*=1+(tap[1]-1)*(u*.5+.5)
        if rug:
            e[A[0]]+=rug*(math.sin(z*2.3/max(h[L],.3)+f[0])*.6+math.sin(z*7+f[1]+x[A[1]]*9)*.35);e[A[1]]+=rug*(math.sin(z*2.9/max(h[L],.3)+f[2])*.5+math.sin(z*6+f[3]+x[A[0]]*9)*.35);e[L]+=rug*math.sin(x[A[0]]*11+f[4])*.8
        mp[k]=len(V);V.append(Rm@e+np.asarray(c,float));G.append([x[A[0]]+x[A[1]]*1.0,z,0]);return mp[k]
    for ax in range(3):
        a,q=[(1,2),(2,0),(0,1)][ax];la,lq=lv(a),lv(q)
        for sg in (-1,1):
            for i in range(len(la)-1):
                for j in range(len(lq)-1):
                    o=[]
                    for x,y in ((la[i],lq[j]),(la[i+1],lq[j]),(la[i+1],lq[j+1]),(la[i],lq[j+1])):
                        w=np.zeros(3);w[ax]=sg*h[ax];w[a]=x;w[q]=y;o.append(pt(w,0))
                    o=o if sg>0 else o[::-1];o=[x for k,x in enumerate(o) if x!=o[k-1]]
                    if len(o)>2:F.append(o)
    p.add(V,F,mat,G,t);return p
_ico={}
def ico(n):
    if n in _ico:return _ico[n]
    g=(1+5**.5)/2;V=[(-1,g,0),(1,g,0),(-1,-g,0),(1,-g,0),(0,-1,g),(0,1,g),(0,-1,-g),(0,1,-g),(g,0,-1),(g,0,1),(-g,0,-1),(-g,0,1)];V=[nz(v) for v in V]
    F=[(0,11,5),(0,5,1),(0,1,7),(0,7,10),(0,10,11),(1,5,9),(5,11,4),(11,10,2),(10,7,6),(7,1,8),(3,9,4),(3,4,2),(3,2,6),(3,6,8),(3,8,9),(4,9,5),(2,4,11),(6,2,10),(8,6,7),(9,8,1)]
    for _ in range(n):
        m={};N=[]
        def me(a,b):
            k=(min(a,b),max(a,b))
            if k not in m:m[k]=len(V);V.append(nz(V[a]+V[b]))
            return m[k]
        for a,b,c in F:x,y,z=me(a,b),me(b,c),me(c,a);N+=[(a,x,z),(b,y,x),(c,z,y),(x,y,z)]
        F=N
    _ico[n]=(np.array(V),F);return _ico[n]
def pedra(p,c,s,mat='pedra',Rm=None,n=3,cortes=11,prof=.78,t=None):
    V,F=ico(n);V=V.copy()
    for _ in range(cortes):
        d=nz(R.normal(size=3));k=R.uniform(prof,.95);q=V@d;V=V-np.outer(np.clip(q-k,0,None)*.93,d)
    V=V+.018*np.sin(V[:,[1,2,0]]*7+R.uniform(0,6,3));Rm=np.eye(3) if Rm is None else Rm
    W=(V*np.asarray(s,float))@Rm.T+np.asarray(c,float);p.add(W,F,mat,V*np.asarray(s,float),t);return p
def bola(p,c,s,mat,Rm=None,n=2,rug=0.,t=None):
    V,F=ico(n);W=V*(1+rug*np.sin(V[:,:1]*5+V[:,1:2]*4+R.rand()*6));Rm=np.eye(3) if Rm is None else Rm
    p.add((W*np.asarray(s,float))@Rm.T+np.asarray(c,float),F,mat,V*np.asarray(s,float),t);return p
def anel(p,c,rx,ry,r,mat,Rm=None,seg=30,lad=6,ach=1.,onda=0.,t=None,forma=None):
    Rm=np.eye(3) if Rm is None else Rm;a=np.linspace(0,2*np.pi,seg,endpoint=False);w=1+onda*np.sin(3*a+R.rand()*6)
    P=np.stack([np.cos(a)*rx*w,np.sin(a)*ry*w,onda*.6*np.sin(2*a+R.rand()*6)],1)@Rm.T+np.asarray(c,float)
    V=[];G=[];F=[];n=len(P);up=Rm[:,2]
    for i in range(n):
        d=nz(P[(i+1)%n]-P[i-1]);x=nz(np.cross(d,up));y=np.cross(x,d)
        for j in range(lad):q=2*np.pi*(j+.5)/lad;V.append(P[i]+(x*math.cos(q)*ach+y*math.sin(q))*r);G.append([q*r,a[i]*max(rx,ry),0])
    for i in range(n):
        for j in range(lad):A,B=i*lad+j,i*lad+(j+1)%lad;C,D=((i+1)%n)*lad+j,((i+1)%n)*lad+(j+1)%lad;F.append([A,C,D,B])
    p.add(V,F,mat,G,t);return p
def corda(p,c,rx,ry,r=.075,voltas=3,Rm=None,mat='corda',seg=26):
    Rm=np.eye(3) if Rm is None else Rm
    for i in range(voltas):
        q=np.asarray(c,float)+Rm@V3(0,0,(i-(voltas-1)/2)*r*1.75);anel(p,q,rx*R.uniform(.99,1.03),ry*R.uniform(.99,1.03),r,mat,Rm@eul(R.uniform(-3,3),R.uniform(-3,3)),seg,6,onda=.008)
def cinta(p,c,rx,ry,larg,mat='ferro',Rm=None,seg=30,esp=.07,pregos=10):
    Rm=np.eye(3) if Rm is None else Rm;V=[];G=[];F=[]
    pr=[(0,-larg/2),(esp,-larg/2+.03),(esp,larg/2-.03),(0,larg/2),(-esp*1.5,larg/2),(-esp*1.5,-larg/2)];k=len(pr)
    for i in range(seg):
        a=2*np.pi*i/seg
        for j,(e,z) in enumerate(pr):V.append(Rm@V3(math.cos(a)*(rx+e),math.sin(a)*(ry+e),z)+np.asarray(c,float));G.append([z,a*rx,0])
    for i in range(seg):
        for j in range(k):A,B=i*k+j,i*k+(j+1)%k;C,D=((i+1)%seg)*k+j,((i+1)%seg)*k+(j+1)%k;F.append([A,C,D,B])
    p.add(V,F,mat,G)
    for i in range(pregos):
        a=2*np.pi*(i+.5)/pregos;bola(p,Rm@V3(math.cos(a)*(rx+esp),math.sin(a)*(ry+esp),0)+np.asarray(c,float),(.06,.06,.06),mat,n=1)
def placa(p,O,esp,c,Rm,mat,bis=.03,t=None,curva=0.): # contorno 2D com espessura (telha, folha, bandeirinha)
    O=np.asarray(O,float);n=len(O);m=O.mean(0);V=[];G=[]
    for q,z in ((1,-esp/2),(1,esp/2-bis),(None,esp/2)):
        for o in O:
            x=o if q else o-nz(np.append(o-m,0))[:2]*bis;V.append(np.asarray(c,float)+Rm@V3(x[0],x[1],z-curva*x[0]**2));G.append([x[0],x[1],0])
    F=[]
    for k in range(2):
        for j in range(n):a,b=k*n+j,k*n+(j+1)%n;F.append([a,b,b+n,a+n])
    F.append([2*n+j for j in range(n)]);F.append([j for j in range(n)][::-1]);p.add(V,F,mat,G,t)
def torno(p,c,perfil,mat,Rm=None,seg=16,t=None): # perfil [(raio,altura)]
    Rm=np.eye(3) if Rm is None else Rm;V=[];G=[];F=[];k=len(perfil)
    for i in range(seg):
        a=2*np.pi*i/seg
        for r,z in perfil:V.append(np.asarray(c,float)+Rm@V3(math.cos(a)*r,math.sin(a)*r,z));G.append([a*.5,z+r,0])
    for i in range(seg):
        for j in range(k-1):A,B=i*k+j,i*k+j+1;C,D=((i+1)%seg)*k+j,((i+1)%seg)*k+j+1;F.append([A,C,D,B])
    p.add(V,F,mat,G,t)
def tufo(p,c,r,mat='folha',n=9,alt=.35,nor=(0,0,1)):
    B=base(nor)
    for _ in range(n):
        a=R.uniform(0,6.28);l=alt*R.uniform(.6,1.2);d=B@nz([math.cos(a)*.7,math.sin(a)*.7,1]);s=nz(np.cross(d,R.normal(size=3)))*l*.16;o=np.asarray(c,float)+B@V3(math.cos(a),math.sin(a),0)*r*R.rand()**.5
        q=B@V3(math.cos(a),math.sin(a),-.4)*l*.35;V=[o-s,o+s,o+d*l*.55+s*.8,o+d*l*.55-s*.8,o+d*l+q];p.add(V,[[0,1,2,3],[3,2,4]],mat,[[0,0,0],[.1,0,0],[.1,l*.5,0],[0,l*.5,0],[.05,l,0]])
def cogu(p,c,h,nor=(0,0,1)):
    B=base(nor);torno(p,c,[(h*.16,-.1*h),(h*.13,h*.3),(h*.17,h*.62)],'creme',B,8);torno(p,c,[(h*.12,h*.55),(h*.46,h*.5),(h*.5,h*.6),(h*.38,h*.86),(h*.18,h*1.),(0.001,h*1.03)],'cogu',B,12)
    for i in range(4):a=i*1.7+R.rand();bola(p,np.asarray(c,float)+B@V3(math.cos(a)*h*.33,math.sin(a)*h*.33,h*.86),(h*.07,)*3,'creme',n=1)
def lanterna(p,c,h=.7):
    c=np.asarray(c,float);s=h
    anel(p,c+V3(0,0,s*.04),s*.09,s*.09,s*.025,'ferro',eul(90),12,5);torno(p,c,[(.001,-.04*s),(s*.1,-.08*s),(s*.27,-.26*s),(s*.27,-.31*s),(s*.2,-.31*s)],'ferro',None,8)
    torno(p,c,[(s*.17,-.30*s),(s*.2,-.55*s),(s*.17,-.8*s)],'luz',None,8);torno(p,c,[(s*.17,-.78*s),(s*.26,-.79*s),(s*.26,-.88*s),(s*.12,-.95*s),(.001,-.98*s)],'ferro',None,8)
    for i in range(4):a=i*math.pi/2+.78;tubo(p,[c+V3(math.cos(a)*s*.23,math.sin(a)*s*.23,-.29*s),c+V3(math.cos(a)*s*.23,math.sin(a)*s*.23,-.8*s)],s*.022,'ferro',seg=4,n=2,fecha=False,rug=0)
