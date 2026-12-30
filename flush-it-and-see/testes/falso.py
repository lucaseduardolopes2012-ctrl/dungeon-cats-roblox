# junta o jogo inteiro num Roblox de mentira (com a lista oficial de propriedades) e joga algumas noites
import json,re,sys,subprocess,os
R=os.path.dirname(os.path.abspath(__file__))+'/../';A=json.load(open('/tmp/api.json'));C={c['Name']:c for c in A['Classes']}
src={f:open(R+'src/'+f).read() for f in os.listdir(R+'src')};tx='\n'.join(src.values())
use=set(re.findall(r'(?:Instance\.new|GetService|IsA|FindFirstChildOfClass|cria|N)\("(\w+)"',tx))|set(re.findall(r'N\("(\w+)"',tx))|{'Workspace','Terrain','Camera','Player','PlayerGui','DataModel','MeshPart','SurfaceAppearance','Model','ScreenGui','Folder','InputObject','ModuleScript','Part','ImageButton','TextButton','ImageLabel','TextLabel','Frame','Humanoid','Highlight','SpecialMesh','InsertService','HttpService','TweenService','Debris','UserInputService','RunService','Players','ReplicatedStorage','ParticleEmitter','PointLight','Attachment','Sound','Configuration','SpawnLocation','AnimationTrack','Animation','Animator','Atmosphere','LocalizationService','Highlight','SurfaceGui','BillboardGui','UIGradient','UITextSizeConstraint','UIListLayout','UIScale','UICorner','UIStroke','Texture','IntValue','StringValue','WeldConstraint','DataStoreService','GuiService','StarterGui','ReplicatedFirst','Lighting','ContentProvider','SoundService'};use={u for u in use if u in C}
def cad(n):
    o=[]
    while n in C:o.append(n);n=C[n]['Superclass']
    return o
def lua(v):
    if isinstance(v,dict):return '{'+','.join('[%s]=%s'%(json.dumps(k),lua(x)) for k,x in v.items())+'}'
    if isinstance(v,(list,tuple)):return '{'+','.join(lua(x) for x in v)+'}'
    return json.dumps(v)
cl={}
for n in use:
    m={}
    for k in cad(n)[::-1]:
        for q in C[k]['Members']:
            t=q['MemberType'];tg=q.get('Tags',[]) or []
            if t=='Property':se=q.get('Security');m[q['Name']]=['p',q['ValueType']['Category'],q['ValueType']['Name'],'ReadOnly' in tg or (isinstance(se,dict) and se.get('Write')!='None')]
            else:m[q['Name']]=[{'Function':'f','Event':'e','Callback':'c'}.get(t,'x')]
    cl[n]=dict(m=m,s=cad(n))
en={e['Name']:{i['Name']:i['Value'] for i in e['Items']} for e in A['Enums'] if e['Name'] in set(re.findall(r'Enum\.(\w+)',tx))}
mapa={f[:-5]:json.load(open(R+'modelos/'+f)) for f in os.listdir(R+'modelos') if f.endswith('.json')};dados=dict(lug=json.load(open(R+'lugares.json')),mapa=mapa,ids=dict(modelos={k:i+1 for i,k in enumerate(mapa)},imagens={f[:-4]:f[:-4] for f in os.listdir(R+'imagens')},sons={f[:-4]:'1' for f in os.listdir(R+'sons')}))
out='local TELAS='+('nil' if 'tela' not in sys.argv else '{a=8,b=22,c=31,d=33,e=34.5,f=36,g=37.5}')+'\nlocal MINUTOS=%s;local FORCA=%s;local function BATE() end\nlocal CLASSES='%(sys.argv[1] if len(sys.argv)>1 else '6','true' if 'forca' in sys.argv else 'false')+lua(cl)+'\nlocal ENUMS='+lua(en)+'\nlocal DADOS='+lua(dados)+'\n'+open(R+'testes/falso.luau').read()
for m in ('Regras',):out+='\nMODS[%r]=function() local script=nil;\n%s\nend'%(m,src[m+'.luau'])
out+='\nMODS.Dados=function() return "DADOS" end\nlocal function SERVIDOR()\n'+src['Servidor.server.luau']+'\nend\nlocal function CLIENTE()\n'+src['Jogo.client.luau']+'\nend\nJOGA(SERVIDOR,CLIENTE)\n'
open('/tmp/tudo_d.luau','w').write(out);p=subprocess.run(['/home/claude/tools/luau','/tmp/tudo_d.luau'],capture_output=True,text=True,timeout=560);T=p.stdout+p.stderr;G=[l for l in T.split('\n') if l.startswith('GUI ')];open('/tmp/gui.txt','w').write('\n'.join(G));print('\n'.join(l for l in T.split('\n') if not l.startswith('GUI '))[-6000:])
