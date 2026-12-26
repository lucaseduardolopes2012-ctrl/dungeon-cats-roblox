-- medidas do jogo e o esqueleto do gato (as juntas são as do felino.gd)
local M={}
local H=game:GetService("HttpService")
M.D=H:JSONDecode(require(script.Parent:WaitForChild("Dados")))
M.S=4 -- 1 metro do jogo = 4 studs
local S=M.S
M.ALT=0
M.USA={livro3d=1,livrofolha=1,chao=1,chao2=1,chao3=1,chao4=1,chao5=1,chao6=1,chao7=1,chao8=1,objetos=1,itens=1,monstros=1,roupas=1,cap1=1,cap2=1,cap3=1,cap4=1,cap5=1,cap6=1,cap7=1,cap8=1,g_caramelo=1,g_mistica=1,g_pelado=1,g_nuvem=1,g_bolota=1,g_faisca=1,g_sombra=1,g_fraque=1,g_pintado=1,g_barao=1,g_brisa=1,g_cosmo=1,g_bigode=1}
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
