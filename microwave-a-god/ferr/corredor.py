# estilo simples de Roblox: corredor de biomas, chao quadriculado com pinos, tudo low-poly. 1 unidade = 2 studs
import sys,math,time,numpy as np,bpy,cena
cena.limpa();import monstros,cenario;from forma import *;from monstros import P;from mathutils import Matrix,Vector
t0=time.time();hx=cena.hx;MT={};RR=np.random.RandomState(5)
def mat(n,c1,c2=None,cel=2.,pino=True,parede=None,em=0,alfa=1,rug=.55):
    if n in MT:return MT[n]
    m=bpy.data.materials.new(n);m.use_nodes=True;N,K=m.node_tree.nodes,m.node_tree.links;b=N['Principled BSDF'];b.inputs['Base Color'].default_value=hx(c1);b.inputs['Roughness'].default_value=rug;b.inputs['Alpha'].default_value=alfa
    if em:b.inputs['Emission Color'].default_value=hx(c1);b.inputs['Emission Strength'].default_value=em
    if c2:
        g=N.new('ShaderNodeNewGeometry');sp=N.new('ShaderNodeSeparateXYZ');K.new(g.outputs['Position'],sp.inputs[0]);cb=N.new('ShaderNodeCombineXYZ');ax={None:(0,1),'x':(1,2),'y':(0,2)}[parede]
        for i,a in enumerate(ax):K.new(sp.outputs[a],cb.inputs[i])
        cb.inputs[2].default_value=.5;ck=N.new('ShaderNodeTexChecker');ck.inputs['Scale'].default_value=1/cel;ck.inputs[1].default_value=hx(c1);ck.inputs[2].default_value=hx(c2);K.new(cb.outputs[0],ck.inputs[0]);K.new(ck.outputs[0],b.inputs['Base Color'])
        if pino:
            sc=N.new('ShaderNodeVectorMath');sc.operation='SCALE';sc.inputs['Scale'].default_value=2.;K.new(cb.outputs[0],sc.inputs[0]);fr=N.new('ShaderNodeVectorMath');fr.operation='FRACTION';K.new(sc.outputs[0],fr.inputs[0]);ds=N.new('ShaderNodeVectorMath');ds.operation='DISTANCE';ds.inputs[1].default_value=(.5,.5,0);K.new(fr.outputs[0],ds.inputs[0]);mr=N.new('ShaderNodeMapRange');mr.inputs[1].default_value=.33;mr.inputs[2].default_value=.27;K.new(ds.outputs['Value'],mr.inputs[0]);bp=N.new('ShaderNodeBump');bp.inputs['Strength'].default_value=.55;bp.inputs['Distance'].default_value=.05;K.new(mr.outputs[0],bp.inputs['Height']);K.new(bp.outputs[0],b.inputs['Normal'])
    MT[n]=m;return m
def liso(c,**k):return mat('l'+c+str(k),c,**k)
def ob(me,M=None):o=bpy.data.objects.new('o',me);bpy.context.collection.objects.link(o);o.matrix_world=M or Matrix();return o
def cx(c,s,m,rz=0,rx=0,ry=0,b=.0):
    h=[q/2 for q in s];V=[(x*h[0],y*h[1],z*h[2]) for x in(-1,1) for y in(-1,1) for z in(-1,1)];me=bpy.data.meshes.new('c');me.from_pydata(V,[],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]);me.materials.append(m if not isinstance(m,str) else liso(m));o=ob(me,Matrix.Translation(c)@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y'))
    if b:q=o.modifiers.new('b','BEVEL');q.width=b;q.segments=2
    return o
def cone(c,r1,r2,h,m,n=8,rz=0,rx=0,ry=0):
    bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r1,radius2=r2,depth=h);o=bpy.context.object;o.data.materials.append(m if not isinstance(m,str) else liso(m));o.matrix_world=Matrix.Translation(c)@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y');return o
def bolinha(c,s,m,n=1):bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=n,radius=1);o=bpy.context.object;o.data.materials.append(m if not isinstance(m,str) else liso(m));o.matrix_world=Matrix.Translation(c)@Matrix.Diagonal((*(s if hasattr(s,'__len__') else (s,)*3),1));return o
FONTE=bpy.data.fonts.load('/tmp/fontes/fredoka.ttf')
def texto(s,c,tam,m,rx=0,rz=0,ex=.04,borda=None):
    for k,(e,mm) in enumerate(((borda,'#141226'),(0,m)) if borda else ((0,m),)):
        cu=bpy.data.curves.new('t','FONT');cu.body=s;cu.font=FONTE;cu.size=tam;cu.align_x='CENTER';cu.align_y='CENTER';cu.extrude=ex*(1+k);cu.offset=e;cu.materials.append(liso(mm));o=bpy.data.objects.new('t',cu);bpy.context.collection.objects.link(o);o.matrix_world=Matrix.Translation(c)@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Rotation(math.radians(rx),4,'X')
