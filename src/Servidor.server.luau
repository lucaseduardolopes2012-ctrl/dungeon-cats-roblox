-- Dungeon Cats: servidor. Carrega os modelos, monta o Quintal, comanda monstros e rodadas.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService")
local C=require(RS:WaitForChild("Comum"));local D=C.D;local S=C.S
local ev=Instance.new("RemoteEvent");ev.Name="Ev";ev.Parent=RS
local foto=Instance.new("UnreliableRemoteEvent");foto.Name="Foto";foto.Parent=RS
local MODELOS=Instance.new("Folder");MODELOS.Name="Modelos";MODELOS.Parent=RS
local cena=Instance.new("Folder");cena.Name="Cena";cena.Parent=workspace
local gatos=Instance.new("Folder");gatos.Name="Gatos";gatos.Parent=workspace
PL.CharacterAutoLoads=false
-- ---------- modelos
local function acha(m,nomes) -- o importador às vezes muda o nome: aceita variações e o nome do pai
	local r={}
	for _,p in m:GetDescendants() do
		if p:IsA("MeshPart") then
			for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do
				local k=string.gsub(n,"_Node.*$","");k=string.gsub(k,"%.%d+$","");if k=="chao2" then k="chao" end
				if nomes[k] and not r[k] then r[k]=p;break end
			end
		end
	end
	return r
end
local function carrega(nome,id)
	local m
	for t=1,6 do
		local ok,e=pcall(function() m=IS:LoadAsset(id) end)
		if ok and m then break end
		warn("CARGA",nome,t,e);task.wait(t)
	end
	local pasta=Instance.new("Folder");pasta.Name=nome
	if m then
		local nomes=D.mapa[nome];local r=acha(m,nomes);local falta={}
		for k,q in nomes do
			if string.sub(k,1,1)=="_" then continue end
			local p=r[k]
			if p then
				local a=p.Size;p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
				p:SetAttribute("orig",a);if k=="capa" or k=="bigode" then pcall(function() p.DoubleSided=true end) end;p.Size=Vector3.new(math.max(.02,q.s[1]*S),math.max(.02,q.s[2]*S),math.max(.02,q.s[3]*S));p.CFrame=CFrame.new(C.vec(q.c)*S);p.Parent=pasta
			else table.insert(falta,k) end
		end
		if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end
		m:Destroy()
	end
	pasta.Parent=MODELOS
end
local prontos=0;local total=0
for nome,id in D.ids.modelos do total+=1;task.spawn(function() carrega(nome,id);prontos+=1 end) end
local t0=os.clock();while prontos<total and os.clock()-t0<60 do task.wait(.1) end
-- ---------- sala
local function parede(cx,cz,x,z,h) local p=Instance.new("Part");p.Anchored=true;p.Transparency=1;p.CanQuery=false;p.Size=Vector3.new(x*S,(h or 6)*S,z*S);p.CFrame=CFrame.new(cx*S,(h or 6)*S*.5,cz*S);p.Name="Parede";p.Parent=cena;return p end
local X,Z=C.X,C.Z
local piso=parede(0,0,60,60,1);piso.CFrame=CFrame.new(0,-.5*S,0);piso.Name="Piso"
parede(-X-.5,0,1,16);parede(X+.5,0,1,16);parede(0,Z+1.4,20,1);parede(-(X+1.3)*.5-.3,-Z-.5,X-.7,1);parede((X+1.3)*.5+.3,-Z-.5,X-.7,1)
local porta_=parede(0,-Z-.9,2.6,1);porta_.Name="FundoPortal"
for _,o in C.OBST do parede(o.x,o.z,o.hx*2,o.hz*2,o.h) end
local function poe(n,cf,e,sombra)
	local o=MODELOS:FindFirstChild("objetos") and MODELOS.objetos:FindFirstChild(n);if not o then return end
	local q=D.mapa.objetos[n];local p=o:Clone();p.Size=C.vec(q.s)*S*e;p.CFrame=cf*CFrame.new(C.vec(q.c)*S*e);p.CastShadow=sombra~=false;p.Parent=cena;return p
