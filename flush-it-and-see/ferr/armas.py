# desentupidores tematicos (mesma pegada do simples: cabo em pe, ventosa em cima, altura ~5) e bonecos de treino
from util import *
OU='ouro_m';BR='k#fffaf4';K='k#241a3a';MD='madeirac'
g=np.random.RandomState(61)
def ventosa(p,m,z=3.8,e=1.,m2=None):torno(p,(0,0,z),[(.22*e,0),(.45*e,.12*e),(.95*e,.45*e),(1.12*e,.95*e),(1.18*e,1.05*e),(1.02*e,1.08*e),(.80*e,.55*e),(.001,.35*e)],m,None,30);anel(p,(0,0,z+1.04*e),1.13*e,1.13*e,.09*e,m2 or m,None,32,6)
def cabo(p,m,r=.17,h=3.9,fim=OU):tubo(p,[(0,0,0),(0,0,h)],r,m,seg=12,n=4,rug=0);bola(p,(0,0,0),(r*1.6,r*1.6,r*1.6),fim,None,2)
def d1():p=nova('d1');cabo(p,'k#e8a850',fim='k#ffd23a');ventosa(p,'k#ff3a3a')
def d2(): # vovo: croche e laco
    p=nova('d2');cabo(p,BR,.2);[tubo(p,[(math.cos(a)*.21,math.sin(a)*.21,z) for a,z in zip(np.linspace(q,q+18,40),np.linspace(.2,3.7,40))],.06,'k#ff7ab0',seg=5,n=70,rug=0) for q in(0,3.14)];ventosa(p,'k#ff8ac0',3.8,1.08,'croche');[bola(p,(math.cos(a)*1.25,math.sin(a)*1.25,4.92),(.17,.17,.15),'croche',None,1) for a in np.arange(18)*.349]
    for s in(-1,1):tubo(p,[(0,-.3,3.3),(s*.6,-.45,3.75),(s*1.05,-.4,3.4),(s*.6,-.45,3.05),(0,-.3,3.3)],[.12,.2,.24,.2,.12],'k#ff4a8a',seg=8,n=20,rug=0,ach=.5);tubo(p,[(0,-.35,3.25),(s*.4,-.5,2.5)],[.12,.18],'k#ff4a8a',seg=6,n=4,rug=0,ach=.4)
    bola(p,(0,-.42,3.3),(.2,.18,.2),OU,None,2)
def d3(): # posto: cano com chave e pneu
    p=nova('d3');cabo(p,'aco_s',.2,fim='lata_v');[cx(p,(0,0,.7+k*.35),(.5,.5,.2),'borr',.05) for k in range(4)];anel(p,(0,0,4.3),.95,.95,.34,'borr',None,28,9);[cx(p,(math.cos(a)*1.3,math.sin(a)*1.3,4.3),(.14,.26,.5),'borr',.04,eul(0,0,math.degrees(a))) for a in np.arange(16)*.3927];ventosa(p,'lata_v',4.1,1.05,BR);[placa(p,[(-.24,-.1),(.24,.1),(.24,.26),(-.24,.06)],.06,(0,-.22,2.4+k*.36),eul(90),'k#ffc81e' if k%2==0 else 'borr') for k in range(4)]
    tubo(p,[(.2,0,2.0),(.8,0,2.2),(.9,0,3.0),(.55,0,3.6)],.1,'lata_a',seg=7,n=10,rug=0)
def d4(): # gosma
    p=nova('d4');tubo(p,[(0,0,0),(.12,0,1.2),(-.1,0,2.4),(0,0,3.9)],[.16,.2,.17,.24],'k#7a4ad0',seg=11,n=14,rug=0);[bola(p,(math.cos(a)*.2,math.sin(a)*.2,z),(.11,.11,.11),'luz_g',None,1) for a,z in zip(np.arange(7)*2.4,np.linspace(.5,3.4,7))];ventosa(p,'k#5ac83a',3.7,1.12,'luz_g');[tubo(p,[(math.cos(a)*1.25,math.sin(a)*1.25,4.85),(math.cos(a)*1.32,math.sin(a)*1.32,4.5-h*.4),(math.cos(a)*1.3,math.sin(a)*1.3,4.4-h)],[.17,.1,.13],'luz_g',seg=6,n=6,rug=0) for a,h in zip(np.arange(8)*.785,(.5,.2,.7,.3,.6,.2,.5,.8))];bola(p,(0,-.98,4.35),(.34,.22,.36),BR,None,2);bola(p,(0,-1.16,4.35),(.16,.12,.2),K,None,1);bola(p,(0,0,0),(.32,.32,.32),'luz_g',None,2)