def lowpoly(pref,alvo,troca={}): # versao facetada dos modelos detalhados
    R_={}
    for n,p in P.items():
        if not n.startswith(pref):continue
        me=bpy.data.meshes.new(n);me.from_pydata(np.vstack(p.V).tolist(),[],p.F);cs=[]
        for k in p.mats:c=troca.get(k) or cena.CFG[k][1];cs.append(c);me.materials.append(liso(c,rug=.6))
        me.polygons.foreach_set('material_index',p.M);me.update();o=ob(me);m=o.modifiers.new('d','DECIMATE');tot=sum(q.tris() for a,q in P.items() if a.startswith(pref));m.ratio=min(1,alvo/tot);bpy.context.view_layer.update();e=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()));e.polygons.foreach_set('use_smooth',[False]*len(e.polygons));bpy.data.objects.remove(o);R_[n]=e
    print(pref,sum(len(e.polygons) for e in R_.values()),flush=True);return R_
def porpeca(pref,troca,alvo): # simplifica peca por peca: mantem o volume, poucos tufos grandes
    R_={};q=0
    for n,p in P.items():
        if not n.startswith(pref):continue
        ini=np.cumsum([0]+[len(v) for v in p.V]);dono=np.searchsorted(ini,[f[0] for f in p.F],side='right')-1;VV=[];FF=[];MM=[];cs=[troca.get(k) or cena.CFG[k][1] for k in p.mats];k0=0
        for e in range(len(p.V)):
            ix=np.where(dono==e)[0]
            if not len(ix):continue
            V=np.array(p.V[e],float);F=[[v-ini[e] for v in p.F[i]] for i in ix];M=[p.M[i] for i in ix];mt=p.mats[M[0]];tr=sum(len(f)-2 for f in F)
            if mt=='pelo_escuro':
                if RR.rand()>.30:continue
                b=V[:6].mean(0);V=(V-b)*np.array([2.0,2.0,1.35])+b
            q_=dict(pele_touro=alvo if tr>3000 else 60,chifre=170,pelo_escuro=14).get(mt,70)
            if tr>q_:
                me=bpy.data.meshes.new('e');me.from_pydata(V.tolist(),[],F);import bmesh;bm=bmesh.new();bm.from_mesh(me);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0005);bm.to_mesh(me);bm.free();o=ob(me);d=o.modifiers.new('d','DECIMATE');d.ratio=q_/tr;bpy.context.view_layer.update();x=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();V=np.array([v.co[:] for v in x.vertices]);F=[list(f.vertices) for f in x.polygons];M=[M[0]]*len(F);bpy.data.objects.remove(o)
            if not len(F):continue
            VV.append(V);FF+=[[v+k0 for v in f] for f in F];MM+=M;k0+=len(V)
        me=bpy.data.meshes.new(n);me.from_pydata(np.vstack(VV).tolist(),[],FF);[me.materials.append(liso(c,rug=.6)) for c in cs];me.polygons.foreach_set('material_index',MM);me.update();R_[n]=me;q+=sum(len(f)-2 for f in FF)
    print(pref,'por peca',q,flush=True);return R_
def poe(L,x,y,z=0,rz=0,e=1.,rot={}):
    B=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Scale(e,4)
    for n,me in L.items():
        M=B
        if n in rot:j=Vector(monstros.J[n]);M=B@Matrix.Translation(j)@Matrix.Rotation(math.radians(rot[n]),4,'X')@Matrix.Translation(-j)
        ob(me,M)
