-- servidor: dono de tudo. Mapa, privadas mutantes, golpes, drops, descarga, dinheiro e salvamento.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local HS=game:GetService("HttpService");local DSS=game:GetService("DataStoreService")
PL.CharacterAutoLoads=false;pcall(function() game:GetService("Lighting").LightingStyle=Enum.LightingStyle.Realistic end)
local R=require(RS:WaitForChild("Regras"));local D=HS:JSONDecode(require(RS:WaitForChild("Dados")));local rn=math.random
local function cria(cl,n) local e=Instance.new(cl);e.Name=n;e.Parent=RS;return e end
local toque=cria("RemoteEvent","Toque");local aviso=cria("RemoteEvent","Aviso");local estado=cria("UnreliableRemoteEvent","Estado");local MOD=cria("Folder","Modelos")
local rgb=Color3.fromRGB;local V=Vector3.new;local SP=Enum.Material.SmoothPlastic
-- ---------- mapa: aqui só o que segura o jogador (invisível). O cenário é montado no cliente, sala por sala.
local MAPA=Instance.new("Folder");MAPA.Name="Mapa";MAPA.Parent=workspace
local function bloco(n,t,c,cor,col) local p=Instance.new("Part");p.Name=n;p.Anchored=true;p.Size=t;p.CFrame=c;p.Color=cor or rgb(255,255,255);p.Material=SP;p.Transparency=cor and 0 or 1;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.CanCollide=col~=false;p.CastShadow=false;p.Parent=MAPA;return p end
local W=R.W;local TUN={casa=rgb(120,196,240),vovo=rgb(255,176,206),posto=rgb(196,120,76),esgoto=rgb(74,98,82),gelo=rgb(110,176,236),lava=rgb(74,60,96),espaco=rgb(78,70,140),rei=rgb(150,34,66)}
local function caixas(L,z0) for _,q in L do bloco("Solido",V(q[6],q[8],q[7]),CFrame.new(q[1],0,z0-q[2])*CFrame.Angles(0,math.rad(q[3]),0)*CFrame.new(q[4],q[8]/2,-q[5])) end end
local ant="casa";for i,S in R.SALAS do local g=-(i-1)*R.L;local lg=D.lug[S.k];local b=lg.b
	bloco("Chao",V(W+8,4,R.L),CFrame.new(0,-1.85,g-R.L/2));for _,s in {-1,1} do bloco("Lado",V(4,170,R.L),CFrame.new(s*(b+2),80,g-R.L/2));bloco("Portao",V(W/2-15,60,13),CFrame.new(s*(W/4+7.5),30,g-4));bloco("Tunel",V(1,36,8),CFrame.new(s*15.5,18,g-4),TUN[ant]) end
	bloco("Alto",V(W+8,120,13),CFrame.new(0,96,g-4));bloco("Tunel",V(32,1,8),CFrame.new(0,36.4,g-4),TUN[ant]);bloco("Tunel",V(31,.3,9),CFrame.new(0,.04,g-4),TUN[ant]);bloco("Tunel",V(W+6,1,8.6),CFrame.new(0,45.3,g-4),TUN[ant],false);caixas(lg.c,R.zs(i,0));ant=S.k end
bloco("Fim",V(W+8,170,4),CFrame.new(0,80,-7*R.L-2));for k=0,2 do bloco("Degrau",V(52-k*6,1+k,40-k*5),CFrame.new(0,(1+k)/2+.02,R.zs(7,136+k*2.2))) end
bloco("Chao",V(W+8,4,R.CASA+6),CFrame.new(0,-1.85,R.CASA/2+3));bloco("Fundo",V(W+8,170,4),CFrame.new(0,80,R.CASA+1));for _,s in {-1,1} do bloco("Lado",V(4,170,R.CASA+8),CFrame.new(s*(W/2+2),80,R.CASA/2)) end;caixas(D.lug.casa.c,R.CASA)
local LOTE={};for i=1,8 do local s=i%2==1 and -1 or 1;local z=20+math.floor((i-1)/2)*31;LOTE[i]={s=s,x=s*44,z=z};local c=CFrame.new(s*38,0,z)*CFrame.Angles(0,math.rad(-s*90),0)
	bloco("Lote",V(28,.7,38),c*CFrame.new(0,.28,1));bloco("Fundo",V(28,21,1.6),c*CFrame.new(0,10.5,-17));for _,q in {-1,1} do bloco("Lado",V(1.6,10.8,16.5),c*CFrame.new(q*13.6,5.4,-8.6));bloco("Lado",V(1.6,5,20.5),c*CFrame.new(q*13.6,2.5,9.4)) end;bloco("Vaso",V(5.4,7,7),c*CFrame.new(0,3.5,-6.6)) end
