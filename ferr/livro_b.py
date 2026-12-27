# o livro modelado no Blender para o Roblox: capas chanfradas, cantoneiras, titulo e medalhao em relevo, lombada redonda, paginas em camadas e uma folha unica com ossos. Luz e relevo gravados no Cycles
import bpy,bmesh,math,sys,os,numpy as np
from mathutils import Vector
PI=math.pi;D='/tmp/lv/';W=1.936;SO=sys.argv[1].split(',') if len(sys.argv)>1 else None;AM=int(sys.argv[2]) if len(sys.argv)>2 else 96
f=lambda u:.155*(1-math.exp(-u*13.))*(1-.55*u)
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;C=S.collection
G=lambda x,y,z:Vector((x,-z,y)) # jogo -> blender
hx=lambda h,a=1:tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in(1,3,5))+(a,)
# ---------- materiais
def mat(n):
    m=bpy.data.materials.new(n);m.use_nodes=True;t=m.node_tree;return m,t,t.nodes['Principled BSDF']
def no(t,k,**a):
    q=t.nodes.new(k)
    for x,v in a.items():
        if x in q.inputs.keys() if hasattr(q,'inputs') else False:q.inputs[x].default_value=v
        else:setattr(q,x,v)
    return q
def rampa(t,fac,*c):
    r=t.nodes.new('ShaderNodeValToRGB');e=r.color_ramp.elements
    while len(e)<len(c):e.new(.5)
    for q,(p,k) in zip(e,c):q.position=p;q.color=hx(k) if isinstance(k,str) else (k,k,k,1)
    t.links.new(fac,r.inputs[0]);return r.outputs[0]
def couro(n,a,b,c): # couro com poros e manchas
    m,t,p=mat(n);co=no(t,'ShaderNodeTexCoord').outputs['Object'];z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=3.2;z.inputs['Detail'].default_value=6;t.links.new(co,z.inputs[0]);k=rampa(t,z.outputs[0],(.30,a),(.52,b),(.74,c));t.links.new(k,p.inputs['Base Color']);p.inputs['Roughness'].default_value=.52;p.inputs['Specular IOR Level'].default_value=.45
    v=no(t,'ShaderNodeTexVoronoi');v.inputs['Scale'].default_value=46;t.links.new(co,v.inputs['Vector']);z2=no(t,'ShaderNodeTexNoise');z2.inputs['Scale'].default_value=22;z2.inputs['Detail'].default_value=8;t.links.new(co,z2.inputs[0]);mx=no(t,'ShaderNodeMath',operation='MULTIPLY_ADD');t.links.new(v.outputs['Distance'],mx.inputs[0]);mx.inputs[1].default_value=.55;t.links.new(z2.outputs[0],mx.inputs[2]);b_=no(t,'ShaderNodeBump');b_.inputs['Strength'].default_value=.42;b_.inputs['Distance'].default_value=.012;t.links.new(mx.outputs[0],b_.inputs['Height']);t.links.new(b_.outputs[0],p.inputs['Normal']);return m
def ouro():
    m,t,p=mat('ouro');co=no(t,'ShaderNodeTexCoord').outputs['Object'];z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=9;z.inputs['Detail'].default_value=5;t.links.new(co,z.inputs[0]);t.links.new(rampa(t,z.outputs[0],(.3,'#e09a2c'),(.55,'#ffcc55'),(.8,'#fff0a8')),p.inputs['Base Color']);p.inputs['Metallic'].default_value=.55;p.inputs['Roughness'].default_value=.30
    z2=no(t,'ShaderNodeTexNoise');z2.inputs['Scale'].default_value=60;t.links.new(co,z2.inputs[0]);b=no(t,'ShaderNodeBump');b.inputs['Strength'].default_value=.12;b.inputs['Distance'].default_value=.01;t.links.new(z2.outputs[0],b.inputs['Height']);t.links.new(b.outputs[0],p.inputs['Normal']);return m
