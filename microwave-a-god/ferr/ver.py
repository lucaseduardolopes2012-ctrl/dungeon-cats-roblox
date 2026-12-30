import sys,bpy,cena,math,time
cena.limpa();import monstros;t=time.time();P=monstros.tudo(sys.argv[1]);print({n:p.tris() for n,p in P.items()},sum(p.tris() for p in P.values()),round(time.time()-t))
O=cena.monta(P)
for n,o in O.items():
    x={'mino':0,'est_':-3.7,'har_':5.0}[n[:4]];o.location.x=x;o.location.z=.0
cena.estudio(forca=.9);S=bpy.context.scene;S.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#8fa6d8')
T=S.world.node_tree;tc=T.nodes.new('ShaderNodeTexCoord');sx=T.nodes.new('ShaderNodeSeparateXYZ');rp=T.nodes.new('ShaderNodeValToRGB');e=rp.color_ramp.elements;e[0].position=.0;e[0].color=cena.hx('#4a4440');e[1].position=1;e[1].color=cena.hx('#5f86c8');[setattr(e.new(q),'color',cena.hx(h)) for q,h in ((.45,'#6b6058'),(.5,'#fff0d8'),(.62,'#a9c0e4'))];mr=T.nodes.new('ShaderNodeMapRange');mr.inputs[1].default_value=-1;T.links.new(tc.outputs['Generated'],sx.inputs[0]);T.links.new(sx.outputs[2],mr.inputs[0]);T.links.new(mr.outputs[0],rp.inputs[0]);T.links.new(rp.outputs[0],T.nodes['Background'].inputs[0])
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.20;o.location*=.52
C=dict(todos=((0,-19.5,3.6),(1.35,0,2.6),45,1700,850),est=((-5.6,-10.5,3.6),(-3.6,-.1,2.75),52,900,1000),har=((2.0,-11,3.4),(4.3,0,2.75),46,1000,1000),z_est=((-4.9,-7.4,4.4),(-3.5,-.1,3.45),50,900,900),z_har=((2.6,-6.0,4.1),(4.3,-.2,3.6),50,900,900))
for k in sys.argv[2:]:cena.foto(f'/tmp/mi_{k}.png',*C[k][:3],w=C[k][3],h=C[k][4],am=20)
