-- roda dentro do Roblox: confere modelos, juntas e uma luta inteira
local RS=game:GetService("ReplicatedStorage");local IS=game:GetService("InsertService");local D=game:GetService("HttpService"):JSONDecode(require(RS.Dados));local o={}
local Luta=require(RS.Luta);local Poses=require(RS.Poses);local Boneco=require(RS.Boneco)
local L=Luta.novo(7,1);while L.t<300 and (L.fase=="intro" or L.fase=="luta") do Luta.passo(L,1/30);Luta.eventos(L) end;o.luta={L.fase,L.t}
for nome,id in D.ids.modelos do local ok,m=pcall(function() return IS:LoadAsset(id) end);if not ok then o[nome]="ERRO "..tostring(m) continue end;local r,tem,sa,lista={},0,0,{}
	local pasta=Instance.new("Folder");for _,p in m:GetDescendants() do if p:IsA("MeshPart") then for _,n in {p.Name,p.Parent.Name} do local k=string.gsub(string.gsub(n,"_Node.*$",""),"%.%d+$","");if D.mapa[nome].partes[k] and not r[k] then r[k]=p;break end end end end
	local falta={};local dif=0;for k,q in D.mapa[nome].partes do local p=r[k];if p then tem+=1;if p:FindFirstChildOfClass("SurfaceAppearance") then sa+=1 end;local e=p.Size.X/q.s[1];local f=p.Size.Y/q.s[3];if math.abs(e/f-1)>.03 then dif+=1 end;p.Name=k;p.Parent=pasta else table.insert(falta,k) end end
	o[nome]={tem=tem,falta=falta,superficie=sa,proporcao_errada=dif}
	if nome=="gigante" or nome=="caranguejo" then local g=nome=="gigante";local okb,e=pcall(function() local B=Boneco.novo(pasta,D.mapa[nome],g and Poses.PAI or Poses.PAIC,g and "quadril" or "corpo",g and Poses.GIG or Poses.CAR,nome);local E={fase="luta",est="livre",soco=""};for i=1,60 do B.poe(CFrame.new(),g and Poses.gigante(E,i/30) or Poses.caranguejo(E,i/30),1/30,15) end;o[nome].altura=B.modelo:GetExtentsSize().Y end);if not okb then o[nome].erro=tostring(e) end end
end
return o
