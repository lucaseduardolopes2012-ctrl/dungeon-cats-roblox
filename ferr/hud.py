# arte do painel e do mapa: metal dourado com orelhinhas, veludo roxo e pergaminho. Tudo desenhado aqui, em folhas de 1024
import cairocffi as C,numpy as np,cv2,json,math
R='/home/claude/gatos/roblox/';IM=R+'imagens/';H={};PI=math.pi
hx=lambda h,a=1.:tuple(int(h[i:i+2],16)/255 for i in (1,3,5))+(a,)
def tela(w,h):s=C.ImageSurface(C.FORMAT_ARGB32,w,h);return s,C.Context(s)
def lin(x0,y0,x1,y1,L):
    g=C.LinearGradient(x0,y0,x1,y1)
    for t,c in L:g.add_color_stop_rgba(t,*c)
    return g
def rad(x,y,r,L,fx=None,fy=None):
    g=C.RadialGradient(fx if fx is not None else x,fy if fy is not None else y,0,x,y,r)
    for t,c in L:g.add_color_stop_rgba(t,*c)
    return g
OURO=[(0,hx('#fff3b8')),(.28,hx('#ffd04a')),(.52,hx('#d98f1e')),(.70,hx('#a85f14')),(.86,hx('#f0b83a')),(1,hx('#8a4a12'))];TI='#241038'
def ouro(k,cam,w,y0,y1,f=1.): # traco de metal: contorno escuro, dourado em degrade, risco de luz
    k.set_line_join(C.LINE_JOIN_ROUND);k.set_line_cap(C.LINE_CAP_ROUND);cam(k);k.set_source_rgba(*hx(TI));k.set_line_width(w+6*f);k.stroke();cam(k);k.set_source(lin(0,y0,0,y1,OURO));k.set_line_width(w);k.stroke();cam(k);k.set_source_rgba(1,.98,.82,.75);k.set_line_width(max(1.2,w*.16));k.save();k.translate(-w*.10,-w*.18);k.stroke();k.restore()
def rr(k,x,y,w,h,r):k.new_sub_path();k.arc(x+w-r,y+r,r,-PI/2,0);k.arc(x+w-r,y+h-r,r,0,PI/2);k.arc(x+r,y+h-r,r,PI/2,PI);k.arc(x+r,y+r,r,PI,1.5*PI);k.close_path()
def orelha(k,x,y,z,l): # orelhinha de gato dourada
    def c(k):k.move_to(x-l*z*.55,y);k.curve_to(x-l*z*.45,y-z*.55,x-l*z*.10,y-z*1.05,x+l*z*.10,y-z*1.12);k.curve_to(x+l*z*.42,y-z*.80,x+l*z*.60,y-z*.35,x+l*z*.62,y+z*.10);k.close_path()
    c(k);k.set_source_rgba(*hx(TI));k.set_line_width(7);k.set_line_join(C.LINE_JOIN_ROUND);k.stroke_preserve();k.set_source(lin(0,y-z*1.1,0,y+z*.1,OURO));k.fill()
    k.save();k.translate(x+l*z*.06,y-z*.10);k.scale(.52,.55);k.translate(-x,-y);c(k);k.restore();k.set_source(lin(0,y-z*.7,0,y,[(0,hx('#ff9ac4')),(1,hx('#a83a78'))]));k.fill()
def pata(k,x,y,z,f): # almofada e quatro dedinhos
    for a,b,rx,ry,g in ((0,.24,.34,.27,0),(-.36,-.05,.125,.165,-.35),(-.135,-.30,.13,.18,-.10),(.135,-.30,.13,.18,.10),(.36,-.05,.125,.165,.35)):
        k.save();k.translate(x+a*z,y+b*z);k.rotate(g);k.scale(rx*z,ry*z);k.arc(0,0,1,0,2*PI);k.restore()
        if a==0:
            k.new_sub_path()
    f(k)
