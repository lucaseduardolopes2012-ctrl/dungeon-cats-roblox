# sons próprios, feitos por conta (nada copiado). madeira, pedra, fogo, sinos e tambores
import numpy as np,subprocess,os
SR=44100;O=os.path.abspath(os.path.dirname(__file__)+'/..')+'/sons/';r=np.random.RandomState(3)
T=lambda d:np.arange(int(SR*d))/SR
def fft(x,f):X=np.fft.rfft(x);q=np.fft.rfftfreq(len(x),1/SR);return np.fft.irfft(X*f(q),len(x))
def faixa(x,a,b):return fft(x,lambda q:1/(1+(a/np.maximum(q,1))**4)/(1+(q/b)**4))
ru=lambda d:r.normal(size=int(SR*d));env=lambda t,a,k:np.clip(t/a,0,1)*np.exp(-t*k)
def varre(t,f0,f1,k):return np.sin(2*np.pi*np.cumsum(f1+(f0-f1)*np.exp(-t*k))/SR)
def soma(d,*L):
    o=np.zeros(int(SR*d))
    for t0,x in L:i=int(t0*SR);n=min(len(x),len(o)-i);o[i:i+n]+=x[:n]
    return o
def sala(x,k=.22,d=.9):
    t=T(d);h=ru(d)*np.exp(-t*6)*np.clip(t/.012,0,1);n=len(x)+len(h);w=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(faixa(h,150,3500),n),n);w/=max(abs(w).max(),1e-9);y=np.zeros(n);y[:len(x)]=x;return y*(1-k*.4)+w*k*abs(x).max()
