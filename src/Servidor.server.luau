-- servidor: traz os modelos, guarda o progresso de cada jogador e anota erros. As regras rodam no aparelho.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local DSS=game:GetService("DataStoreService")
local C=require(RS:WaitForChild("Comum"));local D=C.D;local S=C.S;PL.CharacterAutoLoads=false
local ev=Instance.new("RemoteEvent");ev.Name="Ev";ev.Parent=RS;local mp=Instance.new("RemoteEvent");mp.Name="MP";mp.Parent=RS;local pede=Instance.new("RemoteFunction");pede.Name="Pede";pede.Parent=RS;local MODELOS=Instance.new("Folder");MODELOS.Name="Modelos";MODELOS.Parent=RS
local function acha(m,nomes) -- o importador às vezes muda o nome: aceita variações e o nome do pai
	local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=string.gsub(n,"_Node.*$","");k=string.gsub(k,"%.%d+$","");if nomes[k] and not r[k] then r[k]=p;break end end end end;return r
end
local function ossos(m,p,k,q) -- põe o esqueleto dentro da própria peça, na medida do jogo
	if not q.ossos then return end;local raiz;for _,o in m:GetDescendants() do if o:IsA("Bone") and o.Name==k.."_raiz" then raiz=o end end;if not raiz then warn("SEM OSSOS",k);return end
	local rel=p.CFrame:ToObjectSpace(raiz.WorldCFrame);raiz.Parent=p;raiz.CFrame=CFrame.new(rel.Position*S)*rel.Rotation;for _,o in raiz:GetDescendants() do if o:IsA("Bone") then o.CFrame=CFrame.new(o.CFrame.Position*S)*o.CFrame.Rotation end end
end
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome
	if m then local r=acha(m,D.mapa[nome]);local falta={}
		for k,q in D.mapa[nome] do if string.sub(k,1,1)=="_" then continue end;local p=r[k]
			if p then ossos(m,p,k,q);p:SetAttribute("orig",p.Size);p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;if k=="capa" or k=="bigode" or string.sub(k,1,2)=="d_" then pcall(function() p.DoubleSided=true end) end;p.Size=Vector3.new(math.max(.02,q.s[1]*S),math.max(.02,q.s[2]*S),math.max(.02,q.s[3]*S));p.CFrame=CFrame.new(C.vec(q.c)*S);p.Parent=pasta
			else table.insert(falta,k) end end
		if string.sub(nome,1,5)=="livro" then for _,p in pasta:GetChildren() do pcall(function() -- o livro fica colado na câmera: malha sempre inteira, nunca a versão simplificada
			local q=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(p.MeshId),{RenderFidelity=Enum.RenderFidelity.Precise,CollisionFidelity=Enum.CollisionFidelity.Box});q.TextureID=p.TextureID;q.Name=p.Name;q.Anchored=true;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false;q.Size=p.Size;q.CFrame=p.CFrame;if q.HasSkinnedMesh~=p.HasSkinnedMesh then q:Destroy();return end;for _,c in p:GetChildren() do c.Parent=q end;q.Parent=pasta;p:Destroy() end) end end
		if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end;m:Destroy() end
	pasta.Parent=MODELOS
