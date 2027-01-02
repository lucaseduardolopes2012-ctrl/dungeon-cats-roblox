--!nonstrict
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local HS=game:GetService("HttpService");local DSS=game:GetService("DataStoreService")
local X=require(RS:WaitForChild("Xadrez"));local R=require(RS:WaitForChild("Regras"));local D=HS:JSONDecode(require(RS:WaitForChild("Dados")));local V,CF,ANG=Vector3.new,CFrame.new,CFrame.Angles
local REM=Instance.new("Folder");REM.Name="Remotos";local pede=Instance.new("RemoteEvent");pede.Name="Pede";pede.Parent=REM;local aviso=Instance.new("RemoteEvent");aviso.Name="Aviso";aviso.Parent=REM;local EST=Instance.new("Folder");EST.Name="Mesas";EST.Parent=RS;REM.Parent=RS
local MOD=Instance.new("Folder");MOD.Name="Modelos";MOD.Parent=RS;local MAPA=Instance.new("Folder");MAPA.Name="Mapa";MAPA.Parent=workspace
-- ---------- modelos
local function limpo(n) return (string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","")) end
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome;local falta=0
	if m then local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=limpo(n);if D.mapa[nome][k] and not r[k] then r[k]=p;break end end end end
		for k,q in D.mapa[nome] do local p=r[k];if p and nome~="mundo" and nome~="praca" then local ok,n=pcall(function() return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(p.MeshId),{RenderFidelity=Enum.RenderFidelity.Precise,CollisionFidelity=Enum.CollisionFidelity.Box}) end);if ok and n then p=n end end;if p then for _,x in p:GetChildren() do x:Destroy() end;p.Name=k;p.TextureID="";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=V(q.s[1],q.s[2],q.s[3]):Max(V(.02,.02,.02));p.CFrame=CF(q.c[1],q.c[2],q.c[3]);p.Material=Enum.Material.SmoothPlastic;p.Parent=pasta else falta+=1;warn("FALTOU",nome,k) end end;m:Destroy() else falta=-1 end
	pasta:SetAttribute("falta",falta);pasta.Parent=MOD
