-- roda no servidor do Roblox: carrega os modelos de verdade e confere peça por peça; devolve também o diário dos aparelhos
local RS=game:GetService("ReplicatedStorage");local IS=game:GetService("InsertService");local C=require(RS.Comum);local r={modelos={},erros={}}
for nome,id in C.D.ids.modelos do
	local ok,m=pcall(IS.LoadAsset,IS,id);local q={ok=ok,pecas={}};r.modelos[nome]=q
	if not ok then q.erro=tostring(m);continue end
	for _,p in m:GetDescendants() do
		if p:IsA("MeshPart") and (not C.USA[nome] or string.match(nome,"^cap") or string.match(nome,"^g_") or string.match(nome,"^chao%d")) then q.n=(q.n or 0)+1;q.semtex=(q.semtex or 0)+((p.TextureID=="" and not p:FindFirstChildOfClass("SurfaceAppearance")) and 1 or 0);continue end
		if p:IsA("MeshPart") then
			local n=(string.gsub(p.Name,"_Node.*$",""));local mp=C.D.mapa[nome] or {};local e=mp[n] or mp[(string.gsub(p.Parent.Name,"_Node.*$",""))];local sa=p:FindFirstChildOfClass("SurfaceAppearance");local x,y,z=p.CFrame:ToOrientation()
			table.insert(q.pecas,{n=p.Name,pai=p.Parent.Name,t={p.Size.X,p.Size.Y,p.Size.Z},esp=e and e.s or false,c={p.Position.X,p.Position.Y,p.Position.Z},cesp=e and e.c or false,rot={x,y,z},sa=sa and {tostring(sa.AlphaMode),sa.ColorMapContent.Uri or "",sa.EmissiveMaskContent.Uri or "",sa.EmissiveStrength} or false,tex=p.TextureID,dupla=p.DoubleSided})
		end
	end
	m:Destroy()
end
pcall(function() r.diario=game:GetService("DataStoreService"):GetDataStore("diario"):GetAsync("ultimo") end)
-- ensaio: liga o servidor do jogo de verdade, sem jogador, e confere a sala
local LS=game:GetService("LogService");local msgs={};LS.MessageOut:Connect(function(m,t) if #msgs<60 then table.insert(msgs,t.Name..": "..string.sub(m,1,300)) end end)
workspace:SetAttribute("ensaio",true)
local co=task.spawn(function() local ok,e=xpcall(require(game:GetService("ServerStorage").Ensaio),function(e) return tostring(e).."\n"..debug.traceback() end);r.ensaio={ok=ok,erro=tostring(e)} end)
task.wait(60)
r.atributos=workspace:GetAttributes();r.mensagens=msgs;r.filhos={}
for _,f in workspace:GetChildren() do table.insert(r.filhos,{f.Name,f.ClassName,#f:GetDescendants()}) end
r.monta={}
for k in {caramelo=1,mistica=1,pelado=1,nuvem=1} do
	local ok,m=pcall(function() local ms;for _,x in RS:GetDescendants() do if x.Name=="g_"..k then ms=x.Parent end end;for _,x in workspace:GetDescendants() do if x.Name=="g_"..k then ms=x.Parent end end;return C.montaGato(k,ms) end)
	if ok and typeof(m)=="Instance" then local cf,t=m:GetBoundingBox();r.monta[k]={t={t.X,t.Y,t.Z},n=#m:GetDescendants()};local cab=m:FindFirstChild("cabeca",true);local ol=m:FindFirstChild("olhos",true);if cab and ol then r.monta[k].olhoZ=ol.Position.Z-cab.Position.Z end;m:Destroy() else r.monta[k]=tostring(m) end
end
return r
