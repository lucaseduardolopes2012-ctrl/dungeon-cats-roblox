# o micro-ondas gigante e o que fica em volta
from forma import *
import coisas as cs
from coisas import massa,tub,tor
P={};J={}
def nova(n,j=(0,0,0)): P[n]=Peca(n);J[n]=np.array(j,float);return P[n]
def cx(p,c,s,m,M=None,b=.08): caixa(p,c,s,m,M,b,0,(.5,.5,.5))
CI,CE='k#ff6fae','k#fff4e2'
def micro():
    p=nova('micro');W,D,H=6.4,4.4,4.2;z0=.55
    for s in (-1,1): # casca: teto, chao, lados, fundo
        cx(p,(s*(W/2-.18),0,z0+H/2),(.36,D,H),CI,None,.16)
    cx(p,(0,0,z0+H-.18),(W,D,.36),CI,None,.16);cx(p,(0,0,z0+.18),(W,D,.36),CI,None,.16);cx(p,(0,D/2-.15,z0+H/2),(W-.1,.30,H-.1),'k#ff8fc0',None,.1)
    cx(p,(2.25,-.1,z0+H/2),(1.55,D-.25,H-.5),CI,None,.12) # painel
    cx(p,(2.28,-D/2-.02,z0+H/2),(1.55,.16,H-.55),CE,None,.07)
    for s in (-1,1):
        for y in (-1.5,1.5):tor(p,(s*2.5,y,0),[(.001,0),(.34,0),(.38,.1),(.30,.6),(.001,.6)],'k#4a4560',None,16)
    cx(p,(-.75,.1,z0+.42),(4.5,3.6,.10),'k#ffe7b0',None,.03);cx(p,(-.75,1.85,z0+H/2),(4.5,.10,3.3),'k#ffe7b0',None,.03) # miolo claro
    for x in (-3.02,1.45):cx(p,(x+.05,0,z0+H/2),(.08,3.6,3.3),'k#ffd98a',None,.03)
    for i in range(3):
        for j in range(3):
            if (i,j)!=(1,0):massa(p,(1.86+i*.42,-D/2-.12,z0+1.35+j*.42),(.16,.07,.16),['k#7fd6ff','k#ffd34d','k#9be37a'][(i+j)%3],None,None,2)
    cx(p,(2.28,-D/2-.12,z0+3.25),(1.25,.08,.62),'k#2a2440',None,.05);tor(p,(2.28,-D/2-.10,z0+.78),[(.001,.16),(.30,.15),(.36,.06),(.38,0)],'k#ff5a4a',eul(90),24)
    for s in (-1,1):tub(p,[(s*1.3,.6,z0+H),(s*1.55,.6,z0+H+.75),(s*2.05,.6,z0+H+1.35)],.055,'k#5a5570',seg=8,n=9);massa(p,(s*2.08,.6,z0+H+1.45),(.22,.22,.22),['k#ffd34d','k#7fd6ff'][s>0],None,None,3)
    p=nova('prato',(-.75,-.05,z0+.5));tor(p,J['prato'],[(.001,.0),(1.45,0),(1.6,.07),(1.62,.13),(1.52,.12),(1.35,.06),(.001,.06)],'k#bfeaff',None,36)
    p=nova('porta',(-3.1,-D/2-.05,z0+H/2));c=np.array([-.78,-D/2-.16,z0+H/2])
    for s in (-1,1):cx(p,c+V3(s*2.10,0,0),(.55,.26,H-.35),CI,None,.11);cx(p,c+V3(0,0,s*1.68),(4.75,.26,.55),CI,None,.11)
    cx(p,c+V3(1.98,-.32,0),(.17,.17,2.3),CE,None,.08);[cx(p,c+V3(1.98,-.18,q),(.14,.3,.14),CE,None,.05) for q in (-1.0,1.0)]
    p=nova('vidro',J['porta']);cx(p,c,(3.9,.06,3.1),'k#8fd8ff',None,.02)
    p=nova('visor',(2.28,-D/2-.17,z0+3.25));cx(p,J['visor'],(1.12,.03,.50),'luz',None,.01)
def botao():
    p=nova('base_botao');tor(p,(0,0,0),[(.001,0),(1.25,0),(1.30,.12),(1.18,.34),(1.0,.38),(.001,.38)],'k#ffd34d',None,32)
    for k in range(10):a=k*.628;massa(p,(math.cos(a)*1.12,math.sin(a)*1.12,.33),(.09,.09,.07),'k#ff5a4a',None,None,2)
    p=nova('botao',(0,0,.36));tor(p,(0,0,.30),[(.001,.44),(.55,.42),(.82,.32),(.92,.12),(.92,0)],'k#ff3b3b',None,32)
def cerca():
    p=nova('cerca') # 4 m
    for i in range(5):placa(p,[(-.30,0),(.30,0),(.30,1.05),(0,1.38),(-.30,1.05)],.13,((i-2)*.8,0,.05),np.stack([V3(1,0,0),V3(0,0,1),V3(0,-1,0)],1),CE,.04,(.5,.5,.5))
    for z in (.42,.88):cx(p,(0,.12,z),(4.0,.10,.16),'k#ffb3d4',None,.04)
def arvore():
    p=nova('arvore');tub(p,[(0,0,0),(.05,0,1.2),(0,0,2.2)],[.38,.27,.24],'k#a5683a',seg=14,n=8,rug=.03);[massa(p,c,(r,r,r*.86),m,lambda v,w:w*(1+.03*math.sin(v[0]*9+v[2]*7)),None,3) for c,r,m in (((0,0,3.1),1.35,'k#5fc94f'),((.95,.2,2.7),.85,'k#4fb845'),((-.9,-.15,2.75),.9,'k#57c04a'),((.15,-.6,3.9),.85,'k#74d95c'))]
    for a in range(5):massa(p,(math.cos(a*1.26)*1.2,math.sin(a*1.26)*1.2,2.7+.4*(a%3)),(.17,.17,.17),'k#ff5a6a',None,None,2)
def nuvem():
    p=nova('nuvem');[massa(p,c,(r,r*.8,r*.72),'k#ffffff',None,None,3) for c,r in (((0,0,0),1.5),((1.5,.1,-.2),1.05),((-1.5,-.1,-.2),1.1),((.6,-.3,.6),1.0),((-.7,.2,.5),.95))]
def placa_():
    p=nova('placa');[tub(p,[(s*1.4,0,0),(s*1.4,0,2.3)],.13,'k#a5683a',seg=10,n=3) for s in (-1,1)];cx(p,(0,-.05,2.3),(3.9,.22,1.5),'k#ffd34d',None,.12);cx(p,(0,-.17,2.3),(3.6,.06,1.22),CE,None,.05)
def esteira():
    p=nova('esteira') # 4 m de comprimento em Y
    for s in (-1,1):cx(p,(s*1.35,0,.32),(.28,4.0,.5),'k#7a6cff',None,.09)
    cx(p,(0,0,.28),(2.5,4.0,.26),'k#3a3654',None,.03)
    for i in range(5):cx(p,(0,(i-2)*.8,.42),(2.4,.12,.05),'k#565078',None,.02)
def tudo():
    for f in (micro,botao,cerca,arvore,nuvem,placa_,esteira):f()
    return P
if __name__=='__main__':tudo();print({n:p.tris() for n,p in P.items()})
