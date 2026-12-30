-- servidor: dono de tudo. Mapa, privadas mutantes, golpes, drops, descarga, dinheiro e salvamento.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local HS=game:GetService("HttpService");local DSS=game:GetService("DataStoreService")
PL.CharacterAutoLoads=false
local R=require(RS:WaitForChild("Regras"));local D=HS:JSONDecode(require(RS:WaitForChild("Dados")));local rn=math.random
local function cria(cl,n) local e=Instance.new(cl);e.Name=n;e.Parent=RS;return e end
local toque=cria("RemoteEvent","Toque");local aviso=cria("RemoteEvent","Aviso");local estado=cria("UnreliableRemoteEvent","Estado");local MOD=cria("Folder","Modelos")
local Cu,Ci=Enum.PartType.Block,Enum.PartType.Cylinder;local rgb=Color3.fromRGB;local V=Vector3.new;local SP=Enum.Material.SmoothPlastic
-- ---------- mapa: chão e paredes em peças simples
local MAPA=Instance.new("Folder");MAPA.Name="Mapa";MAPA.Parent=workspace
local function bloco(n,t,c,cor,mat,col) local p=Instance.new("Part");p.Name=n;p.Anchored=true;p.Size=t;p.CFrame=c;p.Color=cor;p.Material=mat or SP;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.CanCollide=col~=false;p.CastShadow=false;p.Parent=MAPA;return p end
local function azulejo(p,face,img,tam,cor) local id=D.ids.imagens[img];if not id then return end;local t=Instance.new("Texture");t.Texture="rbxassetid://"..id;t.Face=face;t.StudsPerTileU=tam;t.StudsPerTileV=tam;t.Color3=cor or rgb(255,255,255);t.Parent=p end
local N=Enum.NormalId
local TEMA={ -- chão, parede, topo, imagem do chão, da parede
	casa={rgb(150,226,255),rgb(255,255,255),rgb(80,190,255),"piso","azulejo"},vovo={rgb(255,190,220),rgb(255,226,238),rgb(255,110,170),"piso","azulejo"},posto={rgb(196,180,140),rgb(228,206,150),rgb(230,70,60),"piso","azulejo"},
	esgoto={rgb(96,120,80),rgb(104,128,86),rgb(120,220,60),"pedra","tijolo"},gelo={rgb(190,232,255),rgb(214,242,255),rgb(120,190,255),"gelo","azulejo"},lava={rgb(74,52,58),rgb(92,62,66),rgb(255,120,30),"pedra","tijolo"},
	espaco={rgb(84,66,160),rgb(66,50,130),rgb(80,255,200),"piso","painel"},rei={rgb(255,220,120),rgb(200,40,70),rgb(255,200,50),"piso","azulejo"}}
local W=R.W;local function sala(nome,z0,z1) -- z0 maior que z1
	local T=TEMA[nome];local c=(z0+z1)/2;local l=z0-z1;local ch=bloco("Chao_"..nome,V(W,4,l),CFrame.new(0,-2,c),T[1]);azulejo(ch,N.Top,T[4],16)
	for _,s in {-1,1} do local p=bloco("Parede",V(4,36,l),CFrame.new(s*(W/2+2),14,c),T[2]);azulejo(p,s<0 and N.Right or N.Left,T[5],18);bloco("Topo",V(6,2,l),CFrame.new(s*(W/2+2),33,c),T[3]);bloco("Rodape",V(1.2,2.4,l),CFrame.new(s*(W/2-.6),1.2,c),T[3],nil,false) end
