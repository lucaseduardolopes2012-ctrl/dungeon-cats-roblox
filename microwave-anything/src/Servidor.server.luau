-- servidor: lotes, coisas soltas, fornada, dinheiro e salvamento
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local HS=game:GetService("HttpService");local DSS=game:GetService("DataStoreService")
local R=require(RS:WaitForChild("Regras"));local D=HS:JSONDecode(require(RS:WaitForChild("Dados")))
local function cria(cl,n,p) local e=Instance.new(cl);e.Name=n;e.Parent=p or RS;return e end
local toque=cria("RemoteEvent","Toque");local aviso=cria("RemoteEvent","Aviso");local MOD=cria("Folder","Modelos");local SOL=cria("Folder","Soltos");local LOT=cria("Folder","Lotes")
-- ---------- modelos
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end;local pasta=Instance.new("Folder");pasta.Name=nome;local falta={}
	if m then local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","");if D.mapa[nome].partes[k] and not r[k] then r[k]=p;break end end end end
		for k,q in D.mapa[nome].partes do local p=r[k];if p then p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=Vector3.new(math.max(.05,q.s[1]),math.max(.05,q.s[3]),math.max(.05,q.s[2]));p.CFrame=CFrame.new(q.c[1],q.c[3],-q.c[2]);if string.sub(k,-4)=="_luz" then p.TextureID="";for _,f in p:GetChildren() do if f:IsA("SurfaceAppearance") then f:Destroy() end end;p.Material=Enum.Material.Neon;p.Color=Color3.fromRGB(255,190,70) end;p.Parent=pasta else table.insert(falta,k) end end;m:Destroy() end
	if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end;pasta.Parent=MOD end
