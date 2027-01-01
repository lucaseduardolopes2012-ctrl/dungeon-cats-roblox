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
		for k,q in D.mapa[nome] do local p=r[k];if p then for _,x in p:GetChildren() do x:Destroy() end;p.Name=k;p.TextureID="";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=V(q.s[1],q.s[2],q.s[3]):Max(V(.02,.02,.02));p.CFrame=CF(q.c[1],q.c[2],q.c[3]);p.Material=Enum.Material.SmoothPlastic;p.Parent=pasta else falta+=1;warn("FALTOU",nome,k) end end;m:Destroy() else falta=-1 end
	pasta:SetAttribute("falta",falta);pasta.Parent=MOD
end
-- ---------- mundo
local function bloco(n,s,c,cor,mt,f) local p=Instance.new("Part");p.Name=n;p.Size=s;p.CFrame=c;p.Color=Color3.fromHex(cor);p.Material=mt or Enum.Material.SmoothPlastic;p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;if f then f(p) end;p.Parent=MAPA;return p end
local CORM={a="#ff6d10",b="#8a4fd0",c="#f4e6ff",o="#ffc23e",g="#5fe0ff",w="#ffffff",d="#241008",m="#6b3a1c",s="#dfe8f2",j="#7fe9ff"}
local function objeto(pre,cf,e,cores,solido) local L={};for nome,mp in D.mapa do for k,q in mp do if string.sub(k,1,#pre+1)==pre.."_" and #k==#pre+2 then local g=MOD:FindFirstChild(nome);local o=g and g:FindFirstChild(k);if o then local p=o:Clone();local ch=string.sub(k,-1);p.Size=o.Size*e;p.CFrame=cf*CF(V(q.c[1],q.c[2],q.c[3])*e);p.Color=Color3.fromHex((cores and cores[ch]) or CORM[ch] or "#ffffff");if ch=="o" then p.Reflectance=.18 elseif ch=="g" or ch=="j" then p.Material=Enum.Material.Neon;p.Color=p.Color:Lerp(Color3.new(),.25) end;if solido then p.CanCollide=true;p.CanQuery=true end;p.Parent=MAPA;L[#L+1]=p end end end end;return L end
local function luz(p,cor,r,b) local l=Instance.new("PointLight");l.Color=Color3.fromHex(cor);l.Range=r;l.Brightness=b;l.Shadows=false;l.Parent=p end
local LAR={a="#ff6d10",b="#d94308",c="#ffe3b8",o="#ffb52e",g="#ffcf3a",j="#7fe9ff"};local AZU={a="#1f6bff",b="#1238c8",c="#dbe7ff",o="#a9c0f5",g="#3fd0ff",j="#ff8fc0"}
local function piso()
	local CY=function(p) p.Shape=Enum.PartType.Cylinder end;local de=ANG(0,0,math.pi/2)
	bloco("Chao",V(4,188,188),CF(0,-2,0)*de,"#cdb4f2",Enum.Material.Marble,CY);bloco("Borda",V(3.9,196,196),CF(0,-2.3,0)*de,"#8a4fd0",Enum.Material.Marble,CY);bloco("Aro",V(.3,150,150),CF(0,0,0)*de,"#b391e8",Enum.Material.Marble,CY);bloco("Aro",V(.34,146,146),CF(0,0,0)*de,"#d9c6f8",Enum.Material.Marble,CY)
	for i=-9,9 do for j=-1,1 do bloco("Trilha",V(7.8,.4,7.8),CF(j*8,.06,i*8),(i+j)%2==0 and "#fff3df" or "#a987e6",Enum.Material.Marble) end end
	for i=1,40 do local a=i/40*math.pi*2;bloco("Muro",V(15.6,40,2),CF(math.sin(a)*96,18,math.cos(a)*96)*ANG(0,a,0),"#ffffff",nil,function(p) p.Transparency=1;p.CastShadow=false end) end
	local s=Instance.new("SpawnLocation");s.Size=V(18,1,18);s.CFrame=CF(0,-.2,66);s.Transparency=1;s.Anchored=true;s.CanCollide=true;s.Neutral=true;s.Duration=0;s.Parent=MAPA;for _,x in s:GetChildren() do x:Destroy() end
	for _,m in R.MESAS do bloco("Mesa",V(36.6,R.ALT,36.6),CF(m.x,R.ALT/2-.7,m.z),"#5a2aa0",nil,function(p) p.Transparency=1 end) end
end
piso()
local PADS={} -- PADS[mesa][cor]
for i,m in R.MESAS do PADS[i]={};for _,c in {"w","b"} do local z=m.z+(c=="w" and 23.5 or -23.5);local p=bloco("Assento",V(6,8,6),CF(m.x,4.2,z),"#ffffff",nil,function(p) p.Transparency=1;p.CanCollide=false;p.CastShadow=false;p:SetAttribute("mesa",i);p:SetAttribute("cor",c) end);PADS[i][c]=p end end
local function enfeita()
	for _,p in objeto("ilha",CF(0,-3.6,0),1,{b="#6a3fb0"}) do p.Material=Enum.Material.Slate end
	for i,m in R.MESAS do objeto("mesa",CF(m.x,R.ALT,m.z),1,{a="#ff7a1f",b="#8a3fd0",o="#ffc23e"});for c=0,7 do for l=0,7 do objeto("casa",CF(m.x-14+c*4,R.ALT,m.z+14-l*4),1,{c=(c+l)%2==0 and "#9a78e0" or "#fff0d8"}) end end
		objeto("pad",CF(m.x,0,m.z+23.5),1,{g="#ff9a3a"});objeto("pad",CF(m.x,0,m.z-23.5),1,{g="#4aa8ff"}) end
	for i=0,11 do local a=(i+.5)/12*math.pi*2;local b=CF(math.sin(a)*86,0,math.cos(a)*86)*ANG(0,a+math.pi,0);objeto("coluna",b,1.15,{c="#f6ecff"},true);if i%2==0 then objeto("faixa",b*CF(0,21.5,3.2),1.1,i%4==0 and {a="#ff6d10",b="#d94308"} or {a="#1f6bff",b="#1238c8"}) else local t=objeto("tocha",CF(math.sin(a)*78,0,math.cos(a)*78),1.2);for _,p in t do if p.Material==Enum.Material.Neon then local f=Instance.new("Fire");f.Size=7;f.Heat=9;f.Color=Color3.fromHex("#ffb040");f.SecondaryColor=Color3.fromHex("#ff5a1a");f.Parent=p;luz(p,"#ffb060",26,1.4) end end end
		local c=objeto("cristal",CF(math.sin(a+.26)*88,-.4,math.cos(a+.26)*88)*ANG(0,i*2,0),.8+(i%3)*.3,{g=i%2==0 and "#c77bff" or "#5fd8ff"});if c[1] and i%3==0 then luz(c[1],i%2==0 and "#c77bff" or "#5fd8ff",22,1.2) end end
	objeto("arco",CF(0,0,54),1.15,{a="#ff6d10",c="#f6ecff"},true)
	for i=1,14 do local a=i/14*math.pi*2+i;local r=150+(i*37)%90;for _,p in objeto("nuvem",CF(math.sin(a)*r,-46+(i*23)%60,math.cos(a)*r)*ANG(0,a,0),1.6+(i%3)*.6) do p.Color=Color3.fromHex("#f3e2ff");p.CastShadow=false end end
	-- o rei partido: a cara do jogo
	local b=CF(0,0,-72);objeto("pad",b*CF(0,-.1,0),3.6,{g="#ff9a3a"});for _,q in {{"k_v1",1},{"k_v2",-1}} do objeto(q[1],b*CF(q[2]*2.6,2.1,0)*ANG(0,0,-q[2]*.13),3.4,{a="#1f6bff",b="#1238c8",c="#dbe7ff",o="#a9c0f5",g="#3fd0ff",j="#7fe9ff"}) end
	local F={{-.66,.33},{.66,.33}};for s=-1,1,2 do local o=b*CF(s*2.6,2.1,0)*ANG(0,0,-s*.13);local I=D.info.k.F;local e=3.4;local z=o*CF(s*I.dx*e,I.y*e,I.z*e)*ANG(0,s*.22,0);for _,q in {{"olho",z,{}},{"iris",z*CF(-s*.3*I.r*e,-.1*I.r*e,I.r*e*.42),{}},{"luzinha",z*CF((-s*.3-.1)*I.r*e,.1*I.r*e,I.r*e*.52),{}},{"sobr",z*CF(0,I.r*e*1.6,I.r*e*.55)*ANG(0,0,-s*.42),{}},{"veias",z,{r="#ff3b4a"}}} do local L=objeto(q[1],q[2],I.r*e*(q[1]=="iris" and .5 or 1),{d="#1a0d08",w="#ffffff",r="#ff3b4a"});for _,p in L do p.Material=Enum.Material.SmoothPlastic end end end
	for i=0,8 do local y=4+i*2.3;local w=7.2-i*.1;local p=MOD.uso:FindFirstChild("fio_j"):Clone();p.Size=V(.9,w+i*.9,.9);p.CFrame=b*CF(0,y,1.5+(i%3))*ANG(0,0,math.pi/2);p.Color=Color3.fromHex("#7fe9ff");p.Reflectance=.1;p.Parent=MAPA end
end
-- ---------- jogadores
local J={};local DS,RK;pcall(function() DS=DSS:GetDataStore("ripchess1") end);pcall(function() RK=DSS:GetOrderedDataStore("ripvitorias1") end)
local agora=function() return workspace:GetServerTimeNow() end
local function manda(p,...) if typeof(p)=="Instance" and p.Parent then aviso:FireClient(p,...) end end
local function lista(T,n) local L={};for i=1,n do if T[i] then L[#L+1]=i end end;return L end
local function conta(p) local s=J[p] and J[p].s;if not s then return end;manda(p,"eu",{g=s.g,v=s.v,C=lista(s.C,#R.COR),R=lista(s.R,#R.REC),c=s.c,r=s.r,curta=s.curta,tut=s.tut});local L=p:FindFirstChild("leaderstats");if L then L["Vitórias"].Value=s.v end end
local function guarda(p) local j=J[p];if not j or not j.ok or not DS then return end;local s=j.s;local c=table.clone(s);c.C=lista(s.C,#R.COR);c.R=lista(s.R,#R.REC);pcall(function() DS:SetAsync("j"..p.UserId,c) end);if RK and s.v>0 then pcall(function() RK:SetAsync(tostring(p.UserId),s.v) end) end end
-- ---------- mesas
local M={};for i=1,#R.MESAS do local c=Instance.new("Configuration");c.Name="m"..i;c.Parent=EST;M[i]={i=i,c=c,est="livre",pr={},n=0} end
local function nome(q) return q=="bot" and "BOT" or q and q.DisplayName or "" end
local function mostra(m) local c=m.c;c:SetAttribute("est",m.est);c:SetAttribute("w",nome(m.w));c:SetAttribute("b",nome(m.b));c:SetAttribute("wi",typeof(m.w)=="Instance" and m.w.UserId or 0);c:SetAttribute("bi",typeof(m.b)=="Instance" and m.b.UserId or 0);c:SetAttribute("cw",m.cw or 1);c:SetAttribute("cb",m.cb or 2);c:SetAttribute("t",m.j and table.concat(m.j.t,",") or "");c:SetAttribute("vez",m.j and m.j.v or "w");c:SetAttribute("prazo",m.prazo or 0);c:SetAttribute("nivel",m.nivel or 0) end
local function outro(c) return c=="w" and "b" or "w" end
local function dele(p) local j=J[p];if j and j.mesa then return M[j.mesa],j.cor end end
local function solta(p) local j=J[p];if not j then return end;j.mesa=nil;j.cor=nil;local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");if r then r.Anchored=false end end
local function prende(p,i,cor) local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");if r then c:PivotTo(CF(PADS[i][cor].Position+V(0,0,0))*ANG(0,cor=="w" and 0 or math.pi,0));r.Anchored=true end end
local acaba,vezDe
local function cores(m) local function q(x,d) return typeof(x)=="Instance" and J[x] and J[x].s.c or d end;m.cw=q(m.w,1);m.cb=q(m.b,2);if m.w=="bot" then m.cw=m.cb==1 and 2 or 1 elseif m.b=="bot" then m.cb=m.cw==2 and 1 or 2 elseif m.cw==m.cb then m.cb=m.cw==2 and 1 or 2 end end
local function comeca(m) m.j=X.novo();m.n+=1;m.est="jogo";m.de={};m.pr={};cores(m);m.prazo=agora()+R.TEMPO+3;mostra(m);aviso:FireAllClients("inicio",m.i);local n=m.n;task.delay(1.6,function() if m.n==n then vezDe(m) end end) end
local function humano(m) local L={};for _,c in {"w","b"} do if typeof(m[c])=="Instance" then L[#L+1]=m[c] end end;return L end
local function libera(m) m.est="livre";m.j=nil;m.w=nil;m.b=nil;m.nivel=nil;m.prazo=nil;m.n+=1;mostra(m) end
function acaba(m,venc,motivo) -- venc "w","b" ou nil
	if m.est~="jogo" then return end;m.est="fim";m.n+=1;m.de={};m.prazo=nil;mostra(m)
	for _,c in {"w","b"} do local p=m[c];if typeof(p)=="Instance" and J[p] then local s=J[p].s;s.n+=1;local g=0;local cont=m.j and m.j.lances or 99;if venc==c then s.v+=1;g=m[outro(c)]=="bot" and R.GANHA[m.nivel or 1] or (#(m.j and m.j.h or {})>=6 and R.GANHA.pvp or 20) elseif not venc then g=R.EMPATE end;s.g+=g;manda(p,"fim",m.i,venc==c and "ganhou" or venc and "perdeu" or "empate",motivo,g);conta(p) end end
end
local function lanca(m,l)
	local j=m.j;local quem=j.v;m.j=X.joga(j,l);local f=X.fim(m.j);local cena=l.x~="";local p=m[quem];if cena and typeof(p)=="Instance" and J[p] then J[p].s.g+=R.VAL[string.lower(l.x)] or 0;conta(p) end
	local rc=typeof(p)=="Instance" and J[p] and J[p].s.r or 1;m.n+=1;local n=m.n;local pausa=(cena or f=="mate");m.prazo=pausa and 0 or agora()+R.TEMPO;mostra(m);m.pr={};m.pausa=pausa
	aviso:FireAllClients("lance",m.i,{de=l.de,pa=l.pa,x=l.x,pr=l.pr,es=l.es,q=quem,xq=X.xeque(m.j),f=f,rc=rc,n=n})
	task.spawn(function() if pausa then local t=os.clock();task.wait(.3);while os.clock()-t<(f=="mate" and cena and 34 or 18) and m.n==n do local ok=true;for _,h in humano(m) do if not m.pr[h] then ok=false end end;if ok then break end;task.wait(.1) end else task.wait(.35) end
		if m.n~=n then return end;m.pausa=false;if f then acaba(m,f=="mate" and quem or nil,f) else vezDe(m) end end)
end
function vezDe(m) if m.est~="jogo" then return end;local q=m[m.j.v];m.prazo=agora()+R.TEMPO;mostra(m);local n=m.n
	if q=="bot" then task.spawn(function() local t0=os.clock();local t=os.clock();local ok,l=pcall(X.robo,m.j,m.nivel or 1,Random.new(),function() if os.clock()-t>.006 then RUN.Heartbeat:Wait();t=os.clock() end end);if not ok then warn("ROBO",l);l=nil end;local f=.7-(os.clock()-t0);if f>0 then task.wait(f) end;if m.n==n and m.est=="jogo" then if not l then l=X.lances(m.j)[1] end;if l then lanca(m,l) end end end) end
end
local function senta(p,i,cor) local m=M[i];local j=J[p];if not m or not j or j.mesa or m[cor] or m.est~="livre" and m.est~="espera" then return false end;m[cor]=p;j.mesa=i;j.cor=cor;prende(p,i,cor);if m[outro(cor)] then m.nivel=nil;comeca(m) else m.est="espera";cores(m);mostra(m) end;return true end
local function levanta(p) local m,c=dele(p);if not m then return end;local o=m[outro(c)];if m.est=="jogo" then acaba(m,outro(c),"saiu") end;solta(p);m[c]=nil;if o==nil or o=="bot" then libera(m) elseif m.est=="fim" then m.nivel=nil;m.est="espera";m.j=nil;m.n+=1;mostra(m);manda(o,"sozinho") else mostra(m) end end
local function livre() for _,i in {1,2,3,4} do if M[i].est=="livre" then return i end end end
local function robo(p,nv) nv=math.clamp(math.floor(tonumber(nv) or 1),1,3);local m,c=dele(p);if not m then local i=livre();if not i then manda(p,"cheio");return end;m=M[i];local j=J[p];m.w=p;j.mesa=i;j.cor="w";c="w";prende(p,i,"w") elseif m.est~="espera" then return end;m[outro(c)]="bot";m.nivel=nv;comeca(m) end
local PEDE={}
function PEDE.senta(p,i,c) if (c=="w" or c=="b") and type(i)=="number" then senta(p,i,c) end end
function PEDE.robo(p,n) robo(p,n) end
function PEDE.rapido(p) if dele(p) then return end;for _,m in M do if m.est=="espera" then if senta(p,m.i,m.w and "b" or "w") then return end end end;local i=livre();if i then senta(p,i,"w") else manda(p,"cheio") end end
function PEDE.joga(p,de,pa) local m,c=dele(p);if not m or m.est~="jogo" or m.pausa or m.j.v~=c or type(de)~="number" or type(pa)~="number" then return end;for _,l in X.lances(m.j) do if l.de==de and l.pa==pa then J[p].s.tut=true;lanca(m,l);return end end;manda(p,"volta") end
function PEDE.sai(p) levanta(p) end
function PEDE.pronto(p,n) local m=dele(p);if m and m.n==n then m.pr[p]=true end end
function PEDE.denovo(p) local m,c=dele(p);if not m or m.est~="fim" then return end;local o=m[outro(c)];if o=="bot" then comeca(m) elseif o then m.de[p]=true;if m.de[o] then m.w,m.b=m.b,m.w;for _,q in {"w","b"} do J[m[q]].cor=q;prende(m[q],m.i,q) end;comeca(m) else manda(o,"revanche") end end end
function PEDE.compra(p,t,i) local s=J[p] and J[p].s;if not s or type(i)~="number" then return end;local T,O,k;if t=="c" then T,O,k=R.COR,s.C,"c" elseif t=="r" then T,O,k=R.REC,s.R,"r" else return end;local q=T[i];if not q then return end;if not O[i] then if s.g<q.p then manda(p,"pobre");return end;s.g-=q.p;O[i]=true;manda(p,"comprou",t,i) end;s[k]=i;conta(p) end
function PEDE.cfg(p,v) local s=J[p] and J[p].s;if s then s.curta=v==true;conta(p) end end
function PEDE.oi(p) conta(p) end
local freio={};pede.OnServerEvent:Connect(function(p,k,...) local f=freio[p] or {t=0,n=0};freio[p]=f;if os.clock()-f.t>1 then f.t=os.clock();f.n=0 end;f.n+=1;if f.n>25 or type(k)~="string" or not J[p] then return end;local g=PEDE[k];if g then g(p,...) end end)
for i,T in PADS do for c,p in T do p.Touched:Connect(function(h) local q=PL:GetPlayerFromCharacter(h.Parent);if q and J[q] and not J[q].mesa and (J[q].pad or 0)<os.clock() then J[q].pad=os.clock()+1.2;senta(q,i,c) end end) end end
task.spawn(function() while true do task.wait(1);for _,m in M do if m.est=="jogo" and not m.pausa and m.prazo and m.prazo>0 and agora()>m.prazo+1 and m[m.j.v]~="bot" then acaba(m,outro(m.j.v),"tempo") end end end end)
local function entra(p)
	local s=R.novo();local ok=not DS;if DS then for _=1,3 do local a,d=pcall(function() return DS:GetAsync("j"..p.UserId) end);if a then ok=true;if type(d)=="table" then for k in {g=1,v=1,n=1,c=1,r=1,curta=1,tut=1} do if d[k]~=nil then s[k]=d[k] end end;for _,i in d.C or {} do s.C[i]=true end;for _,i in d.R or {} do s.R[i]=true end end;break end;task.wait(1) end end
	if not p.Parent then return end;local L=Instance.new("Folder");L.Name="leaderstats";local v=Instance.new("IntValue");v.Name="Vitórias";v.Value=s.v;v.Parent=L;L.Parent=p;J[p]={s=s,ok=ok};conta(p)
	p.CharacterAdded:Connect(function() local m,c=dele(p);if m then task.wait(.2);prende(p,m.i,c) end end);if not p.Character then task.spawn(function() p:LoadCharacter() end) end
end
PL.PlayerAdded:Connect(entra);for _,p in PL:GetPlayers() do task.spawn(entra,p) end
PL.PlayerRemoving:Connect(function(p) levanta(p);guarda(p);J[p]=nil;freio[p]=nil end);game:BindToClose(function() for _,p in PL:GetPlayers() do task.spawn(guarda,p) end;task.wait(2) end)
task.spawn(function() while true do task.wait(90);for p in J do guarda(p);task.wait(.5) end end end)
task.spawn(function() while true do if RK then local ok,pg=pcall(function() return RK:GetSortedAsync(false,8) end);if ok then local L={};for _,q in pg:GetCurrentPage() do local a,n=pcall(function() return PL:GetNameFromUserIdAsync(tonumber(q.key)) end);L[#L+1]=(a and n or "?")..":"..q.value end;EST:SetAttribute("topo",table.concat(L,";")) end end;task.wait(120) end end)
for _,m in M do mostra(m) end
task.spawn(function() local n,t=0,0;for k in D.mapa do t+=1;task.spawn(function() local ok,e=pcall(carrega,k,D.ids.modelos[k]);if not ok then warn("CARGA",k,e) end;n+=1 end) end;while n<t do task.wait(.1) end;local ok,e=pcall(enfeita);if not ok then warn("ENFEITE",e) end;MOD:SetAttribute("pronto",true) end)
return {M=M,PEDE=PEDE,J=J,comeca=comeca,lanca=lanca,acaba=acaba}
