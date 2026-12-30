# monta o Olimpo e fotografa. uso: olimpo.py foto1 foto2 ...
import sys,time,math,json,numpy as np,bpy,cena
cena.limpa();import monstros,cenario;from mathutils import Matrix,Vector
t=time.time();cenario.tudo();monstros.tudo();P=monstros.P;hx=cena.hx;print('triangulos',{n:p.tris() for n,p in P.items() if n[:4] not in('mino','est_','har_')},round(time.time()-t),flush=True)
RAPIDO='rapido' in sys.argv;O=cena.monta(P);R=np.random.RandomState(3);LUG=[]
for o in O.values():o.hide_render=True;o.location=(0,0,-500)
def poe(n,x,y,z=0,g=0,e=1.,rx=0):
    for k in ([n] if n in O else [q for q in O if q.startswith(n)]):
        o=bpy.data.objects.new('i',O[k].data);bpy.context.collection.objects.link(o);e3=(e,)*3 if np.isscalar(e) else e;o.matrix_world=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(g),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Diagonal((*e3,1))
    LUG.append([n,round(x,2),round(y,2),round(z,2),round(g,1),e if np.isscalar(e) else list(e)])
po=lambda a,r:(math.cos(math.radians(a))*r,math.sin(math.radians(a))*r)
poe('chao_o',0,0)
for i in range(24):
    a=i*15+7.5;x,y=po(a,69);poe('coluna_q' if i in(3,9,14,19,22) else 'coluna',x,y,0,a+90,1.15)
    if i%2==0:x,y=po(a+7.5,66);poe('braseiro',x,y,0,a,1.25)
for i in range(48):a=i*7.5;x,y=po(a,75.2);(abs((a-90+180)%360-180)>12) and poe('balaustre',x,y,0,a+90,1.07)
X=1.75 # grande templo no alto da escadaria, ao norte
for k in range(9):pass
y0=104;zt=9
def bloco(n,c,s,m):
    p=monstros.Peca('t') if hasattr(monstros,'Peca') else None;from forma import caixa,Peca;p=Peca(n);caixa(p,c,s,m,None,.1,meio=False);o=cena.monta({n:p})[n];return o
for k in range(18):bloco(f'deg{k}',(0,76+k*.95,.25+k*.5),(44-k*.4,1.2,.52+k*.0),'marmore_l')
bloco('patio',(0,118,zt-4.6),(96,52,9.2),'marmore_l')
poe('templo',0,y0+10,zt,0,X)
for i in range(6):poe('coluna',(-11.6+i*4.64)*X,y0+10-7.6*X,zt+2.8*X,0,X*1.007)
for s in(-1,1):
    for j in range(1,4):poe('coluna',s*11.6*X,y0+10+(-7.6+j*5.0)*X,zt+2.8*X,0,X*1.007)
    poe('est_',s*36,y0,zt,-s*14,7.2);[poe('cipreste',s*(44-k*3.2),y0-10-k*3,zt-.2*k,k*50,1.3) for k in range(2)];poe('braseiro',s*16,y0-11,zt,0,2.0)
for i in range(8):
    a=i*45+90
    if i:x,y=po(a,50);poe('altar',x,y,0,a-90+180,1.)
    a+=22.5
    for r,da,n,e in ((39,0,'oliveira',1.2),(47,-6,'oliveira',1.0),(47,7,'cipreste',1.1),(56,0,'cipreste',1.35),(56,9,'oliveira',.9)):x,y=po(a+da,r);poe(n,x+R.uniform(-1,1),y+R.uniform(-1,1),0,R.uniform(0,360),e*R.uniform(.9,1.1))
    x,y=po(a,21.5);poe('braseiro',x,y,0,a,1.05)
for i in range(150): # mar de nuvens
    a=R.uniform(0,360);r=84+R.uniform(0,1)**1.4*300;x,y=po(a,r);abs(x)<50 and 70<y<150 or poe(f'nuvem{i%3}',x,y,R.uniform(-9,-4)-r*.02,R.uniform(0,360),R.uniform(1.6,3.4)*(1+r/220))
for i in range(26):a=R.uniform(20,160);r=R.uniform(260,520);x,y=po(a,r);poe(f'nuvem{i%3}',x,y,R.uniform(50,190),R.uniform(-25,25)+a-90,R.uniform(3,8))
for a,r,z,e in ((52,190,22,2.6),(128,210,34,3.0),(75,330,70,4.0),(158,150,16,1.8),(24,165,30,2.0),(108,300,50,2.4)):
    x,y=po(a,r);poe('ilha',x,y,z,R.uniform(200,330),e);poe('templo',x,y,z-.4,R.uniform(-25,25),e*.22);[poe('cipreste',x+s*4.6*e,y-2*e,z-.3,0,e*.35) for s in(-1,1)]
