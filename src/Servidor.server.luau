-- servidor: traz os modelos, guarda o progresso de cada jogador e anota erros. As regras rodam no aparelho.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local IS=game:GetService("InsertService");local RUN=game:GetService("RunService");local DSS=game:GetService("DataStoreService")
local C=require(RS:WaitForChild("Comum"));local D=C.D;local S=C.S;PL.CharacterAutoLoads=false
local ev=Instance.new("RemoteEvent");ev.Name="Ev";ev.Parent=RS;local pede=Instance.new("RemoteFunction");pede.Name="Pede";pede.Parent=RS;local MODELOS=Instance.new("Folder");MODELOS.Name="Modelos";MODELOS.Parent=RS
local function acha(m,nomes) -- o importador às vezes muda o nome: aceita variações e o nome do pai
	local r={};for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent and p.Parent.Name or ""} do local k=string.gsub(n,"_Node.*$","");k=string.gsub(k,"%.%d+$","");if nomes[k] and not r[k] then r[k]=p;break end end end end;return r
end
local function carrega(nome,id)
	local m;for t=1,6 do local ok,e=pcall(function() m=IS:LoadAsset(id) end);if ok and m then break end;warn("CARGA",nome,t,e);task.wait(t) end
	local pasta=Instance.new("Folder");pasta.Name=nome
	if m then local r=acha(m,D.mapa[nome]);local falta={}
		for k,q in D.mapa[nome] do if string.sub(k,1,1)=="_" then continue end;local p=r[k]
			if p then p:SetAttribute("orig",p.Size);p.Name=k;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;if k=="capa" or k=="bigode" or string.sub(k,1,2)=="d_" then pcall(function() p.DoubleSided=true end) end;p.Size=Vector3.new(math.max(.02,q.s[1]*S),math.max(.02,q.s[2]*S),math.max(.02,q.s[3]*S));p.CFrame=CFrame.new(C.vec(q.c)*S);p.Parent=pasta
			else table.insert(falta,k) end end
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
-- ---------- modelos: primeiro o que a tela inicial e o capítulo 1 usam, depois o resto
local n,tot=0,0;local t0=os.clock();for nome,id in D.ids.modelos do if not C.USA[nome] then continue end;if string.match(nome,"^cap[2-8]$") or string.match(nome,"^chao%d") then continue end;tot+=1;task.spawn(function() carrega(nome,id);n+=1 end) end
while n<tot and os.clock()-t0<80 do task.wait(.1) end;MODELOS:SetAttribute("pronto",true);workspace:SetAttribute("carregou",os.clock()-t0);nota("carga "..(os.clock()-t0).." de "..n.."/"..tot)
workspace:SetAttribute("servidor",true)