end
for _,q in D.sala.pecas do
	local n=string.sub(q[1],3);local bx=Vector3.new(q[5],q[6],q[7]);local by=Vector3.new(q[8],q[9],q[10]);local bz=Vector3.new(q[11],q[12],q[13]);local e=by.Magnitude
	poe(n,CFrame.fromMatrix(Vector3.new(q[2],q[3],q[4])*S,bx.Unit,by.Unit,bz.Unit),e,n~="velaf")
end
for _,o in C.OBST do poe(o.n,CFrame.new(o.x*S,0,o.z*S),.9) end
if MODELOS:FindFirstChild("chao") then
	for _,o in MODELOS.chao:GetChildren() do local p=o:Clone();p.CastShadow=false;p.Parent=cena end
end
for i,b in D.sala.brilhos do
	local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Size=Vector3.one*.2;p.Position=Vector3.new(b[1],b[2],b[3]+.25)*S;p.Name="Luz";p.Parent=cena
	local l=Instance.new("PointLight");l.Color=Color3.fromHex(b[4]);l.Brightness=b[5]*1.9;l.Range=math.min(60,(4.0+b[5])*S);l.Shadows=false;l.Parent=p
end
for i,b in D.sala.bulbos do
	local p=Instance.new("Part");p.Shape=Enum.PartType.Ball;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Material=Enum.Material.Neon;p.Size=Vector3.one*.62;p.Color=Color3.fromHex(b[4]);p.Position=Vector3.new(b[1],b[2],b[3])*S;p.Name="Bulbo";p.Parent=cena
end
cena:SetAttribute("pronta",true);workspace:SetAttribute("carregou",os.clock()-t0)
-- ---------- jogadores
local J={}
local function vivos() local r={};for p,j in J do if j.pronto and not j.caido and j.raiz and j.raiz.Parent then table.insert(r,j) end end;return r end
local function n_() local n=0;for _ in J do n+=1 end;return math.max(1,n) end
local function poeVidas(j,v) j.vidas=v;j.p:SetAttribute("vidas",v) end
local function nasce(j)
	if j.char then j.char:Destroy() end
	local m=C.montaGato(j.k,MODELOS);if not m then warn("sem gato",j.k);return end
	m.Name=j.p.Name;m:SetAttribute("gato",j.k);m:SetAttribute("dono",j.p.UserId)
	local h=Instance.new("Humanoid");h.RigType=Enum.HumanoidRigType.R15;h.RequiresNeck=false;h.BreakJointsOnDeath=false;h.AutomaticScalingEnabled=false;h.HipHeight=C.ALT-1.6;h.WalkSpeed=16;h.UseJumpPower=false;h.JumpHeight=5.2;h.AutoRotate=true;h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff;h.MaxHealth=1e6;h.Health=1e6
	for _,s in {Enum.HumanoidStateType.Climbing,Enum.HumanoidStateType.Swimming,Enum.HumanoidStateType.FallingDown,Enum.HumanoidStateType.Ragdoll} do h:SetStateEnabled(s,false) end
	h.Parent=m
	local i=j.vaga;m:PivotTo(CFrame.new(((i-1)%4-1.5)*1.2*S,C.ALT+.3,(Z-.6)*S));m.Parent=gatos;j.p.Character=m;j.char=m;j.raiz=m.PrimaryPart;j.hum=h
	pcall(function() j.raiz:SetNetworkOwner(j.p) end)
