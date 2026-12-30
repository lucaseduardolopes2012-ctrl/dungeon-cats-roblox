-- servidor: dono da luta. Traz os modelos, distribui os postos, confere cada toque e manda o estado.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local HS=game:GetService("HttpService")
PL.CharacterAutoLoads=false
local Luta=require(RS:WaitForChild("Luta"));local D=HS:JSONDecode(require(RS:WaitForChild("Dados")));local S=4
local function cria(cl,n) local e=Instance.new(cl);e.Name=n;e.Parent=RS;return e end
local toque=cria("RemoteEvent","Toque");local aviso=cria("RemoteEvent","Aviso");local anda=cria("UnreliableRemoteEvent","Anda");local estado=cria("UnreliableRemoteEvent","Estado");local MOD=cria("Folder","Modelos")
-- ---------- modelos (o importador às vezes muda o nome: aceita o nome do pai também)
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome;local falta={}
	if m then local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","");if D.mapa[nome].partes[k] and not r[k] then r[k]=p;break end end end end
		for k,q in D.mapa[nome].partes do local p=r[k];if p then p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=Vector3.new(math.max(.05,q.s[1]),math.max(.05,q.s[3]),math.max(.05,q.s[2]))*S;p.CFrame=CFrame.new(Vector3.new(q.c[1],q.c[3],-q.c[2])*S)
				if string.sub(k,-4)=="_luz" then p.TextureID="";for _,f in p:GetChildren() do if f:IsA("SurfaceAppearance") then f:Destroy() end end;p.Material=Enum.Material.Neon;p.Color=Color3.fromRGB(255,168,58);p.CastShadow=false end;p.Parent=pasta
			else table.insert(falta,k) end end;m:Destroy() end
	if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end;pasta:SetAttribute("falta",#falta);pasta.Parent=MOD
end
task.spawn(function() local n=0;local tot=0;for nome in D.mapa do tot+=1;task.spawn(function() if D.ids.modelos[nome] then carrega(nome,D.ids.modelos[nome]) else warn("SEM ID",nome) end;n+=1 end) end;while n<tot do task.wait(.1) end;MOD:SetAttribute("pronto",true) end)
-- ---------- mar e chão
task.spawn(function() local T=workspace.Terrain;T.WaterColor=Color3.fromRGB(24,66,104);T.WaterReflectance=.35;T.WaterTransparency=.35;T.WaterWaveSize=.35;T.WaterWaveSpeed=9;T:FillBlock(CFrame.new(0,-14,0),Vector3.new(1400,16,1400),Enum.Material.Water) end)
-- ---------- postos
local L=nil;local posto={};local ult={};local pronto={};local cota={};local noite=1;local pecas={};local espera=0
local function quem() local q={"","","",""};local i4={0,0,0,0};for p,i in posto do q[i]=p.DisplayName;i4[i]=p.UserId end;return q,i4 end
local function conta(p) local q,ids=quem();local m={"postos",q,ids,noite,pecas};if p then aviso:FireClient(p,table.unpack(m)) else aviso:FireAllClients(table.unpack(m)) end end
local function livre(i) for _,k in posto do if k==i then return false end end;return true end
local function poe(p,i) local a=posto[p];if a==i or not livre(i) then return false end;posto[p]=i;ult[p]=os.clock();if L then if a then Luta.ocupa(L,a,false) end;Luta.ocupa(L,i,true) end;conta();return true end
local ORDEM={2,1,3,4} -- quem chega primeiro fica com o soco: é o mais gostoso para começar
local function comeca() L=Luta.novo(math.floor(os.clock()*1000)%2147483000+1,noite,table.clone(pecas));for _,i in posto do Luta.ocupa(L,i,true) end;aviso:FireAllClients("comeca",noite,pecas);conta() end
local function entra(p) if pronto[p] or not p.Parent then return end;pronto[p]=true;ult[p]=os.clock();for _,i in ORDEM do if poe(p,i) then break end end;if not L then comeca() else aviso:FireClient(p,"comeca",noite,pecas);conta(p) end end
PL.PlayerRemoving:Connect(function(p) local i=posto[p];posto[p]=nil;ult[p]=nil;pronto[p]=nil;cota[p]=nil;if L and i then Luta.ocupa(L,i,false) end;if next(posto)==nil then L=nil;noite=1;pecas={} else conta() end end)
-- ---------- toques: conferidos um a um
local ACOES={A=true,a=true,B=true,junta=true}
local function pode(p) local t=os.clock();local c=cota[p];if not c or t-c[1]>1 then cota[p]={t,1};return true end;c[2]+=1;return c[2]<=45 end
local function volta(p) ult[p]=os.clock();local i=posto[p];if L and i and L.p[i].bot then Luta.ocupa(L,i,true) end;return i end
toque.OnServerEvent:Connect(function(p,ac,a)
	if type(ac)~="string" or not pode(p) then return end
	if ac=="pronto" then entra(p);return end;if not pronto[p] then return end
	if ac=="posto" then if type(a)=="number" and a%1==0 and a>=1 and a<=4 then poe(p,a) end;return end;if not L then return end
	if ac=="voto" then Luta.votar(L,tostring(p.UserId),a);return end
	if ac=="denovo" then if L.fase=="derrota" and L.ft>2.2 then comeca() end;return end
	if ACOES[ac] then local i=volta(p);if i then Luta.entrada(L,i,ac) end end
end)
anda.OnServerEvent:Connect(function(p,x,z) if posto[p]~=1 or not L or type(x)~="number" or type(z)~="number" or not pode(p) then return end;if x*x+z*z>.02 then volta(p) end;if not L.p[1].bot then Luta.entrada(L,1,"anda",x,z) end end)
-- ---------- estado enxuto
local EST={livre=1,esquiva=2,tropeca=3,gira=4,queda=5,casa=6,cai=7};local SOC={[""]=0,rapido=1,forte=2,voadora=3,toc=4};local ATQ={[""]=0,martelo=1,investida=2,cracas=3,facho=4,belisca=5};local FZ={[""]=0,aviso=1,corre=2,solta=3};local FA={intro=1,luta=2,vitoria=3,derrota=4}
local function r(x) return math.floor(x*100+.5)/100 end
local function manda() local g,c=L.g,L.c;estado:FireAllClients({FA[L.fase],r(L.ft),r(g.x),r(g.z),r(g.a),r(g.hp/g.hpm),EST[g.est],r(g.et),r(g.dur),r(g.dx),r(g.dz),SOC[g.soco],r(g.st),r(g.carga),g.def and 1 or 0,r(g.fogo),r(g.fol),r(g.esc),r(g.eq),r(g.junta),r(g.fogoC),r(g.rugC),r(g.empC),r(g.esqC),r(c.x),r(c.z),r(c.a),r(c.hp/c.hpm),ATQ[c.atq],FZ[c.fz],r(c.at),r(c.ax),r(c.az),r(c.exp),r(c.tonto),c.f2 and 1 or 0,L.pecas.casco and 140 or 100}) end
local ac,en=0,0
RUN.Heartbeat:Connect(function(dt)
	if not L then return end;ac=math.min(ac+dt,.2);en+=dt
	while ac>=1/30 do ac-=1/30;Luta.passo(L,1/30) end
	local ev=Luta.eventos(L);if #ev>0 then aviso:FireAllClients("ev",ev) end
	if en>=1/20 then en=0;manda();local t=os.clock();for p,i in posto do if t-(ult[p] or t)>14 and not L.p[i].bot and L.fase=="luta" then Luta.ocupa(L,i,false) end end end
	if L.fase=="vitoria" and L.ft>12 then local q=Luta.escolhida(L);pecas[q]=true;noite+=1;aviso:FireAllClients("peca",q);comeca()
	elseif L.fase=="derrota" and L.ft>16 then comeca() end
end)
PL.PlayerAdded:Connect(function(p) task.delay(25,function() entra(p) end) end);for _,p in PL:GetPlayers() do task.delay(25,function() entra(p) end) end