ROXO=couro('roxo','#43188a','#5a24a8','#6e33c4');NOITE=couro('noite','#160838','#231052','#33186e');OURO=ouro();CLARO=couro('claro','#c4c4c4','#e2e2e2','#ffffff')
def folhas_(): # corte do miolo: risquinhos de papel
    m,t,p=mat('corte');co=no(t,'ShaderNodeTexCoord').outputs['Object'];s=no(t,'ShaderNodeSeparateXYZ');t.links.new(co,s.inputs[0]);cb=no(t,'ShaderNodeCombineXYZ');mu=no(t,'ShaderNodeMath',operation='MULTIPLY');mu.inputs[1].default_value=230;t.links.new(s.outputs[2],mu.inputs[0]);t.links.new(mu.outputs[0],cb.inputs[2]);a=no(t,'ShaderNodeMath',operation='MULTIPLY');a.inputs[1].default_value=2.;t.links.new(s.outputs[0],a.inputs[0]);t.links.new(a.outputs[0],cb.inputs[0]);a2=no(t,'ShaderNodeMath',operation='MULTIPLY');a2.inputs[1].default_value=2.;t.links.new(s.outputs[1],a2.inputs[0]);t.links.new(a2.outputs[0],cb.inputs[1]);z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=1;t.links.new(cb.outputs[0],z.inputs[0]);t.links.new(rampa(t,z.outputs[0],(.36,'#9a7a4a'),(.50,'#e6cf9e'),(.64,'#fff4d6')),p.inputs['Base Color']);b=no(t,'ShaderNodeBump');b.inputs['Strength'].default_value=.6;b.inputs['Distance'].default_value=.012;t.links.new(z.outputs[0],b.inputs['Height']);t.links.new(b.outputs[0],p.inputs['Normal']);p.inputs['Roughness'].default_value=.9;return m
CORTE=folhas_()
def papel(img,n): # pergaminho com fibras; a imagem ja tem o ornamento
    m,t,p=mat(n);u=no(t,'ShaderNodeUVMap',uv_map='arte');i=no(t,'ShaderNodeTexImage');i.image=bpy.data.images.load(img);t.links.new(u.outputs[0],i.inputs[0]);t.links.new(i.outputs[0],p.inputs['Base Color']);p.inputs['Roughness'].default_value=.95;p.inputs['Specular IOR Level'].default_value=.1;co=no(t,'ShaderNodeTexCoord').outputs['Object'];z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=16;z.inputs['Detail'].default_value=9;t.links.new(co,z.inputs[0]);b=no(t,'ShaderNodeBump');b.inputs['Strength'].default_value=.16;b.inputs['Distance'].default_value=.02;t.links.new(z.outputs[0],b.inputs['Height']);t.links.new(b.outputs[0],p.inputs['Normal']);return m
def arte(): # frente: couro + gravura dourada em relevo
    m=ROXO.copy();m.name='arte';t=m.node_tree;p=t.nodes['Principled BSDF'];u=no(t,'ShaderNodeUVMap',uv_map='arte');i=no(t,'ShaderNodeTexImage');i.image=bpy.data.images.load(D+'arte.png');i.image.colorspace_settings.name='sRGB';k=no(t,'ShaderNodeTexImage');k.image=bpy.data.images.load(D+'masc.png');k.image.colorspace_settings.name='Non-Color'
    for q in(i,k):t.links.new(u.outputs[0],q.inputs[0])
    s=no(t,'ShaderNodeSeparateColor');t.links.new(k.outputs[0],s.inputs[0]);bc=p.inputs['Base Color'].links[0].from_socket;m1=no(t,'ShaderNodeMix',data_type='RGBA');t.links.new(s.outputs[1],m1.inputs[0]);t.links.new(bc,m1.inputs[6]);t.links.new(i.outputs[0],m1.inputs[7]);m2=no(t,'ShaderNodeMix',data_type='RGBA');t.links.new(s.outputs[0],m2.inputs[0]);t.links.new(m1.outputs[2],m2.inputs[6]);z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=7;t.links.new(rampa(t,z.outputs[0],(.3,'#f0ac3c'),(.7,'#fff0a0')),m2.inputs[7]);t.links.new(m2.outputs[2],p.inputs['Base Color']);me=no(t,'ShaderNodeMath',operation='MULTIPLY');me.inputs[1].default_value=.50;t.links.new(s.outputs[0],me.inputs[0]);t.links.new(me.outputs[0],p.inputs['Metallic']);ro=no(t,'ShaderNodeMapRange');ro.inputs['To Min'].default_value=.52;ro.inputs['To Max'].default_value=.30;t.links.new(s.outputs[0],ro.inputs[0]);t.links.new(ro.outputs[0],p.inputs['Roughness'])
    b0=p.inputs['Normal'].links[0].from_node;b=no(t,'ShaderNodeBump');b.inputs['Strength'].default_value=.9;b.inputs['Distance'].default_value=.03;t.links.new(s.outputs[2],b.inputs['Height']);t.links.new(b0.outputs[0],b.inputs['Normal']);t.links.new(b.outputs[0],p.inputs['Normal']);return m