monstros.minotauro();monstros.harpia();cenario.microondas();cenario.templo();cenario.coluna()
MINO=porpeca('mino',dict(pele_touro='#a8522e',pelo_escuro='#4a2418',chifre='#f4e2b8',bronze='#e0942c',ouro='#ffc93a',couro='#6b3a20',olho_brasa='#ffe14a',aco='#dfe8f2',casco='#2a1c18'),820)
HAR=lowpoly('har_',6500,dict(pr1='#7a3fd0',pr2='#a05cf0',pr3='#efdcff',pr4='#5427a0',bronze_m='#e8962e',ouro_m='#ffc93a',bico='#ffb52e',garra_p='#ffb52e'))
FOR=lowpoly('micro',3600,dict(rachado='#fbf4e8',marmore_l='#ffffff',bronze_m='#e8962e',ouro_m='#ffcb3a',azul_t='#2f7df0',telha_a='#3f9bff',luz_forno='#ffb13a',vidro_p='#ffd27a',dente='#fff'+'fff'))
TEM=lowpoly('templo',9000,dict(marmore_l='#fff7e8',azul_t='#2f7df0',telha_a='#3f9bff',ouro_m='#ffcb3a',luz_ouro='#ffe27a',bronze_m='#e8962e',manto='#e83a4a'))
COL=lowpoly('coluna',900,dict(marmore_l='#fff7e8',ouro_m='#ffcb3a'))
# ---- deuses de bloco (originais)
def deus(x,y,rz,k,pele,pano,cor2,tipo,z=0):
    B=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Scale(k,4)
    def q(c,s,m,rx=0,ry=0,rz=0):o=cx((0,0,0),s,m,b=.035);o.matrix_world=B@Matrix.Translation(c)@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y')@Matrix.Rotation(math.radians(rz),4,'Z');return o
    def cn(c,r1,r2,h,m,n=6,rx=0,ry=0):o=cone((0,0,0),r1,r2,h,m,n);o.matrix_world=B@Matrix.Translation(c)@Matrix.Rotation(math.radians(rx),4,'X')@Matrix.Rotation(math.radians(ry),4,'Y')
    for s in(-1,1):q((s*.25,0,.5),(.48,.5,1.),pele);q((s*.25,-.02,.12),(.52,.56,.24),'#8a5a2c')
    q((0,0,1.5),(1.,.5,1.),pano);q((0,0,.86),(1.08,.58,.5),pano);q((0,0,1.08),(1.06,.56,.14),cor2);q((.1,-.02,1.62),(.30,.56,1.15),cor2,ry=38);q((-.75,0,1.5),(.48,.5,1.),pele);q((.75,-.32,1.72),(.48,.5,1.),pele,rx=-75)
    q((0,0,2.32),(.66,.62,.62),pele)
    for s in(-1,1):q((s*.15,-.32,2.37),(.10,.03,.17),'#1c1430');q((s*.17,-.325,2.41),(.045,.035,.05),'#ffffff')
    mao=(.75,-.82,1.62)
    if tipo in('zeus','poseidon'):
        c='#ffffff' if tipo=='zeus' else '#1fb5a8';q((0,-.31,2.10),(.60,.16,.28),c);q((0,-.33,1.90),(.42,.16,.24),c);q((0,-.33,1.74),(.22,.14,.18),c);q((0,-.345,2.235),(.36,.08,.08),c);q((0,.06,2.66),(.74,.66,.16),c);q((0,.32,2.35),(.76,.14,.66),c);[q((s*.36,.08,2.40),(.08,.5,.46),c) for s in(-1,1)]
    if tipo=='zeus':
        for i in range(9):a=i*.698;cn((math.cos(a)*.36,math.sin(a)*.34,2.76),.07,.0,.26,'#ffcb2e',4)
        for i,(dx,dz,r) in enumerate(((.10,.62,24),(-.06,.18,-38),(.05,-.28,24))):q((mao[0]+dx,mao[1],mao[2]+dz),(.20,.14,.62),liso('#ffe23a',em=1.1),ry=r)
    if tipo=='poseidon':
        q((mao[0],mao[1],1.7),(.10,.10,2.9),'#ffcb2e');q((mao[0],mao[1],3.05),(.66,.10,.10),'#ffcb2e');[cn((mao[0]+s*.28,mao[1],3.32),.10,0,.55,'#ffcb2e',4) for s in(-1,0,1)];[cn((s*.24,-.12,2.86),.09,0,.38+.1*(s==0),'#ff7a5a',4) for s in(-1,0,1)]
    if tipo=='hades':
        [cn((RR.uniform(-.26,.26),RR.uniform(-.24,.26),2.78+.1*(i%3)),.17,0,.55+.12*(i%3),liso('#38b6ff',em=1.),5) for i in range(9)];q((mao[0],mao[1],1.6),(.10,.10,2.5),'#3a2a55');bolinha(B@Vector((mao[0],mao[1],2.95)),.2*k,liso('#5ad0ff',em=1.3));q((0,.36,1.35),(1.25,.08,1.9),'#251a45',rx=-7)
    if tipo=='hermes':
        cn((0,.02,2.74),.42,.22,.30,'#ffcb2e',8)
        for s in(-1,1):[q((s*(.46+i*.12),.04,2.74+i*.10),(.24,.07,.13),'#ffffff',ry=-s*(28+i*10)) for i in range(3)];[q((s*.55,.06+.12*i,.30+.06*i),(.06,.28,.12),'#ffffff',rx=30) for i in range(2)]
    if tipo=='medusa':
        for i in range(11):
            a=i*.571;d=Vector((math.cos(a),math.sin(a)*.9,0))
            for j in range(4):bolinha(B@(Vector((0,0,2.66))+d*(.18+.13*j)+Vector((0,0,.10+.16*math.sin(j*1.3+i)))),(.095-.008*j)*k,'#3fd060' if (i+j)%2 else '#1f9a48')
