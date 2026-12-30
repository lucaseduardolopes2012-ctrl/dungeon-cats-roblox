#!/usr/bin/env python3
# Microwave a God: roda no GitHub. Sobe o que mudou, monta o jogo, publica (privado) e testa no servidor do Roblox.
# A chave vem do segredo do repositório e nunca é impressa. Este robô só mexe neste jogo, nunca no Meowgeon.
import os,sys,json,hashlib,time,urllib.request,urllib.error,uuid,html
R=os.path.dirname(os.path.abspath(__file__))+'/';K=os.environ.get('ROBLOX_KEY','').strip();SECO='--seco' in sys.argv;API='https://apis.roblox.com';os.makedirs(R+'saida',exist_ok=True);REL=[];NOME='Microwave a God'
def diz(*a):s=' '.join(str(x) for x in a);s=s.replace(K,'***') if K else s;print(s,flush=True);REL.append(s)
def http(m,u,dados=None,cab=None,chave=True,t=180,vezes=5):
    for i in range(vezes):
        h=dict(cab or {})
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
        lim=uuid.uuid4().hex;req=json.dumps(dict(assetType=tipo,displayName=('MWG '+nome)[:50],description=NOME,creationContext=dict(creator=dict(userId=str(uid)))))
        c=b''.join([b'--',lim.encode(),b'\r\nContent-Disposition: form-data; name="request"\r\n\r\n',req.encode(),b'\r\n--',lim.encode(),b'\r\nContent-Disposition: form-data; name="fileContent"; filename="',os.path.basename(arq).encode(),b'"\r\nContent-Type: ',ct.encode(),b'\r\n\r\n',open(arq,'rb').read(),b'\r\n--',lim.encode(),b'--\r\n'])
        s,b=http('POST',API+'/assets/v1/assets',c,{'Content-Type':'multipart/form-data; boundary='+lim},t=300)
        if s!=200:diz('  ERRO subir',nome,s,b[:300]);time.sleep(5);continue
        op=J(b);p=op.get('path','')
        for i in range(90):
            if op.get('done'):break
            time.sleep(2 if i<20 else 4);s,b=http('GET',API+'/assets/v1/'+p);op=J(b)
        r=op.get('response') or {}
        if r.get('assetId'):diz('  ok',nome,r['assetId'],(r.get('moderationResult') or {}).get('moderationState',''));return int(r['assetId'])
        diz('  ERRO processar',nome,json.dumps(op)[:400]);time.sleep(5)
def monta(ids):
    n=[0]
    def it(cl,props,f=''):n[0]+=1;return '<Item class="%s" referent="R%d"><Properties>%s</Properties>%s</Item>'%(cl,n[0],props,f)
    st=lambda k,v:'<string name="%s">%s</string>'%(k,html.escape(v));bo=lambda k,v:'<bool name="%s">%s</bool>'%(k,'true' if v else 'false');fl=lambda k,v:'<float name="%s">%s</float>'%(k,v);tk=lambda k,v:'<token name="%s">%d</token>'%(k,v)
    def co(k,h):r=[int(h[i:i+2],16)/255 for i in (1,3,5)];return '<Color3 name="%s"><R>%f</R><G>%f</G><B>%f</B></Color3>'%(k,*r)
    cod=lambda s:'<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>'%s.replace(']]>',']] >');src=lambda f:cod(open(R+'src/'+f).read());dj=json.dumps(dict(sons={k:str(v) for k,v in ids['sons'].items()}),separators=(',',':'))
    L=it('Atmosphere',st('Name','Ar')+fl('Density',.25)+fl('Offset',.2)+co('Color','#cfe6ff')+co('Decay','#ffd9a8')+fl('Glare',.2)+fl('Haze',1))+it('BloomEffect',st('Name','Brilho')+fl('Intensity',.5)+fl('Size',26)+fl('Threshold',1.2))+it('ColorCorrectionEffect',st('Name','Cor')+fl('Saturation',.22)+fl('Contrast',.08)+fl('Brightness',.02))
    x='<roblox version="4">'+it('Workspace',st('Name','Workspace')+bo('StreamingEnabled',False)+fl('Gravity',196.2)+fl('FallenPartsDestroyHeight',-120))+it('Lighting',st('Name','Lighting')+tk('Technology',4)+bo('GlobalShadows',True)+fl('ShadowSoftness',.3)+fl('Brightness',2.6)+fl('GeographicLatitude',28)+st('TimeOfDay','13:20:00')+co('Ambient','#8a86a8')+co('OutdoorAmbient','#9a98b8'),L)
    x+=it('Players',st('Name','Players')+bo('CharacterAutoLoads',False)+'<int name="MaxPlayers">8</int>')+it('ReplicatedStorage',st('Name','ReplicatedStorage'),it('ModuleScript',st('Name','Dados')+cod('return [=[%s]=]'%dj))+it('ModuleScript',st('Name','Regras')+src('Regras.luau')))+it('ServerScriptService',st('Name','ServerScriptService'),it('Script',st('Name','Servidor')+src('Servidor.server.luau')))+it('StarterPlayer',st('Name','StarterPlayer'),it('StarterPlayerScripts',st('Name','StarterPlayerScripts'),it('LocalScript',st('Name','Jogo')+src('Jogo.client.luau'))))+'</roblox>'
    os.makedirs(R+'saida',exist_ok=True);open(R+'saida/deus.rbxlx','w').write(x);return x.encode()