end
local function entra(p)
	if J[p] then return end
	local u={};for _,j in J do u[j.vaga]=true end
	local v=1;while u[v] do v+=1 end
	local j={p=p,vaga=v,k=C.ORDEM[(v-1)%#C.ORDEM+1],vidas=C.VIDAS,inv=0,cd=0,rev=0,caido=false,pronto=true,moedas=0};J[p]=j;poeVidas(j,C.VIDAS);p:SetAttribute("moedas",0);p:SetAttribute("gato",j.k);nasce(j)
end
PL.PlayerRemoving:Connect(function(p) local j=J[p];J[p]=nil;if j and j.char then j.char:Destroy() end end)
-- ---------- monstros
local mon={};local prox=0;local rodada=0;local fase="espera";local tempo=0;local itens={}
local rng=Random.new()
local function sorteia(longe)
	for _=1,60 do
		local q=Vector2.new(rng:NextNumber(-X+1,X-1),rng:NextNumber(-Z+.8,Z-.6));local ok=true
		for _,j in vivos() do if (C.P(j.raiz.Position)-q).Magnitude<longe then ok=false end end
		for _,o in C.OBST do if math.abs(q.X-o.x)<o.hx+.7 and math.abs(q.Y-o.z)<o.hz+.7 then ok=false end end
		if ok then return q end
	end
	return Vector2.new(0,-Z+1)
end
local function cria(k,p)
	prox+=1;local q=C.MON[k];local hp=q.hp*(1+.16*(rodada-1))*(1+.3*(n_()-1))
	local x={id=prox,k=k,p=p,d=Vector2.new(0,1),v=Vector2.zero,hp=hp,mx=hp,r=q.r,vel=q.vel*(1+.03*rodada),st="",t=rng:NextNumber(.6,1.6),nasc=.7,lado=rng:NextInteger(0,1)*2-1,emp=Vector2.zero}
	mon[x.id]=x;ev:FireAllClients("nasce",x.id,k,p.X,p.Y,hp);return x
end
local function comeca()
	rodada+=1;fase="luta";workspace:SetAttribute("rodada",rodada);workspace:SetAttribute("fase",fase)
	for _,i in itens do ev:FireAllClients("some",i.id) end
	itens={}
	ev:FireAllClients("rodada",rodada)
	task.delay(1.1,function()
		if fase~="luta" then return end
		local n=math.min(11,2+rodada+math.ceil((n_()-1)*1.5))
		for i=1,n do cria((i%3==0) and "borrifador" or "pepino",sorteia(2.6)) end
		tempo=0
	end)
	tempo=-3
end
local function limpou()
	fase="portal";workspace:SetAttribute("fase",fase);ev:FireAllClients("limpou",rodada)
	for i=1,2+n_() do
		prox+=1;local q=C.prende(Vector2.new(rng:NextNumber(-2.4,2.4),rng:NextNumber(-1.4,1.4)),.4);local it={id=prox,k=(i<=n_()) and "coracao" or "moeda",p=q};itens[it.id]=it;ev:FireAllClients("item",it.id,it.k,q.X,q.Y)
	end
end
local function fere(x,d,e,quem)
	if x.hp<=0 or x.nasc>.3 then return end
	x.hp-=d;x.emp+=e;ev:FireAllClients("dano",x.id,d,quem and quem.UserId or 0,x.hp/x.mx)
	if x.hp<=0 then mon[x.id]=nil;ev:FireAllClients("morre",x.id,x.p.X,x.p.Y,e.X,e.Y) end
end
local function golpe(j,ax,az)
	local a=Vector2.new(ax,az);if a.Magnitude<.1 or a.Magnitude>2 or j.caido then return end
	a=a.Unit;local q=C.GATOS[j.k];local t=os.clock();if t<j.cd then return end
	j.cd=t+q.cd*.85;local p=C.P(j.raiz.Position);ev:FireAllClients("golpe",j.p.UserId,a.X,a.Y)
	task.delay(.07,function()
		for _,x in mon do
			local w=x.p-p;local l=w.Magnitude
			if l<q.al+x.r and (l<.7 or a:Dot(w/math.max(l,.01))>.30) then fere(x,q.dano*rng:NextNumber(.9,1.1),(l>.05 and w/l or a)*4.6,j.p) end
		end
	end)
end
local function machuca(j)
	if j.caido or os.clock()<j.inv or fase~="luta" then return end
	j.inv=os.clock()+1;poeVidas(j,j.vidas-1);ev:FireAllClients("ai",j.p.UserId)
	if j.vidas<=0 then
		j.caido=true;j.rev=0;j.p:SetAttribute("caido",true);if j.hum then j.hum.WalkSpeed=9 end
		if #vivos()==0 then
			fase="fim";workspace:SetAttribute("fase",fase);ev:FireAllClients("fim",rodada)
			task.delay(4,function()
				for id in mon do ev:FireAllClients("some",id) end
				mon={};rodada=0
				for _,q in J do q.caido=false;q.p:SetAttribute("caido",false);poeVidas(q,C.VIDAS);nasce(q) end
				comeca()
			end)
		end
	end
end
ev.OnServerEvent:Connect(function(p,n,a,b)
	if n=="pronto" then
		entra(p)
		for _,x in mon do ev:FireClient(p,"nasce",x.id,x.k,x.p.X,x.p.Y,x.mx) end
		for _,i in itens do ev:FireClient(p,"item",i.id,i.k,i.p.X,i.p.Y) end
		if fase=="espera" then fase="ja";task.delay(1.5,comeca) end
		return
	end
	local j=J[p];if not j or not j.raiz or not j.raiz.Parent then return end
	if n=="golpe" and typeof(a)=="number" and typeof(b)=="number" and a==a and b==b then golpe(j,a,b)
	elseif n=="ai" then machuca(j)
	elseif n=="gato" and typeof(a)=="string" and C.GATOS[a] and fase~="fim" and a~=j.k then
		local cf=j.raiz.CFrame;j.k=a;p:SetAttribute("gato",a);nasce(j);if j.char then j.char:PivotTo(cf) end
	end
end)
-- ---------- cabeça dos monstros
local function alvo(x) local m,b=nil,1e9;for _,j in vivos() do local l=(C.P(j.raiz.Position)-x.p).Magnitude;if l<b then b=l;m=j end end;return m,b end
local function pensa(x,d)
	if x.nasc>0 then x.nasc-=d;return end
	x.emp=x.emp:Lerp(Vector2.zero,math.min(1,d*7));local j,l=alvo(x);local mv=Vector2.zero
	x.t-=d
	if x.st=="pulo" then
		x.u=math.min(1,x.u+d/x.T);x.p=x.a:Lerp(x.b,x.u)
		if x.u>=1 then x.st="";x.t=rng:NextNumber(.8,1.7);ev:FireAllClients("pousa",x.id,x.p.X,x.p.Y,1.05) end
		return
	end
	if x.st=="mira" then
		if x.t<=0 then
			if x.k=="pepino" then x.st="pulo";x.u=0;x.a=x.p;x.b=x.alvo;x.T=.46;ev:FireAllClients("pula",x.id,x.a.X,x.a.Y,x.b.X,x.b.Y,x.T)
			else
				x.st="";x.t=rng:NextNumber(1.7,2.6);if j then local w=(C.P(j.raiz.Position)-x.p);if w.Magnitude>.1 then x.d=w.Unit end end
				ev:FireAllClients("tiro",x.id,x.p.X,x.p.Y,x.d.X,x.d.Y,rodada>=3 and 5 or 3)
			end
		end
		x.p=C.prende(x.p+x.emp*d,x.r);return
	end
	if j then
		local w=C.P(j.raiz.Position)-x.p;local u=l>.01 and w/l or Vector2.new(0,1);x.d=x.d:Lerp(u,math.min(1,d*8));if x.d.Magnitude>.01 then x.d=x.d.Unit end
		if x.k=="pepino" then
			mv=u*x.vel
			if x.t<=0 and l<4.2 then x.st="mira";x.t=.42;local b=C.prende(x.p+u*math.min(l+.3,3.3),x.r);x.alvo=b;ev:FireAllClients("aviso",x.id,b.X,b.Y,1.05,.88) end
		else
			local q=(l>3.6 and 1) or (l<2.6 and -1) or 0;mv=u*q*x.vel+Vector2.new(-u.Y,u.X)*x.lado*x.vel*.6
			if x.t<=0 then x.st="mira";x.t=.45;ev:FireAllClients("mira",x.id);x.lado=-x.lado end
		end
	end
	for _,y in mon do if y~=x then local w=x.p-y.p;local q=w.Magnitude;if q<x.r+y.r and q>.01 then mv+=w/q*2 end end end
	x.p=C.prende(x.p+(mv+x.emp)*d,x.r)
end
local tf=0
RUN.Heartbeat:Connect(function(d)
	d=math.min(d,.1);tempo+=d
	if fase=="luta" then
		for _,x in mon do pensa(x,d) end
		if tempo>.5 and next(mon)==nil then limpou() end
	elseif fase=="portal" then
		for _,j in vivos() do
			local p=C.P(j.raiz.Position)
			if math.abs(p.X)<1.0 and p.Y<-Z+.75 then
				fase="muda";ev:FireAllClients("muda");for _,q in J do if q.caido then q.caido=false;q.p:SetAttribute("caido",false);poeVidas(q,3);if q.hum then q.hum.WalkSpeed=16 end end end
				task.delay(.45,function() for _,q in J do if q.char then q.char:PivotTo(CFrame.new(((q.vaga-1)%4-1.5)*1.2*S,C.ALT+.2,(Z-.6)*S)) end end end)
				task.delay(1,comeca);break
			end
			for id,i in itens do
				if (i.p-p).Magnitude<.75 and (i.k=="moeda" or j.vidas<C.VIDAS) then
					itens[id]=nil;ev:FireAllClients("pega",id,j.p.UserId)
					if i.k=="moeda" then j.moedas+=1;j.p:SetAttribute("moedas",j.moedas) else poeVidas(j,math.min(C.VIDAS,j.vidas+1)) end
				end
			end
		end
	end
	for _,j in J do -- levantar amigo
		if j.caido and j.raiz and j.raiz.Parent then
			local perto=false;for _,q in vivos() do if (q.raiz.Position-j.raiz.Position).Magnitude<1.7*S then perto=true end end
			j.rev=math.clamp(j.rev+(perto and d/2.6 or -d*.4),0,1);local a=math.floor(j.rev*20)/20;if j.p:GetAttribute("rev")~=a then j.p:SetAttribute("rev",a) end
			if j.rev>=1 then j.caido=false;j.rev=0;j.inv=os.clock()+2;poeVidas(j,2);j.p:SetAttribute("caido",false);if j.hum then j.hum.WalkSpeed=16 end;ev:FireAllClients("levanta",j.p.UserId) end
		end
	end
	tf+=d
	if tf>1/15 then
		tf=0;local L={};for _,x in mon do table.insert(L,x) end
		local b=buffer.create(#L*12)
		for i,x in L do local o=(i-1)*12;buffer.writeu16(b,o,x.id%65536);buffer.writei16(b,o+2,x.p.X*1000);buffer.writei16(b,o+4,x.p.Y*1000);buffer.writei16(b,o+6,x.d.X*1000);buffer.writei16(b,o+8,x.d.Y*1000);buffer.writeu8(b,o+10,math.clamp(x.hp/x.mx,0,1)*255);buffer.writeu8(b,o+11,x.st=="mira" and 1 or (x.st=="pulo" and 2 or 0)) end
		if #L>0 then foto:FireAllClients(b) end
	end
end)
workspace:SetAttribute("rodada",0);workspace:SetAttribute("fase",fase);workspace:SetAttribute("servidor",true)
-- ---------- diário: erros e quadros por segundo dos aparelhos, para eu consertar de longe (sem nenhum dado pessoal)
do
	local DS;pcall(function() DS=game:GetService("DataStoreService"):GetDataStore("diario") end)
	local L={"carga "..tostring(workspace:GetAttribute("carregou"))};local mudou=true
	local function nota(s) if #L<120 then table.insert(L,string.sub(tostring(s),1,240));mudou=true end end
	for _,f in MODELOS:GetChildren() do local n,ex=0,"";for _,p in f:GetChildren() do n+=1;if n==1 then local a=p:GetAttribute("orig");ex=p.Name.." "..tostring(a) end end;nota(f.Name.." pecas="..n.." "..ex) end
	game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError or t==Enum.MessageType.MessageWarning then nota("S "..m) end end)
	local vezes={};ev.OnServerEvent:Connect(function(p,n,a) if n=="diario" and typeof(a)=="string" then vezes[p]=(vezes[p] or 0)+1;if vezes[p]<40 then nota("C "..a) end end end)
	task.spawn(function() while true do task.wait(12);if mudou and DS and not RUN:IsStudio() and not workspace:GetAttribute("ensaio") then mudou=false;pcall(function() DS:SetAsync("ultimo",table.concat(L,"\n")) end) end end end)
end
