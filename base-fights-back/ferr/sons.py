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
def main():
    salva('soco',sala(soma(.7,(0,pedra(.4,20)),(0,1.1*grave(180,60,.5,11)),(.01,.6*madeira(170)))))
    salva('pancada',sala(soma(1.4,(0,1.3*pedra(.7,9)),(0,1.8*grave(170,34,1.2,4)),(.015,.8*madeira(120,.6,10)),(.09,.5*pedra(.4,16))),.35,1.4))
    salva('terra',sala(soma(1.8,(0,2*grave(120,28,1.6,3)),(0,faixa(ru(1.4),50,700)*env(T(1.4),.004,4)),(.12,.5*pedra(.5)),(.21,.35*pedra(.4))),.35,1.5))
    salva('madeira',sala(soma(1.0,(0,madeira(150,.6,9)),(.05,.8*madeira(210)),(.11,.6*madeira(320)),(.2,.5*madeira(260)),(.0,.8*grave(150,55,.4,12)))))
    salva('defesa',sala(soma(.9,(0,madeira(240,.5,10)),(0,.7*sino(520,.8,8)),(0,.8*grave(200,80,.4,12)))))
    salva('vento',sopro(.42,250,2600));salva('passo',sala(soma(.6,(0,1.6*grave(110,40,.5,9)),(.02,.4*madeira(140,.3,20)),(0,.4*faixa(ru(.4),100,900)*env(T(.4),.004,14)))),.8)
    salva('range',sala(soma(2.6,(0,rangido(1.5,26,48)),(.7,.8*rangido(1.6,38,70)),(1.1,.5*madeira(130,.6,8)),(1.7,.6*madeira(95,.6,8)))))
    salva('rugido',sala(rugido(1.7,74)+.3*soma(1.7,(0,rangido(1.6,40,70))),.4,1.6));salva('fogo',fogo(1.9))
    for n,f,g in (('av_vermelho',(196,185),.5),('av_amarelo',(392,523),.4),('av_azul',(330,440,660),.4),('av_roxo',(233,220,208),.5)):salva(n,sala(soma(1.1,*[(i*.13,sino(q,.7,5)+.5*np.sign(np.sin(2*np.pi*q*.5*T(.7)))*np.exp(-T(.7)*9)) for i,q in enumerate(f)])),.8)
    salva('gongo',sala(sino(98,3,1.1)+.6*grave(130,40,3,3),.4,1.8));salva('tonto',soma(1.2,*[(i*.14,.8*sino(880+120*np.sin(i*2.2),.4,9)) for i in range(7)]),.6)
    salva('corrida',sala(soma(1.1,*[(i*.09,(.5+.06*i)*(pedra(.2,30)+grave(130,60,.2,20))) for i in range(10)])));salva('tiro',soma(.4,(0,sopro(.3,300,1800)),(0,.8*grave(240,90,.25,18))),.7)
    salva('facho',sala(varre(T(.8),1800,240,5)*env(T(.8),.01,4)+.5*faixa(ru(.8),1500,7000)*env(T(.8),.01,6),.4));t=T(.9);salva('ops',np.sin(2*np.pi*np.cumsum(330*2**(-1.1*t/.9)*(1+.05*np.sin(t*42)))/SR)*(1+.3*np.sin(t*42))*np.clip((.9-t)/.2,0,1)*np.clip(t/.02,0,1),.6)
    salva('clique',madeira(520,.12,45),.6);salva('cheia',sala(soma(1.4,*[(i*.09,sino(f,.9,5)) for i,f in enumerate((392,494,587,784))])),.7)
    mel=lambda L,k=4:soma(sum(d for _,d in L)+1.6,*[(sum(d for _,d in L[:i]),sino(f,1.3,k)+.5*np.tanh(3*np.sin(2*np.pi*f*.5*T(1.0)))*env(T(1.0),.01,3.5).tolist()[0:0] if False else sino(f,1.3,k)) for i,(f,_) in enumerate(L)])
    salva('vitoria',sala(mel([(392,.16),(523,.16),(659,.16),(784,.34),(659,.16),(784,.6)])+0,.35));salva('derrota',sala(mel([(392,.3),(349,.3),(311,.3),(262,.8)],2.4),.4))
    # tambores da noite: 8 compassos, 132 bpm, volta sem emenda
    b=60/132;n=32;D=n*b;o=np.zeros(int(D*SR)+SR*3)
    def poe(t0,x,g):i=int(t0*SR);o[i:i+len(x)]+=x*g
    tb=grave(120,46,.6,8)+.3*pedra(.3,30)*0 if False else grave(120,46,.6,8);tm=grave(230,110,.35,13);ma=madeira(420,.15,40);ch=faixa(ru(.09),5000,14000)*np.exp(-T(.09)*55)
    for k in range(n*4):
        c=k%16;t0=k*b/4;hu=r.uniform(.85,1.1)
        if c in (0,6,8,14):poe(t0,tb,1.*hu)
        if c in (3,4,11,12) or (k%64>55 and c%2==0):poe(t0,tm,.55*hu)
        if c in (4,12):poe(t0,ma,.5)
        if c%2==0:poe(t0,ch,.16*hu)
        if c in (7,15):poe(t0,ma,.22)
    tb2=lambda f,d:(lambda t:(np.tanh(2.2*np.sin(2*np.pi*f*t)+.8*np.sin(4*np.pi*f*t)))*np.clip(t/.01,0,1)*np.exp(-t*3.2)*np.clip((d-t)/.03,0,1))(T(d))
    for c in range(8):
        f=[55,55,65.4,49,55,55,73.4,82.4][c]
        for q in (0,.75,1.5,2,2.75,3.5):poe((c*4+q)*b,tb2(f*(1 if q!=3.5 else 1.5),b*.7),.34)
        for q,m in ((0,4),(1.5,4.76),(2.5,6)) if c%2==0 else ((0,5.99),(1,5.34),(2,4.76)):poe((c*4+q)*b,sino(f*m if c<4 else f*m*.5*2,1.2,4),.11)
    m=int(D*SR);o[:len(o)-m]+=o[m:];salva('noite',o[:m],.8,4)
main();print(len(os.listdir(O)),sum(os.path.getsize(O+f) for f in os.listdir(O))//1024,'KB')
