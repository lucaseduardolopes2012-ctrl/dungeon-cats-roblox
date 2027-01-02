#!/usr/bin/env python3
# Rip Chess: roda no GitHub. Sobe o que mudou, monta o jogo, publica (privado) e testa no servidor do Roblox.
# A chave vem do segredo do repositório e nunca é impressa. Este robô só mexe neste jogo, nunca no Meowgeon.
import os,sys,json,hashlib,time,urllib.request,urllib.error,uuid,html
R=os.path.dirname(os.path.abspath(__file__))+'/';K=os.environ.get('ROBLOX_KEY','').strip();SECO='--seco' in sys.argv;API='https://apis.roblox.com';os.makedirs(R+'saida',exist_ok=True);REL=[];NOME='Chess But It Hurts';TITULO='[🦈 SHARK] '+NOME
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
        lim=uuid.uuid4().hex;req=json.dumps(dict(assetType=tipo,displayName=('RC '+nome)[:50],description=NOME,creationContext=dict(creator=dict(userId=str(uid)))))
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
MODS=('Regras','Xadrez','Cine','Vis')
def cliente_falso(): # o codigo da tela, com um jogador de mentira, so pro teste
    c=open(R+'src/Jogo.client.luau').read()
    for a,b in (('local eu=PL.LocalPlayer','local PGF=Instance.new("Folder",RS);local eu={LocaleId="pt-br",UserId=1,WaitForChild=function() return PGF end}'),('local cam=workspace.CurrentCamera','local cam=workspace.CurrentCamera or Instance.new("Camera",workspace);workspace.CurrentCamera=cam'),('local pede=REM:WaitForChild("Pede")','local PEDIDOS={};local pede={FireServer=function(_,...) table.insert(PEDIDOS,{...}) end}'),('aviso.OnClientEvent:Connect(function(k,a,b,c,d)','_G.espia=(function(k,a,b,c,d)'),('RUN:BindToRenderStep("RipCam",Enum.RenderPriority.Camera.Value+1,function(dt)','RUN.Heartbeat:Connect(function(dt)'),('local function entraMesa()','local function entraMesa() if MES[1].est:GetAttribute("est")~="livre" then return MES[1],"w" end')):
        assert a in c,a
        c=c.replace(a,b,1)
    return c.replace('RUN.RenderStepped','RUN.Heartbeat')+'\nreturn {extra=EX,grito=grito,vai=function(k) vai(k);local n=0;for _,x in rol:GetDescendants() do if x:IsA("TextButton") then n+=1 end end;return n end,ver=function(k) _G.ripVer(k) end,PED=PEDIDOS,gui=gui,amigos=function() listaAmi();abre(pAmi) end,loja=function() desenha();abre(pLoj) end,abre=abre,fecha=fecha,pRob=pRob,pSai=pSai,toque=toque,seleciona=seleciona,cena=cena,est=function() return string.format("minha %s jg %s cine %s ocup %s lado %s stat %s",tostring(minha~=nil),jg and jg.v or "-",tostring(cineOn),tostring(ocup),lado,stat.Text) end,novo=function(j) jg=j end,cam=function() return casaCam() end,MES=MES,espia=_G.espia}'
