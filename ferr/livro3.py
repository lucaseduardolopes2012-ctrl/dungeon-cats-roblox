# o livro 3D de verdade: capa, lombada, miolo, abas e uma folha feita de tiras que dobra
import sys;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb,glob,os;from glb import *
glb.AS='/tmp/rb3/';IM='/home/claude/gatos/roblox/imagens/';W=1.936;NF=20;f=lambda u:.155*(1-np.exp(-u*13.))*(1-.55*u)
def foto(n):a=cv2.imread('/tmp/rb3/'+n+'.png',-1);return estica(a)
def pag(n,l):a=cv2.flip(cv2.imread('/tmp/rb3/pg_%s_%s.png'%(n,l),-1),0);return estica(a)
NF=20
cv2.imwrite(IM+'pg_capa.jpg',cv2.resize(foto('capa_fora'),(1024,1024),interpolation=cv2.INTER_AREA),[1,94])
# paginas: viram imagens que o codigo troca
for g in glob.glob(IM+'l_*.png')+glob.glob(IM+'pg_*'):
    if 'pg_capa' not in g:os.remove(g)
B=json.load(open('/tmp/rb3/b.json'));import hashlib;H={};T={}
def grava(n,l):
    c=estica(cv2.flip(cv2.imread('/tmp/rb3/pg_%s_%s.png'%(n,l),-1),0));c=c[...,:3];c=cv2.flip(c,1) if l=='e' else c;c=cv2.resize(c,(1024,1024),interpolation=cv2.INTER_AREA);b=cv2.GaussianBlur(c,(0,0),1.1);c=cv2.addWeighted(c,1.55,b,-.55,0)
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
# a letra do jogo (Berkshire Swash), cheia e contorno
C="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789ÁÀÂÃÇÉÊÍÓÔÕÚáàâãçéêíóôõú!?.,:;-+%()'·";F=ImageFont.truetype('/root/.fonts/titulo.ttf',72);LE={};a1=Image.new('L',(1024,1024));a2=Image.new('L',(1024,1024));x=y=2;alt=106;asc=F.getmetrics()[0]
for c in C:
    w=F.getlength(c);bw=int(w)+36
    if x+bw>1022:x=2;y+=alt
    assert y+alt<1024,c
    ImageDraw.Draw(a1).text((x+18,y+4),c,255,F);ImageDraw.Draw(a2).text((x+18,y+4),c,255,F,stroke_width=7,stroke_fill=255);LE[c]=[x,y,bw,round(w,1)];x+=bw+2
for n,a in (('lt_cheia',a1),('lt_borda',a2)):
    o=np.zeros((1024,1024,4),np.uint8);o[...,:3]=255;o[...,3]=np.array(a);cv2.imwrite(IM+n+'.png',o)
json.dump(dict(tel=T,gato=dict(aventura=B['gato_aventura'],gatos=B['gato_gatos']),nf=NF,ico=ICO,let=LE,lz=72,lh=alt),open('/home/claude/gatos/roblox/fonte/livro.json','w'),separators=(',',':'))
for g in glob.glob(IM+'l_g_*')+glob.glob(IM+'s_g_*'):os.remove(g)
F=glob.glob(IM+'*');print(len(F),'imagens',sum(os.path.getsize(x) for x in F)//1024,'KB')