# ---------- formas
def obj(n,me,mt):
    o=bpy.data.objects.new(n,me);C.objects.link(o)
    for q in mt if isinstance(mt,(list,tuple)) else [mt]:me.materials.append(q)
    return o
def aplica(o):
    dg=bpy.context.evaluated_depsgraph_get();me=bpy.data.meshes.new_from_object(o.evaluated_get(dg));o.modifiers.clear();o.data=me;return o
def placa(n,cont,y0,y1,mt,ch=.012,seg=3): # contorno (x,z) extrudado entre y0 e y1, com chanfro
    bm=bmesh.new();v=[bm.verts.new(G(x,y0,z)) for x,z in cont];fa=bm.faces.new(v);r=bmesh.ops.extrude_face_region(bm,geom=[fa]);bmesh.ops.translate(bm,verts=[q for q in r['geom'] if isinstance(q,bmesh.types.BMVert)],vec=(0,0,y1-y0));bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new(n);bm.to_mesh(me);bm.free();o=obj(n,me,mt)
    if ch:q=o.modifiers.new('b','BEVEL');q.width=ch;q.segments=seg;q.limit_method='ANGLE';q.angle_limit=math.radians(50);q.harden_normals=False
    return aplica(o)
def ret(x0,x1,z0,z1,rs,n=6): # retangulo de cantos redondos; rs: raio de cada canto
    P=[]
    for (cx,cz,a),r in zip(((x0,z0,PI),(x1,z0,1.5*PI),(x1,z1,0),(x0,z1,.5*PI)),rs):
        sx=1 if cx==x0 else -1;sz=1 if cz==z0 else -1
        if r<=0:P.append((cx,cz));continue
        for i in range(n+1):t=a+PI/2*i/n;P.append((cx+sx*r+math.cos(t)*r,cz+sz*r+math.sin(t)*r))
    return P
def junta(n,L):
    bpy.ops.object.select_all(action='DESELECT')
    for o in L:o.select_set(True)
    bpy.context.view_layer.objects.active=L[0];bpy.ops.object.join();L[0].name=n;return L[0]
def esfera(p,r,mt,e=1,s=(12,8)):bpy.ops.mesh.primitive_uv_sphere_add(segments=s[0],ring_count=s[1],radius=r,location=G(*p));o=bpy.context.object;o.scale[2]=e;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mt);return o
def tubo(pts,r,mt,cic=False,res=6): # arame arredondado
    cu=bpy.data.curves.new('t','CURVE');cu.dimensions='3D';sp=cu.splines.new('POLY');sp.points.add(len(pts)-1)
    for q,p in zip(sp.points,pts):q.co=(*G(*p),1)
    sp.use_cyclic_u=cic;cu.bevel_depth=r;cu.bevel_resolution=res//4;cu.use_fill_caps=True;o=bpy.data.objects.new('t',cu);C.objects.link(o);cu.materials.append(mt);aplicado=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()));bpy.data.objects.remove(o);return obj('t',aplicado,[])
Y0,Y1=-.080,-.002;RR=(.0,.085,.085,.0)
def cantos(n,l,fora=True): # cantoneiras que abracam a quina, com vazado e rebite
    L=[]
    for sz in(-1,1):
        x1=2.065+.012;z1=1.08+.012;c=[(x1-.40,z1),(x1-.36,z1-.075),(x1-.27,z1-.12),(x1-.215,z1-.215),(x1-.12,z1-.27),(x1-.075,z1-.36),(x1,z1-.40)];r=.09;ar=[(x1-r+math.cos(t)*r,z1-r+math.sin(t)*r) for t in np.linspace(0,PI/2,6)];c=c+ar
        cc=[(l*x,sz*z) for x,z in c];L.append(placa('c',cc,Y0-.022,Y1+.014,OURO,.010,2))
        for y in(Y0-.024,Y1+.016):L.append(esfera((l*(x1-.125),y,sz*(z1-.125)),.040,OURO,.6));L.append(tubo([(l*(x1-.33),y+(.003 if y<-.05 else -.003),sz*(z1-.035)),(l*(x1-.24),y,sz*(z1-.085)),(l*(x1-.175),y,sz*(z1-.175)),(l*(x1-.085),y,sz*(z1-.24)),(l*(x1-.035),y+(.003 if y<-.05 else -.003),sz*(z1-.33))],.0085,OURO))
    return L
