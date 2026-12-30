# salas: detalhe cheio, luz vira peca propria (neon no jogo), brilho e metal na textura.
# grava as texturas (cor pintada + relevo) e exporta .glb com pedacos de ate 19 mil triangulos. uso: assa.py modulo nome
import sys,importlib,os,json,time,math,numpy as np,bpy,cena
from mathutils.bvhtree import BVHTree
from mathutils import Vector
mod,nome=sys.argv[1],sys.argv[2];M=importlib.import_module(mod);O=os.path.abspath(os.path.dirname(__file__)+'/..')+'/modelos/';os.makedirs(O,exist_ok=True);LIM=19000
P=M.tudo();cena.limpa()
class Q:pass
PANO=('v_varal','r_bandeira','p_bandeiras')
def corta(p): # tira o que nunca aparece; separa luz; divide se passar do limite
    V=np.vstack(p.V);b=BVHTree.FromPolygons(V.tolist(),p.F,epsilon=0);r=np.random.RandomState(1);D=r.normal(size=(18,3));D/=np.linalg.norm(D,axis=1)[:,None];ok=[];dup=[]
    for fi in range(len(p.F)): # olha dos dois lados: vira a face que ficou do avesso e dobra os panos finos
        f=p.F[fi];q=V[f];n=np.cross(q[1]-q[0],q[2]-q[0])+(np.cross(q[2]-q[0],q[3]-q[0]) if len(f)>3 else 0);l=np.linalg.norm(n)
        if l<1e-9:ok.append(False);continue
        n/=l;c=q.mean(0);v=[0,0]
        for sd,m in ((0,n),(1,-n)):
            for pt in (c,)+tuple(c*.25+x*.75 for x in q):
                for d in D:
                    if d@m<0:d=-d
                    if d@m<.08:continue
                    if b.ray_cast(Vector(pt+m*.004),Vector(d),40.)[0] is None:v[sd]+=1
        ok.append(max(v)>0 or l>4. or p.nome in PANO) # face grande nunca some: pode estar so meio coberta
        if v[1]>v[0]*1.15+2 and p.nome not in PANO:p.F[fi]=f[::-1]
        if min(v)>0 and p.mats[p.M[fi]] in ('pano','vela','alga','folha') and not getattr(p,'dobrado',0):dup.append(fi)
    if dup:
        o=p.n;V0=V;G0=np.vstack(p.G);T0=np.vstack(p.T);k=0;NV=[];NG=[];NT=[]
        for fi in dup:
            f=p.F[fi][::-1];q=V0[f];n=np.cross(q[1]-q[0],q[2]-q[0]);n=n/max(np.linalg.norm(n),1e-9);NV.append(q+n*.006);NG.append(G0[f]);NT.append(T0[f]);p.F.append(list(range(o+k,o+k+len(f))));p.M.append(p.M[fi]);ok.append(True);k+=len(f)
        p.V.append(np.vstack(NV));p.G.append(np.vstack(NG));p.T.append(np.vstack(NT));p.n+=k;V=np.vstack(p.V)
    el=np.concatenate([[i]*len(x) for i,x in enumerate(p.V)]);G=[];k=0;t=0;L=[];luz={}
    for i,f in enumerate(p.F):
        if not ok[i]:continue
        if cena.CFG[p.mats[p.M[i]]][8]>=1.:luz.setdefault(p.mats[p.M[i]],[]).append(i);continue
        L.append((el[f[0]],i))
    tot=sum(len(p.F[i])-2 for _,i in L);np_=math.ceil(tot/LIM);alvo=tot/np_*1.0 if np_>1 else 1e9;cur=[];e0=None
    for e,i in L:
        if t>alvo and e!=e0:G.append(cur);cur=[];t=0
        cur.append(i);t+=len(p.F[i])-2;e0=e
    G.append(cur);R=[]
    for j,(g,lz) in enumerate([(g,None) for g in G]+[(q[a:a+18000],m) for m,q in luz.items() for a in range(0,len(q),18000)]):
        if not g:continue
        q=Q();u=sorted({v for i in g for v in p.F[i]});mp={v:k for k,v in enumerate(u)};q.V=[V[u]];q.G=[np.vstack(p.G)[u]];q.T=[np.vstack(p.T)[u]];q.F=[[mp[v] for v in p.F[i]] for i in g];q.M=[p.M[i] for i in g];q.mats=p.mats
        q.luz=lz;R.append((p.nome+('_z%d'%(j+1) if lz else '_%d'%(j+1) if len(G)>1 else ''),q))
    return R
PD={};dono={}
for n,p in P.items():
    for k,q in corta(p):PD[k]=q;dono[k]=n
