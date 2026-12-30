-- o jogo no aparelho: carrega, monta a arena, anima os dois gigantes, câmera, botões e efeitos
local RS=game:GetService("ReplicatedStorage");local RUN=game:GetService("RunService");local PL=game:GetService("Players");local UIS=game:GetService("UserInputService");local HS=game:GetService("HttpService");local CP=game:GetService("ContentProvider");local LI=game:GetService("Lighting");local SG=game:GetService("StarterGui")
local eu=PL.LocalPlayer;local S=4;local cam=workspace.CurrentCamera
for _,t in {Enum.CoreGuiType.Health,Enum.CoreGuiType.Backpack,Enum.CoreGuiType.EmotesMenu,Enum.CoreGuiType.PlayerList} do pcall(function() SG:SetCoreGuiEnabled(t,false) end) end
local Dt=RS:WaitForChild("Dados");local D=HS:JSONDecode(require(Dt));local Poses=require(RS:WaitForChild("Poses"));local Boneco=require(RS:WaitForChild("Boneco"));local Ef=require(RS:WaitForChild("Efeitos"));local Tela=require(RS:WaitForChild("Tela"));local Luta=require(RS:WaitForChild("Luta"))
local toque,aviso,anda,estado=RS:WaitForChild("Toque"),RS:WaitForChild("Aviso"),RS:WaitForChild("Anda"),RS:WaitForChild("Estado");local MOD=RS:WaitForChild("Modelos")
local fila={};local trata=function(...) table.insert(fila,{...}) end;aviso.OnClientEvent:Connect(function(...) trata(...) end)
-- ---------- tela de espera
local espera=Instance.new("ScreenGui");espera.IgnoreGuiInset=true;espera.DisplayOrder=50;espera.ResetOnSpawn=false;espera.Parent=eu:WaitForChild("PlayerGui");local ef=Instance.new("Frame");ef.Size=UDim2.fromScale(1,1);ef.BackgroundColor3=Color3.fromRGB(14,20,48);ef.BorderSizePixel=0;ef.Parent=espera;local gr=Instance.new("UIGradient");gr.Rotation=90;gr.Color=ColorSequence.new(Color3.fromRGB(150,160,255),Color3.fromRGB(255,190,140));gr.Parent=ef
local et=Instance.new("TextLabel");et.BackgroundTransparency=1;et.AnchorPoint=Vector2.new(.5,.5);et.Position=UDim2.fromScale(.5,.5);et.Size=UDim2.new(1,0,0,60);et.Font=Enum.Font.FredokaOne;et.TextSize=30;et.TextColor3=Color3.fromRGB(255,236,200);et.Text=Tela.T.carrega;et.Parent=ef
local ev=true;task.spawn(function() local n=0;while ev do n=(n+1)%4;et.Text=Tela.T.carrega..string.rep(".",n);task.wait(.35) end end)
pcall(function() game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen() end)
cam.CameraType=Enum.CameraType.Scriptable;cam.CFrame=CFrame.lookAt(Vector3.new(-60,60,-140),Vector3.new(0,20,0))
local t0=os.clock();while not MOD:GetAttribute("pronto") and os.clock()-t0<60 do task.wait(.1) end;pcall(function() local L=MOD:GetDescendants();CP:PreloadAsync(L) end)
Ef.sons(D.ids.sons or {})
-- ---------- arena
local arena=Instance.new("Folder");arena.Name="Arena";arena.Parent=workspace;local costa=MOD:FindFirstChild("costa");local luzes={}
local function bota(n,x,z,g,e,y) if not costa then return end;local c=CFrame.new(x*S,(y or 0)*S,z*S)*CFrame.Angles(0,math.rad(g or 0),0);e=e or 1;for k,q in D.mapa.costa.partes do if q.de==n then local o=costa:FindFirstChild(k);if o then local p=o:Clone();p.Size=o.Size*e;p.CFrame=c*CFrame.new(o.Position*e);p.CastShadow=string.sub(n,1,4)~="chao" and not string.find(k,"_luz");p.Parent=arena;if string.find(k,"_luz") then table.insert(luzes,p) end end end end;return c end
for _,n in {"chao00","chao01","chao10","chao11"} do bota(n,0,0) end
-- mesma conta do relevo da areia (ferr/costa.py), para nada ficar flutuando
local function altura(x,z) local y=-z;local d=math.sqrt(x*x+y*y);local h=.10*math.sin(x*.31+1)*math.sin(y*.27)+.05*math.sin(x*.9+y*.7);local k=math.clamp((d-33)/9,0,1);k=k*k*(3-2*k);local c=math.clamp((d-47)/16,0,1);local a=math.atan2(y,x);return h+k*(1.5+.7*math.sin(a*5)+.4*math.sin(a*11+1))-c*c*(3-2*c)*6.2 end
local r=Random.new(11);local function anel(n,raio,ang,g,e,y) local a=math.rad(ang);local x,z=math.sin(a)*raio,math.cos(a)*raio;local h=y;if n~="pier" then h=altura(x,z);if n=="casaA" or n=="casaB" then for _,q in {{2,2},{-2,2},{2,-2},{-2,-2}} do h=math.min(h,altura(x+q[1],z+q[2])) end end;h-=n=="navio" and .5 or .08 end;bota(n,x,z,g or ang+180,e,h) end
anel("navio",45,28,70,1.15,.4);anel("casaA",42,-32,-32,1,1.7);anel("casaB",43.5,-12,-6,1,1.8);anel("casaA",42,128,132,1,1.7);anel("casaB",42,-118,-118,1.05,1.7);anel("pier",54,75,75,1.1,.2);anel("pier",55,-75,105,1.1,.2)
for _,a in {4,62,98,150,176,-52,-92,-140,-166} do anel(r:NextInteger(0,1)==0 and "rochaA" or "rochaB",r:NextNumber(36.5,44),a,r:NextNumber(0,360),r:NextNumber(.8,1.3),.9) end
for _,a in {-44,-24,-2,14,48,112,140,160,-104,-130,-152,-178} do anel(r:NextInteger(0,1)==0 and "pinA" or "pinB",r:NextNumber(41,48),a+r:NextNumber(-3,3),r:NextNumber(0,360),r:NextNumber(.85,1.25),1.2) end
for _,a in {-20,20,90,-64,-90,146,-150} do anel("poste",35.6,a,a+90,1,1.0) end;anel("miudos",37,-6,20,1,1.1);anel("miudos",37,104,200,1,1.1)
for i,p in luzes do if i%2==1 then local l=Instance.new("PointLight");l.Color=Color3.fromRGB(255,176,84);l.Range=26;l.Brightness=1.6;l.Shadows=false;l.Parent=p end end
-- ---------- os dois
local G=MOD:FindFirstChild("gigante") and Boneco.novo(MOD.gigante,D.mapa.gigante,Poses.PAI,"quadril",Poses.GIG,"Gigante");local C=MOD:FindFirstChild("caranguejo") and Boneco.novo(MOD.caranguejo,D.mapa.caranguejo,Poses.PAIC,"corpo",Poses.CAR,"Caranguejo")
if not G or not C then warn("SEM BONECOS");return end
local function luz(p,cor,al,br) if not p then return nil end;local l=Instance.new("PointLight");l.Color=cor;l.Range=al;l.Brightness=br;l.Shadows=false;l.Parent=p;return l end
local AMB=Color3.fromRGB(255,168,58);local lp=luz(G.torso_luz,Color3.fromRGB(255,140,52),46,2.4);local lf=luz(C.lampada_luz,AMB,60,3)
local boca=Instance.new("Part");boca.Anchored=true;boca.CanCollide=false;boca.CanQuery=false;boca.CanTouch=false;boca.Transparency=1;boca.Size=Vector3.one;boca.Parent=workspace;local fogoE=Ef.criaFogo(boca);local cham=Instance.new("Part");cham.Anchored=true;cham.CanCollide=false;cham.CanQuery=false;cham.Transparency=1;cham.Size=Vector3.one;cham.Parent=workspace;Ef.fumaca(cham,Vector3.zero)
-- peças ganhas aparecem no corpo do gigante
local extra={};local PEC={garra={de="maoD",partes={"pincaD","dedoD"},esc=.62,cf=CFrame.new(0,-1.5*S,.9*S)*CFrame.Angles(math.rad(55),math.rad(180),0)},casco={de="anteE",partes={"casco"},esc=.34,cf=CFrame.new(.9*S,-.9*S,.8*S)*CFrame.Angles(math.rad(90),math.rad(35),0)},lampada={de="cabeca",partes={"lampada","casco"},esc=.30,cf=CFrame.new(-1.0*S,2.1*S,-.4*S)}}
local function veste(pc) for _,x in extra do for _,p in x.P do p.p:Destroy() end end;extra={};for k,q in PEC do if pc and pc[k] then local x={de=q.de,cf=q.cf,P={}};local cen,n=Vector3.zero,0;for nome,m in D.mapa.caranguejo.partes do if table.find(q.partes,m.de) and not (k=="lampada" and m.de=="casco" and m.c[3]<9.5) then local o=MOD.caranguejo:FindFirstChild(nome);if o then local p=o:Clone();p.Size=o.Size*q.esc;p.Parent=G.modelo;table.insert(x.P,{p=p,o=o.Position});cen+=o.Position;n+=1 end end end;cen/=math.max(n,1);for _,p in x.P do p.c=CFrame.new((p.o-cen)*q.esc) end;table.insert(extra,x) end end end
-- ---------- estado que chega do servidor
local FA={"intro","luta","vitoria","derrota"};local ES={"livre","esquiva","tropeca","gira","queda","casa","cai"};local SO={"rapido","forte","voadora","toc"};SO[0]="";local AT={"martelo","investida","cracas","facho","belisca"};AT[0]="";local FZ={"aviso","corre","solta"};FZ[0]=""
local X=nil;local g={x=0,z=-10.5,a=0,vel=0,passo=0,dor=0,rug=0,emp=0,def=0,lado=0,frente=1};local c={x=0,z=7.5,a=math.pi,vel=0,passo=0,dor=0};local H;local cor=AMB
estado.OnClientEvent:Connect(function(v) if type(v)~="table" then return end;local o=X;X={fase=FA[v[1]],ft=v[2],gx=v[3],gz=v[4],ga=v[5],ghp=v[6],est=ES[v[7]],et=v[8],dur=v[9],dx=v[10],dz=v[11],soco=SO[v[12]],st=v[13],carga=v[14],def=v[15],fogo=v[16],fol=v[17],esc=v[18],eq=v[19],junta=v[20],fogoC=v[21],rugC=v[22],empC=v[23],esqC=v[24],cx=v[25],cz=v[26],ca=v[27],chp=v[28],atq=AT[v[29]],fz=FZ[v[30]],at=v[31],ax=v[32],az=v[33],exp=v[34],tonto=v[35],f2=v[36],escM=v[37]}
	if H then if not o or math.abs(o.ghp-X.ghp)>.001 then H.vidaG(X.ghp) end;if not o or math.abs(o.chp-X.chp)>.001 then H.vidaC(X.chp) end end end)
