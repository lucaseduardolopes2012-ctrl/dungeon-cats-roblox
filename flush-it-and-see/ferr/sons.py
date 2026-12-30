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
def bolha(f,d=.16):t=T(d);return np.sin(2*np.pi*np.cumsum(f*(1+1.6*t/d))/SR)*np.sin(np.pi*t/d)**.8
def buzina(f,d=.22,k=6):t=T(d);x=np.tanh(2.6*np.sin(2*np.pi*f*t)+1.1*np.sin(4*np.pi*f*t+.4));return faixa(x,90,2200)*np.clip(t/.012,0,1)*np.exp(-t*k)
def main():
    salva('soco',sala(soma(.6,(0,1.2*grave(210,70,.4,13)),(0,.7*pedra(.25,34)),(.01,.8*sino(640,.4,16)),(.02,.5*bolha(300,.12)))))
    salva('pancada',sala(soma(1.2,(0,1.7*grave(180,40,1.,5)),(0,pedra(.5,13)),(.01,.9*sino(420,.8,8)),(.06,.7*bolha(220,.2))),.3,1.1))
    salva('estouro',sala(soma(1.6,(0,1.6*grave(150,34,1.2,4)),*[(.02+r.rand()*.5,.55*sino(1500+r.rand()*2600,.4,16)) for _ in range(16)],(0,1.1*faixa(ru(1.2),300,5200)*env(T(1.2),.004,5)),*[(.1+i*.07,.5*bolha(200+60*(i%4),.14)) for i in range(7)]),.3,1.2))
    t=T(3.2);w=faixa(ru(3.2),160,2600)*np.clip(t/.25,0,1)*np.clip((3.2-t)/.9,0,1)*(1+.4*np.sin(2*np.pi*np.cumsum(3+3*t)/SR));salva('descarga',soma(3.5,(0,.8*madeira(180,.3,20)),(.05,2.2*w),*[(1.5+i*.12,.8*bolha(130+r.rand()*150,.2)) for i in range(13)],(0,1.4*faixa(w,50,300))),.85)
    salva('range',rangido(.6,60,110),.6);salva('rugido',sala(rugido(1.5,86)+.8*soma(1.5,*[(i*.1,bolha(110+r.rand()*90,.2)) for i in range(12)]),.35,1.3));salva('vento',sopro(.3,300,2800),.7);salva('pulo',varre(T(.35),240,620,7)*env(T(.35),.01,7),.6);salva('baque',sala(soma(.9,(0,1.8*grave(130,36,.8,6)),(0,.8*pedra(.4,16)),(.03,.4*sino(300,.5,12)))))
    salva('plim',sala(soma(.9,(0,sino(1046,.8,6)),(.06,.7*sino(1568,.7,7)))),.7);salva('moeda',soma(.5,(0,sino(1318,.3,14)),(.07,sino(1760,.4,10))),.6);salva('compra',sala(soma(1.1,*[(i*.07,sino(f,.7,7)) for i,f in enumerate((523,659,784,1046))])),.7);salva('clique',madeira(620,.1,50),.5)
    fan=lambda L,k=4.5:soma(L[-1][0]+1.5,*[(a,soma(1.2,(0,buzina(f*.5,.5,k)),(0,.6*sino(f,1.2,4)))) for a,f in L]);salva('raro',sala(fan([(0,523),(.12,659),(.24,784),(.4,1046)]),.3,1.2),.8);salva('secreto',sala(fan([(0,392),(.14,523),(.28,659),(.42,784),(.62,1046),(.62,1318),(.62,784)],2.6),.4,1.8),.9)
    t=T(.8);salva('nojo',sala(soma(1.1,(0,np.tanh(3*np.sin(2*np.pi*np.cumsum(92-34*t/.8+14*np.sin(t*58))/SR))*np.clip(t/.02,0,1)*np.clip((.8-t)/.15,0,1)),(.75,bolha(260,.2)))),.7);salva('dor',soma(.5,(0,grave(260,90,.4,12)),(0,.7*buzina(180,.3,9))),.8);salva('morte',sala(soma(1.8,*[(i*.22,buzina(f,.4 if i<3 else .9,3)) for i,f in enumerate((294,277,262,196))],(1.,bolha(140,.3)),(1.25,bolha(110,.3)))),.8);salva('gongo',sala(sino(130,2.4,1.4)+.7*grave(120,40,2.4,3),.4,1.6),.85)
    # musica: tuba boba + pizzicato + palmas, 16 compassos em 116 bpm
    B=60/116;L=[];N=lambda n:440*2**((n-69)/12);ac=[(48,52,55),(45,48,52),(41,45,48),(43,47,50)]*3+[(45,48,52),(41,45,48),(43,47,50),(48,52,55)]
    mel=[(0,76),(.75,79),(1.5,76),(2.5,72),(3,74)],[(0,72),(.75,76),(1.5,72),(2.5,69),(3,71)],[(0,69),(.75,72),(1.5,77),(2.5,76),(3,74)],[(0,74),(.5,71),(1,74),(1.5,79),(2.5,77),(3.25,74)]
    for c in range(16):
        a=ac[c];t0=c*4*B
        for q,n in ((0,a[0]-12),(2,a[2]-24 if a[2]-24>=30 else a[2]-12)):L.append((t0+q*B,1.0*buzina(N(n),.34,5)))
        for q in (1,3):[L.append((t0+q*B,.22*sino(N(n+12),.35,13))) for n in a];L.append((t0+q*B,.30*faixa(ru(.12),900,5200)*env(T(.12),.001,34)))
        for q in np.arange(0,4,.5):L.append((t0+q*B,.09*faixa(ru(.05),5000,12000)*env(T(.05),.001,80)))
        if c>=4 or c%2==0:
            for q,n in mel[c%4]:L.append((t0+q*B,.42*madeira(N(n+(12 if 8<=c<12 else 0)),.4,11)+.16*sino(N(n),.4,10)))
        if c%4==3:L+=[(t0+(2.5+i*.25)*B,.35*bolha(200+80*i,.15)) for i in range(4)]
    tot=64*B;x=soma(tot+1,*L);n=int(tot*SR);y=x[:n].copy();y[:len(x)-n]+=x[n:]
    y=np.tanh(y/abs(y).max()*1.6);y=y/abs(y).max()*.8;p=subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4',O+'musica.ogg'],input=(y*32767).astype('<i2').tobytes())
main()
