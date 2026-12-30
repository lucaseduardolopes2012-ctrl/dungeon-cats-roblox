# foto do lote como no jogo
import cena,coisas,lugar,numpy as np,bpy,math,json
from mathutils import Matrix
cena.limpa()
for m in ('coisas','lugar'):
    with bpy.data.libraries.load(f'/tmp/{m}.blend') as (a,b):b.objects=[o for o in a.objects]
import os
MP={m:json.load(open(f'../modelos/{m}.json')) for m in ('coisas','lugar')};A=json.load(open('../dados/ancoras.json'));OB={o.name:o for o in bpy.data.objects};sc=bpy.context.collection
def poe(n,pos,e=1.,rz=0,pas='coisas',piv=None,gz=0):
    for k,q in MP[pas]['partes'].items():
        if q['de']!=n:continue
        o=OB[k].copy();sc.objects.link(o);M=np.eye(4);c,s=math.cos(rz),math.sin(rz);M[:3,:3]=np.array([[c,-s,0],[s,c,0],[0,0,1]])*e;M[:3,3]=pos
        if piv is not None:
            T=np.eye(4);T[:3,3]=np.array(piv);U=np.eye(4);U[:3,3]=-np.array(piv);c,s=math.cos(gz),math.sin(gz);G=np.eye(4);G[:2,:2]=[[c,-s],[s,c]];M=M@T@G@U
        o.matrix_world=Matrix(M.tolist())
def bicho(a,b,x,y,rz,e,z=0):
    q=A[a];h=.42;R=np.array([[math.cos(rz),-math.sin(rz),0],[math.sin(rz),math.cos(rz),0],[0,0,1]]);O=np.array([x,y,z],float);w=lambda v:O+R@(np.array(v,float)*e);poe(a,w([0,0,h]),e,rz);t=q['topo'];poe(b,w([t[0],t[1],t[2]+h-.1]),e*.46,rz);r=q['rosto'];poe('rosto%d'%(2+(len(a)*3+len(b))%3-1),w([r[0],r[1],r[2]+h]),e*q['larg']/.25*.98,rz)
    for s in (-1,1):poe('perna',w([s*q['perna']*.75,0,0]),e,rz);poe('braco',w([s*(q['larg']+.3),r[1]*.45,r[2]+h-.42]),e*1.1,rz+(math.pi if s<0 else 0))
E=3.2;mi=(0,14,0);poe('micro',mi,E,0,'lugar');J=MP['lugar']['juntas']['porta']
for n in ('porta','vidro'):poe(n,mi,E,0,'lugar',J,-1.95)
poe('visor',mi,E,0,'lugar');poe('prato',mi,E,0,'lugar');poe('base_botao',(0,-8,0),E*.85,0,'lugar');poe('botao',(0,-8,0),E*.85,0,'lugar')
bicho('privada','pimenta',-1.5,1.5,.1,3,1.2)
for i,(a,b) in enumerate((('pato','pimenta'),('banana','foguete'),('queijo','cacto'),('bomba','banana'),('abacaxi','peixe'),('carro','abacaxi'),('cacto','privada'),('sorvete','bomba'))):
    n=i+1;s=1 if n%2==0 else -1;f=(n+1)//2;bicho(a,b,s*(17.5+(f%2)*6),-(17-f*8),s*.35,1.7,.1+(i%3)*.5)
for i in range(-3,4):poe('arvore',(i*13+3,42+(i%2)*5,0),3.6+(i%3)*.4,i,'lugar')
def chao(t,c,p,z):bpy.ops.mesh.primitive_cube_add(size=1,location=(p[0],p[1],z));o=bpy.context.object;o.scale=(t[0],t[1],1);m=bpy.data.materials.new('x');m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=cena.hx(c);o.data.materials.append(m)
chao((400,400),'#7ad660',(0,0),-.6);chao((62,48),'#ffb0d0',(0,0),-.45)
for i in range(-2,3):poe('nuvem',(i*34+8,120,44+(i%2)*9),8,0,'lugar')
cena.estudio(chao=False,forca=1.0)
for o in list(bpy.data.objects):
    if o.type=='LIGHT':bpy.data.objects.remove(o)
bpy.context.scene.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#8fd0ff');l=bpy.data.lights.new('sol','SUN');l.energy=3.6;l.angle=.05;l.color=(1,.95,.85);o=bpy.data.objects.new('sol',l);o.rotation_euler=(math.radians(42),0,math.radians(-32));sc.objects.link(o)
bpy.context.scene.view_settings.view_transform='Standard';bpy.context.scene.view_settings.look='None'
for q in OB.values():q.hide_render=True;
for o in sc.objects:
    if o.name not in OB:o.hide_render=False
cena.foto('/tmp/micro.png',(2,-46,19),(0,0,6.2),37,w=1280,h=620,am=32)
