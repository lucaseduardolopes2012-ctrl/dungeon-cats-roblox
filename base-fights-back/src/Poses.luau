--!nonstrict
-- Poses do gigante e do caranguejo. Só contas: devolve os giros (x,y,z em radianos) de cada junta e o deslocamento do corpo.
-- Frente = +Z, cima = +Y, lado E (escudo) = +X, lado D (pedra) = -X.
local M={}
M.GIG={"quadril","torso","cabeca","boca","bracoE","anteE","maoE","bracoD","anteD","maoD","coxaE","canelaE","peE","coxaD","canelaD","peD"}
M.PAI={torso="quadril",cabeca="torso",boca="cabeca",bracoE="torso",anteE="bracoE",maoE="anteE",bracoD="torso",anteD="bracoD",maoD="anteD",coxaE="quadril",canelaE="coxaE",peE="canelaE",coxaD="quadril",canelaD="coxaD",peD="canelaD"}
M.CAR={"corpo","mandE","olhoE","mandD","olhoD","casco","lampada","gbracoD","ganteD","pincaD","dedoD","gbracoE","ganteE","pincaE","dedoE","coxaE1","pataE1","coxaE2","pataE2","coxaE3","pataE3","coxaD1","pataD1","coxaD2","pataD2","coxaD3","pataD3"}
M.PAIC={mandE="corpo",olhoE="corpo",mandD="corpo",olhoD="corpo",casco="corpo",lampada="casco",gbracoD="corpo",ganteD="gbracoD",pincaD="ganteD",dedoD="pincaD",gbracoE="corpo",ganteE="gbracoE",pincaE="ganteE",dedoE="pincaE"}
for _,s in {"E","D"} do for k=1,3 do M.PAIC["coxa"..s..k]="corpo";M.PAIC["pata"..s..k]="coxa"..s..k end end
local sin,cos,pi,exp=math.sin,math.cos,math.pi,math.exp
local function lim(x,a,b) return x<a and a or x>b and b or x end
local function liso(x) x=lim(x,0,1);return x*x*(3-2*x) end
local function forte(x) x=lim(x,0,1);return 1-(1-x)^4 end -- sai rápido e assenta
local function puxa(x) x=lim(x,0,1);return x*x*x end
local function zera(L) local J={raiz={0,0,0,0,0,0}};for _,n in L do J[n]={0,0,0} end;return J end
local function soma(J,P,k) if k==0 then return end;for n,v in P do local q=J[n];for i=1,#v do q[i]=q[i]+v[i]*k end end end
-- caminho de poses: {{tempo,pose,curva},...}
local function caminho(J,t,K) local a=K[1];if t<=a[1] then soma(J,a[2],1);return end;for i=2,#K do local b=K[i];if t<b[1] then local u=(b[3] or liso)((t-a[1])/(b[1]-a[1]));soma(J,a[2],1-u);soma(J,b[2],u);return end;a=b end;soma(J,a[2],1) end
-- ------------------------------------------------ gigante
local GUARDA={raiz={0,-.28,0},torso={.10,-.10,0},cabeca={-.04,.08,0},bracoE={-.42,0,.24},anteE={-.85,0,0},bracoD={-.30,0,-.30},anteD={-1.05,0,0},maoD={-.1,0,0},maoE={-.1,0,0},coxaE={-.24,.12,.10},canelaE={.42,0,0},peE={-.18,0,-.10},coxaD={-.06,-.14,-.10},canelaD={.34,0,0},peD={-.28,0,.10}}
local SENTA={raiz={0,-3.05,0},torso={.16,0,0},cabeca={.24,0,.05},boca={.1,0,0},bracoE={-.35,0,.16},anteE={-.5,0,0},bracoD={-.32,0,-.16},anteD={-.5,0,0},coxaE={-1.5,.32,0},canelaE={1.15,0,0},peE={.30,0,0},coxaD={-1.5,-.32,0},canelaD={1.15,0,0},peD={.30,0,0}}
M.SENTA=SENTA
local ABERTO={raiz={0,0,0},torso={-.24,0,0},cabeca={-.28,0,0},boca={.62,0,0},bracoE={-.25,0,.95},anteE={-.95,0,0},bracoD={-.25,0,-.95},anteD={-.95,0,0},coxaE={-.10,.2,.16},canelaE={.2,0,0},peE={-.1,0,-.16},coxaD={-.10,-.2,-.16},canelaD={.2,0,0},peD={-.1,0,.16}}
local SOCO={
	rapido={{0,{}},{.085,{raiz={0,-.1,-.3},torso={0,-.42,0},cabeca={0,.34,0},bracoD={.62,0,-.2},anteD={-.95,0,0}}},{.17,{raiz={0,-.1,1.5},torso={.20,.62,0},cabeca={-.05,-.5,0},bracoD={-1.22,.12,.25},anteD={.98,0,0},maoD={0,0,.3},bracoE={.35,0,.1}},puxa},{.24,{raiz={0,-.1,1.5},torso={.22,.68,0},cabeca={-.05,-.5,0},bracoD={-1.2,.15,.25},anteD={.92,0,0},maoD={0,0,.3},bracoE={.35,0,.1}}},{.42,{}}},
	forte={{0,{raiz={0,-.35,-.7},torso={-.06,-.72,-.08},cabeca={0,.62,0},bracoD={1.0,0,-.35},anteD={-1.0,0,0},coxaD={.1,0,0}}},{.13,{raiz={0,-.45,-.9},torso={-.08,-.86,-.10},cabeca={0,.70,0},bracoD={1.15,0,-.4},anteD={-1.0,0,0}}},{.27,{raiz={0,-.35,2.5},torso={.38,.88,.05},cabeca={-.15,-.68,0},boca={.45,0,0},bracoD={-1.30,.18,.35},anteD={1.05,0,0},maoD={0,0,.5},bracoE={.65,0,.35},coxaD={.55,0,0},coxaE={-.45,0,0},canelaE={.3,0,0}},puxa},{.42,{raiz={0,-.45,2.5},torso={.46,1.0,.05},cabeca={-.15,-.7,0},boca={.35,0,0},bracoD={-1.18,.25,.3},anteD={.95,0,0},maoD={0,0,.5},bracoE={.65,0,.35},coxaD={.55,0,0},coxaE={-.45,0,0},canelaE={.3,0,0}},forte},{.80,{}}},
	voadora={{0,{raiz={0,.6,0},torso={-.3,-.7,0}}},{.14,{raiz={0,3.2,1.2},torso={-.45,-.8,0},cabeca={.1,.6,0},boca={.6,0,0},bracoD={1.4,0,-.4},anteD={-1.0,0,0},bracoE={-.6,0,.4},coxaE={-.9,0,0},canelaE={.9,0,0},coxaD={.5,0,0},canelaD={.8,0,0}},forte},{.26,{raiz={0,.9,3.4},torso={.65,.8,0},cabeca={-.3,-.6,0},boca={.6,0,0},bracoD={-1.55,.15,.3},anteD={1.05,0,0},bracoE={.9,0,.6},coxaE={-.7,0,0},canelaE={.4,0,0},coxaD={.8,0,0},canelaD={.5,0,0}},puxa},{.42,{raiz={0,-.9,3.2},torso={.75,.7,0},cabeca={-.4,-.5,0},bracoD={-1.1,.2,.3},anteD={.9,0,0},bracoE={.7,0,.5},coxaE={-.6,0,0},canelaE={.8,0,0},coxaD={.1,0,0},canelaD={.7,0,0}},forte},{.75,{}}},
	toc={{0,{}},{.10,{torso={0,-.4,0},bracoD={.6,0,-.2}}},{.17,{torso={.1,.35,0},bracoD={-.55,.7,.7},anteD={.1,0,0},cabeca={0,.25,0}},puxa},{.26,{torso={-.12,.05,.06},bracoD={-.1,.2,.1},cabeca={.15,.3,.25},boca={.3,0,0}},forte},{.60,{}}},
}
function M.gigante(E,t)
	local J=zera(M.GIG);local vivo=E.fase=="luta" or E.fase=="intro" or E.fase=="vitoria"
	-- respiro com peso
	local r=sin(t*1.7);soma(J,GUARDA,1);soma(J,{raiz={0,.07,0},torso={.022,0,0},cabeca={-.018,0,.01},bracoE={.03,0,.012},bracoD={.03,0,-.012}},r)
	soma(J,{raiz={.12,0,0,0,0,.012},cabeca={0,.05,0}},sin(t*.85))
	-- andar
	local v=lim((E.vel or 0)/6,0,1);if v>.02 and E.est=="livre" then local f=E.passo or 0;local s,c=sin(f),cos(f);local fr=E.frente or 1
		soma(J,{coxaE={-.62*s*fr,0,0},canelaE={.55*math.max(0,c*fr),0,0},peE={.25*s*fr,0,0},coxaD={.62*s*fr,0,0},canelaD={.55*math.max(0,-c*fr),0,0},peD={-.25*s*fr,0,0},raiz={.28*c,.32*math.abs(c)-.12,0,0,0,-.055*c},torso={.05,.14*s,.05*c},cabeca={0,-.10*s,-.04*c},bracoE={.30*s,0,0},bracoD={-.30*s,0,0}},v);soma(J,{raiz={0,0,0,0,0,-.10},coxaE={0,0,.16},coxaD={0,0,.16}},(E.lado or 0)*v) end
	-- carregar soco
	if (E.carga or -1)>=0 then local k=liso(E.carga/.6);soma(J,SOCO.forte[1][2],k);local tr=lim(E.carga-.35,0,1)*.02;soma(J,{raiz={sin(t*47),cos(t*41),0},bracoD={sin(t*53),0,0}},tr) end
	if E.soco~="" and SOCO[E.soco] then caminho(J,E.st or 0,SOCO[E.soco]) end
	-- escudo na frente
	local d=E.def or 0;if d>0 then soma(J,{raiz={0,-.35,-.2},torso={.12,-.42,0},cabeca={.12,.36,0},bracoE={-1.12,-.20,-.34},anteE={2.25,-.10,0},maoE={.1,0,0},coxaE={-.15,0,0},canelaE={.2,0,0}},d) end
	if (E.emp or 0)>0 then local u=1-E.emp;caminho(J,u,{{0,{}},{.18,{torso={0,.35,0},bracoE={.5,0,.1}}},{.4,{raiz={0,-.1,1.6},torso={.25,-.55,0},cabeca={0,.4,0},bracoE={-1.05,-.35,-.1},anteE={-.1,0,0}},puxa},{.55,{raiz={0,-.1,1.6},torso={.25,-.55,0},cabeca={0,.4,0},bracoE={-1.05,-.35,-.1},anteE={-.1,0,0}}},{1,{}}}) end
	-- fogo e rugido
	local f=E.fogo or 0;if f>0 then local k=math.min(1,f*5,(1.7-f)*7+.05);soma(J,{torso={.16,0,0},cabeca={.10,.12*sin(t*3.2),0},boca={.62,0,0}},k);soma(J,{cabeca={.012*sin(t*61),.012*sin(t*53),0}},k) end
	if (E.rug or 0)>0 then local u=1-E.rug;local k=liso(u*5)*(1-liso((u-.75)*4));soma(J,ABERTO,k*.85);soma(J,{cabeca={.03*sin(t*50),0,.03*sin(t*43)}},k) end
	-- estados do corpo
	local e,et,du=E.est,E.et or 0,math.max(E.dur or 1,.01);local u=lim(et/du,0,1)
	if e=="esquiva" then local k=sin(u*pi);local x,z=E.dx or 0,E.dz or -1;soma(J,{raiz={0,1.0,0,.34*z,0,.36*x},coxaE={-.75,0,-.3*x},canelaE={1.1,0,0},coxaD={-.55,0,-.3*x},canelaD={1.0,0,0},torso={.12*z,0,.14*x},cabeca={0,0,-.2*x},bracoE={-.3,0,.35},bracoD={-.3,0,-.35}},k)
	elseif e=="tropeca" then local k=(1-u)^1.3;soma(J,{raiz={sin(et*13)*.35,-.2,-1.2,-.26,0,.12*sin(et*11)},torso={-.32,.2*sin(et*9),0},cabeca={-.3,0,.35*sin(et*12)},boca={.4,0,0},bracoE={-.7+.6*sin(et*14),0,1.0},bracoD={-.7-.6*sin(et*14),0,-1.0},coxaE={-.5,0,0},canelaE={.6,0,0}},k)
	elseif e=="gira" then local k=forte(u);local q=sin(u*pi);soma(J,{raiz={0,-.25*q,1.0*q,.12*q,2*pi*k,.24*sin(u*2.6*pi)*(1-u*.5)},torso={.15*q,.5*q,0},cabeca={.1*q,-.5*q,.35*sin(u*4*pi)},boca={.45*q,0,0},bracoD={-1.1*q,0,-.5*q},anteD={.8*q,0,0},bracoE={-.5*q,0,1.2*q},coxaE={-.5*q,0,.2*q},canelaE={.5*q,0,0}},1)
	elseif e=="queda" then caminho(J,u,{{0,{}},{.20,{raiz={0,-1.2,1.5,.85,0,.05},torso={.2,0,0},bracoE={-1.7,0,.6},bracoD={-1.7,0,-.6},coxaE={.2,0,0},coxaD={.3,0,0}},puxa},{.30,{raiz={0,-3.35,2.6,1.50,0,0},torso={.05,0,0},cabeca={-.35,0,0},boca={.3,0,0},bracoE={-1.9,0,.95},anteE={.6,0,0},bracoD={-1.9,0,-.95},anteD={.7,0,0},coxaE={.35,0,.15},canelaE={.7,0,0},coxaD={.2,0,-.15},canelaD={1.0,0,0}},puxa},{.62,{raiz={0,-3.3,2.6,1.48,0,0},cabeca={-.55,.2,0},bracoE={-1.9,0,.95},anteE={.6,0,0},bracoD={-1.9,0,-.95},anteD={.7,0,0},coxaE={.35,0,.15},canelaE={.7,0,0},coxaD={.2,0,-.15},canelaD={.8,0,0}}},{.84,{raiz={0,-2.0,1.2,.55,0,0},torso={.2,0,0},cabeca={-.3,0,0},bracoE={-.9,0,.2},bracoD={-.9,0,-.2},coxaE={-1.5,0,0},canelaE={1.6,0,0},coxaD={-.2,0,0},canelaD={1.6,0,0}}},{1,{}}})
	elseif e=="casa" then caminho(J,u,{{0,{}},{.22,{raiz={0,-1.3,0},torso={.45,0,0},coxaE={-.9,0,0},canelaE={1.2,0,0},coxaD={-.9,0,0},canelaD={1.2,0,0},bracoE={.8,0,.3},bracoD={.8,0,-.3}}},{.55,{raiz={0,11,6.0,-.1},torso={-.1,0,0},cabeca={.25,0,0},boca={.7,0,0},bracoE={-.6,0,1.5},bracoD={-.6,0,-1.5},coxaE={-1.5,.3,0},canelaE={1.2,0,0},coxaD={-1.5,-.3,0},canelaD={1.2,0,0}},forte},{.68,{raiz={0,11.6,7.2,-.12},torso={-.1,0,0},cabeca={.3,0,0},boca={.7,0,0},bracoE={-.6,0,1.7},bracoD={-.6,0,-1.7},coxaE={-1.5,.3,0},canelaE={1.2,0,0},coxaD={-1.5,-.3,0},canelaD={1.2,0,0}}},{.86,{raiz={0,2.6,9.0,-.05},torso={.1,0,0},boca={.7,0,0},bracoE={-1.0,0,1.9},bracoD={-1.0,0,-1.9},coxaE={-1.5,.4,0},canelaE={.7,0,0},coxaD={-1.5,-.4,0},canelaD={.7,0,0}},puxa},{1,{raiz={0,2.2,9.0},torso={.3,0,0},cabeca={.2,0,0},coxaE={-1.4,.4,0},canelaE={.9,0,0},coxaD={-1.4,-.4,0},canelaD={.9,0,0}}}}) 
	elseif e=="cai" then local k=forte(et/1.2);soma(J,{raiz={0,-3.1*puxa(et/.9),-.8*k,-.22*k},torso={.5*k,0,.1*k},cabeca={.55*k,.2*k,.2*k},boca={.5*k,0,0},bracoE={.2*k,0,.2*k},anteE={.6*k,0,0},bracoD={.2*k,0,-.2*k},anteD={.6*k,0,0},coxaE={-1.2*k,.4*k,0},canelaE={1.0*k,0,0},coxaD={-1.2*k,-.4*k,0},canelaD={1.0*k,0,0}},1) end
	if (E.dor or 0)>0 then soma(J,{raiz={0,0,-.5},torso={-.16,.12,0},cabeca={-.18,.2,.1}},E.dor) end
	-- levantar (a transformação) e vitória
	if E.fase=="intro" then local q=E.ft or 0;local J2=zera(M.GIG);local k=liso((q-.9)/1.5);soma(J2,SENTA,1);if q>.5 then local tr=(1-k)*.02*lim(q-.5,0,1);soma(J2,{raiz={sin(q*60),0,0},cabeca={0,0,sin(q*47)}},tr) end;local g2=liso((q-2.3)/.35)*(1-liso((q-3.6)/.5));soma(J,ABERTO,g2);for n,a in J do local b=J2[n];for i=1,#a do a[i]=b[i]*(1-k)+a[i]*k end end;soma(J,{raiz={0,0,.9},torso={.5,0,0}},sin(lim(k,0,1)*pi)*.7)
	elseif E.fase=="vitoria" then local q=E.ft or 0;local k=liso(q/.5);local b=sin(q*7);soma(J,{raiz={.25*b,.25*math.abs(b),0,0,0,.05*b},torso={-.15,0,.10*b},cabeca={-.18,0,-.14*b},boca={.45,0,0},bracoE={-2.0-.2*b,0,.35},anteE={.3,0,0},bracoD={-2.2+.2*b,0,-.35},anteD={.4,0,0}},k) end
	return J
