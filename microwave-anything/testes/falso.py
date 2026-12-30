# junta o jogo inteiro num Roblox de mentira (com a lista oficial de propriedades) e joga algumas noites
import json,re,sys,subprocess,os
R=os.path.dirname(os.path.abspath(__file__))+'/../';A=json.load(open('/tmp/api.json'));C={c['Name']:c for c in A['Classes']}
src={f:open(R+'src/'+f).read() for f in os.listdir(R+'src')};tx='\n'.join(src.values())
use=set(re.findall(r'(?:Instance\.new|GetService|IsA|FindFirstChildOfClass|cria|N)\("(\w+)"',tx))|set(re.findall(r'N\("(\w+)"',tx))|{'Workspace','Terrain','Camera','Player','PlayerGui','DataModel','MeshPart','SurfaceAppearance','Model','ScreenGui','Folder','InputObject','ModuleScript','Part','ImageButton','TextButton','ImageLabel','TextLabel','Frame','Humanoid','Accessory','Configuration','SpawnLocation','DataStoreService','GuiService','StarterGui','ReplicatedFirst','Lighting','ContentProvider','SoundService'};use={u for u in use if u in C}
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
mapa={f[:-5]:json.load(open(R+'modelos/'+f)) for f in os.listdir(R+'modelos') if f.endswith('.json')};mapa.pop('ancoras',None);dados=dict(ancoras=json.load(open(R+'dados/ancoras.json')),mapa=mapa,ids=dict(modelos={k:i+1 for i,k in enumerate(mapa)},imagens={},sons={f[:-4]:'1' for f in os.listdir(R+'sons')}))
out='local CLASSES='+lua(cl)+'\nlocal ENUMS='+lua(en)+'\nlocal DADOS='+lua(dados)+'\n'+open(R+'testes/falso.luau').read()
for m in ('Regras','Bicho'):out+='\nMODS[%r]=function() local script=nil;\n%s\nend'%(m,src[m+'.luau'])
out+='\nMODS.Dados=function() return "DADOS" end\nlocal function SERVIDOR()\n'+src['Servidor.server.luau']+'\nend\nlocal function CLIENTE()\n'+src['Jogo.client.luau']+'\nend\nJOGA(SERVIDOR,CLIENTE)\n'
open('/tmp/tudo_m.luau','w').write(out);p=subprocess.run(['/home/claude/tools/luau','/tmp/tudo_m.luau'],capture_output=True,text=True,timeout=280);print((p.stdout+p.stderr)[-6000:])
