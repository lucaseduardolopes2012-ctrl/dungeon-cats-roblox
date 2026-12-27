# pecas que faltavam: capim das beiradas (capitulos 3, 5 e 8), pilares e vigas de madeira, lustre e bandeirinha; e arvore mais leve
import sys,json,os,re;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb,leve;from glb import *
glb.AS='/tmp/rbt/';hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
mp=json.load(open(O+'mapa.json'));P=[];M={};r=np.random.RandomState(5)
C=open('/home/claude/gatos/jogo/cena.gd').read();T=re.findall(r'\{n="([^"]+)".*?amb="(#\w+)",fog="(#\w+)",lz="(#\w+)",bor="(#\w+)"',C,re.S)
def capim(t,n,gA,gB,al=1.,cl=1.): # so na beirada: o meio fica limpo, como no shader (borda=1)
    amb,lz=hx(T[t-1][1]),hx(T[t-1][3]);V=[];N=[];U=[];I=[];q=0
    while q<n:
        x,z=r.uniform(-9.5,9.5),r.uniform(-6.6,5.2);b=max(abs(x)/6.0,abs(z)/3.25)
        if b<.97+r.rand()*.25 or (abs(x)<1.3 and z<0):continue
        h=r.uniform(.16,.36)*al;w=r.uniform(.05,.085);a=r.uniform(-1.1,1.1);il=r.uniform(-.35,.35);c,s=np.cos(a),np.sin(a);o=len(V)
        for px,py,pz in ((-.5,0,0),(.5,0,0),(-.4,.5,.09),(.4,.5,.09),(0,1,.35)):
            X=px*w-py*h*np.sin(il);Y=py*h*np.cos(il);Z=pz*h;V.append([x+X*c+Z*s,Y,z-X*s+Z*c]);N.append([0,1,0]);U.append([.02+.96*r.rand()*0+.5,1-py*.96-.02])
        I+=[[o,o+2,o+1],[o+1,o+2,o+3],[o+2,o+4,o+3]];q+=1
    k=np.linspace(1,0,64)[:,None]**1.;c=hx(gA)*(1-k)+hx(gB)*k;c=c*(amb*.75+lz*.55*(.35+.65*k));c=c*cl;im=np.repeat((c.clip(0,1)*255).astype(np.uint8)[:,None,::-1],64,1)
    P.append(('capim%d'%t,dict(V=np.array(V),N=np.array(N,float),U=np.array(U),I=np.array(I),K=np.ones((len(V),3))),'capim%d'%t));M['capim%d'%t]=dict(cor=im,q=96,dupla=True)
