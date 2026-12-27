# pecas das cenas: lustre que faltava, Seu Bigode ficando branco (4 idades) e a Dona Morte
import sys,json,struct,os;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb,leve;from glb import *
IM='/home/claude/gatos/roblox/imagens/';hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
def tinge(c,cor,a): # a mesma mistura do pelo: troca a cor e guarda a luz que ja esta pintada
    c=c.astype(np.float32)/255;l=(c*[.12,.60,.28]).sum(-1,keepdims=True);b=cv2.blur(l,(161,161)).reshape(l.shape);k=np.clip(.80+1.5*(l-b)+.30*b,.25,1.25);t=hx(cor)[::-1]*k;return ((c*(1-a)+t*a*(1-.16*a)).clip(0,1)*255).astype(np.uint8)
Q,K=leve.abre(O+'g_bigode.glb')
for i,a in enumerate((.18,.42,.68,.92)):cv2.imwrite(IM+'v_bigode%d.jpg'%(i+1),tinge(K['pelo']['cor'],'#ede9e4',a),[1,93])
Q,K=leve.abre(O+'g_sombra.glb');c=K['pelo']['cor'].astype(np.float32);l=c.mean(-1,keepdims=True)/255;d=np.array([.17,.07,.13]);cv2.imwrite(IM+'v_morte.jpg',(255*(d*(.35+1.5*l)+np.array([.10,.03,.07])*l).clip(0,1)).astype(np.uint8),[1,94])
o=K['olho']['cor'].copy();h=cv2.cvtColor(o,cv2.COLOR_BGR2HSV);print('olho hsv',h[...,0][h[...,1]>90].mean() if (h[...,1]>90).any() else None);m=(h[...,1]>70);h[...,0]=np.where(m,150,h[...,0]);h[...,1]=np.where(m,np.maximum(h[...,1],190),h[...,1]);h[...,2]=np.where(m,np.minimum(255,h[...,2]*1.25),h[...,2]);cv2.imwrite(IM+'v_olho.png',cv2.cvtColor(h.astype(np.uint8),cv2.COLOR_HSV2BGR))
j=json.load(open('/tmp/lustre.json'));m={k:np.array(j[k],float) for k in 'VNU'};m['I']=np.array(j['I']).reshape(-1,3)[:,::-1].copy();m['K']=np.ones_like(m['V']);print('lustre',m['V'].min(0),m['V'].max(0))
import re
C=open('/home/claude/gatos/jogo/cena.gd').read();T=re.findall(r'\{n="([^"]+)".*?amb="(#\w+)",fog="(#\w+)",lz="(#\w+)",bor="(#\w+)"',C,re.S)
glb.SOM=hx(T[1][2])*.55;glb.LUZ=(hx(T[1][3])+hx('#ffdca8'))*.5;im=cv2.imread('/home/claude/gatos/jogo/p/r_s_lustre.png',1)
c=assa(cv2.resize(im,(1024,1024),interpolation=cv2.INTER_AREA),m,hx(T[1][1])*1.1,hx('#ffc878')*1.25,hx('#ffb060'))
Q,K=leve.abre(O+'extras.glb');Q=[q for q in Q if q[0]!='s_lustre'];Q.append(('s_lustre',m,'s_lustre'));K['s_lustre']=dict(cor=c,q=94)
mp=json.load(open(O+'mapa.json'));mp['extras']=salva('extras',Q,K);json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'));print({k:v for k,v in mp['extras'].items()})
