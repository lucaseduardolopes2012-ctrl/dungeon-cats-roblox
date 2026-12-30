# monta uma sala inteira e fotografa. uso: foto_sala.py modulo chave [jogo|cima|canto...] [cheio]
import sys,math,time,importlib,numpy as np,bpy,cena
cena.limpa();import util,privadas,capa_base as cb
from mathutils import Vector
MO=importlib.import_module(sys.argv[1]);CH=sys.argv[2];hx=cena.hx;MO.tudo();T={n:p.tris() for n,p in util.P.items()};L=MO.lugares();print(T,'\nna sala',sum(T[q[0]] for q in L),len(L),flush=True)
if CH!='-':getattr(privadas,CH)()
else:
    import coisas as _c;_c.privada()
import coisas;coisas.desentupidor();cb.heroi(util,'bravo');OB=cena.monta(util.P)
for o in OB.values():o.hide_render=True;o.location=(0,0,-900)
cb.OB=OB
for q in L:cb.poe(*q)
def mut(x,y,g,e,ab=20,z=0):cb.poe(CH,x,y,z,g,e);cb.poe(CH+'_t',x,y,z,g,e,0,0,cb.gira(util,CH+'_t',-ab))
if CH!='-':mut(12,45,-16,1.35,24,2.2);mut(-15,56,20,1.75,16);mut(24,74,-22,.95,22,2.4);mut(-28,92,14,1.2,14);mut(0,136,0,2.9,18,getattr(MO,'ZCHEFE',0))
cb.boneco(util,-1.5,24,0,186,1.0,(-128,0,-8),(24,0,14),-24,28,(0,0,0),5,-3,True)
if CH=='-':[cb.poe(n,s*44,136-(20+k*31),.6,-s*90,1.72) for n in('casa','casa_t','alavanca','agua_c') if n in OB for s in(-1,1) for k in range(4)]
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.cycles.diffuse_bounces=2;S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Punchy';S.view_settings.exposure=.5
CE=getattr(MO,'CEU',('#b4dcff',.62,4.2,'#ffdba8'));w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;b=w.node_tree.nodes['Background'];b.inputs[0].default_value=hx(CE[0]);b.inputs[1].default_value=CE[1]
l=bpy.data.lights.new('s','SUN');l.energy=CE[2];l.angle=.05;l.color=hx(CE[3])[:3];o=bpy.data.objects.new('s',l);o.rotation_euler=Vector((.62,.42,-.95)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
for x,z,y,c,r,f in MO.LUZ:l=bpy.data.lights.new('p','POINT');l.energy=r*r*1.9*f;l.color=hx(c)[:3];l.shadow_soft_size=2.5;o=bpy.data.objects.new('p',l);o.location=(x,y,z);bpy.context.collection.objects.link(o)
CAM=dict(jogo=((2.6,8.5,9.6),(-.6,60,14.5),23),cima=((-50,-30,74),(4,74,2),30),canto=((14,44,12),(-49,82,14),25),outro=((-14,50,12),(49,84,14),25),fundo=((0,84,12),(0,150,20),25));CAM.update(getattr(MO,'CAM',{}))
f=1 if 'cheio' in sys.argv else .55
for k in sys.argv[3:]:
    if k in CAM:d,a,le=CAM[k];t=time.time();cena.foto(f'/tmp/f_{CH if CH!="-" else sys.argv[1]}_{k}.png',d,a,le,int(1600*f),int(900*f),16 if f==1 else 9);print(k,round(time.time()-t),'s',flush=True)