-- toques
local ultA=0;H=Tela.novo(D.ids.imagens or {},function(ac,a) toque:FireServer(ac,a);if ac=="A" then Ef.som("clique",.25) end end)
-- ---------- acontecimentos
local VER,AMA,AZU,ROX,DOU=Ef.COR.vermelho,Ef.COR.amarelo,Ef.COR.azul,Ef.COR.roxo,Color3.fromRGB(255,214,92);local BR=Color3.fromRGB(255,244,220)
local function meio(k) return Vector3.new(g.x*S*(1-k)+c.x*S*k,0,g.z*S*(1-k)+c.z*S*k) end;local function peito(o,y) return Vector3.new(o.x*S,y*S,o.z*S) end
local function mao() return G.C.maoD and (G.C.maoD*CFrame.new(0,-3.2,0)).Position or peito(g,6) end
local A={}
function A.valendo() Ef.som("gongo",.8);Ef.musica("noite",.32) end
function A.aviso(q,co) cor=Ef.COR[co] or AMB;Ef.som("av_"..co,.75) end
function A.soco(q) if q=="rapido" then Ef.som("vento",.4,1.2) else Ef.som("vento",.7,.75) end end
function A.dano(n,tp,cr) if tp=="chama" then g.nc=(g.nc or 0)+n;if g.nc>=12 then Ef.numero(peito(c,9),tostring(g.nc),Color3.fromRGB(255,150,60),26);g.nc=0 end;return end
	local gde=n>=26;local p=tp=="empurrao" and meio(.45)+Vector3.new(0,20,0) or tp=="casa" and peito(c,6) or mao();c.dor=gde and 1 or .55;Ef.clarao(p,gde and 7 or 4,tp=="fogo" and Color3.fromRGB(255,140,40) or nil);Ef.faiscas(p,tp=="fogo" and Color3.fromRGB(255,130,40) or nil,gde and 40 or 20);Ef.treme(gde and .55 or .26);Ef.congela(gde and .085 or .045);Ef.numero(p+Vector3.new(0,8,0),tostring(n),cr==1 and DOU or BR,gde and 52 or 36);Ef.som(gde and "pancada" or "soco",gde and 1 or .7);if tp=="fogo" then Ef.som("fogo",.5,1.3) end end
