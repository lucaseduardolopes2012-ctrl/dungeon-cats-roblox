# junta os filhotes: filhotes.glb, ícones do livro (normais e dourados) e as pinturas douradas (fo_*)
import sys,json,cv2,numpy as np;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import filhotes as f;from glb import O,salva
R='/home/claude/gatos/roblox/';N=[o[0] for o in f.ORD];Q=[];K={}
for n in N+f.OB:m=dict(np.load('/tmp/px/%s.npz'%n));Q.append((n,m,n));K[n]=dict(cor=cv2.imread('/tmp/px/%s.png'%n),q=92)
mp=json.load(open(O+'mapa.json'));mp['filhotes']=salva('filhotes',Q,K);json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'))
P=np.array([[14,24,58],[12,112,190],[58,205,255],[225,252,255]],np.float32);X=[0,.30,.68,1]
def ouro(t):l=(t[...,:3].astype(np.float32)@np.array([.18,.55,.27],np.float32))/255;l=np.clip(l*1.12+.03,0,1);return np.stack([np.interp(l,X,P[:,i]) for i in range(3)],-1).astype(np.uint8)
for n in N:cv2.imwrite(R+'imagens/fo_%s.jpg'%n,ouro(cv2.resize(K[n]['cor'],(320,320),interpolation=cv2.INTER_AREA)),[1,90])
L=json.load(open(R+'fonte/livro.json'));I=[(('fi_' if n in N else 'fi_')+n,cv2.imread('/tmp/px/ic_%s.png'%n,-1)) for n in N+['cx_simples','cx_boa','cx_ouro','casa','pote']]
for n in N:a=cv2.imread('/tmp/px/ic_%s.png'%n,-1);I.append(('fo_'+n,np.dstack([ouro(a),a[...,3]])))
for s in range(0,len(I),16):
    A=np.zeros((1024,1024,4),np.uint8);nn='ic_filho%d'%(s//16)
    for i,(k,a) in enumerate(I[s:s+16]):
        a=a.astype(np.float32);al=a[...,3:]/255;a[...,:3]*=al;a=cv2.resize(a,(248,248),interpolation=cv2.INTER_AREA);al=a[...,3:]/255;a[...,:3]/=np.maximum(al,1e-3)
        # contorno creme de adesivo
        m=cv2.dilate(a[...,3],cv2.getStructuringElement(2,(9,9)));m=cv2.GaussianBlur(m,(0,0),1.0)[...,None];c=a[...,:3]*al+np.array([222,246,255.])*(1-al);y,x=i//4*256+4,i%4*256+4;A[y:y+248,x:x+248]=np.dstack([c,m]).clip(0,255);L['ico'][k]=[nn,i%4*256,i//4*256,256]
    cv2.imwrite(R+'imagens/%s.png'%nn,A)
json.dump(L,open(R+'fonte/livro.json','w'),separators=(',',':'),ensure_ascii=False)
RA={'comum':1,'raro':2,'epico':3,'lendario':4,'secreto':5}
open('/tmp/filho.lua','w').write('M.FILHO={'+','.join('%s={n=%s,r=%d,d=%s}'%(n,json.dumps(a,ensure_ascii=False),RA[r],json.dumps(d,ensure_ascii=False)) for n,a,r,d in f.ORD)+'}\nM.ORD_FILHO={'+','.join('"%s"'%n for n in N)+'}\n')