def patinha(k,x,y,z,cheia):
    pata(k,x,y,z,lambda k:(k.set_source_rgba(*hx(TI)),k.set_line_width(z*.20),k.set_line_join(C.LINE_JOIN_ROUND),k.stroke()));pata(k,x,y,z,lambda k:(k.set_source(lin(0,y-z*.5,0,y+z*.5,OURO)),k.set_line_width(z*.115),k.stroke()))
    if cheia:
        pata(k,x,y,z,lambda k:(k.set_source(rad(x-z*.08,y-z*.12,z*.75,[(0,hx('#ff8fa0')),(.35,hx('#ff3f63')),(.75,hx('#c8123f')),(1,hx('#7a0830'))])),k.fill()))
        for a,b,s in ((-.12,.12,.10),(-.40,-.12,.045),(-.18,-.38,.05),(.09,-.38,.05),(.31,-.12,.045)):
            k.save();k.translate(x+a*z,y+b*z);k.rotate(-.5);k.scale(s*z*1.5,s*z*.8);k.arc(0,0,1,0,2*PI);k.restore();k.set_source_rgba(1,.93,.93,.80);k.fill()
    else:pata(k,x,y,z,lambda k:(k.set_source(lin(0,y-z*.5,0,y+z*.5,[(0,hx('#140822')),(1,hx('#3a2158'))])),k.fill()))
VEL=[(0,hx('#4a2a78',.94)),(.5,hx('#2c1650',.94)),(1,hx('#1a0b34',.96))]
A=[]
class Folha:
    def __init__(s,n):s.n=n;s.s,s.k=tela(1024,1024);s.x=s.y=2;s.l=0;A.append(s)
    def poe(s,nome,w,h,f):
        if s.x+w>1022:s.x=2;s.y+=s.l+4;s.l=0
        assert s.y+h<=1022,(nome,s.y+h);s.k.save();s.k.rectangle(s.x,s.y,w,h);s.k.clip();s.k.translate(s.x,s.y);f(s.k,w,h);s.k.restore();H[nome]=[s.n,s.x,s.y,w,h];s.x+=w+4;s.l=max(s.l,h)
a=Folha('hud0')
def medal(k,w,h):
    x,y,q=w/2,h/2+16,w*.385;orelha(k,x-q*.62,y-q*.70,58,-1);orelha(k,x+q*.62,y-q*.70,58,1);k.arc(x,y,q,0,2*PI);k.set_source(rad(x,y,q,[(0,hx('#8a5ad0')),(.6,hx('#472a86')),(1,hx('#1c0d3a'))]));k.fill()
    ouro(k,lambda k:(k.new_path(),k.arc(x,y,q,0,2*PI)),17,y-q,y+q);k.arc(x,y,q-13,0,2*PI);k.set_source_rgba(1,.86,.45,.55);k.set_line_width(2);k.stroke()
    for i in range(12):
        t=i*PI/6;k.arc(x+math.cos(t)*q,y+math.sin(t)*q,3.4,0,2*PI);k.set_source_rgba(*hx('#7a3f10'));k.fill()
    k.save();k.translate(x,y+q);k.move_to(0,-15);k.line_to(15,0);k.line_to(0,17);k.line_to(-15,0);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(7);k.stroke_preserve();k.set_source(lin(-12,-12,12,14,[(0,hx('#ffb0d8')),(.4,hx('#ff4a90')),(1,hx('#8a0f50'))]));k.fill();k.restore()
a.poe('medal',300,310,medal)
def cheia(v):return lambda k,w,h:patinha(k,w/2,h/2+4,w*.80,v)
a.poe('vida',110,110,cheia(True));a.poe('vazia',110,110,cheia(False))
def faixa(k,w,h,parte,r=None,cor=VEL,g=9): # placa de veludo: ponta esquerda, meio e ponta direita
    r=r or h*.40;W=900;x0={'e':0,'m':-300,'d':w-W}[parte];y0,y1=10,h-10;k.translate(x0,0);rr(k,12,y0,W-24,y1-y0,r);k.set_source(lin(0,y0,0,y1,cor));k.fill();rr(k,20,y0+7,W-40,(y1-y0)*.34,r*.6);k.set_source(lin(0,y0,0,y0+(y1-y0)*.4,[(0,(1,1,1,.20)),(1,(1,1,1,.02))]));k.fill();ouro(k,lambda k:(k.new_path(),rr(k,12,y0,W-24,y1-y0,r)),g,y0,y1)
    if parte!='m' and h>80:
        for s in (-1,1):
            x=W/2+s*(W/2-13);k.arc(x,h/2,8,0,2*PI);k.set_source_rgba(*hx(TI));k.fill();k.arc(x,h/2,5.5,0,2*PI);k.set_source(rad(x,h/2,6,[(0,hx('#ffc0de')),(1,hx('#c81f6a'))]));k.fill()