end
sala("casa",R.CASA,0);do local T=TEMA.casa;local p=bloco("Fundo",V(W+8,36,4),CFrame.new(0,14,R.CASA+2),T[2]);azulejo(p,N.Front,T[5],18);bloco("Topo",V(W+8,2,6),CFrame.new(0,33,R.CASA+2),T[3]) end
bloco("Linha",V(W,.3,1.6),CFrame.new(0,.1,0),rgb(255,60,80),Enum.Material.Neon,false)
local ORD={};for i,S in R.SALAS do ORD[S.k]=i;local z0=-(i-1)*R.L;sala(S.k,z0,z0-R.L)
	local T=TEMA[S.k];for _,s in {-1,1} do local p=bloco("Portal",V(W/2-17,36,4),CFrame.new(s*(W/4+8.5),14,z0),T[2]);azulejo(p,N.Back,T[5],18);azulejo(p,N.Front,T[5],18);bloco("Batente",V(3,24,6),CFrame.new(s*18.5,12,z0),T[3]) end
	local a=bloco("Placa",V(40,9,5),CFrame.new(0,26.5,z0),T[3]);a:SetAttribute("sala",i);bloco("Cima",V(34,8,4),CFrame.new(0,34.5,z0),T[2]);bloco("Ninho",V(.4,34,34),CFrame.new(0,.12,z0-R.L+34)*CFrame.Angles(0,0,math.pi/2),T[3],nil,false).Shape=Ci end
do local z=-7*R.L;bloco("Fim",V(W+8,36,4),CFrame.new(0,14,z-2),TEMA.rei[2]);bloco("Topo",V(W+8,2,6),CFrame.new(0,33,z-2),TEMA.rei[3]) end
for _,s in {-1,1} do bloco("Teto",V(4,140,R.CASA+7*R.L+20),CFrame.new(s*(W/2+4),104,(R.CASA-7*R.L)/2),rgb(255,255,255)).Transparency=1 end;bloco("Tapa",V(W+8,140,4),CFrame.new(0,104,R.CASA+4),rgb(255,255,255)).Transparency=1
-- lotes: 4 de cada lado
local LOTE={};for i=1,8 do local s=i%2==1 and -1 or 1;local z=20+math.floor((i-1)/2)*31;LOTE[i]={s=s,x=s*44,z=z};local b=bloco("Lote",V(38,.5,28),CFrame.new(s*37,.1,z),rgb(255,255,255));azulejo(b,N.Top,"piso",7,rgb(255,255,255));b:SetAttribute("lote",i);bloco("Borda",V(.8,1,28),CFrame.new(s*18,.5,z),rgb(255,200,60),nil,false);for _,q in {-14,14} do bloco("Borda",V(38,1,.8),CFrame.new(s*37,.5,z+q),rgb(255,200,60),nil,false) end
	for v=1,R.VAGAS do local x,zz=R.vaga(i,v);bloco("Vaga",V(.7,4.4,4.4),CFrame.new(x,.6,zz)*CFrame.Angles(0,0,math.pi/2),rgb(90,200,255),nil,false).Shape=Ci end end
-- ---------- modelos (o importador às vezes muda o nome: aceita o nome do pai também)
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome;local falta={}
	if m then local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","");if D.mapa[nome].partes[k] and not r[k] then r[k]=p;break end end end end
		for k,q in D.mapa[nome].partes do local p=r[k];if p then p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=nome~="objetos";p.Size=V(math.max(.05,q.s[1]),math.max(.05,q.s[3]),math.max(.05,q.s[2]));p.CFrame=CFrame.new(q.c[1],q.c[3],-q.c[2]);p.Parent=pasta else table.insert(falta,k) end end;m:Destroy() end
	if #falta>0 then warn("FALTOU",nome,table.concat(falta," ")) end;pasta:SetAttribute("falta",#falta);pasta.Parent=MOD
end
local function objeto(n,x,z,g,e) local o=MOD:FindFirstChild("objetos");local p=o and o:FindFirstChild(n);if not p then return end;local c=p:Clone();c.Size=p.Size*e;c.CFrame=CFrame.new(x,0,z)*CFrame.Angles(0,math.rad(g),0)*CFrame.new(p.Position*e);c.Parent=MAPA end
local ENF={vovo={"banheira","pia","patao"},posto={"bomba","barril","bomba"},esgoto={"curva","cogumelao","barril"},gelo={"gelao","patao","gelao"},lava={"vulcaozinho","gelao","vulcaozinho"},espaco={"foguete","cogumelao","foguete"},rei={"pilar","pilar","banheira"}}
task.spawn(function() local n,tot=0,0;for nome in D.mapa do tot+=1;task.spawn(function() if D.ids.modelos[nome] then carrega(nome,D.ids.modelos[nome]) else warn("SEM ID",nome) end;n+=1 end) end;while n<tot do task.wait(.1) end;MOD:SetAttribute("pronto",true)
	local g=Random.new(5);for i,S in R.SALAS do local E=ENF[S.k];for q=1,8 do local s=q%2==1 and -1 or 1;local z=-(i-1)*R.L-14-math.floor((q-1)/2)*38-g:NextNumber(0,8);local k=E[(q-1)%3+1];if S.k=="lava" and k=="gelao" then k="vulcaozinho" end;objeto(k,s*(W/2-(k=="banheira" and 9 or 7)),z,-s*(90-g:NextNumber(-20,20)),g:NextNumber(1.1,1.7)) end end
	objeto("patao",0,R.CASA-9,180,1.9);objeto("pia",-20,R.CASA-6,180,1.6);objeto("pia",20,R.CASA-6,180,1.6) end)