def monta(ids):
    n=[0]
    def it(cl,props,f=''):n[0]+=1;return '<Item class="%s" referent="R%d"><Properties>%s</Properties>%s</Item>'%(cl,n[0],props,f)
    st=lambda k,v:'<string name="%s">%s</string>'%(k,html.escape(v));bo=lambda k,v:'<bool name="%s">%s</bool>'%(k,'true' if v else 'false');fl=lambda k,v:'<float name="%s">%s</float>'%(k,v);tk=lambda k,v:'<token name="%s">%d</token>'%(k,v)
    def co(k,h):r=[int(h[i:i+2],16)/255 for i in (1,3,5)];return '<Color3 name="%s"><R>%f</R><G>%f</G><B>%f</B></Color3>'%(k,*r)
    cod=lambda s:'<ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>'%s.replace(']]>',']] >');src=lambda f:cod(open(R+'src/'+f).read())
    mapa={f[:-5]:{k:dict(c=q['c'],s=q['s']) for k,q in json.load(open(R+'modelos/'+f))['partes'].items()} for f in sorted(os.listdir(R+'modelos')) if f.endswith('.json')}
    dj=json.dumps(dict(info=json.load(open(R+'pecas.json')),mapa=mapa,ids=dict(modelos=ids['modelos'],imagens={k:str(v) for k,v in ids['imagens'].items()},sons={k:str(v) for k,v in ids['sons'].items()}),prod={k:dict(id=v['id'],p=v['p']) for k,v in ids.get('produtos',{}).items()}),separators=(',',':'));assert ']=]' not in dj
    L=it('Sky',st('Name','Ceu')+bo('CelestialBodiesShown',True)+'<int name="StarCount">3000</int>')
    x='<roblox version="4">'+it('Workspace',st('Name','Workspace')+bo('StreamingEnabled',False)+fl('Gravity',196.2)+fl('FallenPartsDestroyHeight',-200))+it('Lighting',st('Name','Lighting')+bo('GlobalShadows',True)+fl('ShadowSoftness',.22)+tk('Technology',3)+fl('Brightness',2.1)+fl('ExposureCompensation',0)+fl('EnvironmentDiffuseScale',.85)+fl('EnvironmentSpecularScale',0)+fl('GeographicLatitude',24)+st('TimeOfDay','14:50:00')+co('ColorShift_Top','#2e2210')+co('Ambient','#565c74')+co('OutdoorAmbient','#7f87a4'),L)
    x+=it('Players',st('Name','Players')+bo('CharacterAutoLoads',True)+fl('RespawnTime',3)+'<int name="MaxPlayers">8</int>')+it('ReplicatedStorage',st('Name','ReplicatedStorage'),it('ModuleScript',st('Name','Dados')+cod('return [=[%s]=]'%dj))+''.join(it('ModuleScript',st('Name',q)+src(q+'.luau')) for q in MODS))
    x+=it('ServerScriptService',st('Name','ServerScriptService'),it('ModuleScript',st('Name','Nucleo')+cod(open(R+'src/Servidor.server.luau').read()))+it('Script',st('Name','Servidor')+cod('require(script.Parent:WaitForChild("Nucleo"))')))+(it('ServerStorage',st('Name','ServerStorage'),it('ModuleScript',st('Name','TesteCliente')+cod(cliente_falso()))) if os.path.exists(R+'teste_cliente.txt') else '')+it('StarterPlayer',st('Name','StarterPlayer')+bo('EnableMouseLockOption',False),it('StarterPlayerScripts',st('Name','StarterPlayerScripts'),it('LocalScript',st('Name','Jogo')+src('Jogo.client.luau'))))+'</roblox>'
    open(R+'saida/base.rbxlx','w').write(x);return x.encode()
