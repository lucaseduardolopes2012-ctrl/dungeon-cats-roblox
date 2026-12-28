#!/usr/bin/env python3
# Roda no GitHub: sobe modelos/imagens/sons que mudaram, monta o jogo, publica no Roblox e testa no servidor deles.
# A chave vem do segredo ROBLOX_KEY e nunca é impressa.
import os,sys,json,hashlib,time,urllib.request,urllib.error,uuid,html,re
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/';K=os.environ.get('ROBLOX_KEY','').strip();SECO='--seco' in sys.argv;API='https://apis.roblox.com';os.makedirs(R+'saida',exist_ok=True);REL=[]
def diz(*a):s=' '.join(str(x) for x in a);s=s.replace(K,'***') if K else s;print(s,flush=True);REL.append(s)
def http(m,u,dados=None,cab=None,chave=True,t=180,vezes=5):
    for i in range(vezes):
        h=dict(cab or {});
        if chave:h['x-api-key']=K
        try:
            with urllib.request.urlopen(urllib.request.Request(u,data=dados,headers=h,method=m),timeout=t) as r:return r.status,r.read()
        except urllib.error.HTTPError as e:
            b=e.read()
            if e.code in (429,500,502,503,504) and i<vezes-1:time.sleep(4*(i+1));continue
            return e.code,b
        except Exception as e:
            if i==vezes-1:return 0,str(e).encode()
            time.sleep(4*(i+1))
def J(b):
    try:return json.loads(b)
    except Exception:return {}
def sha(p):return hashlib.sha256(open(p,'rb').read()).hexdigest()[:16]
def grava(ids):json.dump(ids,open(R+'ids.json','w'),indent=1,sort_keys=True)
def sobe(nome,arq,tipo,ct,uid):
    for v in range(3 if tipo=='Model' else 1):
        r=sobe1(nome,arq,tipo,ct,uid)
        if r:return r
        time.sleep(5)
def sobe1(nome,arq,tipo,ct,uid):
    lim=uuid.uuid4().hex;req=json.dumps(dict(assetType=tipo,displayName=('DC '+nome)[:50],description='Meowgeon',creationContext=dict(creator=dict(userId=str(uid)))))
    c=b''.join([b'--',lim.encode(),b'\r\nContent-Disposition: form-data; name="request"\r\n\r\n',req.encode(),b'\r\n--',lim.encode(),b'\r\nContent-Disposition: form-data; name="fileContent"; filename="',os.path.basename(arq).encode(),b'"\r\nContent-Type: ',ct.encode(),b'\r\n\r\n',open(arq,'rb').read(),b'\r\n--',lim.encode(),b'--\r\n'])
    s,b=http('POST',API+'/assets/v1/assets',c,{'Content-Type':'multipart/form-data; boundary='+lim},t=300)
    if s!=200:diz('  ERRO subir',nome,s,b[:300]);return None
    op=J(b);p=op.get('path','')
    for i in range(90):
        if op.get('done'):break
        time.sleep(2 if i<20 else 4);s,b=http('GET',API+'/assets/v1/'+p);op=J(b)
    r=op.get('response') or {}
    if not r.get('assetId'):diz('  ERRO processar',nome,json.dumps(op)[:400]);return None
    diz('  ok',nome,r['assetId'],(r.get('moderationResult') or {}).get('moderationState',''));return int(r['assetId'])
