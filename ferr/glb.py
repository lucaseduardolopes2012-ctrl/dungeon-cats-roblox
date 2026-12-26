# le as malhas tiradas do jogo e escreve .glb com partes, texturas e cores de vertice
import numpy as np,struct,json,cv2,io
F='/home/claude/gatos/roblox/fonte/';P='/home/claude/gatos/jogo/p/';O='/home/claude/gatos/roblox/modelos/'
def le(n):
    b=open(F+n+'.msh','rb').read();nv,ni=struct.unpack('<II',b[:8]);o=8
    def p(c,t=np.float32):
        nonlocal o
        q=np.frombuffer(b,t,nv*c,o).reshape(nv,c).copy();o+=nv*c*4;return q
    V=p(3);N=p(3);U=p(2);U2=p(2);C=p(4);I=np.frombuffer(b,np.int32,ni,o).reshape(-1,3)[:,::-1].copy();return dict(V=V,N=N,U=U,U2=U2,C=C,I=I)
def png(im,q=None):
    if q:return cv2.imencode('.jpg',im,[1,q])[1].tobytes(),'image/jpeg'
    return cv2.imencode('.png',im,[16,6])[1].tobytes(),'image/png'
def tex(n,t=1024):
    im=cv2.imread(P+n,cv2.IMREAD_COLOR);assert im is not None,n
    return cv2.resize(im,(t,t),interpolation=cv2.INTER_AREA) if im.shape[0]>t else im
def sub(m,tri): # recorta as faces e tira vertices sobrando
    I=m['I'][tri];u,inv=np.unique(I,return_inverse=True);r={k:(v[u] if k!='I' else inv.reshape(-1,3)) for k,v in m.items() if v is not None};return r
def junta(L):
    r={};o=0;Is=[]
    for m in L:Is.append(m['I']+o);o+=len(m['V'])
    for k in ['V','N','U','K']:r[k]=np.concatenate([m[k] for m in L])
    r['I']=np.concatenate(Is);return r
def raster(m,t,f): # pinta uma imagem no espaco da textura: f(posicao)->valor 0..1
    out=np.zeros((t,t),np.float32);uv=m['U']*t
    for a,b,c in m['I']:
        A,B,C=uv[a],uv[b],uv[c];x0,y0=np.floor(np.minimum(np.minimum(A,B),C)).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(A,B),C)).astype(int)
        x0=max(x0-1,0);y0=max(y0-1,0);x1=min(x1+1,t-1);y1=min(y1+1,t-1)
        if x1<=x0 or y1<=y0:continue
        d=(B[0]-A[0])*(C[1]-A[1])-(C[0]-A[0])*(B[1]-A[1])
        if abs(d)<1e-9:continue
        X,Y=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5);w1=((X-A[0])*(C[1]-A[1])-(C[0]-A[0])*(Y-A[1]))/d;w2=((B[0]-A[0])*(Y-A[1])-(X-A[0])*(B[1]-A[1]))/d;w0=1-w1-w2;e=-.15
        k=(w0>=e)&(w1>=e)&(w2>=e)
        if not k.any():continue
        p=w0[k][:,None]*m['V'][a]+w1[k][:,None]*m['V'][b]+w2[k][:,None]*m['V'][c];s=out[y0:y1+1,x0:x1+1];s[k]=np.maximum(s[k],f(p))
    return out
def salva(nome,partes,mats):
    # partes: [(nome,malha,material)], mats: {id:{cor,normal,mr,emi,ec,metal,rug,dupla}}
    bin_=bytearray();bv=[];ac=[];im=[];tx=[];MT=[];mi={}
    def view(d,tg=None):
        while len(bin_)%4:bin_.append(0)
        v=dict(buffer=0,byteOffset=len(bin_),byteLength=len(d))
        if tg:v['target']=tg
        bin_.extend(d);bv.append(v);return len(bv)-1
    def img(i,q=None):
        d,t=png(i,q);im.append(dict(bufferView=view(d),mimeType=t));tx.append(dict(source=len(im)-1,sampler=0));return dict(index=len(tx)-1)
    for k,m in mats.items():
        g=dict(name=k,doubleSided=bool(m.get('dupla',False)),pbrMetallicRoughness=dict(baseColorFactor=m.get('fator',[1,1,1,1]),metallicFactor=m.get('metal',0.),roughnessFactor=m.get('rug',.85)))
        if m.get('cor') is not None:g['pbrMetallicRoughness']['baseColorTexture']=img(m['cor'],m.get('q'))
        if m.get('mr') is not None:g['pbrMetallicRoughness'].update(metallicRoughnessTexture=img(m['mr'],92),metallicFactor=1.,roughnessFactor=1.)
        if m.get('normal') is not None:g['normalTexture']=img(m['normal'],94)
        if m.get('emi') is not None:g['emissiveTexture']=img(m['emi'],90);g['emissiveFactor']=[1,1,1]
        if m.get('alfa'):g['alphaMode']=m['alfa']
        mi[k]=len(MT);MT.append(g)
    ME=[];ND=[]
    def acc(a,ct,ty,tg,mm=False):
        d=dict(bufferView=view(a.tobytes(),tg),componentType=ct,count=len(a) if ty!='SCALAR' else a.size,type=ty)
        if mm:d['min']=a.min(0).tolist();d['max']=a.max(0).tolist()
        ac.append(d);return len(ac)-1
    man={}
    for n,m,k in partes:
        c=((m['V'].min(0)+m['V'].max(0))*.5).astype(np.float32);V=(m['V']-c).astype(np.float32);N=m['N']/np.maximum(np.linalg.norm(m['N'],axis=1,keepdims=True),1e-6)
        at=dict(POSITION=acc(V,5126,'VEC3',34962,True),NORMAL=acc(N.astype(np.float32),5126,'VEC3',34962),TEXCOORD_0=acc(m['U'].astype(np.float32),5126,'VEC2',34962))
        if m.get('K') is not None:at['COLOR_0']=acc(np.concatenate([np.clip(m['K'],0,1),np.ones((len(V),1))],1).astype(np.float32),5126,'VEC4',34962)
        ME.append(dict(name=n,primitives=[dict(attributes=at,indices=acc(m['I'].astype(np.uint32).reshape(-1),5125,'SCALAR',34963),material=mi[k])]));ND.append(dict(name=n,mesh=len(ME)-1,translation=c.tolist()))
        man[n]=dict(c=[round(float(x),5) for x in c],s=[round(float(x),5) for x in (m['V'].max(0)-m['V'].min(0))],tri=len(m['I']));assert len(m['I'])<=20000,(nome,n,len(m['I']))
    ND.append(dict(name=nome,children=list(range(len(ND)))))
    while len(bin_)%4:bin_.append(0)
    j=dict(asset=dict(version='2.0',generator='dungeon-cats'),scene=0,scenes=[dict(nodes=[len(ND)-1])],nodes=ND,meshes=ME,materials=MT,accessors=ac,bufferViews=bv,buffers=[dict(byteLength=len(bin_))],samplers=[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)])
    if im:j['images']=im;j['textures']=tx
    js=json.dumps(j,separators=(',',':')).encode();js+=b' '*(-len(js)%4)
    open(O+nome+'.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(bin_))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bin_),0x004E4942)+bytes(bin_));return man