def teste(ids):
    u='%s/cloud/v2/universes/%s/places/%s/luau-execution-session-tasks'%(API,ids['universo'],ids['lugar']);s,b=http('POST',u,json.dumps(dict(script=open(R+'testes/no_roblox.luau').read(),timeout='290s')).encode(),{'Content-Type':'application/json'});o=J(b)
    if s!=200:diz('  teste nao abriu',s,b[:300]);return
    p=o['path']
    for i in range(90):
        time.sleep(3);s,b=http('GET',API+'/cloud/v2/'+p);o=J(b)
        if o.get('state') in ('COMPLETE','FAILED','CANCELLED'):break
    s,b=http('GET',API+'/cloud/v2/'+p+'/logs?maxPageSize=200');lg=[]
    for l in J(b).get('luauExecutionSessionTaskLogs',[]):lg+=l.get('messages',[])
    rs=((o.get('output') or {}).get('results') or [{}])[0]
    if isinstance(rs,dict):
        for k in [k for k in rs if k.startswith('cena_')]:
            try:json.dump(json.loads(rs.pop(k)),open(R+'saida/%s.json'%k,'w'),separators=(',',':'))
            except Exception as e:diz(k,repr(e))
    json.dump(dict(estado=o.get('state'),erro=o.get('error'),saida=(o.get('output') or {}).get('results'),log=lg),open(R+'saida/teste.json','w'),indent=1,ensure_ascii=False);diz('teste no Roblox:',o.get('state'),json.dumps(o.get('error'))[:400] if o.get('error') else '')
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
    if os.path.exists(R+'loja/ordem.txt'):
        o=open(R+'loja/ordem.txt').read().split();cap.sort(key=lambda f:o.index(f) if f in o else 99)
    for f in cap+['icone.png']:
        if f in L:_s,b=http('GET','%s/assets/v1/assets/%d'%(API,L[f]['id']));diz('  analise',f,L[f]['id'],_s,json.dumps(J(b).get('moderationResult')),J(b).get('state'))
    for masc,q in (('icon','assets/%d'%L['icone.png']['id'] if 'icone.png' in L else None),('previews',[dict(asset='assets/%d'%L[f]['id'],altText=NOME) for f in cap])):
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
def produtos(ids): # o que se compra com Robux. cria uma vez, depois so atualiza nome e preco
    if not os.path.exists(R+'produtos.json'):return
    P=ids.setdefault('produtos',{});u='%s/developer-products/v2/universes/%s/developer-products'%(API,ids['universo']);bons=0
    def form(q,foto):
        lim=uuid.uuid4().hex;c=b''
        for a,v in (('name',q['n']),('description',NOME+': '+q['n']),('isForSale','true'),('price',str(q['p']))):c+=('--%s\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n'%(lim,a,v)).encode()
        if foto and q.get('img'):c+=('--%s\r\nContent-Disposition: form-data; name="imageFile"; filename="%s.png"\r\nContent-Type: image/png\r\n\r\n'%(lim,q['img'])).encode()+open(R+'imagens/'+q['img']+'.png','rb').read()+b'\r\n'
        return c+('--%s--\r\n'%lim).encode(),{'Content-Type':'multipart/form-data; boundary='+lim}
    for q in json.load(open(R+'produtos.json')):
        t=P.get(q['k'])
        if t and t['p']==q['p'] and t['n']==q['n'] and t.get('m')==NOME:bons+=1;continue
        c,h=form(q,not t);s,b=http('PATCH' if t else 'POST',u+('/%s'%t['id'] if t else ''),c,h);o=J(b);i=t['id'] if t else o.get('productId') or o.get('id')
        if s in (200,201,204) and i:P[q['k']]=dict(id=int(i),p=q['p'],n=q['n'],m=NOME);grava(ids);bons+=1
        else:
            diz('  produto',q['k'],s,b[:300])
            if s in (401,403):break
        time.sleep(.3)
    s,b=http('GET',u+'/creator?pageSize=50');diz('produtos em Robux:',bons,'| no Roblox:',s,b[:600])
def abre(ids): # abre ao publico, so quando existe o arquivo abrir.txt (ok do dono do jogo). Quem decide se pode e o Roblox.
    s,b=http('GET','%s/cloud/v2/universes/%s'%(API,ids['universo']));diz('nome no Roblox:',J(b).get('displayName'));diz('visibilidade agora:',J(b).get('visibility'),'idade:',J(b).get('ageRating'))
    vis=J(b).get('visibility')
    if not os.path.exists(R+'abrir.txt') or vis=='PUBLIC':return
    s,b=http('POST',API+'/experience-guidelines-api/experience-guidelines/get-age-recommendation',json.dumps(dict(universeId=str(ids['universo']))).encode(),{'Content-Type':'application/json'},chave=False,vezes=2);diz('questionario:',s,b[:1500])
    d=(J(b).get('ageRecommendationDetails') or {});us=[str(q.get('name')) for q in d.get('descriptorUsages') or [] if q.get('contains')];nota=((d.get('summary') or {}).get('ageRecommendation') or {});diz('declarado:',us,'nota:',nota.get('displayName'),nota.get('contentMaturity'))
    s,b=http('GET','%s/legacy-develop/v1/universes/%s/activation-eligibility'%(API,ids['universo']),vezes=2);diz('pode abrir?',s,b[:600])
    if not any('blood' in q.lower() or 'violence' in q.lower() for q in us):diz('NAO ABRI: o questionario nao mostra sangue nem violencia declarados');return
    s,b=http('POST','%s/legacy-develop/v1/universes/%s/activate'%(API,ids['universo']),b'',{'Content-Type':'application/json'},vezes=2);diz('abrir ao publico:',s,b[:500])
    s,b=http('GET','%s/cloud/v2/universes/%s'%(API,ids['universo']));diz('visibilidade depois:',J(b).get('visibility'))
