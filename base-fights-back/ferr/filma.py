# filma as poses de verdade (as mesmas do jogo) com os modelos gravados. uso: filma.py saida.png nome1 nome2 ...
import sys,json,bpy,cena,math,numpy as np,os
from mathutils import Matrix
O=os.path.abspath(os.path.dirname(__file__)+'/..')+'/modelos/'
CV=np.array([[1,0,0,0],[0,0,1,0],[0,-1,0,0],[0,0,0,1.]]) # blender -> jogo
def R3(x,y,z):
    c,s=math.cos,math.sin;X=np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]]);Y=np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]]);Z=np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]]);return Y@X@Z
def m4(p,r=None):
    M=np.eye(4);M[:3,3]=p
    if r is not None:M[:3,:3]=r
    return M
PG=dict(torso='quadril',cabeca='torso',boca='cabeca',bracoE='torso',anteE='bracoE',maoE='anteE',bracoD='torso',anteD='bracoD',maoD='anteD',coxaE='quadril',canelaE='coxaE',peE='canelaE',coxaD='quadril',canelaD='coxaD',peD='canelaD')
PC=dict(mandE='corpo',olhoE='corpo',mandD='corpo',olhoD='corpo',casco='corpo',lampada='casco',gbracoD='corpo',ganteD='gbracoD',pincaD='ganteD',dedoD='pincaD',gbracoE='corpo',ganteE='gbracoE',pincaE='ganteE',dedoE='pincaE')
for s in 'ED':
    for k in '123':PC['coxa'+s+k]='corpo';PC['pata'+s+k]='coxa'+s+k
def poe(OB,mp,PAI,raiz,J,base=np.eye(4),pre=''):
    pv={k:np.array([v[0],v[2],-v[1]]) for k,v in mp['juntas'].items()};C={}
    def f(n):
        if n in C:return C[n]
        r=J.get(n,[0,0,0])
        if n==raiz:q=J['raiz'];C[n]=base@m4(pv[n]+np.array(q[:3]),R3(*q[3:]))@m4([0,0,0],R3(*r))
        else:C[n]=f(PAI[n])@m4(pv[n]-pv[PAI[n]],R3(*r))
        return C[n]
    for k,q in mp['partes'].items():
        M=f(q['de'])@m4(-pv[q['de']]);OB[pre+k].matrix_world=Matrix((np.linalg.inv(CV)@M@CV).tolist())
if __name__=='__main__':
    S={}
    for l in open('/tmp/poses.jsonl'):d=json.loads(l);S[d['n']]=d['J']
    q=sys.argv[2:];mod='gigante' if q[0][0]=='g' else 'caranguejo';bpy.ops.wm.open_mainfile(filepath=f'/tmp/{mod}.blend');mp=json.load(open(O+mod+'.json'));OB={o.name:o for o in bpy.data.objects};cena.estudio();import cv2;I=[]
    for n in q:
        poe(OB,mp,PG if mod[0]=='g' else PC,'quadril' if mod[0]=='g' else 'corpo',S[n]);bpy.context.view_layer.update()
        cena.foto('/tmp/_f.png',(-15,-24,9),(0,-1.5,6),36,w=400,h=400,am=8);im=cv2.imread('/tmp/_f.png');cv2.putText(im,n,(8,24),0,.7,(255,255,255),2);I.append(im)
    k=4;while_=(-len(I))%k;I+=[I[0]*0]*while_;cv2.imwrite(sys.argv[1],cv2.vconcat([cv2.hconcat(I[i:i+k]) for i in range(0,len(I),k)]))
