# o livro 3D de verdade: capa, lombada, miolo, abas e uma folha feita de tiras que dobra
import sys;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb,glob,os;from glb import *
glb.AS='/tmp/rb3/';IM='/home/claude/gatos/roblox/imagens/';W=1.936;NF=20;f=lambda u:.155*(1-np.exp(-u*13.))*(1-.55*u)
def foto(n):a=cv2.imread('/tmp/rb3/'+n+'.png',-1);return estica(a)
def pag(n,l):a=cv2.flip(cv2.imread('/tmp/rb3/pg_%s_%s.png'%(n,l),-1),0);return estica(a)
P=[];M={};G=4
def malha(L): # L: (4 cantos em volta, uv dos cantos, normal)
    # cada face vira uma grade de G x G: o Roblox recusou pecas de 2 triangulos
    V=[];N=[];U=[];I=[];q=np.linspace(0,1,G+1)
    for c,u,n in L:
        c=np.array(c,float);u=np.array(u,float);o=len(V);r=np.dot(np.cross(c[1]-c[0],c[2]-c[0]),n)>0
        for t in q:
            for w in q:V.append(((c[0]*(1-w)+c[1]*w)*(1-t)+(c[3]*(1-w)+c[2]*w)*t).tolist());U.append(((u[0]*(1-w)+u[1]*w)*(1-t)+(u[3]*(1-w)+u[2]*w)*t).tolist());N.append(n)
        for i in range(G):
            for j in range(G):
                e=o+i*(G+1)+j;h=e+G+1;I+=[[e,e+1,h+1],[e,h+1,h]] if r else [[e,h+1,e+1],[e,h,h+1]]
    return dict(V=np.array(V,float),N=np.array(N,float),U=np.array(U,float),I=np.array(I),K=np.ones((len(V),3)))
def caixa(x0,x1,y0,y1,z0,z1,uc,ub): # uc/ub: funcao (x,z)->uv da face de cima e da de baixo, dentro da textura
    Q=[];c=[(x0,z0),(x1,z0),(x1,z1),(x0,z1)];Q.append(([(x,y1,z) for x,z in c],[uc(x,z) for x,z in c],[0,1,0]));Q.append(([(x,y0,z) for x,z in c],[ub(x,z) for x,z in c],[0,-1,0]))
    for (a,b),n in zip(((c[0],c[1]),(c[1],c[2]),(c[2],c[3]),(c[3],c[0])),([0,0,-1],[1,0,0],[0,0,1],[-1,0,0])):Q.append(([(a[0],y0,a[1]),(b[0],y0,b[1]),(b[0],y1,b[1]),(a[0],y1,a[1])],[ub(*a),ub(*b),tuple(np.array(ub(*b))*.98+np.array(ub(0*b[0]+(x0+x1)/2,(z0+z1)/2))*.02),tuple(np.array(ub(*a))*.98+np.array(ub((x0+x1)/2,(z0+z1)/2))*.02)],n))
    return malha(Q)