task.spawn(function() local n,tot=0,0;for nome in D.mapa do tot+=1;task.spawn(function() if D.ids.modelos[nome] then carrega(nome,D.ids.modelos[nome]) else warn("SEM ID",nome) end;n+=1 end) end;while n<tot do task.wait(.1) end;MOD:SetAttribute("pronto",true) end)
-- ---------- chão e caixas de batida
local function bloco(n,t,cf,cor,mat,tr) local p=Instance.new("Part");p.Name=n;p.Anchored=true;p.Size=t;p.CFrame=cf;p.Color=cor;p.Material=mat or Enum.Material.SmoothPlastic;p.Transparency=tr or 0;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=workspace;return p end
bloco("Grama",Vector3.new(560,8,460),CFrame.new(0,-4.2,0),Color3.fromRGB(122,214,96),Enum.Material.Grass);local CZ={Color3.fromRGB(255,214,140),Color3.fromRGB(150,220,255),Color3.fromRGB(206,160,255)}
bloco("Zona1",Vector3.new(70,1,72),CFrame.new(0,-.45,0),CZ[1]);for _,s in {-1,1} do bloco("Zona2",Vector3.new(35,1,72),CFrame.new(52.5*s,-.44,0),CZ[2]);bloco("Zona3",Vector3.new(38,1,72),CFrame.new(89*s,-.43,0),CZ[3]) end
for _,q in {{0,231,560,2},{0,-231,560,2},{281,0,2,460},{-281,0,2,460}} do bloco("Muro",Vector3.new(q[3],60,q[4]),CFrame.new(q[1],30,q[2]),Color3.new(1,1,1),nil,1) end
local COR={Color3.fromRGB(255,176,208),Color3.fromRGB(255,222,130),Color3.fromRGB(168,232,255),Color3.fromRGB(190,240,160),Color3.fromRGB(214,190,255),Color3.fromRGB(255,190,150)};local lote={}
for i,q in R.LOTES do local c=CFrame.new(q[1],0,q[2])*CFrame.Angles(0,q[3],0);local f=cria("Folder","Lote"..i,LOT);f:SetAttribute("n",i);f:SetAttribute("dono",0);f:SetAttribute("fase","vazio");bloco("Chao"..i,Vector3.new(62,1,48),c*CFrame.new(0,-.4,0),COR[i]);bloco("Micro"..i,Vector3.new(20.6,15.5,14.2),c*CFrame.new(0,7.75,-14),Color3.new(1,1,1),nil,1);bloco("Botao"..i,Vector3.new(7,.9,7),c*CFrame.new(0,.45,8),Color3.new(1,1,1),nil,1);lote[i]={f=f,c=c,B=cria("Folder","Bichos",f)} end
local sp=Instance.new("SpawnLocation");sp.Anchored=true;sp.Transparency=1;sp.CanCollide=false;sp.Size=Vector3.new(12,1,12);sp.CFrame=CFrame.new(0,1,0);sp.Neutral=true;sp.Duration=0;sp.Parent=workspace;for _,x in sp:GetChildren() do x:Destroy() end
-- ---------- coisas soltas
local rn=Random.new();local porzona={{},{},{}};for _,k in R.ORDEM do table.insert(porzona[R.COISAS[k].z],k) end;local soltas={}
local function solta(z,k) local F=R.FAIXA[z];local x=rn:NextNumber(F[1]+2,F[2]-2)*(rn:NextInteger(0,1)==0 and -1 or 1);local o=Instance.new("Configuration");o.Name="c";k=k or porzona[z][rn:NextInteger(1,#porzona[z])];o:SetAttribute("k",k);local zz=rn:NextNumber(-32,32);o:SetAttribute("x",x);o:SetAttribute("z",zz);o.Parent=SOL;soltas[o]={x=x,z=zz,k=k,zona=z} end
for z,n in {20,16,16} do for i=1,n do solta(z,porzona[z][(i-1)%#porzona[z]+1]) end end
-- ---------- jogadores
local J={};local DS;pcall(function() DS=DSS:GetDataStore("micro1") end);local ensaio=workspace:GetAttribute("ensaio")
local function conta(p) local j=J[p];if not j then return end;local s=j.s;aviso:FireClient(p,"eu",{m=s.moedas,z=s.zona,vel=s.vel,pot=s.pot,ren=s.ren,n=s.n,r=R.total(s),pv=R.preco("vel",s) or -1,pp=R.preco("pot",s) or -1,pz=R.preco("zona",s) or -1,pr=R.preco("ren",s) or -1}) end
local function mostra(j) local L=lote[j.l];for i=1,R.VAGAS do local q=j.s.B[i];local o=L.B:FindFirstChild(tostring(i));if q then if not o then o=Instance.new("Configuration");o.Name=tostring(i);o:SetAttribute("t","");o:SetAttribute("a",q[1]);o:SetAttribute("b",q[2]);o:SetAttribute("t",q[3]);o.Parent=L.B else o:SetAttribute("a",q[1]);o:SetAttribute("b",q[2]);o:SetAttribute("t",q[3]) end;o:SetAttribute("r",R.renda(q[1],q[2],q[3],j.s)) elseif o then o:Destroy() end end end
local function passo(p) local j=J[p];local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if h and j then h.WalkSpeed=j.preso and 0 or 21+j.s.vel*2.5;h.JumpPower=j.preso and 0 or 50;h.UseJumpPower=true end end
local function salva(p) local j=J[p];if j and j.ok and DS and not ensaio then local d=R.grava(j.s);pcall(function() DS:SetAsync("j"..p.UserId,d) end) end end
local function entra(p)
	if J[p] then return end;local l;for i=1,#lote do if lote[i].f:GetAttribute("dono")==0 then l=i;break end end;if not l then return end;lote[l].f:SetAttribute("dono",p.UserId);lote[l].f:SetAttribute("nome",p.DisplayName);local j={l=l,mao={},s=R.novo(),ok=false,forno={},cd=0};J[p]=j;p:SetAttribute("mao",HS:JSONEncode({}));p:SetAttribute("lote",l)
	local st=Instance.new("Folder");st.Name="leaderstats";local a=Instance.new("StringValue");a.Name="Money";a.Value="0";a.Parent=st;local b=Instance.new("IntValue");b.Name="Pets";b.Parent=st;st.Parent=p
	p.CharacterAdded:Connect(function(c) c:WaitForChild("HumanoidRootPart",10);task.wait(.1);passo(p);if c.Parent then c:PivotTo(lote[l].c*CFrame.new(0,4,20)*CFrame.Angles(0,math.pi,0)) end end);p:LoadCharacter()
	if DS and not ensaio then for t=1,3 do local ok,d=pcall(function() return DS:GetAsync("j"..p.UserId) end);if ok then local m=j.s.moedas;j.s=R.limpa(d);j.s.moedas+=m;j.ok=true;break end;task.wait(t) end end;if J[p]==j then mostra(j);passo(p);conta(p) end end
local function sai(p) local j=J[p];if not j then return end;salva(p);J[p]=nil;local f=lote[j.l].f;f:SetAttribute("dono",0);f:SetAttribute("nome","");f:SetAttribute("fase","vazio");f:SetAttribute("a","");f:SetAttribute("b","");lote[j.l].B:ClearAllChildren() end
PL.CharacterAutoLoads=false;PL.PlayerAdded:Connect(entra);PL.PlayerRemoving:Connect(sai);for _,p in PL:GetPlayers() do task.spawn(entra,p) end;game:BindToClose(function() for p in J do salva(p) end end)
local function maos(p,j) p:SetAttribute("mao",HS:JSONEncode(j.mao)) end
-- ---------- fornada
local function fecha(p,j,f) j.assa={t=0,c=0};f:SetAttribute("calor",0);f:SetAttribute("fase","assando");j.preso=true;passo(p) end
local function abre(p,j,f)
	local t=R.saida(j.assa.c);j.assa=nil;local a=j.forno[1];local b=j.forno[2] or a;j.forno={};local nova,r,pr,vaga=R.guarda(j.s,a,b,t);f:SetAttribute("tipo",t);f:SetAttribute("a",a);f:SetAttribute("b",b);f:SetAttribute("fase",t=="queimado" and "boom" or "saiu");aviso:FireAllClients("bicho",j.l,a,b,t,nova,r,pr,vaga or 0)
	if t=="queimado" then j.preso=false;passo(p);local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local hu=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if h and hu then aviso:FireClient(p,"voa") end end
	task.delay(t=="queimado" and 2.2 or 2.8,function() if J[p]~=j then return end;j.preso=false;passo(p);f:SetAttribute("fase","vazio");f:SetAttribute("a","");f:SetAttribute("b","");mostra(j);conta(p) end) end
-- ---------- toques
toque.OnServerEvent:Connect(function(p,ac,a) local j=J[p];if not j or type(ac)~="string" then return end;local t=os.clock();if t-(j.jan or 0)>1 then j.jan=t;j.q=0 end;j.q=(j.q or 0)+1;if j.q>24 then return end
	if ac=="calor" then if j.assa and t-(j.uc or 0)>=.055 then j.uc=t;j.assa.c=R.esquenta(j.assa.c) end
	elseif ac=="compra" then if (a=="vel" or a=="pot" or a=="zona" or a=="ren") and not j.assa and R.compra(j.s,a) then if a=="ren" then lote[j.l].B:ClearAllChildren() end;mostra(j);passo(p);conta(p);aviso:FireClient(p,"comprou",a) end
	elseif ac=="larga" then j.mao={};maos(p,j) elseif ac=="oi" then conta(p) end end)
-- ---------- volta do servidor
local ac,seg=0,0
RUN.Heartbeat:Connect(function(dt)
	ac+=dt;seg+=dt
	for p,j in J do local f=lote[j.l].f
		if j.assa then j.assa.t+=dt;j.assa.c=R.esfria(j.assa.c,dt);f:SetAttribute("calor",math.floor(j.assa.c*100+.5)/100);f:SetAttribute("resta",math.max(0,math.floor((R.TEMPO-j.assa.t)*10)/10));if j.assa.c>1 or j.assa.t>=R.TEMPO then abre(p,j,f) end end end
	if ac>=.1 then ac=0;for p,j in J do local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart");if h and not j.assa then local q=h.Position;local f=lote[j.l].f;j.cd-=.1
		if #j.mao<2 and j.cd<=0 then for o,s in soltas do if (s.x-q.X)^2+(s.z-q.Z)^2<20 and q.Y<14 then if s.zona<=j.s.zona then soltas[o]=nil;o:Destroy();table.insert(j.mao,s.k);maos(p,j);j.cd=.25;aviso:FireClient(p,"pegou",s.k);task.delay(rn:NextNumber(1.2,2.5),solta,s.zona) elseif os.clock()-(j.av or 0)>2.5 then j.av=os.clock();aviso:FireClient(p,"tranca",s.zona) end;break end end end
		local l=lote[j.l].c:PointToObjectSpace(q);if f:GetAttribute("fase")=="vazio" and math.abs(l.X)<14 and l.Z>-8 and l.Z<20 then
			if #j.mao>0 and #j.forno<2 and j.cd<=0 then local k=table.remove(j.mao,1);maos(p,j);table.insert(j.forno,k);f:SetAttribute("a",j.forno[1]);f:SetAttribute("b",j.forno[2] or "");j.cd=.3;aviso:FireAllClients("entrou",j.l,k,#j.forno) end
			if #j.forno>0 and #j.mao==0 and j.cd<=-.15 and (l.X^2+(l.Z-8)^2)<13 then fecha(p,j,f) end end end end end
	if seg>=1 then seg-=1;for p,j in J do local r=R.total(j.s);if r>0 then j.s.moedas+=r;conta(p) end;local st=p:FindFirstChild("leaderstats");if st then st.Money.Value=R.curto(j.s.moedas);st.Pets.Value=j.s.n end end end
end)
task.spawn(function() while true do task.wait(60);for p in J do task.spawn(salva,p) end end end)