-- ---------- modelos (o importador às vezes muda o nome: aceita o nome do pai também)
local function limpo(n) return (string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","")) end
local PANO={v_varal=1,v_janela=1,v_banheira=1,e_boca=1,l_cascata=1,r_bandeira=1,p_bandeiras=1}
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome;local falta={}
	if m then local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=limpo(n);if D.mapa[nome].partes[k] and not r[k] then r[k]=p;break end end end end
		for k,q in D.mapa[nome].partes do local p=r[k];if p then p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=not q.luz;p.Size=V(math.max(.05,q.s[1]),math.max(.05,q.s[3]),math.max(.05,q.s[2]));p.CFrame=CFrame.new(q.c[1],q.c[3],-q.c[2])
			if q.luz then for _,x in p:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end;p.TextureID="";p.Material=Enum.Material.Neon;local c=Color3.fromHex(q.luz);p.Color=Color3.new(c.R^1.6*.95,c.G^1.6*.95,c.B^1.6*.95) end;if PANO[q.de] then p.DoubleSided=true end;p.Parent=pasta else table.insert(falta,k) end end;m:Destroy() end
	if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end;pasta:SetAttribute("falta",#falta);pasta.Parent=MOD
end
task.spawn(function() local n,tot=0,0;for nome in D.mapa do tot+=1;task.spawn(function() if D.ids.modelos[nome] then local ok,e=pcall(carrega,nome,D.ids.modelos[nome]);if not ok then warn("CARGA",nome,e) end else warn("SEM ID",nome) end;n+=1 end) end;while n<tot do task.wait(.1) end;MOD:SetAttribute("pronto",true) end)
-- ---------- jogadores
local J={};local vagas={};local DS;pcall(function() DS=DSS:GetDataStore("descarga1") end);local RK;pcall(function() RK=DSS:GetOrderedDataStore("renda1") end)
local HOJE=function() return math.floor((os.time()-10800)/86400) end
local function manda(p,k,...) aviso:FireClient(p,k,...) end;local function todos(k,...) aviso:FireAllClients(k,...) end
local function junta(L,f) local o={};for _,x in L do table.insert(o,f(x)) end;return table.concat(o,";") end
local function mostra(p) local j=J[p];if not j then return end;p:SetAttribute("mochila",junta(j.mo,function(i) return i.k..":"..i.t..":"..i.r end));p:SetAttribute("estante",junta(j.s.B,function(b) return b.k..":"..b.t..":"..b.m end));p:SetAttribute("lugares",R.lugares(j.s)) end
local function conta(p) local j=J[p];if not j then return end;local s=j.s;local P={};for q in R.UP do P[q]={n=s[q],p=R.preco(q,s) or -1} end;local X={};for k,n in s.D do X[k]=n end;local AC={};for v,b in s.B do AC[v]=math.floor(b.a or 0) end;manda(p,"eu",{A=AC,Q=s.Q,dia=R.diario(s,HOJE()) or 0,sq=s.sq,pr=R.premio(s,1),g=s.g,r=R.total(s),f=R.forca(s.fo),fo=s.fo,cabe=R.cabe(s),up=P,D=X,sala=s.sala,n=s.n}) end
local function ficha(p) local L=p:FindFirstChild("leaderstats");if not L then return end;local s=J[p].s;L.Bichos.Value=s.n;L.Dinheiro.Value=R.curto(s.g) end
local function arma(p,c) local m=MOD:FindFirstChild("casa");local d=m and m:FindFirstChild("desentupidor");local h=c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm");if not d or not h then return end;local e=d:Clone();e.Name="Desentupidor";e.Size=d.Size*.95;e.Anchored=false;e.Massless=true;e.CastShadow=false;e.CFrame=h.CFrame*CFrame.new(0,-.15,-1.6)*CFrame.Angles(-math.pi/2,0,0);local w=Instance.new("WeldConstraint");w.Part0=h;w.Part1=e;w.Parent=e;e.Parent=c end
local function nasce(p) local j=J[p];if not j or not p.Parent then return end;local ok=pcall(function() p:LoadCharacter() end);if not ok then return end;local c=p.Character;if not c then return end;local h=c:WaitForChild("Humanoid",8);local r=c:WaitForChild("HumanoidRootPart",8);if not h or not r then return end;local L=LOTE[j.v];h.WalkSpeed=R.veloc(j.s);h.UseJumpPower=true;h.JumpPower=52;h.BreakJointsOnDeath=true;c:PivotTo(CFrame.new(L.s*12,4,L.z)*CFrame.Angles(0,-L.s*math.pi/2,0))
	task.spawn(function() for _=1,40 do if MOD:GetAttribute("pronto") then break end;task.wait(.5) end;if c.Parent then pcall(arma,p,c) end end);j.imune=os.clock()+3
	h.Died:Connect(function() if J[p]~=j then return end;local n=#j.mo;j.mo={};mostra(p);manda(p,"morreu",n);task.wait(2.6);if J[p]==j then nasce(p) end end) end
local function salva(p) local j=J[p];if not j or not j.ok or not DS then return end;local s=j.s;local d={Q=s.Q,di=s.di,sq=s.sq,g=s.g,D=s.D,B=s.B,sala=s.sala,int=s.int,t=os.time()};for q in R.UP do d[q]=s[q] end;pcall(function() DS:SetAsync("u"..p.UserId,d) end);if RK then pcall(function() RK:SetAsync(tostring(p.UserId),math.floor(math.min(9e15,R.total(s)))) end) end end
local function entra(p) if J[p] then return end;local v=1;while vagas[v] do v+=1 end;vagas[v]=p;local j={s=R.novo(),v=v,mo={},ok=false,bat=0,combo=0,imune=0,dano=0,desc=0,cine={},casa=0};J[p]=j;p:SetAttribute("lote",v)
	local L=Instance.new("Folder");L.Name="leaderstats";for n,cl in {Bichos="IntValue",Dinheiro="StringValue"} do local x=Instance.new(cl);x.Name=n;x.Parent=L end;L.Parent=p
	local off=0;if DS then for t=1,3 do local ok,d=pcall(function() return DS:GetAsync("u"..p.UserId) end);if ok then j.ok=true;if type(d)=="table" then j.s=R.limpa(d);off=R.offline(j.s,os.time()-(tonumber(d.t) or os.time()));local tt=R.total(j.s);if off>0 and tt>0 then for _,b in j.s.B do b.a=(b.a or 0)+off*R.renda(b)/tt end end end;break end;task.wait(t) end end
	if J[p]~=j then return end;while #j.s.Q<3 do table.insert(j.s.Q,R.missao(j.s,rn)) end;mostra(p);nasce(p);ficha(p);if off>0 then j.off=off end end
local function sai(p) salva(p);local j=J[p];if j then vagas[j.v]=nil end;J[p]=nil end
PL.PlayerAdded:Connect(entra);PL.PlayerRemoving:Connect(sai);for _,p in PL:GetPlayers() do task.spawn(entra,p) end
game:BindToClose(function() local n=0;for p in J do n+=1;task.spawn(function() salva(p);n-=1 end) end;local t=os.clock();while n>0 and os.clock()-t<20 do task.wait(.1) end end)
task.spawn(function() while true do task.wait(1);for p,j in J do for _,b in j.s.B do b.a=(b.a or 0)+R.renda(b) end;ficha(p);conta(p);j.sv=(j.sv or 0)+1;if j.sv>=90 then j.sv=0;task.spawn(salva,p) end end end end)
-- ---------- privadas mutantes. est: 0 parada, 1 anda, 2 mira, 3 pula, 4 tonta
local E={};local nid=0;local renasce={}
local function lugar(i) return (rn()-.5)*58,R.zs(i,26+rn()*88) end
local function poe(i,chefe,slot) local S=R.SALAS[i];nid+=1;local t=chefe and 6 or R.roda(R.TAM,rn());local e=chefe and 2.7 or R.TAM[t].e*1.05;local x,z=lugar(i);if chefe then x,z=0,R.zs(i,134) end;local hp=S.hp*(chefe and 16 or e);E[nid]={id=nid,i=i,t=t,e=e,x=x,z=z,hx=x,hz=z,hp=hp,max=hp,est=0,tm=rn()*2,quem={},chefe=chefe,slot=slot,av=0} end
for i in R.SALAS do for s=1,7 do poe(i,false,s) end;poe(i,true,0) end
local function raiz(p) local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid");if r and h and h.Health>0 then return r,h end end
local function salaDe(z) if z>=0 then return 0 end;return math.clamp(math.floor(-z/R.L)+1,1,7) end
local function machuca(p,h,i) local j=J[p];local t=os.clock();if t<j.imune then return end;local S=R.SALAS[i];local f=math.clamp(1+(S.nv-j.s.fo)*.09,.55,3);h:TakeDamage(S.d*f);j.dano=t;j.imune=t+.55;manda(p,"dor") end
local function derrota(e) E[e.id]=nil;local S=R.SALAS[e.i];table.insert(renasce,{t=os.clock()+(e.chefe and R.CHEFE or 5+rn()*3),i=e.i,c=e.chefe,s=e.slot});local ganhou=0
	for p,d in e.quem do local j=J[p];if j and d>=e.max*.12 then ganhou+=1;local g=math.floor(S.ouro*(e.chefe and 14 or R.TAM[e.t].m)*(.8+rn()*.4))+1;j.s.g+=g;local it;if #j.mo<R.cabe(j.s) then it=R.item(e.i,rn,e.chefe);if not e.chefe then it.t=math.max(it.t,e.t>=4 and e.t-1 or 1) end;table.insert(j.mo,it) end;R.faz(j.s,"bate");if e.chefe then R.faz(j.s,"chefe") end;if it and it.r>=2 then R.faz(j.s,"item") end;mostra(p);manda(p,"caiu",e.x,e.z,g,it,#j.mo,R.cabe(j.s));if e.chefe then todos("chefe",p.DisplayName,e.i) end end end
	for p in J do manda(p,"fim",e.id,e.x,e.z,e.e,e.i) end end
local function golpe(p) local j=J[p];local t=os.clock();if t-j.bat<.26 then return end;local r=raiz(p);if not r then return end;if t-j.bat>1.1 then j.combo=0 end;j.bat=t;j.combo=j.combo%3+1;local L={};local x,z=r.Position.X,r.Position.Z
	for _,e in E do local d=math.sqrt((e.x-x)^2+(e.z-z)^2)-e.e*2.2;if d<8.5 then table.insert(L,{d,e}) end end;table.sort(L,function(a,b) return a[1]<b[1] end)
	for q=1,math.min(#L,j.combo==3 and 3 or 1) do local e=L[q][2];local crit=rn()<.08;local d=R.forca(j.s.fo)*(.9+rn()*.2)*(j.combo==3 and 1.7 or 1)*(crit and 2 or 1);e.hp-=d;e.quem[p]=(e.quem[p] or 0)+d;local mx,mz=e.x-x,e.z-z;local m=math.max(.1,math.sqrt(mx*mx+mz*mz))
		if not e.chefe then local k=j.combo==3 and 6 or 1.6;e.x+=mx/m*k/e.e;e.z+=mz/m*k/e.e;if j.combo==3 or crit then e.est=4;e.tm=.7 elseif e.est==2 and rn()<.35 then e.est=4;e.tm=.35 end end
		if e.est==0 then e.est=1 end;for o in J do local ro=raiz(o);if ro and math.abs(ro.Position.Z-e.z)<130 then manda(o,"hit",e.id,math.floor(d+.5),crit or j.combo==3,p.UserId,e.x,e.z) end end;if e.hp<=0 then derrota(e) end end end
-- pisar no pedestal pega o dinheiro guardado
task.spawn(function() while true do task.wait(.15);for p,j in J do local r=raiz(p);if r and r.Position.Z>0 then for v,b in j.s.B do local x,z=R.vaga(j.v,v);if (r.Position.X-x)^2+(r.Position.Z-z)^2<15 and (b.a or 0)>=1 and os.clock()-(b.u or 0)>.8 then b.u=os.clock();local g=math.floor(b.a);b.a-=g;j.s.g+=g;manda(p,"coleta",v,g) end end end end end end)
-- ranking de renda (todos os servidores)
local rank=cria("StringValue","Ranking");local nomes={};task.spawn(function() while true do local L={};if RK then pcall(function() for _,x in RK:GetSortedAsync(false,8):GetCurrentPage() do local id=tonumber(x.key);if id and x.value>0 then if not nomes[id] then local ok,n=pcall(function() return PL:GetNameFromUserIdAsync(id) end);nomes[id]=ok and n or "?" end;table.insert(L,nomes[id].."|"..x.value) end end end) end;rank.Value=table.concat(L,"\n");task.wait(75) end end)
-- cérebro: só salas com gente
local tick=0;RUN.Heartbeat:Connect(function(dt) tick+=dt;if tick<.1 then return end;dt=math.min(tick,.25);tick=0;local t=os.clock();local G={};local perto={}
	for p,j in J do local r,h=raiz(p);if r then local z=r.Position.Z;local i=salaDe(z);if r.Position.Y<-25 then p.Character:PivotTo(CFrame.new(LOTE[j.v].s*12,5,LOTE[j.v].z)) end;table.insert(G,{p=p,r=r,h=h,x=r.Position.X,z=z,y=r.Position.Y,i=i});perto[p]=i;for q=math.max(1,i-1),math.min(7,i+1) do perto[q]=true end
		if i>0 and not j.cine[i] then j.cine[i]=true;if i>j.s.sala then j.s.sala=i;j.imune=t+2;manda(p,"sala",i,true) else manda(p,"sala",i,false) end end end end
	for q=#renasce,1,-1 do local x=renasce[q];if t>=x.t then table.remove(renasce,q);poe(x.i,x.c,x.s) end end
	for _,e in E do if perto[e.i] then local a,ad;for _,g in G do if g.i==e.i then local d=math.sqrt((g.x-e.x)^2+(g.z-e.z)^2);if not ad or d<ad then a,ad=g,d end end end;e.tm-=dt;local ve=(e.chefe and 9 or 13-2.2*e.e)
		if e.est==4 then if e.tm<=0 then e.est=1;e.tm=.3 end
		elseif e.est==3 then if e.tm<=0 then e.x,e.z=e.tx,e.tz;local raio=4.2+2.6*e.e;for _,g in G do if (g.x-e.x)^2+(g.z-e.z)^2<raio*raio and g.y<R.alt(g.x,g.z)+8.5 then machuca(g.p,g.h,e.i) end end;e.est=1;e.tm=e.chefe and .75 or 1.5 end
		elseif e.est==2 then if e.tm<=0 then e.est=3;e.tm=.4 end
		elseif a and ad<(e.chefe and 48 or 40) then e.est=1;local dx,dz=(a.x-e.x)/math.max(ad,.1),(a.z-e.z)/math.max(ad,.1);local alc=e.chefe and 26 or 13;if ad<alc and e.tm<=0 then e.est=2;e.tm=e.chefe and .85 or .7;local k=math.min(1,alc/math.max(ad,.1));e.tx,e.tz=e.x+(a.x-e.x)*k,e.z+(a.z-e.z)*k elseif ad>4+e.e*2 then e.x+=dx*ve*dt;e.z+=dz*ve*dt end
		else e.est=0;local dx,dz=e.hx-e.x,e.hz-e.z;local m=math.sqrt(dx*dx+dz*dz);if m>4 then e.x+=dx/m*ve*.7*dt;e.z+=dz/m*ve*.7*dt;e.est=1 elseif e.tm<=0 and not e.chefe then e.tm=3+rn()*4;e.hx,e.hz=lugar(e.i) end end
		local za,zb=R.zs(e.i,148),R.zs(e.i,14);e.x=math.clamp(e.x,-32,32);e.z=math.clamp(e.z,za,zb);if e.tx then e.tx=math.clamp(e.tx,-32,32);e.tz=math.clamp(e.tz,za,zb) end end end
	local f=function(x) return math.floor(x*10+.5)/10 end;local C={};for p in J do local i=perto[p];if i then for q=math.max(1,i-1),math.min(7,i+1) do if not C[q] then local L={};for _,e in E do if e.i==q then table.insert(L,{e.id,f(e.x),f(e.z),e.est,math.ceil(e.hp/e.max*100),f(e.e),e.chefe and 1 or 0,e.est>=2 and e.est<=3 and f(e.tx) or 0,e.est>=2 and e.est<=3 and f(e.tz) or 0}) end end;C[q]=L end;estado:FireClient(p,q,C[q]) end end end end)
-- ---------- pedidos do jogador
local function naCasa(p) local r=raiz(p);local j=J[p];if not r then return false end;local L=LOTE[j.v];return math.abs(r.Position.X-L.x)<34 and math.abs(r.Position.Z-L.z)<22 end
local P={};function P.bate(p) golpe(p) end
function P.descarga(p) local j=J[p];local t=os.clock();if t-j.desc<4 or #j.mo==0 or not naCasa(p) then return end;j.desc=t;local L=j.mo;j.mo={};local b=R.bicho(R.sorte(L,j.s),rn);local novo=not j.s.D[b.k];R.faz(j.s,"desc");if R.B[b.k].r>=2 then R.faz(j.s,"feio") end;local f,g=R.guarda(j.s,b);manda(p,"descarga",L,b,novo,R.renda(b),f,g);task.delay(4.4,function() if J[p]==j then mostra(p) end;local r=R.B[b.k].r;if r>=6 or b.t==5 or b.m==4 then todos("raro",p.DisplayName,b) end end);p:SetAttribute("mochila","");for o in J do if o~=p then manda(o,"outro",j.v,R.B[b.k].r) end end end
function P.compra(p,q) if type(q)~="string" or not R.UP[q] then return end;local j=J[p];if R.compra(j.s,q) then if q=="ve" then local _,h=raiz(p);if h then h.WalkSpeed=R.veloc(j.s) end elseif q=="es" then mostra(p) end;manda(p,"comprou",q);conta(p) end end
function P.casa(p) local j=J[p];local r=raiz(p);local t=os.clock();if not r or t-j.casa<1.5 then return end;if t-j.dano<3 then manda(p,"nao") return end;j.casa=t;local L=LOTE[j.v];p.Character:PivotTo(CFrame.new(L.s*14,4,L.z)*CFrame.Angles(0,-L.s*math.pi/2,0)) end
function P.sala(p,i) local j=J[p];local r=raiz(p);local t=os.clock();if not r or type(i)~="number" or i~=i or t-j.casa<1.5 then return end;i=math.floor(i);if i<1 or i>math.max(1,j.s.sala) then return end;if t-j.dano<3 then manda(p,"nao") return end;j.casa=t;j.imune=t+2;p.Character:PivotTo(CFrame.new(0,4,R.zs(i,14))) end
local function pedestal(p) local r=raiz(p);local j=J[p];if not r or r.Position.Z<0 then return end;local m,md;for v,b in j.s.B do local x,z=R.vaga(j.v,v);local d=(r.Position.X-x)^2+(r.Position.Z-z)^2;if d<15 and (not md or d<md) then m,md=v,d end end;return m end
function P.vende(p,v) local j=J[p];if type(v)~="number" or v~=pedestal(p) or #j.s.B<2 then return end;local b=table.remove(j.s.B,v);local g=R.preco_v(b);j.s.g+=g;mostra(p);manda(p,"vendeu",v,g);conta(p) end
function P.missao(p,i) local j=J[p];if type(i)~="number" then return end;local q=j.s.Q[i];if not q or q.n<q.a then return end;j.s.g+=q.p;table.remove(j.s.Q,i);table.insert(j.s.Q,i,R.missao(j.s,rn));manda(p,"ganhou",q.p);conta(p) end
function P.premio(p) local j=J[p];local d=R.diario(j.s,HOJE());if not d then return end;j.s.di=HOJE();j.s.sq=d;local g=R.premio(j.s,d);j.s.g+=g;local b;if d==7 then local k=({"lingua","narigudo"})[rn(2)];b={k=k,t=3,m=1};R.guarda(j.s,b);mostra(p) end;manda(p,"ganhou",g,b);conta(p);task.spawn(salva,p) end
function P.pronto(p) local j=J[p];if j.pronto then return end;j.pronto=true;for _=1,60 do if raiz(p) then break end;task.wait(.25) end;if J[p]~=j then return end;conta(p);if not j.s.int then j.s.int=true;manda(p,"bemvindo") elseif j.off then manda(p,"offline",j.off);j.off=nil end end
local cota={};toque.OnServerEvent:Connect(function(p,k,a) local t=os.clock();local c=cota[p];if not c or t-c[1]>1 then c={t,0};cota[p]=c end;c[2]+=1;if c[2]>25 or not J[p] or type(k)~="string" or not P[k] then return end;P[k](p,a) end);PL.PlayerRemoving:Connect(function(p) cota[p]=nil end)