def cris(p,o,d,r,h,m):
    M=base(nz(d));o=np.array(o,float);tubo(p,[o,o+nz(d)*h*.65,o+nz(d)*h],[r*.85,r,.02],m,seg=6,n=2,rug=0)
def d5(): # gelo
    p=nova('d5');cabo(p,'gelo_a',.2,fim='gelo_e');ventosa(p,'gelo_e',3.8,1.08,BR);[cris(p,(math.cos(a)*1.0,math.sin(a)*1.0,4.5),(math.cos(a),math.sin(a),.9),.2,h,'gelo_a') for a,h in zip(np.arange(9)*.698,(.9,.6,1.1,.7,.9,.6,1.,.7,.8))];[cris(p,(math.cos(a)*.15,math.sin(a)*.15,z),(math.cos(a),math.sin(a),.4),.1,.5,'gelo_a') for a,z in((0,1.2),(2.2,2.0),(4.4,2.8))];[tubo(p,[(math.cos(a)*1.2,math.sin(a)*1.2,4.8),(math.cos(a)*1.22,math.sin(a)*1.22,4.8-h)],[.12,.01],'luz_c',seg=5,n=3,rug=0) for a,h in zip(np.arange(10)*.628+.3,(.5,.8,.4,.7,.5,.9,.4,.6,.8,.5))]
def d6(): # lava
    p=nova('d6');tubo(p,[(0,0,0),(0,0,3.9)],[.2,.26],'basal',seg=7,n=5,rug=.12);[tubo(p,[(math.cos(a)*.25,math.sin(a)*.25,z),(math.cos(a+.5)*.27,math.sin(a+.5)*.27,z+.5),(math.cos(a+.2)*.26,math.sin(a+.2)*.26,z+1)],.05,'luz_f',seg=4,n=6,rug=0) for a,z in((0,.4),(2,1.4),(4,2.4),(5,.9))];ventosa(p,'basal',3.8,1.12,'luz_f');[tubo(p,[(math.cos(a)*.7,math.sin(a)*.7,4.32),(math.cos(a+.15)*1.05,math.sin(a+.15)*1.05,4.65),(math.cos(a)*1.29,math.sin(a)*1.29,4.95)],.07,'luz_f',seg=5,n=6,rug=0) for a in np.arange(7)*.8976];[tubo(p,[(math.cos(a)*.6,math.sin(a)*.6,4.6),(math.cos(a)*.75,math.sin(a)*.75,5.3),(math.cos(a)*.35,math.sin(a)*.35,h)],[.26,.24,.02],m,seg=7,n=7,rug=0) for a,h,m in((0,6.0,'luz_f'),(1.3,6.3,'luz_y'),(2.6,5.9,'luz_f'),(3.9,6.4,'luz_f'),(5.2,6.1,'luz_y'))];[tubo(p,[(s*.3,0,3.5),(s*.9,0,3.7),(s*1.1,0,4.2)],[.2,.15,.02],'osso',seg=7,n=6,rug=0) for s in(-1,1)]
def d7(): # galaxia
    p=nova('d7');cabo(p,'nave_e',.18,fim='luz_m');[torno(p,(0,0,z),[(.2,-.14),(.3,-.08),(.3,.08),(.2,.14)],m,None,18) for z,m in((.8,'luz_c'),(1.7,'luz_m'),(2.6,'luz_c'),(3.4,'luz_m'))];ventosa(p,'nave_r',3.8,1.12,'luz_c');M=eul(16,12);anel(p,(0,0,4.4),1.75,1.75,.09,'luz_y',M,44,5);anel(p,(0,0,4.4),2.0,2.0,.05,'luz_m',M,44,5);bola(p,M@V3(1.75,0,0)+V3(0,0,4.4),(.26,.26,.26),'luz_c',None,2);bola(p,M@V3(-1.4,-1.4,0)+V3(0,0,4.4),(.18,.18,.18),'k#ff8ac0',None,2);bola(p,(0,0,4.95),(.55,.55,.5),'luz_c',None,2);[estrela(p,(math.cos(a)*1.1,math.sin(a)*1.1,4.55),.18,'luz_b',base(nz((math.cos(a),math.sin(a),-.5))),5,.06) for a in np.arange(6)*1.047]