print('tri',sum(p.tris() for p in P.values()),'->',sum(sum(len(f)-2 for f in q.F) for q in PD.values()),flush=True)
OB=cena.monta(PD);S=bpy.context.scene
FR=float(sys.argv[3]) if len(sys.argv)>3 else 1.
if FR<1:
    for k,o in OB.items():
        if len(o.data.polygons)<900:continue
        m=o.modifiers.new('d','DECIMATE');m.ratio=FR;bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier='d')
print('tri final',sum(sum(len(f.vertices)-2 for f in o.data.polygons) for o in OB.values()),flush=True)
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.samples=6;S.render.bake.margin=6
SA={}
for m in list(bpy.data.materials):
    g=cena.grafo(m);n,K=g['n'],g['K'];e=n('ShaderNodeEmission');K.new(g['cor'],e.inputs[0]);d=n('ShaderNodeBsdfDiffuse');K.new(g['nor'],d.inputs['Normal']);o=n('ShaderNodeOutputMaterial');im=n('ShaderNodeTexImage');z=n('ShaderNodeEmission');mz=m.name.split('.')[0][-2:]=='_m';z.inputs[0].default_value=(0,.2 if mz else max(.05,g['ru']),1. if mz else 0,1);SA[m.name]=(K,e,d,o,im,g['N'],z)
man={}
for k,o in OB.items():
    t0=time.time();bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    for q in OB:OB[q].hide_render=dono[q]!=dono[k]
    ar=sum(f.area for f in o.data.polygons);T=1024 if ar>220 else 512 if ar>25 else 256;LZ=PD[k].luz
    if LZ:T=8
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.0,scale_to_bounds=False);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=2./T,rotate=True,shape_method='AABB');bpy.ops.object.mode_set(mode='OBJECT')
    I={}
    for tp in (() if LZ else ('cor','nor','orm')):
        i=bpy.data.images.new(k+'_'+tp,T if tp!='orm' else T//2,T if tp!='orm' else T//2);i.colorspace_settings.name='sRGB' if tp=='cor' else 'Non-Color';I[tp]=i
        for m in o.data.materials:
            K,e,d,ou,im,N,z=SA[m.name];im.image=i;N.active=im;K.new(dict(cor=e,nor=d,orm=z)[tp].outputs[0],ou.inputs[0])
        S.cycles.samples=dict(cor=8,nor=2,orm=1)[tp];bpy.ops.object.bake(type='NORMAL' if tp=='nor' else 'EMIT',margin=6);i.pack()
    nm=bpy.data.materials.new('mt_'+k);nm.use_nodes=True;N=nm.node_tree.nodes;K=nm.node_tree.links;b=N['Principled BSDF'];cl=None
    if LZ:cl=cena.CFG[LZ][1];b.inputs['Base Color'].default_value=cena.hx(cl)
    else:
        a=N.new('ShaderNodeTexImage');a.image=I['cor'];K.new(a.outputs[0],b.inputs['Base Color']);c=N.new('ShaderNodeTexImage');c.image=I['nor'];q=N.new('ShaderNodeNormalMap');K.new(c.outputs[0],q.inputs['Color']);K.new(q.outputs[0],b.inputs['Normal']);sp=N.new('ShaderNodeSeparateColor');io=N.new('ShaderNodeTexImage');io.image=I['orm'];K.new(io.outputs[0],sp.inputs[0]);K.new(sp.outputs['Green'],b.inputs['Roughness']);K.new(sp.outputs['Blue'],b.inputs['Metallic'])
    o['novo']=nm.name;v=np.vstack(PD[k].V);man[k]=dict(de=dono[k],c=((v.min(0)+v.max(0))/2).round(4).tolist(),s=(v.max(0)-v.min(0)).round(4).tolist(),tri=sum(len(f)-2 for f in PD[k].F),tex=T,**(dict(luz=cl) if LZ else {}));print(k,man[k]['tri'],T,round(time.time()-t0),'s',flush=True)
for k,o in OB.items():
    m=bpy.data.materials[o['novo']];o.data.materials.clear();o.data.materials.append(m);o.data.polygons.foreach_set('material_index',[0]*len(o.data.polygons));o.hide_render=False
    for a in ('gc','tint'):o.data.attributes.remove(o.data.attributes[a])
bpy.ops.wm.save_as_mainfile(filepath=f'/tmp/{nome}.blend')
bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=O+nome+'.glb',export_format='GLB',use_selection=True,export_image_format='JPEG',export_image_quality=88,export_yup=True)
json.dump(dict(juntas={k:v.tolist() for k,v in M.J.items()},partes=man),open(O+nome+'.json','w'),indent=1);print('PRONTO',os.path.getsize(O+nome+'.glb')//1024,'KB',flush=True)
