# monstros com esqueleto: os pesos copiam as regras do shader bicho.gdshader (pernas, bracos e coluna)
import sys,re,json,struct,os;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import numpy as np,cv2,glb
from glb import *
A=open('/home/claude/gatos/jogo/anima.gd').read();REG={}
for k,b in re.findall(r'^ (\w+)=\{(.*?)\}[,}]*\s*$',A[A.index('const R:'):A.index('static func liga')],re.M):
    d=dict(re.findall(r'(\w+)=("[^"]*"|\[[^\]]*\]|[-\d.]+)',b));REG[k]={q:json.loads(re.sub(r'(?<=\d)\.(?=[,\]]|$)','.0',re.sub(r'(?<![\d])\.(?=\d)','0.',v))) for q,v in d.items()}
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
NC=4 # ossos da coluna
def esqueleto(k,m):
    r=REG.get(k,{});V=m['V'];alt=float(V[:,1].max());n=len(V);J=[('raiz',(0,0,0),-1)];W=np.zeros((n,1+NC+6),np.float64)
    y0=r.get('y0',0.);ys=[y0+(alt-y0)*i/NC for i in range(1,NC+1)]
    for i,y in enumerate(ys):J.append(('col%d'%(i+1),(0,y,0),0))
    h=np.clip((V[:,1]-y0)/max(.2,alt-y0),0,1)*NC;i0=np.minimum(np.floor(h).astype(int),NC-1);f=h-i0;cw=np.zeros((n,NC+1));cw[np.arange(n),i0]=1-f;cw[np.arange(n),i0+1]+=f
    W[:,:NC+1]=cw
    def membro(nome,pos,w): # tira do resto o que o membro levou
        nonlocal J
        i=len(J);J.append((nome,pos,0));w=np.clip(w,0,1);W[:,:]*=(1-w)[:,None];W[:,i]=w
    om=r.get('om');ax=r.get('ax',9.);oy=r.get('oy',[0,0])
    if om:
        for l,nm in ((1,'bE'),(-1,'bD')):
            w=ss(ax,ax+.07,np.abs(V[:,0]))*((np.abs(V[:,0])>ax)&(V[:,1]>oy[0])&(V[:,1]<oy[1])&(np.sign(V[:,0])==l));membro(nm,(om[0]*l,om[1],0),w)
    an=r.get('an',0.)
    if an>0:
        q=r.get('q',0)>.5
        for l in (1,-1):
            for z in ((1,-1) if q else (0,)):
                w=(1-ss(an*.4,an,V[:,1]))*((V[:,1]<an)&(np.abs(V[:,0])>=r.get('px',0))&(np.sign(V[:,0])==l))*(1 if z==0 else np.sign(V[:,2]+1e-6)==z);membro('p%s%s'%('E' if l>0 else 'D','' if z==0 else 'F' if z>0 else 'T'),(l*max(.05,r.get('px',.05)),an,0),w)
    return J,W[:,:len(J)]
def salva_osso(arq,partes,mats,virar=False): # partes: (nome,malha,material,J,W) — um esqueleto por peca
    bin_=bytearray();bv=[];ac=[];im=[];tx=[];MT=[];mi={};ND=[];ME=[];SK=[];man={}
    def view(d,tg=None):
        while len(bin_)%4:bin_.append(0)
        v=dict(buffer=0,byteOffset=len(bin_),byteLength=len(d))
        if tg:v['target']=tg
        bin_.extend(d);bv.append(v);return len(bv)-1
    def acc(a,ct,ty,tg=None,mm=False):
        d=dict(bufferView=view(a.tobytes(),tg),componentType=ct,count=len(a) if ty!='SCALAR' else a.size,type=ty)
        if mm:d['min']=a.min(0).tolist();d['max']=a.max(0).tolist()
        ac.append(d);return len(ac)-1
    for k,m in mats.items():
        d,t=png(m['cor'],m.get('q',94));im.append(dict(bufferView=view(d),mimeType=t));tx.append(dict(source=len(im)-1,sampler=0));mi[k]=len(MT);MT.append(dict(name=k,pbrMetallicRoughness=dict(baseColorTexture=dict(index=len(tx)-1),metallicFactor=0.,roughnessFactor=.85)))
    topo=[];sg=-1. if virar else 1.
    for n,m,k,J,W in partes:
        V=m['V'].astype(np.float32).copy();N=(m['N']/np.maximum(np.linalg.norm(m['N'],axis=1,keepdims=True),1e-6)).astype(np.float32);P=np.array([j[1] for j in J],np.float32)
        man[n]=dict(c=[round(float(x),5) for x in (V.min(0)+V.max(0))*.5],s=[round(float(x),5) for x in V.max(0)-V.min(0)],tri=len(m['I']),ossos={j[0]:[round(float(x),4) for x in j[1]] for j in J})
        for a in (V,N,P):a[:,0]*=sg;a[:,2]*=sg
        c=(V.min(0)+V.max(0))*.5;ix=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,ix,1);w/=w.sum(1,keepdims=True)
        if ix.shape[1]<4:q=4-ix.shape[1];ix=np.pad(ix,((0,0),(0,q)));w=np.pad(w,((0,0),(0,q)))
        ix=np.where(w>0,ix,0)
        at=dict(POSITION=acc(V,5126,'VEC3',34962,True),NORMAL=acc(N,5126,'VEC3',34962),TEXCOORD_0=acc(m['U'].astype(np.float32),5126,'VEC2',34962),JOINTS_0=acc(ix.astype(np.uint16),5123,'VEC4',34962),WEIGHTS_0=acc(w.astype(np.float32),5126,'VEC4',34962))
        ME.append(dict(name=n,primitives=[dict(attributes=at,indices=acc(m['I'].astype(np.uint32).reshape(-1),5125,'SCALAR',34963),material=mi[k])]))
        b0=len(ND)
        for i,(jn,_,pai) in enumerate(J):ND.append(dict(name=n+'_'+jn,translation=(P[i]-(P[pai] if pai>=0 else 0)).tolist()))
        for i,(jn,_,pai) in enumerate(J):
            if pai>=0:ND[b0+pai].setdefault('children',[]).append(b0+i)
        IB=np.tile(np.eye(4,dtype=np.float32),(len(J),1,1));IB[:,3,:3]=-P;SK.append(dict(joints=[b0+i for i in range(len(J))],skeleton=b0,inverseBindMatrices=acc(IB.reshape(-1,16),5126,'MAT4')))
        ND.append(dict(name=n,mesh=len(ME)-1,skin=len(SK)-1));topo+=[b0,len(ND)-1]
    ND.append(dict(name=os.path.basename(arq)[:-4],children=topo))
    while len(bin_)%4:bin_.append(0)
    j=dict(asset=dict(version='2.0',generator='meowgeon'),scene=0,scenes=[dict(nodes=[len(ND)-1])],nodes=ND,meshes=ME,skins=SK,materials=MT,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(bin_))],images=im,textures=tx,samplers=[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)])
    js=json.dumps(j,separators=(',',':')).encode();js+=b' '*(-len(js)%4);open(arq,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bin_))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bin_),0x004E4942)+bytes(bin_));return man