-- ---------- jogadores
local J={};local vagas={};local DS;pcall(function() DS=DSS:GetDataStore("descarga1") end)
local function manda(p,k,...) aviso:FireClient(p,k,...) end;local function todos(k,...) aviso:FireAllClients(k,...) end
local function junta(L,f) local o={};for _,x in L do table.insert(o,f(x)) end;return table.concat(o,";") end
local function mostra(p) local j=J[p];if not j then return end;p:SetAttribute("mochila",junta(j.mo,function(i) return i.k..":"..i.t..":"..i.r end));p:SetAttribute("estante",junta(j.s.B,function(b) return b.k..":"..b.t..":"..b.m end));p:SetAttribute("lugares",R.lugares(j.s)) end
local function conta(p) local j=J[p];if not j then return end;local s=j.s;local P={};for q in R.UP do P[q]={n=s[q],p=R.preco(q,s) or -1} end;local X={};for k,n in s.D do X[k]=n end;manda(p,"eu",{g=s.g,r=R.total(s),f=R.forca(s.fo),fo=s.fo,cabe=R.cabe(s),up=P,D=X,sala=s.sala,n=s.n}) end
local function ficha(p) local L=p:FindFirstChild("leaderstats");if not L then return end;local s=J[p].s;L.Bichos.Value=s.n;L.Dinheiro.Value=R.curto(s.g) end
local function arma(p,c) local m=MOD:FindFirstChild("casa");local d=m and m:FindFirstChild("desentupidor");local h=c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm");if not d or not h then return end;local e=d:Clone();e.Name="Desentupidor";e.Size=d.Size*.95;e.Anchored=false;e.Massless=true;e.CastShadow=false;e.CFrame=h.CFrame*CFrame.new(0,-.15,-1.6)*CFrame.Angles(-math.pi/2,0,0);local w=Instance.new("WeldConstraint");w.Part0=h;w.Part1=e;w.Parent=e;e.Parent=c end
local function nasce(p) local j=J[p];if not j or not p.Parent then return end;local ok=pcall(function() p:LoadCharacter() end);if not ok then return end;local c=p.Character;if not c then return end;local h=c:WaitForChild("Humanoid",8);local r=c:WaitForChild("HumanoidRootPart",8);if not h or not r then return end;local L=LOTE[j.v];h.WalkSpeed=R.veloc(j.s);h.UseJumpPower=true;h.JumpPower=52;h.BreakJointsOnDeath=true;c:PivotTo(CFrame.new(L.s*12,4,L.z)*CFrame.Angles(0,-L.s*math.pi/2,0))
	task.spawn(function() for _=1,40 do if MOD:GetAttribute("pronto") then break end;task.wait(.5) end;if c.Parent then pcall(arma,p,c) end end);j.imune=os.clock()+3
	h.Died:Connect(function() if J[p]~=j then return end;local n=#j.mo;j.mo={};mostra(p);manda(p,"morreu",n);task.wait(2.6);if J[p]==j then nasce(p) end end) end
local function salva(p) local j=J[p];if not j or not j.ok or not DS then return end;local s=j.s;local d={g=s.g,D=s.D,B=s.B,sala=s.sala,int=s.int,t=os.time()};for q in R.UP do d[q]=s[q] end;pcall(function() DS:SetAsync("u"..p.UserId,d) end) end
local function entra(p) if J[p] then return end;local v=1;while vagas[v] do v+=1 end;vagas[v]=p;local j={s=R.novo(),v=v,mo={},ok=false,bat=0,combo=0,imune=0,dano=0,desc=0,cine={},casa=0};J[p]=j;p:SetAttribute("lote",v)
	local L=Instance.new("Folder");L.Name="leaderstats";for n,cl in {Bichos="IntValue",Dinheiro="StringValue"} do local x=Instance.new(cl);x.Name=n;x.Parent=L end;L.Parent=p
	local off=0;if DS then for t=1,3 do local ok,d=pcall(function() return DS:GetAsync("u"..p.UserId) end);if ok then j.ok=true;if type(d)=="table" then j.s=R.limpa(d);off=R.offline(j.s,os.time()-(tonumber(d.t) or os.time()));j.s.g+=off end;break end;task.wait(t) end end
	if J[p]~=j then return end;mostra(p);nasce(p);ficha(p);if off>0 then j.off=off end end
local function sai(p) salva(p);local j=J[p];if j then vagas[j.v]=nil end;J[p]=nil end
PL.PlayerAdded:Connect(entra);PL.PlayerRemoving:Connect(sai);for _,p in PL:GetPlayers() do task.spawn(entra,p) end
game:BindToClose(function() local n=0;for p in J do n+=1;task.spawn(function() salva(p);n-=1 end) end;local t=os.clock();while n>0 and os.clock()-t<20 do task.wait(.1) end end)
task.spawn(function() while true do task.wait(1);for p,j in J do local g=R.total(j.s);if g>0 then j.s.g+=g end;ficha(p);conta(p);j.sv=(j.sv or 0)+1;if j.sv>=90 then j.sv=0;task.spawn(salva,p) end end end end)
-- ---------- privadas mutantes. est: 0 parada, 1 anda, 2 mira, 3 pula, 4 tonta
local E={};local nid=0;local renasce={}
local function lugar(i) return (rn()-.5)*(W-44),-(i-1)*R.L-26-rn()*(R.L-74) end
local function poe(i,chefe,slot) local S=R.SALAS[i];nid+=1;local t=chefe and 6 or R.roda(R.TAM,rn());local e=chefe and 2.7 or R.TAM[t].e*1.05;local x,z=lugar(i);if chefe then x,z=0,-i*R.L+34 end;local hp=S.hp*(chefe and 16 or e);E[nid]={id=nid,i=i,t=t,e=e,x=x,z=z,hx=x,hz=z,hp=hp,max=hp,est=0,tm=rn()*2,quem={},chefe=chefe,slot=slot,av=0} end
for i in R.SALAS do for s=1,7 do poe(i,false,s) end;poe(i,true,0) end
local function raiz(p) local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid");if r and h and h.Health>0 then return r,h end end
local function salaDe(z) if z>=0 then return 0 end;return math.clamp(math.floor(-z/R.L)+1,1,7) end
local function machuca(p,h,i) local j=J[p];local t=os.clock();if t<j.imune then return end;local S=R.SALAS[i];local f=math.clamp(1+(S.nv-j.s.fo)*.09,.55,3);h:TakeDamage(S.d*f);j.dano=t;j.imune=t+.55;manda(p,"dor") end
local function derrota(e) E[e.id]=nil;local S=R.SALAS[e.i];table.insert(renasce,{t=os.clock()+(e.chefe and R.CHEFE or 5+rn()*3),i=e.i,c=e.chefe,s=e.slot});local ganhou=0
	for p,d in e.quem do local j=J[p];if j and d>=e.max*.12 then ganhou+=1;local g=math.floor(S.ouro*(e.chefe and 14 or R.TAM[e.t].m)*(.8+rn()*.4))+1;j.s.g+=g;local it;if #j.mo<R.cabe(j.s) then it=R.item(e.i,rn,e.chefe);if not e.chefe then it.t=math.max(it.t,e.t>=4 and e.t-1 or 1) end;table.insert(j.mo,it) end;mostra(p);manda(p,"caiu",e.x,e.z,g,it,#j.mo,R.cabe(j.s));if e.chefe then todos("chefe",p.DisplayName,e.i) end end end
	for p in J do manda(p,"fim",e.id,e.x,e.z,e.e,e.i) end end
local function golpe(p) local j=J[p];local t=os.clock();if t-j.bat<.26 then return end;local r=raiz(p);if not r then return end;if t-j.bat>1.1 then j.combo=0 end;j.bat=t;j.combo=j.combo%3+1;local L={};local x,z=r.Position.X,r.Position.Z
	for _,e in E do local d=math.sqrt((e.x-x)^2+(e.z-z)^2)-e.e*2.2;if d<8.5 then table.insert(L,{d,e}) end end;table.sort(L,function(a,b) return a[1]<b[1] end)
	for q=1,math.min(#L,j.combo==3 and 3 or 1) do local e=L[q][2];local crit=rn()<.08;local d=R.forca(j.s.fo)*(.9+rn()*.2)*(j.combo==3 and 1.7 or 1)*(crit and 2 or 1);e.hp-=d;e.quem[p]=(e.quem[p] or 0)+d;local mx,mz=e.x-x,e.z-z;local m=math.max(.1,math.sqrt(mx*mx+mz*mz))
		if not e.chefe then local k=j.combo==3 and 6 or 1.6;e.x+=mx/m*k/e.e;e.z+=mz/m*k/e.e;if j.combo==3 or crit then e.est=4;e.tm=.7 elseif e.est==2 and rn()<.35 then e.est=4;e.tm=.35 end end
		if e.est==0 then e.est=1 end;for o in J do local ro=raiz(o);if ro and math.abs(ro.Position.Z-e.z)<130 then manda(o,"hit",e.id,math.floor(d+.5),crit or j.combo==3,p.UserId,e.x,e.z) end end;if e.hp<=0 then derrota(e) end end end
-- cérebro: só salas com gente
local tick=0;RUN.Heartbeat:Connect(function(dt) tick+=dt;if tick<.1 then return end;dt=math.min(tick,.25);tick=0;local t=os.clock();local G={};local perto={}
	for p,j in J do local r,h=raiz(p);if r then local z=r.Position.Z;local i=salaDe(z);if r.Position.Y<-25 then p.Character:PivotTo(CFrame.new(LOTE[j.v].s*12,5,LOTE[j.v].z)) end;table.insert(G,{p=p,r=r,h=h,x=r.Position.X,z=z,y=r.Position.Y,i=i});perto[p]=i;for q=math.max(1,i-1),math.min(7,i+1) do perto[q]=true end
		if i>0 and not j.cine[i] then j.cine[i]=true;if i>j.s.sala then j.s.sala=i;j.imune=t+4.6;manda(p,"sala",i,true) else manda(p,"sala",i,false) end end end end
	for q=#renasce,1,-1 do local x=renasce[q];if t>=x.t then table.remove(renasce,q);poe(x.i,x.c,x.s) end end
	for _,e in E do if perto[e.i] then local a,ad;for _,g in G do if g.i==e.i then local d=math.sqrt((g.x-e.x)^2+(g.z-e.z)^2);if not ad or d<ad then a,ad=g,d end end end;e.tm-=dt;local ve=(e.chefe and 9 or 13-2.2*e.e)
		if e.est==4 then if e.tm<=0 then e.est=1;e.tm=.3 end
		elseif e.est==3 then if e.tm<=0 then e.x,e.z=e.tx,e.tz;local raio=4.2+2.6*e.e;for _,g in G do if (g.x-e.x)^2+(g.z-e.z)^2<raio*raio and g.y<9 then machuca(g.p,g.h,e.i) end end;e.est=1;e.tm=e.chefe and .75 or 1.5 end
		elseif e.est==2 then if e.tm<=0 then e.est=3;e.tm=.4 end
		elseif a and ad<(e.chefe and 48 or 40) then e.est=1;local dx,dz=(a.x-e.x)/math.max(ad,.1),(a.z-e.z)/math.max(ad,.1);local alc=e.chefe and 26 or 13;if ad<alc and e.tm<=0 then e.est=2;e.tm=e.chefe and .85 or .7;local k=math.min(1,alc/math.max(ad,.1));e.tx,e.tz=e.x+(a.x-e.x)*k,e.z+(a.z-e.z)*k elseif ad>4+e.e*2 then e.x+=dx*ve*dt;e.z+=dz*ve*dt end
		else e.est=0;local dx,dz=e.hx-e.x,e.hz-e.z;local m=math.sqrt(dx*dx+dz*dz);if m>4 then e.x+=dx/m*ve*.7*dt;e.z+=dz/m*ve*.7*dt;e.est=1 elseif e.tm<=0 and not e.chefe then e.tm=3+rn()*4;e.hx,e.hz=lugar(e.i) end end
		local z0=-(e.i-1)*R.L;e.x=math.clamp(e.x,-W/2+8,W/2-8);e.z=math.clamp(e.z,z0-R.L+8,z0-10);if e.tx then e.tx=math.clamp(e.tx,-W/2+8,W/2-8);e.tz=math.clamp(e.tz,z0-R.L+8,z0-10) end end end
	local f=function(x) return math.floor(x*10+.5)/10 end;local C={};for p in J do local i=perto[p];if i then for q=math.max(1,i-1),math.min(7,i+1) do if not C[q] then local L={};for _,e in E do if e.i==q then table.insert(L,{e.id,f(e.x),f(e.z),e.est,math.ceil(e.hp/e.max*100),f(e.e),e.chefe and 1 or 0,e.est>=2 and e.est<=3 and f(e.tx) or 0,e.est>=2 and e.est<=3 and f(e.tz) or 0}) end end;C[q]=L end;estado:FireClient(p,q,C[q]) end end end end)
-- ---------- pedidos do jogador
local function naCasa(p) local r=raiz(p);local j=J[p];if not r then return false end;local L=LOTE[j.v];return math.abs(r.Position.X-L.x)<34 and math.abs(r.Position.Z-L.z)<22 end
local P={};function P.bate(p) golpe(p) end
function P.descarga(p) local j=J[p];local t=os.clock();if t-j.desc<4 or #j.mo==0 or not naCasa(p) then return end;j.desc=t;local L=j.mo;j.mo={};local b=R.bicho(R.sorte(L,j.s),rn);local novo=not j.s.D[b.k];local f,g=R.guarda(j.s,b);manda(p,"descarga",L,b,novo,R.renda(b),f,g);task.delay(4.4,function() if J[p]==j then mostra(p) end;local r=R.B[b.k].r;if r>=6 or b.t==5 or b.m==4 then todos("raro",p.DisplayName,b) end end);p:SetAttribute("mochila","");for o in J do if o~=p then manda(o,"outro",j.v,R.B[b.k].r) end end end
function P.compra(p,q) if type(q)~="string" or not R.UP[q] then return end;local j=J[p];if R.compra(j.s,q) then if q=="ve" then local _,h=raiz(p);if h then h.WalkSpeed=R.veloc(j.s) end elseif q=="es" then mostra(p) end;manda(p,"comprou",q);conta(p) end end
function P.casa(p) local j=J[p];local r=raiz(p);local t=os.clock();if not r or t-j.casa<1.5 then return end;if t-j.dano<3 then manda(p,"nao") return end;j.casa=t;local L=LOTE[j.v];p.Character:PivotTo(CFrame.new(L.s*14,4,L.z)*CFrame.Angles(0,-L.s*math.pi/2,0)) end
function P.sala(p,i) local j=J[p];local r=raiz(p);local t=os.clock();if not r or type(i)~="number" or i~=i or t-j.casa<1.5 then return end;i=math.floor(i);if i<1 or i>math.max(1,j.s.sala) or r.Position.Z<0 then return end;j.casa=t;j.imune=t+2;p.Character:PivotTo(CFrame.new(0,4,-(i-1)*R.L-9)) end
function P.pronto(p) local j=J[p];if j.pronto then return end;j.pronto=true;for _=1,60 do if raiz(p) then break end;task.wait(.25) end;if J[p]~=j then return end;conta(p);if not j.s.int then j.s.int=true;j.imune=os.clock()+14;manda(p,"abertura") elseif j.off then manda(p,"offline",j.off);j.off=nil end end
local cota={};toque.OnServerEvent:Connect(function(p,k,a) local t=os.clock();local c=cota[p];if not c or t-c[1]>1 then c={t,0};cota[p]=c end;c[2]+=1;if c[2]>25 or not J[p] or type(k)~="string" or not P[k] then return end;P[k](p,a) end);PL.PlayerRemoving:Connect(function(p) cota[p]=nil end)