for p,w in (('e',70),('m',40),('d',70)):a.poe('fx_'+p,w,104,lambda k,w,h,p=p:faixa(k,w,h,p))
for p,w in (('e',44),('m',30),('d',44)):a.poe('pl_'+p,w,72,lambda k,w,h,p=p:faixa(k,w,h,p,None,[(0,hx('#3a2160',.86)),(1,hx('#160a2c',.90))],5))
def anel(k,w,h):
    x=w/2;q=w*.42;ouro(k,lambda k:(k.new_path(),k.arc(x,x,q,0,2*PI)),15,x-q,x+q);k.arc(x,x,q-11,0,2*PI);k.set_source_rgba(0,0,.05,.55);k.set_line_width(5);k.stroke()
    for i in range(4):
        t=i*PI/2+PI/4;k.save();k.translate(x+math.cos(t)*q,x+math.sin(t)*q);k.rotate(t+PI/2);k.move_to(0,-11);k.line_to(8,0);k.line_to(0,11);k.line_to(-8,0);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(5);k.stroke_preserve();k.set_source(lin(0,-10,0,10,[(0,hx('#ffe9f4')),(.5,hx('#ff5aa0')),(1,hx('#8a0f50'))]));k.fill();k.restore()
a.poe('anel',260,260,anel)
def fundo(k,w,h):x=w/2;k.arc(x,x,w*.47,0,2*PI);k.set_source(rad(x,x,w*.5,[(0,(1,1,1,1)),(.55,(.80,.80,.80,1)),(1,(.36,.36,.36,1))],x-w*.10,x-w*.18));k.fill()
a.poe('fundo',200,200,fundo)
def vidro(k,w,h):
    x=w/2;k.save();k.arc(x,x,w*.44,0,2*PI);k.clip();k.save();k.translate(x,h*.20);k.scale(1,.62);k.arc(0,0,w*.40,0,2*PI);k.restore();k.set_source(lin(0,0,0,h*.46,[(0,(1,1,1,.50)),(1,(1,1,1,.03))]));k.fill();k.restore()
a.poe('vidro',200,200,vidro)
def joy(k,w,h):
    x=w/2;q=w*.43;k.arc(x,x,q,0,2*PI);k.set_source(rad(x,x,q,[(0,hx('#1a0b34',.18)),(.7,hx('#1a0b34',.38)),(1,hx('#1a0b34',.62))]));k.fill();ouro(k,lambda k:(k.new_path(),k.arc(x,x,q,0,2*PI)),7,x-q,x+q)
    for i in range(4):
        t=i*PI/2;k.save();k.translate(x+math.cos(t)*q*.78,x+math.sin(t)*q*.78);k.rotate(t);k.move_to(15,0);k.curve_to(6,-6,-4,-14,-9,-17);k.line_to(-3,0);k.line_to(-9,17);k.curve_to(-4,14,6,6,15,0);k.close_path();k.set_source(lin(-9,0,15,0,[(0,hx('#ffd04a',.5)),(1,hx('#fff3b8',.95))]));k.fill();k.restore()
a.poe('joy',300,300,joy)
def pino(k,w,h):
    x=w/2;q=w*.40;k.arc(x,x,q,0,2*PI);k.set_source(rad(x,x,q,[(0,hx('#a878f0')),(.6,hx('#5a34a8')),(1,hx('#26124e'))],x-q*.2,x-q*.35));k.fill();ouro(k,lambda k:(k.new_path(),k.arc(x,x,q,0,2*PI)),9,x-q,x+q)
a.poe('pino',150,150,pino)
def pausa(k,w,h):
    pino(k,w,h);x=w/2
    for s in (-1,1):rr(k,x+s*15-7.5,x-23,15,46,6);k.set_source_rgba(*hx(TI));k.set_line_width(6);k.stroke_preserve();k.set_source(lin(0,x-23,0,x+23,OURO[:4]));k.fill()
