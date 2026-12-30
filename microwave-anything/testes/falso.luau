local MODS={};local cache={}
-- ---- matemática
local V3={};local CF={};local C3={};local TIPO={}
local function tp(x) local m=getmetatable(x);return type(x)=="table" and (rawget(x,"__t")) or type(x) end
local function v3(x,y,z) assert(type(x)=="number" and type(y)=="number" and type(z)=="number","Vector3 com valor ruim");assert(x==x and y==y and z==z,"NaN");return setmetatable({__t="Vector3",X=x,Y=y,Z=z},V3) end
V3.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) elseif k=="Unit" then local m=math.sqrt(a.X^2+a.Y^2+a.Z^2);return v3(a.X/m,a.Y/m,a.Z/m) elseif k=="Lerp" then return function(s,b,t) return s+(b-s)*t end elseif k=="Dot" then return function(s,b) return s.X*b.X+s.Y*b.Y+s.Z*b.Z end end error("Vector3."..tostring(k)) end
V3.__add=function(a,b) return v3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end;V3.__sub=function(a,b) return v3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end;V3.__unm=function(a) return v3(-a.X,-a.Y,-a.Z) end
V3.__mul=function(a,b) if type(a)=="number" then return v3(b.X*a,b.Y*a,b.Z*a) elseif type(b)=="number" then return v3(a.X*b,a.Y*b,a.Z*b) end;return v3(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end;V3.__div=function(a,b) return v3(a.X/b,a.Y/b,a.Z/b) end
local Vector3={new=function(x,y,z) return v3(x or 0,y or 0,z or 0) end,one=v3(1,1,1),zero=v3(0,0,0)}
local function cf(p,r) return setmetatable({__t="CFrame",p=p,r=r},CF) end;local ID={1,0,0,0,1,0,0,0,1}
local function mm(a,b) local o={};for i=0,2 do for j=1,3 do o[i*3+j]=a[i*3+1]*b[j]+a[i*3+2]*b[3+j]+a[i*3+3]*b[6+j] end end;return o end
local function mv(r,v) return v3(r[1]*v.X+r[2]*v.Y+r[3]*v.Z,r[4]*v.X+r[5]*v.Y+r[6]*v.Z,r[7]*v.X+r[8]*v.Y+r[9]*v.Z) end
CF.__index=function(a,k) if k=="Position" then return a.p elseif k=="Inverse" then return function(s) local r=s.r;local t={r[1],r[4],r[7],r[2],r[5],r[8],r[3],r[6],r[9]};return cf(-mv(t,s.p),t) end elseif k=="LookVector" then return mv(a.r,v3(0,0,-1)) end if k=="Rotation" then return cf(v3(0,0,0),a.r) elseif k=="PointToObjectSpace" then return function(s,p) return s:Inverse()*p end end;error("CFrame."..tostring(k)) end
CF.__mul=function(a,b) if tp(b)=="CFrame" then return cf(a.p+mv(a.r,b.p),mm(a.r,b.r)) end;return a.p+mv(a.r,b) end;local CFid=cf(v3(0,0,0),ID);CF.__add=function(a,b) return cf(a.p+b,a.r) end
local function rx(a) local c,s=math.cos(a),math.sin(a);return {1,0,0,0,c,-s,0,s,c} end;local function ry(a) local c,s=math.cos(a),math.sin(a);return {c,0,s,0,1,0,-s,0,c} end;local function rz(a) local c,s=math.cos(a),math.sin(a);return {c,-s,0,s,c,0,0,0,1} end
local CFrame={identity=CFid,new=function(x,y,z) if x==nil then return cf(v3(0,0,0),ID) end;if type(x)=="number" then return cf(v3(x,y,z),ID) end;assert(tp(x)=="Vector3");return cf(x,ID) end,Angles=function(x,y,z) return cf(v3(0,0,0),mm(mm(rx(x),ry(y)),rz(z))) end,fromEulerAnglesYXZ=function(x,y,z) return cf(v3(0,0,0),mm(mm(ry(y),rx(x)),rz(z))) end,lookAt=function(a,b) local f=(b-a).Unit;local r=v3(-f.Z,0,f.X);r=r.Magnitude<1e-5 and v3(1,0,0) or r.Unit;local u=v3(r.Y*f.Z-r.Z*f.Y,r.Z*f.X-r.X*f.Z,r.X*f.Y-r.Y*f.X);return cf(a,{r.X,u.X,-f.X,r.Y,u.Y,-f.Y,r.Z,u.Z,-f.Z}) end}
C3.__index=function(a,k) if k=="Lerp" then return function(s,b,t) return setmetatable({__t="Color3",R=s.R+(b.R-s.R)*t,G=s.G+(b.G-s.G)*t,B=s.B+(b.B-s.B)*t},C3) end end error("Color3."..k) end
local Color3={fromHSV=function(h,s,v) assert(h>=0 and h<=1);return setmetatable({__t="Color3",R=v,G=v,B=v},C3) end,new=function(r,g,b) return setmetatable({__t="Color3",R=r or 0,G=g or 0,B=b or 0},C3) end,fromRGB=function(r,g,b) assert(r and g and b);return setmetatable({__t="Color3",R=r/255,G=g/255,B=b/255},C3) end}
local function simples(t) return function(...) local a={...};for i=1,select("#",...) do assert(a[i]~=nil,t.." com nil") end;return {__t=t,a=a} end end
local UDim2={new=simples("UDim2"),fromScale=simples("UDim2"),fromOffset=simples("UDim2")};local UDim={new=simples("UDim")};local Vector2={new=simples("Vector2")};local NumberRange={new=simples("NumberRange")};local NumberSequence={new=simples("NumberSequence")};local NumberSequenceKeypoint={new=simples("NumberSequenceKeypoint")};local ColorSequence={new=simples("ColorSequence")};local ColorSequenceKeypoint={new=simples("ColorSequenceKeypoint")};local TweenInfo={new=simples("TweenInfo")}
local Random={new=function(s) return {NextInteger=function(_,a,b) return math.random(a,b) end,NextNumber=function(_,a,b) return a+(b-a)*math.random() end} end}
local Enum=setmetatable({},{__index=function(_,e) local E=ENUMS[e];assert(E,"Enum."..e);return setmetatable({},{__index=function(_,i) assert(E[i],"nao existe Enum."..e.."."..tostring(i));local chave=e.."."..i;cache[chave]=cache[chave] or {__t="EnumItem",e=e,Name=i,Value=E[i]};return cache[chave] end}) end})
-- ---- tempo e tarefas
local AGORA=0;local TAR={};local ERROS={};local function erro(e) e=tostring(e);if not ERROS[e] then ERROS[e]=0 end;ERROS[e]+=1 end
local function acorda(co,...) local ok,e=coroutine.resume(co,...);if not ok then erro(e.." "..debug.traceback(co)) end end
local task={wait=function(t) local co=coroutine.running();table.insert(TAR,{AGORA+math.max(t or 0,1/60),co});coroutine.yield();return math.max(t or 0,1/60) end,spawn=function(f,...) local co=type(f)=="thread" and f or coroutine.create(f);acorda(co,...);return co end,delay=function(t,f,...) local a={...};table.insert(TAR,{AGORA+t,coroutine.create(function() f(table.unpack(a)) end)}) end}
task.defer=function(f,...) return task.delay(0,f,...) end
local os={clock=function() return AGORA end}
local function anda_tempo(dt) AGORA+=dt;local L=TAR;TAR={};for _,x in L do if x[1]<=AGORA then acorda(x[2]) else table.insert(TAR,x) end end end
-- ---- objetos
local workspace;local INST={};local VIVOS=0;local pronto_max=0;local function sinal() local s={__t="Signal",f={}};s.Connect=function(_,f) table.insert(s.f,f);return {Disconnect=function() end} end;s.fire=function(...) for _,f in s.f do task.spawn(f,...) end end;return s end
local PRIM={string="string",bool="boolean",int="number",int64="number",float="number",double="number",ContentId="string",Content="string"}
local function novo(cl,props) local K=CLASSES[cl];assert(K,"classe "..tostring(cl));local o={__t="Instance",c=cl,v={Name=cl},f={},at={},sg={},pai=nil};if cl=="Attachment" then o.v.Position=v3(0,0,0) end;for k,v in props or {} do o.v[k]=v end;VIVOS+=1;return setmetatable(o,INST) end
local ASG;local SERV={};local MET={}
local function filho(o,n) for _,x in o.f do if x.v.Name==n then return x end end end
local function todos(o,L) for _,x in o.f do table.insert(L,x);todos(x,L) end;return L end
local function solta(o) if o.pai then local i=table.find(o.pai.f,o);if i then table.remove(o.pai.f,i);local s=o.pai.sg.ChildRemoved;if s then s.fire(o) end end;o.pai=nil end end
function MET.GetDescendants(o) return todos(o,{}) end;function MET.GetChildren(o) return table.clone(o.f) end;function MET.FindFirstChild(o,n) assert(type(n)=="string");return filho(o,n) end
function MET.WaitForChild(o,n) for _=1,600 do local x=filho(o,n);if x then return x end;task.wait() end;error("nunca apareceu "..n) end
function MET.IsA(o,n) return table.find(CLASSES[o.c].s,n)~=nil end;function MET.FindFirstChildOfClass(o,n) for _,x in o.f do if x.c==n then return x end end end
function MET.Destroy(o) solta(o);o.morto=true;for _,x in table.clone(o.f) do MET.Destroy(x) end end;function MET.ClearAllChildren(o) for _,x in table.clone(o.f) do MET.Destroy(x) end end
function MET.Clone(o) local n=novo(o.c,o.v);for _,x in o.f do local y=MET.Clone(x);y.pai=n;table.insert(n.f,y) end;return n end
function MET.SetAttribute(o,k,v) assert(v==nil or type(v)~="table","atributo tabela");local a=o.at[k];o.at[k]=v;if a~=v and ASG(o,k) then ASG(o,k).fire() end end;function MET.GetAttribute(o,k) return o.at[k] end
local AS={};ASG=function(o,k) return AS[o] and AS[o][k] end;function MET.GetAttributeChangedSignal(o,k) AS[o]=AS[o] or {};AS[o][k]=AS[o][k] or sinal();return AS[o][k] end
function MET.PivotTo(o,c) assert(tp(c)=="CFrame");o.v.piv=c;for _,x in o.f do if x.v.Name=="HumanoidRootPart" or x.v.Name=="Head" then x.v.CFrame=c;x.v.Position=c.p end end end;function MET.GetPivot(o) return o.v.piv or CFid end;function MET.ScaleTo(_,e) assert(type(e)=="number") end;function MET.BindToClose() end;function MET.Stop() end;function MET.ChangeState() end
function MET.GetDataStore() return {GetAsync=function() return nil end,SetAsync=function(_,_,d) assert(type(d)=="table") end} end
local function novoboneco(p) local c=novo("Model",{Name=p.v.Name});for _,n in {"HumanoidRootPart","Head"} do local q=novo("Part",{Name=n,CFrame=CFid,Position=v3(0,3,0)});q.Parent=c end;local h=novo("Humanoid",{Name="Humanoid"});h.Parent=c;c.Parent=workspace;p.v.Character=c;p.CharacterAdded.fire(c) end
function MET.LoadCharacter(p) novoboneco(p) end
function MET.GetPropertyChangedSignal(o,k) assert(CLASSES[o.c].m[k],"prop "..k);return sinal() end
function MET.GetService(_,n) return SERV[n] end;function MET.BulkMoveTo(_,P,F) assert(#P==#F and #P>0);for i,p in P do assert(tp(p)=="Instance" and tp(F[i])=="CFrame");p.v.CFrame=F[i] end end
function MET.FillBlock(_,c,t,m) assert(tp(c)=="CFrame" and tp(t)=="Vector3" and m.e=="Material") end;function MET.Emit(_,n) assert(type(n)=="number") end;function MET.Play() end;function MET.PreloadAsync() end;function MET.SetCoreGuiEnabled() end;function MET.RemoveDefaultLoadingScreen() end
function MET.AddItem(_,o,t) assert(type(t)=="number");task.delay(t,function() if not o.morto then MET.Destroy(o) end end) end
local function confere(o,k,v) local q=CLASSES[o.c].m[k];assert(q and q[1]=="p",o.c.." nao tem "..tostring(k));assert(not q[4] or o.livre,"so leitura "..o.c.."."..k);local ct,n=q[2],q[3];local t=tp(v)
	if ct=="Primitive" or PRIM[n] then assert(t==PRIM[n],o.c.."."..k.." quer "..n.." e veio "..t);if t=="number" then assert(v==v,"NaN em "..k) end elseif ct=="Enum" then assert(t=="EnumItem" and v.e==n,o.c.."."..k.." quer Enum."..n) elseif ct=="Class" then assert(v==nil or t=="Instance",k) else assert(t==n or n=="OptionalCoordinateFrame",o.c.."."..k.." quer "..n.." e veio "..t) end end
function MET.Create(_,o,inf,P) assert(inf.__t=="TweenInfo");for k,v in P do confere(o,k,v);o.v[k]=v end;return {Play=function() end} end
local DENTRO={morto=true,pai=true,livre=true,mod=true}
INST.__index=function(o,k) if DENTRO[k] then return nil end;local q=CLASSES[o.c].m[k];if q and q[1]=="e" then o.sg[k]=o.sg[k] or sinal();return o.sg[k] end;if q and q[1]=="f" or MET[k] then assert(MET[k],"falta imitar "..k);return function(s,...) assert(s==o,"use dois pontos: "..k);return MET[k](o,...) end end;if k=="Parent" then return o.pai end;if q and q[1]=="p" then local v=o.v[k];if v==nil then if k=="Position" and o.v.CFrame then return o.v.CFrame.p end;if k=="Brightness" or k=="Volume" then return 0 end;if k=="Text" then return "" end;if k=="Visible" then return true end;if k=="Scale" then return 1 end;if k=="CurrentCamera" or k=="Terrain" then return nil end;error("sem valor "..o.c.."."..k) end;return v end;local f=filho(o,k);if f then return f end;error(k.." nao e membro de "..o.c.." "..tostring(o.v.Name)) end
INST.__newindex=function(o,k,v) if DENTRO[k] then rawset(o,k,v);return end;if k=="Parent" then solta(o);if v then assert(tp(v)=="Instance");rawset(o,"pai",v);table.insert(v.f,o);if v.sg.ChildAdded then v.sg.ChildAdded.fire(o) end end;return end;if CLASSES[o.c].m[k] and CLASSES[o.c].m[k][1]=="c" then rawget(o,"v")[k]=v;return end;confere(o,k,v);o.v[k]=v;if k=="CFrame" then o.v.Position=v.p elseif k=="Position" and tp(v)=="Vector3" and CLASSES[o.c].m.CFrame then o.v.CFrame=cf(v,ID) end end
local Instance={new=function(c) return novo(c) end}
workspace=novo("Workspace");local game=novo("DataModel");workspace.v.CurrentCamera=novo("Camera",{ViewportSize={__t="Vector2",X=844,Y=390}});workspace.v.Terrain=novo("Terrain")
for _,n in {"ReplicatedStorage","Players","InsertService","RunService","HttpService","TweenService","Debris","SoundService","UserInputService","GuiService","ContentProvider","Lighting","StarterGui","ReplicatedFirst","DataStoreService"} do SERV[n]=novo(n,{Name=n}) end
local function modulo(n) local m=novo("ModuleScript",{Name=n});m.mod=n;m.Parent=SERV.ReplicatedStorage end;for _,n in {"Regras","Bicho","Dados"} do modulo(n) end
local carga={};local function require(m) local n=m.mod;if carga[n]==nil then carga[n]=MODS[n]() end;return carga[n] end
local GU={};MET.JSONEncode=function(_,x) local k="J"..tostring(#GU+1);GU[#GU+1]=table.clone(x);return k end;MET.JSONDecode=function(_,s) if s=="DADOS" then return DADOS end;return assert(GU[tonumber(string.sub(s,2))]) end
MET.LoadAsset=function(_,id) local r=novo("Model");for nome,i in DADOS.ids.modelos do if i==id then for k,q in DADOS.mapa[nome].partes do local p=novo("MeshPart",{Name=k,Size=v3(1,1,1),TextureID="x",CFrame=cf(v3(0,0,0),ID),Position=v3(0,0,0),Color=Color3.fromRGB(1,1,1)});p.Parent=r end end end;return r end
local ENTROU;local jog={};local function jogador(n,id) local p=novo("Player",{Name=n,DisplayName=n,UserId=id,LocaleId="pt-br"});p.livre=true;local g=novo("PlayerGui",{Name="PlayerGui"});g.Parent=p;p.Parent=SERV.Players;table.insert(jog,p);return p end
MET.GetPlayers=function() return jog end;MET.IsKeyDown=function() return false end
local eu=jogador("Lucas",11);SERV.Players.v.LocalPlayer=eu
MET.FireServer=function(o,...) local a={...};task.delay(.04,function() o.OnServerEvent.fire(eu,table.unpack(a)) end) end;local MANDOU={};MET.FireAllClients=function(o,...) local a={...};if a[1]=="ev" then for _,e in a[2] do MANDOU[e[1]]=(MANDOU[e[1]] or 0)+1 end end;task.delay(.04,function() o.OnClientEvent.fire(table.unpack(a)) end) end;MET.FireClient=function(o,p,...) if p==eu then local a={...};task.delay(.04,function() o.OnClientEvent.fire(table.unpack(a)) end) end end
local warn=function(...) erro("WARN "..table.concat({...}," ")) end;local math=setmetatable({noise=function(a,b) return math.sin(a*3+b) end},{__index=math});local typeof=tp
local function JOGA(SER,CLI)
	local r0=SERV.RunService;task.spawn(SER);task.spawn(CLI);local RS=SERV.ReplicatedStorage;local n=0;local feito={};local R=require(filho(RS,"Regras"));local cont={};local ult="vazio";local meu
	local function vai(x,z) local c=eu.v.Character;if c then MET.PivotTo(c,cf(v3(x,3,z),ID)) end end
	for i=1,60*300 do anda_tempo(1/60);r0.Heartbeat.fire(1/60);r0.RenderStepped.fire(1/60);local T=filho(RS,"Toque");local L=eu.at.lote and filho(filho(RS,"Lotes"),"Lote"..eu.at.lote)
		if L and AGORA>3 then local fase=L.at.fase;if fase~=ult then cont[fase]=(cont[fase] or 0)+1;ult=fase end;local q=R.LOTES[eu.at.lote];local s=q[3]==0 and 1 or -1;local mao=eu.at.mao and GU[tonumber(string.sub(eu.at.mao,2))] or {};local modo=(cont.saiu or 0)+(cont.boom or 0)
			if fase=="assando" then local cada=({12,15,17,20,60})[modo%5+1];if i%cada==0 then MET.FireServer(T,"calor") end
			elseif fase=="vazio" and i%12==0 then if #mao>=2 or (L.at.a and L.at.a~="") then vai(q[1],q[2]+8*s) else local cs=filho(RS,"Soltos").f;local o=cs[1+(i//12)%#cs];vai(o.at.x,o.at.z) end end
			if i%240==0 then for _,k in {"zona","pot","vel","ren"} do MET.FireServer(T,"compra",k) end end;if i%700==0 then MET.FireServer(T,{},1);MET.FireServer(T,"compra",{});MET.FireServer(T,"larga") end end
		if i==60*100 then local b=jogador("Bia",12);SERV.Players.PlayerAdded.fire(b) elseif i==60*200 then local b=table.remove(jog,2);SERV.Players.PlayerRemoving.fire(b);solta(b) end end
	local st=filho(eu,"leaderstats");local q={};for k,v in cont do table.insert(q,k.."="..v) end;print("tempo",AGORA,"dinheiro",st and filho(st,"Money").v.Value,"bichos",st and filho(st,"Pets").v.Value,table.concat(q," "),"objetos",#todos(workspace,{}));local n=0;for e,k in ERROS do n+=1;print("ERRO x"..k,string.sub(e,1,600)) end;print(n==0 and "NENHUM ERRO" or n.." tipos de erro") end