capim(3,1300,'#12301f','#3f8a4a');capim(5,1100,'#14304a','#3a6a7a',1.25,1.1);capim(8,1900,'#7a6a5e','#ffe0c0',1.7,1.15)
def madeira(cA,cB,cJ,am,lz,az=False):
    h,w=512,128;y,x=np.mgrid[0:h,0:w];g=np.zeros((h,w))
    for f,a in ((3,.5),(9,.3),(27,.2)):
        n=r.rand(6,w//4+2);n=cv2.resize(n.astype(np.float32),(w,h),interpolation=cv2.INTER_CUBIC);g+=a*(np.sin(x/w*f*6.28+n*3+np.sin(y/h*5)*.8)*.5+.5)
    c=cA[None,None]*(1-g[...,None])+cB[None,None]*g[...,None]
    if az:c=cA*.5+cB*.5+0*c;c=c*(.93+.14*(((x//32)+(y//32))%2))[...,None]
    bo=np.minimum(np.minimum(x,w-1-x)/10.,1)[...,None];c=c*(.55+.45*bo)
    if az:m=((x%32<2)|(y%32<2))[...,None];c=np.where(m,cJ,c)
    lu=(am*.75)[None,None]+lz[None,None]*(.30+.45*np.exp(-((y/h-.62)/.35)**2))[...,None];return (acaba(c*lu*1.25).clip(0,1)[...,::-1]*255).astype(np.uint8)
def caixa(s): # caixa com a textura em cada lado
    V=[];N=[];U=[];I=[];x,y,z=[q/2 for q in s]
    for n,a,b,h in (([0,0,1],[x,0,0],[0,y,0],[0,0,z]),([0,0,-1],[-x,0,0],[0,y,0],[0,0,-z]),([1,0,0],[0,0,-z],[0,y,0],[x,0,0]),([-1,0,0],[0,0,z],[0,y,0],[-x,0,0]),([0,1,0],[x,0,0],[0,0,-z],[0,y,0]),([0,-1,0],[x,0,0],[0,0,z],[0,-y,0])):
        a,b,h=map(np.array,(a,b,h))
        for i in range(4):
            for j in range(4):
                o=len(V)
                for u,v in ((i,j),(i+1,j),(i+1,j+1),(i,j+1)):V.append((h+a*(u/2-1)+b*(v/2-1)).tolist());N.append(n);U.append([.02+.96*u/4,.98-.96*v/4])
                I+=[[o,o+1,o+2],[o,o+2,o+3]]
    return dict(V=np.array(V,float),N=np.array(N,float),U=np.array(U),I=np.array(I),K=np.ones((len(V),3)))
D=lambda c,k:c*(1-k);Lg=lambda c,k:c+(1-c)*k
for t,mA,mB,mJ,mu in ((2,'#4a2a22','#4a2f58','#1a0e1a',0),(3,'#38424a','#5a5f62','#10161a',1),(4,'#9ab8b8','#3f7a78','#24484c',2),(6,'#3a2c28','#5a463a','#140c0a',3)):
    a,b=(hx(mB),Lg(hx(mB),.2)) if mu==1 else (D(hx(mA),.12),Lg(hx(mA),.22));glb.SOM=hx(T[t-1][2])*.55;glb.LUZ=(hx(T[t-1][3])+hx('#ffdca8'))*.5
    M['pilar%d'%t]=dict(cor=madeira(a,b,hx(mJ),hx(T[t-1][1]),hx(T[t-1][3]),mu==2),q=94);P.append(('pilar%d'%t,caixa((.42,4.2,.42)),'pilar%d'%t))
b=caixa((.3,.32,.02));b=dict(V=np.array([[-.15,0,0],[.15,0,0],[0,-.32,.04],[-.15,0,-.004],[.15,0,-.004],[0,-.32,.036]],float),N=np.array([[0,0,1]]*3+[[0,0,-1]]*3,float),U=np.array([[.1,.1],[.9,.1],[.5,.9]]*2),I=np.array([[0,2,1],[3,4,5]]),K=np.ones((6,3)));V=b['V'];q=[]
for k in range(3): # o Roblox recusa peca de 2 triangulos: subdivide
    I2=[];W=V.tolist();UU=b['U'].tolist();NN=b['N'].tolist()
    for a_,b_,c_ in b['I']:
        o=len(W)
        for i,j in ((a_,b_),(b_,c_),(c_,a_)):W.append(((V[i]+V[j])/2).tolist());UU.append(((b['U'][i]+b['U'][j])/2).tolist());NN.append(b['N'][i].tolist())
        I2+=[[a_,o,o+2],[o,b_,o+1],[o+2,o+1,c_],[o,o+1,o+2]]
    b=dict(V=np.array(W),N=np.array(NN),U=np.array(UU),I=np.array(I2),K=np.ones((len(W),3)));V=b['V']
g=np.linspace(1,.72,64)[:,None,None]*np.ones((1,64,3))*255;P.append(('bandeira',b,'bandeira'));M['bandeira']=dict(cor=g.astype(np.uint8),q=96)
if os.path.exists(F+'C_s_lustre.msh'):
    im=cv2.imread('/home/claude/gatos/jogo/p/r_s_lustre.png',1);m=le('C_s_lustre');m={k:m[k] for k in 'VNUI'};m['K']=np.ones_like(m['V']);glb.SOM=hx(T[1][2])*.55;glb.LUZ=(hx(T[1][3])+hx('#ffdca8'))*.5
    c=assa(cv2.resize(im,(512,512),interpolation=cv2.INTER_AREA),m,hx(T[1][1])*1.1,hx('#ffc878')*1.25,hx('#ffb060'));P.append(('s_lustre',m,'s_lustre'));M['s_lustre']=dict(cor=c,q=94)
mp['extras']=salva('extras',P,M);print({k:v['tri'] for k,v in mp['extras'].items()},os.path.getsize(O+'extras.glb')//1024,'KB')
Q,K=leve.abre(O+'cap1.glb');Q=[(n,leve.reduz(m,6500) if n=='s_arvore' else m,k) for n,m,k in Q];mp['cap1']=salva('cap1',Q,K);print('arvore',mp['cap1']['s_arvore'],leve.FALHA)
import subprocess
json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'));subprocess.run([sys.executable,'/home/claude/gatos/roblox/ferr/chaos.py']);mp=json.load(open(O+'mapa.json'))
for t,g in ((3,(1.5,1.3,1.08)),(5,(1.12,1.2,1.15)),(6,(1.2,1.25,1.08)),(7,(1,1,1.12)),(8,(1.15,1.2,1.1))): # chao mais perto do que o APK mostra (medido lado a lado)
    Q,K=leve.abre(O+'chao%d.glb'%t)
    for k,v in K.items():
        if k.startswith('solo') or (t==3 and k.startswith('muro')):v['cor']=(v['cor'].astype(np.float32)*np.array(g[::-1],np.float32)).clip(0,255).astype(np.uint8);v['q']=95
    mp['chao%d'%t]=salva('chao%d'%t,Q,K)
json.dump(mp,open(O+'mapa.json','w'),separators=(',',':'))