HORA='14:10:00';LATI=45 # de onde vem o sol: esquerda, alto, da frente
def monta(ids): # arquivo do jogo em xml
    n=[0]
    def it(cl,props,f=''):n[0]+=1;return '<Item class="%s" referent="R%d"><Properties>%s</Properties>%s</Item>'%(cl,n[0],props,f)
    st=lambda k,v:'<string name="%s">%s</string>'%(k,html.escape(v));bo=lambda k,v:'<bool name="%s">%s</bool>'%(k,'true' if v else 'false');fl=lambda k,v:'<float name="%s">%s</float>'%(k,v);tk=lambda k,v:'<token name="%s">%d</token>'%(k,v)
    def co(k,h):r=[int(h[i:i+2],16)/255 for i in (1,3,5)];return '<Color3 name="%s"><R>%f</R><G>%f</G><B>%f</B></Color3>'%(k,*r)
    src=lambda f:'<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>'%open(R+'src/'+f).read().replace(']]>',']] >')
    mapa=json.load(open(R+'modelos/mapa.json'));USA=set(re.findall(r'(\w+)=1',re.search(r'M\.USA=\{(.*?)\}',open(R+'src/Comum.luau').read()).group(1)));cheio=mapa;mapa={k:v for k,v in mapa.items() if k in USA};sala=json.load(open(R+'fonte/sala.json'));sala.pop('miudo',None);livro=json.load(open(R+'fonte/livro.json'))
    dj=json.dumps(dict(vivas={os.path.splitext(f)[0]:1 for f in os.listdir(R+'imagens')},mapa=mapa,sala=sala,livro=livro,ids=dict(modelos=ids['modelos'],imagens={k:str(v) for k,v in ids['imagens'].items()},sons={k:str(v) for k,v in ids['sons'].items()})),separators=(',',':'));assert ']==]' not in dj
    dados='<ProtectedString name="Source"><![CDATA[return [==[%s]==]]]></ProtectedString>'%dj
    ce=ids['imagens'].get('ceu');L=(it('Sky',st('Name','Ceu')+bo('CelestialBodiesShown',False)+'<int name="StarCount">0</int>'+''.join('<Content name="Skybox%s"><url>rbxassetid://%s</url></Content>'%(k,ce) for k in ('Bk','Dn','Ft','Lf','Rt','Up'))) if ce else '')+it('ColorCorrectionEffect',st('Name','Cor')+fl('Saturation',0)+fl('Contrast',0)+fl('Brightness',0))+it('BloomEffect',st('Name','Brilho')+fl('Intensity',.45)+fl('Size',30)+fl('Threshold',.92))
    x='<roblox version="4">'+it('Workspace',st('Name','Workspace')+bo('StreamingEnabled',False)+fl('Gravity',196.2))+it('Lighting',st('Name','Lighting')+tk('Technology',4)+tk('LightingStyle',0)+bo('PrioritizeLightingQuality',True)+bo('GlobalShadows',True)+fl('ShadowSoftness',.3)+fl('Brightness',1.7)+fl('ExposureCompensation',0)+fl('EnvironmentDiffuseScale',0)+fl('EnvironmentSpecularScale',0)+fl('GeographicLatitude',LATI)+st('TimeOfDay',HORA)+co('Ambient','#b4b4c4')+co('OutdoorAmbient','#b4b4c4')+co('ColorShift_Top','#2a1c08'),L)
    x+=it('Players',st('Name','Players')+bo('CharacterAutoLoads',False)+'<int name="MaxPlayers">16</int>')+it('ReplicatedStorage',st('Name','ReplicatedStorage'),it('ModuleScript',st('Name','Dados')+dados)+''.join(it('ModuleScript',st('Name',n)+src(n+'.luau')) for n in ('Comum','Tabelas','Regras','Mente','Amigos','Vis','Golpes','Tela','Livro','Cine','Filhotes','Praca','Fuga','Escolha','Tutor')))
    x+=it('ServerScriptService',st('Name','ServerScriptService'),it('Script',st('Name','Servidor')+src('Servidor.server.luau')))+it('ServerStorage',st('Name','ServerStorage'),it('ModuleScript',st('Name','Ensaio')+'<ProtectedString name="Source"><![CDATA[return function()\n%s\nend]]></ProtectedString>'%open(R+'src/Servidor.server.luau').read()))+it('ReplicatedFirst',st('Name','ReplicatedFirst'),it('LocalScript',st('Name','Abertura')+src('Abertura.client.luau')))
    x+=it('StarterPlayer',st('Name','StarterPlayer')+bo('EnableMouseLockOption',False),it('StarterPlayerScripts',st('Name','StarterPlayerScripts'),it('LocalScript',st('Name','PlayerScriptsLoader')+'<ProtectedString name="Source"><![CDATA[-- o jogo tem controles e camera proprios]]></ProtectedString>')+it('LocalScript',st('Name','Jogo')+src('Jogo.client.luau'))))+'</roblox>'
    open(R+'saida/jogo.rbxlx','w').write(x);return x.encode()
def luau(ids,cod,rot,t=280):
    u='%s/cloud/v2/universes/%s/places/%s/luau-execution-session-tasks'%(API,ids['universo'],ids['lugar']);s,b=http('POST',u,json.dumps(dict(script=cod,timeout='%ds'%t)).encode(),{'Content-Type':'application/json'});o=J(b)
    if s!=200:diz('  teste',rot,'nao abriu',s,b[:300]);return None
    p=o['path']
    for i in range(100):
        time.sleep(3);s,b=http('GET',API+'/cloud/v2/'+p);o=J(b)
        if o.get('state') in ('COMPLETE','FAILED','CANCELLED'):break
    s,b=http('GET',API+'/cloud/v2/'+p+'/logs?maxPageSize=200');lg=[]
    for l in J(b).get('luauExecutionSessionTaskLogs',[]):lg+=l.get('messages',[])
    r=(o.get('output') or {}).get('results');open(R+'saida/%s.json'%rot,'w').write(json.dumps(dict(estado=o.get('state'),erro=o.get('error'),saida=r,log=lg),indent=1,ensure_ascii=False));diz('  teste',rot,o.get('state'),json.dumps(o.get('error'))[:300] if o.get('error') else '');return r
