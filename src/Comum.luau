-- medidas e montagem que o servidor e o celular usam igual
local M={}
local H=game:GetService("HttpService")
M.D=H:JSONDecode(require(script.Parent:WaitForChild("Dados")))
M.S=4 -- 1 metro do jogo = 4 studs
local S=M.S
M.X=M.D.sala.X;M.Z=M.D.sala.Z
M.GATOS={
	caramelo={n="Caramelo",cor=Color3.fromHex("#ff9a3a"),dano=13,cd=.40,al=1.95},
	mistica={n="Mística",cor=Color3.fromHex("#8a8aff"),dano=12,cd=.38,al=1.95},
	pelado={n="Pelado",cor=Color3.fromHex("#ff8ac8"),dano=15,cd=.46,al=2.0},
	nuvem={n="Nuvem",cor=Color3.fromHex("#8adcff"),dano=11,cd=.35,al=1.9},
}
M.ORDEM={"caramelo","mistica","pelado","nuvem"}
M.MON={
	pepino={n="Pepino Furioso",hp=42,r=.52,e=.62,vel=1.5},
	borrifador={n="Borrifador",hp=30,r=.48,e=.98,vel=1.7},
}
M.VIDAS=6
M.ALT=2.8 -- do chão ao meio do corpo invisível
M.TONS={ -- cor da noite de cada rodada; a luz do Quintal já vem pintada nas texturas
	{amb="#ffffff",nev="#15666c",ceu="#15606a",luz="#ffffff",runa="#4afdff",por="#7a4aff"},
	{amb="#ecccff",nev="#4a2a7c",ceu="#4a3a8a",luz="#fff4ff",runa="#ff7ae8",por="#ff5ab8"},
	{amb="#ffdcb0",nev="#7a4428",ceu="#6a5a4a",luz="#fff6e8",runa="#ffb04a",por="#ff7a3a"},
	{amb="#ccffd4",nev="#1a6a44",ceu="#1a7a58",luz="#f4fff4",runa="#7aff9a",por="#3affa0"},
}
function M.v(p,y) return Vector3.new(p.X*S,(y or 0)*S,p.Y*S) end
function M.P(v) return Vector2.new(v.X/S,v.Z/S) end
function M.prende(p,r)
	local x=math.clamp(p.X,-M.X+r,M.X-r);local z=math.clamp(p.Y,-M.Z+r,M.Z+.9-r)
	for _,o in M.OBST do
		local dx,dz=x-o.x,z-o.z
		if math.abs(dx)<o.hx+r and math.abs(dz)<o.hz+r then
			local px=o.hx+r-math.abs(dx);local pz=o.hz+r-math.abs(dz)
			if px<pz then x+=(dx>=0 and px or -px) else z+=(dz>=0 and pz or -pz) end
		end
	end
	return Vector2.new(x,z)
end
M.USA={livro3d=1,livrofolha=1,chao=1,pecas=1,objetos=1,bichos=1,g_caramelo=1,g_mistica=1,g_pelado=1,g_nuvem=1} -- o que esta sala carrega; o resto espera na conta
M.OBST={}
for i,o in M.D.sala.obst do
	local n=(string.gsub(o[1],"^s_",""));local q=M.D.mapa.pecas[string.format("b%02d",i-1)]
	table.insert(M.OBST,{n=n,x=o[2],z=o[3],hx=q.s[1]*.5,hz=q.s[3]*.5,h=q.s[2]})
end
-- juntas do gato: nome={peça mãe, ponto que gira}
M.JUNTAS={
	torso={"raiz",{0,.34,0}},cabeca={"torso",{0,.86,-.01}},capa={"torso",{0,.80,-.13}},
	bracoE={"torso",{.172,.735,-.005}},maoE={"bracoE",{.318,.628,0}},bracoD={"torso",{-.172,.735,-.005}},maoD={"bracoD",{-.318,.628,0}},
	pernaE={"raiz",{.118,.33,-.01}},pernaD={"raiz",{-.118,.33,-.01}},rabo1={"torso"},rabo2={"rabo1"},rabo3={"rabo2"},
}
M.PRESO={olhoE="cabeca",olhoD="cabeca",palpE="cabeca",palpD="cabeca",bigode="cabeca",cinto="torso",broche="torso",fivela="torso"}
M.MAO=Vector3.new(-.470,.498,.012)
local function vec(t) return Vector3.new(t[1],t[2],t[3]) end
M.vec=vec
function M.montaGato(k,modelos,preso)
	-- devolve um Model com as peças soldadas por Motor6D numa raiz invisível
	local mp=M.D.mapa["g_"..k];local pasta=modelos:FindFirstChild("g_"..k);if not pasta then return nil end
	local E=S*.94
	local m=Instance.new("Model");m.Name="Gato"
	local raiz=Instance.new("Part");raiz.Name="HumanoidRootPart";raiz.Size=Vector3.new(2.3,3.2,2.3);raiz.Transparency=1;raiz.CanCollide=true;raiz.CanQuery=false;raiz.TopSurface=0;raiz.BottomSurface=0;raiz.CustomPhysicalProperties=PhysicalProperties.new(1,.3,0);raiz.Parent=m
	raiz.Anchored=preso==true
	local P={};local base=CFrame.new(0,-M.ALT,0)*CFrame.Angles(0,math.pi,0)
	for n,q in mp do
		if string.sub(n,1,1)~="_" then
			local o=pasta:FindFirstChild(n)
			if o then
				local p=o:Clone();p.Size=vec(q.s)*E;p.Anchored=false;p.Massless=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=not (n=="bigode" or n=="olhoE" or n=="olhoD" or string.sub(n,1,4)=="palp")
				p.CFrame=raiz.CFrame*base*CFrame.new(vec(q.c)*E);p.Parent=m;P[n]={p=p,c=vec(q.c)}
				if string.sub(n,1,4)=="palp" then p.Transparency=1 end
			end
		end
	end
	local function liga(n,pai,piv,rot)
		local a=P[n];if not a then return end
		local j=Instance.new("Motor6D");j.Name=n
		if pai=="raiz" or not P[pai] then j.Part0=raiz;j.C0=base*CFrame.new(piv*E) else j.Part0=P[pai].p;j.C0=CFrame.new((piv-P[pai].c)*E) end
		if rot then j.C0*=rot end
		j.Part1=a.p;j.C1=CFrame.new((piv-a.c)*E);j.Parent=a.p
		return j
	end
	for n,q in M.JUNTAS do local pt=q[2] and vec(q[2]) or vec(mp._juntas[n]);liga(n,q[1],pt) end
	for n,pai in M.PRESO do if P[n] then liga(n,pai,P[n].c) end end
	if P.arma and P.maoD then
		local j=Instance.new("Motor6D");j.Name="arma";j.Part0=P.maoD.p;j.Part1=P.arma.p;j.C0=CFrame.new((M.MAO-P.maoD.c)*E)*CFrame.Angles(0,0,-.15)*CFrame.Angles(.95,0,0);j.C1=CFrame.new(-P.arma.c*E);j.Parent=P.arma.p
	end
	m.PrimaryPart=raiz
	return m
end
return M