end
-- ---------- mundo
local function bloco(n,s,c,cor,mt,f) local p=Instance.new("Part");p.Name=n;p.Size=s;p.CFrame=c;p.Color=Color3.fromHex(cor);p.Material=mt or Enum.Material.SmoothPlastic;p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;if f then f(p) end;p.Parent=MAPA;return p end
local CORM={a="#ff6d10",b="#8a4fd0",c="#f4e6ff",o="#ffc23e",g="#5fe0ff",w="#ffffff",d="#241008",m="#6b3a1c",s="#dfe8f2",j="#7fe9ff"}
local function objeto(pre,cf,e,cores,solido) local L={};for nome,mp in D.mapa do for k,q in mp do if string.sub(k,1,#pre+1)==pre.."_" and #k==#pre+2 then local g=MOD:FindFirstChild(nome);local o=g and g:FindFirstChild(k);if o then local p=o:Clone();local ch=string.sub(k,-1);p.Size=o.Size*e;p.CFrame=cf*CF(V(q.c[1],q.c[2],q.c[3])*e);p.Color=Color3.fromHex((cores and cores[ch]) or CORM[ch] or "#ffffff");if ch=="g" or ch=="j" then p.Material=Enum.Material.Neon;p.Color=p.Color:Lerp(Color3.new(),.25) end;if solido then p.CanCollide=true;p.CanQuery=true end;p.Parent=MAPA;L[#L+1]=p end end end end;return L end
local function luz(p,cor,r,b) local l=Instance.new("PointLight");l.Color=Color3.fromHex(cor);l.Range=r;l.Brightness=b;l.Shadows=false;l.Parent=p end
local LAR={a="#ff6d10",b="#d94308",c="#ffe3b8",o="#ffb52e",g="#ffcf3a",j="#7fe9ff"};local AZU={a="#1f6bff",b="#1238c8",c="#dbe7ff",o="#a9c0f5",g="#3fd0ff",j="#ff8fc0"}
local function piso()
	local CY=function(p) p.Shape=Enum.PartType.Cylinder end;local de=ANG(0,0,math.pi/2);local MT=Enum.Material
	bloco("Grama",V(4,460,460),CF(0,-2.3,0)*de,"#58a83a",nil,CY);bloco("Calcada",V(4,124,124),CF(0,-2.2,0)*de,"#4c9632",nil,CY);bloco("Aro",V(4,92,92),CF(0,-2.14,0)*de,"#a8703f",nil,CY);bloco("Aro",V(4,89,89),CF(0,-2.1,0)*de,"#dcc096",nil,CY);bloco("Aro",V(4,70,70),CF(0,-2.06,0)*de,"#a8703f",nil,CY)
	bloco("Rua",V(18,4,70),CF(0,-2.12,76),"#dcc096")
	for i=1,32 do local a=i/32*math.pi*2;bloco("Muro",V(13,60,2),CF(math.sin(a)*58,28,math.cos(a)*58)*ANG(0,a,0),"#ffffff",nil,function(p) p.Transparency=1;p.CastShadow=false end) end
	local s=Instance.new("SpawnLocation");s.Size=V(12,1,7);s.CFrame=CF(0,-.5,23);s.Transparency=1;s.Anchored=true;s.CanCollide=true;s.Neutral=true;s.Duration=0;s.Parent=MAPA;for _,x in s:GetChildren() do x:Destroy() end
	bloco("Palco",V(3.3,20.9,20.9),CF(0,0,0)*de,"#ffffff",nil,function(p) CY(p);p.Transparency=1;p.CastShadow=false end);bloco("Degrau",V(1.66,23.8,23.8),CF(0,0,0)*de,"#ffffff",nil,function(p) CY(p);p.Transparency=1;p.CastShadow=false end)
end
piso()
local PADS={};for i,m in R.MESAS do PADS[i]={};bloco("Mesa",V(11.2,R.ALT,11.2),CF(m.x,R.ALT/2-.1,m.z),"#ffffff",nil,function(p) p.Transparency=1;p.CastShadow=false end)
	for _,c in {"w","b"} do local s=c=="w" and 1 or -1;local b=Instance.new("Seat");b.Name="Assento";b.Size=V(2.6,.3,2.4);b.CFrame=CF(m.x,2.02,m.z+s*R.CAD)*ANG(0,c=="w" and 0 or math.pi,0);b.Transparency=1;b.Anchored=true;b.CanTouch=false;b.Parent=MAPA;local pr=Instance.new("ProximityPrompt");pr.ActionText="Jogar / Play";pr.ObjectText=c=="w" and "Brancas / White" or "Pretas / Black";pr.HoldDuration=0;pr.MaxActivationDistance=7;pr.RequiresLineOfSight=false;pr.Parent=b;PADS[i][c]=b end end
local PODIO={}
local function enfeita()
	local E=R.E;for i,m in R.MESAS do objeto("mesap",CF(m.x,R.ALT-3,m.z),1,{c="#efe3cf",b="#8a4fd0"});for c=0,7 do for l=0,7 do bloco("Casa",V(4*E,.12,4*E),CF(m.x+(c*4-14)*E,R.ALT-.06+.02,m.z+(14-l*4)*E),(c+l)%2==0 and "#8a5a34" or "#fbeccb",Enum.Material.SmoothPlastic) end end
		for s=-1,1,2 do objeto("cadeira",CF(m.x,0,m.z+s*R.CAD)*ANG(0,s==1 and math.pi or 0,0),1,{m="#a8622c"}) end end
	-- chao de xadrez gigante, redondo
	local CR,OU="#f0dfc0","#f2ae2c";local cs=MOD.mundo:FindFirstChild("casa_c");for x=-7,7 do for z=-7,7 do if math.sqrt(x*x+z*z)*6<33 then local p=cs:Clone();p.Name="Piso";p.Size=V(5.93,.3,5.93);p.CFrame=CF(x*6,-.13,z*6);p.Color=Color3.fromHex((x+z)%2==0 and "#ecd9b4" or "#c9803f");p.CastShadow=false;p.Parent=MAPA end end end
	local function fosco(L,cor) for _,p in L do if p.Material==Enum.Material.Neon then p.Material=Enum.Material.SmoothPlastic;if cor then p.Color=Color3.fromHex(cor) end end end;return L end
	local function rot(i,n,r,g) local a=i/n*math.pi*2;return CF(math.sin(a)*r,0,math.cos(a)*r)*ANG(0,a+(g or 0),0) end
	fosco(objeto("palcao",CF(0,0,0),.72,{c=CR,o=OU,a="#6f35c0",g="#ff4f6b"}),"#ff4f6b")
	objeto("portico",CF(0,0,37),.9,{a="#f0661a",b="#3a1c66",c=CR,o=OU,d="#3a1c66"});for _,x in {-9.5,9.5} do bloco("Torre",V(4.5,16,4.5),CF(x,8,37),"#ffffff",nil,function(p) p.Transparency=1;p.CastShadow=false end) end
	-- os dois exercitos em volta da praca, olhando pro palco
	for lado=-1,1,2 do local pal=lado<0 and LAR or AZU;for i,t in {"r","n","b","q","k"} do local a=lado*math.rad(70+(i-1)*15.5);local b=CF(math.sin(a)*37,0,math.cos(a)*37)*ANG(0,a+math.pi,0);objeto("pedra",b,.9,{c=CR,o=OU,a=pal.a},true);fosco(objeto(t.."_l",b*CF(0,3.06,0),1.15,pal)) end end
	-- barracas: loja e robos, com atendente, na frente de quem nasce
	for _,q in {{-1,"q",{a="#f0488f",b="#8a2c6c",c=CR,o="#f0488f",g="#ffd23a"},"Loja"},{1,"r",{a="#3a90e8",b="#234a9a",c=CR,o="#3a90e8",g="#ffd23a"},"Robos"}} do local b=CF(R.LOJA.x*q[1],0,R.LOJA.z)*ANG(0,-q[1]*R.LOJA.a,0);fosco(objeto("tenda",b,.85,q[3],true));fosco(objeto(q[2].."_l",b*CF(0,.6,-.5),.8,q[1]<0 and LAR or AZU));bloco(q[4],V(2,2,2),b*CF(0,3.5,4.4),"#ffffff",nil,function(p) p.Transparency=1;p.CanCollide=false;p.CastShadow=false end) end
	-- podio dos campeoes, atras do palco
	local pd=CF(0,0,-41);objeto("podio",pd,1,{c=CR,o=OU,a="#6f35c0"},true);local OURO={a="#f7b52e",b="#d98f16",c="#ffe9a8",o="#ffd860",g="#ff4f6b"};for i,q in {{"k",0,5.3},{"q",-6.2,3.7},{"n",6.2,2.6}} do PODIO[i]={cf=pd*CF(q[2],q[3],0)*ANG(0,math.pi,0),pecas=fosco(objeto(q[1].."_l",pd*CF(q[2],q[3],0),.8,OURO))} end
	-- verde
	for _,x in {-8,8} do for z=44,54,10 do objeto("topia",CF(x,0,z),.95,{c=CR,o=OU,a="#469e2e",b="#6fc945",g="#ff5f8f"},true) end end
	for i=0,19 do local a=(i+.5)/20*math.pi*2;local r=50+(i*7)%6;if math.cos(a)>.72 then continue end;objeto("arvore",CF(math.sin(a)*r,-.2,math.cos(a)*r)*ANG(0,i*1.7,0),.72+(i%4)*.13,{a=({"#55b534","#74cc48","#f585b4","#4aa82e"})[i%4+1],b=({"#3b8f22","#4da82c","#dc5f96","#35821d"})[i%4+1],m="#7a4a2a"}) end
	for i=1,7 do local b=rot(i,8,45.5,0);if i~=4 then objeto("canteiro",b,.85,{c=CR,a="#55b534",b="#3b8f22",o=i%2==0 and "#ff5f8f" or "#ffd23a",g="#ffffff"},true) end end
	for i=0,7 do fosco(objeto("poste",rot(i+.25,8,43),.95,{d="#3a1c66",g="#ffe9ae"}));local m=(i+.75)/8*math.pi*2;if math.abs(math.cos(m))<.9 then objeto("bandeira",CF(math.sin(m)*43*.924,11.8,math.cos(m)*43*.924)*ANG(0,m,0),.78,{c="#ffffff",a="#f0661a",b="#7a3fd0",o="#ffd23a",g="#3a90e8"}) end end
	for _,p in MAPA:GetDescendants() do if p:IsA("BasePart") and p.Material==Enum.Material.Neon then p.Material=Enum.Material.SmoothPlastic end end
	local CS={{"#ef7a55","#a83a26","#f5e6cc","#ffd23a"},{"#5fb4f0","#2a62b0","#f2f5fa","#ff6b7d"},{"#f2c04e","#b8681f","#f8edd2","#3fa890"},{"#a085ee","#5a38ae","#f2e8f8","#ffb03a"},{"#74cf90","#258a54","#f0f8f0","#ff8f6b"},{"#f58fb4","#ae3a6a","#faecf2","#5fb4f0"}}
	for i=0,13 do local a=(i+.5)/14*math.pi*2;if math.cos(a)>.94 then continue end;local q=CS[i%6+1];local n=i%3==1 and "casinha" or "predio";fosco(objeto(n,CF(math.sin(a)*76,-.3,math.cos(a)*76)*ANG(0,a+math.pi,0),1.25,{a=q[1],b=q[2],c=q[3],o=q[4],g="#ffe9a8",m="#7a4a2a"}),"#a8d8f5") end
	for i=1,12 do local a=i/12*math.pi*2+i;local r=220+(i*37)%120;for _,p in objeto("nuvem",CF(math.sin(a)*r,90+(i*23)%50,math.cos(a)*r)*ANG(0,a,0),2+(i%3)*.7) do p.Color=Color3.fromHex("#ffffff");p.CastShadow=false end end
end
-- ---------- podio com a skin dos tres primeiros. vaga vazia fica com a peca dourada
local MEDALHA={"#ffc02e","#cfd6e6","#e08a4a"};local DANCA={"507771019","507770239","507770453"}
local function podio(T) for i=1,3 do local v=PODIO[i];if not v then return end;local q=T[i];local id=q and q.id
	if v.id~=id then v.id=id;if v.m then v.m:Destroy();v.m=nil end;v.t=nil;for _,p in v.pecas do p.Parent=MAPA end
		if id then local ok,m=pcall(function() return PL:CreateHumanoidModelFromDescription(PL:GetHumanoidDescriptionFromUserId(id),Enum.HumanoidRigType.R15) end)
			if ok and m and v.id==id then local h=m:FindFirstChildOfClass("Humanoid");m.Name="Top"..i;h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff;for _,x in m:GetDescendants() do if x:IsA("BasePart") then x.CanCollide=false;x.CanQuery=false;x.CanTouch=false elseif x:IsA("LuaSourceContainer") then x:Destroy() end end
				m:ScaleTo(1.55);m.PrimaryPart.Anchored=true;local _,z=m:GetBoundingBox();local pe=h.HipHeight+m.PrimaryPart.Size.Y/2;m.PrimaryPart.CFrame=v.cf*CF(0,pe+.18,0);m.Parent=MAPA;for _,p in v.pecas do p.Parent=nil end;v.m=m
				pcall(function() local a=Instance.new("Animation");a.AnimationId="rbxassetid://"..DANCA[i];local k=(h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h)):LoadAnimation(a);k.Looped=true;k.Priority=Enum.AnimationPriority.Action;k:Play() end)
				local b=Instance.new("BillboardGui");b.Size=UDim2.new(6.4,0,2.3,0);b.StudsOffsetWorldSpace=V(0,z.Y/2+1.4,0);b.LightInfluence=0;b.MaxDistance=130;b.Adornee=m.PrimaryPart;v.t={};local F="rbxasset://fonts/families/Montserrat.json"
				for k,c in {{0,.56,MEDALHA[i],Font.new(F,Enum.FontWeight.Heavy,Enum.FontStyle.Italic)},{.58,.38,"#ffffff",Font.new(F,Enum.FontWeight.Bold)}} do local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=UDim2.fromScale(0,c[1]);t.Size=UDim2.fromScale(1,c[2]);t.TextScaled=true;t.TextColor3=Color3.fromHex(c[3]);t.FontFace=c[4];local u=Instance.new("UIStroke");u.Color=Color3.fromHex("#15111a");u.Thickness=3;u.Parent=t;t.Parent=b;v.t[k]=t end;b.Parent=m
			else if ok and m then m:Destroy() else warn("PODIO",id,m) end;if v.id==id then v.id=nil end end end end
	if v.t and q then v.t[1].Text=i.."º "..q.nome;v.t[2].Text=q.v..(q.v==1 and " vitória" or " vitórias") end end end
