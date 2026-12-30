# o importador do Roblox vira cada peca 180 graus: ja entrego virada, para ficar certa la. So gira uma vez por arquivo.
import json,struct,sys,numpy as np
def gira(f):
    b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);bi=bytearray(b[28+n:])
    if j['asset'].get('extras',{}).get('girado'):return False
    feito=set()
    for m in j['meshes']:
        for p in m['primitives']:
            for a in('POSITION','NORMAL','TANGENT'):
                k=p['attributes'].get(a)
                if k is None or k in feito:continue
                feito.add(k);A=j['accessors'][k];v=j['bufferViews'][A['bufferView']];w=4 if a=='TANGENT' else 3;assert A['componentType']==5126 and not v.get('byteStride') or v.get('byteStride')==4*w;o=v.get('byteOffset',0)+A.get('byteOffset',0);x=np.frombuffer(bi,np.float32,A['count']*w,o).reshape(-1,w).copy()
                if a=='POSITION':c=(x.min(0)+x.max(0))/2;x[:,0]=2*c[0]-x[:,0];x[:,2]=2*c[2]-x[:,2];A['min']=x.min(0).tolist();A['max']=x.max(0).tolist()
                else:x[:,0]*=-1;x[:,2]*=-1
                bi[o:o+x.nbytes]=x.tobytes()
    j['asset'].setdefault('extras',{})['girado']=1;t=json.dumps(j,separators=(',',':')).encode();t+=b' '*(-len(t)%4);bi=bytes(bi);bi+=b'\0'*(-len(bi)%4)
    open(f,'wb').write(b'glTF'+struct.pack('<II',2,28+len(t)+len(bi))+struct.pack('<I',len(t))+b'JSON'+t+struct.pack('<I',len(bi))+b'BIN\0'+bi);return True
if __name__=='__main__':
    for f in sys.argv[1:]:print(f,gira(f))
