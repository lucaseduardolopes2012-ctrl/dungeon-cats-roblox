# Bichana: a letra do Dungeon Cats, desenhada do zero. Cada letra é um esqueleto percorrido por uma pena larga; orelhas e rabos entram por cima.
import math,sys
from shapely.geometry import Polygon,MultiPoint,Point
from shapely.ops import unary_union
from shapely import affinity
XH,CAP,ASC,DSC,OS=540,735,800,-225,11
class Pena:
    def __init__(s,a,b,ang,tit):
        s.a,s.b,s.ang,s.tit=a,b,math.radians(ang),tit
        s.hv=math.hypot(a*math.sin(s.ang),b*math.cos(s.ang));s.hh=math.hypot(a*math.cos(s.ang),b*math.sin(s.ang))
        c,q=math.cos(s.ang),math.sin(s.ang);s.nib=[]
        for i in range(28):
            t=2*math.pi*i/28;n=2.5;ct,st=math.cos(t),math.sin(t);x=a*math.copysign(abs(ct)**(2/n),ct);y=b*math.copysign(abs(st)**(2/n),st);s.nib.append((x*c-y*q,x*q+y*c))
    def risca(s,P,esc=None):
        o=[]
        for i in range(len(P)-1):
            (x0,y0),(x1,y1)=P[i],P[i+1];e0=esc(i/(len(P)-1)) if esc else 1;e1=esc((i+1)/(len(P)-1)) if esc else 1
            o.append(MultiPoint([(x0+u*e0,y0+v*e0) for u,v in s.nib]+[(x1+u*e1,y1+v*e1) for u,v in s.nib]).convex_hull)
        return unary_union(o)
def sp(*p,n=14): # curva lisa que passa por todos os pontos (Catmull-Rom centrípeta)
    p=list(p);a=(2*p[0][0]-p[1][0],2*p[0][1]-p[1][1]);z=(2*p[-1][0]-p[-2][0],2*p[-1][1]-p[-2][1]);q=[a]+p+[z];o=[]
    for i in range(1,len(q)-2):
        P=q[i-1:i+3];t=[0]
        for j in range(3):t.append(t[-1]+max(1e-3,math.dist(P[j],P[j+1]))**.5)
        for k in range(n):
            u=t[1]+(t[2]-t[1])*k/n
            f=lambda A,B,ta,tb:tuple(((tb-u)*A[d]+(u-ta)*B[d])/(tb-ta) for d in(0,1))
            A1,A2,A3=f(P[0],P[1],t[0],t[1]),f(P[1],P[2],t[1],t[2]),f(P[2],P[3],t[2],t[3]);B1,B2=f(A1,A2,t[0],t[2]),f(A2,A3,t[1],t[3]);o.append(f(B1,B2,t[1],t[2]))
    return o+[p[-1]]
def arco(cx,cy,rx,ry,a0,a1,n=44,k=2.25): # superelipse: redondo com ombro, mais firme que um círculo
    o=[]
    for i in range(n+1):
        t=math.radians(a0+(a1-a0)*i/n);c,s=math.cos(t),math.sin(t);o.append((cx+rx*math.copysign(abs(c)**(2/k),c),cy+ry*math.copysign(abs(s)**(2/k),s)))
    return o
def junta(*L):
    o=[]
    for l in L:o+=l if not o or math.dist(o[-1],l[0])>1 else l[1:]
    return o
def orelhas(x,y,w,h=62,ab=20,de=130): # duas orelhas que nascem da haste, abrem em curva e deixam a testa no meio; y = linha da testa
    def curva(P0,P1,P2,n=10):return [((1-t)**2*P0[0]+2*t*(1-t)*P1[0]+t*t*P2[0],(1-t)**2*P0[1]+2*t*(1-t)*P1[1]+t*t*P2[1]) for t in [i/n for i in range(n+1)]]
    def lado(s):return curva((x+s*w,y-de),(x+s*(w+1),y-20),(x+s*(w+ab),y+h))+curva((x+s*(w+ab),y+h),(x+s*w*.62,y+h*.42),(x+s*w*.30,y))[1:]
    return Polygon(lado(1)+lado(-1)[::-1]).buffer(6).buffer(-6).buffer(-3.5).buffer(3.5)