a.poe('pausa',150,150,pausa)
b=Folha('hud1')
BW,BH=880,150
def moldura(k,w,h): # barra do chefe: janela vazada no meio
    y0,y1=62,112;cam=lambda k:(k.new_path(),k.move_to(70,y0),k.line_to(w-70,y0),k.line_to(w-30,(y0+y1)/2),k.line_to(w-70,y1),k.line_to(70,y1),k.line_to(30,(y0+y1)/2),k.close_path())
    ouro(k,cam,12,y0-6,y1+6)
    for s,x in ((-1,30),(1,w-30)):
        y=(y0+y1)/2;k.save();k.translate(x,y);k.scale(s,1);k.move_to(26,0);k.curve_to(8,-20,-6,-26,-18,-30);k.curve_to(-10,-12,-10,12,-18,30);k.curve_to(-6,26,8,20,26,0);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(6);k.stroke_preserve();k.set_source(lin(0,-30,0,30,OURO));k.fill();k.arc(-8,0,8,0,2*PI);k.set_source_rgba(*hx(TI));k.fill();k.arc(-8,0,5.5,0,2*PI);k.set_source(rad(-8,0,6,[(0,hx('#ffc0de')),(1,hx('#c81f6a'))]));k.fill();k.restore()
    x=w/2
    for s in (-1,1):
        k.save();k.translate(x+s*46,y0-2);k.scale(s,1);k.move_to(0,0);k.curve_to(24,-26,70,-20,96,-4);k.curve_to(70,-8,40,-4,22,6);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(5);k.stroke_preserve();k.set_source(lin(0,-24,0,6,OURO));k.fill();k.restore()
    orelha(k,x-26,36,30,-1);orelha(k,x+26,36,30,1);k.arc(x,56,37,0,2*PI);k.set_source(rad(x,56,37,[(0,hx('#a03058')),(.7,hx('#5a1238')),(1,hx('#2a0820'))]));k.fill();ouro(k,lambda k:(k.new_path(),k.arc(x,56,37,0,2*PI)),9,19,93)
b.poe('barra',BW,BH,moldura)
def cama(k,w,h): # fundo escuro da barra, por baixo da vida
    y0,y1=62,112;k.move_to(70,y0);k.line_to(w-70,y0);k.line_to(w-30,87);k.line_to(w-70,y1);k.line_to(70,y1);k.line_to(30,87);k.close_path();k.set_source(lin(0,y0,0,y1,[(0,hx('#0c0418',.95)),(1,hx('#3a1848',.92))]));k.fill()
b.poe('cama',BW,BH,cama)
def cheio(k,w,h):k.rectangle(0,0,w,h);k.set_source(lin(0,0,0,h,[(0,(1,1,1,1)),(.34,(.94,.94,.94,1)),(.36,(.76,.76,.76,1)),(1,(.50,.50,.50,1))]));k.fill()
b.poe('cheio',60,60,cheio)
rs=np.random.RandomState(3)
def rabisco(pts,z):return [(x+rs.uniform(-z,z),y+rs.uniform(-z,z)) for x,y in pts]
def sala(tipo): # comodo desenhado a tinta no pergaminho
    def f(k,w,h):
        x0,y0,x1,y1=13,13,w-13,h-13;P=[]
        for (ax,ay),(bx,by) in (((x0,y0),(x1,y0)),((x1,y0),(x1,y1)),((x1,y1),(x0,y1)),((x0,y1),(x0,y0))):
            for t in np.linspace(0,1,7)[:-1]:P.append((ax+(bx-ax)*t,ay+(by-ay)*t))
        P=rabisco(P,1.5)
        def c(k):
            k.new_path();n=len(P);k.move_to((P[-1][0]+P[0][0])/2,(P[-1][1]+P[0][1])/2)
            for i in range(n):q=P[(i+1)%n];p=P[i];m=((p[0]+q[0])/2,(p[1]+q[1])/2);k.curve_to(p[0],p[1],p[0],p[1],*m)
            k.close_path()
        if tipo=='nova':
            c(k);k.set_source_rgba(.36,.22,.12,.20);k.fill();c(k);k.set_dash([11,8]);k.set_line_width(5);k.set_line_cap(C.LINE_CAP_ROUND);k.set_source_rgba(.30,.17,.10,.72);k.stroke();k.set_dash([]);return
        k.save();k.translate(3,5);c(k);k.set_source_rgba(.20,.10,.05,.38);k.fill();k.restore();c(k);k.set_source(lin(0,y0,0,y1,[(0,(1,1,1,1)),(1,(.80,.78,.78,1))]));k.fill()
        k.save();c(k);k.clip();k.set_line_width(2);k.set_source_rgba(.30,.16,.10,.16)
        for i in range(-6,14):k.move_to(i*13,0);k.line_to(i*13+h*.8,h);k.stroke()
        k.restore();c(k);k.set_line_width(7);k.set_source_rgba(*hx('#2e1630'));k.stroke()
        if tipo=='atual':c(k);k.set_line_width(3);k.set_source_rgba(*hx('#fff0b0'));k.stroke()
    return f