end
-- ---------- progresso
local DS;pcall(function() DS=DSS:GetDataStore("progresso1") end);local guarda={};local ensaio=workspace:GetAttribute("ensaio")
pede.OnServerInvoke=function(p,q) if q~="salvo" then return nil end;if guarda[p] then return guarda[p] end;local s="";if DS and not ensaio then for t=1,3 do local ok,r=pcall(function() return DS:GetAsync("j"..p.UserId) end);if ok then s=r or "";break end;task.wait(t) end end;guarda[p]=s;return s end
local suja={};local function grava(p) if suja[p] and DS and not ensaio then suja[p]=nil;local s=guarda[p];pcall(function() DS:SetAsync("j"..p.UserId,s) end) end end
PL.PlayerRemoving:Connect(function(p) grava(p);guarda[p]=nil end);game:BindToClose(function() for _,p in PL:GetPlayers() do grava(p) end end)
task.spawn(function() while true do task.wait(20);for _,p in PL:GetPlayers() do grava(p) end end end)
-- ---------- diário: erros e quadros por segundo, para eu consertar de longe (sem dado pessoal)
local DD;pcall(function() DD=DSS:GetDataStore("diario") end);local L={};local mudou=false;local function nota(s) if #L<140 then table.insert(L,string.sub(tostring(s),1,420));mudou=true end end
game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError or t==Enum.MessageType.MessageWarning then nota("S "..m) end end)
task.spawn(function() while true do task.wait(12);if mudou and DD and not RUN:IsStudio() and not ensaio then mudou=false;pcall(function() DD:SetAsync("ultimo",table.concat(L,"\n")) end) end end end)
local feito={};local function traz(c) if c<2 or c>8 or c%1~=0 or feito[c] then return end;feito[c]=true;for _,g in {"cap"..c,"chao"..c} do if D.ids.modelos[g] and not MODELOS:FindFirstChild(g) then task.spawn(carrega,g,D.ids.modelos[g]) end end end
local vezes={};ev.OnServerEvent:Connect(function(p,n,a) if type(a)~="string" then return end;if n=="diario" then vezes[p]=(vezes[p] or 0)+1;if vezes[p]<60 then nota("C "..a) end elseif n=="cap" then traz(tonumber(a) or 0) elseif n=="salva" and #a<60000 then guarda[p]=a;suja[p]=true end end)
-- ---------- turmas: várias por servidor, até 4 gatos em cada. Aqui só se guarda quem está dentro e se repassam os recados.
local TS={};local TD={};local PO={};local conta_t=0;local gasto={};local PR={};local mexeu=false
local function texto(x) return type(x)=="string" and #x<24 end
local function lista(x,mx) local L={};if type(x)=="table" then for i=1,mx do if texto(x[i]) then table.insert(L,x[i]) else break end end end;return L end
local function ficha(q,a) q.g="caramelo";q.r={};q.f={};q.c={};if type(a)=="table" then q.f=lista(a.f,3);q.c=lista(a.c,8); if texto(a.g) then q.g=a.g end;if type(a.r)=="table" then local n=0;for k,v in a.r do n+=1;if n<8 and texto(k) and texto(v) then q.r[k]=v end end end end end
local function slot(T,p) for i=1,4 do if T[i] and T[i].p==p then return i end end;return 0 end
local function quantos(T) local n=0;for i=1,4 do if T[i] then n+=1 end end;return n end
local function diz_turma(T) local L={};for i=1,4 do local q=T[i];if q then table.insert(L,{i=i,n=q.p.DisplayName,g=q.g,r=q.r}) end end;for i=1,4 do if T[i] then mp:FireClient(T[i].p,"jog",L,{eu=i,chefe=T.chefe,cap=T.cap}) end end end
local function sem_turma(p,mot) mp:FireClient(p,"jog",{},{eu=0,chefe=0,cap=0,mot=mot or ""}) end
local function diz_lista(so) local L={};local t=os.clock();for _,T in TS do local q=T[T.chefe];if q then table.insert(L,{id=T.id,n=q.p.DisplayName,q=quantos(T),cap=T.cap,po=T.po or 0,t=T.fim and math.max(0,T.fim-t) or -1}) end end;for _,p in so and {so} or PL:GetPlayers() do mp:FireClient(p,"tur",L) end end
local function solta_po(T) if T.po then PO[T.po]=nil;T.po=nil end;T.fim=nil end
local function acaba(T) solta_po(T);TS[T.id]=nil end
local function sai(p)
	local T=TD[p];if not T then return end;local i=slot(T,p);TD[p]=nil;T[i]=nil;if p.Parent then sem_turma(p) end
	if quantos(T)==0 then acaba(T)
	elseif T.chefe==i then
		if T.st and not T.livro then for k=1,4 do local q=T[k];if q then TD[q.p]=nil;T[k]=nil;sem_turma(q.p,"Quem comandava a turma saiu. O capítulo ficou guardado.") end end;acaba(T) -- turma de círculo acaba junto com a partida
		else for k=1,4 do if T[k] then T.chefe=k;break end end;T.cap=0;T.st=false;diz_turma(T) end
	else diz_turma(T) end
	diz_lista() end
local function poe(T,p,a,cir) for i=1,4 do if not T[i] then T[i]={p=p,c=cir};ficha(T[i],a);TD[p]=T;if T.chefe==0 then T.chefe=i end;return true end end;return false end
local function nova(p,a,cir) conta_t+=1;local T={id=conta_t,chefe=0,cap=0,st=false,livro=not cir};TS[T.id]=T;poe(T,p,a,cir);return T end
local function pisa(p,k,a) -- círculos da praça: quem pisa entra, quem sai do círculo sai da turma
	local T=TD[p];if k==0 then if not T or T.st or not T.po then return end;local i=slot(T,p);if T[i].c then sai(p) elseif i==T.chefe then solta_po(T);diz_lista() end;return end
	if k~=1 and k~=2 and k~=3 then return end;local t=os.clock()
	if T then if T.st or T.po or slot(T,p)~=T.chefe or PO[k] then return end;T.po=k;T.fuga=k==2;PO[k]=T;T.fim=t+15
	elseif PO[k] then T=PO[k];if not poe(T,p,a,true) then return end;T.fim=quantos(T)==4 and math.min(T.fim,t+3) or math.max(T.fim,t+6)
	else T=nova(p,a,true);T.po=k;T.fuga=k==2;PO[k]=T;T.fim=t+15 end
	diz_turma(T);diz_lista() end
-- praça: quem está nela e onde
local CS={} -- casinha de cada um: fica na rua enquanto a pessoa estiver no servidor
local function casas() local L={};for p,q in CS do table.insert(L,{l=q.l,n=p.DisplayName,c=q.c}) end;for p in PR do mp:FireClient(p,"cas",L,CS[p] and CS[p].l or 0) end end
local function minha(p,c) local q=CS[p];if not q then local us={};for _,o in CS do us[o.l]=true end;local i=1;while us[i] do i+=1 end;if i>16 then return end;q={l=i};CS[p]=q end;q.c=c end
local function rol() local L={};for p,q in PR do table.insert(L,{i=q.i,n=p.DisplayName,g=q.g,r=q.r,f=q.f}) end;for p,q in PR do mp:FireClient(p,"prr",L,q.i) end end
local function na_praca(p,on,a) if on then local q=PR[p];if not q then local us={};for _,o in PR do us[o.i]=true end;local i=1;while us[i] do i+=1 end;q={i=i};PR[p]=q end;ficha(q,a);minha(p,q.c);rol();casas() elseif PR[p] then PR[p]=nil;rol() end end
task.spawn(function() while true do task.wait(.12);local t=os.clock()
	for _,T in TS do if T.fim and t>=T.fim then solta_po(T);T.st=true;local q=T[T.chefe];if q then mp:FireClient(q.p,"vai",T.fuga and 3 or T.modo or 0) end;T.modo=0;diz_lista() end end
	if mexeu then mexeu=false;local L={};for _,q in PR do if q.b then table.insert(L,q) end end;if #L>0 then local b=buffer.create(#L*9);for i,q in L do buffer.copy(b,(i-1)*9,q.b,0,9);buffer.writeu8(b,(i-1)*9,q.i) end;for p in PR do mp:FireClient(p,"pp",b) end end end end end)
mp.OnServerEvent:Connect(function(p,q,a,b,c)
	local g=gasto[p];local t=os.clock();if not g or t-g.t>1 then g={t=t,n=0};gasto[p]=g end;g.n+=1;if g.n>60 then return end;local T=TD[p]
	if q=="oi" then if T then diz_turma(T) else sem_turma(p) end;diz_lista(p)
	elseif q=="entra" then if T then return end;if type(b)=="number" and b>0 then T=TS[b];if not T or not poe(T,p,a,false) then diz_lista(p);return end else T=nova(p,a,false) end;diz_turma(T);diz_lista()
	elseif q=="sai" then sai(p)
	elseif q=="pisa" then pisa(p,a,b)
	elseif q=="ja" then if T and T.fim and slot(T,p)==T.chefe then T.modo=a==1 and 1 or a==2 and 2 or 0;T.fim=t end
	elseif q=="praca" then na_praca(p,a==true,b)
	elseif q=="pp" then local o=PR[p];if o and typeof(a)=="buffer" and buffer.len(a)==9 then o.b=a;mexeu=true end
	elseif q=="ficha" then if PR[p] then ficha(PR[p],a);minha(p,PR[p].c);rol();casas() end;if T then ficha(T[slot(T,p)],a);diz_turma(T) end
	elseif q=="cap" then if T and slot(T,p)==T.chefe and type(a)=="number" then T.cap=a;T.st=true;solta_po(T);traz(a);diz_turma(T);diz_lista() end
	elseif q=="m" then if not T or type(a)~="number" or type(b)~="number" or type(c)~="table" then return end;local i=slot(T,p);for k=1,4 do if T[k] and k~=i and (a==0 or a==k) then mp:FireClient(T[k].p,"m",i,b,c) end end end
end)
PL.PlayerRemoving:Connect(function(p) sai(p);na_praca(p,false);gasto[p]=nil;if CS[p] then CS[p]=nil;casas() end end)
-- ---------- modelos: primeiro o que a tela inicial e o capítulo 1 usam, depois o resto
local n,tot=0,0;local t0=os.clock();for nome,id in D.ids.modelos do if not C.USA[nome] then continue end;tot+=1;task.spawn(function() carrega(nome,id);n+=1;MODELOS:SetAttribute("n",n) end) end
MODELOS:SetAttribute("tot",tot);while n<tot and os.clock()-t0<150 do task.wait(.1) end;MODELOS:SetAttribute("pronto",true);workspace:SetAttribute("carregou",os.clock()-t0);nota("carga "..(os.clock()-t0).." de "..n.."/"..tot)
workspace:SetAttribute("servidor",true)
