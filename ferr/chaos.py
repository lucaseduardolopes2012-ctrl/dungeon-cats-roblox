# chão, círculo e paredes dos capítulos 2 a 8 -> chao2.glb ... chao8.glb
import sys,os,re,json;sys.path.insert(0,'/home/claude/gatos/roblox/ferr')
import glb;from glb import *
glb.AS='/tmp/rbc/';C=open('/home/claude/gatos/jogo/cena.gd').read();T=re.findall(r'\{n="([^"]+)".*?fog="(#\w+)",lz="(#\w+)"',C,re.S);hx=lambda h:np.array([int(h[i:i+2],16) for i in (1,3,5)])/255.
def grade(f,n,N=6):
    V=[];U=[];I=[]
    for i in range(N+1):
        for j in range(N+1):V.append(f(i/N,j/N));U.append([np.clip(i/N,.001,.999),np.clip(j/N,.001,.999)])
    for i in range(N):
        for j in range(N):a=i*(N+1)+j;I+=[[a,a+1,a+N+1],[a+N+1,a+1,a+N+2]]
    V=np.array(V,float);I=np.array(I);g=np.cross(V[I[0][1]]-V[I[0][0]],V[I[0][2]]-V[I[0][0]]);I=I if g@np.array(n)>0 else I[:,::-1];return dict(V=V,N=np.tile(np.array(n,float),(len(V),1)),U=np.array(U,float),I=I,K=np.ones((len(V),3)))
mp=json.load(open(O+'mapa.json'))
for t in range(2,9):
    fog,lz=hx(T[t-1][1]),hx(T[t-1][2]);glb.SOM=fog*.55;glb.LUZ=(lz+hx('#ffdca8'))*.5;P=[];M={}
    def poe(k,m,n):P.append((k,m,k));M[k]=dict(cor=cozido('c%d_%s'%(t,n)),q=94)
    for a in (0,1):
        for b in (0,1):x0,z0=-12.+12*a,-7.15+6.75*b;poe('solo%d%d'%(a,b),grade(lambda u,v,x0=x0,z0=z0:[x0+12*u,0,z0+6.75*v],[0,1,0]),'piso%d%d'%(a,b))
    poe('solo_fora',grade(lambda u,v:[-23+46*u,-.02,-17+30*v],[0,1,0]),'piso_fora')
    R=2.9;V=[[0,.012,0]];U=[[.5,.5]];I=[]
    for a in range(5):
        for q in range(72):h=2*np.pi*q/72;r=R*(a+1)/5;V.append([np.cos(h)*r,.012,np.sin(h)*r]);U.append([(np.cos(h)*r+3)/6,(np.sin(h)*r+3)/6])
    for q in range(72):
        p=(q+1)%72;I.append([0,1+p,1+q])
        for a in range(4):o=1+a*72;I+=[[o+q,o+p,o+72+q],[o+p,o+72+p,o+72+q]]
    poe('circulo',dict(V=np.array(V,float),N=np.tile([0.,1.,0.],(len(V),1)),U=np.array(U),I=np.array(I),K=np.ones((len(V),3))),'circulo')
    if os.path.exists('/tmp/rbc/c%d_muro0.png'%t):
        X,Z=8.03538,-4.73764
        poe('muro0',grade(lambda u,v:[-8.23538+16.47076*u,4.2-4.2*v,Z],[0,0,1]),'muro0');poe('muro1',grade(lambda u,v:[-X,4.2-4.2*v,Z+14-14*u],[1,0,0]),'muro1');poe('muro2',grade(lambda u,v:[X,4.2-4.2*v,Z+14*u],[-1,0,0]),'muro2')
    mp['chao%d'%t]=salva('chao%d'%t,P,M);print(t,len(P),os.path.getsize(O+'chao%d.glb'%t)//1024,'KB')
json.dump(mp,open(O+'mapa.json','w'))
