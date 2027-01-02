# sons sintetizados do zero
import numpy as np,subprocess,os
from scipy.signal import butter,sosfilt,fftconvolve
SR=44100;O=os.path.dirname(os.path.abspath(__file__))+'/sons/';rg=np.random.default_rng(4);t_=lambda d:np.arange(int(SR*d))/SR
def fil(x,lo,hi=None,o=2):return sosfilt(butter(o,[lo,hi] if hi else lo,'band' if hi else 'low',fs=SR,output='sos'),x)
ru=lambda d:rg.standard_normal(int(SR*d));env=lambda d,a,k:np.minimum(1,t_(d)/a)*np.exp(-t_(d)*k)
def var(f0,f1,d,k=1):f=f0*(f1/f0)**((t_(d)/d)**k);return 2*np.pi*np.cumsum(f)/SR
def sala(x,d=.5,m=.2):
    n=int(SR*d);h=ru(d)*np.exp(-t_(d)*9/d)*.05;y=fftconvolve(np.pad(x,(0,n)),h)[:len(x)+n];return np.pad(x,(0,n))+y*m*4
def som(a,b,t):
    n=int(SR*t);L=max(len(a),n+len(b));o=np.zeros(L);o[:len(a)]+=a;o[n:n+len(b)]+=b;return o
