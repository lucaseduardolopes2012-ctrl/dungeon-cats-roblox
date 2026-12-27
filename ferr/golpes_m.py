# pecas dos golpes: foice, agulha, dentada, onda, pata, mao de sombra, raio, osso, porta, trouxa de roupa, terra e jato. Formas macias (distancia com sinal), pintadas por paleta
import sys,json,math,numpy as np;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import leve;from glb import *;from skimage import measure;import fast_simplification as fs
hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
PAL=['#f4f0ff','#c9b6ff','#7a46d8','#2a1248','#8a6240','#5a3418','#ffe3ea','#ff6f8a','#b8203a','#fff8e6','#e8d3a4','#e2f8ff','#6ad0ff','#2a86d8','#f0b070','#b06a34','#dfe8f4','#8fa4bc','#7affb0','#1fae6a','#fff6b0','#ffd23a','#f08a1a','#ffffff','#3a1a5a','#6a3aa8','#d05a6a','#5a8ad8','#7a4a2a','#a06a3a','#3f2414','#12051f']
W_=len(PAL)*16;pal=np.zeros((256,W_,3),np.float32);r=np.random.RandomState(2)
for i,c in enumerate(PAL):
    v=np.linspace(1.12,.62,256)[:,None,None];pal[:,i*16:i*16+16]=np.clip(hx(c)*v+(v-1).clip(0)*.5,0,1)
pal=np.clip(pal*(1+.05*(cv2.GaussianBlur(r.rand(256,W_).astype(np.float32),(0,0),2)[...,None]-.5)*4),0,1)
cor_=(pal[...,::-1]*255).astype(np.uint8)
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def cap(P,a,b,ra,rb=None):
    rb=ra if rb is None else rb;a,b=np.array(a,float),np.array(b,float);w=b-a;t=np.clip(((P-a)@w)/max(w@w,1e-9),0,1);return np.linalg.norm(P-a-t[...,None]*w,axis=-1)-(ra+(rb-ra)*t)
def eli(P,c,r_):r_=np.array(r_,float);q=(P-np.array(c))/r_;l=np.linalg.norm(q,axis=-1);return (l-1)*r_.min()
def cx(P,c,h,r_):q=np.abs(P-np.array(c))-np.array(h)+r_;return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r_
def tubo(P,pts,rr_):
    d=None
    for i in range(len(pts)-1):q=cap(P,pts[i],pts[i+1],rr_[i],rr_[i+1]);d=q if d is None else np.minimum(d,q)
    return d
def malha(f,lo,hi,z,tri): # f(P)->lista de (dist,cor,raio da emenda)
    lo,hi=np.array(lo,float),np.array(hi,float);n=np.ceil((hi-lo)/z).astype(int)+1;G=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*z for i in range(3)],indexing='ij'),-1)
    def campo(P):
        L=f(P);d=L[0][0]
        for q in L[1:]:d=smin(d,q[0],q[2]) if q[2]>0 else np.minimum(d,q[0])
        return d,L
    d,_=campo(G);V,F,_,_=measure.marching_cubes(d,0,spacing=(z,)*3);V=V+lo
    if len(F)>tri:V,F=fs.simplify(V.astype(np.float32),F.astype(np.int32),target_reduction=1-tri/len(F),agg=5)
    V=V.astype(float);e=.004;N=np.stack([campo(V+np.eye(3)[i]*e)[0]-campo(V-np.eye(3)[i]*e)[0] for i in range(3)],-1);N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    f3=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);m=(f3*N[F].mean(1)).sum(-1)<0;F[m]=F[m][:,::-1]
    C=V[F].mean(1);_,L=campo(C);D=np.stack([q[0] for q in L],-1);ci=np.array([q[1] for q in L])[D.argmin(1)]
    V2=V[F].reshape(-1,3);N2=N[F].reshape(-1,3);y=(V2[:,1]-V[:,1].min())/max(np.ptp(V[:,1]),1e-6);ao=np.clip(.72-.42*N2[:,1]*.5-.30*y,.04,.96);U=np.stack([(np.repeat(ci,3)*16+8)/W_,ao],-1)
    return dict(V=V2,N=N2,U=U,I=np.arange(len(V2)).reshape(-1,3),K=np.ones_like(V2))
M={}
# foice deitada: cabo no +Z, lamina no plano do chao
cur=[(-.02+.0*t,0,2.0) for t in (0,)];lam=[(-1.45*math.sin(a),0,2.05-1.05*(1-math.cos(a))) for a in np.linspace(0,1.65,9)];lr=[.15,.17,.17,.165,.15,.13,.10,.06,.015]
def foice(P):
    Q=P.copy();Q[...,1]=P[...,1]*3.2;l=tubo(Q,lam,lr)*.5;fio=tubo(Q,[(x*.93,0,z-.10) for x,_,z in lam],[q*.55 for q in lr])*.5
    return [(cap(P,(0,0,0),(.03,0,2.12),.055,.05),5,0),(l,2,0),(fio-.012,1,0),(eli(P,(0,0,2.06),(.14,.12,.14)),21,0),(eli(P,(0,0,-.02),(.085,.085,.085)),21,0),(cap(P,(0,0,.5),(0,0,.72),.07),24,0),(cap(P,(0,0,1.15),(0,0,1.37),.07),24,0)]