def gelo(x,y,z,k,rz=0,cor='#ffe23a'): # deus congelado: bloco de gelo com silhueta dentro
    M=Matrix.Translation((x,y,z))@Matrix.Rotation(math.radians(rz),4,'Z')
    o=cx((0,0,0),(1.5*k,1.2*k,1.9*k),mat('gelo','#8fe0ff',alfa=.42,rug=.08),b=.10*k);o.matrix_world=M
    for c,s in (((0,0,.42),(.42,.36,.42)),((0,0,-.10),(.66,.32,.60)),((-.17,0,-.62),(.28,.3,.5)),((.17,0,-.62),(.28,.3,.5)),((.45,0,.05),(.24,.3,.62)),((-.45,0,.05),(.24,.3,.62))):o=cx((0,0,0),[q*k for q in s],liso('#1f4f9a',rug=.5));o.matrix_world=M@Matrix.Translation(Vector(c)*k)
    for i in range(7):cone((x+RR.uniform(-.7,.7)*k,y+RR.uniform(-.55,.55)*k,z-1.0*k),.12*k,0,.45*k,mat('gelo2','#e2f8ff',alfa=.8,rug=.1),5,rx=180)
    cx((x,y,z+.97*k),(1.2*k,.95*k,.14*k),'#ffffff',rz,b=.05*k)
def jogador(x,y,rz,k=1.25,gel=None,corre=0):
    B=Matrix.Translation((x,y,0))@Matrix.Rotation(math.radians(rz),4,'Z')@Matrix.Scale(k,4)
    def q(c,s,m,rx=0,piv=None):
        o=cx((0,0,0),s,m,b=.035);R_=Matrix.Rotation(math.radians(rx),4,'X');o.matrix_world=B@(Matrix.Translation(piv)@R_@Matrix.Translation(Vector(c)-Vector(piv)) if piv else Matrix.Translation(c)@R_)
    for s in(-1,1):q((s*.25,0,.5),(.48,.5,1.),'#2a4fd0',s*corre*42,(s*.25,0,1.));q((s*.25,-.03,.10),(.52,.58,.22),'#ffffff',s*corre*42,(s*.25,0,1.))
    q((0,0,1.5),(1.,.5,1.),'#ff5a2e');q((0,0,1.55),(.4,.54,.5),'#ffd23a')
    for s in(-1,1):q((s*.75,0,1.5),(.48,.5,1.),'#f2b98a',-168 if gel else -20*s*corre,(s*.75,0,1.9))
    q((0,0,2.3),(.62,.6,.6),'#f2b98a');q((0,.05,2.62),(.76,.72,.22),'#5a2f1a');q((0,.32,2.34),(.74,.18,.6),'#5a2f1a');[q((s*.2,-.2,2.72),(.26,.3,.16),'#5a2f1a',20) for s in(-1,0,1)]
    for s in(-1,1):q((s*.14,-.31,2.34),(.09,.03,.15),'#1c1430')
    if gel:gelo(x,y,3.55*k,.80*k,rz)