def teste(ids):
    u='%s/cloud/v2/universes/%s/places/%s/luau-execution-session-tasks'%(API,ids['universo'],ids['lugar']);s,b=http('POST',u,json.dumps(dict(script=open(R+'testes/no_roblox.luau').read(),timeout='240s')).encode(),{'Content-Type':'application/json'});o=J(b)
    if s!=200:diz('  teste nao abriu',s,b[:300]);return
    p=o['path']
    for i in range(90):
        time.sleep(3);s,b=http('GET',API+'/cloud/v2/'+p);o=J(b)
        if o.get('state') in ('COMPLETE','FAILED','CANCELLED'):break
    s,b=http('GET',API+'/cloud/v2/'+p+'/logs?maxPageSize=200');lg=[]
    for l in J(b).get('luauExecutionSessionTaskLogs',[]):lg+=l.get('messages',[])
    json.dump(dict(estado=o.get('state'),erro=o.get('error'),saida=(o.get('output') or {}).get('results'),log=lg),open(R+'saida/teste.json','w'),indent=1,ensure_ascii=False);diz('teste no Roblox:',o.get('state'),json.dumps(o.get('error'))[:400] if o.get('error') else '')
def main():
    try:ids=json.load(open(R+'ids.json'))
    except Exception:ids={}
    for k in ('modelos','imagens','sons','sha'):ids.setdefault(k,{})
    if SECO:print(len(monta(ids)),'bytes');return 0
    if not K:diz('FALTA A CHAVE no segredo ROBLOX_KEY');return 1
    s,b=http('POST',API+'/api-keys/v1/introspect',json.dumps(dict(apiKey=K)).encode(),{'Content-Type':'application/json'},chave=False);k=J(b);uid=k.get('authorizedUserId');diz('chave:',s,'ativa' if k.get('enabled') else k.get('enabled'),'vencida' if k.get('expired') else '')
    if not uid:diz('A chave nao foi aceita');return 1
    falta=0
    for pasta,tipo,cts in (('sons','Audio',{'.ogg':'audio/ogg'}),):
        for f in sorted(os.listdir(R+pasta)):
            n,e=os.path.splitext(f)
            if e not in cts:continue
            h=sha(R+pasta+'/'+f)
            if ids['sha'].get(pasta+'/'+f)==h and n in ids[pasta]:continue
            a=sobe(n,R+pasta+'/'+f,tipo,cts[e],uid)
            if a:ids[pasta][n]=a;ids['sha'][pasta+'/'+f]=h;grava(ids)
            elif pasta=='modelos':falta+=1
    if falta:diz('faltaram',falta,'modelos: nao publiquei');return 1
    if not ids.get('universo'):
        s,b=http('POST',API+'/universes/v1/universes/create',json.dumps(dict(templatePlaceId=95206881,isPublish=False)).encode(),{'Content-Type':'application/json'});o=J(b)
        if not o.get('universeId'):diz('nao consegui criar o jogo',s,b[:300]);return 1
        ids['universo'],ids['lugar']=o['universeId'],o['rootPlaceId'];grava(ids);diz('jogo novo',ids['universo'],ids['lugar'])
    for o in ('../ids.json','../base-fights-back/ids.json'): # nunca escreve por cima de outro jogo
        try:gato=json.load(open(R+o))
        except Exception:gato={}
        if str(ids['universo'])==str(gato.get('universo')) or str(ids['lugar'])==str(gato.get('lugar')):diz('PAREI: este seria outro jogo');return 1
    if ids.get('nome')!=NOME:
        s,b=http('PATCH','%s/cloud/v2/universes/%s/places/%s?updateMask=displayName,description,serverSize'%(API,ids['universo'],ids['lugar']),json.dumps(dict(displayName=NOME,description='Teste: lute, jogue os monstros no micro-ondas e veja que deus sai.',serverSize=8)).encode(),{'Content-Type':'application/json'});diz('nome:',s,b[:200] if s!=200 else NOME)
        if s==200:ids['nome']=NOME;grava(ids)
    if ids['sons']:
        L=sorted(ids['sons'].values())
        for q in range(0,len(L),20):s,b=http('PATCH',API+'/asset-permissions-api/v1/assets/permissions',json.dumps(dict(subjectType='Universe',subjectId=str(ids['universo']),action='Use',requests=[dict(assetId=i) for i in L[q:q+20]])).encode(),{'Content-Type':'application/json-patch+json'});diz('licenca dos sons:',s,'' if s==200 else b[:200])
    s,b=http('POST','%s/universes/v1/%s/places/%s/versions?versionType=Published'%(API,ids['universo'],ids['lugar']),monta(ids),{'Content-Type':'application/xml'},t=300);diz('publicar:',s,b[:300])
    if s!=200:return 1
    teste(ids)
    for n,i in ids['modelos'].items():
        s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=420x420&format=Png'%i,chave=False);u=(J(b).get('data') or [{}])[0].get('imageUrl')
        if u:
            s,c=http('GET',u,chave=False)
            if s==200:open(R+'saida/foto_%s.png'%n,'wb').write(c)
    diz('LINK https://www.roblox.com/games/%s'%ids['lugar']);return 0
if __name__=='__main__':
    r=1
    try:r=main()
    finally:
        if not SECO:open(R+'saida/relatorio.txt','w').write('\n'.join(REL)+'\n')
    sys.exit(r)
