# deixa os modelos leves: menos triângulos (mantendo a textura no lugar) e texturas menores
import sys,os,json,struct,cv2,numpy as np;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import pymeshlab as pm,glb;from glb import O,salva
def abre(f):
    b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);b=b[28+n:]
    def ac(i):a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];T={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']];c=dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4)[a['type']];return np.frombuffer(b,T,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
    def im(i):v=j['bufferViews'][j['images'][j['textures'][i]['source']]['bufferView']];return cv2.imdecode(np.frombuffer(b,np.uint8,v['byteLength'],v['byteOffset']),1)
    P=[];M={}
    for no in j['nodes']:
        if 'mesh' not in no:continue
        p=j['meshes'][no['mesh']]['primitives'][0];A=p['attributes'];V=ac(A['POSITION']).astype(float)+np.array(no.get('translation',[0,0,0]));k=j['materials'][p['material']];mn=k['name'];K=ac(A['COLOR_0']).astype(float)[:,:3] if 'COLOR_0' in A else np.ones((len(V),3));K=K/(255. if K.max()>2 else 1.)
        P.append((no['name'],dict(V=V,N=ac(A['NORMAL']).astype(float),U=ac(A['TEXCOORD_0']).astype(float),I=ac(p['indices']).reshape(-1,3).astype(int),K=K),mn))
        if mn not in M:M[mn]=dict(cor=im(k['pbrMetallicRoughness']['baseColorTexture']['index']),q=93)
    return P,M
FALHA=[]
def reduz(m,alvo):
    if len(m['I'])<=alvo*1.1:return m
    V,inv=np.unique(np.round(m['V'],5),axis=0,return_inverse=True);inv=inv.reshape(-1);F=inv[m['I']];ok=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]);F=F[ok];W=m['U'][m['I'][ok]].reshape(-1,2)
    os.makedirs('/tmp/lv',exist_ok=True);cv2.imwrite('/tmp/lv/t.png',np.full((64,64,3),200,np.uint8));open('/tmp/lv/a.mtl','w').write('newmtl m\nmap_Kd t.png\n')
    with open('/tmp/lv/a.obj','w') as h:
        h.write('mtllib a.mtl\n'+''.join('v %.6f %.6f %.6f\n'%tuple(x) for x in V)+''.join('vt %.6f %.6f\n'%tuple(x) for x in W)+'usemtl m\n'+''.join('f %d/%d %d/%d %d/%d\n'%(x[0]+1,i*3+1,x[1]+1,i*3+2,x[2]+1,i*3+3) for i,x in enumerate(F)))
    ms=pm.MeshSet(verbose=False);ms.load_new_mesh('/tmp/lv/a.obj')
    try:ms.meshing_decimation_quadric_edge_collapse_with_texture(targetfacenum=int(alvo),qualitythr=.3,extratcoordw=1.,preserveboundary=True,boundaryweight=.6,preservenormal=True,optimalplacement=True)
    except Exception as e:FALHA.append(str(e)[:120]);return m
    c=ms.current_mesh();v,f,w=c.vertex_matrix(),c.face_matrix(),c.wedge_tex_coord_matrix().reshape(-1,3,2)
    if len(f)<4:return m
    # junta de novo os cantos iguais
    k=np.concatenate([f.reshape(-1,1),np.round(w.reshape(-1,2),4)],1);u,ix,iv=np.unique(k,axis=0,return_index=True,return_inverse=True);iv=iv.reshape(-1);VV=v[u[:,0].astype(int)];I=iv.reshape(-1,3)
    n=np.cross(VV[I[:,1]]-VV[I[:,0]],VV[I[:,2]]-VV[I[:,0]]);nv=np.zeros((len(v),3));np.add.at(nv,f.reshape(-1),np.repeat(n,3,0));nv=nv[u[:,0].astype(int)];nv/=np.linalg.norm(nv,axis=1,keepdims=True)+1e-9
    # cor do vértice: a do ponto original mais perto
    from scipy.spatial import cKDTree
    return dict(V=VV,N=nv,U=u[:,1:],I=I,K=m['K'][cKDTree(m['V']).query(VV)[1]])
def grama(m,fr=.38,larg=1.75):
    n=len(m['V'])//5;V=m['V'].reshape(n,5,3).copy();c=V.mean(1,keepdims=True);V[...,[0,2]]=c[...,[0,2]]+(V[...,[0,2]]-c[...,[0,2]])*larg;q=np.sort(np.random.RandomState(4).choice(n,int(n*fr),False));I=np.arange(len(q))[:,None,None]*5+np.array([[0,1,2],[2,1,3],[2,3,4]]);r=lambda x:x.reshape(n,5,-1)[q].reshape(-1,x.shape[1]);return dict(V=V[q].reshape(-1,3),N=r(m['N']),U=r(m['U']),I=I.reshape(-1,3),K=r(m['K']))
def alvo(g,k):
    if g=='monstros':return 3000 if k in ('aspirador','banheira','caixa','agulha','cachorro','porta','trovao','lavadora') else 1900
    if g=='roupas':return 450
    if g=='itens':return 600
    if g=='chao':return {'d_folha_0':1700,'d_flor_0':2600,'d_cogu_0':1900,'d_pedra_0':900}.get(k,2300 if 'cipo' in k else 99999)
    if k.startswith('d_'):return 45
    return {'s_arvore':2600}.get(k,900)
def tam(g,k):
    if g=='monstros':return 512 if alvo(g,k)>2500 else 320
    if g=='chao':return 1024 if k.startswith('piso') and k!='piso_fora' or k=='circulo' else 512
    if g.startswith('chao'):return 1024 if k in ('solo00','solo01','solo10','solo11','circulo') else 512
    return 512 if k in ('s_arvore','o_portal') else 256
if __name__=='__main__':
    mp=json.load(open(O+'mapa.json'));G=sys.argv[1:] or ['monstros','roupas','itens','chao']+['cap%d'%i for i in range(1,9)]+['chao%d'%i for i in range(2,9)]
    for g in G:
        P,M=abre(O+g+'.glb');a=sum(len(m['I']) for _,m,_ in P);Q=[]
        for n,m,k in P:
            if n=='circulo_luz':continue
            Q.append((n,grama(m) if n.startswith('grama') else reduz(m,alvo(g,n)) if not g.startswith('chao') or g=='chao' else m,k))
        us={k for _,_,k in Q};M={k:v for k,v in M.items() if k in us}
        for k,v in M.items():
            t=tam(g,k);h=v['cor'].shape[0]
            if h>t:v['cor']=cv2.resize(v['cor'],(t,t),interpolation=cv2.INTER_AREA)
        mp[g]=salva(g,Q,M);print(g,a,'->',sum(len(m['I']) for _,m,_ in Q),os.path.getsize(O+g+'.glb')//1024,'KB',flush=True)
    json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'))
    print('falhas',len(FALHA),FALHA[:2])
