import sys,math,numpy as np,bpy,cena
cena.limpa();import monstros,cenario
from forma import *
from monstros import P,nova,pena,dobra,rebite
def moeda():
    p=nova('moeda');M=eul(90);torno(p,(0,0,0),[(.001,.10),(.72,.10),(.78,.17),(.95,.17),(1.,.10),(1.,-.10),(.95,-.17),(.001,-.17)],'ouro_m',M,64);cenario.raio_(p,(0,-.14,0),1.15,'ouro_m',.10);[rebite(p,M@V3(math.cos(a)*.865,math.sin(a)*.865,.17),.045,'ouro_m') for a in np.arange(20)*.31416]
def espada():
    p=nova('espada');K=eul(0,35);q=Peca('t');O=[(-.17,-.35),(-.20,.6),(0,1.15),(.20,.6),(.17,-.35)];V=[(x,y,z) for y in (0,) for x,z in O]+[(0,-.09,-.35),(0,-.09,.62),(0,.09,-.35),(0,.09,.62)];q.add(V,[[0,5,6,1],[1,6,2],[2,6,3],[3,6,5,4],[1,8,7,0],[2,8,1],[3,8,2],[4,7,8,3]],'aco_m',np.array(V));caixa(q,(0,0,-.42),(.92,.24,.17),'ouro_m',None,.06,meio=False);[bola(q,(s*.46,0,-.42),(.12,.14,.12),'ouro_m') for s in (-1,1)];tubo(q,[(0,0,-.5),(0,0,-.98)],.10,'couro',seg=10,n=5);bola(q,(0,0,-1.06),(.16,.16,.16),'ouro_m',n=3);bola(q,(0,-.13,-.42),(.10,.06,.10),'luz_azul')
    p.V=[v@K.T for v in q.V];p.G=q.G;p.T=q.T;p.F=q.F;p.M=q.M;p.mats=q.mats;p.n=q.n
def sandalia():
    p=nova('sandalia');O=[(-.95,.0),(-.4,.02),(.2,.0),(.95,-.04)];tubo(p,[(-1,0,-.52),(-.45,0,-.42),(.2,0,-.60),(.95,0,-.62)],[.30,.26,.36,.28],'couro',seg=14,n=20,ach=.35,rug=0);tubo(p,[(-1,0,-.40),(-.45,0,-.30),(.2,0,-.48),(.95,0,-.50)],[.27,.23,.33,.25],'ouro_m',seg=14,n=20,ach=.22,rug=0)
    for x,h in ((.62,.18),(.28,.30),(-.02,.46)):tubo(p,[(x,-.34,-.50),(x-.05,-.24,-.50+h*.8),(x-.07,0,-.42+h),(x-.05,.24,-.50+h*.8),(x,.34,-.50)],.065,'ouro_m',seg=8,n=18,rug=0)
    for z,r in ((.02,.30),(.36,.33)):anel(p,(-.68,0,z),r,r*.95,.065,'ouro_m',None,32,8)
    tubo(p,[(-1.0,0,-.40),(-1.0,0,.1),(-.98,0,.42)],[.16,.14,.12],'couro',seg=8,n=8,ach=.6)
    for k in range(3):
        for i in range(6-k):pena(p,(-.82-.04*i,-.36-.03*k,.02+.05*k),V3(-.95+.10*i,-.05,.05+.26*i+.1*k),V3(0,-1,0),(1.15-.27*k)*(1-.05*i),.15,'toga' if k else 'pr3',-.08,7)
    bola(p,(-.76,-.40,.06),(.13,.08,.13),'ouro_m')
def raio():p=nova('raio');cenario.raio_(p,(0,0,0),2.3,'ouro_m',.34)
def sacola(): # templo
    p=nova('templo_i');caixa(p,(0,0,-.85),(2.1,1.2,.18),'marmore_l',None,.03);caixa(p,(0,0,-.68),(1.85,1.0,.18),'marmore_l',None,.03);[cenario.fuste(p,-.6,.35,.15,.13,nf=8) if x is None else None for x in ()]
    for x in (-.7,-.23,.23,.7):q=Peca('t');cenario.fuste(q,-.6,.36,.155,.135,nf=8);p.add(np.vstack(q.V)+V3(x,-.3,0),q.F,'marmore_l',np.vstack(q.G))
    caixa(p,(0,.15,-.1),(1.5,.5,.95),'luz_ouro',None,.02);caixa(p,(0,0,.44),(1.95,1.05,.18),'marmore_l',None,.03);V=[(-1.05,-.52,.54),(1.05,-.52,.54),(0,-.52,1.12)];p.add(V,[[0,1,2]],'azul_t',np.array(V));[tubo(p,[(s*1.1,-.5,.56),(0,-.5,1.18)],.09,'ouro_m',seg=8,n=3,rug=0) for s in (-1,1)];bola(p,(0,-.56,.76),(.15,.08,.15),'ouro_m')
for f in (moeda,espada,sandalia,raio,sacola,cenario.microondas):f()
O=cena.monta(P);cena.estudio(chao=False,forca=.9);S=bpy.context.scene;S.render.film_transparent=True;S.view_settings.exposure=-.15;S.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#dfe8ff')
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.035;o.location*=.25
for n,vis in (('moeda',['moeda']),('espada',['espada']),('sandalia',['sandalia']),('raio',['raio']),('templo',['templo_i']),('forno',['micro','micro_porta'])):
    for k,o in O.items():o.hide_render=k not in vis
    f=n=='forno'
    if f:
        for o in bpy.data.objects:
            if o.type=='LIGHT':o.data.energy*=9;o.location*=2.6
    sd=n=='sandalia';cena.foto(f'/tmp/ic_{n}.png',(-3.2,-15,6.2) if f else (-1.1,-6,1.1),(0,0,3.3) if f else (-.32,0,.22) if sd else (0,0,0),58 if f else 62 if sd else 76,300,300,24);print(n,flush=True)
