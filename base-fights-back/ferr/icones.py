# icones do jogo, fotografados dos modelos de verdade
import sys,bpy,json,os,math,cv2,numpy as np,cena,filma
from mathutils import Vector
O=filma.O;I=O+'../imagens/'
def abre(m):
    bpy.ops.wm.open_mainfile(filepath=f'/tmp/{m}.blend');cena.estudio(chao=False,forca=1.3);S=bpy.context.scene;S.render.film_transparent=True;S.render.image_settings.color_mode='RGBA';return json.load(open(O+m+'.json')),{o.name:o for o in bpy.data.objects if o.type=='MESH'}
def tira(n,OB,ver,d,folga=1.08,topo=1.):
    P=[]
    for k,o in OB.items():
        o.hide_render=k not in ver
        if k in ver:P+=[o.matrix_world@Vector(c) for c in o.bound_box]
    bpy.context.view_layer.update();c=sum(P,Vector())/len(P);d=Vector(d).normalized();r=max((p-c).length for p in P);cena.foto('/tmp/_i.png',tuple(c+d*r*4.2),tuple(c),82/folga,w=480,h=480,am=24);a=cv2.imread('/tmp/_i.png',-1);yy=np.where(a[...,3].max(1)>20)[0];a[int(yy[0]+(yy[-1]-yy[0])*topo):]=0 if topo<1 else a[int(yy[0]+(yy[-1]-yy[0])*topo):];al=a[...,3];ys,xs=np.where(al>20);y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max();l=max(y1-y0,x1-x0)*1.10;cy,cx=(y0+y1)/2,(x0+x1)/2
    M=np.float32([[232/l,0,128-cx*232/l],[0,232/l,128-cy*232/l]]);q=a.astype(np.float32);q[...,:3]*=q[...,3:]/255;q=cv2.warpAffine(q,M,(256,256),flags=cv2.INTER_AREA);return borda(n,q)
def borda(n,q): # contorno escuro para destacar em qualquer fundo
    al=np.clip(q[...,3]/255,0,1);b=cv2.GaussianBlur(cv2.dilate(al,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(11,11))),(3,3),0);t=np.clip(b,0,1);c=(q[...,:3]*1.12+np.array([26,16,30])*(t-al).clip(0,1)[...,None]).clip(0,255);o=np.dstack([np.where(t[...,None]>0,c/np.maximum(t[...,None],1e-3),0),t*255]).clip(0,255).astype(np.uint8);cv2.imwrite(I+n+'.png',o)
def desenho(n,f): # desenhos simples: 4x maior e reduzido
    q=np.zeros((1024,1024,4),np.float32)
    def pol(p,cor):m=np.zeros((1024,1024),np.uint8);cv2.fillPoly(m,[np.int32(np.array(p)*4)],255,cv2.LINE_AA);k=(m/255.)[...,None];q[...,:3]=q[...,:3]*(1-k)+np.array(cor[::-1],np.float32)*k;q[...,3:]=q[...,3:]*(1-k)+255*k
    f(pol);borda(n,cv2.resize(q,(256,256),interpolation=cv2.INTER_AREA))
def curva(P,n=14):
    P=np.array(P,float);o=[];m=len(P)
    for i in range(m):
        a,b,c,d=P[i-1],P[i],P[(i+1)%m],P[(i+2)%m]
        for t in np.linspace(0,1,n,endpoint=False):o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return o
def fogo(p):
    f=lambda e,dy:curva([(128+(x-128)*e,232+(y-232)*e+dy) for x,y in ((128,232),(62,206),(44,148),(72,104),(86,126),(98,64),(142,22),(146,78),(176,104),(186,82),(212,146),(196,206))]);p(f(1,0),(226,62,28));p(f(.76,-4),(255,140,34));p(f(.48,-8),(255,226,110))
def esquiva(p):
    for i,(x,c) in enumerate(((26,(150,190,120)),(84,(196,224,150)),(142,(255,246,210)))):p([(x,58),(x+34,58),(x+88,128),(x+34,198),(x,198),(x+50,128)],c)
def rugido(p):
    for r,c in ((112,(255,150,60)),(80,(255,196,90)),(48,(255,240,190))):
        a=np.linspace(-1.0,1.0,30);p([(70+math.cos(t)*r*1.35,128+math.sin(t)*r) for t in a]+[(70+math.cos(t)*(r*1.35-22),128+math.sin(t)*(r-20)) for t in a[::-1]],c)
    p([(30,92),(74,110),(74,146),(30,164)],(255,246,210))
def empurrao(p): p([(20,96),(120,96),(120,48),(214,128),(120,208),(120,160),(20,160)],(255,246,210));p([(222,54),(240,54),(240,202),(222,202)],(150,205,255))
if __name__=='__main__':
    for n,f in (('fogo',fogo),('esquiva',esquiva),('rugido',rugido),('empurrao',empurrao)):desenho(n,f)
    mp,OB=abre('gigante');de=lambda *a:[k for k,q in mp['partes'].items() if q['de'] in a];tira('rosto',OB,de('cabeca','boca'),(-.35,-1,.12));tira('cabeca',OB,de('cabeca','boca'),(.35,-1,.05));tira('punho',OB,de('maoD'),(-.45,-1,.25));tira('escudo',OB,de('anteE','maoE'),(.75,-1,.12));tira('pernas',OB,de('peD','canelaD'),(-.5,-1,.35))
    mp,OB=abre('caranguejo');tira('chefe',OB,de('corpo','olhoE','olhoD','mandE','mandD'),(.25,-1,.22));tira('peca_garra',OB,de('pincaD','dedoD'),(-1,-.55,.25));tira('peca_casco',OB,de('casco','lampada'),(.6,-1,.35));tira('peca_lampada',OB,de('lampada','casco'),(.35,-1,.12),topo=.40)
    fs=sorted(f for f in os.listdir(I));t=[]
    for f in fs:a=cv2.imread(I+f,-1).astype(np.float32);k=a[...,3:]/255;t.append((a[...,:3]*k+np.array([90,120,160])*(1-k)).astype(np.uint8))
    while len(t)%5:t.append(t[0]*0)
    cv2.imwrite('/tmp/icones.png',cv2.vconcat([cv2.hconcat(t[i:i+5]) for i in range(0,len(t),5)]));print(fs)
