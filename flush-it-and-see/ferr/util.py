# bichos do esgoto: fofos, originais, plastico brilhante. 1 unidade = 1 stud, frente = -Y, pe no z=0
from forma import *
import bpy
P={};J={}
def nova(n,j=(0,0,0)): P[n]=Peca(n);J[n]=np.array(j,float);return P[n]
def elip(c,s,M=None): return ('e',np.array(c,float),np.array(s,float),np.eye(3) if M is None else M)
def cap(a,b,ra,rb=None): return ('c',np.array(a,float),np.array(b,float),ra,ra if rb is None else rb)
def esc(p,L,mat,alvo=1600,vox=.07,lisa=9):
    t=Peca('t')
    for q in L:
        if q[0]=='e':V,F=ico(3);t.add((V*q[2])@q[3].T+q[1],F,mat,V)
        else:
            a,b,ra,rb=q[1:];tubo(t,[a,b],[ra,rb],mat,seg=14,n=8,rug=0,bisel=.0001)
            for c,r in ((a,ra),(b,rb)):V,F=ico(2);t.add(V*r+c,F,mat,V)
    me=bpy.data.meshes.new('t');me.from_pydata(np.vstack(t.V).tolist(),[],t.F);me.update();o=bpy.data.objects.new('t',me);bpy.context.collection.objects.link(o)
    m=o.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=vox;m=o.modifiers.new('s','SMOOTH');m.factor=.6;m.iterations=lisa;m=o.modifiers.new('k','DECIMATE');bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();n=sum(len(f.vertices)-2 for f in o.evaluated_get(dg).data.polygons);m.ratio=min(1,alvo/max(n,1));bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg).to_mesh();V=np.array([v.co[:] for v in e.vertices]);F=[list(f.vertices) for f in e.polygons];p.add(V,F,mat,V,(.5,.5,.5));bpy.data.objects.remove(o)
def lad(f):
    for s in(-1,1):f(s)
def rosto(p,x,y,z,r,iris='k#3aa0ff',boca=True,bz=None,by=None,ang=16,larg=.20,boch='k#ff9ab0'):
    for s in(-1,1):
        M=eul(0,0,s*ang);o=V3(s*x,y,z);bola(p,o,(r*.90,r*.42,r),'k#17122a',M,3);bola(p,o+M@V3(0,-r*.20,-r*.22),(r*.66,r*.28,r*.62),iris,M,2);bola(p,o+M@V3(0,-r*.33,-r*.10),(r*.36,r*.18,r*.42),'k#17122a',M,2);bola(p,o+M@V3(-r*.26,-r*.42,r*.38),(r*.27,r*.12,r*.30),'luz_b',M,2);bola(p,o+M@V3(r*.30,-r*.42,-r*.34),(r*.13,r*.07,r*.14),'luz_b',M,1)
        bola(p,V3(s*(x+r*.95),y+r*.12,z-r*1.02),(r*.42,r*.16,r*.27),boch,eul(0,0,s*(ang+22)),2)
    if boca:
        bz=z-r*.85 if bz is None else bz;by=y-r*.22 if by is None else by;tubo(p,[(-larg,by+.05,bz+.06),(-larg*.5,by,bz-.05),(0,by-.01,bz+.02),(larg*.5,by,bz-.05),(larg,by+.05,bz+.06)],.032,'k#17122a',seg=6,n=15,rug=0)

def cx(p,c,s,m,b=.12,M=None):caixa(p,c,s,m,M,b,meio=False)
def moldura(p,z,h,prof,m,w,x0=0):cx(p,(x0,-prof/2,z),(w,prof,h),m,min(.25,h*.35))
def portais(poe,arco,parede,porta): # saida no fundo com portas, entrada na frente. sala de 160, vao de 30
    [poe(parede,x,160,0,0) for x in(-48,-28,28,48)];[poe(parede,x,0,0,180) for x in(-48,-28,28,48)];poe(arco,0,157.4);poe(arco,0,2.6,0,180);poe(porta,-15,160,0,0);poe(porta,15,160,0,180)
def tira(p,C,larg,mat,esp=.12):tubo(p,C,larg,mat,seg=6,n=max(6,len(C)*3),rug=0,ach=esp)
def estrela(p,c,r,mat,M,n=5,esp=.2):placa(p,[(math.cos(i*math.pi/n+1.5708)*(r if i%2==0 else r*.45),math.sin(i*math.pi/n+1.5708)*(r if i%2==0 else r*.45)) for i in range(2*n)],esp,c,M,mat)
