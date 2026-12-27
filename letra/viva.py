# Bichana Título, segunda versão: letra viva. Hastes de cintura fina, bolas nas pontas, rabos em espiral, orelhas grandes e cada letra com o seu balanço.
import math,unicodedata
from bichana import *
import shapely
def feitas_viva():
    p=Pena(68,27,20,True);B,X,C,A,D=p.hv,XH-p.hv,CAP-p.hv,ASC-p.hv,DSC-20+p.hv;H=p.hh;ob=OS+3;ym=XH/2;yc=(B+C)/2;G={};r=p.risca;U=unary_union
    def g(c,*s):G[c]=U([q for q in s if q is not None])
    def bola(x,y,R=56):return Point(x,y).buffer(R,40)
    def ore(x,y,w=H*1.0,h=88,ab=24,de=120):return orelhas(x,y,w,h,ab,de)
    oi=lambda x,y=None,w=.94:orelhas(x,(XH if y is None else y)-16,H*w,72,24,95)
    FI=lambda c:chr(0xE000+ord(c))
    cint=lambda t:.80+.27*abs(2*t-1)**2.2
    def haste(x,y0,y1,o=True,bow=8):
        if o:return U([r(sp((x+4,y0),(x+bow,(y0+y1)/2),(x,y1-60)),cint),ore(x,y1+p.hv-20)])
        return r(sp((x+4,y0),(x+bow,(y0+y1)/2),(x-2,y1)),cint)
    def rolo(cx,cy,R,a0,a1,f=.38,n=60): # espiral que fecha
        return [(cx+R*(1-(1-f)*i/n)*math.cos(math.radians(a0+(a1-a0)*i/n)),cy+R*(1-(1-f)*i/n)*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
    def cauda(ini,xe,R,e0=.95,e1=.36,B_=None,giro=300,dir=1): # traço que sai e termina enrolado, como rabo de gato
        b=B if B_ is None else B_;R*=1.62;e1=.24;q=rolo(xe,b+R,R,-90,-90+giro*dir);pts=junta(sp(*ini,(xe,b)),q);return U([r(pts,lambda t:e0-(e0-e1)*min(1,t*1.35)),bola(q[-1][0],q[-1][1],p.hh*.40)])
    fio=lambda a,b:(lambda t:a+(b-a)*t)
    def olho(cx,cy,rx,ry,a0=0,a1=360,e=None):return r(arco(cx,cy,rx,ry,a0,a1,k=2.12),e)
    rx=178;ry=X-ym+ob;cx=rx
    pe=lambda x,y=None:r(sp((x-2,X if y is None else y),(x+6,ym+30),(x+4,B+100),(x+38,B+4),(x+98,B+6),(x+138,B+62)),lambda t:(1.0-.2*math.sin(math.pi*min(1,t*1.5))) if t<.62 else .98-.58*(t-.62)/.38)
    rab=lambda x,y=None:U([r(sp((x-2,(X if y is None else y)-40),(x+6,ym+30),(x+6,B+110)),cint),cauda([(x+6,B+130),(x+28,B+30)],x+130,60,.98,giro=300)])
    cara=U([olho(cx,ym-6,rx+6,ry-6)]+[Polygon([(cx+s_*(rx+44),ym+ry*.42),(cx+s_*(rx+50),XH+78),(cx+s_*40,XH-8),(cx+s_*40,XH-60)]).buffer(-6).buffer(12) for s_ in(-1,1)]);G['o']=cara;g('a',olho(cx,ym,rx,ry,34,326),pe(2*cx-4,X-40),oi(2*cx-6));g(FI('a'),olho(cx,ym,rx,ry,34,326),rab(2*cx-4),oi(2*cx-6));g('d',olho(cx,ym,rx,ry,34,326),pe(2*cx-4,A-60),ore(2*cx-6,A+p.hv-20));g(FI('d'),olho(cx,ym,rx,ry,34,326),rab(2*cx-4,A-20),ore(2*cx-6,A+p.hv-20))
    g('q',olho(cx,ym,rx,ry,34,326),r(sp((2*cx-4,X-40),(2*cx+4,ym),(2*cx-2,D+130)),cint),oi(2*cx-6),cauda([(2*cx-2,D+130),(2*cx+16,D+36)],2*cx+82,46,.8,.34,D,250))
    g('b',haste(0,B+60,A),olho(cx-2,ym,rx,ry,-146,146),r(sp((2,B+70),(30,B+10),(cx-20,B-ob+2)),fio(.95,.9)))
    g('p',r(sp((0,X-40),(8,ym),(0,D)),cint),oi(-2),olho(cx-2,ym,rx,ry,-146,146))
    q=arco(cx,ym,rx,ry,52,318,k=2.12);g('c',r(q,lambda t:1-.45*max(0,t-.7)/.3),bola(q[0][0]-4,q[0][1]-14,58))
    g('e',r(sp((22,ym-42),(150,ym-4),(2*cx-12,ym+62)),lambda t:.74),r(arco(cx,ym,rx,ry,20,318,k=2.12),lambda t:1-.5*max(0,t-.68)/.32))
    g(FI('e'),r(sp((22,ym-42),(150,ym-4),(2*cx-12,ym+62)),lambda t:.74),r(arco(cx,ym,rx,ry,20,262,k=2.12)),cauda([(cx-30,B-ob+2),(cx+90,B+6)],2*cx+70,58,.86,giro=300,B_=B))
    g('g',olho(cx,ym+16,rx,ry-16,34,326),r(sp((2*cx-6,X-40),(2*cx+2,ym),(2*cx-4,D+170)),cint),oi(2*cx-6),U([r(junta(sp((2*cx-4,D+170),(2*cx-46,D+40),(cx-6,D)),rolo(cx-6,D+100,100,-90,-410)),lambda t:.98-.72*min(1,t*1.5)),bola(*rolo(cx-6,D+100,100,-90,-410)[-1],H*.40)]))
    arco_n=lambda x0,x1:r(sp((x0+6,X-190),(x0+44,X-62),(x0+(x1-x0)*.60,X+ob),(x1-14,X-70),(x1+2,X-190)),lambda t:.56+.42*min(1,t*1.5))
    pern=lambda x:r(sp((x+2,X-190),(x+6,ym-30),(x+4,B+96),(x+36,B+4),(x+94,B+6),(x+134,B+62)),lambda t:.96-.1*math.sin(math.pi*min(1,t*2)) if t<.5 else .96-.56*(t-.5)/.5)
    st=lambda x,y1=X:U([r(sp((x+2,B),(x+8,(B+y1)/2),(x-2,y1-40)),cint),oi(x-2)]);n1=300
    perf=lambda x:U([r(sp((x+2,X-190),(x+6,ym-20),(x+6,B+110)),lambda t:.96),cauda([(x+6,B+130),(x+28,B+30)],x+130,60,.96,giro=300)])
    g('n',st(0),arco_n(0,n1),pern(n1));g(FI('n'),st(0),arco_n(0,n1),perf(n1));g('h',haste(0,B,A),arco_n(0,n1),pern(n1));g(FI('h'),haste(0,B,A),arco_n(0,n1),perf(n1));m1=268;g('m',st(0),arco_n(0,m1),r(sp((m1+2,X-190),(m1+6,ym-20),(m1+2,B)),lambda t:.97-.12*math.sin(math.pi*t)+.08*t),arco_n(m1,2*m1),pern(2*m1))
    g(FI('m'),st(0),arco_n(0,m1),r(sp((m1+2,X-190),(m1+6,ym-20),(m1+2,B)),lambda t:.97-.12*math.sin(math.pi*t)+.08*t),arco_n(m1,2*m1),perf(2*m1))
    g('r',st(0),r(sp((6,X-190),(52,X-54),(146,X-2)),fio(.55,.72)),bola(182,X-22,62))
    conc=r(sp((-2,X-40),(6,ym+20),(10,B+140),(70,B-2),(170,B+10),(n1-6,B+150)),lambda t:1-.42*t);g('u',conc,oi(-2),pe(n1,X-40),oi(n1-2));g(FI('u'),conc,oi(-2),rab(n1),oi(n1-2))
    # pingo do i: cabeça de gato
    gato=lambda x,y,R:U([Point(x,y).buffer(R,40)]+[Polygon([(x+s*R*.99,y+R*.0),(x+s*R*1.16,y+R*1.55),(x+s*R*.10,y+R*.92)]).buffer(-2).buffer(5) for s in(-1,1)])
    R=74;iy=XH+R+50;G['ı']=pe(0);g('i',pe(0),gato(4,iy,R));G[FI('ı')[0]]=rab(0,X+40);g(FI('i'),rab(0,X+40),gato(4,iy,R));q=rolo(-104,D+86,86,-90,-390);g('j',r(sp((-2,X),(6,ym),(0,D+170)),cint),r(junta(sp((0,D+170),(-26,D+34),(-104,D)),q),lambda t:.98-.72*min(1,t*1.45)),bola(*q[-1],H*.44),gato(4,iy,R))
    g('l',pe(0,A-60),ore(-2,A+p.hv-20));g(FI('l'),rab(0,A-20),ore(-2,A+p.hv-20));g('k',haste(0,B,A),r(sp((18,ym-40),(130,ym+50),(236,X-24)),fio(.5,.7)),bola(250,X-22,54),cauda([(104,ym+30),(196,ym-104)],316,40,.98,.34,B,240))
    cruz=r(sp((-122,X-34),(-60,X+6),(20,X-4),(170,X+24)),lambda t:.62+.34*math.sin(math.pi*t));g('t',pe(0,X+130),oi(-2,XH+176,.92),cruz);g(FI('t'),rab(0,X+170),oi(-2,XH+176,.92),cruz)
    g('f',r(sp((150,A-6),(74,A+4),(8,A-110),(6,ym),(0,B)),lambda t:.7+.28*min(1,t*2)),bola(168,A-34,60),r(sp((-112,X-30),(-54,X+4),(20,X-4),(154,X+22)),lambda t:.62+.32*math.sin(math.pi*t)))
    g('s',r(sp((248,X-58),(196,X),(118,X+ob),(26,X-66),(62,ym+20),(180,ym-32),(268,B+92),(178,B-ob+4),(82,B+2),(20,B+58)),lambda t:.60+.46*math.sin(math.pi*t)),bola(250,X-74,56),bola(26,B+74,58))
    oq=lambda x:orelhas(x,XH-16,H*.86,72,24,56)
    v1=176;g('v',r(sp((-2,X-44),(v1*.52,ym+20),(v1,B)),fio(1.0,.92)),r(sp((v1,B),(v1*1.62,ym-10),(v1*2,X-44)),fio(.6,.86)),oq(-6),oq(v1*2+2))
    w1=148;g('w',r(sp((-2,X-44),(w1*.52,ym+14),(w1,B)),fio(1.,.9)),r(sp((w1*2,X-30),(w1*2.52,ym+4),(w1*3,B)),fio(.95,.9)),r(sp((w1,B),(w1*1.55,ym),(w1*2,X-30)),fio(.6,.7)),r(sp((w1*3,B),(w1*3.6,ym-6),(w1*4,X-44)),fio(.6,.86)),oq(-6),oq(w1*4+2))
    g('x',cauda([(-4,X),(104,ym+80)] ,300,40,1.02,.34,B,240),r(sp((10,B+16),(140,ym-24),(286,X-30)),fio(.62,.62)),bola(296,X-24,54),bola(8,B+30,54))
    q=rolo(cx-30,D+98,98,-90,-410);g('y',oi(-2),oi(n1-1),r(sp((-2,X-40),(8,ym+30),(22,B+150),(100,B+18),(200,B+40),(n1-8,B+180)),lambda t:1-.42*t),r(sp((n1,X-40),(n1+6,ym-20),(n1-6,D+190)),cint),r(junta(sp((n1-6,D+190),(n1-60,D+44),(cx-30,D)),q),lambda t:.98-.72*min(1,t*1.5)),bola(*q[-1],H*.46))
    g('z',r(sp((2,X-50),(60,X+4),(160,X-8),(290,X+2)),lambda t:.68+.25*t),r(sp((290,X),(150,ym+16),(10,B)),fio(.66,.72)),cauda([(8,B),(110,B+18)],256,44,.9,.34,B,250))
    # ---------- maiúsculas
    ye=C+p.hv
    a2=262;g('A',r(sp((-30,B+34),(26,B),(86,B+96),(a2-44,yc+120),(a2,C-70)),lambda t:.52+.36*t),bola(-30,B+44,54),r(sp((a2,C-70),(a2+86,yc+20),(a2+178,B+70),(a2+252,B)),lambda t:1.08-.3*t),cauda([(a2+178,B+70)],a2+252,46,.86,.34,B,240),r(sp((78,ym-86),(200,ym-34),(360,ym-52)),lambda t:.62),ore(a2,ye-26,H*1.12,98,38,90))
    def pan(x,y0,y1,w,e=None):h=(y1-y0)/2;q=arco(x+w*.38,(y0+y1)/2,w*.62,h,92,-92,k=2.1);return r(junta([(x-46,y1-8)],[(x+20,y1)],q,[(x,y0)]),e or (lambda t:.72+.36*math.sin(math.pi*t)))
    yb=ym+96;g('B',haste(0,B,C),pan(0,yb,C,290),pan(0,B,yb,366));g('D',haste(0,B,C),pan(0,B,C,460));g('P',haste(0,B,C),pan(0,yb-50,C,350))
    g('R',haste(0,B,C),pan(0,yb-20,C,340),cauda([(120,yb-20),(226,ym-60),(330,B+60)],430,52,1.06,.34,B,260))
    Rx=250;Ry=C/2-B/2+ob;q=arco(Rx,yc,Rx,Ry,50,316,k=2.1);g('C',r(q,lambda t:1.0+.12*math.sin(math.pi*t)-.5*max(0,t-.76)/.24),bola(q[0][0]-2,q[0][1]-20,70),)
    g('G',r(arco(Rx,yc,Rx,Ry,50,338,k=2.1),lambda t:1.0+.1*math.sin(math.pi*t)-.2*max(0,t-.8)/.2),bola(arco(Rx,yc,Rx,Ry,50,60)[0][0]-2,arco(Rx,yc,Rx,Ry,50,60)[0][1]-20,70),r(sp((Rx+6,yc-60),(Rx+90,yc-12),(2*Rx+40,yc-20)),lambda t:.62+.2*t),r(sp((2*Rx-14,yc-20),(2*Rx-6,yc-120),(2*Rx-18,B-30)),cint))
    def cab():
        e=r(arco(Rx,yc,Rx+12,Ry,0,360,k=2.1),lambda t:1.04);return U([e]+[Polygon([(Rx+s*(Rx+24),yc+Ry*.50),(Rx+s*(Rx+30),ye+116),(Rx+s*66,ye-6),(Rx+s*60,ye-60)]).buffer(-6).buffer(12) for s in(-1,1)])
    g('O',cab());g('Q',cab(),cauda([(Rx-10,B+150),(Rx+90,B+70),(Rx+170,B-20)],Rx+292,58,1.0,.34,B-52,270))
    g('E',haste(0,B+10,C),r(sp((-40,C-10),(120,C+2),(330,C+14)),lambda t:.7+.1*t),bola(336,C-12,58),r(sp((0,yc+4),(140,yc-6),(270,yc+26)),lambda t:.66),bola(276,yc+22,48),cauda([(0,B),(150,B+14)],322,58,.94,.34,B,280))
    g('F',haste(0,B,C),r(sp((-40,C-10),(120,C+2),(350,C+14)),lambda t:.7+.1*t),bola(356,C-14,60),r(sp((0,yc-4),(140,yc-14),(282,yc+18)),lambda t:.66),bola(288,yc+14,50))
    g('H',haste(0,B,C),haste(404,B,C,True,-8),r(sp((-70,yc-34),(0,yc+4),(210,yc+4),(404,yc+22),(476,yc+66)),lambda t:.46+.24*math.sin(math.pi*t)));g('I',haste(0,B,C))
    q=rolo(46,B+112,112,-90,-420);g('J',haste(236,B+190,C),r(junta(sp((238,B+210),(196,B+36),(46,B)),q),lambda t:1.05-.78*min(1,t*1.45)),bola(*q[-1],H*.48))
    g('K',haste(0,B,C),r(sp((20,yc-60),(190,yc+80),(350,C-24)),fio(.56,.74)),bola(364,C-22,62),cauda([(126,yc+40),(240,ym-70),(336,B+56)],436,52,1.06,.34,B,260))
    g('L',haste(0,B+10,C),cauda([(0,B),(160,B+16)],318,62,.94,.34,B,290))
    mw=560;g('M',haste(0,B,C),haste(mw,B,C,True,-8),r(sp((8,C-90),(132,ym+110),(mw/2,B+120)),fio(1,.8)),r(sp((mw/2,B+120),(mw-150,ym+90),(mw-8,C-90)),fio(.6,.7)))
    nw=440;g('N',haste(0,B,C),haste(nw,B,C,True,-8),r(sp((6,C-80),(140,yc+60),(nw-6,B+20)),fio(1.02,.9)))
    g('S',r(sp((372,C-96),(300,C-2),(190,C+ob),(42,C-100),(98,yc+44),(262,yc-34),(382,B+140),(250,B-ob+2),(110,B+4),(24,B+84)),lambda t:.62+.52*math.sin(math.pi*t)),bola(372,C-112,68),bola(28,B+102,70))
    g('T',r(sp((236,C-10),(244,yc),(234,B)),cint),r(sp((-8,C-100),(24,C-14),(120,C+2),(236,C-14),(360,C+2),(460,C-14),(486,C-100)),lambda t:.62+.22*math.sin(math.pi*t)),bola(-6,C-104,56),bola(484,C-104,56),ore(236,ye-34,H*1.05,92,26,40))
    uw=408;g('U',haste(0,B+200,C),r(sp((4,B+214),(34,B+60),(uw/2,B-ob),(uw-30,B+60),(uw-2,B+214)),lambda t:1.06-.18*math.sin(math.pi*t)),haste(uw,B+200,C,True,-8))
    t1=C-70;vw=232;e_=lambda x:ore(x,ye-22,H*.96,88,24,60);g('V',r(sp((2,t1),(vw*.5,yc+10),(vw,B)),fio(1.04,.92)),r(sp((vw,B),(vw*1.62,yc+10),(vw*2-4,t1)),fio(.66,.9)),e_(-2),e_(vw*2))
    ww=172;g('W',r(sp((2,t1),(ww*.5,yc),(ww,B)),fio(1.02,.9)),r(sp((ww,B),(ww*1.55,yc-20),(ww*2,C-150)),fio(.64,.74)),r(sp((ww*2,C-150),(ww*2.45,yc-30),(ww*3,B)),fio(.98,.9)),r(sp((ww*3,B),(ww*3.6,yc),(ww*4-4,t1)),fio(.66,.9)),e_(-2),e_(ww*4))
    g('X',cauda([(-4,C),(150,yc+90),(300,B+76)],414,50,1.06,.34,B,260),r(sp((12,B+20),(190,yc-10),(396,C-26)),fio(.66,.7)),bola(410,C-22,62),bola(8,B+36,60))
    g('Y',r(sp((2,t1),(84,yc+100),(214,yc-30)),fio(1.02,.95)),r(sp((214,yc-30),(340,yc+90),(424,t1)),fio(.7,.9)),r(sp((214,yc-10),(222,yc-150),(212,B)),cint),e_(-2),e_(428))
    g('Z',r(sp((6,C-92),(54,C-4),(210,C-10),(406,C+4)),lambda t:.66+.28*t),bola(4,C-100,56),r(sp((406,C),(216,yc+10),(10,B)),fio(.72,.8)),cauda([(8,B),(170,B+20)],352,56,.94,.34,B,280))
    # ---------- números
    N=690-p.hv;ny=(N+B)/2;nr=182
    g('0',olho(nr,ny,nr,ny-B+ob));g('1',r(sp((-20,N-120),(60,N-70),(126,N)),fio(.6,.8)),r(sp((130,N),(138,ny),(130,B)),cint),r(sp((-10,B+4),(130,B-2),(278,B+10)),lambda t:.58+.2*math.sin(math.pi*t)))
    g('2',r(sp((14,N-116),(74,N-12),(178,N+ob),(318,N-104),(260,ny-6),(120,B+110),(6,B)),lambda t:.66+.36*math.sin(math.pi*min(1,t*1.1))),bola(18,N-128,60),cauda([(4,B),(130,B+18)],286,46,.94,.34,B,250))
    g('3',r(sp((26,N-84),(94,N-2),(184,N+ob),(302,N-94),(238,ny+60),(120,ny+28)),lambda t:.66+.34*math.sin(math.pi*t)),r(sp((120,ny+28),(280,ny-6),(330,B+130),(240,B+4),(130,B-ob),(12,B+72)),lambda t:.62+.42*math.sin(math.pi*t)),bola(28,N-98,58),bola(14,B+88,60))
    g('4',r(sp((214,N),(130,ny+40),(-6,B+168)),fio(.74,.74)),r(sp((-6,B+168),(180,B+158),(400,B+186)),lambda t:.70),r(sp((280,ny+70),(288,ny-70),(278,B)),cint));g('5',r(sp((62,N-4),(190,N-10),(320,N+26)),lambda t:.76),r(sp((62,N),(50,ny+110),(38,ny+24)),fio(.8,.7)),r(sp((38,ny+24),(160,ny+70),(330,ny-60),(270,B+20),(130,B-ob),(12,B+72)),lambda t:.62+.44*math.sin(math.pi*t)),bola(14,B+86,60))
    g('6',olho(nr,B+182,nr,182+ob),r(sp((300,N-30),(170,N-40),(34,ny+50),(2,B+190)),fio(.62,1)),bola(310,N-46,60));g('7',r(sp((0,N-70),(50,N-2),(180,N-12),(356,N)),lambda t:.7+.24*t),bola(0,N-78,54),r(sp((356,N),(212,ny+14),(134,B)),fio(.74,1.06)));g('8',r(arco(172,N-138,140,138+ob,0,360,k=2.1),lambda t:.86),olho(172,B+172,176,172+ob));G['9']=affinity.rotate(G['6'],180,origin=(nr,ny))
    pr=76;vg=U([bola(0,pr,pr),Polygon([(-20,pr*.6),(pr*.99,pr*.9),(pr*.55,-60),(-46,-134),(-10,-40)]).buffer(6)]);gota=r([(0,C+6),(0,B+240)],lambda t:1.3-.72*t)
    G['.']=bola(0,pr,pr);G[',']=vg;G[':']=U([bola(0,pr,pr),bola(0,XH-pr-30,pr)]);G[';']=U([vg,bola(0,XH-pr-30,pr)]);G['…']=U([bola(i*pr*2.7,pr,pr) for i in range(3)]);G['·']=bola(0,ym+20,64);G['•']=bola(0,ym+20,90);G['!']=U([gota,gato(0,pr,70)]);G['?']=U([r(sp((0,C-118),(64,C-10),(172,C+ob),(312,C-100),(262,yc+44),(160,yc-40),(152,B+240)),lambda t:.66+.36*math.sin(math.pi*t)),bola(4,C-130,60),gato(152,pr,70)])
    g('-',r(sp((0,ym-24),(80,ym+14),(160,ym-14),(240,ym+24)),lambda t:.6+.3*math.sin(math.pi*t)));g('–',r(sp((0,ym-24),(110,ym+14),(230,ym-14),(340,ym+24)),lambda t:.6+.3*math.sin(math.pi*t)));g('+',r([(0,ny),(300,ny)],lambda t:.85),r([(150,ny-150),(150,ny+150)],lambda t:.8))
    g('×',r([(20,ny-110),(240,ny+110)],lambda t:.8),r([(20,ny+110),(240,ny-110)],lambda t:.8));g('/',r([(0,B-40),(260,C+30)],lambda t:.7));g('(',r(sp((130,A),(16,yc+170),(16,yc-170),(130,D+120)),lambda t:.5+.5*math.sin(math.pi*t)));G[')']=affinity.scale(G['('],-1,1,origin=(65,0))
    asp=lambda x:r([(x,C+16),(x-8,C-130)],lambda t:1.05-.6*t);G["'"]=asp(0);G['"']=U([asp(0),asp(170)]);G['’']=affinity.translate(vg,0,CAP-152);G['‘']=affinity.rotate(G['’'],180);G['”']=U([G['’'],affinity.translate(G['’'],180)]);G['“']=affinity.rotate(G['”'],180)
    o_=affinity.scale(G['o'],.52,.54,origin=(0,0));G['º']=affinity.translate(o_,0,CAP-.54*XH);G['ª']=affinity.translate(affinity.scale(G['a'],.52,.54,origin=(0,0)),0,CAP-.54*XH);G['°']=G['º'];b_=affinity.scale(G['o'],.62,.58,origin=(0,0));G['%']=U([affinity.translate(b_,0,CAP-.58*XH),affinity.translate(b_,340,0),r([(90,B),(460,C)],lambda t:.65)]);g('_',r([(0,-60),(400,-60)]))
    g('&',r(sp((440,B+24),(300,B+140),(130,yc+90),(120,C-70),(210,C+ob),(296,C-90),(200,yc+30),(54,yc-100),(34,B+96),(160,B-ob),(310,B+80),(390,yc-30)),lambda t:.8))
    # balanço: cada letra com uma inclinada e um pulinho seus
    BAL=dict(a=(-2.2,-6),b=(1.6,4),c=(-3,2),d=(-1.4,0),e=(3.2,-8),f=(-2,6),g=(1.8,0),h=(1.2,4),i=(-2.6,2),j=(2,0),k=(-1.5,2),l=(2.2,4),m=(-1.2,0),n=(1.8,-4),o=(-4,8),p=(-1.6,0),q=(1.5,0),r=(-2.4,4),s=(3.4,2),t=(2.6,-6),u=(-1.8,4),v=(2.2,6),w=(-1.6,2),x=(2,0),y=(-2,2),z=(-2.2,2),A=(1.2,0),B=(-1.4,0),C=(-2.6,0),D=(1.6,0),E=(-1.6,0),G=(1.6,0),J=(-2,4),K=(-1.2,0),M=(1,0),N=(-1,0),O=(-2,0),P=(1.8,0),R=(-1.4,0),S=(2.6,0),T=(-1.8,0),U=(1.2,0),V=(-1.6,2),Y=(2,0),Z=(-1.4,0))
    BAL['ı']=BAL['i']
    for c in 'adhilmnute':BAL[FI(c)]=BAL[c]
    for c,(a,y) in BAL.items():
        q=G[c].bounds;G[c]=affinity.translate(affinity.rotate(G[c],a,origin=((q[0]+q[2])/2,200)),0,y)
    AC={'´':r(sp((-50,-6),(0,50),(66,96)),fio(.42,1.0)),'`':r(sp((50,-6),(0,50),(-66,96)),fio(.42,1.0)),'ˆ':U([r(sp((-108,-4),(-20,84),(6,90)),fio(.55,.8)),r(sp((6,90),(30,80),(112,0)),fio(.8,.5))]),'˜':r(sp((-136,6),(-70,68),(0,34),(70,2),(136,66)),lambda t:.5+.44*math.sin(math.pi*t)),'¨':U([bola(-92,40,58),bola(92,40,58)])}
    ced=r(sp((6,14),(-14,-50),(66,-92),(20,-162),(-78,-150)),lambda t:.66);MB={'a':cx,'ı':0,'e':cx,'o':cx,'u':n1/2,'n':n1/2,'A':a2,'E':170,'I':0,'O':Rx,'U':uw/2,'N':nw/2}
    for base,ac in (('a','´`ˆ˜¨'),('e','´`ˆ¨'),('i','´`ˆ¨'),('o','´`ˆ˜¨'),('u','´`ˆ¨'),('n','˜')):
        for k in ac:
            for Mx in(0,1):
                b=base.upper() if Mx else base;bb='ı' if b=='i' else b;ch=unicodedata.normalize('NFC',b+{'´':'\u0301','`':'\u0300','ˆ':'\u0302','˜':'\u0303','¨':'\u0308'}[k]);y=G[bb].bounds[3]+(34 if Mx else 44)+p.hv*.7;a=AC[k]
                if Mx:a=affinity.scale(a,.9,.74,origin=(0,0));y-=dict(o=70,u=56,a=0,e=20,i=0,n=56)[base]
                G[ch]=U([G[bb],affinity.translate(a,MB[bb],y-(46 if bb=='o' else 0))])
                if not Mx and b in 'aeiu':
                    fb_=FI('i')[0] if False else (chr(0xE000+0x131) if b=='i' else FI(b));G[FI(ch)]=U([G[fb_],affinity.translate(a,MB[bb],y-(46 if bb=='o' else 0))])
    G['ç']=U([G['c'],affinity.translate(ced,cx,0)]);G['Ç']=U([G['C'],affinity.translate(ced,Rx,0)])
    return {c:s.buffer(7).buffer(-14).buffer(7) if c not in "" else s for c,s in G.items()}