# ---- corredor
LG=26.;ZN=[('OLIMPO','#f6ecd4','#e6d6b2'),('EGITO','#ffd86a','#f5c348'),('GELO VIKING','#f4fbff','#d4ecfa'),('SUBMUNDO','#5a3a78','#482c64'),('CÉU','#fff3c4','#ffe59a')];ZC=60.
gr=mat('grama','#5fe03a','#4fcf2e');mu=mat('muroX','#c9803f','#b87034',2.6,False,'x');mt_='#55d533'
cx((0,-32,-.5),(LG*2,64,1),gr)
for i,(n,a,b) in enumerate(ZN):cx((0,ZC*(i+.5),-.5),(LG*2,ZC,1),mat('p'+n,a,b))
for s in(-1,1):cx((s*(LG+2),130,6),(4,390,13),mu);cx((s*(LG+2),130,12.9),(4.5,390,.9),mt_)
cx((0,-65,6),(LG*2+8,4,13),mat('muroY','#c9803f','#b87034',2.6,False,'y'));cx((0,-65,12.9),(LG*2+8,4.5,.9),mt_)
cx((0,-.05,.02),(LG*2,.5,.10),'#ff2f4a');texto('ZONA SEGURA',(0,-3.6,.04),4.2,'#ffffff',borda=.12)
for s in(-1,1): # cercados da base com micro-ondas
    for j in range(4):
        yb=-15-j*14.;xb=s*16.5;ma='#a8562a';po='#5e3a28'
        for y in(yb-6,yb+6):
            for x in np.arange(-8.5,8.6,5.66):cx((xb+x,y,1.),(.8,.8,2.2),po)
            for z in(.75,1.6):cx((xb,y,z),(17,.28,.40),ma)
        for y in(-6,-2,2,6):cx((xb+s*8.5,yb+y,1.),(.8,.8,2.2),po)
        if j<3:poe(FOR,xb+s*4.2,yb+1.2,0,-s*62,.92)
mg=[('zeus','#f4c79c','#ffffff','#ffc42e'),('poseidon','#8fdcc8','#1f8ad0','#ffc42e'),('hades','#a8a4d8','#3a2468','#8a4ae0'),('hermes','#f4c79c','#ffe9b0','#ff8a2e'),('medusa','#8fe08a','#9a4ad0','#ffc42e')]
for tp,x,y,rz,k in (('zeus',-13.2,-13.2,28,1.75),('poseidon',-19.6,-11.6,34,1.6),('medusa',13.0,-12.6,-28,1.6),('hermes',19.0,-11.6,-34,1.5),('hades',-13.4,-27.6,30,1.6),('zeus',14,-28,-30,1.5)):q=next(v for v in mg if v[0]==tp);deus(x,y,rz,k,q[1],q[2],q[3],tp)
# olimpo
poe(TEM,-15.5,43,0,58,.62);[poe(COL,-15.5+.62*(math.cos(1.012)*a-math.sin(1.012)*b),43+.62*(math.sin(1.012)*a+math.cos(1.012)*b),1.74,58,.62) for a,b in [(-11.6+i*4.64,-7.6) for i in range(6)]+[(s*11.6,-7.6+j*5) for s in(-1,1) for j in(1,2,3)]];[poe(COL,x,y,0,0,.9) for x,y in((-22,9),(22,9),(-22,26),(22,26),(22,56),(-9,57))]
for x,y in((-20,16),(19,18),(21,38)):cone((x,y,1),.5,.35,2,'#8a5a2c',7);[bolinha((x+a,y+b,3+c),r,'#46c23a') for a,b,c,r in((0,0,0,1.9),(1.2,.3,.6,1.3),(-1.1,-.4,.5,1.4),(0,.2,1.5,1.4))]
cone((9,43,.4),4.2,3.8,.8,'#ffcb3a',10);cone((9,43,.9),3.4,3.4,.3,'#fff7e8',10);gelo(8.0,42.4,2.1,1.0,15);gelo(10.6,43.6,1.9,.85,-20)
for i in range(16):bolinha((RR.uniform(-24,24),RR.uniform(3,58),.15),RR.uniform(.2,.6),'#d8c8a8')
for i,(n,_,_) in enumerate(ZN): # placa de cada bioma
    y=ZC*i+(2.2 if i else 6.5);x=-11 if i else 11.5
    for s in(-1,1):cx((x+s*2.6,y,1.6),(.45,.45,3.2),'#7a4a26')
    cx((x,y,3.6),(7.6,.4,2.5),'#a8622e',b=.08);texto(n,(x,y-.26,4.05),1.0 if len(n)<9 else .8,'#ffffff',90,borda=.05);texto(('LIVRE','10K','170K','2.5M','700M')[i]+(' VELOCIDADE' if i else ''),(x,y-.26,3.05),.62,'#ffe23a',90,borda=.04)
