# gira os modelos 180 graus: o importador do Roblox gira tudo de volta, entao chegam la do jeito certo
import pygltflib as g,numpy as np,sys,os,glob
de,para=sys.argv[1:3]
for f in sorted(glob.glob(de+'/*.glb')):
    a=g.GLTF2().load(f);b=bytearray(a.binary_blob());V=set()
    for m in a.meshes:
        for p in m.primitives:V|={p.attributes.POSITION,p.attributes.NORMAL}
    for i in V:
        c=a.accessors[i];v=a.bufferViews[c.bufferView];assert c.componentType==5126 and not v.byteStride or v.byteStride==12
        o=(v.byteOffset or 0)+(c.byteOffset or 0);x=np.frombuffer(b,np.float32,c.count*3,o).reshape(-1,3).copy();x[:,0]*=-1;x[:,2]*=-1;b[o:o+x.nbytes]=x.tobytes()
        if c.min:c.min=x.min(0).tolist();c.max=x.max(0).tolist()
    for k in a.skins or []: # a base de cada osso gira junto
        c=a.accessors[k.inverseBindMatrices];v=a.bufferViews[c.bufferView];o=(v.byteOffset or 0)+(c.byteOffset or 0);x=np.frombuffer(b,np.float32,c.count*16,o).reshape(-1,16).copy();x[:,12]*=-1;x[:,14]*=-1;b[o:o+x.nbytes]=x.tobytes()
    for n in a.nodes:
        if n.translation:n.translation=[-n.translation[0],n.translation[1],-n.translation[2]]
    a.set_binary_blob(bytes(b));a.save_binary(para+'/'+os.path.basename(f));print(os.path.basename(f),os.path.getsize(para+'/'+os.path.basename(f)))