def d8(): # real
    p=nova('d8');cabo(p,OU,.2,fim='k#ff3a5a');[torno(p,(0,0,z),[(.2,-.16),(.36,0),(.2,.16)],OU,None,18) for z in(.6,3.3)];tubo(p,[(math.cos(a)*.22,math.sin(a)*.22,z) for a,z in zip(np.linspace(0,16,40),np.linspace(.9,3.0,40))],.07,'k#c02a5a',seg=5,n=70,rug=0);ventosa(p,OU,3.8,1.12,'k#c02a5a');[(tubo(p,[(math.cos(a)*1.2,math.sin(a)*1.2,4.95),(math.cos(a)*1.4,math.sin(a)*1.4,5.75)],[.3,.05],OU,seg=6,n=3,rug=0),bola(p,(math.cos(a)*1.42,math.sin(a)*1.42,5.85),(.17,.17,.17),('k#ff3a5a','k#3aa0ff','k#3ad07a')[k%3],None,1)) for k,a in enumerate(np.arange(8)*.7854)];[bola(p,(math.cos(a)*1.2,math.sin(a)*1.2,4.7),(.14,.14,.16),('k#3aa0ff','k#ff3a5a')[k%2],None,1) for k,a in enumerate(np.arange(8)*.7854+.39)]
def boneco(n,corpo,aro,base_m,alvo): # vaso de treino em cima de mola
    p=nova(n);torno(p,(0,0,0),[(3.4,0),(3.5,.4),(3.0,.8),(1.6,1.0),(.001,1.0)],base_m,None,34);anel(p,(0,0,.45),3.5,3.5,.18,aro,None,36,6);tubo(p,[(math.cos(a)*.8,math.sin(a)*.8,z) for a,z in zip(np.linspace(0,25,70),np.linspace(.9,3.2,70))],.2,'aco_s',seg=7,n=110,rug=0)
    torno(p,(0,0,3.1),[(1.5,0),(1.2,.7),(1.1,1.4),(1.9,2.8),(2.4,3.6),(2.4,4.1),(1.7,4.1),(.001,3.7)],corpo,np.diag([1,1.1,1]),34);cx(p,(0,1.9,9.0),(4.2,1.7,4.4),corpo,.5);cx(p,(0,1.9,11.4),(4.8,2.2,.7),aro,.25)
    for r,c in((1.7,alvo),(1.2,BR),(.7,alvo)):torno(p,(0,1.02-.05*(1.7-r),9.0),[(r,0),(r,.1),(.001,.12)],c,eul(90),28)
    tubo(p,[(-2.4,0,7),(-3.6,-.6,7.6),(-4.0,-1.4,8.6)],[.5,.42,.4],corpo,seg=9,n=9,rug=0);tubo(p,[(2.4,0,7),(3.6,-.6,7.6),(4.0,-1.4,8.6)],[.5,.42,.4],corpo,seg=9,n=9,rug=0);[bola(p,(s*4.0,-1.6,9.0),(.95,.95,.95),'k#ff3a4a',None,3) for s in(-1,1)];[(bola(p,(s*.8,-2.1,6.6),(.62,.4,.8),BR,None,2),bola(p,(s*.72,-2.5,6.55),(.3,.18,.45),K,None,2),cx(p,(s*.85,-2.5,7.5),(1.1,.24,.28),K,.08,eul(0,s*18))) for s in(-1,1)];tubo(p,[(-.6,-2.62,5.6),(0,-2.7,5.8),(.6,-2.62,5.6)],.11,K,seg=6,n=7,rug=0)
def treinos():
    boneco('x_treino1','madeirac','tabua','tora','k#ff4a4a');boneco('x_treino2','conc','aco_s','conc','k#ff8a2a');boneco('x_treino3','aco_s','lata_a','aco_s','k#3a8aff');boneco('x_treino4',OU,'k#c02a5a',OU,'k#c02a5a')
def tudo():
    for f in(d1,d2,d3,d4,d5,d6,d7,d8,treinos):f()
    return P
