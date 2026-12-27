# o livro inteiro numa peca so: uma malha, uma textura e um esqueleto (capas, lombada, abas e a folha que dobra)
import sys,json,os;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import numpy as np,cv2;from glb import *;from osso import salva_osso
D='/tmp/lv/';W=1.936;NB=12;T=2048
def le(n):d=np.load(D+n+'.npz');return dict(V=d['V'].astype(float),N=d['N'].astype(float),U=d['U'].astype(float),I=d['I'].astype(np.int64),K=np.ones((len(d['V']),3)))
GA=dict(pagE=(1.16,1.27,1.36),pagD=(1.16,1.27,1.36),folha=(1.16,1.27,1.36),frente=(1.12,1.20,1.24),capaE=(1.1,1.16,1.18),capaD=(1.1,1.16,1.18),lombada=(1.12,1.2,1.22)) # ganho por canal (azul, verde, vermelho)
def tx(n):
    c=cv2.imread(D+n+'.png',1).astype(np.float32)
    if n in('pagE','pagD','folha'): # papel creme: leva a cor do meio da pagina para o tom certo, sem estourar
        h,w=c.shape[:2];r=c[int(h*.3):int(h*.7),int(w*.25):int(w*.45)].reshape(-1,3).mean(0);return (c*(np.array([188,219,241.])/r)).clip(0,252).astype(np.uint8)
    return (c*np.array(GA.get(n,(1.1,)*3))).clip(0,255).astype(np.uint8)
def tira(m,f): # joga fora faces que ninguem ve
    c=m['V'][m['I']].mean(1);n=m['N'][m['I']].mean(1);return sub(m,~f(c,n))
A=np.zeros((T,T,3),np.uint8);PV=[];W_=[];J=[('raiz',(0,0,0),-1),('capaE',(0,0,0),0),('capaD',(0,0,0),0),('lombada',(0,-.042,0),0)]
ABA=[(W-.35+.72,.03,-.80+i*.298) for i in range(6)];J+=[('aba%d'%i,p,0) for i,p in enumerate(ABA)];b0=len(J);J+=[('b%d'%i,(W*i/NB,0,0),0) for i in range(NB+1)]
def poe(n,osso,x,y,z,img=None,f=None,des=(0,0,0),m=None):
    m=m or le(n);m=tira(m,f) if f else m
    if img is not None:c=img if img.shape[0]==z else cv2.resize(img,(z,z),interpolation=cv2.INTER_AREA);c=cv2.addWeighted(c,1.3,cv2.GaussianBlur(c,(0,0),1.1),-.3,0);A[y:y+z,x:x+z]=c
    m=dict(m);m['V']=m['V']+np.array(des);m['U']=(np.clip(m['U'],.001,.999)*z+np.array([x,y]))/T;w=np.zeros((len(m['V']),len(J)))
    if callable(osso):osso(m,w)
    else:w[:,osso]=1
    PV.append(m);W_.append(w);print(n,len(m['I']));return m
poe('frente',1,0,0,1024,tx('frente'),lambda c,n:n[:,1]>.5);poe('pagE',1,1024,0,512,tx('pagE'));poe('pagD',2,1536,0,512,tx('pagD'))
poe('capaE',1,1024,512,512,tx('capaE'));m_=le('capaD');v_=m_['V'][m_['I']];ar=np.linalg.norm(np.cross(v_[:,1]-v_[:,0],v_[:,2]-v_[:,0]),axis=1)/2;c_=v_.mean(1);n_=m_['N'][m_['I']].mean(1);poe('capaD',2,1536,512,512,tx('capaD'),None,(0,0,0),sub(m_,~((ar<.004)&(c_[:,1]<-.082)&(n_[:,1]<.2)&(np.abs(c_[:,2])<1.0)&(c_[:,0]<1.95))))
poe('lombada',3,1152,1024,512,tx('lombada'),lambda c,n:(c[:,0]*n[:,0]+(c[:,1]+.035)*n[:,1]<-.01)&(c[:,1]<.0),(0,-.042,0))
a=tx('aba').astype(np.float32)/255;l=a.mean(-1,keepdims=True);l=l/np.percentile(l[l>.05],85)
for i,h in enumerate(('#e8345c','#f0701e','#3a8ae0','#d84ac8','#35a852','#eaa818')):
    c=np.array([int(h[j:j+2],16) for j in(5,3,1)],np.float32)/255;poe('aba',4+i,(i%3)*384,1024+(i//3)*384,384,(np.clip(c*l+(l-1).clip(0)*.6,0,1)*255).astype(np.uint8),lambda c,n:(n[:,1]<-.2)|((c[:,0]<-.27)&(n[:,1]<.7)),ABA[i])
poe('mioloE',1,1664,1024,192,tx('mioloE'),lambda c,n:(n[:,1]<-.5)|(c[:,1]<.001));poe('mioloD',2,1856,1024,192,tx('mioloD'),lambda c,n:(n[:,1]<-.5)|(c[:,1]<.001));poe('fita',2,1664,1216,192,tx('fita'))
def dobra(m,w):x=np.clip(m['V'][:,0]/W,0,1)*NB;i=np.minimum(np.floor(x).astype(int),NB-1);k=np.arange(len(x));w[k,b0+i]=1-(x-i);w[k,b0+i+1]+=x-i
m=le('folha');v=m['U'][:,0]>.5;m['U']=np.stack([np.where(v,(m['U'][:,0]-.502)/.496,(m['U'][:,0]-.002)/.496),m['U'][:,1]],1);U=m['U'].copy()
f=poe('folha',dobra,0,0,1,None,None,(0,0,0),m);f['U']=np.stack([np.where(v,1024+U[:,0]*512,1536+U[:,0]*512),U[:,1]*512],1)/T
# sangria: enche o fundo vazio com a cor da borda
vz=(A.sum(-1)==0).astype(np.uint8);_,lb=cv2.distanceTransformWithLabels(vz,cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL);ys,xs=np.where(vz==0);q=np.zeros(lb.max()+1,int);q[lb[ys,xs]]=np.arange(len(ys));A=A[ys[q[lb]],xs[q[lb]]]
m=junta(PV);w=np.vstack(W_);print('total',len(m['I']),'tri',len(m['V']),'vert',len(J),'ossos');assert len(m['I'])<20000
mp=json.load(open(O+'mapa.json'));mp['livro3d']=salva_osso(O+'livro3d.glb',[('livro',m,'livro',J,w)],dict(livro=dict(cor=A,q=95)))
g=le('folha');J2=[('raiz',(0,0,0),-1)]+[('b%d'%i,(W*i/NB,0,0),0) for i in range(NB+1)];w2=np.zeros((len(g['V']),len(J2)));x=np.clip(g['V'][:,0]/W,0,1)*NB;i=np.minimum(np.floor(x).astype(int),NB-1);k=np.arange(len(x));w2[k,i+1]=1-(x-i);w2[k,i+2]+=x-i
mp['livrofolha']=salva_osso(O+'livrofolha.glb',[('folha',g,'folha',J2,w2)],dict(folha=dict(cor=tx('folha'),q=95)));json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'));cv2.imwrite('/tmp/lv/atlas.jpg',A);print(os.path.getsize(O+'livro3d.glb')//1024,'KB')