def fotos(ids):
    for n,i in ids['modelos'].items(): # fotinho que o proprio Roblox tira de cada modelo
        s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=420x420&format=Png'%i,chave=False);u=(J(b).get('data') or [{}])[0]
        if u.get('imageUrl'):
            s,c=http('GET',u['imageUrl'],chave=False)
            if s==200:open(R+'saida/foto_%s.png'%n,'wb').write(c)
def loja(ids,uid): # capas (na ordem) e icone da pagina do jogo
    if not os.path.isdir(R+'loja'):return
    L=ids.setdefault('loja',{});fs=sorted(f for f in os.listdir(R+'loja') if f.endswith(('.png','.jpg')));u='%s/assets/v1/assets/%s'%(API,ids['lugar'])
    for f in fs:
        h=sha(R+'loja/'+f)
        if L.get(f,{}).get('sha')==h:continue
        i=sobe('loja '+f[:-4],R+'loja/'+f,'Image','image/png' if f.endswith('png') else 'image/jpeg',uid)
        if i:L[f]=dict(sha=h,id=i);grava(ids)
    for f in [k for k in L if k not in fs and k[0]!='_']:L.pop(f)
    cap=[f for f in fs if f.startswith('capa') and f in L]
    for masc,q in (('icon','assets/%d'%L['icone.png']['id'] if 'icone.png' in L else None),('previews',[dict(asset='assets/%d'%L[f]['id'],altText='Meowgeon') for f in cap])):
        if not q or L.get('_'+masc)==q:continue
        lim=uuid.uuid4().hex;c=('--%s\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n%s\r\n--%s--\r\n'%(lim,json.dumps({'assetId':str(ids['lugar']),masc:q}),lim)).encode();op={}
        for v in range(4):
            s,b=http('PATCH',u+'?updateMask='+masc,c,{'Content-Type':'multipart/form-data; boundary='+lim});op=J(b)
            for _ in range(20):
                if s!=200 or op.get('done') or not op.get('path'):break
                time.sleep(3);_s,b=http('GET',API+'/assets/v1/'+op['path']);op=J(b)
            if s==200 and op.get('done') and not op.get('error'):L['_'+masc]=q;grava(ids);break
            time.sleep(20)
        diz('pagina do jogo,',masc,s,json.dumps(op)[:500])
    s,b=http('GET',u+'?readMask=previews,icon');diz('na pagina agora:',s,b[:900])
