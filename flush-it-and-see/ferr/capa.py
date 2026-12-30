# capas e icone: cenas montadas com os modelos do jogo. uso: capa.py nome [rapido]
import sys,math,os,time,numpy as np,bpy,cena
cena.limpa();import util,privadas,feios,coisas;from util import *;from mathutils import Matrix,Vector
QUAL=sys.argv[1];RAP='rapido' in sys.argv;hx=cena.hx;IMG=os.path.dirname(os.path.abspath(__file__))+'/../imagens/';r_=np.random.RandomState(8)
def heroi(cara,cor='k#ff5a2e',pan=0): # bloquinho original: cabeca, tronco, bracos e pernas separados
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
def agua(n,c,alt,raio,jatos=16): # chafariz: jatos, coroa e gotas
    p=nova(n)
    for i in range(jatos):
        a=i*2.4;q=.35+.65*(i%3)/2;d=V3(math.cos(a),math.sin(a),0);h=alt*(1.15-.45*q)*r_.uniform(.85,1.15);C=[d*raio*.25,d*raio*.45*q+V3(0,0,h*.62),d*raio*.85*q+V3(0,0,h),d*raio*1.25*q+V3(0,0,h*.72)];tubo(p,[np.array(c)+x for x in C],[.75,.55,.42,.10],'agua_v',seg=9,n=14,rug=.06)
    for i in range(80):a=r_.uniform(0,6.28);q=r_.uniform(.3,1.6);k=r_.uniform(.10,.42);bola(p,np.array(c)+V3(math.cos(a)*raio*q,math.sin(a)*raio*q,alt*r_.uniform(.25,1.35)*(1.25-.45*q)),(k,k,k*1.2),'agua_v' if i%4 else 'luz_b',n=2)
cena.CFG['agua_v']=('#1f9af0','#5cc8ff','#d4f4ff',(3,3),.1,.08,.3,0,.12)
T_={}
def az(n,cor,img,tam,eixo):
    if n in T_:return T_[n]
    m=bpy.data.materials.new(n);m.use_nodes=True;N,K=m.node_tree.nodes,m.node_tree.links;b=N['Principled BSDF'];g=N.new('ShaderNodeNewGeometry');s=N.new('ShaderNodeSeparateXYZ');K.new(g.outputs['Position'],s.inputs[0]);c=N.new('ShaderNodeCombineXYZ');[K.new(s.outputs[a],c.inputs[i]) for i,a in enumerate(eixo)];v=N.new('ShaderNodeVectorMath');v.operation='SCALE';v.inputs['Scale'].default_value=1/tam;K.new(c.outputs[0],v.inputs[0]);t=N.new('ShaderNodeTexImage');t.image=bpy.data.images.load(IMG+img+'.png');K.new(v.outputs[0],t.inputs[0]);x=N.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';I=[q for q in x.inputs if q.enabled];I[0].default_value=1;K.new(t.outputs[0],I[1]);I[2].default_value=hx(cor);K.new([o for o in x.outputs if o.enabled][0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.28;T_[n]=m;return m
def bl(c,s,m):bpy.ops.mesh.primitive_cube_add(size=1,location=c);o=bpy.context.object;o.scale=s;o.data.materials.append(m);return o
def cor_(c,r=.4,e=0):
    m=bpy.data.materials.new(c);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=hx(c);b.inputs['Roughness'].default_value=r
    if e:b.inputs['Emission Color'].default_value=hx(c);b.inputs['Emission Strength'].default_value=e
    return m
def sala(chao,parede,topo,ic,ip,L=172,y0=-20):
    bl((0,y0+L/2,-1),(116,L+40,2),az('ch',chao,ic,16,(0,1)))
    for s in(-1,1):bl((s*60,y0+L/2,17),(4,L+40,34),az('pa',parede,ip,18,(1,2)));bl((s*60,y0+L/2,34),(6,L+40,2),cor_(topo));bl((s*57.4,y0+L/2,1.2),(1.2,L+40,2.4),cor_(topo))
    bl((0,y0+L+20,17),(120,4,34),az('pf',parede,ip,18,(0,2)));bl((0,y0+L+20,34),(120,6,2),cor_(topo))