def feitas(p):
    B,X,C,A,D=p.hv,XH-p.hv,CAP-p.hv,ASC-p.hv,DSC+p.hv;T=p.tit;H=p.hh;r=p.risca;G={}
    fino=lambda t:1-.42*t**2 ; pontudo=lambda t:1-.62*max(0,t-.35)/.65
    ini=lambda t:1-.5*max(0,.5-t)/.5
    def haste(x,y0,y1,ore=True,w=None): # haste; no corte de título termina em orelhas
        if T and ore:return unary_union([r([(x,y0),(x,y1-100)]),orelhas(x,y1+p.hv-14,H-1)])
        return r([(x,y0),(x,y1)])
    def g(c,*s):G[c]=unary_union([q for q in s if q is not None])
    L=(1.10 if T else .99);ob=OS
    # ---------- minúsculas
    rx,cx=172*L,172*L;ym=XH/2
    bola=lambda x=0:r(arco(x+cx,ym,rx,X-ym+ob,0,360))
    pe=lambda x:r(junta([(x,X),(x,B+92)],sp((x,B+92),(x+14,B+18),(x+62,B-4),(x+112,B+34))),lambda t:1-.45*max(0,t-.6)/.4)
    g('o',bola());g('a',r(arco(cx,ym,rx,X-ym+ob,38,322)),pe(2*cx-6));g('d',r(arco(cx,ym,rx,X-ym+ob,38,322)),haste(2*cx-6,B+92,A),r(sp((2*cx-6,B+92),(2*cx+8,B+18),(2*cx+56,B-4),(2*cx+106,B+34)),lambda t:1-.45*t))
    g('q',r(arco(cx,ym,rx,X-ym+ob,38,322)),r(junta([(2*cx-6,X),(2*cx-6,D+70)],sp((2*cx-6,D+70),(2*cx+16,D+6),(2*cx+84,D+34))),lambda t:1-.45*max(0,t-.7)/.3))
    g('b',haste(0,B+40,A),r(arco(cx-6,ym,rx,X-ym+ob,-218,142)[0:]) if False else r(arco(cx-6,ym,rx,X-ym+ob,-142,142)),r(sp((0,B+40),(40,B+4),(cx-6,B-ob))))
    g('p',r([(0,X),(0,D-6)]),r(arco(cx-6,ym,rx,X-ym+ob,-142,142)))
    g('c',r(arco(cx,ym,rx,X-ym+ob,48,308),lambda t:1.12-.12*min(1,t*5)))
    g('e',r(junta([(14,ym-4)],sp((14,ym-4),(150,ym+8),(2*cx-14,ym+38))),lambda t:.86),r(junta(arco(cx,ym,rx,X-ym+ob,14,310)),lambda t:1-.2*max(0,t-.7)/.3))
    g('g',r(arco(cx,ym,rx,X-ym+ob,38,322)),r(junta([(2*cx-6,X),(2*cx-6,D+130)],sp((2*cx-6,D+130),(2*cx-50,D+20),(cx-10,D-8),(34,D+34),(26,D+92),(74,D+108))),lambda t:1-.4*max(0,t-.6)/.4))
    ar=lambda x0,x1,f=True:r(junta(sp((x0,X-150),(x0+34,X-50),(x0+(x1-x0)*.56,X+ob),(x1-20,X-62),(x1,X-180)),[(x1,X-180),(x1,B+92)],sp((x1,B+92),(x1+14,B+18),(x1+58,B-4),(x1+104,B+34))) if f else junta(sp((x0,X-150),(x0+34,X-50),(x0+(x1-x0)*.56,X+ob),(x1-20,X-62),(x1,X-180)),[(x1,X-180),(x1,B)]),(lambda t:1-.45*max(0,t-.72)/.28) if f else None)
    n1=306*L;g('n',r([(0,X),(0,B)]),ar(0,n1));g('h',haste(0,B,A),ar(0,n1));m1=262*L;g('m',r([(0,X),(0,B)]),ar(0,m1,False),ar(m1,2*m1))
    g('r',r([(0,X),(0,B)]),r(sp((0,X-160),(34,X-52),(118,X+4),(206,X-22)),lambda t:1+.12*t))
    g('u',r(junta([(0,X),(0,B+170)],sp((0,B+170),(22,B+52),(132,B-ob),(n1-34,B+56),(n1,B+150)))),pe(n1))
    ponto=lambda x,y,R:(unary_union([Point(x,y).buffer(R,32),Polygon([(x-R*.98,y+R*.05),(x-R*1.02,y+R*1.42),(x-R*.18,y+R*.86)]).buffer(3),Polygon([(x+R*.98,y+R*.05),(x+R*1.02,y+R*1.42),(x+R*.18,y+R*.86)]).buffer(3)]) if T else Point(x,y).buffer(R*1.02,32))
    R=H*1.08 if T else H*1.32;iy=XH+R+(52 if T else 66)
    G['ı']=pe(0);g('i',pe(0),ponto(0,iy,R));g('j',r(junta([(0,X),(0,D+120)],sp((0,D+120),(-30,D+22),(-104,D-4),(-164,D+40))),lambda t:1-.4*max(0,t-.6)/.4),ponto(0,iy,R))
    g('l',haste(0,B+92,A),r(sp((0,B+92),(14,B+18),(62,B-4),(112,B+34)),lambda t:1-.45*t))
    g('k',haste(0,B,A),r(sp((14,ym-28),(120,ym+60),(258*L,X))),r(sp((96,ym+30),(190,ym-120),(262*L,B+22),(336*L,B+16)),lambda t:1-.3*t))
    g('t',r(junta([(0,X+150),(0,B+104)],sp((0,B+104),(20,B+18),(94,B-8),(166,B+38))),lambda t:1-.4*max(0,t-.7)/.3),r(sp((-104,X-8),(0,X),(150,X+8)),lambda t:.95))
    g('f',r(junta(sp((176,A-34),(118,A+6),(34,A-28),(0,A-150)),[(0,A-150),(0,B)]),lambda t:1+.1*max(0,.2-t)*5),r(sp((-96,X-8),(20,X),(140,X+8)),lambda t:.95))
    g('s',r(sp((262*L,X-52),(196,X+4),(116,X+ob-2),(34,X-54),(48,ym+34),(150,ym-6),(246*L,ym-62),(256*L,B+58),(160,B-ob),(66,B-4),(4,B+52)),lambda t:1+.1*abs(2*t-1)))
    v1=168*L;g('v',r(sp((0,X),(v1*.5,ym+10),(v1,B))),r(sp((v1,B),(v1*1.55,ym-10),(v1*2,X))));w1=138*L
    g('w',*[r(sp((w1*2*i,X),(w1*(2*i+.5),ym+4),(w1*(2*i+1),B))) for i in(0,1)],*[r(sp((w1*(2*i+1),B),(w1*(2*i+1.52),ym-4),(w1*(2*i+2),X))) for i in(0,1)])
    g('x',r(sp((0,X),(92,ym+96),(230*L,B+62),(322*L,B+16)),lambda t:1),r(sp((8,B),(150,ym-6),(300*L,X))))
    g('y',r(junta([(0,X),(0,B+190)],sp((0,B+190),(22,B+66),(128,B+6),(n1-40,B+68),(n1,B+160)))),r(junta([(n1,X),(n1,D+130)],sp((n1,D+130),(n1-44,D+20),(130,D-8),(44,D+34),(40,D+88))),lambda t:1-.4*max(0,t-.6)/.4))
    g('z',r(sp((0,X-14),(130,X),(276*L,X))),r([(276*L,X),(6,B)]),r(junta(sp((6,B),(150,B),(270*L,B-6),(316*L,B+44))),lambda t:1-.35*max(0,t-.6)/.4))
    # ---------- maiúsculas: orelhas em cima, rabo embaixo
    ye=C+p.hv;K=1.09 if T else .97
    rabo=lambda *q,f=.5:r(sp(*q),lambda t:1-f*t**1.6)
    a2=236*K;g('A',r(sp((-26,B+26),(34,B+6),(94,B+150),(a2,C-60)),lambda t:.62+.38*min(1,t*2)),r(sp((a2,C-60),(a2*1.5,B+230),(a2*1.92,B+34),(a2*2.2,B+4),(a2*2.46,B+44)),lambda t:1-.45*max(0,t-.75)/.25),r(sp((92*K,ym-52),(210*K,ym-34),(352*K,ym-44)),lambda t:.92),orelhas(a2,ye-4,H*1.12,70,30) if T else r([(a2-6,C-20),(a2+6,C)]))
    if not T:g('A',r(sp((-6,B),(a2*.5,ym+80),(a2,C))),r(sp((a2,C),(a2*1.5,ym+80),(a2*2+6,B))),r([(74,ym-46),(a2*2-74,ym-46)]))
    def barriga(x,y0,y1,w):h=(y1-y0)/2;return r(junta([(x,y1)],[(x+w-h*.96,y1)] if w>h else [],arco(x+w-min(w,h*.98),(y0+y1)/2,min(w,h*.98),h,90,-90),[(x,y0)]))
    yb=ym+112;g('B',haste(0,B,C),barriga(0,yb,C,268*K),barriga(0,B,yb,316*K));g('D',haste(0,B,C),barriga(0,B,C,404*K));g('P',haste(0,B,C),barriga(0,yb-44,C,296*K))
    g('R',haste(0,B,C),barriga(0,yb-26,C,290*K),rabo((130*K,yb-26),(226*K,ym-70),(312*K,B+36),(404*K,B-10),(476*K,B+38),(466*K,B+(106 if T else 56))))
    Rx=236*K;Ry=C/2-B/2+ob;yc=(B+C)/2
    g('C',r(arco(Rx,yc,Rx,Ry,44,312),lambda t:1.1-.1*min(1,t*6)-.25*max(0,t-.8)/.2));g('G',r(arco(Rx,yc,Rx,Ry,46,330)),r(junta(sp((Rx+20,yc-14),(Rx+110,yc-6),(2*Rx-24,yc-8)),[(2*Rx-24,yc-8),(2*Rx-24,B+88)]),lambda t:.95))
    ob_=(lambda x:orelhas(x,ye+58,64,60,40)) if T else (lambda x:None)
    def cabeca():
        e=r(arco(Rx,yc,Rx+(8 if T else 0),Ry,0,360))
        if not T:return e
        o=[Polygon([(Rx+s*(Rx*.86+p.hh*.62),yc+Ry*.70),(Rx+s*(Rx*.86+p.hh*.5),ye+88),(Rx+s*52,ye-4),(Rx+s*52,ye-60)]).buffer(-4).buffer(8) for s in(-1,1)];return unary_union([e]+o)
    g('O',cabeca());g('Q',cabeca(),rabo((Rx+6,B+130),(Rx+96,B+60),(Rx+178,B-44),(Rx+292,B-64),(Rx+350,B+6),(Rx+318,B+66)))
    g('E',haste(0,B+10,C),r(sp((0,C),(180*K,C),(310*K,C+12)),lambda t:1),r(sp((0,yc+4),(130*K,yc+4),(258*K,yc+16)),lambda t:.95),r(sp((0,B),(170*K,B),(300*K,B-6),(372*K,B+44),(364*K,B+(112 if T else 60))),lambda t:1-.5*max(0,t-.5)/.5))
    g('F',haste(0,B,C),r(sp((0,C),(180*K,C),(330*K,C+12))),r(sp((0,yc),(130*K,yc),(262*K,yc+12)),lambda t:.95))
    g('H',haste(0,B,C),haste(384*K,B,C),r(sp((0,yc),(190*K,yc+16),(384*K,yc)),lambda t:.95));g('I',haste(0,B,C));g('J',haste(190*K,B+150,C),r(sp((190*K,B+152),(166*K,B+40),(84*K,B-ob),(6,B+34),(-22,B+110)),lambda t:1-.4*t))
    g('K',haste(0,B,C),r(sp((20,yc-50),(180*K,yc+110),(330*K,C)),lambda t:1),rabo((112*K,yc+34),(232*K,ym-90),(318*K,B+34),(404*K,B-10),(478*K,B+38),(468*K,B+(106 if T else 56))))
    g('L',haste(0,B+10,C),r(sp((0,B),(150*K,B+4),(282*K,B-8),(360*K,B+44),(352*K,B+(116 if T else 60))),lambda t:1-.5*max(0,t-.5)/.5))
    mw=512*K;g('M',haste(8,B,C),haste(mw,B,C),r(sp((20,C-70),(130*K,ym+90),(mw/2+4,B+150)),lambda t:1),r(sp((mw/2+4,B+150),(mw-126*K,ym+90),(mw-12,C-70))))
    nw=410*K;g('N',haste(0,B,C),haste(nw,B,C),r(sp((8,C-54),(130*K,yc+70),(nw-6,B+24))))
    g('S',r(sp((350*K,C-84),(270*K,C-4),(166*K,C+ob),(48*K,C-74),(46*K,yc+96),(180*K,yc+4),(318*K,yc-84),(338*K,B+92),(220*K,B-ob),(88*K,B),(0,B+86)),lambda t:1.06))
    g('T',r(junta([(222*K,C-10),(222*K,B)])),r(sp((0,C-70),(40*K,C-14),(222*K,C),(404*K,C-14),(444*K,C-70)),lambda t:.72+.28*math.sin(math.pi*t)**.5) if False else r(sp((0,C-66),(36*K,C-10),(222*K,C-4),(408*K,C-10),(444*K,C-66)),lambda t:.8+.2*math.sin(math.pi*t)),orelhas(222*K,ye-4,H*1.1,64,22,50) if T else None)
    uw=392*K;g('U',haste(0,B+180,C),r(sp((0,B+182),(28,B+50),(uw/2,B-ob),(uw-28,B+50),(uw,B+182))),haste(uw,B+180,C))
    vw=212*K;g('V',r(sp((6,C-60 if T else C),(vw*.42,yc+30),(vw,B))),r(sp((vw,B),(vw*1.58,yc+30),(vw*2-6,C-60 if T else C))),orelhas(2,ye-14,H*.94,62,22,66) if T else None,orelhas(vw*2-2,ye-14,H*.94,62,22,66) if T else None)
    ww=158*K;t1=C-60 if T else C;g('W',r(sp((0,t1),(ww*.45,yc+20),(ww,B))),r(sp((ww,B),(ww*1.55,yc-10),(ww*2,C-130))),r(sp((ww*2,C-130),(ww*2.45,yc-10),(ww*3,B))),r(sp((ww*3,B),(ww*3.55,yc+20),(ww*4,t1))),orelhas(-3,ye-14,H*.94,62,22,66) if T else None,orelhas(ww*4+3,ye-14,H*.94,62,22,66) if T else None)
    g('X',r(sp((0,C),(150*K,yc+84),(306*K,B+60),(384*K,B-4),(452*K,B+44)),lambda t:1-.4*max(0,t-.75)/.25),r(sp((10,B),(180*K,yc),(376*K,C))))
    g('Y',r(sp((0,t1),(86*K,yc+94),(202*K,yc-24))),r(sp((202*K,yc-24),(316*K,yc+94),(402*K,t1))),r([(202*K,yc-24),(202*K,B)]),orelhas(-4,ye-14,H*.94,62,22,66) if T else None,orelhas(402*K+4,ye-14,H*.94,62,22,66) if T else None)
    g('Z',r(sp((8,C-46),(60*K,C),(220*K,C),(396*K,C))),r(sp((396*K,C),(210*K,yc),(0,B))),r(sp((0,B),(210*K,B),(370*K,B-8),(440*K,B+58)),lambda t:1-.35*max(0,t-.6)/.4))
    # ---------- números, todos da altura das maiúsculas baixas
    N=680-p.hv;ny=(N+B)/2;nr=170*K
    g('0',r(arco(nr,ny,nr,ny-B+ob,0,360)));g('1',r(sp((0,N-120),(70,N-70),(128*K,N))),r([(128*K,N),(128*K,B)]),r([(18,B),(240*K,B)]) if not T else r(sp((6,B),(128*K,B),(262*K,B+4)),lambda t:.92))
    g('2',r(sp((10,N-110),(66*K,N-14),(172*K,N+ob),(306*K,N-90),(282*K,ny+20),(150*K,B+130),(4,B))),r(sp((4,B),(160*K,B),(270*K,B-6),(336*K,B+50)),lambda t:1-.3*max(0,t-.6)/.4))
    g('3',r(sp((16,N-74),(84*K,N-2),(176*K,N+ob),(286*K,N-86),(250*K,ny+66),(130*K,ny+26))),r(sp((130*K,ny+26),(270*K,ny-8),(316*K,B+130),(250*K,B+20),(140*K,B-ob),(0,B+70))))
    g('4',r(sp((236*K,N),(120*K,ny+20),(0,B+158))),r(sp((0,B+158),(180*K,B+156),(372*K,B+164)),lambda t:.95),r([(262*K,ny+46),(262*K,B)]))
    g('5',r(sp((48*K,N),(180*K,N),(292*K,N+8)),lambda t:.95),r([(48*K,N),(30*K,ny+22)]),r(sp((30*K,ny+22),(150*K,ny+68),(296*K,ny-10),(312*K,B+120),(224*K,B+4),(110*K,B-ob),(0,B+66))))
    g('6',r(arco(nr,B+176,nr,176+ob,0,360)),r(sp((284*K,N-6),(140*K,N-86),(26*K,ny+30),(0,B+176))))
    g('7',r(sp((0,N-34),(60*K,N-2),(180*K,N),(330*K,N))),r(sp((330*K,N),(196*K,ny+10),(112*K,B))));g('8',r(arco(160*K,N-134,134*K,134+ob,0,360)),r(arco(160*K,B+166,166*K,166+ob,0,360)));G['9']=affinity.rotate(G['6'],180,origin=(nr,ny))
    # ---------- pontuação e acentos
    pr=H*1.16;pt=lambda x,y:Point(x,y).buffer(pr,32);vg=lambda x:unary_union([pt(x,pr),Polygon([(x-pr*.3,pr*.6),(x+pr*.98,pr*.9),(x+pr*.2,-pr*1.5),(x-pr*.5,-pr*1.7)]).buffer(5)])
    gota=lambda x:r([(x,C),(x,B+232)],lambda t:1.18-.45*t)
    G['.']=pt(0,pr);G[',']=vg(0);G[':']=unary_union([pt(0,pr),pt(0,XH-pr-40)]);G[';']=unary_union([vg(0),pt(0,XH-pr-40)]);G['…']=unary_union([pt(i*pr*3,pr) for i in range(3)]);G['·']=pt(0,ym+20);G['•']=Point(0,ym+20).buffer(pr*1.35,32)
    G['!']=unary_union([gota(0),ponto(0,pr,pr*.92) if T else pt(0,pr)]);G['?']=unary_union([r(sp((0,C-104),(54*K,C-14),(150*K,C+ob),(272*K,C-86),(240*K,yc+50),(140*K,yc-40),(132*K,B+232))),pt(134*K,pr)])
    g('-',r(sp((0,ym-8),(110,ym+4),(220,ym-4))));g('–',r(sp((0,ym-8),(170,ym+4),(340,ym-4))));g('—',r(sp((0,ym-8),(260,ym+6),(520,ym-4))));g('_',r([(0,-60),(400,-60)]))
    g('+',r([(0,ny),(290,ny)]),r([(145,ny-145),(145,ny+145)]));g('×',r([(20,ny-110),(240,ny+110)]),r([(20,ny+110),(240,ny-110)]));g('=',r([(0,ny+74),(290,ny+74)]),r([(0,ny-74),(290,ny-74)]));g('/',r([(0,B-40),(250,C+30)]))
    g('(',r(sp((130,A+10),(30,yc+190),(0,yc),(30,yc-190),(130,D+110)),lambda t:.75+.35*math.sin(math.pi*t)));G[')']=affinity.scale(G['('],-1,1,origin=(65,0))
    asp=lambda x:r([(x,C+10),(x,C-140)],lambda t:1.05-.4*t);G["'"]=asp(0);G['"']=unary_union([asp(0),asp(H*2.9)]);G['’']=affinity.translate(vg(0),0,CAP-pr*2);G['‘']=affinity.rotate(G['’'],180);d_=H*2.9;G['”']=unary_union([G['’'],affinity.translate(G['’'],d_)]);G['“']=affinity.rotate(G['”'],180)
    o_=affinity.scale(G['o'],.5,.52,origin=(0,0));G['º']=affinity.translate(o_,0,CAP-.52*XH);G['ª']=affinity.translate(affinity.scale(G['a'],.5,.52,origin=(0,0)),0,CAP-.52*XH);G['°']=G['º']
    b_=affinity.scale(G['o'],.62,.56,origin=(0,0));G['%']=unary_union([affinity.translate(b_,0,CAP-.56*XH),affinity.translate(b_,330,0),r([(90,B),(440,C)])]);g('*',*[r([(130-110*math.cos(t),C-110-110*math.sin(t)),(130+110*math.cos(t),C-110+110*math.sin(t))],lambda q:.75) for t in(math.pi/2,math.pi/6,-math.pi/6)])
    g('&',r(sp((420*K,B+24),(300*K,B+130),(120*K,yc+90),(110*K,C-60),(200*K,C+ob),(286*K,C-80),(200*K,yc+40),(50*K,yc-90),(30*K,B+96),(150*K,B-ob),(300*K,B+80),(376*K,yc-30))))
    g('#',r([(90,B),(150,C)]),r([(270,B),(330,C)]),r([(0,yc+100),(420,yc+100)]),r([(0,yc-100),(420,yc-100)]));g('<',r([(230,ny+130),(0,ny)]),r([(0,ny),(230,ny-130)]));g('>',r([(0,ny+130),(230,ny)]),r([(230,ny),(0,ny-130)]))
    q=.82
    AC={'´':r([(-34,0),(52,104)],lambda t:.62+.42*t),'`':r([(34,0),(-52,104)],lambda t:.62+.42*t),'ˆ':unary_union([r(sp((-96,0),(0,98)),lambda t:.62+.2*t),r(sp((0,98),(96,0)),lambda t:.82-.2*t)]),'˜':r(sp((-122,14),(-62,66),(6,34),(66,8),(124,60)),lambda t:.6+.36*math.sin(math.pi*t)),'¨':unary_union([Point(-82,40).buffer(H*1.02,24),Point(82,40).buffer(H*1.02,24)])}
    ced=r(sp((4,14),(-14,-44),(58,-86),(24,-150),(-62,-150)),lambda t:.72)
    from collections import OrderedDict
    def mei(c): # centro óptico do topo
        q=G[c].bounds;return {'a':cx-4,'i':0,'ı':0,'e':cx,'o':cx,'u':n1/2,'c':cx,'n':n1*.5,'A':a2,'E':170*K,'I':0,'O':Rx,'U':uw/2,'C':Rx,'N':nw/2}[c]
    for base,ac in (('a','´`ˆ˜¨'),('e','´`ˆ¨'),('i','´`ˆ¨'),('o','´`ˆ˜¨'),('u','´`ˆ¨'),('n','˜')):
        for k in ac:
            for M in(0,1):
                b=base.upper() if M else base;bb='ı' if b=='i' else b;ch=__import__('unicodedata').normalize('NFC',b+{'´':'\u0301','`':'\u0300','ˆ':'\u0302','˜':'\u0303','¨':'\u0308'}[k]);topo=G[bb].bounds[3];y=topo+(50 if M and T else 38 if M else 46)+p.hv*.8;a=AC[k]
                if M:a=affinity.scale(a,1.05,.78,origin=(0,0))
                if M and T and base in 'o':y-=58;a=affinity.scale(a,.82,.9,origin=(0,0))
                if M and T and base in 'u':y-=50
                G[ch]=unary_union([G[bb],affinity.translate(a,mei(b)+(26 if k=='´' else -26 if k=='`' else 0)*0,y)])
    G['ç']=unary_union([G['c'],affinity.translate(ced,cx,-2)]);G['Ç']=unary_union([G['C'],affinity.translate(ced,Rx,-2)])
    return G
def espaca(G,alvo): # espaço óptico: iguala o branco médio dos lados de cada letra (ideia do Kindersley: o ritmo vale mais que a forma)
    o={}
    for c,s in G.items():
        x0,y0,x1,y1=s.bounds;alta=c.isupper() or c.isdigit();za,zb=(0,CAP) if alta else (0,XH)
        if y1<za+40 or y0>zb-40 or (y1-y0)<200:za,zb=y0,max(y1,y0+1)
        L=[];Rr=[];fundo=.16*XH;import shapely
        N=26
        for i in range(N):
            y=za+(zb-za)*(i+.5)/N;w=s.intersection(shapely.LineString([(x0-9,y),(x1+9,y)]))
            if w.is_empty:L.append(fundo);Rr.append(fundo)
            else:q=w.bounds;L.append(min(fundo,q[0]-x0));Rr.append(min(fundo,x1-q[2]))
        f=1.12 if alta else 1;l=alvo*f-sum(L)/N;d=alvo*f-sum(Rr)/N;m=alvo*.10;l,d=max(m,l),max(m,d);o[c]=(l-x0,l+(x1-x0)+d,L,Rr)
    return o
