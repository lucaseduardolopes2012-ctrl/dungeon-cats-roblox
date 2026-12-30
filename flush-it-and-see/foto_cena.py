# fotos pelo olho do Roblox: monta a cena com as pecas ja enviadas, sobe como modelo com uma camera e pega a miniatura
import json,math,os,time,uuid
PANO=('v_varal','v_janela','v_banheira','e_boca','l_cascata','r_bandeira','p_bandeiras')
def mul(a,b):return [[sum(a[i][k]*b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def ry(g):c,s=math.cos(g),math.sin(g);return [[c,0,s],[0,1,0],[-s,0,c]]
def rx(g):c,s=math.cos(g),math.sin(g);return [[1,0,0],[0,c,-s],[0,s,c]]
def ap(r,v):return [sum(r[i][k]*v[k] for k in range(3)) for i in range(3)]
def cam(de,para):
    f=[a-b for a,b in zip(de,para)];m=math.sqrt(sum(x*x for x in f));z=[x/m for x in f];x=[z[2],0,-z[0]];m=math.sqrt(x[0]**2+x[2]**2);x=[q/m for q in x];y=[z[1]*x[2]-z[2]*x[1],z[2]*x[0]-z[0]*x[2],z[0]*x[1]-z[1]*x[0]];return [[x[i],y[i],z[i]] for i in range(3)]
def cf(n,p,r):return '<CoordinateFrame name="%s"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z>%s</CoordinateFrame>'%(n,*p,''.join('<R%d%d>%.5f</R%d%d>'%(i,j,r[i][j],i,j) for i in range(3) for j in range(3)))
v3=lambda n,v:'<Vector3 name="%s"><X>%.4f</X><Y>%.4f</Y><Z>%.4f</Z></Vector3>'%(n,*v);ct=lambda n,u:'<Content name="%s"><url>%s</url></Content>'%(n,u) if u else ''
def cena(M,MP,lug,de,para,fov):
    n=[0];o=[];por={}
    for k,q in MP.items():por.setdefault(q['de'],[]).append(k)
    def peca(k,p,r,e):
        q=MP[k];m=M.get(k)
        if not m:return
        c=[q['c'][0]*e,q['c'][2]*e,-q['c'][1]*e];s=[max(.05,q['s'][0]),max(.05,q['s'][2]),max(.05,q['s'][1])];w=ap(r,c);n[0]+=2;lz=q.get('luz')
        ex=('<token name="Material">288</token><Color3uint8 name="Color3uint8">%d</Color3uint8>'%(0xFF000000+sum(int(255*.95*(int(lz[i:i+2],16)/255)**1.6)<<(16-4*(i-1)) for i in(1,3,5))) if lz else '')+('<bool name="DoubleSided">true</bool>' if q['de'] in PANO else '')
        sa='' if lz else '<Item class="SurfaceAppearance" referent="P%d"><Properties>%s%s%s%s</Properties></Item>'%(n[0]+1,ct('ColorMap',m['c']),ct('NormalMap',m['n']),ct('RoughnessMap',m.get('r')),ct('MetalnessMap',m.get('t')))
        o.append('<Item class="MeshPart" referent="P%d"><Properties><string name="Name">%s</string><bool name="Anchored">true</bool>%s%s%s%s%s</Properties>%s</Item>'%(n[0],k,ex,cf('CFrame',[a+b for a,b in zip(p,w)],r),v3('size',[x*e for x in s]),v3('InitialSize',m['i']),ct('MeshId',m['m']),sa))
    for q in lug:
        for k in por.get(q[0],[]):peca(k,[q[1],q[2],-q[3]],ry(math.radians(q[4])),q[5])
    r=cam(de,para);c='<Item class="Camera" referent="CAM"><Properties><string name="Name">ThumbnailCamera</string>%s%s<float name="FieldOfView">%s</float></Properties></Item>'%(cf('CFrame',de,r),cf('Focus',para,[[1,0,0],[0,1,0],[0,0,1]]),fov)
    return '<roblox version="4"><Item class="Model" referent="RAIZ"><Properties><string name="Name">Cena</string></Properties>%s%s</Item></roblox>'%(c,''.join(o)),len(o)
MT=lambda k,z=.35:[[k,12,2.6,45,-16,1.35],[k+'_t',12,2.6,45,-16,1.35],[k,-15,z,56,20,1.75],[k+'_t',-15,z,56,20,1.75],[k,0,z,136,0,2.9],[k+'_t',0,z,136,0,2.9]]
FOTOS={k:dict(sala=k,de=[2.6,9.6,-8.5],para=[-.6,14,-60],fov=62,mais=MT(k,3.3 if k=='rei' else .35)) for k in('vovo','posto','esgoto','gelo','lava','espaco','rei')};FOTOS['vila']=dict(sala='casa',de=[7,16,-20],para=[-2,11,-90],fov=66);FOTOS['vila_cima']=dict(sala='casa',de=[-30,58,20],para=[2,0,-70],fov=62)
for k,f in(('vovo',(-49,14,-82)),('posto',(49,14,-84))):FOTOS[k+'_canto']=dict(sala=k,de=[14 if f[0]<0 else -14,12,-44],para=list(f),fov=64,mais=MT(k))
VAG=[]
for i in range(8):
    sd=-1 if i%2==0 else 1;y=136-(20+(i//2)*31);VAG+=[[n,sd*44,.72,y,-sd*90,1.72] for n in('casa','casa_t','alavanca','agua_c')]
    for v in range(8):VAG.append(['c_vaga',sd*(22+(v//2)*6.4),.66,y+(-9.6 if v%2==0 else 9.6),0,1])
    for v in range(5):VAG.append([('meleco','barata','ratao','pombo','peixe','sapao','pezao','lingua','narigudo','mumia','bafao','cano','coco')[(i*5+v)%13],sd*(22+(v//2)*6.4),2.32,y+(-9.6 if v%2==0 else 9.6),-sd*90,.9+.3*(v%3)])
FOTOS['vila']['mais']=VAG;FOTOS['vila_cima']['mais']=VAG;FOTOS['vila_casa']=dict(sala='casa',de=[2,11,-83],para=[-44,4,-85.5],fov=62,mais=VAG)
FOTOS['vila_uso']=dict(sala='casa',de=[3,13,-66],para=[-1,6,-100],fov=68,mais=VAG)
FOTOS['vila_treino']=dict(sala='casa',de=[2,12,-20],para=[-2,6,-60],fov=70,mais=VAG+[['d%d'%(k+1),-9+k*2.6,1.2,41,0,1.1] for k in range(8)])
def fotos(ids,R,uid,sobe,http,J,diz,API):
    if not os.path.exists(R+'fotos.txt') or not os.path.exists(R+'saida/pecas.json'):return
    M=json.load(open(R+'saida/pecas.json'));MP={}
    for f in os.listdir(R+'modelos'):
        if f.endswith('.json'):MP.update(json.load(open(R+'modelos/'+f))['partes'])
    lug=json.load(open(R+'lugares.json'))
    for nome,q in FOTOS.items():
        if q['sala'] not in open(R+'fotos.txt').read().split():continue
        if q['sala'] not in lug or not any(p.startswith(lug[q['sala']]['l'][0][0]) for p in M):continue
        x,n=cena(M,MP,lug[q['sala']]['l']+q.get('mais',[]),q['de'],q['para'],q['fov']);p=R+'saida/cena.rbxmx';open(p,'w').write(x);diz('cena',nome,n,'pecas',len(x)//1024,'KB')
        i=sobe('foto '+nome,p,'Model','model/x-rbxm',uid)
        if not i:continue
        for t in range(14):
            time.sleep(6);s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=700x700&format=Png'%i,chave=False);d=(J(b).get('data') or [{}])[0]
            if d.get('state')=='Completed':
                s,c=http('GET',d['imageUrl'],chave=False);open(R+'saida/cena_%s.png'%nome,'wb').write(c);diz('foto da cena',nome,i,len(c));break
        else:diz('foto da cena nao saiu',nome,i,str(d)[:200])
