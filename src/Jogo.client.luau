-- Dungeon Cats no Roblox: liga as partes e bate o relógio. O jogo inteiro roda no aparelho, como no original.
local RS=game:GetService("ReplicatedStorage");local eu=game:GetService("Players").LocalPlayer;local RUN=game:GetService("RunService");local H=game:GetService("HttpService")
local C=require(RS:WaitForChild("Comum"));local ev=RS:WaitForChild("Ev");local pede=RS:WaitForChild("Pede");local MODELOS=RS:WaitForChild("Modelos");local pg=eu:WaitForChild("PlayerGui")
local IMG=C.D.ids.imagens or {};local J={C=C,Da=require(RS:WaitForChild("Tabelas")),MODELOS=MODELOS,pg=pg};local nd=0
function J.im(n) return IMG[n] and "rbxassetid://"..IMG[n] or "" end
function J.erro(e) if nd<25 then nd+=1;ev:FireServer("diario","ERRO "..tostring(e)) end;warn(e) end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
for _=1,6 do if pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback",false) end) then break end;task.wait(.3) end
-- espera o servidor trazer os modelos e o meu progresso
local t0=os.clock();while MODELOS:GetAttribute("pronto")~=true and os.clock()-t0<90 do task.wait(.1) end
for _,g in {"chao","monstros","itens","cap1","objetos","g_caramelo","g_bigode","roupas"} do local n=0;for _ in C.D.mapa[g] or {} do n+=1 end;local p=MODELOS:WaitForChild(g,20);local t1=os.clock();while p and #p:GetChildren()<n-1 and os.clock()-t1<15 do task.wait(.05) end end
require(RS:WaitForChild("Regras"))(J)
local ok,sv=pcall(function() return pede:InvokeServer("salvo") end);if ok and type(sv)=="string" and sv~="" then local o2,q=pcall(function() return H:JSONDecode(sv) end);if o2 and type(q)=="table" then for k,v in q do J.sv[k]=v end;if type(q.ponto)~="table" then J.sv.ponto=nil end end end
for _,k in J.Da.ORD_GATOS do local on=J.Da.GATOS[k].onde or 0;if on>0 and not table.find(J.sv.gatos,k) and on<9 and J.sv.cap>on then table.insert(J.sv.gatos,k) end end;if not J.Da.GATOS[J.sv.gato] then J.sv.gato="caramelo" end
local sujo=false;function J.salva() sujo=true end
task.spawn(function() while true do task.wait(4);if sujo then sujo=false;ev:FireServer("salva",H:JSONEncode(J.sv)) end end end)
require(RS:WaitForChild("Mente"))(J);require(RS:WaitForChild("Vis"))(J);require(RS:WaitForChild("Tela"))(J);require(RS:WaitForChild("Livro"))(J)
_G.DC=J
-- capítulo pesado só vem quando vai ser usado
local pedi={};function J.pedecap(c) c=(c-1)%8+1;if c>1 and not pedi[c] then pedi[c]=true;ev:FireServer("cap",tostring(c)) end end
J.pedecap(J.sv.ponto and J.sv.ponto.cap or 1)
J.fundo();J.toca("m1");eu:SetAttribute("carregou",true)
J.abre("capa")
-- mede o celular o tempo todo e alivia sozinho quando pesa
local q,ac,ruim,bom=0,0,0,0;local LI=game:GetService("Lighting");local br=LI:FindFirstChild("Brilho");local soma,mxd=0,0
RUN.RenderStepped:Connect(function(d)
	q+=1;ac+=d;mxd=math.max(mxd,d);if ac>=2 then local f=q/ac;J.fps=f;soma+=1;if f<38 then ruim+=1;bom=0 else bom+=1;ruim=0 end;if ruim>=2 and J.leve<2 then J.leve+=1;ruim=0;if br then br.Enabled=false end;ev:FireServer("diario","aliviou para "..J.leve.." com fps "..math.floor(f)) end;q=0;ac=0 end
	local o,e=xpcall(J.quadro,function(x) return tostring(x).." "..debug.traceback() end,d);if not o then J.erro(e) end
	o,e=xpcall(J.quadro_livro,function(x) return tostring(x).." "..debug.traceback() end,d);if not o then J.erro(e) end
end)
pcall(function() workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable end)
task.spawn(function() local ST=game:GetService("Stats");for _=1,14 do task.wait(10);local v=workspace.CurrentCamera.ViewportSize;local s="";for _,n in {"SceneDrawcallCount","SceneTriangleCount","InstanceCount"} do pcall(function() s..=" "..n.."="..math.floor(ST[n]) end) end;pcall(function() s..=" mem="..math.floor(ST:GetTotalMemoryUsageMb()) end);ev:FireServer("diario",string.format("fps=%d pior=%dms leve=%d tela=%dx%d cap=%d fase=%s pagina=%s monstros=%d%s",J.fps or 0,mxd*1000,J.leve,v.X,v.Y,J.cap,J.fase,J.tela,#J.mon,s));mxd=0 end end)