DA=open('/home/claude/gatos/jogo/dados.gd').read();glb.AS='/tmp/rbt/'
def corde(k):return re.search(r'(?:^|[{,\s])%s=\{n="[^"]*".*?c="(#\w+)"'%k,DA[DA.index('const MON:'):],re.S).group(1)
UK=.955 # a textura encolhe um pouco para sobrar uma faixa com a cor das palpebras
def malha(k,tri):
    import leve;m0=le('M_'+k);m0={q:m0[q] for q in 'VNUI'};m0['K']=np.ones_like(m0['V']);m=leve.reduz(m0,tri);J,W=esqueleto(k,m);m['U']=m['U'].copy();m['U'][:,0]=np.clip(m['U'][:,0],0,1)*UK
    ol=REG.get(k,{}).get('ol')
    if ol:
        V=m0['V'];N=m0['N']/np.maximum(np.linalg.norm(m0['N'],axis=1,keepdims=True),1e-6);ex=(abs(V[:,0])-ol[1])/ol[2];ey=(V[:,1]-ol[0])/ol[3];den=(np.hypot(ex,ey)<1.13)&(V[:,2]>0)
        if den.sum()>8:
            zf=V[den,2].max();den&=V[:,2]>zf-.45*max(ol[2],ol[3])*2
            for nm,cond in (('palA',ey>.12),('palF',ey<9)):
                f=(den&cond)[m0['I']].all(1);sb=sub(m0,f) if f.sum()>3 else None
                if sb is None:print('sem palpebra',k,nm);continue
                if len(sb['I'])>260:sb=leve.reduz(sb,220)
                n2=sb['N']/np.maximum(np.linalg.norm(sb['N'],axis=1,keepdims=True),1e-6);sb=dict(sb);sb['V']=sb['V']+n2*.012*max(1,V[:,1].max())+np.array([0,0,.012]);sb['U']=np.tile([[(1+UK)/2,.35]],(len(sb['V']),1));o=len(m['V']);J.append((nm,(0,ol[0],float(zf)),0));q=np.zeros((len(sb['V']),len(J)));q[:,-1]=1;W=np.vstack([np.hstack([W,np.zeros((len(W),1))]),q]);m=junta([{x:m[x] for x in 'VNUIK'},{x:sb[x] for x in 'VNUIK'}])
    return m,J,W
def textura(k,t):
    c=glb.cozido('M_'+k,1024);h=cv2.resize(c,(int(t*UK),t),interpolation=cv2.INTER_AREA);x=corde(k);b=np.array([int(x[i:i+2],16) for i in (5,3,1)])*.68;o=np.empty((t,t,3),np.uint8);o[:]=b;o[:,:h.shape[1]]=h;return o
if __name__=='__main__':
    BO=('aspirador','banheira','caixa','agulha','cachorro','porta','trovao','lavadora');T=sorted(f[2:-4] for f in os.listdir('/tmp/rbt') if f.startswith('M_') and f.endswith('.png'));mp=json.load(open(O+'mapa.json'))
    for arq,L,tri,t in (('monstros',[k for k in T if k not in BO],7000,768),('chefes',list(BO),12000,1024)):
        P=[];M={}
        for k in L:m,J,W=malha(k,tri);P.append((k,m,k,J,W));M[k]=dict(cor=textura(k,t),q=92)
        mp[arq]=salva_osso(O+arq+'.glb',P,M);print(arq,len(P),sum(len(p[1]['I']) for p in P),os.path.getsize(O+arq+'.glb')//1024,'KB')
    json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'))