def main():
    try:ids=json.load(open(R+'ids.json'))
    except Exception:ids={}
    for k in ('modelos','imagens','sons','sha'):ids.setdefault(k,{})
    for n in [n for n in ids['modelos'] if not os.path.exists(R+'modelos/'+n+'.glb')]:ids['modelos'].pop(n);ids['sha'].pop('modelos/'+n+'.glb',None)
    if SECO:ids['modelos']={f[:-5]:1 for f in os.listdir(R+'modelos') if f.endswith('.json')};print(len(monta(ids)),'bytes');return 0
    if not K:diz('FALTA A CHAVE no segredo ROBLOX_KEY');return 1
    s,b=http('POST',API+'/api-keys/v1/introspect',json.dumps(dict(apiKey=K)).encode(),{'Content-Type':'application/json'},chave=False);k=J(b);uid=k.get('authorizedUserId');diz('pode:',', '.join(sorted({str(x.get('name')) for x in k.get('scopes') or []})));diz('chave:',s,'ativa' if k.get('enabled') else k.get('enabled'),'vencida' if k.get('expired') else '')
    if not uid:diz('A chave nao foi aceita');return 1
    falta=0
    for pasta,tipo,cts in (('modelos','Model',{'.glb':'model/gltf-binary'}),('imagens','Image',{'.png':'image/png'}),('sons','Audio',{'.ogg':'audio/ogg'})):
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
    try:gato=json.load(open(R+'../ids.json'))
    except Exception:gato={}
    if str(ids['universo']) in ('10795268996','10797297876','10797359992',str(gato.get('universo'))) or str(ids['lugar']) in ('100604764349692','136507339412156','105464613238433',str(gato.get('lugar'))):diz('PAREI: este seria outro jogo');return 1 # nunca escreve no Meowgeon
    if ids.get('nome')!=TITULO or ids.get('desc')!=sha(R+'descricao.txt'):
        s,b=http('PATCH','%s/cloud/v2/universes/%s/places/%s?updateMask=displayName,description,serverSize'%(API,ids['universo'],ids['lugar']),json.dumps(dict(displayName=TITULO,description=open(R+'descricao.txt').read().strip(),serverSize=8)).encode(),{'Content-Type':'application/json'});diz('nome:',s,b[:300] if s!=200 else TITULO)
        if s==200:ids['nome']=TITULO;ids['desc']=sha(R+'descricao.txt');grava(ids)
    try:produtos(ids)
    except Exception as e:diz('produtos falhou',repr(e)[:300])
    if ids['sons'] or ids['imagens']:
        L=sorted(list(ids['sons'].values())+list(ids['imagens'].values()))
        for q in range(0,len(L),20):s,b=http('PATCH',API+'/asset-permissions-api/v1/assets/permissions',json.dumps(dict(subjectType='Universe',subjectId=str(ids['universo']),action='Use',requests=[dict(assetId=i) for i in L[q:q+20]])).encode(),{'Content-Type':'application/json-patch+json'});diz('licenca:',s,'' if s==200 else b[:200])
    s,b=http('POST','%s/universes/v1/%s/places/%s/versions?versionType=%s'%(API,ids['universo'],ids['lugar'],'Saved' if os.path.exists(R+'rascunho.txt') else 'Published'),monta(ids),{'Content-Type':'application/xml'},t=300);diz('publicar:',s,b[:300])
    if s!=200:return 1
    teste(ids)
    for n,i in ids['modelos'].items():
        s,b=http('GET','https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=420x420&format=Png'%i,chave=False);u=(J(b).get('data') or [{}])[0].get('imageUrl')
        if u:
            s,c=http('GET',u,chave=False)
            if s==200:open(R+'saida/foto_%s.png'%n,'wb').write(c)
    loja(ids,uid);abre(ids)
    try:
        import foto_cena;foto_cena.fotos(ids,R,uid,sobe,http,J,diz,API)
    except Exception as e:diz('foto da cena falhou',repr(e)[:300])
    diz('LINK https://www.roblox.com/games/%s'%ids['lugar']);return 0
if __name__=='__main__':
    r=1
    try:r=main()
    finally:
        if not SECO:open(R+'saida/relatorio.txt','w').write('\n'.join(REL)+'\n')
    sys.exit(r)