def par(a,b,h=1024): # duas fotos numa textura so: esquerda a, direita b
    return np.hstack([cv2.resize(x,(h//2,h),interpolation=cv2.INTER_AREA) for x in (a,b)])
k=lambda v:float(np.clip(v,.004,.996));E=lambda u,v:(k(u)*.5,k(v));D=lambda u,v:(.5+k(u)*.5,k(v))
v=lambda z:(z+1.08)/2.16
def poe(n,m,c,q=95):P.append((n,m,n));M[n]=dict(cor=c,q=q)
poe('capaE',caixa(-2.065,-.045,-.071,-.001,-1.08,1.08,lambda x,z:D((x+2.065)/2.02,v(z)),lambda x,z:E((-x-.045)/2.02,v(z))),par(foto('capa_fora'),foto('dentro_e'),1024))
# a frente da capa merece a foto inteira: uma placa por cima, com 1024 so para ela
poe('frente',malha([([(-2.065,-.0725,-1.08),(-.045,-.0725,-1.08),(-.045,-.0725,1.08),(-2.065,-.0725,1.08)],[(k(1),k(0)),(k(0),k(0)),(k(0),k(1)),(k(1),k(1))],[0,-1,0])]),cv2.resize(foto('capa_fora'),(1024,1024),interpolation=cv2.INTER_AREA))
poe('capaD',caixa(.045,2.065,-.071,-.001,-1.08,1.08,lambda x,z:D((x-.045)/2.02,v(z)),lambda x,z:E(1-(x-.045)/2.02,v(z))),par(foto('costas'),foto('dentro_d'),1024))
poe('lombada',caixa(-.18,.18,-.035,.035,-1.08,1.08,lambda x,z:D((x+.18)/.36,v(z)),lambda x,z:E((-x+.18)/.36,v(z))),par(foto('lombada'),foto('lombada_d'),512))
rs=np.random.RandomState(2);ls=np.repeat(rs.rand(64),4);st=(np.array([.62,.50,.33])[None]+(np.array([.93,.85,.68])-np.array([.62,.50,.33]))[None]*ls[:,None])*(.62+.25*rs.rand(256))[:,None];tx=np.repeat(st[:,None],64,1);tx=(np.clip(tx,0,1)[...,::-1]*255).astype(np.uint8)
for l,n in ((-1,'mioloE'),(1,'mioloD')):
    Q=[];G=1;uu=np.linspace(0,1,17)**1.6;uu[0]=.0004
    for z in (-1.,1.):
        for a,b in zip(uu[:-1],uu[1:]):Q.append(([(l*a*W,0,z),(l*b*W,0,z),(l*b*W,f(b),z),(l*a*W,f(a),z)],[(a,.99),(b,.99),(b,.99-f(b)*6),(a,.99-f(a)*6)],[0,0,z]))
    Q.append(([(l*W,0,-1),(l*W,0,1),(l*W,f(1),1),(l*W,f(1),-1)],[(0,.99),(1,.99),(1,.99-f(1)*6),(0,.99-f(1)*6)],[l,0,0]));poe(n,malha(Q),tx)
G=4
nada=[cv2.resize(pag('nada',l),(1024,1024)) for l in 'ed']
for l,n,c in ((-1,'pagE',nada[0]),(1,'pagD',nada[1])):
    N_=26;V=[];U=[];No=[];I=[]
    for i in range(N_+1):
        u=(i/N_)**1.6;g=(f(u+.01)-f(max(0,u-.01)))/(.02*W)
        for z in (-1.,1.):V.append([l*u*W,f(u),z]);U.append([k(u),k(z*.5+.5)]);w=np.array([-l*g,1.,0]);No.append((w/np.linalg.norm(w)).tolist())
    for i in range(N_):b=i*2;I+=([[b,b+1,b+2],[b+1,b+3,b+2]] if l>0 else [[b,b+2,b+1],[b+1,b+2,b+3]])
    m=dict(V=np.array(V,float),N=np.array(No),U=np.array(U,float),I=np.array(I),K=np.ones((len(V),3)));t=m['V'][m['I'][0]];
    if np.cross(t[1]-t[0],t[2]-t[0])[1]<0:m['I']=m['I'][:,::-1]
    poe(n,m,c)
for i in range(6):poe('aba%d'%i,caixa(-.31,.31,-.0175,.0175,-.135,.135,lambda x,z:(k((x+.31)/.62),k((z+.135)/.27)),lambda x,z:(k((x+.31)/.62)*.05,k((z+.135)/.27))),foto('aba%d'%i))
for i in range(NF):
    a,b=i/NF,(i+1)/NF;h=W/NF/2;c=[(-h,0,-1.),(h,0,-1.),(h,0,1.),(-h,0,1.)];uv=[(k(a),k(0)),(k(b),k(0)),(k(b),k(1)),(k(a),k(1))]
    P.append(('ff%02d'%i,malha([(c,uv,[0,1,0])]),'folhaF'));P.append(('fv%02d'%i,malha([(c,uv,[0,-1,0])]),'folhaV'))
M['folhaF']=dict(cor=cv2.resize(nada[1],(256,256),interpolation=cv2.INTER_AREA));M['folhaV']=dict(cor=cv2.resize(nada[0],(256,256),interpolation=cv2.INTER_AREA))
mp=json.load(open(O+'mapa.json'))
for n,q in (('livro3d',lambda x:x[:2] not in('ff','fv')),('livrofolha',lambda x:x[:2] in('ff','fv'))):
    p=[x for x in P if q(x[0])];u={x[2] for x in p};mp[n]=salva(n,p,{k:v for k,v in M.items() if k in u});print(n,len(p),'pecas',os.path.getsize(O+n+'.glb')//1024,'KB')
json.dump(mp,open(O+'mapa.json','w'))
# paginas: viram imagens que o codigo troca
for g in glob.glob(IM+'l_*.png')+glob.glob(IM+'pg_*'):
    if '/l_g_' not in g:os.remove(g)
B=json.load(open('/tmp/rb3/b.json'));import hashlib;H={};T={}
def grava(n,l):
    c=estica(cv2.flip(cv2.imread('/tmp/rb3/pg_%s_%s.png'%(n,l),-1),0));c=c[...,:3];c=cv2.resize(c,(1024,1024),interpolation=cv2.INTER_AREA);b=cv2.GaussianBlur(c,(0,0),1.1);c=cv2.addWeighted(c,1.55,b,-.55,0)
    h=hashlib.md5(cv2.resize(c,(256,256),interpolation=cv2.INTER_AREA).tobytes()).hexdigest()
    if h not in H:H[h]='pg_%s_%s'%(n,l);cv2.imwrite(IM+H[h]+'.jpg',c,[1,96])
    return H[h]
for n in [x for x in B if not x.startswith('gato_')]:T[n]=dict(e=grava(n,'e'),d=grava(n,'d'),b={q:[round(x,4) for x in r] for q,r in B[n].items()})
p=cv2.imread('/home/claude/gatos/jogo/l/pagina.png');cv2.imwrite(IM+'pg_folha.jpg',cv2.resize(p,(1024,1024),interpolation=cv2.INTER_AREA),[1,94])
# adesivos do jogo em poucas folhas
import re;from PIL import Image,ImageDraw,ImageFont
J='/home/claude/gatos/jogo/';da=open(J+'dados.gd').read();ch=lambda n:re.findall(r'(?:^|[{,\s])([a-z_0-9]+)=\{n=',da[da.index('const '+n+':'):].split('\nconst ')[0])
G=ch('GATOS');MO=ch('MON')+ch('BOSS');RO=ch('ROUPA');AD=ch('AD');ICO={}
def folha(nome,L,k):
    z=1024//k;A=Image.new('RGBA',(1024,1024))
    for i,n in enumerate(L):
        im=Image.open(J+'l/s_%s.png'%n).convert('RGBA').resize((z-4,z-4),Image.LANCZOS);A.paste(im,(i%k*z+2,i//k*z+2));ICO[n]=[nome,i%k*z,i//k*z,z]
    A.save(IM+nome+'.png');print(nome,len(L))
folha('ic_gatos',['g_'+g for g in G],4);folha('ic_mon',MO,6);folha('ic_roupa',RO,5)
ex=[n for n in ('caveira','perigo','coracao','coroa','loja','segredo','moeda','chave','bomba') if n not in AD];folha('ic_ad',AD+ex,7)
# a Bichana (letra propria do jogo): titulo e texto, cheia e contorno, com os pares ajustados
C="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789ÁÀÂÃÇÉÊÍÓÔÕÚáàâãçéêíóôõú!?.,:;-+%()'·º…/“”×";BI='/home/claude/gatos/fonte_bichana/'
from fontTools.ttLib import TTFont
FIN=''.join(chr(c) for c in sorted(TTFont(BI+'Bichana-Titulo.ttf').getBestCmap()) if 0xE000<=c<0xE200 and chr(c-0xE000) in C) # finais com rabo
def atlas(arq,z,alt,nomes,bord,C=C,luz=False):
    F=ImageFont.truetype(BI+arq,z);E={};a1=Image.new('L',(1024,1024));a2=Image.new('L',(1024,1024));x=y=2;fol=bord+11
    for c in C:
        w=F.getlength(c);bw=int(w)+fol*2
        if x+bw>1022:x=2;y+=alt
        assert y+alt<=1024,c
        ImageDraw.Draw(a1).text((x+fol,y+4),c,255,F);ImageDraw.Draw(a2).text((x+fol,y+4),c,255,F,stroke_width=bord,stroke_fill=255);E[c]=[x,y,bw,round(w,1)];x+=bw+2
    print(arq,'ultima linha',y+alt)
    lu=np.interp((np.arange(1024)-2)%alt/alt,[.15,.45,.62,.95],[1,1,.86,.74]) if luz else np.ones(1024)
    for n,a in zip(nomes,(a1,a2)):o=np.zeros((1024,1024,4),np.uint8);o[...,:3]=(255*(lu if n==nomes[0] else np.ones(1024)))[:,None,None];o[...,3]=np.array(a);cv2.imwrite(IM+n+'.png',o)
    return dict(l=E,z=z,h=alt,f=fol)
AT=atlas('Bichana-Titulo.ttf',62,92,('lt_cheia','lt_borda'),6,C+FIN,True);AM=atlas('Bichana-Texto.ttf',54,82,('lm_cheia','lm_borda'),4);PAR=json.load(open(BI+'pares.json'))
Image.open(BI+'logo.png').resize((1024,276),Image.LANCZOS).save(IM+'logo.png')
json.dump(dict(tel=T,gato=dict(aventura=B['gato_aventura'],gatos=B['gato_gatos']),nf=NF,ico=ICO,let=AT,mao=AM,par={k:round(v/1080,4) for k,v in PAR.items()}),open('/home/claude/gatos/roblox/fonte/livro.json','w'),separators=(',',':'))
for g in glob.glob(IM+'l_g_*')+glob.glob(IM+'s_g_*'):os.remove(g)
F=glob.glob(IM+'*');print(len(F),'imagens',sum(os.path.getsize(x) for x in F)//1024,'KB')
