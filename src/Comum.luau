-- medidas do jogo e o esqueleto do gato (as juntas são as do felino.gd)
local M={}
local H=game:GetService("HttpService")
M.D=H:JSONDecode(require(script.Parent:WaitForChild("Dados")))
M.S=4 -- 1 metro do jogo = 4 studs
local S=M.S
M.ALT=0
M.USA={filhotes=1,livro3d=1,livrofolha=1,chao=1,chao2=1,chao3=1,chao4=1,chao5=1,chao6=1,chao7=1,chao8=1,objetos=1,itens=1,monstros=1,chefes=1,extras=1,roupas=1,cap1=1,cap2=1,cap3=1,cap4=1,cap5=1,cap6=1,cap7=1,cap8=1,g_caramelo=1,g_mistica=1,g_pelado=1,g_nuvem=1,g_bolota=1,g_faisca=1,g_sombra=1,g_fraque=1,g_pintado=1,g_barao=1,g_brisa=1,g_cosmo=1,g_bigode=1}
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
function M.montaGato(k,modelos,e) -- peças soltas e ancoradas; quem posiciona é a conta das juntas, tudo de uma vez (BulkMoveTo)
	local mp=M.D.mapa["g_"..k];local pasta=modelos:FindFirstChild("g_"..k);if not pasta then return nil end
	local E=S*(e or .94);local m=Instance.new("Model");m.Name="Gato";local P={}
	for n,q in mp do if string.sub(n,1,1)~="_" then local o=pasta:FindFirstChild(n);if o then local p=o:Clone();p.Size=vec(q.s)*E;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=not (n=="capa" or n=="bigode" or string.sub(n,1,4)=="palp" or string.sub(n,1,4)=="olho");p.Parent=m;P[n]={p=p,c=vec(q.c)*E};if string.sub(n,1,4)=="palp" then p.Transparency=1 end end end end
	local O={} -- ordem: mãe antes do filho -> {nome, mãe, giro, peça, centro}
	local function piv(n) local q=M.JUNTAS[n];return (q and q[2] and vec(q[2]) or mp._juntas[n] and vec(mp._juntas[n]) or Vector3.zero)*E end
	for _,n in {"torso","cabeca","capa","bracoE","maoE","bracoD","maoD","pernaE","pernaD","rabo1","rabo2","rabo3"} do local a=P[n];local pai=M.JUNTAS[n][1];local pp=pai=="raiz" and Vector3.zero or piv(pai);table.insert(O,{n,pai,CFrame.new(piv(n)-pp),a and a.p,a and CFrame.new(a.c-piv(n))}) end
	local X={};for n,pai in M.PRESO do if P[n] then table.insert(X,{P[n].p,pai,CFrame.new(P[n].c-piv(pai))}) end end
	return {m=m,P=P,O=O,X=X,piv=piv,arma=P.arma and {P.arma.p,CFrame.new(M.MAO*E-piv("maoD")),CFrame.new(P.arma.c)}}
end
return M
