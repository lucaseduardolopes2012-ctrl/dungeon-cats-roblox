import subprocess;subprocess.run([sys.executable,'-m','pip','install','-q','--break-system-packages','--target','/tmp/pp','numpy']);sys.path.insert(0,'/tmp/pp');import numpy as np
S=4.;cod='''local IS=game:GetService("InsertService");local C=require(game:GetService("ReplicatedStorage").Comum);local r={}
for nome,id in C.D.ids.modelos do if C.USA[nome] then local ok,m=pcall(IS.LoadAsset,IS,id);if ok then local q={};r[nome]=q
for _,p in m:GetDescendants() do if p:IsA("MeshPart") then local k=string.gsub(string.gsub(p.Name,"_Node.*$",""),"%.%d+$","");local e={p.MeshId,p.TextureID,{p.Size.X,p.Size.Y,p.Size.Z},p.HasSkinnedMesh};if p.HasSkinnedMesh then local B={};for _,o in m:GetDescendants() do if o:IsA("Bone") and string.sub(o.Name,1,#k+1)==k.."_" then B[string.sub(o.Name,#k+2)]={p.CFrame:ToObjectSpace(o.WorldCFrame):GetComponents()} end end;e[5]=B end;q[k]=e;local pk=string.gsub(p.Parent.Name,"_Node.*$","");if not q[pk] then q[pk]=e end end end;m:Destroy() end end end
return r'''
r=luau(ids,cod,'e2')[0]
def M(c):m=np.eye(4);m[:3,3]=c[:3];m[:3,:3]=np.array(c[3:]).reshape(3,3);return m
def cf(n,m):t='XYZ';return '<CoordinateFrame name="%s">'%n+''.join('<%s>%.5f</%s>'%(t[i],m[i,3],t[i]) for i in range(3))+''.join('<R%d%d>%.5f</R%d%d>'%(i,j,m[i,j],i,j) for i in range(3) for j in range(3))+'</CoordinateFrame>'
v3=lambda n,s:'<Vector3 name="%s"><X>%f</X><Y>%f</Y><Z>%f</Z></Vector3>'%(n,*s)
N=[0]
def item(c,p,f=''):N[0]+=1;return '<Item class="%s" referent="R%d"><Properties>%s</Properties>%s</Item>'%(c,N[0],p,f)
fl=lambda s:[float(x) for x in s.split(',')];cen={};at=None
for l in open(R+'ensaio/cena.txt',errors='ignore'):
    p=l.split()
    if l.startswith('QD '):at=dict(fov=float(p[2]),cam=fl(p[3]),pc=[]);cen[p[1]]=at
    elif l.startswith('PC '):at['pc'].append(p[1:]+[{}])
    elif l.startswith('BO '):at['pc'][-1][-1][p[1]]=fl(p[2])
for nome,q in cen.items():
    X=[];falta=0
    for p in q['pc']:
        k,n,tx,sz,c,tr,co=p[:7];sz=fl(sz);cor=[int(255*min(1,x)) for x in fl(co)];base='<string name="Name">%s</string><bool name="Anchored">true</bool><float name="Transparency">%s</float><Color3uint8 name="Color3uint8">%d</Color3uint8>'%(n,tr,(255<<24)|(cor[0]<<16)|(cor[1]<<8)|cor[2])+cf('CFrame',M(fl(c)))+v3('size',sz)
        if k=='MeshPart':
            g=tx.split(':')[1] if tx.startswith('G:') else None;iv=tx[2:] if tx.startswith('I:v_') else None;g=('g_bigode' if iv.startswith('v_big') else 'g_sombra') if iv else g;e=(r.get(g) or {}).get(n) if g else next((v[n] for v in r.values() if n in v),None)
            if not e:falta+=1;continue
            f=''
            if e[3] and p[-1]:
                B={a:M(b) for a,b in p[-1].items()};Q={a:M(b) for a,b in e[4].items()};R0=B['raiz'].copy();R0[:3,:3]=Q['raiz'][:3,:3];f=item('Bone','<string name="Name">%s_raiz</string>'%n+cf('CFrame',R0),''.join(item('Bone','<string name="Name">%s_%s</string>'%(n,a)+cf('CFrame',np.linalg.inv(R0)@(lambda w:np.block([[w[:3,:3]@Q[a][:3,:3],w[:3,3:]],[np.array([[0,0,0,1.]])]]))(b))) for a,b in B.items() if a!='raiz'))
            X.append(item('MeshPart',base+'<Content name="MeshId"><url>%s</url></Content><Content name="TextureID"><url>%s</url></Content>'%(e[0],('rbxassetid://%s'%ids['imagens'][iv] if iv else e[1]) if g else '')+v3('InitialSize',e[2])+('<bool name="HasSkinnedMesh">true</bool>' if e[3] else ''),f))
        else:X.append(item('Part',base+'<token name="shape">%d</token><token name="Material">%d</token>'%({'Ball':0,'Cylinder':2}.get(p[7],1),288 if p[2]=='neon' else 272)))
    x='<roblox version="4">'+item('Model','<string name="Name">%s</string>'%nome,''.join(X)+item('Camera','<string name="Name">ThumbnailCamera</string>'+cf('CFrame',M(q['cam']))+'<float name="FieldOfView">%f</float>'%q['fov']))+'</roblox>'
    open('/tmp/x.rbxmx','w').write(x);diz(nome,len(X),'pecas, faltou',falta,len(x)//1024,'KB');a=sobe('ensaio '+nome,'/tmp/x.rbxmx','Model','model/x-rbxm',uid)
    for i in range(16 if a else 0):
        time.sleep(6);s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=768x432&format=Png'%a,chave=False);u=(J(b).get('data') or [{}])[0]
        if u.get('state')=='Completed':
            s,c_=http('GET',u['imageUrl'],chave=False);open(R+'saida/rbx_%s.png'%nome,'wb').write(c_);diz('foto ok',nome,len(c_));break
# livro novo 1798364528
