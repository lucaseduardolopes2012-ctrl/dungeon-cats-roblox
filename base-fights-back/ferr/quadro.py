# foto de uma cena da luta como a camera do jogo ve (arena + gigante + chefe)
import sys,bpy,json,math,numpy as np,cena,filma
from mathutils import Matrix,Vector
O=filma.O;CV=filma.CV;S={}
for l in open('/tmp/poses.jsonl'):d=json.loads(l);S[d['n']]=d['J']
cena.limpa();MP={};OB={}
for m in ('costa','gigante','caranguejo'):
    with bpy.data.libraries.load(f'/tmp/{m}.blend') as (a,b):b.objects=[o for o in a.objects]
    MP[m]=json.load(open(O+m+'.json'));OB[m]={o.name:o for o in b.objects if o}
rn=np.random.RandomState(11);sc=bpy.context.collection
def bota(n,x,z,g=0,e=1,y=0):
    for k,q in MP['costa']['partes'].items():
        if q['de']==n:
            o=OB['costa'][k].copy();sc.objects.link(o);W=filma.m4([x,y,z],filma.R3(0,math.radians(g),0))@np.diag([e,e,e,1.]);o.matrix_world=Matrix((np.linalg.inv(CV)@W@CV).tolist())
def anel(n,r,a,g=None,e=1,y=1.2):q=math.radians(a);bota(n,math.sin(q)*r,math.cos(q)*r,a+180 if g is None else g,e,y)
for n in ('chao00','chao01','chao10','chao11'):bota(n,0,0)
for t in (('navio',45,28,70,1.15,.4),('casaA',42,-32,-32,1,1.7),('casaB',43.5,-12,-6,1,1.8),('casaA',42,128,132,1,1.7),('casaB',42,-118,-118,1.05,1.7),('pier',54,75,75,1.1,.2),('pier',55,-75,105,1.1,.2),('miudos',37,-6,20,1,1.1),('miudos',37,104,200,1,1.1)):anel(*t)
for a in (4,62,98,150,176,-52,-92,-140,-166):anel(rn.choice(['rochaA','rochaB']),rn.uniform(36.5,44),a,rn.uniform(0,360),rn.uniform(.8,1.3),.9)
for a in (-44,-24,-2,14,48,112,140,160,-104,-130,-152,-178):anel(rn.choice(['pinA','pinB']),rn.uniform(41,48),a+rn.uniform(-3,3),rn.uniform(0,360),rn.uniform(.85,1.25),1.2)
for a in (-20,20,90,-64,-90,146,-150):anel('poste',35.6,a,a+90,1,1.)
def boneco(m,x,z,a,J):
    for o in OB[m].values():sc.objects.link(o)
    filma.poe(OB[m],MP[m],filma.PG if m=='gigante' else filma.PC,'quadril' if m=='gigante' else 'corpo',S[J],filma.m4([x,0,z],filma.R3(0,a,0)))
boneco('gigante',0,-5.8,0,sys.argv[2]);boneco('caranguejo',0,5.8,math.pi,sys.argv[3])
bpy.ops.mesh.primitive_plane_add(size=700,location=(0,0,-1.5));m=bpy.data.materials.new('mar');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=cena.hx('#184268');b.inputs['Roughness'].default_value=.12;bpy.context.object.data.materials.append(m)
cena.estudio(chao=False,forca=.75);bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#24386e')
for o in bpy.data.objects:
    if o.type=='LIGHT':bpy.data.objects.remove(o)
l=bpy.data.lights.new('lua','SUN');l.energy=2.6;l.color=(.72,.82,1);l.angle=.03;o=bpy.data.objects.new('lua',l);o.rotation_euler=(math.radians(48),0,math.radians(35));sc.objects.link(o)
for p,e,c in (((0,3.5,5.5),900,(1,.55,.2)),((-8,14,9),2500,(1,.62,.3)),((9,8,3),500,(1,.6,.3))):l=bpy.data.lights.new('q','POINT');l.energy=e;l.color=c;l.shadow_soft_size=1;o=bpy.data.objects.new('q',l);o.location=p;sc.objects.link(o)
for q in range(7):a=math.radians((-20,20,90,-64,-90,146,-150)[q]);l=bpy.data.lights.new('q','POINT');l.energy=700;l.color=(1,.62,.28);o=bpy.data.objects.new('q',l);o.location=(math.sin(a)*34.6,-math.cos(a)*34.6,4);sc.objects.link(o)
G=lambda x,y,z:(x,-z,y)
if len(sys.argv)>4:cena.foto(sys.argv[1],G(-9.5,3.4,-13),G(.6,6.2,1.5),24,w=1280,h=720,am=40)
else:cena.foto(sys.argv[1],G(-9,13.5,-26.3),G(0,5.6,0),32.5,w=1280,h=590,am=36)
