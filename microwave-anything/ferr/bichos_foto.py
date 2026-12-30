# foto de varias misturas, montadas com a mesma conta do jogo
import sys,cena,coisas,numpy as np,bpy,math
from mathutils import Matrix
cena.limpa();P=coisas.tudo();OB=cena.monta(P);A=coisas.A
for o in OB.values():o.hide_render=True
def poe(n,c,e=1.,rz=0,flip=1):
    o=OB[n].copy();bpy.context.collection.objects.link(o);o.hide_render=False;M=np.eye(4);c0,s0=math.cos(rz),math.sin(rz);M[:3,:3]=np.array([[c0,-s0,0],[s0,c0,0],[0,0,1]])@np.diag([e*flip,e,e]);M[:3,3]=c;o.matrix_world=Matrix(M.tolist())
def bicho(a,b,x,y,k):
    q=A[a];h=.42;o=np.array([x,y,h],float);poe(a,o);r=q['rosto'];poe('rosto%d'%(k%3+1),o+np.array(r),q['larg']/.25*.98)
    for s in (-1,1):poe('perna',np.array([x+s*q['perna']*.75,y,0]),1.);poe('braco',o+np.array([s*(q['larg']+.30),r[1]*.45,r[2]-.42]),1.1,0,s)
    t=np.array(q['topo']);poe(b,o+t-np.array([0,0,.10]),.46)
L=[('pato','pimenta'),('privada','pato'),('banana','foguete'),('queijo','cacto'),('peixe','sorvete'),('carro','abacaxi'),('bomba','banana'),('cacto','privada'),('abacaxi','peixe'),('sorvete','bomba'),('foguete','queijo'),('pimenta','carro')]
for i,(a,b) in enumerate(L):bicho(a,b,(i%6-2.5)*3.0,(i//6)*-4.2+2,i)
cena.estudio(forca=1.5);cena.foto('/tmp/bichos.png',(0,-24,8.5),(0,-.6,1.5),42,w=1400,h=720,am=32)