M['g_foice']=malha(foice,(-1.75,-.2,-.16),(.3,.2,2.4),.028,2600)
M['g_agulha']=malha(lambda P:[(cap(P,(0,.35,0),(0,1.9,0),.085,.008),16,0),(cap(P,(0,.12,0),(0,.36,0),.15,.12),19,0),(eli(P,(0,.02,0),(.27,.09,.27)),18,.05),(np.maximum(np.abs(np.linalg.norm(P[...,[0,2]],axis=-1)-.10)-.02,np.abs(P[...,1]-.55)-.03),17,0)],(-.32,-.1,-.32),(.32,1.98,.32),.026,1300)
def dentes(P):
    A=np.linspace(-1.25,1.25,9);g=[(math.sin(a)*.62,.15,-.30+math.cos(a)*.62) for a in np.linspace(-1.5,1.5,13)];L=[(tubo(P,g,[.13]*13),7,0),(tubo(P,[(x,y+.10,z) for x,y,z in g],[.10]*13),8,.04)]
    for i,a in enumerate(A):x,z=math.sin(a)*.62,-.30+math.cos(a)*.62;h=.34 if i in(1,7) else .24 if i%2 else .18;L.append((cap(P,(x,.10,z),(x*.97,.10-h,z),.085,.012),9,0))
    return L
M['g_dentes']=malha(dentes,(-.9,-.32,-.55),(.9,.42,.5),.028,2200)
def onda(P):
    x,y,z=P[...,0],P[...,1],P[...,2];w=.05*np.sin(x*2*math.pi);Q=P.copy();Q[...,2]=z-w;Q[...,0]=0;c=[(0,0,-.35),(0,.35,-.20),(0,.72,-.02),(0,1.0,.22),(0,1.05,.46),(0,.90,.62)];b=tubo(Q,c,[.42,.34,.24,.15,.10,.06]);L=[(np.maximum(b,np.abs(x)-.51),13,0),(np.maximum(tubo(Q,[(0,.1,-.05),(0,.55,.10),(0,.85,.26)],[.22,.16,.08]),np.abs(x)-.51),12,0)]
    r=np.random.RandomState(5)
    for i in range(11):L.append((eli(P,(-.45+i*.09,.88+.12*r.rand(),.56+.10*r.rand()+.05*math.sin((-.45+i*.09)*6.28)),(.10+.05*r.rand(),)*3),23,.05))
    for i in range(6):L.append((eli(P,(-.42+i*.17,.03,.22+.08*r.rand()),(.12,.08,.12)),11,.04))
    L=[(np.maximum(q[0],np.maximum(-y-.02,np.abs(x)-.56)),q[1],q[2]) for q in L];return L
M['g_onda']=malha(onda,(-.6,-.06,-.85),(.6,1.3,.85),.034,2200)
def pata(P):
    L=[(eli(P,(0,.55,0),(.62,.42,.58)),4,0),(cap(P,(0,.7,-.15),(0,1.9,-.55),.40,.36),4,.18)]
    for x,z in((-.48,.36),(-.17,.56),(.17,.56),(.48,.36)):L+=[(eli(P,(x,.34,z),(.23,.27,.27)),4,.05),(cap(P,(x*1.05,.24,z+.20),(x*1.12,.03,z+.42),.075,.012),9,0),(eli(P,(x,.12,z),(.12,.06,.13)),30,0)]
    L.append((eli(P,(0,.13,-.06),(.30,.10,.24)),30,0));return L
M['g_pata']=malha(pata,(-.85,-.02,-1.05),(.85,2.35,1.05),.045,2600)
def mao(P):
    L=[(eli(P,(0,.62,0),(.30,.30,.17)),24,0),(cap(P,(0,-.1,-.05),(0,.5,0),.24,.17),3,.10)]
    for i,(x,h,a) in enumerate(((-.27,1.18,-.22),(-.10,1.38,-.07),(.09,1.36,.07),(.26,1.16,.22))):L+=[(tubo(P,[(x*.9,.75,0),(x+a*.4,.75+(h-.75)*.55,.07),(x+a*.55,h,.26)],[.085,.075,.05]),24,.05),(cap(P,(x+a*.55,h,.26),(x+a*.55,h-.05,.46),.045,.005),1,0)]
    L+=[(tubo(P,[(.25,.55,0),(.46,.72,.10),(.50,.88,.26)],[.09,.075,.05]),24,.05),(cap(P,(.50,.88,.26),(.48,.86,.44),.045,.005),1,0),(eli(P,(0,.62,.15),(.10,.13,.05)),2,0)];return L
