import subprocess;subprocess.run([sys.executable,'-m','pip','install','-q','--break-system-packages','--target','/tmp/pp','numpy']);sys.path.insert(0,'/tmp/pp');import numpy as np
cod='''local m=game:GetService("InsertService"):LoadAsset(%s);local r={}
for _,p in m:GetDescendants() do if p:IsA("MeshPart") then local q={n=p.Name,mesh=p.MeshId,tex=p.TextureID,s={p.Size.X,p.Size.Y,p.Size.Z},cf={p.CFrame:GetComponents()},b={}};for _,o in m:GetDescendants() do if o:IsA("Bone") and string.sub(o.Name,1,#p.Name+1)==p.Name.."_" then table.insert(q.b,{o.Name,o.Parent.Name,{o.WorldCFrame:GetComponents()}}) end end;table.insert(r,q) end end
return r'''%140582626623843
r=luau(ids,cod,'e1')[0]
def M(c):m=np.eye(4);m[:3,3]=c[:3];m[:3,:3]=np.array(c[3:]).reshape(3,3);return m
def cf(n,m):t='XYZ';return '<CoordinateFrame name="%s">'%n+''.join('<%s>%.6f</%s>'%(t[i],m[i,3],t[i]) for i in range(3))+''.join('<R%d%d>%.6f</R%d%d>'%(i,j,m[i,j],i,j) for i in range(3) for j in range(3))+'</CoordinateFrame>'
def v3(n,s):return '<Vector3 name="%s"><X>%f</X><Y>%f</Y><Z>%f</Z></Vector3>'%(n,*s)
def Rz(a):c,s=np.cos(a),np.sin(a);m=np.eye(4);m[0,0]=c;m[0,1]=-s;m[1,0]=s;m[1,1]=c;return m
def Rx(a):c,s=np.cos(a),np.sin(a);m=np.eye(4);m[1,1]=c;m[1,2]=-s;m[2,1]=s;m[2,2]=c;return m
def T(x,y,z):m=np.eye(4);m[:3,3]=(x,y,z);return m
N=[0]
def item(c,p,f=''):N[0]+=1;return '<Item class="%s" referent="R%d"><Properties>%s</Properties>%s</Item>'%(c,N[0],p,f)
def peca(q,pos,k=1.,kb=1.,pose={}):
    P=M(q['cf']);B={b[0]:(b[1],M(b[2])) for b in q['b']};raiz=q['n']+'_raiz'
    def osso(n):
        pai,w=B[n];l=np.linalg.inv(P if n==raiz else B[pai][1])@w;l[:3,3]*=kb;l=l@pose.get(n[len(q['n'])+1:],np.eye(4))
        return item('Bone','<string name="Name">%s</string>'%n+cf('CFrame',l),''.join(osso(x) for x in B if B[x][0]==n))
    Q=P.copy();Q[:3,3]=np.array(pos)+P[:3,3]*k
    return item('MeshPart','<string name="Name">%s</string><Content name="MeshId"><url>%s</url></Content><Content name="TextureID"><url>%s</url></Content><bool name="Anchored">true</bool><bool name="HasSkinnedMesh">true</bool>'%(q['n'],q['mesh'],q['tex'])+v3('InitialSize',q['s'])+v3('size',[x*k for x in q['s']])+cf('CFrame',Q),osso(raiz))
p=[x for x in r if x['n']=='pepino'][0];c=[x for x in r if x['n']=='cortador'][0]
pose=dict(bE=Rz(1.2),bD=Rz(-1.2),col4=T(.6,0,0),col3=T(.35,0,0),col2=T(.12,0,0));pc=dict(pEF=T(0,.12,.15),pET=T(0,.0,-.15),pDF=T(0,0,-.15),pDT=T(0,.12,.15))
X=peca(p,(-4,0,0))+peca(p,(-1.4,0,0),pose=pose)+peca(p,(1.6,0,0),1.4,1.4,pose)+peca(p,(5,0,0),1.4,1.)+peca(c,(-3,0,2.5))+peca(c,(-1,0,2.5),pose=pc)
cam=T(.6,2.2,11)@Rx(-.10)
x='<roblox version="4">'+item('Model','<string name="Name">ensaio</string>',X+item('Camera','<string name="Name">ThumbnailCamera</string>'+cf('CFrame',cam)+'<float name="FieldOfView">50</float>'))+'</roblox>'
open(R+'saida/e1.rbxmx','w').write(x);a=sobe('ensaio cena',R+'saida/e1.rbxmx','Model','model/x-rbxm',uid)
if a:
    for i in range(14):
        time.sleep(6);s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=768x432&format=Png'%a,chave=False);u=(J(b).get('data') or [{}])[0]
        if i in(0,13):diz('foto',s,b[:300])
        if u.get('state')=='Completed':
            s,c_=http('GET',u['imageUrl'],chave=False);open(R+'saida/e1.png','wb').write(c_);diz('foto ok',len(c_));break