OB={}
def pronto():
    global OB;OB=cena.monta(util.P)
    for o in OB.values():o.hide_render=True;o.location=(0,0,-900)
def poe(n,x,y,z=0,g=0,e=1.,rx=0,ry=0,M=None):
    o=bpy.data.objects.new('i',OB[n].data);bpy.context.collection.objects.link(o);B=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(g),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Scale(e,4);o.matrix_world=B@(M or Matrix());return B
def gira(n,rx=0,ry=0,rz=0):j=Vector(util.J[n]);return Matrix.Translation(j)@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Translation(-j)
def mut(k,x,y,z=0,g=0,e=1.,abre=45,rx=0,ry=0):poe(k,x,y,z,g,e,rx,ry);poe(k+'_t',x,y,z,g,e,rx,ry,gira(k+'_t',-abre))
def boneco(x,y,z,g,e,D=(0,0,0),E=(0,0,0),pd=0,pe=0,cab=(0,0,0),rx=0,ry=0,arma=False):
    a=(x,y,z,g,e,rx,ry);B=poe('h_tronco',*a);poe('h_cabeca',*a,gira('h_cabeca',*cab));poe('h_bracoD',*a,gira('h_bracoD',*D));poe('h_bracoE',*a,gira('h_bracoE',*E));poe('h_pernaD',*a,gira('h_pernaD',pd));poe('h_pernaE',*a,gira('h_pernaE',pe))
    if arma:o=bpy.data.objects.new('i',OB['desentupidor'].data);bpy.context.collection.objects.link(o);o.matrix_world=B@gira('h_bracoD',*D)@Matrix.Translation((-1.5,-.35,2.05))@Matrix.Rotation(math.radians(90),4,'X')@Matrix.Translation((0,0,-.7))@Matrix.Scale(1.05,4)
def luz(ceu1,ceu2,sol,en,dirv,amb=.95,exp=.12):
    S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.view_settings.view_transform='Standard';S.view_settings.exposure=exp
    W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;T=W.node_tree;tc=T.nodes.new('ShaderNodeTexCoord');sx=T.nodes.new('ShaderNodeSeparateXYZ');rp=T.nodes.new('ShaderNodeValToRGB');e=rp.color_ramp.elements;e[0].position=0;e[0].color=hx(ceu1);e[1].position=.6;e[1].color=hx(ceu2);T.links.new(tc.outputs['Generated'],sx.inputs[0]);T.links.new(sx.outputs[2],rp.inputs[0]);T.links.new(rp.outputs[0],T.nodes['Background'].inputs[0]);T.nodes['Background'].inputs[1].default_value=amb
    l=bpy.data.lights.new('s','SUN');l.energy=en;l.angle=.06;l.color=hx(sol)[:3];o=bpy.data.objects.new('s',l);o.rotation_euler=Vector(dirv).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
def ponto(c,en,cor,r=2):l=bpy.data.lights.new('p','POINT');l.energy=en;l.color=hx(cor)[:3];l.shadow_soft_size=r;o=bpy.data.objects.new('p',l);o.location=c;bpy.context.collection.objects.link(o)
def tira(de,para,le,w=1920,h=1080,am=26):
    f=.42 if RAP else 1;t=time.time();cena.foto(f'/tmp/c_{QUAL}.png',de,para,le,int(w*f),int(h*f),8 if RAP else am);print(QUAL,round(time.time()-t),'s',flush=True)