OB={};GRU={}
def liso(o,a=40):
    for p in o.data.polygons:p.use_smooth=True
    q=o.modifiers.new('w','WEIGHTED_NORMAL');q.keep_sharp=True;q.weight=80
    try:o.data.set_sharp_from_angle(angle=math.radians(a))
    except Exception:pass
    return aplica(o)
def capa(l,n):
    c=[(l*x,z) for x,z in ret(.045,2.065,-1.08,1.08,RR)];b=placa(n,c,Y0,Y1,ROXO,.022,4);d=placa('d',[(l*x,z) for x,z in ret(.10,2.02,-1.035,1.035,(0,.05,.05,0))],Y1-.004,Y1+.003,NOITE,.003,1);L=[b,d]
    for y,e in((Y0-.001,.045),(Y1+.002,.060)): # filete dourado em volta
        if y<Y0 and l<0:continue
        pts=[(l*x,y,z) for x,z in ret(.045+.06,2.065-e,-1.08+e,1.08-e,(.0,.06,.06,.0),5)];L.append(tubo(pts,.0075,OURO,True))
    if l>0:pts=[(l*x,Y0-.001,z) for x,z in ret(.045+.095,2.065-.080,-1.08+.080,1.08-.080,(.0,.05,.05,.0),5)];L.append(tubo(pts,.0045,OURO,True))
    # pontos de costura na beirada do lombo
    for i in range(18):z=-.95+i*1.9/17;L.append(tubo([(l*.072,Y0-.004,z-.030),(l*.072,Y0-.009,z),(l*.072,Y0-.004,z+.030)],.0085,OURO,False,4))
    return liso(junta(n,L+cantos('k',l)))
def quer(n):return SO is None or n in SO
if quer('capaE'):OB['capaE']=(capa(-1,'capaE'),1024)
if quer('capaD'):OB['capaD']=(capa(1,'capaD'),1024)
if quer('frente'):
    L=[];o=placa('frente',[(-x,z) for x,z in ret(.105+.015,2.02-.02,-1.02,1.02,(.0,.05,.05,.0))],Y0-.010,Y0+.004,arte(),.004,2);L.append(o)
    # titulo de verdade, em relevo
    fo=bpy.data.fonts.load('/home/claude/gatos/fonte_bichana/Bichana-Titulo.ttf');cu=bpy.data.curves.new('tt','FONT');cu.font=fo;cu.body='Meowgeon';cu.size=.62;cu.align_x='CENTER';cu.extrude=.014;cu.bevel_depth=.0065;cu.bevel_resolution=0;cu.resolution_u=2;t=bpy.data.objects.new('tt',cu);C.objects.link(t);me=bpy.data.meshes.new_from_object(t.evaluated_get(bpy.context.evaluated_depsgraph_get()));bpy.data.objects.remove(t);v=np.array([q.co for q in me.vertices]);w=np.ptp(v[:,0]);k=1.42/w;cx=(v[:,0].max()+v[:,0].min())/2;cy=(v[:,1].max()+v[:,1].min())/2
    for q in me.vertices:q.co=G(-1.055-(q.co[0]-cx)*k,Y0-.016-q.co[2],-.555-(q.co[1]-cy)*k)
    me.flip_normals() if False else None;t=obj('tt',me,[]);me.materials.clear();me.materials.append(OURO);bm=bmesh.new();bm.from_mesh(me);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0006);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free();q=t.modifiers.new('d','DECIMATE');q.ratio=min(1,3600/max(1,sum(len(x.vertices)-2 for x in me.polygons)));L.append(aplica(t))
    for r,g in((.450,.020),(.408,.007)):L.append(tubo([(-1.035+math.cos(a)*r,Y0-.013,.245+math.sin(a)*r) for a in np.linspace(0,2*PI,48,endpoint=False)],g,OURO,True,8))
    OB['frente']=(liso(junta('frente',L)),1024)