def grama(x,y):r=math.hypot(x,y);th=math.atan2(y,x)*8/6.28318+.5;an=((th%1)-.5)*6.28318/8;return min(abs(r*math.sin(an))-4.7,r-17,61-r)
CAM=dict(jogo=((-5.6,-42.5,7.2),(1.0,0,7.4),24,1600,900),aerea=((-62,-112,66),(0,18,2),30,1600,900),forno=((-5.4,-29.0,4.7),(.35,-17.4,4.0),42,1100,1000))
for c,n,rm in (((-3,-36),900 if RAPIDO else 3400,24),((0,0),500 if RAPIDO else 2600,60)):
    k=0
    while k<n:
        x,y=c[0]+R.uniform(-rm,rm),c[1]+R.uniform(-rm,rm)
        if grama(x,y)>.15:poe('flor_' if R.rand()<.13 else 'tufog',x,y,0,R.uniform(0,360),R.uniform(.8,1.5));k+=1
# cena de jogo
poe('micro',0,-17.5,0,-6,1.0);poe('micro_porta',0,-17.5,0,-6,1.0);poe('mino',6.9,-23.5,0,-38,1.1);poe('har_',-7.6,-17,4.4,28,1.05,14);poe('est_',14.5,-6,0,-34,1.1);poe('har_',22,2,9,-50,.95,16);poe('mino',-17,-1,0,38,1.15);poe('heroi',-1.2,-29.5,0,180+14,1.1)
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.cycles.diffuse_bounces=2;S.cycles.glossy_bounces=2;S.cycles.transparent_max_bounces=6;S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Punchy';S.view_settings.exposure=.42;S.render.use_persistent_data=True
W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;T=W.node_tree;tc=T.nodes.new('ShaderNodeTexCoord');sx=T.nodes.new('ShaderNodeSeparateXYZ');rp=T.nodes.new('ShaderNodeValToRGB');e=rp.color_ramp.elements;e[0].position=0;e[0].color=hx('#bcd4f2');e[1].position=1;e[1].color=hx('#1f62c8');[setattr(e.new(q),'color',hx(h)) for q,h in ((.47,'#d4e6fa'),(.50,'#fff3e2'),(.545,'#cfe8ff'),(.66,'#5fb0f6'))];mr=T.nodes.new('ShaderNodeMapRange');mr.inputs[1].default_value=-1;T.links.new(tc.outputs['Generated'],sx.inputs[0]);T.links.new(sx.outputs[2],mr.inputs[0]);T.links.new(mr.outputs[0],rp.inputs[0]);T.links.new(rp.outputs[0],T.nodes['Background'].inputs[0]);T.nodes['Background'].inputs[1].default_value=1.05
l=bpy.data.lights.new('sol','SUN');l.energy=4.6;l.angle=.02;l.color=hx('#ffe3b4')[:3];o=bpy.data.objects.new('sol',l);o.rotation_euler=Vector((.62,.62,-.72)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
for m in bpy.data.materials: # ar: longe fica azulado, igual a Atmosphere do Roblox
    if not m.node_tree:continue
    N,K=m.node_tree.nodes,m.node_tree.links;out=next((q for q in N if q.type=='OUTPUT_MATERIAL'),None)
    if m.name.startswith('vidro_p'):b=next(q for q in N if q.type=='BSDF_PRINCIPLED');b.inputs['Alpha'].default_value=.16;b.inputs['Roughness'].default_value=.03
    if not out or not out.inputs[0].links:continue
    s0=out.inputs[0].links[0].from_socket;cd=N.new('ShaderNodeCameraData');a=N.new('ShaderNodeMapRange');a.inputs[1].default_value=80;a.inputs[2].default_value=640;a.inputs[4].default_value=.66;K.new(cd.outputs['View Distance'],a.inputs[0]);em=N.new('ShaderNodeEmission');em.inputs[0].default_value=hx('#c9dcf6');em.inputs[1].default_value=.85;mx=N.new('ShaderNodeMixShader');K.new(a.outputs[0],mx.inputs[0]);K.new(s0,mx.inputs[1]);K.new(em.outputs[0],mx.inputs[2]);K.new(mx.outputs[0],out.inputs[0])
json.dump(LUG,open('/tmp/lugares.json','w'));print('montado',len(LUG),round(time.time()-t),flush=True)
for k in sys.argv[1:]:
    if k=='rapido':continue
    d,a,le,w,h=CAM[k];f=.5 if RAPIDO else 1;t1=time.time();cena.foto(f'/tmp/ol_{k}.png',d,a,le,int(w*f),int(h*f),8 if RAPIDO else 18);print(k,round(time.time()-t1),'s',flush=True)