def main():
    try:ids=json.load(open(R+'ids.json'))
    except Exception:ids={}
    for k in ('modelos','imagens','sons','sha'):ids.setdefault(k,{})
    if SECO:
        ids['modelos']={k:1 for k in json.load(open(R+'modelos/mapa.json'))};print(len(monta(ids)),'bytes');return 0
    if not K:diz('FALTA A CHAVE: crie o segredo ROBLOX_KEY neste repositorio.');return 1
    s,b=http('POST',API+'/api-keys/v1/introspect',json.dumps(dict(apiKey=K)).encode(),{'Content-Type':'application/json'},chave=False);k=J(b);uid=k.get('authorizedUserId');diz('chave:',s,'nome='+str(k.get('name')),'ativa' if k.get('enabled') else k.get('enabled'),'vencida' if k.get('expired') else '','permissoes',[ (x.get('name'),x.get('operations')) for x in k.get('scopes',[])])
    if not uid:diz('A chave nao foi aceita',b[:200]);return 1
    if os.path.isdir(R+'ensaio'): # experiencias: roda ensaio/*.py uma vez cada
        for f in sorted(os.listdir(R+'ensaio')):
            if f.endswith('.py') and ids['sha'].get('ensaio/'+f)!=sha(R+'ensaio/'+f):
                ids['sha']['ensaio/'+f]=sha(R+'ensaio/'+f);grava(ids)
                try:exec(open(R+'ensaio/'+f).read(),dict(globals(),ids=ids,uid=uid))
                except Exception as e:diz('ensaio',f,'falhou',repr(e)[:500])
        if '[so ensaio]' in os.popen('git log -2 --format=%s').read():return 0
    falta=0
    for pasta,gr,tipo,cts in (('modelos','modelos','Model',{'.glb':'model/gltf-binary'}),('imagens','imagens','Image',{'.png':'image/png','.jpg':'image/jpeg'}),('sons','sons','Audio',{'.ogg':'audio/ogg'})):
        if not os.path.isdir(R+pasta):continue
        for f in sorted(os.listdir(R+pasta)):
            n,e=os.path.splitext(f)
            if e not in cts:continue
            h=sha(R+pasta+'/'+f)
            if ids['sha'].get(pasta+'/'+f)==h and n in ids[gr]:continue
            a=sobe(n,R+pasta+'/'+f,tipo,cts[e],uid)
            if a:ids[gr][n]=a;ids['sha'][pasta+'/'+f]=h;grava(ids)
            elif gr!='sons':falta+=1
            else:diz('sons recusados, pulo o resto');break
    if falta:diz('faltaram',falta,'arquivos')
    if 'livro3d' not in ids['modelos'] or 'g_caramelo' not in ids['modelos']:diz('SEM O LIVRO: nao publiquei, fica a versao anterior');return 0
    if not ids.get('universo'):
        s,b=http('POST',API+'/universes/v1/universes/create',json.dumps(dict(templatePlaceId=95206881,isPublish=False)).encode(),{'Content-Type':'application/json'});o=J(b);diz('criar jogo:',s,b[:300] if s!=200 else '')
        if not o.get('universeId'):fotos(ids);diz('FALTA PERMISSAO na chave para criar o jogo');return 1
        ids['universo'],ids['lugar']=o['universeId'],o['rootPlaceId'];grava(ids);diz('jogo novo',ids['universo'],ids['lugar'])
    if ids.get('vagas')!=16:
        s,b=http('PATCH','%s/cloud/v2/universes/%s/places/%s?updateMask=serverSize'%(API,ids['universo'],ids['lugar']),json.dumps(dict(serverSize=16)).encode(),{'Content-Type':'application/json'});diz('tamanho do servidor:',s,b[:400])
        if s==200 and J(b).get('serverSize')==16:ids['vagas']=16;grava(ids)
    if ids.get('nome')!='Meowgeon':
        s,b=http('PATCH','%s/cloud/v2/universes/%s/places/%s?updateMask=displayName,description,serverSize'%(API,ids['universo'],ids['lugar']),json.dumps(dict(displayName='Meowgeon',description='Gatos contra os inimigos dos gatos. Jogue com até 4 amigos!',serverSize=16)).encode(),{'Content-Type':'application/json'});diz('nome:',s)
        diz('nome do jogo:',s,b[:200] if s!=200 else 'Meowgeon')
        if s==200:ids['nome']='Meowgeon';grava(ids)
    if ids['sons']: # som so toca se o jogo tiver licenca para usar
        L=sorted(ids['sons'].values());foi=0
        for k in range(0,len(L),20):
            s,b=http('PATCH',API+'/asset-permissions-api/v1/assets/permissions',json.dumps(dict(subjectType='Universe',subjectId=str(ids['universo']),action='Use',requests=[dict(assetId=i) for i in L[k:k+20]])).encode(),{'Content-Type':'application/json-patch+json'},vezes=3)
            foi+=len(J(b).get('successAssetIds') or []);diz('licenca dos sons:',s,b[:400])
            if s==403:break
        diz('sons liberados:',foi,'de',len(L))
    x=monta(ids);s,b=http('POST','%s/universes/v1/%s/places/%s/versions?versionType=Published'%(API,ids['universo'],ids['lugar']),x,{'Content-Type':'application/xml'},t=300);diz('publicar:',s,b[:300]);pub=s==200
    if pub and '--rapido' not in sys.argv:luau(ids,open(R+'ferr/teste.luau').read(),'teste')
    try:loja(ids,uid)
    except Exception as e:diz('loja falhou',str(e)[:200])
    fotos(ids)
    s,b=http('GET','%s/asset-delivery-api/v1/assetId/%s'%(API,ids['modelos'].get('g_caramelo',0)));u=J(b).get('location')
    if u:
        s,c=http('GET',u,chave=False)
        if s==200:open(R+'saida/g_caramelo.rbxm','wb').write(c)
    diz('LINK https://www.roblox.com/games/%s'%ids['lugar']);return 0 if pub else 1
r=1
try:r=main()
finally:
    if not SECO:open(R+'saida/relatorio.txt','w').write('\n'.join(REL)+'\n')
sys.exit(r)
