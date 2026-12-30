import sys,math,time,json,numpy as np,bpy,cena
cena.limpa();import util,vovo_sala,privadas,coisas,capa_base as cb
from mathutils import Matrix,Vector
hx=cena.hx;vovo_sala.tudo();privadas.vovo();coisas.papel();coisas.dentadura();coisas.desentupidor();coisas.patao();cb.heroi(util,'bravo')
print({n:p.tris() for n,p in util.P.items() if n[:2]=='v_'},flush=True);OB=cena.monta(util.P);LUG=[]
for o in OB.values():o.hide_render=True;o.location=(0,0,-900)
cb.OB=OB;poe=lambda n,x,y,z=0,g=0,e=1.:(LUG.append([n,x,y,z,g,e]),cb.poe(n,x,y,z,g,e))
W,L=112,160
for i in range(5):
    for j in range(7):poe('v_piso',-48+i*24,-4+j*24+8)
for s in(-1,1): # laterais: coluna a cada 40, janela e parede alternadas
    for k in range(8):y=10+k*20;poe('v_parede',s*W/2,y,0,-s*90);(k%4==1) and poe('v_janela',s*(W/2-.1),y,0,-s*90)
    for k in range(5):poe('v_coluna',s*(W/2-1.6),k*40,0,-s*90)
[poe('v_parede',x,L,0,0) for x in(-46,-28,28,46)]
poe('v_arco',0,L-2.6);[poe('v_coluna',s*30,L-1.6) for s in(-1,1)]
poe('v_pente',-49,72,0,90,1.12);poe('v_banco',-39,70,0,20,1.15);poe('v_banheira',42,66,0,-74,1.2);poe('v_estante',-51,112,0,90,1.15);poe('v_estante',51.5,28,0,-90,1.1);poe('v_la',-44,24,0,40,1.05);poe('v_rolo',47,103,0,0,1.);poe('v_rolo',39,107,0,30,1.);poe('v_rolo',43.5,104.5,6.9,12,1.)
poe('v_tapete',0,60,.35,0,1.15);poe('v_tapete',0,132,.35,15,.9);poe('v_varal',0,62);poe('v_varal',0,112,0,180);[poe('v_lustre',x,y,5) for x,y in((-24,40),(24,40),(-24,92),(24,92))]
[poe('v_quadro',s*(W/2-1),y,31,-s*90,1.15) for s,y in((-1,70),(1,70),(-1,50.5),(1,130),(-1,130),(1,10.5))];poe('v_gosma',-28,L-3,0,0,1.3);poe('v_gosma',30,L-3,0,0,1.2);poe('v_gosma',W/2-3,122,0,-90,1.1);poe('patao',33,20,0,-40,1.0)
json.dump(LUG,open('/tmp/vovo_lugares.json','w'))
def mut(x,y,g,e,ab=20,z=0):cb.poe('vovo',x,y,z,g,e);cb.poe('vovo_t',x,y,z,g,e,0,0,cb.gira(util,'vovo_t',-ab))
mut(12,45,-16,1.35,24,2.2);mut(-15,56,20,1.75,16);mut(24,74,-22,.95,22,2.4);mut(-30,92,14,1.2,14);mut(15,100,-8,1.2,20,2);mut(0,136,0,2.9,18);cb.boneco(util,-1.5,24,0,186,1.0,(-128,0,-8),(24,0,14),-24,28,(0,0,0),5,-3,True)
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.cycles.max_bounces=5;S.cycles.diffuse_bounces=3;S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Punchy';S.view_settings.exposure=.5

for q in util.P: pass
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;b=w.node_tree.nodes['Background'];b.inputs[0].default_value=hx('#b4dcff');b.inputs[1].default_value=.62
def ponto(c,en,cor,r=2):l=bpy.data.lights.new('p','POINT');l.energy=en;l.color=hx(cor)[:3];l.shadow_soft_size=r;o=bpy.data.objects.new('p',l);o.location=c;bpy.context.collection.objects.link(o)
l=bpy.data.lights.new('s','SUN');l.energy=4.2;l.angle=.05;l.color=hx('#ffdba8')[:3];o=bpy.data.objects.new('s',l);o.rotation_euler=Vector((.62,.42,-.95)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
[ponto((x,y,33),7000,'#ffbf7a',3) for x in(-24,24) for y in(40,92)];[ponto((s*49,y,27),2600,'#ffc890',2) for s in(-1,1) for y in(40,80,120)];ponto((0,150,8),5000,'#8affd0',4)
CAM=dict(jogo=((2.6,8.5,9.6),(-.6,60,14.5),23,1600,900),cima=((-50,-30,74),(4,74,2),30,1600,1000),canto=((14,44,12),(-49,82,14),25,1600,900))
RAP='rapido' in sys.argv
for k in sys.argv[1:]:
    if k in CAM:d,a,le,ww,h=CAM[k];f=.5 if RAP else 1;t=time.time();cena.foto(f'/tmp/vv_{k}.png',d,a,le,int(ww*f),int(h*f),10 if RAP else 16);print(k,round(time.time()-t),'s',flush=True)