def salva(n,x,v=.89,q=5):
    x=x/np.abs(x).max()*v;f=min(200,len(x)//8)
    if n not in('serra','musica'):x[-f:]*=np.linspace(1,0,f)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a',str(q),O+n+'.ogg'],input=x.astype('f4').tobytes(),check=True)
# serra: dentes raspando gelatina, emenda em laco
d=1.6;t=t_(d);den=np.abs(np.sin(np.pi*t*17.5));x=fil(ru(d),900,5200)*den**.6*.8+fil(ru(d),180,700)*(.4+.6*den)*1.1+.25*np.sign(np.sin(2*np.pi*95*t))*den+.12*np.sin(2*np.pi*(2300+120*np.sin(2*np.pi*17.5*t))*t)*den;f=int(.05*SR);x[:f]=x[:f]*np.linspace(0,1,f)+x[-f:]*np.linspace(1,0,f);salva('serra',np.tanh(x[:-f]*1.2))
# gosma: bolhas molhadas
x=np.zeros(int(SR*.7));
for i in range(26):
    a=rg.uniform(0,.45);q=rg.uniform(.03,.09);b=np.sin(var(rg.uniform(180,520),rg.uniform(500,1500),q))*np.sin(np.pi*t_(q)/q)*rg.uniform(.3,1);n=int(a*SR);x[n:n+len(b)]+=b
salva('gosma',x+fil(ru(.7),200,1100)*env(.7,.01,7)*1.2)
b=np.sin(var(160,34,.8,.5))*env(.8,.002,5)*1.4+fil(ru(.8),1400)*env(.8,.001,22)+fil(ru(.8),2500,7000)*env(.8,.001,60)*.5;salva('baque',sala(np.tanh(b*1.5),.7,.25))
x=sum(a*np.sin(2*np.pi*f*t_(1.3)*(1+.0004*i))*np.exp(-t_(1.3)*k) for i,(f,a,k) in enumerate(((1870,.7,5),(2940,.8,6),(4210,.6,7),(5630,.5,9),(7350,.35,12))));salva('lamina',sala(x+fil(ru(1.3),5000,12000)*env(1.3,.003,24)*1.1,.6,.3))
d=.42;w=np.sin(np.pi*t_(d)/d)**2;n=ru(d);y=fil(n,300,1200)*np.linspace(1,.2,len(w))+fil(n,1200,5200)*np.linspace(.1,1,len(w));salva('vush',y*w)
x=som(fil(ru(.16),2600,9000)*env(.16,.05,6)*1.3,sum(np.sin(2*np.pi*f*t_(.25))*np.exp(-t_(.25)*26) for f in(2500,3900,6100))*.5+fil(ru(.25),3000,11000)*env(.25,.001,40)*1.2,.12);salva('tesoura',x)
# vozes: bonequinho gritando
def voz(f0,d,F,k=9,rou=.15):
    t=t_(d);f=f0(t/d)*(1+.03*np.sin(2*np.pi*k*t));ph=2*np.pi*np.cumsum(f)/SR;s=(2*((ph/(2*np.pi))%1)-1)*(1-rou)+rg.standard_normal(len(t))*rou;return sum(a*fil(s,c*.82,c*1.18) for c,a in F)
salva('grito',np.tanh(voz(lambda u:620+420*np.sin(np.pi*np.minimum(1,u*1.3))-120*u,.62,((950,1),(1500,.9),(2900,.5)),13,.22)*3)*env(.62,.02,1.2)*np.minimum(1,(.62-t_(.62))/.08))
salva('susto',voz(lambda u:420+560*u**.5,.34,((700,1),(1150,.9),(2600,.4)),7)*np.sin(np.pi*t_(.34)/.34)**.5)
salva('hm',som(voz(lambda u:330-60*u,.16,((420,1),(1100,.4)))*np.sin(np.pi*t_(.16)/.16),voz(lambda u:300+120*u,.2,((420,1),(1200,.4)))*np.sin(np.pi*t_(.2)/.2),.2))
salva('relincho',np.tanh(voz(lambda u:900-420*u+130*np.sin(2*np.pi*u*9),.9,((900,1),(1700,1),(3100,.6)),16,.25)*3)*env(.9,.03,1.6))
p=np.sin(var(300,1500,.09))*env(.09,.002,10);salva('estouro',som(p,np.sin(var(900,160,.22))*env(.22,.002,14)+fil(ru(.22),800,5000)*env(.22,.002,24),.05))
salva('fio',np.sin(var(900,260,.12)+6*np.sin(2*np.pi*40*t_(.12)))*env(.12,.002,20))
sino=lambda f,d=1.5:sum(a*np.sin(2*np.pi*f*m*t_(d))*np.exp(-t_(d)*k) for m,a,k in((1,1,3),(2,.6,4),(2.76,.45,6),(5.4,.25,9)));salva('sino',sala(som(som(sino(784),sino(988),.05),sino(1319),.1),.6,.25))
d=1.1;u=t_(d)/d;salva('carga',(np.sin(var(90,760,d,2))*.7+np.sin(var(180,1530,d,2))*.35+fil(ru(d),600,4000)*u**2*.9)*u**1.3)
x=np.sin(var(120,30,1,.4))*env(1,.001,4)*1.6+fil(ru(1),900)*env(1,.001,8)*1.8+fil(ru(1),2000,8000)*env(1,.001,30);salva('canhao',sala(np.tanh(x*2),.9,.35))
salva('passo',np.sin(var(260,90,.1))*env(.1,.001,30)+fil(ru(.1),1500)*env(.1,.001,60)*.6);salva('tempo',sala(som(som(sino(311,1.2)*.5,np.sin(var(900,80,.9))*env(.9,.01,3),0),fil(ru(.9),200,900)*env(.9,.02,4)*.6,0),.9,.4))
salva('moeda',som(sino(1568,.5),sino(2093,.6),.07));salva('clique',np.sin(var(700,420,.06))*env(.06,.001,45));salva('pega',np.sin(var(420,780,.09))*env(.09,.002,25));salva('xeque',som(sino(466,.9),sino(440,1),.14))
ac=lambda L,d:sum(sino(f,d) for f in L);salva('vitoria',sala(som(som(som(ac((523,),.5),ac((659,),.5),.12),ac((784,),.5),.24),ac((1047,1319,1568),1.6),.38),.7,.3));salva('derrota',sala(som(som(ac((392,),.6),ac((349,),.6),.22),ac((262,311),1.5),.46),.7,.3))
# golpes especiais
b=fil(ru(.5),500,3800)*env(.5,.001,26)*2+np.sin(var(210,70,.5,.5))*env(.5,.001,12)*1.3;salva('palma',sala(np.tanh(b*1.6),.8,.3))
x=fil(ru(1.1),250,2600)*env(1.1,.03,4.2)*1.3+np.sin(var(150,50,1.1,.5))*env(1.1,.002,9)
for i in range(30):
    a=rg.uniform(.05,.85);q=rg.uniform(.03,.08);b=np.sin(var(rg.uniform(400,900),rg.uniform(900,2200),q))*np.sin(np.pi*t_(q)/q)*rg.uniform(.1,.4);n=int(a*SR);x[n:n+len(b)]+=b
salva('agua',sala(np.tanh(x*1.3),.7,.25))
# musica: batida pesada com sino, 16 compassos em 120, emenda no laco
bt=60/124;C=4*bt;N=int(SR*C*16);m=np.zeros(N+SR*3)
def poe(x,t,v=1):n=int(t*SR);m[n:n+len(x)]+=x[:len(m)-n]*v
bu=np.tanh(np.sin(var(190,42,.32,.45))*env(.32,.001,8)*2.2);cx=fil(ru(.2),900,7500)*env(.2,.001,20)+np.sin(var(330,190,.2))*env(.2,.001,26)*.7;ch=fil(ru(.05),7000,14000)*env(.05,.001,70)
RZ=[43.65,43.65,51.91,38.89];nt=lambda k:440*2**((k-69)/12);ME=[[72,0,75,72,0,79,77,75],[72,0,75,72,0,80,79,75],[72,0,75,79,0,82,80,79],[74,0,77,74,0,79,77,74]]
def vaca(k,d=.2):f=nt(k);s=np.sign(np.sin(2*np.pi*f*t_(d)))*.5+np.sign(np.sin(2*np.pi*f*1.504*t_(d)))*.4;return fil(s,500,4200)*env(d,.002,15)
def baixo(f,d):t=t_(d);return np.tanh((np.sin(2*np.pi*f*t)+.5*np.sin(4*np.pi*f*t)+.25*np.sign(np.sin(2*np.pi*f*t)))*2)*np.minimum(1,(d-t)/.03)*env(d,.005,1.2)
for c in range(16):
    T=c*C;f=RZ[c%4];cheio=4<=c<12
    for b in(0,1.5,2.5) if c%2==0 else(0,.75,2.5,3.25):poe(bu,T+b*bt,.85);poe(baixo(f,bt*.7),T+b*bt,.42)
    for b in(1,3):poe(cx,T+b*bt,.5)
    for i in range(8 if not cheio else 16):poe(ch,T+i*C/(8 if not cheio else 16),.22 if i%2 else .34)
    if c>=2:
        for i,k in enumerate(ME[c%4]):
            if k:poe(vaca(k+(12 if cheio and i%3==2 else 0)),T+i*bt/2,.20 if cheio else .14)
    for k in((48,55,60,63),(48,56,60,63),(51,55,58,63),(50,55,58,62))[c%4]:
        t=t_(C);poe(fil(sum(((nt(k)*q*t)%1)*2-1 for q in(.996,1.004)),900)*np.minimum(1,t/.3)*np.minimum(1,(C-t)/.3),T,.035)
m[:SR*3]+=m[N:N+SR*3];salva('musica',np.tanh(m[:N]*.9),.8,4)
print(sorted(os.listdir(O)),sum(os.path.getsize(O+f) for f in os.listdir(O))//1024,'KB')
