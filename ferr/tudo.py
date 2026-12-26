# converte TODOS os modelos do jogo, com a textura que o shader gravou em cada um
import sys,os,re,json;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb;from glb import *
glb.AS='/tmp/rbt/';A='/tmp/rbt/';NO=sorted(os.listdir(A));C=open('/home/claude/gatos/jogo/cena.gd').read();T=re.findall(r'\{n="([^"]+)".*?fog="(#\w+)",lz="(#\w+)"',C,re.S)
hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
KB=np.array([.010,.060,.075])
def cor(n,t,k=.6):c=cozido(n,t).astype(np.float32);return (255-(255-c)*(1-KB*k)).clip(0,255).astype(np.uint8)
def limpa(m):r={k:m[k] for k in 'VNUI'};r['K']=np.ones_like(m['V']);return r
man={}
def junta_(nome,L): # abre outro arquivo quando passa de 17 MB
    P=[];M={};i=0;tot=0
    def fecha():
        nonlocal P,M,i,tot
        if P:n=nome if i==0 else '%s_%d'%(nome,i);man[n]=salva(n,P,M);print(n,len(P),'pecas',sum(x['tri'] for x in man[n].values()),os.path.getsize(O+n+'.glb')//1024,'KB',flush=True);i+=1
        P=[];M={};tot=0
    for k,m,c in L:
        z=len(cv2.imencode('.jpg',c,[1,94])[1])+len(m['V'])*48+len(m['I'])*12
        if tot+z>17e6:fecha()
        P.append((k,m,k));M[k]=dict(cor=c,q=94);tot+=z
    fecha()
def mon():return ((n[2:-4],limpa(le(n[:-4])),cor(n[:-4],768,0.)) for n in NO if n.startswith('M_') and n.endswith('.png'))
def itens():return ((n[2:-4],limpa(le(n[:-4])),cor(n[:-4],512,0.)) for n in NO if n.startswith('I_') and n.endswith('.png'))
def roupas():return ((n[2:-4],limpa(le(n[2:-4])),cor(n[:-4],512,0.)) for n in NO if n.startswith('r_ac_') and n.endswith('.png'))
def cen(t):
    fog,lz=hx(T[t-1][1]),hx(T[t-1][2]);glb.SOM=fog*.55;glb.LUZ=(lz+hx('#ffdca8'))*.5
    for n in NO:
        if not n.startswith('t%d_'%t) or not n.endswith('.png'):continue
        k=n[3:-4]
        if not k.startswith('x_'):yield k,limpa(le('C_'+k)),cor(n[:-4],1024 if k in('s_arvore','o_portal','o_estante','o_casinha') else 512);continue
        J=json.load(open(A+n[:-4]+'.json'));g=J['g'];b=le(k[2:].replace('_cipo',''));c=cor(n[:-4],1024);ids=np.linspace(0,len(J['L'])-1,min(6,len(J['L']))).astype(int);z=1024//g
        for q,i in enumerate(ids): # seis variacoes de cada enfeite, no tamanho e na cor da sala
            t_=J['L'][i];R=np.stack([t_[3:6],t_[6:9],t_[9:12]],1);m=limpa(b);m['V']=b['V']@R.T;m['N']=b['N']@R.T;m['U']=np.clip(b['U'],0,1)*.88+.06;x,y=i%g,i//g;c2=c[y*z:(y+1)*z,x*z:(x+1)*z];c2=cv2.resize(c2,(128,128),interpolation=cv2.INTER_AREA if z>128 else cv2.INTER_CUBIC)
            if 'folha' in k or 'papel' in k:m=junta([m,dict(V=m['V']-m['N']/np.linalg.norm(m['N'],axis=1,keepdims=True)*.001,N=-m['N'],U=m['U'],I=m['I'][:,::-1],K=m['K'])])
            yield '%s_v%d'%(k[2:],q),m,c2
if __name__=='__main__':
    junta_('monstros',mon());junta_('itens',itens());junta_('roupas',roupas())
    for t in range(1,9):junta_('cap%d'%t,cen(t))
    try:m0=json.load(open(O+'mapa.json'))
    except Exception:m0={}
    m0.update(man);json.dump(m0,open(O+'mapa.json','w'));print('total de pecas',sum(len(x) for x in man.values()))
