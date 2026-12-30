import sys,math,bpy,cena,numpy as np
from mathutils import Matrix,Vector
cena.limpa()
import coisas,feios,util
NOVO='menu' in sys.argv
if NOVO:
    if 'armas' in sys.argv:import armas;[getattr(armas,'d%d'%i)() for i in range(1,9)]
    else:import extras;extras.icones()
else:
    for f in coisas.ITENS+(coisas.desentupidor,)+feios.LISTA:f()
O=cena.monta(util.P);cena.estudio(chao=False,forca=1.);S=bpy.context.scene;S.render.film_transparent=True;S.view_settings.exposure=.15;S.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#e4ecff')
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.10;o.location*=.38
for n,o in O.items():
    for q in O.values():q.hide_render=q is not o
    c=np.array([v.co[:] for v in o.data.vertices]);mn,mx=c.min(0),c.max(0);m=(mn+mx)/2;t=np.linalg.norm(mx-mn)*.5;o.matrix_world=Matrix.Translation((0,0,0))@Matrix.Rotation(math.radians(-18),4,'Z')@(Matrix.Rotation(math.radians(140),4,'Y') if n=='desentupidor' or (n[0]=='d' and n[1:].isdigit()) else Matrix())@Matrix.Translation(-Vector(m));d=t*(4.6 if not (n=='desentupidor' or (n[0]=='d' and n[1:].isdigit())) else 4.2)
    cena.foto('../imagens/ic_%s.png'%n if 0 else cena.__file__.replace('cena.py','../imagens/ic_%s.png'%n),(-.10*d,-.95*d,.28*d),(0,0,0),82,256,256,16);print(n,flush=True)