-- ---------- jogadores
local J={};local DS,RK;pcall(function() DS=DSS:GetDataStore("ripchess1") end);pcall(function() RK=DSS:GetOrderedDataStore("ripvitorias1") end)
local agora=function() return workspace:GetServerTimeNow() end
local function manda(p,...) if typeof(p)=="Instance" and p.Parent then aviso:FireClient(p,...) end end
local function lista(T,n) local L={};for i=1,n do if T[i] then L[#L+1]=i end end;return L end
local function conta(p) local s=J[p] and J[p].s;if not s then return end;manda(p,"eu",{g=s.g,v=s.v,C=lista(s.C,#R.COR),R=lista(s.R,#R.REC),A=lista(s.A,#R.ATQ),c=s.c,r=s.r,a=s.a,curta=s.curta,tut=s.tut,mi=s.mi,sq=s.sq,pn=s.pd.n,pego=s.pd.d==R.dia(),xp=s.xp,gd=R.gratis(),tn=s.tp.n,tt=s.tp.t,cv=J[p].conv~=nil});p:SetAttribute("liga",R.liga(s.xp));p:SetAttribute("sq",s.sq);local L=p:FindFirstChild("leaderstats");if L then L["Vitórias"].Value=s.v;if L:FindFirstChild("Liga") then L.Liga.Value=R.LIGA[R.liga(s.xp)].n[2] end end end
-- pontos da liga, funil de novato e golpe que vale agora
local function ponto(p,n) local s=J[p] and J[p].s;if not s then return end;local a=R.liga(s.xp);s.xp+=n;local b=R.liga(s.xp);for i=a+1,b do s.g+=R.LIGA[i].g;manda(p,"subiu",i,R.LIGA[i].g) end end
local AN=game:GetService("AnalyticsService");local PASSO={"Entrou","Comecou a aula","Primeiro corte","Terminou a aula","Comecou partida","Terminou partida"};local function funil(p,n) local j=J[p];if not j or not j.novo or (j.fu or 0)>=n then return end;j.fu=n;pcall(function() AN:LogOnboardingFunnelStepEvent(p,n,PASSO[n]) end) end
local function golpeDe(s) return R.pode(s,s.a) and R.ATQ[s.a].k or "" end
local function guarda(p) local j=J[p];if not j or not j.ok or not DS then return false end;local s=j.s;local c=table.clone(s);c.C=lista(s.C,#R.COR);c.R=lista(s.R,#R.REC);c.A=lista(s.A,#R.ATQ);local foi=pcall(function() DS:SetAsync("j"..p.UserId,c) end);if RK and s.v>0 then pcall(function() RK:SetAsync(tostring(p.UserId),s.v) end) end;return foi end
local function missao(p,k,n) local s=J[p] and J[p].s;if not s then return end;local d=R.dia();if s.mi.d~=d then s.mi={d=d,c=0,j=0,v=0,ok={}} end;if not k then return end;s.mi[k]+=n or 1;for i,q in R.MISSOES do if q.k==k and s.mi[k]>=q.n and not table.find(s.mi.ok,i) then table.insert(s.mi.ok,i);s.g+=q.g;manda(p,"missao",i) end end end
-- ---------- mesas
local function todos(...) aviso:FireAllClients(...);if _G.espia then task.spawn(_G.espia,...) end end
local M={};for i=1,#R.MESAS do local c=Instance.new("Configuration");c.Name="m"..i;c.Parent=EST;M[i]={i=i,c=c,est="livre",pr={},n=0} end
local MUDA
local function nome(q) return q=="bot" and "BOT" or q and q.DisplayName or "" end
local function mostra(m) local c=m.c;c:SetAttribute("est",m.est);c:SetAttribute("w",nome(m.w));c:SetAttribute("b",nome(m.b));c:SetAttribute("wi",typeof(m.w)=="Instance" and m.w.UserId or 0);c:SetAttribute("bi",typeof(m.b)=="Instance" and m.b.UserId or 0);c:SetAttribute("cw",m.cw or 1);c:SetAttribute("cb",m.cb or 2);c:SetAttribute("t",m.j and table.concat(m.j.t,",") or "");c:SetAttribute("vez",m.j and m.j.v or "w");c:SetAttribute("prazo",m.prazo or 0);c:SetAttribute("nivel",m.nivel or 0);c:SetAttribute("aula",m.aula and (m.j and #m.j.h+1 or 1) or 0);if MUDA then MUDA(m) end end
local avisos;local ranking;local amigos
local function outro(c) return c=="w" and "b" or "w" end
local function dele(p) local j=J[p];if j and j.mesa then return M[j.mesa],j.cor end end
local function solta(p) local j=J[p];if not j then return end;j.mesa=nil;j.cor=nil;local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if h then h.JumpHeight=7.2;h.JumpPower=50;h.Sit=false;h:ChangeState(Enum.HumanoidStateType.Jumping) end end
local function prende(p,i,cor) local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local b=PADS[i][cor];if h and h.Health>0 then task.spawn(function() if h.SeatPart and h.SeatPart~=b then h.Sit=false;task.wait(.15) end;h.JumpHeight=0;h.JumpPower=0;c:PivotTo(b.CFrame*CF(0,2.5,0));b.Disabled=false;b:Sit(h) end) end end
function avisos(m) for c,b in PADS[m.i] do b.ProximityPrompt.Enabled=(m.est=="livre" or m.est=="espera") and m[c]==nil end end
-- o corpo do robo, sentado na frente do jogador
MUDA=avisos
local BOTS={};local function corpo(m,c) if BOTS[m.i] then BOTS[m.i]:Destroy();BOTS[m.i]=nil end;if not c then return end;local n=m.n;local ok,b=pcall(function() local d=Instance.new("HumanoidDescription");local cr=Color3.fromHex(({"#5ed12a","#ffb03a","#ff4f6b"})[m.nivel or 1]);for _,k in {"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"} do (d::any)[k]=k=="HeadColor" and Color3.fromHex("#e9e2f5") or string.find(k,"Arm") and Color3.fromHex("#c9bfe0") or cr end;return PL:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) end);if not ok or not b then warn("CORPO",b);return end
	if m.n>n+1 or m[c]~="bot" then b:Destroy();return end;b.Name="Bot";local h=b:FindFirstChildOfClass("Humanoid");h.DisplayName="BOT";h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;local s=PADS[m.i][c];b:PivotTo(s.CFrame*CF(0,2.3,0));b.Parent=MAPA;BOTS[m.i]=b;s:Sit(h);local a=Instance.new("Animation");a.AnimationId="rbxassetid://2506281703";pcall(function() local t=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h);local k=t:LoadAnimation(a);k.Looped=true;k:Play() end) end
local acaba,vezDe
local function cores(m) local function q(x,d) return typeof(x)=="Instance" and J[x] and J[x].s.c or d end;m.cw=q(m.w,1);m.cb=q(m.b,2);if m.w=="bot" then m.cw=m.cb==1 and 2 or 1 elseif m.b=="bot" then m.cb=m.cw==2 and 1 or 2 elseif m.cw==m.cb then m.cb=m.cw==2 and 1 or 2 end end
local function comeca(m) m.j=m.aula and R.aula() or X.novo();m.n+=1;m.est="jogo";m.de={};m.pr={};m.cmb={w=0,b=0};cores(m);for _,c in {"w","b"} do if typeof(m[c])=="Instance" then funil(m[c],m.aula and 2 or 5) end end;m.prazo=m.aula and 0 or agora()+R.TEMPO+4;mostra(m);todos("inicio",m.i);local n=m.n;if not BOTS[m.i] then for _,c in {"w","b"} do if m[c]=="bot" then task.spawn(corpo,m,c) end end end;task.delay(m.aula and .6 or 2.9,function() if m.n==n then vezDe(m) end end) end
local function humano(m) local L={};for _,c in {"w","b"} do if typeof(m[c])=="Instance" then L[#L+1]=m[c] end end;return L end
local function libera(m) corpo(m,nil);m.est="livre";m.j=nil;m.w=nil;m.b=nil;m.nivel=nil;m.aula=nil;m.prazo=nil;m.n+=1;mostra(m) end
function acaba(m,venc,motivo) -- venc "w","b" ou nil
	if m.est~="jogo" then return end;m.est="fim";m.n+=1;m.de={};m.prazo=nil;mostra(m)
	for _,c in {"w","b"} do local p=m[c];if typeof(p)=="Instance" and J[p] then local s=J[p].s;local g=0;if m.aula then g=venc==c and not s.tut and R.PREMIO or 0;if venc==c then funil(p,4) end;s.tut=true;s.g+=g;if g>0 then ponto(p,40) end;manda(p,"fim",m.i,venc==c and "ganhou" or "perdeu",venc==c and "aula" or motivo,g);conta(p);continue end;s.n+=1;local cont=m.j and m.j.lances or 99;if venc==c then s.v+=1;g=m[outro(c)]=="bot" and R.GANHA[m.nivel or 1] or (#(m.j and m.j.h or {})>=6 and R.GANHA.pvp or 20) elseif not venc then g=R.EMPATE end;s.g+=g;ponto(p,g);funil(p,6);local o=m[outro(c)];if typeof(o)=="Instance" and g>20 then local u=o.UserId;local nm=o.DisplayName;task.spawn(function() if amigos(p,u) and J[p] then local e=math.floor(g/2);J[p].s.g+=e;manda(p,"amigo",nm,e);conta(p) end end) end;s.sq=venc==c and s.sq+1 or 0;missao(p,"j");if venc==c then missao(p,"v");task.spawn(function() guarda(p);task.wait(3);ranking() end) end;manda(p,"fim",m.i,venc==c and "ganhou" or venc and "perdeu" or "empate",motivo,g);conta(p) end end
end
local function lanca(m,l)
	local j=m.j;local quem=j.v;m.j=X.joga(j,l);local f=X.fim(m.j);local cena=l.x~="";local p=m[quem];if cena and typeof(p)=="Instance" and J[p] then local vl=R.VAL[string.lower(l.x)] or 0;J[p].s.g+=vl;ponto(p,vl);funil(p,3);if not m.aula then missao(p,"c") end;conta(p) end
	m.cmb[quem]=l.x~="" and m.cmb[quem]+1 or 0;local cb=not m.aula and m.cmb[quem] or 0;local cg=cb>1 and 10*math.min(cb-1,5) or 0;if cg>0 and typeof(p)=="Instance" and J[p] then J[p].s.g+=cg;ponto(p,cg);conta(p) end
	local rc=typeof(p)=="Instance" and J[p] and J[p].s.r or 1;local gp=(cena or f=="mate") and (m.aula and R.AULAGOLPE[#m.j.h] or not m.aula and typeof(p)=="Instance" and J[p] and golpeDe(J[p].s) or not m.aula and p=="bot" and math.random()<(m.nivel==1 and .25 or .45) and R.ATQ[math.random(2,#R.ATQ)].k) or nil;if gp=="" then gp=nil end;m.n+=1;local n=m.n;local pausa=(cena or f=="mate");m.prazo=(pausa or m.aula) and 0 or agora()+R.TEMPO;mostra(m);m.pr={};m.pausa=pausa
	todos("lance",m.i,{de=l.de,pa=l.pa,x=l.x,pr=l.pr,es=l.es,q=quem,xq=X.xeque(m.j),f=f,rc=rc,n=n,gp=gp,cb=cb,cg=cg})
	task.spawn(function() if pausa then local t=os.clock();task.wait(.3);while os.clock()-t<(f=="mate" and cena and 60 or 30) and m.n==n do local ok=true;for _,h in humano(m) do if not m.pr[h] then ok=false end end;if ok then break end;task.wait(.1) end else task.wait(.35) end
		if m.n~=n then return end;m.pausa=false;if f then acaba(m,f=="mate" and quem or nil,f) else vezDe(m) end end)
end
function vezDe(m) if m.est~="jogo" then return end;local q=m[m.j.v];m.prazo=m.aula and 0 or agora()+R.TEMPO;mostra(m);local n=m.n;local ro=m.aula and R.AULA[#m.j.h+1];if q=="bot" and ro then task.delay(.7,function() if m.n==n and m.est=="jogo" then for _,l in X.lances(m.j) do if l.de==ro[1] and l.pa==ro[2] then lanca(m,l);return end end end end);return end
	if q=="bot" then task.spawn(function() local t0=os.clock();local t=os.clock();local ok,l=pcall(X.robo,m.j,m.nivel or 1,Random.new(),function() if os.clock()-t>.006 then RUN.Heartbeat:Wait();t=os.clock() end end);if not ok then warn("ROBO",l);l=nil end;local f=.7-(os.clock()-t0);if f>0 then task.wait(f) end;if m.n==n and m.est=="jogo" then if not l then l=X.lances(m.j)[1] end;if l then lanca(m,l) end end end) end
end
local function senta(p,i,cor) local m=M[i];local j=J[p];if not m or not j or j.mesa or m[cor] or m.est~="livre" and m.est~="espera" then return false end;m[cor]=p;j.mesa=i;j.cor=cor;prende(p,i,cor);if m[outro(cor)] then m.nivel=nil;comeca(m) else m.est="espera";cores(m);mostra(m) end;return true end
local function levanta(p) local m,c=dele(p);if not m then return end;local o=m[outro(c)];if m.est=="jogo" then acaba(m,outro(c),"saiu") end;solta(p);m[c]=nil;if o==nil or o=="bot" then libera(m) elseif m.est=="fim" then m.nivel=nil;m.est="espera";m.j=nil;m.n+=1;mostra(m);manda(o,"sozinho") else mostra(m) end end
local function livre() for i=1,#M do if M[i].est=="livre" then return i end end end
local function robo(p,nv) nv=math.clamp(math.floor(tonumber(nv) or 1),1,3);local m,c=dele(p);if not m then local i=livre();if not i then manda(p,"cheio");return end;m=M[i];local j=J[p];m.w=p;j.mesa=i;j.cor="w";c="w";prende(p,i,"w") elseif m.est~="espera" then return end;m[outro(c)]="bot";m.nivel=nv;comeca(m) end
local PEDE={}
function PEDE.senta(p,i,c) if (c=="w" or c=="b") and type(i)=="number" then senta(p,i,c) end end
function PEDE.robo(p,n) robo(p,n) end
function PEDE.aula(p) if dele(p) then return end;local i=livre();if not i then manda(p,"cheio");return end;local m=M[i];local j=J[p];m.w=p;m.b="bot";m.aula=true;m.nivel=1;j.mesa=i;j.cor="w";prende(p,i,"w");comeca(m) end
function PEDE.rapido(p) if dele(p) then return end;for _,m in M do if m.est=="espera" then if senta(p,m.i,m.w and "b" or "w") then return end end end;local i=livre();if i then if senta(p,i,"w") then local m=M[i];m.c:SetAttribute("robo",agora()+R.ESPERA);task.delay(R.ESPERA,function() local q,c=dele(p);if q==m and m.est=="espera" and m.w==p then local v=J[p].s.v;robo(p,v<3 and 1 or v<12 and 2 or 3) end end) end else manda(p,"cheio") end end
function PEDE.joga(p,de,pa) local m,c=dele(p);if not m or m.est~="jogo" or m.pausa or m.j.v~=c or type(de)~="number" or type(pa)~="number" then return end;local ro=m.aula and R.AULA[#m.j.h+1];if ro and (ro[1]~=de or ro[2]~=pa) then manda(p,"volta");return end;for _,l in X.lances(m.j) do if l.de==de and l.pa==pa then lanca(m,l);return end end;manda(p,"volta") end
function PEDE.sai(p) levanta(p) end
function PEDE.pronto(p,n) local m=dele(p);if m and m.n==n then m.pr[p]=true end end
function PEDE.denovo(p) local m,c=dele(p);if not m or m.est~="fim" then return end;local o=m[outro(c)];if o=="bot" then if m.aula then m.aula=nil;m.nivel=1 end;comeca(m) elseif o then m.de[p]=true;if m.de[o] then m.w,m.b=m.b,m.w;for _,q in {"w","b"} do J[m[q]].cor=q;prende(m[q],m.i,q) end;comeca(m) else manda(o,"revanche") end end end
function PEDE.compra(p,t,i) local s=J[p] and J[p].s;if not s or type(i)~="number" then return end;local T,O,k;if t=="c" then T,O,k=R.COR,s.C,"c" elseif t=="r" then T,O,k=R.REC,s.R,"r" elseif t=="a" then T,O,k=R.ATQ,s.A,"a" else return end;local q=T[i];if not q then return end;if not O[i] then if s.g<q.p then manda(p,"pobre");return end;s.g-=q.p;O[i]=true;manda(p,"comprou",t,i) end;s[k]=i;conta(p) end
-- compras com Robux. so confirma pro Roblox depois que o item esta salvo; recibo repetido nao entrega duas vezes
local MP=game:GetService("MarketplaceService");local PROD=D.prod or {};local DEQ={};for k,q in PROD do DEQ[q.id]=k end
local function prateleira(s,t) if t=="c" then return R.COR,s.C,"c" elseif t=="r" then return R.REC,s.R,"r" elseif t=="a" then return R.ATQ,s.A,"a" end end
local function faltaG(s) local n=0;for i=2,#R.ATQ do if not s.A[i] then n+=1 end end;return n end
local function jaTem(s,k) if k=="tudo" then return faltaG(s)==0 end;local T,O=prateleira(s,string.sub(k,1,1));return T~=nil and O[tonumber(string.sub(k,2))]==true end
local function entrega(s,k) if k=="tudo" then if faltaG(s)==0 then s.g+=8000 end;for i=2,#R.ATQ do s.A[i]=true end;return true end;local i=tonumber(string.sub(k,2));if string.sub(k,1,1)=="m" then local q=R.PAC[i];if not q then return false end;s.g+=q.g;return true end
	local T,O,c=prateleira(s,string.sub(k,1,1));if not T or not T[i] then return false end;if O[i] then s.g+=T[i].p else O[i]=true;s[c]=i end;return true end
local function recibo(r) local NAO,SIM=Enum.ProductPurchaseDecision.NotProcessedYet,Enum.ProductPurchaseDecision.PurchaseGranted;local p=PL:GetPlayerByUserId(r.PlayerId);local k=DEQ[r.ProductId];if not p or not k then return NAO end;local t=0;while p.Parent and not J[p] and t<20 do task.wait(.5);t+=.5 end;local j=J[p];if not j or not j.ok or not DS then return NAO end
	local s=j.s;if type(s.rec)~="table" then s.rec={} end;local id=tostring(r.PurchaseId);if not table.find(s.rec,id) then if not entrega(s,k) then return NAO end;table.insert(s.rec,id);while #s.rec>60 do table.remove(s.rec,1) end;manda(p,"comprou","robux",k);conta(p) end;return guarda(p) and SIM or NAO end
MP.ProcessReceipt=recibo
function PEDE.robux(p,k) local s=J[p] and J[p].s;if not s or type(k)~="string" or not PROD[k] then return end;if jaTem(s,k) then conta(p);return end;local ok,e=pcall(function() MP:PromptProductPurchase(p,PROD[k].id) end);if not ok then warn("ROBUX",e) end end
function PEDE.usa(p,i) local s=J[p] and J[p].s;if s and type(i)=="number" and R.ATQ[i] and R.pode(s,i) then s.a=i;conta(p) end end
function PEDE.tempo(p) local s=J[p] and J[p].s;if not s then return end;local q=R.TEMPOS[s.tp.n+1];if s.tp.d~=R.dia() or not q or s.tp.t<q.m*60-6 then conta(p);return end;s.tp.n+=1;s.g+=q.g;manda(p,"tempo",s.tp.n,q.g);conta(p) end
function PEDE.cfg(p,v) local s=J[p] and J[p].s;if s then s.curta=v==true;conta(p) end end
function PEDE.diario(p) local s=J[p] and J[p].s;if not s or s.pd.d==R.dia() then return end;local n=s.pd.n%#R.DIARIO+1;s.pd={d=R.dia(),n=n};s.g+=R.DIARIO[n];manda(p,"diario",n,R.DIARIO[n]);conta(p) end
-- amigos: desafiar quem esta na praca e avisar quando um amigo chega
local CHAMA={};local function acha(u) for q in J do if q.UserId==u then return q end end end
local function chama(p,q,chegou) CHAMA[q]=CHAMA[q] or {};CHAMA[q][p]=os.clock();manda(q,"convite",p.UserId,p.DisplayName,chegou==true) end
function PEDE.chama(p,u) local q=acha(u);if not q or q==p then return end;local a=dele(p);local b=dele(q);if a and a.est=="jogo" then return end;if b and b.est=="jogo" then manda(p,"ocupado",q.DisplayName);return end;local t=CHAMA[q] and CHAMA[q][p];if t and os.clock()-t<6 then return end;chama(p,q);manda(p,"chamou",q.DisplayName) end
function PEDE.aceita(p,u) local q=acha(u);local t=q and CHAMA[p] and CHAMA[p][q];if not t then return end;CHAMA[p][q]=nil;if os.clock()-t>90 then return end;local a=dele(p);local b,cb=dele(q);if a and a.est=="jogo" then return end;if b and b.est=="jogo" then manda(p,"ocupado",q.DisplayName);return end
	if a and a==b then return end;if a then levanta(p) end;if b and b.est=="fim" then levanta(q);b=nil end;if b then senta(p,b.i,outro(cb));return end;local i=livre();if not i then manda(p,"cheio");return end;senta(q,i,"w");senta(p,i,"b") end
function amigos(p,u) local ok,r=pcall(function() return p:IsFriendsWithAsync(u) end);if not ok then ok,r=pcall(function() return p:IsFriendsWith(u) end) end;return ok and r==true end
function PEDE.oi(p) conta(p);local j=J[p];if j.oi then return end;j.oi=true;for q in table.clone(J) do if q~=p and q.Parent and p.Parent and (j.conv==q.UserId or amigos(p,q.UserId)) then chama(p,q,true) end end end
local freio={};pede.OnServerEvent:Connect(function(p,k,...) local f=freio[p] or {t=0,n=0};freio[p]=f;if os.clock()-f.t>1 then f.t=os.clock();f.n=0 end;f.n+=1;if f.n>25 or type(k)~="string" or not J[p] then return end;local g=PEDE[k];if g then g(p,...) end end)
for i,T in PADS do for c,p in T do p.ProximityPrompt.Triggered:Connect(function(q) senta(q,i,c) end) end end
task.spawn(function() while true do task.wait(1);for _,m in M do if m.est=="jogo" and not m.pausa and m.prazo and m.prazo>0 and agora()>m.prazo+1 and m[m.j.v]~="bot" then acaba(m,outro(m.j.v),"tempo") end end end end)
local function entra(p)
	local s=R.novo();local ok=not DS;if DS then for _=1,3 do local a,d=pcall(function() return DS:GetAsync("j"..p.UserId) end);if a then ok=true;if type(d)=="table" then for k in {g=1,v=1,n=1,c=1,r=1,a=1,curta=1,tut=1,sq=1,mi=1,pd=1,rec=1,xp=1,tp=1} do if d[k]~=nil then s[k]=d[k] end end;for _,i in d.C or {} do s.C[i]=true end;for _,i in d.R or {} do s.R[i]=true end;for _,i in d.A or {} do s.A[i]=true end;if not R.ATQ[s.a] then s.a=1 end end;break end;task.wait(1) end end
	if type(s.xp)~="number" then s.xp=0 end;if type(s.tp)~="table" or type(s.tp.t)~="number" or type(s.tp.n)~="number" or s.tp.d~=R.dia() then s.tp={d=R.dia(),n=0,t=0} end;if not R.pode(s,s.a) then s.a=1 end;if not p.Parent then return end;local L=Instance.new("Folder");L.Name="leaderstats";local v=Instance.new("IntValue");v.Name="Vitórias";v.Value=s.v;v.Parent=L;local lg=Instance.new("StringValue");lg.Name="Liga";lg.Value=R.LIGA[R.liga(s.xp)].n[2];lg.Parent=L;L.Parent=p;if type(s.mi)~="table" or type(s.mi.ok)~="table" then s.mi={d=0,c=0,j=0,v=0,ok={}} end;if type(s.pd)~="table" or type(s.pd.d)~="number" or type(s.pd.n)~="number" then s.pd={d=0,n=0} end;local lp;pcall(function() lp=p:GetJoinData().LaunchData end);J[p]={s=s,ok=ok,conv=tonumber(string.match(tostring(lp or ""),"^a(%d+)$")),novo=s.n==0 and not s.tut};funil(p,1);missao(p);conta(p)
	p.CharacterAdded:Connect(function() local m,c=dele(p);if m then task.wait(.6);prende(p,m.i,c) end end);
end
PL.PlayerAdded:Connect(entra);for _,p in PL:GetPlayers() do task.spawn(entra,p) end
PL.PlayerRemoving:Connect(function(p) levanta(p);guarda(p);J[p]=nil;freio[p]=nil;CHAMA[p]=nil;for _,t in CHAMA do t[p]=nil end end);game:BindToClose(function() for _,p in PL:GetPlayers() do task.spawn(guarda,p) end;task.wait(2) end)
task.spawn(function() while true do task.wait(90);for p in J do guarda(p);task.wait(.5) end end end)
task.spawn(function() while true do task.wait(5);for p,j in J do local q=j.s.tp;if q.d~=R.dia() then j.s.tp={d=R.dia(),n=0,t=0};if not R.pode(j.s,j.s.a) then j.s.a=1 end;conta(p) else q.t+=5 end end end end)
local lendo=false;function ranking() if not RK or lendo then return end;lendo=true;local ok,pg=pcall(function() return RK:GetSortedAsync(false,8) end);if ok then local L,T={},{};for _,q in pg:GetCurrentPage() do local id=tonumber(q.key);local a,n=pcall(function() return PL:GetNameFromUserIdAsync(id) end);n=a and n or "?";L[#L+1]=n..":"..q.value;if #T<3 then T[#T+1]={id=id,nome=n,v=q.value} end end;EST:SetAttribute("topo",table.concat(L,";"));if MOD:GetAttribute("pronto") then podio(T) end end;lendo=false end
task.spawn(function() while not MOD:GetAttribute("pronto") do task.wait(.5) end;while true do ranking();task.wait(60) end end)
for _,m in M do mostra(m) end
task.spawn(function() local n,t=0,0;for k in D.mapa do t+=1;task.spawn(function() local ok,e=pcall(carrega,k,D.ids.modelos[k]);if not ok then warn("CARGA",k,e) end;n+=1 end) end;while n<t do task.wait(.1) end;local ok,e=pcall(enfeita);if not ok then warn("ENFEITE",e) end;MOD:SetAttribute("pronto",true) end)
return {ponto=ponto,golpeDe=golpeDe,entrega=entrega,jaTem=jaTem,recibo=recibo,prod=PROD,podio=podio,M=M,PEDE=PEDE,J=J,comeca=comeca,lanca=lanca,acaba=acaba}
