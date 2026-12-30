-- monta coisas e bichos misturados com os modelos
local M={};local RS=game:GetService("ReplicatedStorage");local D,MOD
function M.usa(d) D=d;MOD=RS:WaitForChild("Modelos") end
local function pecas(pasta,de) local L={};local f=MOD:FindFirstChild(pasta);if f then for k,q in D.mapa[pasta].partes do if q.de==de then local o=f:FindFirstChild(k);if o then table.insert(L,o) end end end end;return L end
M.pecas=pecas
local function add(m,L,cf,e,vira) for _,o in L do local p=o:Clone();p.Size=o.Size*e;p.CFrame=cf*CFrame.new(o.Position*e*(vira and Vector3.new(-1,1,1) or Vector3.one))*(vira and CFrame.Angles(0,math.pi,0) or CFrame.identity);p.Parent=m end end
local function v(t) return Vector3.new(t[1],t[3],-t[2]) end
local function tinge(m,t) for _,p in m:GetChildren() do local s=p:FindFirstChildOfClass("SurfaceAppearance");if t=="ouro" or t=="arco" then if s then s:Destroy() end;p.TextureID="";p.Material=t=="ouro" and Enum.Material.Metal or Enum.Material.Neon;p.Color=t=="ouro" and Color3.fromRGB(255,196,40) or Color3.fromRGB(255,120,200);p.Reflectance=t=="ouro" and .25 or 0;p:SetAttribute("arco",t=="arco") elseif t=="queimado" then if s then s:Destroy() end;p.TextureID="";p.Material=Enum.Material.Slate;p.Color=Color3.fromRGB(46,42,46) end end end
function M.coisa(k,e) local m=Instance.new("Model");m.Name=k;add(m,pecas("coisas",k),CFrame.identity,e or 1);m.WorldPivot=CFrame.identity;return m end
-- a = corpo com olhos e pernas; b = grudado na cabeça
function M.bicho(a,b,t,e)
	e=e or 1;local q=D.ancoras[a];local m=Instance.new("Model");m.Name=a.."+"..b;local h=Vector3.new(0,.42,0);add(m,pecas("coisas",a),CFrame.new(h*e),e);add(m,pecas("coisas",b),CFrame.new((h+v(q.topo)-Vector3.new(0,.1,0))*e),e*(a==b and .55 or .46));tinge(m,t)
	local ro=q.rosto;local r=v(ro);local ex=1+(#a*3+#b)%3;local f=q.larg/.25*.98;add(m,pecas("coisas","rosto"..ex),CFrame.new((h+r)*e),e*f)
	for _,s in {-1,1} do add(m,pecas("coisas","perna"),CFrame.new(Vector3.new(s*q.perna*.75,0,0)*e),e);add(m,pecas("coisas","braco"),CFrame.new((h+Vector3.new(s*(q.larg+.30),ro[3]-.42,-ro[2]*.45))*e),e*1.1,s<0) end
	m.WorldPivot=CFrame.identity;return m end
return M
