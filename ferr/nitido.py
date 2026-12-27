# deixa o livro nitido: letra grande em folhas maiores, desenhos em 256, gatos grandes recortados, carimbo em alta e os arabescos do papel
import cv2,numpy as np,json,glob,os,re
from PIL import Image,ImageDraw,ImageFont
R='/home/claude/gatos/roblox/';IM=R+'imagens/';J='/home/claude/gatos/jogo/';BI='/home/claude/gatos/fonte_bichana/';L=json.load(open(R+'fonte/livro.json'))
for g in glob.glob(IM+'pg_*')+glob.glob(IM+'ic_*')+glob.glob(IM+'lg_*'):
    if os.path.basename(g)!='pg_folha.jpg':os.remove(g)
da=open(J+'dados.gd').read();ch=lambda n:re.findall(r'(?:^|[{,\s])([a-z_0-9]+)=\{n=',da[da.index('const '+n+':'):].split('\nconst ')[0])
G=ch('GATOS');MO=ch('MON')+ch('BOSS');RO=ch('ROUPA');AD=ch('AD');ICO={}
def folhas(nome,Q,z=256):
    k=1024//z
    for f in range(0,len(Q),k*k):
        A=Image.new('RGBA',(1024,1024));nn='%s%d'%(nome,f//(k*k))
        for i,n in enumerate(Q[f:f+k*k]):A.paste(Image.open(J+'l/s_%s.png'%n).convert('RGBA').resize((z-4,z-4),Image.LANCZOS),(i%k*z+2,i//k*z+2));ICO[n]=[nn,i%k*z,i//k*z,z]
        A.save(IM+nn+'.png')
ex=[n for n in ('caveira','perigo','coracao','coroa','loja','segredo','moeda','chave','bomba') if n not in AD]
folhas('ic_gatos',['g_'+g for g in G]);folhas('ic_mon',MO);folhas('ic_roupa',RO);folhas('ic_ad',AD+ex);L['ico']=ICO
# gatos grandes: recorte comum, sem a cor pre-multiplicada
X0,Y0,WW,HH=140,262,806,1066;CX,CY=340,450;GG={}
def solta(a):
    a=a.astype(np.float32);k=a[...,3:]/255;c=np.where(k>.004,a[...,:3]/np.maximum(k,.004),0).clip(0,255);v=(k[...,0]<.03).astype(np.uint8);_,lb=cv2.distanceTransformWithLabels(v,cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL);ys,xs=np.where(v==0);t=np.zeros((lb.max()+1,3),np.float32);t[lb[ys,xs]]=c[ys,xs];return np.dstack([np.where(v[...,None]>0,t[lb],c),a[...,3]])
for f in range(0,len(G),6):
    A=np.zeros((1024,1024,4),np.float32)
    for i,g in enumerate(G[f:f+6]):
        a=cv2.imread('/tmp/rbg/%s.png'%g,-1)[Y0:Y0+HH,X0:X0+WW].astype(np.float32);a=cv2.resize(a,(CX-4,CY-4),interpolation=cv2.INTER_AREA) # reduz ainda multiplicada, depois solta
        x,y=i%3*CX+2,i//3*CY+2;A[y:y+CY-4,x:x+CX-4]=solta(a);GG[g]=['lg_gatos%d'%(f//6),x-2,y-2,CX,CY]
    cv2.imwrite(IM+'lg_gatos%d.png'%(f//6),A.clip(0,255).astype(np.uint8))
L['ggr']=dict(l=GG,cx=round((X0+WW/2)/1400-620/1400,5),cy=round((Y0+HH/2)/1400-.5,5),w=round(WW/1400,5),h=round(HH/1400,5)) # em alturas da foto original
# letra de titulo em 108, so a cheia (o contorno continua na folha menor)
from fontTools.ttLib import TTFont
K=[c for c in L['let']['l']];z,alt=108,160;F=ImageFont.truetype(BI+'Bichana-Titulo.ttf',z);fol=round(L['let']['f']*z/L['let']['z']);E={};n=0;x=y=2;a=Image.new('L',(1024,1024));P=[a]
for c in K:
    w=F.getlength(c);bw=int(w)+fol*2
    if x+bw>1022:x=2;y+=alt
    if y+alt>1024:P.append(Image.new('L',(1024,1024)));y=2
    ImageDraw.Draw(P[-1]).text((x+fol,y+4*z/L['let']['z']),c,255,F);E[c]=[x,y,bw,round(w,1),len(P)-1];x+=bw+2
lu=np.interp((np.arange(1024)-2)%alt/alt,[.15,.45,.62,.95],[1,1,.86,.74])
for i,a in enumerate(P):o=np.zeros((1024,1024,4),np.uint8);o[...,:3]=(255*lu)[:,None,None];o[...,3]=np.array(a);cv2.imwrite(IM+'lg_letra%d.png'%i,o)
L['letg']=dict(l=E,z=z,h=alt,f=fol)
# carimbo com o dobro do tamanho e a borda firme
c=cv2.imread(J+'l/carimbo.png',-1);c=cv2.resize(c,(1024,374),interpolation=cv2.INTER_LANCZOS4).astype(np.float32);b=cv2.GaussianBlur(c,(0,0),2.2);c=c+(c-b)*1.2;al=c[...,3]/255;c[...,3]=255*np.clip((al-.5)*2.2+.5,0,1);cv2.imwrite(IM+'carimbo.png',c.clip(0,255).astype(np.uint8))
L['tel']={};json.dump(L,open(R+'fonte/livro.json','w'),separators=(',',':'));print(len(P),'folhas de letra',len(glob.glob(IM+'*')),'imagens',sum(os.path.getsize(f) for f in glob.glob(IM+'*'))//1024,'KB')