def fuga(): # capa 1: correndo da privada gigante da vovo
    privadas.vovo();coisas.banheira();coisas.pia();coisas.papel();coisas.dentadura();heroi('susto');pronto();sala('#ff9fce','#ffd9ea','#ff5a9a','piso','azulejo');luz('#ffe6f2','#5ab8ff','#fff0d8',3.4,(.5,.75,-.8))
    mut('vovo',2.5,13,1.2,-10,4.0,20,9,3);mut('vovo',-21,30,3,18,2.0,26,0,-6);mut('vovo',27,36,0,-22,2.2,24);poe('banheira',-40,58,0,70,1.7);poe('pia',45,64,0,-60,1.7);boneco(-4.6,-11.5,.9,14,1.35,(-160,0,-18),(-150,0,22),42,-46,(-4,6,-6),9,0)
    [poe(k,x,y,z,g,1.1,rx) for k,x,y,z,g,rx in(('papel',-10.2,-7.5,6.4,30,40),('dentadura',1.8,-10.5,1.2,-30,20))];ponto((0,2,12),2600,'#ff7ab8',3);tira((-6.4,-27,3.6),(.4,2,9.3),27)
def descarga(): # capa 2: o bicho explode da privada
    feios.lingua();feios.meleco();feios.ratao();coisas.privada();coisas.patao();heroi('feliz');agua('ag',(0,.4,2.4),4.6,3.4);pronto();sala('#7fd8ff','#ffffff','#28a8ff','piso','azulejo');luz('#dff4ff','#2f9cff','#fff2dc',3.3,(-.45,.8,-.8))
    e=2.1;poe('casa',2.5,8,0,8,e);poe('casa_t',2.5,8,0,8,e,0,0,gira('casa_t',-92));poe('agua_c',2.5,8,0,8,e);poe('ag',2.5,8,0,8,e);poe('lingua',2.0,1.2,7.6,-4,2.45,3,5);poe('meleco',-15.5,15,8.5,28,1.7,-10,-22);poe('ratao',19.5,16,10.5,-30,1.7,-8,20);poe('patao',-37,52,0,35,2.4)
    boneco(-9.2,-6.5,0,38,1.5,(-168,0,-12),(-165,0,14),8,-6,(-16,0,14));ponto((2,-6,10),2400,'#7ae0ff',3);tira((-2.6,-27,5.2),(.6,4,9.4),27)
def chefe(): # capa 3: luta com o rei
    privadas.rei();privadas.esgoto();privadas.gelo();coisas.pilar();coisas.desentupidor();coisas.coroa();heroi('bravo','k#2f8af0');pronto();sala('#ffd25a','#d02a4a','#ffc832','piso','azulejo');luz('#ffe8b0','#ff9a4a','#fff0cc',3.3,(.55,.7,-.8))
    mut('rei',4.5,15,0,-12,3.7,18,13);mut('esgoto',-19,22,4.5,24,1.9,24,-6,-8);mut('gelo',27,20,2,-34,1.8,24);[poe('pilar',s*42,y,0,0,2.2) for s in(-1,1) for y in(30,66,102)];boneco(-7.2,-7.5,3.4,-148,1.5,(-128,0,-10),(30,0,30),-52,28,(-8,0,0),12,-6,True)
    p=util.P;ponto((0,0,14),2600,'#ffb040',3);tira((-7.5,-27,3.4),(.9,3,9.6),26)
def icone(): # icone: uma cara so, enorme
    privadas.esgoto();coisas.desentupidor();heroi('susto');pronto();luz('#dff2ff','#8accff','#fff4dc',3.6,(-.35,.8,-.62),.92,.08)
    m=cor_('#22a7ff',1.,.35);bl((0,40,0),(200,1,200),m);[bl((0,38,3),(1.0,.5,150),cor_('#7fd4ff',1.,.5)).__setattr__('rotation_euler',(0,math.radians(i*15),0)) for i in range(12)]
    for o in list(bpy.data.objects):
        if o.name.startswith('Cube') and o.scale[2]==150:o.scale[0]=5
    mut('esgoto',1.0,5,-7.6,-9,2.9,25,-4,3);boneco(-4.6,-5.0,-4.9,-4,1.02,(-158,0,-20),(-152,0,22),10,-10,(-10,0,8));ponto((0,-6,5),900,'#fff0b0',3);tira((0,-22,3.2),(-.1,2,3.5),44,1024,1024,40)
dict(fuga=fuga,descarga=descarga,chefe=chefe,icone=icone)[QUAL]()