for x,y,h in((-15,78,12),(16,96,15),(-17,108,10)):cone((x,y,h/2),h*.8,0,h,mat('pir','#f2b83a','#e0a22c',1.6,False,'y'),4,45)
for i in range(14):cone((RR.choice([-1,1])*RR.uniform(12,23),RR.uniform(124,178),2),RR.uniform(.8,1.8),0,RR.uniform(5,11),liso('#7fd4ff',rug=.2),6,ry=RR.uniform(-14,14))
for i in range(12):cone((RR.choice([-1,1])*RR.uniform(12,23),RR.uniform(184,238),3),2.4,.3,RR.uniform(6,12),'#2c1c44',6)
for i in range(7):cx((RR.uniform(-20,20),RR.uniform(184,238),.05),(RR.uniform(2,6),RR.uniform(2,6),.1),liso('#ff5ab0',em=1.4),RR.uniform(0,90))
for s in(-1,1):cone((s*12,262,9),2.2,2.2,18,'#fffbe8',12)
cx((0,262,19),(32,5,3),'#ffd23a');[bolinha((RR.uniform(-26,26),RR.uniform(250,300),RR.uniform(0,3)),(5,4,2.6),'#ffffff',2) for _ in range(18)]
for i in range(34):a=RR.uniform(0,6.28);r=RR.uniform(140,420);z=RR.uniform(45,120);[bolinha((math.cos(a)*r+RR.uniform(-14,14),math.sin(a)*r+RR.uniform(-6,6),z+RR.uniform(0,5)),RR.uniform(6,13)*np.array([1.4,1,.6]),liso('#ffffff',em=.35),2) for _ in range(5)]
V=sys.argv[1]
if V=='base':jogador(-2.6,-24.0,184,1.35);jogador(4.6,-20.5,14,1.3,True,1);CAM=((-.2,-39.5,13.2),(0,-3,1.6),25)
else:
    jogador(-.4,14.5,-6,1.35,True,1);poe(MINO,5.4,23.0,.2,-24,1.75,dict(mino_pernaE=-38,mino_pernaD=34,mino_bracoE=-62,mino_bracoD=-30));poe(HAR,-7.6,30,7.4,14,1.1,dict(har_pernaE=30,har_pernaD=30));CAM=((-5.4,-.5,3.6),(.6,18.5,5.0),25)
ROT=dict(zeus=(-13.2,-13.2,5.6),poseidon=(-19.6,-11.6,6.6),medusa=(13,-12.6,5.4),hermes=(19,-11.6,5.2),hades=(-13.4,-27.6,5.2),forno1=(-20.7,-13.8,7.4),forno2=(20.7,-13.8,7.4),gelos=(9.2,43,4.6),mino=(5.4,23,9.6),harp=(-7.6,30,13.6))
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.cycles.transparent_max_bounces=8;S.view_settings.view_transform='Standard';S.view_settings.exposure=.38
W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;T=W.node_tree;tc=T.nodes.new('ShaderNodeTexCoord');sx=T.nodes.new('ShaderNodeSeparateXYZ');rp=T.nodes.new('ShaderNodeValToRGB');e=rp.color_ramp.elements;e[0].position=0;e[0].color=hx('#bfe6ff');e[1].position=.6;e[1].color=hx('#2a86ff');T.links.new(tc.outputs['Generated'],sx.inputs[0]);T.links.new(sx.outputs[2],rp.inputs[0]);T.links.new(rp.outputs[0],T.nodes['Background'].inputs[0]);T.nodes['Background'].inputs[1].default_value=.75
l=bpy.data.lights.new('s','SUN');l.energy=3.0;l.angle=.03;l.color=hx('#fff0d0')[:3];o=bpy.data.objects.new('s',l);o.rotation_euler=Vector((.45,.55,-.95) if V=='base' else (.5,.75,-.85)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
w,h=(1600,900) if 'final' in sys.argv else (800,450);print('montado',round(time.time()-t0),flush=True);cena.foto(f'/tmp/co_{V}.png',*CAM,w,h,24 if 'final' in sys.argv else 10);from bpy_extras.object_utils import world_to_camera_view as wc;import json;json.dump({k:[round(q,4) for q in wc(S,S.camera,Vector(v))] for k,v in ROT.items()},open(f'/tmp/co_{V}.json','w'));print('foto',round(time.time()-t0),flush=True)
