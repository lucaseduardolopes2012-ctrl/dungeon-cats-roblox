import math,bpy,numpy as np
from forma import *
from mathutils import Matrix,Vector
OB={}
def heroi(util,cara,cor='k#ff5a2e',pan=0):
    nova=util.nova # # bloquinho original: cabeca, tronco, bracos e pernas separados
    pele='k#ffc890';h=nova('h_cabeca',(0,0,4.0));caixa(h,(0,0,4.65),(1.32,1.24,1.30),pele,None,.26,meio=False)
    caixa(h,(0,.10,5.28),(1.50,1.44,.42),'k#5a2f1a',None,.14,meio=False);caixa(h,(0,.62,4.75),(1.46,.36,1.1),'k#5a2f1a',None,.12,meio=False);[tubo(h,[(x,-.35,5.35),(x*1.25,-.75,5.55),(x*1.3,-.95,5.2)],[.24,.20,.04],'k#5a2f1a',seg=6,n=6,rug=0) for x in(-.5,-.2,.12,.45)]
    K='k#17122a';F=-.63
    for s in(-1,1):bola(h,(s*.31,F,4.80),(.25,.10,.30 if cara!='bravo' else .24),'luz_b',None,2);bola(h,(s*.31+pan*.06,F-.09,4.79),(.115,.05,.14),K,None,2)
    d=dict(susto=-22,feliz=-8,bravo=24)[cara];[tubo(h,[(s*.55,F-.02,5.10+s*0+math.sin(math.radians(d))*.0+(.10 if d<0 else .06)*(1 if d>0 else -1)),(s*.32,F-.08,5.16),(s*.10,F-.02,5.10-(.12 if d>0 else -.06))],.06,'k#5a2f1a',seg=6,n=6,rug=0) for s in(-1,1)]
    if cara=='susto':bola(h,(0,F,4.28),(.26,.10,.30),'k#5a1020',None,2);bola(h,(0,F-.05,4.12),(.17,.08,.12),'k#ff6a80',None,1);[bola(h,(s*.72,-.45,5.0-.2*k),(.07,.07,.13),'k#8adfff',None,1) for s in(-1,1) for k in(0,)]
    elif cara=='feliz':bola(h,(0,F,4.32),(.40,.09,.24),'k#5a1020',None,2);caixa(h,(0,F-.08,4.46),(.58,.06,.11),'luz_b',None,.02,meio=False);bola(h,(0,F-.05,4.18),(.22,.08,.10),'k#ff6a80',None,1)
    else:caixa(h,(0,F-.04,4.28),(.62,.10,.26),'luz_b',None,.05,meio=False);[tubo(h,[(x,F-.11,4.16),(x,F-.11,4.40)],.018,K,seg=4,n=3,rug=0) for x in(-.18,0,.18)]
    t=nova('h_tronco');caixa(t,(0,0,3.0),(2.0,1.0,2.0),cor,None,.12,meio=False);caixa(t,(0,-.03,3.1),(.9,1.02,.8),'k#ffd23a',None,.06,meio=False)
    for s,n in((-1,'D'),(1,'E')):b=nova('h_braco'+n,(s*1.5,0,3.75));caixa(b,(s*1.5,0,3.0),(.96,.96,2.0),pele,None,.13,meio=False);caixa(b,(s*1.5,0,3.72),(1.0,1.0,.6),cor,None,.13,meio=False);p=nova('h_perna'+n,(s*.5,0,2.0));caixa(p,(s*.5,0,1.0),(.97,.97,2.0),'k#2a56d8',None,.12,meio=False);caixa(p,(s*.5,-.06,.25),(1.02,1.16,.5),'k#ffffff',None,.12,meio=False)
def poe(n,x,y,z=0,g=0,e=1.,rx=0,ry=0,M=None):
    o=bpy.data.objects.new('i',OB[n].data);bpy.context.collection.objects.link(o);B=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(g),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Scale(e,4);o.matrix_world=B@(M or Matrix());return B
def gira(util,n,rx=0,ry=0,rz=0):j=Vector(util.J[n]);return Matrix.Translation(j)@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Translation(-j)
def boneco(util,x,y,z,g,e,D=(0,0,0),E=(0,0,0),pd=0,pe=0,cab=(0,0,0),rx=0,ry=0,arma=False):
    a=(x,y,z,g,e,rx,ry);B=poe('h_tronco',*a);poe('h_cabeca',*a,gira(util,'h_cabeca',*cab));poe('h_bracoD',*a,gira(util,'h_bracoD',*D));poe('h_bracoE',*a,gira(util,'h_bracoE',*E));poe('h_pernaD',*a,gira(util,'h_pernaD',pd));poe('h_pernaE',*a,gira(util,'h_pernaE',pe))
    if arma:o=bpy.data.objects.new('i',OB['desentupidor'].data);bpy.context.collection.objects.link(o);o.matrix_world=B@gira(util,'h_bracoD',*D)@Matrix.Translation((-1.5,-.35,2.05))@Matrix.Rotation(math.radians(90),4,'X')@Matrix.Translation((0,0,-.7))@Matrix.Scale(1.05,4)
