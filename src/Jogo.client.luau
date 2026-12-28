-- Meowgeon no Roblox: liga as partes e bate o relógio. O jogo inteiro roda no aparelho, como no original.
local RS=game:GetService("ReplicatedStorage");local eu=game:GetService("Players").LocalPlayer;local RUN=game:GetService("RunService");local H=game:GetService("HttpService")
local C=require(RS:WaitForChild("Comum"));local ev=RS:WaitForChild("Ev");local pede=RS:WaitForChild("Pede");local MODELOS=RS:WaitForChild("Modelos");local pg=eu:WaitForChild("PlayerGui")
local IMG=C.D.ids.imagens or {};local J={C=C,Da=require(RS:WaitForChild("Tabelas")),MODELOS=MODELOS,pg=pg,MP=RS:WaitForChild("MP")};local nd=0
function J.im(n) return IMG[n] and "rbxassetid://"..IMG[n] or "" end
function J.erro(e) if nd<25 then nd+=1;ev:FireServer("diario","ERRO "..tostring(e)) end;warn(e) end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
for _=1,6 do if pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback",false) end) then break end;task.wait(.3) end
-- ---------- telinha de espera: traz tudo, baixa todas as texturas e desenha cada peça uma vez, para nada aparecer cinza depois
local CP=game:GetService("ContentProvider");local function prog(x,t) eu:SetAttribute("prog",x);eu:SetAttribute("progt",t) end
local t0=os.clock();while MODELOS:GetAttribute("pronto")~=true and os.clock()-t0<160 do prog(.18*(MODELOS:GetAttribute("n") or 0)/math.max(1,MODELOS:GetAttribute("tot") or 40),"Acordando os gatos");task.wait(.1) end
for g in C.USA do local n=0;for k in C.D.mapa[g] or {} do if string.sub(k,1,1)~="_" then n+=1 end end;local p=MODELOS:WaitForChild(g,15);local t1=os.clock();while p and #p:GetChildren()<n and os.clock()-t1<15 do task.wait(.05) end end
do
	local fila,vi={},{};local function poe(x) if x and x~="" and not vi[x] then vi[x]=true;table.insert(fila,x) end end
	local gb=MODELOS:FindFirstChild("g_bigode");if gb and gb:FindFirstChild("torso") then for n,id in IMG do if string.sub(n,1,2)=="v_" and C.D.vivas[n] then poe("rbxassetid://"..id) end end end
	for n,id in IMG do if C.D.vivas[n] and string.sub(n,1,3)~="fo_" then poe("rbxassetid://"..id) end end
	for _,n in {"chao","cap1","itens","objetos","g_caramelo","livro3d"} do local p=MODELOS:FindFirstChild(n);for _,o in p and p:GetChildren() or {} do vi[o]=true;table.insert(fila,o) end end
	for _,p in MODELOS:GetChildren() do for _,o in p:GetChildren() do if not vi[o] then vi[o]=true;table.insert(fila,o) end end end
	local tot=#fila;local feito,ativo=0,0;local i=1;local limite=os.clock()+150;local cam=workspace.CurrentCamera
	while i<=tot and os.clock()<limite and not eu:GetAttribute("pula") do
		if ativo<6 then local l={};for _=1,10 do if fila[i] then table.insert(l,fila[i]);i+=1 end end;ativo+=1;task.spawn(function() pcall(function() CP:PreloadAsync(l) end);feito+=#l;ativo-=1 end) else task.wait(.03) end
		prog(.18+.62*feito/tot,"Pintando os cenários")
	end
	while ativo>0 and os.clock()<limite and not eu:GetAttribute("pula") do prog(.18+.62*feito/tot,"Pintando os cenários");task.wait(.05) end
	-- desenha cada peça minúscula na frente da câmera, atrás da telinha: é isso que manda a textura para a placa de vídeo
	cam.CameraType=Enum.CameraType.Scriptable;cam.CFrame=CFrame.new(0,900,0);cam.FieldOfView=50;local pasta=Instance.new("Folder");pasta.Parent=workspace;local T={};for _,p in MODELOS:GetChildren() do for _,o in p:GetChildren() do table.insert(T,o) end end
	for a=1,#T,24 do if eu:GetAttribute("pula") then break end;for q=a,math.min(#T,a+23) do local o=T[q]:Clone();local m=math.max(o.Size.X,o.Size.Y,o.Size.Z,.1);o.Size=o.Size*(1.4/m);o.Transparency=0;local z=q-a;o.CFrame=cam.CFrame*CFrame.new((z%6-2.5)*1.6,(z//6-1.5)*1.6,-9);o.Parent=pasta end;prog(.80+.2*a/#T,"Abrindo o livro");task.wait();task.wait();task.wait();pasta:ClearAllChildren() end;pasta:Destroy()
	ev:FireServer("diario","esperou "..math.floor(os.clock()-t0).."s itens "..feito.."/"..tot)
end
require(RS:WaitForChild("Regras"))(J)
local ok,sv=pcall(function() return pede:InvokeServer("salvo") end);if ok and type(sv)=="string" and sv~="" then local o2,q=pcall(function() return H:JSONDecode(sv) end);if o2 and type(q)=="table" then for k,v in q do J.sv[k]=v end;if type(q.ponto)~="table" then J.sv.ponto=nil end;if type(q.pontom)~="table" then J.sv.pontom=nil end end end
for _,k in J.Da.ORD_GATOS do local on=J.Da.GATOS[k].onde or 0;if on>0 and not table.find(J.sv.gatos,k) and on<9 and J.sv.cap>on then table.insert(J.sv.gatos,k) end end;if not J.Da.GATOS[J.sv.gato] then J.sv.gato="caramelo" end
local sujo=false;function J.salva() sujo=true end
task.spawn(function() while true do task.wait(4);if sujo then sujo=false;ev:FireServer("salva",H:JSONEncode(J.sv)) end end end)
require(RS:WaitForChild("Mente"))(J);require(RS:WaitForChild("Amigos"))(J);require(RS:WaitForChild("Vis"))(J);require(RS:WaitForChild("Golpes"))(J);require(RS:WaitForChild("Tela"))(J);require(RS:WaitForChild("Fuga"))(J);require(RS:WaitForChild("Escolha"))(J);require(RS:WaitForChild("Tutor"))(J);require(RS:WaitForChild("Livro"))(J);require(RS:WaitForChild("Cine"))(J);require(RS:WaitForChild("Filhotes"))(J);require(RS:WaitForChild("Praca"))(J)
_G.DC=J
function J.pedecap() end -- agora vem tudo na telinha de espera
J.MP:FireServer("oi");J.fundo();pcall(J.enche_golpes);pcall(J.prepara_livro);J.toca("m1");J.abre("capa");eu:SetAttribute("prog",1);task.delay(.5,function() eu:SetAttribute("carregou",true) end)
-- mede o celular o tempo todo e alivia sozinho quando pesa
local q,ac,ruim,bom=0,0,0,0;local LI=game:GetService("Lighting");local br=LI:FindFirstChild("Brilho");local soma,mxd=0,0
RUN.RenderStepped:Connect(function(d) J.dreal=d
	q+=1;ac+=d;mxd=math.max(mxd,d);if ac>=2 then local f=q/ac;J.fps=f;soma+=1;if f<(J.leve==0 and 29 or 22) then ruim+=1;bom=0 else bom+=1;ruim=0 end;if ruim>=3 and J.leve<2 then J.leve+=1;ruim=0;if J.leve>1 and br then br.Enabled=false end;if J.R then J.luz_sala(J.R) end;ev:FireServer("diario","aliviou para "..J.leve.." com fps "..math.floor(f)) end;q=0;ac=0 end
	local o,e=xpcall(J.quadro,function(x) return tostring(x).." "..debug.traceback() end,d);if not o then J.erro(e) end
	o,e=xpcall(J.quadro_livro,function(x) return tostring(x).." "..debug.traceback() end,d);if not o then J.erro(e) end
end)
pcall(function() workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable end)
task.spawn(function() local ST=game:GetService("Stats");for i_=1,50 do task.wait(i_<12 and 10 or 25);local v=workspace.CurrentCamera.ViewportSize;local s="";for _,n in {"SceneDrawcallCount","SceneTriangleCount","InstanceCount","FrameTime","RenderCPUFrameTime","RenderGPUFrameTime","HeartbeatTime"} do pcall(function() local v_=ST[n];s..=" "..n.."="..(v_<9 and string.format("%.4f",v_) or math.floor(v_)) end) end;pcall(function() s..=" mem="..math.floor(ST:GetTotalMemoryUsageMb()) end);for k,v in J.golmax or {} do s..=" "..k..":"..math.floor(v*1000) end;if J.golmax then table.clear(J.golmax) end;ev:FireServer("diario",string.format("fps=%d pior=%dms leve=%d tela=%dx%d cap=%d fase=%s pagina=%s monstros=%d%s",J.fps or 0,mxd*1000,J.leve,v.X,v.Y,J.cap,J.fase,J.tela,#J.mon,s));mxd=0 end end)
