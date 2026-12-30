# texturas de chao e parede (claras: a cor da sala tinge por cima)
import numpy as np,cv2,os
O=os.path.dirname(os.path.abspath(__file__))+'/../imagens/';r=np.random.RandomState(4);S=512
def ruido(e):n=r.rand(e,e);n=np.vstack([np.hstack([n,n[:,:1]]),np.append(n[0],n[0,0])]);return cv2.resize(n.astype(np.float32),(S,S),interpolation=cv2.INTER_CUBIC)
def salva(n,a):cv2.imwrite(O+n+'.png',(np.clip(a,0,1)*255).astype(np.uint8))
def grade(nx,ny,j,desl=0): # distancia ate a junta e indice
    y,x=np.mgrid[0:S,0:S]/S;l=np.floor(y*ny);x=(x+desl*(l%2)/nx)%1;fx,fy=(x*nx)%1,(y*ny)%1;d=np.minimum(np.minimum(fx,1-fx)/nx,np.minimum(fy,1-fy)/ny)*S;return d,(np.floor(x*nx)+l*nx).astype(int),fx,fy
def peca(nx,ny,j,desl,var,cj,xadrez=0,bis=5):
    d,i,fx,fy=grade(nx,ny,j,desl);t=(1-var)+var*r.rand(nx*ny+99)[i];
    if xadrez:l=i//nx;c=i%nx;t=t*np.where((l+c)%2==0,1,1-xadrez)
    m=np.clip((d-j)/2,0,1);b=np.clip((d-j)/bis,0,1);t=t*(.90+.10*b)+.06*(1-b)*(fy<.5)*(m>0);a=cj*(1-m)+t*m;return np.dstack([a]*3)
salva('piso',peca(4,4,3,0,.05,.70,.16)+.02*(ruido(32)[...,None]-.5));salva('azulejo',peca(4,4,4,0,.05,.78,0,9)+.05*np.dstack([np.clip(1-abs((np.mgrid[0:S,0:S][0]+np.mgrid[0:S,0:S][1])%128-34)/9.,0,1)]*3)*.8)
salva('tijolo',peca(4,8,4,.5,.22,.50)*(.86+.2*ruido(48)[...,None]));salva('pedra',peca(3,3,5,.5,.20,.48)*(.82+.28*ruido(40)[...,None]));g=ruido(6)*.10+ruido(24)*.05+.86;L=np.ones((S,S))
for _ in range(9):
    p=r.randint(0,S,2).astype(float);an=r.rand()*6.28
    for _ in range(26):an+=r.normal()*.5;q=p+18*np.array([np.cos(an),np.sin(an)]);cv2.line(L,tuple(p.astype(int).tolist()),tuple(q.astype(int).tolist()),.0,1);p=q
salva('gelo',np.dstack([g+.12*(1-cv2.GaussianBlur(L,(0,0),1.2))*2]*3)*peca(2,2,2,0,.04,.92));a=peca(2,2,5,0,.10,.42,0,8);d,i,fx,fy=grade(2,2,5)
for cx in(.1,.9):
    for cy in(.1,.9):a[((fx-cx)**2+(fy-cy)**2)<.0011]=.55
a[(abs(fy-.5)<.025)&(abs(fx-.5)<.28)]=1.;salva('painel',a)