M['g_mao']=malha(mao,(-.6,-.12,-.4),(.75,1.55,.62),.03,2600)
def raio(P):
    p=[(.0,3.4,0),(-.28,2.45,0),(.16,2.30,.05),(-.16,1.30,0),(.24,1.18,-.04),(0,0,0)];return [(tubo(P,p,[.17,.15,.17,.14,.13,.015]),21,0),(tubo(P,[(x+.03,y,z+.09) for x,y,z in p],[.10,.09,.10,.08,.07,.01]),20,0)]
M['g_raio']=malha(raio,(-.6,-.05,-.3),(.6,3.65,.4),.04,1100)
M['g_osso']=malha(lambda P:[(cap(P,(-.34,0,0),(.34,0,0),.10),9,0)]+[(eli(P,(s*.42,0,t*.11),(.155,.14,.155)),9,.05) for s in(-1,1) for t in(-1,1)],(-.65,-.2,-.35),(.65,.2,.35),.026,900)
def porta(P):
    L=[(cx(P,(0,.98,0),(.50,.98,.07),.05),29,0),(cx(P,(0,1.42,.06),(.34,.36,.035),.04),28,0),(cx(P,(0,.55,.06),(.34,.36,.035),.04),28,0),(eli(P,(.38,.98,.14),(.075,.075,.075)),21,0),(cx(P,(-.50,.98,0),(.035,.98,.09),.02),30,0),(eli(P,(0,1.42,.09),(.15,.10,.05)),20,0),(eli(P,(0,1.42,.13),(.045,.09,.03)),31,0)];return L
M['g_porta']=malha(porta,(-.6,-.05,-.15),(.6,2.02,.28),.03,2000)
def trouxa(P):
    L=[(eli(P,(0,0,0),(.36,.32,.36)),27,0)];r=np.random.RandomState(8)
    for i,c in enumerate((26,23,21,18,26,23)):a=i*1.05;L.append((tubo(P,[(math.cos(a)*.30,-.22+.09*i,math.sin(a)*.30),(math.cos(a+.7)*.36,-.05+.05*i,math.sin(a+.7)*.36),(math.cos(a+1.5)*.27,.10+.03*i,math.sin(a+1.5)*.30)],[.09,.12,.07]),c,.03))
    return L
M['g_trouxa']=malha(trouxa,(-.6,-.5,-.6),(.6,.55,.6),.032,1500)
def terra(P):
    r=np.random.RandomState(3);L=[(np.maximum(eli(P,(0,0,0),(.62,.42,.62)),-P[...,1]),28,0)]
    for i in range(11):a=i*2.4;d=.25+.36*r.rand();z=.08+.10*r.rand();L.append((eli(P,(math.cos(a)*d,.12+.30*(1-d),math.sin(a)*d),(z*1.2,z,z)),(29,28,30)[i%3],0))
    return L
M['g_terra']=malha(terra,(-.85,-.05,-.85),(.85,.62,.85),.036,1500)
def ventosa(P): # bocal do aspirador, na ponta da mangueira
    return [(cx(P,(0,.17,.12),(.42,.13,.17),.08),26,0),(cx(P,(0,.07,.25),(.36,.05,.10),.03),31,0),(cap(P,(0,.24,.0),(0,.36,-.36),.11,.10),17,.06),(cx(P,(0,.29,.10),(.30,.03,.05),.02),20,0)]
M['g_bocal']=malha(ventosa,(-.5,-.02,-.55),(.5,.55,.4),.028,1300)
Q,K=leve.abre(O+'extras.glb');p=[q for q in Q if q[0]=='pilar2'][0][1];F=p['I'];s=np.sign((np.cross(p['V'][F[:,1]]-p['V'][F[:,0]],p['V'][F[:,2]]-p['V'][F[:,0]])*p['N'][F[:,0]]).sum(-1).mean())
Q=[q for q in Q if not q[0].startswith('g_')];K={k:v for k,v in K.items() if k!='golpes'}
for n,m in M.items():
    if s<0:m['I']=m['I'][:,::-1].copy()
    Q.append((n,m,'golpes'));print(n,len(m['I']),m['V'].min(0).round(2),m['V'].max(0).round(2))
K['golpes']=dict(cor=cor_,q=96);mp=json.load(open(O+'mapa.json'));mp['extras']=salva('extras',Q,K);json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'));print(s,mp['extras']['g_foice'])
np.savez('/tmp/golpes.npz',**{n+'_'+k:v for n,m in M.items() for k,v in m.items()});cv2.imwrite('/tmp/pal.png',cor_)