b.poe('s_vista',150,118,sala('vista'));b.poe('s_atual',150,118,sala('atual'));b.poe('s_nova',150,118,sala('nova'))
def cor_(k,w,h): # passagem entre duas salas
    k.rectangle(0,9,w,h-18);k.set_source_rgba(1,1,1,1);k.fill()
    for y in (9,h-9):k.move_to(0,y);k.line_to(w,y);k.set_line_width(6);k.set_source_rgba(*hx('#2e1630'));k.stroke()
b.poe('p_h',50,46,cor_);b.poe('p_v',46,50,lambda k,w,h:(k.translate(w,0),k.rotate(PI/2),cor_(k,h,w)))
def alfin(k,w,h): # alfinete que mostra onde voce esta
    x=w/2;k.move_to(x,h-6);k.curve_to(x-14,h*.66,x-w*.40,h*.56,x-w*.40,h*.36);k.arc(x,h*.36,w*.40,PI,2*PI);k.curve_to(x+w*.40,h*.56,x+14,h*.66,x,h-6);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(9);k.set_line_join(C.LINE_JOIN_ROUND);k.stroke_preserve();k.set_source(lin(0,0,0,h,OURO));k.fill();k.arc(x,h*.36,w*.30,0,2*PI);k.set_source(rad(x,h*.36,w*.3,[(0,hx('#8a5ad0')),(1,hx('#2c1650'))]));k.fill()
b.poe('alfinete',110,136,alfin)
def seta(k,w,h):k.move_to(w*.86,h/2);k.curve_to(w*.5,h*.34,w*.34,h*.16,w*.18,h*.08);k.line_to(w*.36,h/2);k.line_to(w*.18,h*.92);k.curve_to(w*.34,h*.84,w*.5,h*.66,w*.86,h/2);k.close_path();k.set_source_rgba(*hx(TI));k.set_line_width(9);k.set_line_join(C.LINE_JOIN_ROUND);k.stroke_preserve();k.set_source(lin(0,0,0,h,OURO));k.fill()
b.poe('seta',90,90,seta)
def marca(k,w,h): # pegadas na sala por onde ja passou
    for x,y,z,g in ((w*.34,h*.64,w*.40,.25),(w*.66,h*.36,w*.40,.45)):k.save();k.translate(x,y);k.rotate(g);k.set_source_rgba(.40,.22,.14,.55);pata(k,0,0,z,lambda k:k.fill());k.restore()
b.poe('marca',96,96,marca)
def patao(k,w,h): # patinha dourada do analogico
    z=w*.80;pata(k,w/2,h/2+4,z,lambda k:(k.set_source_rgba(*hx(TI)),k.set_line_width(12),k.set_line_join(C.LINE_JOIN_ROUND),k.stroke()));pata(k,w/2,h/2+4,z,lambda k:(k.set_source(lin(0,h*.12,0,h*.95,OURO[:3])),k.fill()))
b.poe('patao',130,130,patao)
def halo(k,w,h):k.rectangle(0,0,w,h);k.set_source(rad(w/2,h/2,w/2,[(0,(1,1,1,.95)),(.35,(1,1,1,.55)),(.7,(1,1,1,.14)),(1,(1,1,1,0))]));k.fill()
b.poe('halo',160,160,halo)
def salva(s,n):
    d=np.frombuffer(s.get_data(),np.uint8).reshape(s.get_height(),s.get_width(),4).astype(np.float32);a=d[...,3:]/255;c=np.where(a>.004,d[...,:3]/np.maximum(a,.004),0).clip(0,255)
    v=(a[...,0]<.03).astype(np.uint8);_,lb=cv2.distanceTransformWithLabels(v,cv2.DIST_L2,3,labelType=cv2.DIST_LABEL_PIXEL);ys,xs=np.where(v==0);t=np.zeros((lb.max()+1,3),np.float32);t[lb[ys,xs]]=c[ys,xs];c=np.where(v[...,None]>0,t[lb],c);cv2.imwrite(IM+n+'.png',np.dstack([c,d[...,3]]).clip(0,255).astype(np.uint8))