function A.levou(n,tp) g.dor=1;Ef.treme(.6);Ef.lascas(peito(g,7),8);Ef.poeira(peito(g,5),8);Ef.numero(peito(g,12),"-"..n,VER,40);Ef.som("madeira",.9);Ef.congela(.06) end
function A.defendeu() Ef.faiscas((G.C.anteE*CFrame.new(0,-4,4)).Position,AZU,18);Ef.treme(.2);Ef.som("defesa",.7) end
function A.aparou() local p=(G.C.anteE*CFrame.new(0,-4,4)).Position;Ef.clarao(p,8,AZU);Ef.faiscas(p,Color3.fromRGB(180,225,255),44);Ef.congela(.1);Ef.treme(.4);Ef.som("defesa",1,1.35);H.grita("aparou",AZU) end
function A.desviou() Ef.som("vento",.6,1.4);Ef.poeira(peito(g,.6),12) end
function A.esquiva() Ef.poeira(peito(g,.6),14);Ef.som("passo",.8,1.2) end
function A.parou() H.grita("parou",AMA);Ef.treme(.7);Ef.congela(.12);Ef.som("pancada",1,.8);Ef.onda(peito(c,1),12,AMA) end
function A.tonto() Ef.som("tonto",.6) end
function A.preso() H.grita("preso",DOU) end
function A.martelou(x,z) local p=Vector3.new(x*S,2,z*S);Ef.treme(.85);Ef.onda(p,9.5);Ef.poeira(p,26,9);Ef.som("terra",1);Ef.lascas(p,6,{Color3.fromRGB(184,154,121),Color3.fromRGB(120,100,90)}) end
function A.beliscou(x,z) Ef.treme(.3);Ef.poeira(Vector3.new(x*S,2,z*S),8,5);Ef.som("terra",.5,1.4) end
function A.correu() Ef.som("corrida",.9);Ef.poeira(peito(c,1),20,8) end
function A.craca(x,z) local p=Vector3.new(x*S+math.random(-9,9),24+math.random(-8,8),z*S+math.random(-6,6));Ef.craca((C.C.casco*CFrame.new(0,14,0)).Position,p);Ef.som("tiro",.5) end
function A.brilhou() local o=C.lampada_luz;if o then Ef.facho(o.Position,peito(g,9)) end;Ef.som("facho",.9);if X and X.est~="esquiva" then H.cega() end end
function A.apagou() H.grita("apagou",ROX);Ef.som("fogo",.8);if C.lampada_luz then Ef.clarao(C.lampada_luz.Position,9,Color3.fromRGB(255,140,40)) end end
function A.girou() H.grita("girou",BR);Ef.som("ops",.7) end
function A.cara() H.grita("cara",BR);task.delay(.42,function() Ef.treme(.9);Ef.poeira(peito(g,1),30,10);Ef.lascas(peito(g,2),10);Ef.som("terra",1,.9);Ef.som("ops",.7,.8) end) end
function A.toc() H.grita("toc",AZU);Ef.som("defesa",.8,.7) end
function A.quebrou() H.grita("quebrou",VER);Ef.lascas((G.C.anteE).Position,14);Ef.som("madeira",1) end
function A.cansou() if H.meu==3 then H.grita("cansou",AZU) end end;function A.semfolego() if H.meu==2 then H.grita("semfolego",BR) end end
function A.fogo() Ef.som("fogo",.9) end;function A.ruge() g.rug=1;Ef.som("rugido",1);Ef.treme(.6);Ef.onda(peito(g,2),16,Color3.fromRGB(255,190,110),.8) end;function A.empurra() g.emp=1;Ef.som("vento",.7,.9) end
function A.cheia() H.grita("cheia",DOU);Ef.som("cheia",.8) end;function A.falhou() H.grita("falhou",BR) end
function A.casa() Ef.som("vento",1,.6);H.grita("junta",DOU) end
function A.casacaiu() local p=peito(c,1);Ef.treme(1);Ef.congela(.14);Ef.onda(p,24,DOU,.8);Ef.onda(p,15,nil,.5);Ef.poeira(p,44,13);Ef.lascas(p,16);Ef.som("terra",1,.7);Ef.som("pancada",1,.7) end
function A.fase2() H.grita("fase2",VER);Ef.som("rugido",1,1.35);Ef.treme(.7) end
function A.venceu() Ef.musica(nil);Ef.som("vitoria",1);Ef.treme(.9);Ef.poeira(peito(c,1),40,12);task.delay(1.6,function() if X and X.fase=="vitoria" then H.vitoria() end end) end
function A.perdeu() Ef.musica(nil);Ef.som("derrota",1);Ef.lascas(peito(g,8),26);Ef.poeira(peito(g,2),36,12);task.delay(2.3,function() if X and X.fase=="derrota" then H.derrota() end end) end
trata=function(k,a,b,n,pc) if k=="ev" then for _,e in a do local f=A[e[1]];if f then task.spawn(f,e[2],e[3],e[4]) end end elseif k=="postos" then H.postos(a,b);H.noite.Text=Tela.T.noite.." "..tostring(n) elseif k=="comeca" then H.some();H.noite.Text=Tela.T.noite.." "..tostring(a);veste(b);cor=AMB;X=nil;g.x,g.z=0,-10.5;c.x,c.z=0,7.5;task.delay(.5,function() Ef.som("range",.9) end);task.delay(2.35,function() Ef.som("rugido",.8,.9);Ef.treme(.6);Ef.poeira(peito(g,.5),30,11) end) end end
for _,q in fila do trata(table.unpack(q)) end;fila={}
-- ---------- quadro a quadro
local function lerpA(a,b,k) local d=(b-a+math.pi)%(2*math.pi)-math.pi;return a+d*k end
local LEN={cabeca=11,casco=9,boca=16};local cp=Vector3.new(-50,40,-120);local cl=Vector3.new(0,20,0);local tq=0;local pa=0;local pc=0;local tc=0
RUN.RenderStepped:Connect(function(dt)
	dt=math.min(dt,.1);tq+=dt
	-- comando de andar (15 vezes por segundo)
	if H.meu==1 then pa+=dt;if pa>1/15 then pa=0;local x,z=H.dx,H.dz;if UIS:IsKeyDown(Enum.KeyCode.A) then x-=1 end;if UIS:IsKeyDown(Enum.KeyCode.D) then x+=1 end;if UIS:IsKeyDown(Enum.KeyCode.W) then z+=1 end;if UIS:IsKeyDown(Enum.KeyCode.S) then z-=1 end;anda:FireServer(x,z) end end
	if not X then X={fase="intro",ft=0,gx=0,gz=-10.5,ga=0,ghp=1,est="livre",et=0,dur=0,dx=0,dz=0,soco="",st=0,carga=-1,def=0,fogo=0,fol=100,esc=100,escM=100,eq=0,junta=0,fogoC=0,rugC=0,empC=0,esqC=0,cx=0,cz=7.5,ca=math.pi,chp=1,atq="",fz="",at=0,ax=0,az=0,exp=0,tonto=0,f2=0} end
	local E=X;local k=1;if Ef.para>0 then Ef.para-=dt;k=.06 end;local d=dt*k
	E.ft+=dt;E.et+=d;if E.soco~="" then E.st+=d end;if E.carga>=0 then E.carga+=d end;if E.atq~="" then E.at+=d end;E.fogo=math.max(0,E.fogo-dt);E.exp=math.max(0,E.exp-dt);E.tonto=math.max(0,E.tonto-dt)
	-- posições macias
	local f=1-math.exp(-dt*13);local ox,oz=g.x,g.z;g.x+=(E.gx-g.x)*f;g.z+=(E.gz-g.z)*f;g.a=lerpA(g.a,E.ga,f);local vx,vz=(g.x-ox)/dt,(g.z-oz)/dt;local v=math.sqrt(vx*vx+vz*vz);g.vel+=(v-g.vel)*math.min(1,dt*9);local fx,fz=math.sin(g.a),math.cos(g.a);local fr=vx*fx+vz*fz;g.frente=fr<-.5 and -1 or 1;local la=(vx*fz-vz*fx)/6;g.lado+=(math.clamp(la,-1,1)-g.lado)*math.min(1,dt*8)
	local ps=g.passo;g.passo+=d*math.min(g.vel,7)*1.05;if g.vel>1.2 and E.est=="livre" and math.floor(ps/math.pi+.5)~=math.floor(g.passo/math.pi+.5) then Ef.som("passo",.55);Ef.treme(.07);Ef.poeira(peito(g,.3),5,4) end
	ox,oz=c.x,c.z;c.x+=(E.cx-c.x)*f;c.z+=(E.cz-c.z)*f;c.a=lerpA(c.a,E.ca,f);v=math.sqrt((c.x-ox)^2+(c.z-oz)^2)/dt;c.vel+=(v-c.vel)*math.min(1,dt*9);c.passo+=d*math.min(c.vel,14)*1.7
	g.dor=math.max(0,g.dor-dt*3.2);c.dor=math.max(0,c.dor-dt*4.5);g.rug=math.max(0,g.rug-dt/1.2);g.emp=math.max(0,g.emp-dt/.6);g.def+=((E.def==1 and 1 or 0)-g.def)*math.min(1,dt*18)
	-- poses
	local J=Poses.gigante({fase=E.fase,ft=E.ft,est=E.est,et=E.et,dur=E.dur,dx=E.dx,dz=E.dz,soco=E.soco,st=E.st,carga=E.carga,def=g.def,fogo=E.fogo,rug=g.rug,emp=g.emp,dor=g.dor,vel=g.vel,passo=g.passo,frente=g.frente,lado=g.lado},tq)
	G.poe(CFrame.new(g.x*S,0,g.z*S)*CFrame.Angles(0,g.a,0),J,d,(E.soco~="" or E.est~="livre") and 34 or 17,LEN)
	local av=E.atq~="" and Luta.ATQ[E.atq].av or 1;local K=Poses.caranguejo({fase=E.fase,ft=E.ft,atq=E.atq,fz=E.fz,at=E.at,av=av,preso=E.atq=="" and E.exp or 0,tonto=E.tonto,dor=c.dor,vel=c.vel,passo=c.passo},tq)
	C.poe(CFrame.new(c.x*S,0,c.z*S)*CFrame.Angles(0,c.a,0),K,d,(E.fz=="aviso" and E.at>av*.8 or E.fz=="corre") and 38 or 15,LEN)
	for _,x in extra do local b=G.C[x.de]*x.cf;for _,p in x.P do p.p.CFrame=b*p.c end end
	-- luzes, fogo, fumaça
	local cb=G.C.cabeca;if cb then boca.CFrame=CFrame.lookAt((cb*CFrame.new(0,1.6,7)).Position,peito(c,5.5));cham.CFrame=CFrame.new((cb*CFrame.new(1.12*S,4.6*S,-.4*S)).Position) end;fogoE.Enabled=E.fogo>.05;if lp then lp.Brightness=2.2+math.sin(tq*9)*.3+math.sin(tq*23)*.2+(E.fogo>0 and 3 or 0) end
	local o=C.lampada_luz;if o then local q=E.fz=="aviso" and Ef.COR[Luta.ATQ[E.atq].cor] or (E.tonto>0 or E.fase=="vitoria") and Color3.fromRGB(60,50,60) or AMB;o.Color=o.Color:Lerp(q,math.min(1,dt*14));lf.Color=o.Color;lf.Brightness=E.fz=="aviso" and 5+3*math.sin(tq*24) or 3 end
	-- desenhos no chão
	if E.fase=="luta" and E.fz=="aviso" then local q=Luta.ATQ[E.atq];local u=E.at/q.av;local co=Ef.COR[q.cor];if E.atq=="martelo" or E.atq=="belisca" then Ef.circulo("a",E.ax,E.az,q.raio*.9,u,co) elseif E.atq=="investida" then Ef.faixa("b",c.x,c.z,c.a,21,7,u,co) elseif E.atq=="cracas" then Ef.circulo("c",g.x,g.z,5.4,u,co) else Ef.faixa("d",c.x,c.z,c.a,19,5,u,co) end end;Ef.limpa()
	H.quadro(E)
	-- câmera: atrás do gigante, com o chefe sempre no quadro
	local dir=Vector3.new(c.x-g.x,0,c.z-g.z);local dist=math.max(dir.Magnitude,1);dir=dir/dist;local re=H.pe;local lad=Vector3.new(-dir.Z,0,dir.X);local rec=(re and 27 or 18.5)+math.max(0,dist-11)*.55;local alvoP=Vector3.new(g.x,0,g.z)*S-dir*rec*S+lad*(re and 7 or 14)*S+Vector3.new(0,(re and 17 or 13.5)*S,0);local alvoL=meio(.5)+Vector3.new(0,(re and 5.2 or 5.6)*S,0)
	if E.fase=="intro" then local u=math.clamp(E.ft/4,0,1);local s=u*u*(3-2*u);local ini=Vector3.new(g.x,0,g.z)*S+dir*15*S+lad*9*S+Vector3.new(0,3.2*S,0);alvoP=ini:Lerp(alvoP,s);alvoL=(peito(g,6+2*u)):Lerp(alvoL,s*s) elseif E.fase=="vitoria" then local a=tq*.35;alvoP=Vector3.new(g.x,0,g.z)*S+Vector3.new(math.sin(a)*17,8,math.cos(a)*17)*S;alvoL=peito(g,6.5) end
	local kk=1-math.exp(-dt*(E.fase=="intro" and E.ft<.15 and 60 or 4.5));cp=cp:Lerp(alvoP,kk);cl=cl:Lerp(alvoL,1-math.exp(-dt*6));Ef.trauma=math.max(0,Ef.trauma-dt*1.7);local tr=Ef.trauma^2;local n=function(i) return math.noise(tq*21,i*9.7)*2 end;cam.CFrame=CFrame.lookAt(cp,cl)*CFrame.new(n(1)*tr*3.4,n(2)*tr*3.4,0)*CFrame.Angles(n(3)*tr*.03,n(4)*tr*.03,n(5)*tr*.05);cam.FieldOfView=(re and 66 or 58)+tr*5
end)
ev=false;toque:FireServer("pronto");for i=1,12 do task.wait(.035);ef.BackgroundTransparency=i/12;et.TextTransparency=i/12 end;espera:Destroy()