end
-- ------------------------------------------------ caranguejo
function M.caranguejo(E,t)
	local J=zera(M.CAR);local r=sin(t*2.1);local at=E.at or 0;local A=E.atq or ""
	soma(J,{raiz={0,.10*r,0,0,0,.012*sin(t*1.1)},casco={.018*r,0,.02*sin(t*1.3)},mandE={0,.22*sin(t*5),0},mandD={0,.22*sin(t*5+.6),0},olhoE={.06*sin(t*1.9),0,.08*sin(t*1.4)},olhoD={.06*sin(t*2.2+1),0,.08*sin(t*1.6+2)},gbracoD={-.22-.05*r,-.42,0},ganteD={-.38,0,0},gbracoE={-.30-.05*sin(t*2.1+1),.40,0},ganteE={-.30,0,0},dedoD={-.16-.10*sin(t*1.5),0,0},dedoE={-.2-.16*sin(t*3.1),0,0}},1)
	local v=lim((E.vel or 0)/4.4,0,2.6);local f=E.passo or 0
	for s,sg in {E=1,D=-1} do for k=1,3 do local q=f+k*2.1+(sg>0 and 0 or pi);soma(J,{["coxa"..s..k]={0,-.26*cos(q)*sg*v^.6,.30*math.max(0,sin(q))*sg*v^.6},["pata"..s..k]={0,0,-.16*math.max(0,sin(q))*sg*v^.6}},1) end end
	soma(J,{raiz={0,.18*math.abs(sin(f*1.5)),0,0,0,.03*sin(f)}},math.min(v,1.4))
	if A=="martelo" then local av=E.av or 1.65;if E.fz=="aviso" then local k=liso(at/(av*.6));local z=puxa((at-av*.88)/(av*.12));soma(J,{raiz={0,.7,-.6,-.20},casco={-.10,0,.1},gbracoD={-.95,.45,0},ganteD={-.25,0,0},pincaD={.2,0,0},dedoD={-.45,0,0},olhoE={-.2,0,0},olhoD={-.2,0,0},gbracoE={.1,.4,0}},k*(1-z));soma(J,{raiz={0,-.4,2.2,.20},gbracoD={.64,.62,0},ganteD={.73,0,0}},z);soma(J,{gbracoD={.03*sin(t*50),0,0}},k*(1-z)) end
	elseif A=="belisca" then local av=E.av or .85;local k=liso(at/(av*.6));local z=puxa((at-av*.8)/(av*.2));soma(J,{raiz={0,0,-.5},gbracoE={-.3,.5,0},dedoE={-.75,0,0}},k*(1-z));soma(J,{raiz={0,0,2.6},gbracoE={.2,-.75,0},ganteE={.3,0,0},dedoE={.1,0,0}},z)
	elseif A=="investida" then if E.fz=="aviso" then local k=liso(at/.6);soma(J,{raiz={0,-.55,-1.4,.10},gbracoD={-.15,.75,0},gbracoE={-.15,-.75,0},dedoD={-.5,0,0},dedoE={-.5,0,0},casco={.16,0,0}},k);soma(J,{raiz={.10*sin(t*38),0,0}},k);for _,s in {"E","D"} do for q=1,3 do soma(J,{["pata"..s..q]={0,0,.14*sin(t*26+q*2)}},k) end end else soma(J,{raiz={0,.1,0,-.10},gbracoD={-.35,-.15,0},gbracoE={-.35,.15,0},dedoD={-.7,0,0},dedoE={-.7,0,0},casco={-.2,0,0}},1) end
	elseif A=="cracas" then local k=E.fz=="aviso" and liso(at/.7) or 1;soma(J,{raiz={0,-.7,0,.18},casco={.42,0,0},gbracoD={.1,.45,0},gbracoE={.1,-.45,0},olhoE={-.3,0,0},olhoD={-.3,0,0}},k);soma(J,{casco={.03*sin(t*44),0,.03*sin(t*37)}},k);if E.fz=="solta" then local q=(at%.38)/.38;soma(J,{casco={.28,0,0},raiz={0,-.3,0}},(1-q)^2) end
	elseif A=="facho" then local k=liso(at/.8);soma(J,{raiz={0,.5,0,-.05},casco={.30,0,.05*sin(t*9)},lampada={0,t*9,0},gbracoD={-.4,.9,0},gbracoE={-.4,-.9,0},olhoE={0,0,-.3},olhoD={0,0,.3}},k) end
	if (E.preso or 0)>0 then local k=math.min(1,E.preso*4);local q=sin(t*13);soma(J,{raiz={0,-.35+.2*q,1.2-.35*q,.20-.06*q},gbracoD={.64,.62,0},ganteD={.73,0,0},pincaD={.12,0,0},casco={-.12*q,0,0},olhoE={0,0,.25*sin(t*17)},olhoD={0,0,.25*sin(t*15)},gbracoE={-.5+.3*q,-.2,0}},k) end
	if (E.tonto or 0)>0 then local k=math.min(1,E.tonto*3);soma(J,{raiz={.3*sin(t*3),-.95,0,.05*sin(t*2.7),.08*sin(t*2.2),.10*sin(t*3)},casco={.12*sin(t*3+1),0,.16*sin(t*3+.6)},olhoE={.4*cos(t*7),0,.4*sin(t*7)},olhoD={.4*cos(t*7+2),0,.4*sin(t*7+2)},gbracoD={.58,.2,0},gbracoE={.62,-.2,0},ganteD={.4,0,0},ganteE={.3,0,0},dedoD={-.3,0,0},mandE={0,.4,0},mandD={0,-.4,0}},k) end
	if (E.dor or 0)>0 then soma(J,{raiz={0,.15,-.7,-.12},casco={-.18,0,0},gbracoD={-.2,.2,0},gbracoE={-.2,-.2,0}},E.dor) end
	if E.fase=="intro" then local q=E.ft or 0;local k=liso((q-1.9)/.4)*(1-liso((q-3.4)/.6));soma(J,{raiz={0,1.0,0,-.22},gbracoD={-.75,.5,0},gbracoE={-.75,-.5,0},dedoD={-.7,0,0},dedoE={-.7,0,0},mandE={0,.6,0},mandD={0,-.6,0},casco={.12,0,0}},k);soma(J,{raiz={.08*sin(t*40),0,0}},k)
	elseif E.fase=="vitoria" then local q=E.ft or 0;local k=forte(q/1.4);soma(J,{raiz={0,-2.0*puxa(q/.8),-.8*k,-.12*k,0,.30*k},casco={0,0,.35*k},gbracoD={.35*k,.3*k,0},gbracoE={.35*k,-.3*k,0},olhoE={.9*k,0,0},olhoD={.9*k,0,0}},1);for _,s in {"E","D"} do local sg=s=="E" and 1 or -1;for n=1,3 do soma(J,{["coxa"..s..n]={0,0,.5*k*sg},["pata"..s..n]={0,0,-.7*k*sg}},1) end end end
	return J
end
return M
