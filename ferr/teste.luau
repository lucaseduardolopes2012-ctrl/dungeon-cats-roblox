-- roda no servidor do Roblox: carrega os modelos de verdade e confere peça por peça; devolve também o diário dos aparelhos
local RS=game:GetService("ReplicatedStorage");local IS=game:GetService("InsertService");local C=require(RS.Comum);local r={modelos={},erros={}}
for nome,id in C.D.ids.modelos do
	local ok,m=pcall(IS.LoadAsset,IS,id);local q={ok=ok,pecas={}};r.modelos[nome]=q
	if not ok then q.erro=tostring(m);continue end
	for _,p in m:GetDescendants() do
		if p:IsA("MeshPart") then
			local n=(string.gsub(p.Name,"_Node.*$",""));local e=C.D.mapa[nome][n] or C.D.mapa[nome][(string.gsub(p.Parent.Name,"_Node.*$",""))];local sa=p:FindFirstChildOfClass("SurfaceAppearance");local x,y,z=p.CFrame:ToOrientation()
			table.insert(q.pecas,{n=p.Name,pai=p.Parent.Name,t={p.Size.X,p.Size.Y,p.Size.Z},esp=e and e.s or false,c={p.Position.X,p.Position.Y,p.Position.Z},cesp=e and e.c or false,rot={x,y,z},sa=sa and {tostring(sa.AlphaMode),sa.ColorMapContent.Uri or "",sa.EmissiveMaskContent.Uri or "",sa.EmissiveStrength} or false,tex=p.TextureID,dupla=p.DoubleSided})
		end
	end
	m:Destroy()
end
pcall(function() r.diario=game:GetService("DataStoreService"):GetDataStore("diario"):GetAsync("ultimo") end)
return r