def salva(n,x,g=.92,q=5):
    x=np.tanh(x/max(abs(x).max(),1e-9)*1.5);x=x/abs(x).max()*g;f=min(400,len(x)//8);x[-f:]*=np.linspace(1,0,f);p=subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a',str(q),O+n+'.ogg'],input=(x*32000).astype(np.int16).tobytes());assert p.returncode==0
def madeira(f,d=.35,k=18):t=T(d);return sum(a*np.sin(2*np.pi*f*m*t+r.rand()*6)*np.exp(-t*k*q) for m,a,q in ((1,1,1),(2.71,.6,1.5),(4.9,.35,2.2),(7.3,.2,3)))+.5*faixa(ru(d),900,5000)*np.exp(-t*70)
def grave(f0=140,f1=38,d=.8,k=6):t=T(d);return varre(t,f0,f1,22)*env(t,.002,k)
def pedra(d=.5,k=14):t=T(d);return faixa(ru(d),180,2600)*env(t,.001,k)+.6*sum(np.sin(2*np.pi*f*t)*np.exp(-t*26) for f in (410,633,987))
def rangido(d,f0,f1):t=T(d);f=np.interp(t,[0,d*.5,d],[f0,f1,f0*.8])*(1+.05*np.sin(t*31)+.03*r.normal(size=len(t)).cumsum()/np.sqrt(len(t)));p=np.cumsum(f)/SR;pu=np.exp(-((p%1)*9));return faixa(pu*(1+.6*ru(d)),250,3200)*np.sin(np.pi*np.clip(t/d,0,1))**.6
def sino(f,d=1.6,k=3):t=T(d);return sum(a*np.sin(2*np.pi*f*m*t)*np.exp(-t*k*q) for m,a,q in ((.5,.4,.7),(1,1,1),(1.19,.5,1.3),(1.56,.4,1.7),(2,.5,2),(2.74,.3,2.6),(4.1,.15,4)))
def rugido(d,f):
    t=T(d);w=f*(1+.25*np.exp(-t*5))*(1-.25*t/d)*(1+.04*np.sin(t*37));p=np.cumsum(w)/SR;x=((p%1)*2-1)+.6*(((p*1.503)%1)*2-1)+.9*ru(d)*(.5+.5*np.sin(2*np.pi*p*.5));y=sum(a*faixa(x,c*.8,c*1.25) for c,a in ((260,1),(640,.8),(1250,.45),(2400,.2)));return y*np.clip(t/.09,0,1)*np.clip((d-t)/.5,0,1)**1.3
def fogo(d):t=T(d);x=faixa(ru(d),90,1600)*(1+.5*faixa(ru(d),1,14)*18);e=np.zeros(len(t));[e.__setitem__(slice(i,i+300),e[i:i+300]+r.rand()*np.exp(-np.arange(len(e[i:i+300]))/50.)) for i in r.randint(0,len(t),40)];return (x+.8*faixa(ru(d),1500,8000)*e)*np.clip(t/.08,0,1)*np.clip((d-t)/.5,0,1)
def sopro(d,a,b):t=T(d);x=ru(d);y=np.zeros(len(t));u=t/d;y=faixa(x,a,b)*(1-u)+faixa(x,a*.5,b*.5)*u;return y*np.sin(np.pi*u**.6)**2
def pi(f,d,k=8,h=.3):t=T(d);return (np.sin(2*np.pi*f*t)+h*np.sin(4*np.pi*f*t))*np.clip(t/.004,0,1)*np.exp(-t*k)
def main():
    salva('pega',soma(.3,(0,varre(T(.16),380,980,-14 if False else 18)*env(T(.16),.004,16)),(.05,.6*pi(1180,.2,18))),.7)
    salva('clique',soma(.14,(0,pi(620,.12,38)),(0,.4*faixa(ru(.05),1500,7000)*np.exp(-T(.05)*80))),.7)
    salva('plim',sala(soma(1.5,(0,pi(2093,1.3,3.2,.5)),(.0,.5*pi(4186,.9,6)),(.16,.8*pi(2637,1.2,3.4,.4))),.25),.8);salva('porta',sala(soma(.5,(0,madeira(190,.4,14)),(0,grave(160,60,.35,14)))),.8)
    salva('explode',sala(soma(1.8,(0,2*grave(150,26,1.5,3.2)),(0,1.4*faixa(ru(1.4),60,2600)*env(T(1.4),.002,4.2)),(.12,.6*pedra(.5)),(.25,.4*pedra(.4))),.4,1.5))
    salva('vitoria',sala(soma(1.6,*[(i*.10,pi(f,.9,5)) for i,f in enumerate((523,659,784,1047,1319))]),.3),.7);salva('compra',sala(soma(.8,(0,pi(784,.3,12)),(.08,pi(1175,.5,7)),(.08,.4*faixa(ru(.3),5000,12000)*np.exp(-T(.3)*14))),.2),.7);t=T(.32);salva('nao',np.sign(np.sin(2*np.pi*150*t))*(np.floor(t/.16)%2*.0+1)*np.exp(-((t%.16))*14)*.6,.5)
    d=2.0;t=T(d);z=sum(a*np.sin(2*np.pi*f*t) for f,a in ((60,.8),(120,1),(180,.4),(240,.5),(361,.15)))*(1+.12*np.sin(2*np.pi*4*t));p=subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis',O+'zumbido.ogg'],input=(z/abs(z).max()*22000).astype(np.int16).tobytes());assert p.returncode==0
    b=60/126;n=64;D=n*b;o=np.zeros(int(D*SR)+SR*2);poe=lambda t0,x,g:o.__setitem__(slice(int(t0*SR),int(t0*SR)+len(x)),o[int(t0*SR):int(t0*SR)+len(x)]+x*g)
    A=[[262,330,392],[220,262,330],[175,220,262],[196,247,294]];M=[784,0,659,784,880,0,784,659, 659,0,523,659,784,0,659,523, 698,0,523,698,880,0,1047,880, 784,0,587,784,988,0,880,784];M2=[1047,988,784,0,659,784,0,0, 880,784,659,0,523,659,0,0, 880,0,1047,0,880,698,523,0, 784,880,988,0,1175,988,784,0]
    ki=grave(130,50,.25,16);pa=faixa(ru(.12),1200,7000)*np.exp(-T(.12)*34);ch=faixa(ru(.05),6000,14000)*np.exp(-T(.05)*80);bx=lambda f:(lambda t:(np.sin(2*np.pi*f*t)+.35*np.sin(4*np.pi*f*t)+.2*np.sin(6*np.pi*f*t))*np.exp(-t*7)*np.clip(t/.005,0,1))(T(.35))
    for k in range(n):
        c=A[(k//4)%4];poe(k*b,ki,.9) if k%2==0 else poe(k*b,pa,.45);poe(k*b+b/2,ch,.3);poe(k*b,bx(c[0]/2 if k%2==0 else c[2]/4),.55)
        if k%2:[poe(k*b,pi(f,.22,15,.2),.13) for f in c]
        poe(k*b+b/2,pi(c[1],.18,18,.2),.12)
    for i in range(128):
        f=(M if (i//32)%2==0 else M2)[i%32]
        if f:poe(i*b/2,pi(f,.45,8,.45),.26)
    m=int(D*SR);o[:len(o)-m]+=o[m:];salva('musica',o[:m],.8,4)
main();print(len(os.listdir(O)),sum(os.path.getsize(O+f) for f in os.listdir(O))//1024,'KB')