if quer('lombada'):
    # casca arredondada com nervuras
    bm=bmesh.new();N=16;R=[]
    zz=[-1.08,-1.06]+[q for c in(-.72,-.36,.0,.36,.72) for q in(c-.045,c-.022,c+.022,c+.045)]+[1.06,1.08]
    def anel(z,ex,int_):
        L=[]
        for i in range(N+1):a=PI*min(max(i-1,0),N-2)/(N-2);pe=.085 if i in(0,N) else 0;L.append(bm.verts.new(G(-math.cos(a)*((.238+ex*.2) if not int_ else .212),pe+(-.035-math.sin(a)*(.060+ex))+( .030 if int_ else 0),z)))
        return L
    A=[];B=[]
    for i,z in enumerate(zz):e=.022 if any(abs(abs(z-c)-.022)<1e-6 for c in(-.72,-.36,0,.36,.72)) else 0;A.append(anel(z,e,False));B.append(anel(z,0,True))
    fm=[]
    for j in range(len(zz)-1):
        ner=(j-1)%4 in(1,) and 0<j<len(zz)-2
        for i in range(N):
            q=bm.faces.new((A[j][i],A[j][i+1],A[j+1][i+1],A[j+1][i]));q.material_index=1 if ner else 0;bm.faces.new((B[j][i+1],B[j][i],B[j+1][i],B[j+1][i+1]))
        bm.faces.new((A[j][0],A[j+1][0],B[j+1][0],B[j][0]));bm.faces.new((A[j+1][N],A[j][N],B[j][N],B[j+1][N]))
    for j in(0,len(zz)-1):
        for i in range(N):bm.faces.new((A[j][i+1],A[j][i],B[j][i],B[j][i+1]) if j==0 else (A[j][i],A[j][i+1],B[j][i+1],B[j][i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('l');bm.to_mesh(me);bm.free();o=obj('lombada',me,[ROXO,OURO]);L=[o]
    for z,k in((-.54,1),(.54,1),(-.18,.7),(.18,.7)):
        for a in range(5):t=a*2*PI/5-PI/2;L.append(esfera((math.sin(t)*.045*k,-.098,z+math.cos(t)*.045*k),.014*k,OURO,.6,(8,6)))
        L.append(esfera((0,-.099,z),.026*k,OURO,.6,(10,6)))
    OB['lombada']=(liso(junta('lombada',L)),512)
def miolo(l,n):
    L=[];NN=22
    def folha_(e,dy,z1,mt,fundo): # solido entre y=fundo e a curva da pagina
        bm=bmesh.new();T=[];B_=[]
        for i in range(NN+1):
            u=(i/NN)**1.55;x=l*u*(W-e);y=f(u)-dy
            T.append([bm.verts.new(G(x,max(y,fundo+.001),z)) for z in(-z1,z1)]);B_.append([bm.verts.new(G(x,fundo,z)) for z in(-z1,z1)])
        for i in range(NN):
            for a,b,c,d in((T[i][0],T[i][1],T[i+1][1],T[i+1][0]),(B_[i][0],B_[i+1][0],B_[i+1][1],B_[i][1]),(T[i][0],T[i+1][0],B_[i+1][0],B_[i][0]),(T[i][1],B_[i][1],B_[i+1][1],T[i+1][1])):bm.faces.new((a,b,c,d))
        bm.faces.new((T[NN][0],T[NN][1],B_[NN][1],B_[NN][0]));bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('m');bm.to_mesh(me);bm.free();return obj('m',me,mt)
    L.append(folha_(.022,.012,.985,CORTE,0.0))
    # tres folhas soltas, um pouco desencontradas
    for i,(e,dy,z1) in enumerate(((.012,.0085,.990),(.004,.0045,.996))):
        bm=bmesh.new();R=[]
        for j in range(NN+1):u=(j/NN)**1.55;R.append([bm.verts.new(G(l*u*(W-e),f(u)-dy,z)) for z in(-z1,z1)])
        for j in range(NN):bm.faces.new((R[j][0],R[j][1],R[j+1][1],R[j+1][0]))
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('s');bm.to_mesh(me);bm.free();o=obj('s',me,CORTE);q=o.modifiers.new('s','SOLIDIFY');q.thickness=.003;q.offset=0;L.append(aplica(o))
    return liso(junta(n,L),50)
if quer('mioloE'):OB['mioloE']=(miolo(-1,'mioloE'),512)
if quer('mioloD'):OB['mioloD']=(miolo(1,'mioloD'),512)
def pagina(l,n):
    NN,MM=26,14;bm=bmesh.new();uvm=bm.loops.layers.uv.new('arte');V=[]
    for i in range(NN+1):
        u=(i/NN)**1.45;V.append([bm.verts.new(G(l*u*W,f(u)+.0012*math.sin(u*9+j)*u+(.006*u**8*(1 if j in(0,MM) else 0)),-1+2*j/MM)) for j in range(MM+1)])
    for i in range(NN):
        for j in range(MM):
            q=bm.faces.new((V[i][j],V[i][j+1],V[i+1][j+1],V[i+1][j]))
    bm.normal_update()
    for q in bm.faces:
        if q.normal.z<0:q.normal_flip()
        for k in q.loops:c=k.vert.co;x=abs(c.x)/W;k[uvm].uv=((x if l>0 else 1-x),1-(-c.y+1)/2)
    me=bpy.data.meshes.new(n);bm.to_mesh(me);bm.free();o=obj(n,me,papel(D+('pd.png' if l>0 else 'pe.png'),n))
    for p in o.data.polygons:p.use_smooth=True
    return o
for l,n in((-1,'pagE'),(1,'pagD')):
    if quer(n):OB[n]=(pagina(l,n),1024)
if quer('folha'): # folha unica: 30 x 8, frente e verso, para dobrar com ossos
    NN,MM=30,8;L=[]
    for sd in(1,-1):
        bm=bmesh.new();uvm=bm.loops.layers.uv.new('arte');V=[[bm.verts.new(G(W*i/NN,.0025*sd,-1+2*j/MM)) for j in range(MM+1)] for i in range(NN+1)]
        for i in range(NN):
            for j in range(MM):bm.faces.new((V[i][j],V[i][j+1],V[i+1][j+1],V[i+1][j]))
        bm.normal_update()
        for q in bm.faces:
            if q.normal.z*sd<0:q.normal_flip()
            for k in q.loops:x=k.vert.co.x/W;k[uvm].uv=((x if sd>0 else 1-x),1-(-k.vert.co.y+1)/2)
        me=bpy.data.meshes.new('f');bm.to_mesh(me);bm.free();L.append(obj('f',me,papel(D+('pd.png' if sd>0 else 'pe.png'),'f%d'%sd)))
    o=junta('folha',L);OB['folha']=(o,1024)
if quer('aba'): # etiqueta de couro costurada; a cor vem depois
    b=placa('aba',[(x,z) for x,z in ret(-.31,.31,-.132,.132,(.0,.060,.060,.0))],-.020,.020,CLARO,.013,3);L=[b]
    for y in(.0205,):
        pts=[(x,y,z) for x,z in ret(-.31,.285,-.107,.107,(.0,.045,.045,.0),5)]
        q=[np.array(p) for p in pts];tam=0;seg=[]
        for a,b_ in zip(q[:-1],q[1:]):
            d=np.linalg.norm(b_-a);k=0
            while k<d:
                if int((tam+k)/.021)%2==0:seg.append((a+(b_-a)*k/d,a+(b_-a)*min(k+.021,d)/d))
                k+=.042 if int((tam+k)/.021)%2==0 else .021
            tam+=d
        for a,b_ in seg:L.append(tubo([tuple(a),tuple((a+b_)/2+np.array([0,.004,0])),tuple(b_)],.0050,CLARO,False,4))
    OB['aba']=(liso(junta('aba',L)),512)
if quer('fita'): # marcador de cetim saindo pela base
    m,t,p=mat('cetim');co=no(t,'ShaderNodeTexCoord').outputs['Object'];z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=5;t.links.new(co,z.inputs[0]);t.links.new(rampa(t,z.outputs[0],(.3,'#a01238'),(.7,'#ff4a72')),p.inputs['Base Color']);p.inputs['Roughness'].default_value=.35;bm=bmesh.new();V=[];NN=18
    for i in range(NN+1):
        s=i/NN;z_=.90+s*.52;y=.055-.10*s**.7+.018*math.sin(s*9);x=.20+.05*math.sin(s*5);w=.046;q=[bm.verts.new(G(x-w,y-.006,z_+(0 if i<NN else .05))),bm.verts.new(G(x,y+.004,z_)),bm.verts.new(G(x+w,y-.006,z_+(0 if i<NN else .05)))];V.append(q)
    for i in range(NN):
        for j in(0,1):bm.faces.new((V[i][j],V[i+1][j],V[i+1][j+1],V[i][j+1]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('fi');bm.to_mesh(me);bm.free();o=obj('fita',me,m);q=o.modifiers.new('s','SOLIDIFY');q.thickness=.006;o=aplica(o)
    for p in o.data.polygons:p.use_smooth=True
    OB['fita']=(o,256)
# ---------- luz de estudio e gravacao
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;t=w.node_tree;bg=t.nodes['Background'];co=no(t,'ShaderNodeTexCoord');z=no(t,'ShaderNodeTexNoise');z.inputs['Scale'].default_value=1.7;t.links.new(co.outputs['Generated'],z.inputs[0]);t.links.new(rampa(t,z.outputs[0],(.36,'#4a3a78'),(.52,'#b8a8d8'),(.62,'#fff2dc')),bg.inputs[0]);bg.inputs[1].default_value=.75
for d,e,c in(((-.45,.55,-.75),2.6,(1,.93,.82)),((-.45,.55,.75),2.6,(1,.93,.82))): # um sol para cada lado da capa
    l=bpy.data.lights.new('s','SUN');l.energy=e;l.angle=.35;l.color=c;o=bpy.data.objects.new('s',l);o.rotation_euler=Vector(d).to_track_quat('-Z','Y').to_euler();C.objects.link(o)
S.render.engine='CYCLES';S.cycles.samples=AM;S.cycles.device='CPU';S.cycles.max_bounces=3;S.render.bake.margin=8;S.view_settings.view_transform='Standard'
for n,(o,T) in OB.items():
    for q,_ in OB.values():q.hide_render=q is not o
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o;me=o.data
    if n in('pagE','pagD','folha'):
        uv=me.uv_layers['arte']
        if n=='folha':
            u2=me.uv_layers.new(name='bake')
            for p in me.polygons:
                for k in p.loop_indices:c=uv.data[k].uv;u2.data[k].uv=(c.x*.496+(.002 if p.material_index==0 else .502),c.y)
        else:u2=me.uv_layers.new(name='bake');[setattr(u2.data[k],'uv',uv.data[k].uv) for k in range(len(uv.data))]
    else:
        u2=me.uv_layers.new(name='bake');me.uv_layers.active=u2
        if n=='frente': # a placa fica com quase a folha toda
            if 'arte' not in me.uv_layers:u1=me.uv_layers.new(name='arte')
            u1=me.uv_layers['arte']
            for p in me.polygons:
                for k in p.loop_indices:c=me.vertices[me.loops[k].vertex_index].co;u1.data[k].uv=((-c.x-.045)/2.02,1-(-c.y+1.08)/2.16)
        bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.004,area_weight=0.,scale_to_bounds=False);bpy.ops.object.mode_set(mode='OBJECT')
    me.uv_layers.active=me.uv_layers['bake'];im=bpy.data.images.new(n,T,T,float_buffer=False)
    for m in me.materials:
        nd=m.node_tree.nodes.new('ShaderNodeTexImage');nd.image=im;m.node_tree.nodes.active=nd
    bpy.ops.object.bake(type='COMBINED',use_clear=True);im.filepath_raw=D+n+'.png';im.file_format='PNG';im.save()
    me.calc_loop_triangles();u=me.uv_layers['bake'].data;V=[];NN_=[];U=[];K={};I=[];cn=me.corner_normals if hasattr(me,'corner_normals') else None
    for tr in me.loop_triangles:
        for k in tr.loops:
            v=me.loops[k].vertex_index;nr=tuple(round(q,4) for q in cn[k].vector);uu=(round(u[k].uv[0],5),round(u[k].uv[1],5));ch=(v,nr,uu)
            if ch not in K:K[ch]=len(V);c=me.vertices[v].co;V.append((c.x,c.z,-c.y));NN_.append((nr[0],nr[2],-nr[1]));U.append((uu[0],1-uu[1]))
            I.append(K[ch])
    np.savez(D+n+'.npz',V=np.array(V),N=np.array(NN_),U=np.array(U),I=np.array(I).reshape(-1,3));print('PRONTO',n,len(I)//3,'tri',len(V),'vert',flush=True)
