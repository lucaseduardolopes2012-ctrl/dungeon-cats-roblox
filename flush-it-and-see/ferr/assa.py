# grava as texturas (cor pintada + relevo) e exporta .glb com pedacos de ate 19 mil triangulos. uso: assa.py modulo nome
import sys,importlib,os,json,time,math,numpy as np,bpy,cena
from mathutils.bvhtree import BVHTree
from mathutils import Vector
mod,nome=sys.argv[1],sys.argv[2];M=importlib.import_module(mod);O=os.path.abspath(os.path.dirname(__file__)+'/..')+'/modelos/';os.makedirs(O,exist_ok=True);LIM=19000
P=M.tudo();cena.limpa()
class Q:pass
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
        ok.append(max(v)>0)
        if v[1]>v[0]*1.15:p.F[fi]=f[::-1]
        if min(v)>0 and p.mats[p.M[fi]] in ('pano','vela','alga','folha') and not getattr(p,'dobrado',0):dup.append(fi)
    if dup:
        o=p.n;V0=V;G0=np.vstack(p.G);T0=np.vstack(p.T);k=0;NV=[];NG=[];NT=[]
        for fi in dup:
            f=p.F[fi][::-1];q=V0[f];n=np.cross(q[1]-q[0],q[2]-q[0]);n=n/max(np.linalg.norm(n),1e-9);NV.append(q+n*.006);NG.append(G0[f]);NT.append(T0[f]);p.F.append(list(range(o+k,o+k+len(f))));p.M.append(p.M[fi]);ok.append(True);k+=len(f)
        p.V.append(np.vstack(NV));p.G.append(np.vstack(NG));p.T.append(np.vstack(NT));p.n+=k;V=np.vstack(p.V)
    el=np.concatenate([[i]*len(x) for i,x in enumerate(p.V)]);G=[];k=0;t=0;L=[];luz=[]
    for i,f in enumerate(p.F):
        if not ok[i]:continue
        if cena.CFG[p.mats[p.M[i]]][8]>1.5:luz.append(i);continue
        L.append((el[f[0]],i))
    tot=sum(len(p.F[i])-2 for _,i in L);np_=math.ceil(tot/LIM);alvo=tot/np_*1.02 if np_>1 else 1e9;cur=[];e0=None
    for e,i in L:
        if t>alvo and e!=e0:G.append(cur);cur=[];t=0
        cur.append(i);t+=len(p.F[i])-2;e0=e
    G.append(cur);R=[]
    for j,g in enumerate(G+([luz] if luz else [])):
        if not g:continue
        q=Q();u=sorted({v for i in g for v in p.F[i]});mp={v:k for k,v in enumerate(u)};q.V=[V[u]];q.G=[np.vstack(p.G)[u]];q.T=[np.vstack(p.T)[u]];q.F=[[mp[v] for v in p.F[i]] for i in g];q.M=[p.M[i] for i in g];q.mats=p.mats
        R.append((p.nome+('_luz' if j==len(G) else str(j+1) if len(G)>1 else ''),q))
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
    g=cena.grafo(m);n,K=g['n'],g['K'];e=n('ShaderNodeEmission');K.new(g['cor'],e.inputs[0]);d=n('ShaderNodeBsdfDiffuse');K.new(g['nor'],d.inputs['Normal']);o=n('ShaderNodeOutputMaterial');im=n('ShaderNodeTexImage');SA[m.name]=(K,e,d,o,im,g['N'])
man={}
for k,o in OB.items():
    t0=time.time();bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    for q in OB:OB[q].hide_render=dono[q]!=dono[k]
    ar=sum(f.area for f in o.data.polygons);T=1024 if ar>55 else 512 if ar>8 else 256
    if k.endswith('_luz'):T=128
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.0,scale_to_bounds=False);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=2./T,rotate=True,shape_method='AABB');bpy.ops.object.mode_set(mode='OBJECT')
    if k.startswith('chao'): # terreno: mapa visto de cima
        me=o.data;co=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',co);co=co.reshape(-1,3);li=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',li);mn,mx=co.min(0),co.max(0);uv=((co[li,:2]-mn[:2])/(mx-mn)[:2]*(1-4/T)+2/T).astype(np.float32);me.uv_layers.active.data.foreach_set('uv',uv.ravel())
    I={}
    for tp in ('cor','nor'):
        i=bpy.data.images.new(k+'_'+tp,T,T);i.colorspace_settings.name='sRGB' if tp=='cor' else 'Non-Color';I[tp]=i
        for m in o.data.materials:
            K,e,d,ou,im,N=SA[m.name];im.image=i;N.active=im;K.new((e if tp=='cor' else d).outputs[0],ou.inputs[0])
        S.cycles.samples=12 if tp=='cor' else 3;bpy.ops.object.bake(type='EMIT' if tp=='cor' else 'NORMAL',margin=6);i.pack()
    nm=bpy.data.materials.new('mt_'+k);nm.use_nodes=True;N=nm.node_tree.nodes;K=nm.node_tree.links;b=N['Principled BSDF'];b.inputs['Roughness'].default_value=.82;a=N.new('ShaderNodeTexImage');a.image=I['cor'];K.new(a.outputs[0],b.inputs['Base Color']);c=N.new('ShaderNodeTexImage');c.image=I['nor'];q=N.new('ShaderNodeNormalMap');K.new(c.outputs[0],q.inputs['Color']);K.new(q.outputs[0],b.inputs['Normal'])
    if k.endswith('_luz'):K.new(a.outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=1.6;b.inputs['Base Color'].default_value=(0,0,0,1);K.remove(b.inputs['Base Color'].links[0])
    o['novo']=nm.name;v=np.vstack(PD[k].V);man[k]=dict(de=dono[k],c=((v.min(0)+v.max(0))/2).round(4).tolist(),s=(v.max(0)-v.min(0)).round(4).tolist(),tri=sum(len(f)-2 for f in PD[k].F),tex=T);print(k,man[k]['tri'],T,round(time.time()-t0),'s',flush=True)
for k,o in OB.items():
    m=bpy.data.materials[o['novo']];o.data.materials.clear();o.data.materials.append(m);o.data.polygons.foreach_set('material_index',[0]*len(o.data.polygons));o.hide_render=False
    for a in ('gc','tint'):o.data.attributes.remove(o.data.attributes[a])
bpy.ops.wm.save_as_mainfile(filepath=f'/tmp/{nome}.blend')
bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=O+nome+'.glb',export_format='GLB',use_selection=True,export_image_format='JPEG',export_image_quality=92,export_yup=True)
json.dump(dict(juntas={k:v.tolist() for k,v in M.J.items()},partes=man),open(O+nome+'.json','w'),indent=1);print('PRONTO',os.path.getsize(O+nome+'.glb')//1024,'KB',flush=True)
