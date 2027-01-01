# fotos pelo olho do Roblox: as pecas nas posicoes que o proprio jogo calculou viram um modelo com camera; a miniatura e a foto
import json,os,time,glob
CL={-1:('Part',1),-2:('Part',2),-3:('Part',0)}
def cf(n,c):return '<CoordinateFrame name="%s"><X>%s</X><Y>%s</Y><Z>%s</Z>%s</CoordinateFrame>'%(n,c[0],c[1],c[2],''.join('<R%d%d>%s</R%d%d>'%(i//3,i%3,c[3+i],i//3,i%3) for i in range(9)))
v3=lambda n,v:'<Vector3 name="%s"><X>%s</X><Y>%s</Y><Z>%s</Z></Vector3>'%(n,*v)
def cena(q):
    o=[]
    for i,(m,c,s,h,mt,rf) in enumerate(q['p']):
        b='<bool name="Anchored">true</bool>%s%s<token name="Material">%d</token><Color3uint8 name="Color3uint8">%d</Color3uint8><float name="Reflectance">%s</float>'%(cf('CFrame',c),v3('size',s),mt,0xFF000000+int(h,16),rf)
        if m>0:u=q['m'][m-1];o.append('<Item class="MeshPart" referent="P%d"><Properties>%s%s<Content name="MeshId"><url>%s</url></Content></Properties></Item>'%(i,b,v3('InitialSize',u[1:]),u[0]))
        else:o.append('<Item class="Part" referent="P%d"><Properties>%s<token name="shape">%d</token></Properties></Item>'%(i,b,CL[m][1]))
    c=q['c'];return '<roblox version="4"><Item class="Model" referent="RAIZ"><Properties><string name="Name">Cena</string></Properties><Item class="Camera" referent="CAM"><Properties><string name="Name">ThumbnailCamera</string>%s%s<float name="FieldOfView">%s</float></Properties></Item>%s</Item></roblox>'%(cf('CFrame',c),cf('Focus',[c[0]-c[5]*20,c[1]-c[8]*20,c[2]-c[11]*20,1,0,0,0,1,0,0,0,1]),q['f'],''.join(o))
def fotos(ids,R,uid,sobe,http,J,diz,API):
    if not os.path.exists(R+'fotos.txt'):return
    for f in sorted(glob.glob(R+'saida/cena_*.json')):
        nome=os.path.basename(f)[5:-5];x=cena(json.load(open(f)));p='/tmp/cena.rbxmx';open(p,'w').write(x);i=sobe('foto '+nome,p,'Model','model/x-rbxm',uid)
        if not i:continue
        for t in range(14):
            time.sleep(6);s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=700x700&format=Png'%i,chave=False);d=(J(b).get('data') or [{}])[0]
            if d.get('state')=='Completed':s,c=http('GET',d['imageUrl'],chave=False);open(R+'saida/cena_%s.png'%nome,'wb').write(c);diz('foto',nome,len(x)//1024,'KB');break
        else:diz('foto nao saiu',nome,str(d)[:200])
