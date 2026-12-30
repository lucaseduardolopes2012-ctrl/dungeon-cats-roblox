import sys,bpy,cena
cena.limpa();import deuses;getattr(deuses,sys.argv[1])();P={k:v for k,v in deuses.P.items() if k.startswith(sys.argv[1])};print('tri',sum(p.tris() for p in P.values()),flush=True)
cena.monta(P);cena.estudio(forca=.9);S=bpy.context.scene;T=S.world.node_tree;T.nodes['Background'].inputs[0].default_value=cena.hx('#8fb0e8');S.view_settings.exposure=.25
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.17;o.location*=.5
C=dict(corpo=((-1.8,-12,3.4),(0,0,2.75),56,900,1050),rosto=((-1.1,-4.6,4.55),(-.15,-.1,4.25),56,900,900))
if 'solto' in sys.argv:
    [setattr(o,'hide_render',True) for o in bpy.data.objects if o.type=='MESH' and (o.name.startswith('Plane') or o.name.endswith('_pes'))];S.render.film_transparent=True;C['solto']=((-1.2,-11,3.3),(-.35,0,3.35),62,1000,1000)
for k in sys.argv[2:]:cena.foto(f'/tmp/{sys.argv[1]}_{k}.png',*C[k],am=24)
