import sys,math,bpy,cena,importlib
from mathutils import Matrix,Vector
cena.limpa();M=importlib.import_module(sys.argv[1]);P=M.tudo();import util;print({n:p.tris() for n,p in P.items()},sum(p.tris() for p in P.values()),flush=True);O=cena.monta(P);cena.estudio(forca=.95);S=bpy.context.scene;S.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#cfe0ff');S.view_settings.exposure=.35
bpy.data.materials['chao_'].node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=cena.hx('#7fc4e8')
C=int(sys.argv[2]) if len(sys.argv)>2 else 4;dx=float(sys.argv[3]) if len(sys.argv)>3 else 6.4;G=[n for n in O if not n.endswith('_t')];nl=math.ceil(len(G)/C)
for i,n in enumerate(G):
    B=Matrix.Translation(((i%C-(C-1)/2)*dx,(i//C)*dx*1.25,(i//C)*dx*.38))@Matrix.Rotation(math.radians(-14),4,'Z');O[n].matrix_world=B
    if n+'_t' in O:j=Vector(util.J[n+'_t']);O[n+'_t'].matrix_world=B@Matrix.Translation(j)@Matrix.Rotation(math.radians(-32),4,'X')@Matrix.Translation(-j)
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.55;o.location*=.95
cena.foto(f'/tmp/f_{sys.argv[1]}.png',(0,-5.2*dx,1.75*dx),(0,(nl-1)*dx*.5,dx*(.30+.24*(nl-1))),26*50/ (C*6.4)*.98 if C>4 else 46,1500,900,14)