for f in A:salva(f.s,f.n)
# pergaminho grande: papel, manchas, beirada queimada, rosa dos ventos e moldura dourada
def papel(n,w,h,bo,fr):
    r=np.random.RandomState(11);g=np.zeros((h,w),np.float32)
    for z,am in ((90,.5),(34,.26),(11,.13),(3,.07)):q=r.rand(h//z+3,w//z+3).astype(np.float32);g+=am*cv2.resize(q,(w,h),interpolation=cv2.INTER_CUBIC)
    g=(g-g.min())/(g.max()-g.min());y,x=np.mgrid[0:h,0:w];d=np.minimum(np.minimum(x,w-1-x),np.minimum(y,h-1-y)).astype(np.float32);e=np.clip((d-fr)/bo+ (g-.5)*.55,0,1);e=e*e*(3-2*e)
    c=np.array([128,176,216.])[None,None]*(1-e[...,None])*.72+np.array([176,222,246.])[None,None]*e[...,None];c=c*(.86+.20*g[...,None]);fi=r.rand(h,w);fi=cv2.GaussianBlur((fi>.9985).astype(np.float32),(0,0),1.1);c*=(1-.9*fi[...,None])
    s,k=tela(w,h);k.save();rr(k,fr,fr,w-2*fr,h-2*fr,26);k.clip();buf=np.dstack([c.clip(0,255).astype(np.uint8),np.full((h,w),255,np.uint8)]).copy();im=C.ImageSurface.create_for_data(bytearray(buf.tobytes()),C.FORMAT_ARGB32,w,h);k.set_source_surface(im);k.paint()
    k.set_source_rgba(.42,.24,.12,.30);X,Y,q=w-fr-w*.105,h-fr-w*.105,w*.062
    for i in range(8):
        t=i*PI/4;z=q if i%2==0 else q*.55;k.move_to(X+math.cos(t)*z,Y+math.sin(t)*z)
        for s_ in (1,-1):k.line_to(X+math.cos(t+s_*PI/8)*q*.24,Y+math.sin(t+s_*PI/8)*q*.24);k.line_to(X,Y);k.move_to(X+math.cos(t)*z,Y+math.sin(t)*z)
        k.fill()
    k.set_line_width(2.5);k.arc(X,Y,q*.72,0,2*PI);k.stroke()
    for i,(px,py,z,ro) in enumerate(((.10,.84,.07,-.4),(.17,.70,.07,-.1),(.90,.16,.05,.5))):
        k.save();k.translate(px*w,py*h);k.rotate(ro);k.set_source_rgba(.42,.24,.12,.16);pata(k,0,0,z*w,lambda k:k.fill());k.restore()
    k.restore();g_=lambda k:(k.new_path(),rr(k,fr,fr,w-2*fr,h-2*fr,26));ouro(k,g_,fr*.62,fr,h-fr);rr(k,fr*1.75,fr*1.75,w-3.5*fr,h-3.5*fr,18);k.set_source_rgba(.42,.22,.10,.55);k.set_line_width(2.5);k.stroke()
    for cx,cy in ((fr,fr),(w-fr,fr),(fr,h-fr),(w-fr,h-fr)):
        k.save();k.translate(cx+(8 if cx<w/2 else -8),cy+(8 if cy<h/2 else -8));k.arc(0,0,fr*.95,0,2*PI);k.set_source_rgba(*hx(TI));k.fill();k.arc(0,0,fr*.78,0,2*PI);k.set_source(lin(0,-fr,0,fr,OURO));k.fill();k.arc(0,0,fr*.42,0,2*PI);k.set_source(rad(0,0,fr*.45,[(0,hx('#ffc0de')),(1,hx('#b81860'))],-3,-4));k.fill();k.restore()
    salva(s,n);H[n]=[n,0,0,w,h]
papel('hud_mapa',1024,640,60,20);papel('hud_mini',512,340,34,15)
L=json.load(open(R+'fonte/livro.json'));L['hud']=H;json.dump(L,open(R+'fonte/livro.json','w'),ensure_ascii=False,separators=(',',':'));print(len(H),list(H))
