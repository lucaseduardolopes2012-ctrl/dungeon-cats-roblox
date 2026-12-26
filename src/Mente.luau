-- cabeça dos monstros e dos chefes (pensa, boss_vive e golpe_boss do jogo.gd)
return function(J)
local U=J.u;local rr,ri,pega,cor,fa,gira,un,sg,lang,dif=U.rr,U.ri,U.pega,U.cor,U.fa,U.gira,U.un,U.sg,U.lang,U.dif
local V=Vector2.new;local Z0=Vector2.zero;local PI=math.pi;local TAU=PI*2;local espera=J.espera;local rnd=J.rnd
local function R() return rnd:NextNumber() end
local function anda(x,dir,v,d) if x.lento>0 then v*=.5 end;x.p+=dir*v*d end
local function orto(v) return V(v.Y,-v.X) end
local function ag(v) return math.atan2(v.Y,v.X) end
local function volta(x,f,q) x.dir=fa(math.atan2(math.sin(ag(x.dir)+math.clamp(dif(x.dir,f),-q,q)),math.cos(ag(x.dir)+math.clamp(dif(x.dir,f),-q,q)))) end
local function nada() end
function J.salta(x,q,T,h) x.st="pulo";x.pa=x.p;x.pb=J.prende(q,x.r);x.pu=0;x.pT=T;x.ph_=h;x.sq=1.25 end
function J.morteiro(x,q,r,T,n) J.arco(x,q,T,.34);J.avisa(nil,{c=true,p=q,r=r},T,function(a) J.bate_zona(a,x.c,x.nm);J.som("boom",-10,1.5);for j=0,n-1 do J.bala(x,q,fa(j*TAU/n+.3)*3.6,.18) end end) end
local function bate_obs(x) for _,o in J.obs do if (o.p-x.p).Magnitude<o.r+x.r*.9 then return true end end;return false end
local M={}
function M.pepino(x,d,g,w,l,f) x.dir=f;if x.t<=0 then x.t=rr(.75,1.2);J.salta(x,x.p+gira(f,rr(-.4,.4))*math.min(l,2.5),.42,1.2) end end
function M.papelao(x,d,g,w,l,f) x.dir=f;x.n_=x.n_ or 0;if x.t<=0 then x.t=rr(.9,1.3);J.salta(x,x.p+gira(f,rr(-.6,.6))*math.min(l,2.2),.45,1.1) end end
function M.pulga(x,d,g,w,l,f) x.w=gira(x.w,rr(-6,6)*d);x.dir=f;anda(x,un(f*.8+x.w*.75),3.2,d) end
function M.borrifador(x,d,g,w,l,f) x.dir=f;anda(x,l>4.8 and f or l<3.2 and -f or orto(f)*sg(x.w.X),1.4,d);if x.t<=0 then x.t=rr(1.5,2.1);x.sq=1.3;J.leque(x,J.cap<3 and 1 or 3,.26,5.2,f);J.som("tiro",-11,1.2) end end
function M.balao(x,d,g,w,l,f) x.dir=f
	if x.st=="acende" then if x.t<=0 then x.st="bum";J.explode(x.p,1.75,26*J.esc(),cor("#ff8ab0"),true,x.nm);if x.hp>0 then x.hp=0;J.morre(x) end end
	else anda(x,un(f+x.w*.3),2.9,d);if l<1.6 then x.st="acende";x.t=.7;J.avisa(x,{c=true,p=x.p,r=1.75},.7,nada);J.som("aviso",-8,1.6) end end end
function M.robozinho(x,d,g,w,l,f)
	if x.st=="mira" then if x.t<=0 then x.st="corre";J.som("dash",-6,.7) end
	elseif x.st=="corre" then x.p+=x.dir*10*d;if R()<d*20 then J.puf(x.p-x.dir*.4,x.c,1,1.5,.25) end;if math.abs(x.p.X)>J.X-x.r-.02 or math.abs(x.p.Y)>J.Z-x.r-.02 or bate_obs(x) then x.st="tonto";x.t=.9;x.sq=.6;J.treme(.25);J.som("pousa",-5) end
	elseif x.st=="tonto" then if x.t<=0 then x.st="";x.t=.4 end
	else if R()<d*.8 or math.abs(x.w.X*x.w.Y)>.01 then x.w=pega{V(0,-1),V(0,1),V(-1,0),V(1,0)} end;x.dir=x.w;anda(x,x.w,2.1,d)
		if x.t<=0 and (math.abs(w.X)<.75 or math.abs(w.Y)<.75) then x.dir=math.abs(w.X)<.75 and V(0,sg(w.Y)) or V(sg(w.X),0);if x.dir==Z0 then x.dir=V(0,1) end;x.st="mira";x.t=.42;J.avisa(x,{c=false,p=x.p,d=x.dir,l=J.ate_parede(x.p,x.dir),w=.42},.42,nada) end end end
function M.bolapelo(x,d,g,w,l,f) x.dir=f;anda(x,x.w,.5,d);if R()<d*.7 then x.w=fa(R()*TAU) end;if x.t<=0 then x.t=rr(2.1,2.8);x.sq=1.4;J.morteiro(x,g.p+g.v*.35,1.05,.95,5);J.som("tiro",-8,.5) end end
function M.cortador(x,d,g,w,l,f)
	if x.st=="mira" then if x.t<=0 then x.t=rr(1.2,1.7);J.salta(x,x.alvo,.26,.5);J.som("dash",-6,1.3) end
	else x.dir=f;anda(x,orto(f)*sg(x.w.X),1.1,d);if x.t<=0 then x.st="mira";x.t=.45;local q=math.min(l+1.2,4.8,J.ate_parede(x.p,f));x.alvo=x.p+f*q;J.avisa(x,{c=false,p=x.p,d=f,l=q,w=.36},.45,nada) end end end
function M.pantufa(x,d,g,w,l,f) volta(x,f,d*1.45);anda(x,x.dir,2.05*(.3+.7*math.clamp(x.dir:Dot(f),0,1)),d) end
function M.ratocorda(x,d,g,w,l,f)
	if x.dir.Magnitude<.9 or math.abs(math.abs(x.dir.X)-math.abs(x.dir.Y))>.3 then x.dir=V(pega{-1,1},pega{-1,1}).Unit end;anda(x,x.dir,5.8,d)
	if math.abs(x.p.X)>J.X-x.r-.02 then x.dir=V(-sg(x.p.X)*math.abs(x.dir.X),sg(w.Y+.01)*math.abs(x.dir.Y)) end
	if math.abs(x.p.Y)>J.Z-x.r-.02 then x.dir=V(sg(w.X+.01)*math.abs(x.dir.X),-sg(x.p.Y)*math.abs(x.dir.Y)) end
	if bate_obs(x) and x.t<=0 then x.dir=-x.dir;x.t=.3 end end
function M.secador(x,d,g,w,l,f) volta(x,f,d*(x.st=="sopra" and 1.2 or 4))
	if x.st=="sopra" then local q=g.p-x.p;if q.Magnitude<5.5 and math.abs(dif(x.dir,q))<.5 then g.emp+=x.dir*d*14 end;if R()<d*5.5 then J.bala(x,x.p+x.dir*.5,gira(x.dir,rr(-.28,.28))*5.4,.17) end;if R()<d*14 then J.puf(x.p+x.dir*.8,cor("#ffd0e8"),2,3,.3) end;if x.t<=0 then x.st="";x.t=rr(1.9,2.6) end
	else anda(x,l>3.6 and f or -f,1.2,d);if x.t<=0 then x.st="sopra";x.t=1.25;J.som("dash",-3,.45) end end end
function M.despertador(x,d,g,w,l,f) x.dir=f;anda(x,f,.9,d);if x.t<=0 then x.t=rr(2,2.5);x.sq=1.5;J.anel(x,J.cap<5 and 8 or 11,4.4,R()*TAU);J.som("aviso",-6,.8);J.treme(.12) elseif x.t<.4 then x.sq=1+.12*math.sin(J.tt*60) end end
function M.meia(x,d,g,w,l,f) x.dir=f
	if x.som_ then if x.t<=0 then x.p=J.prende(g.p+fa(R()*TAU)*3,x.r);x.som_=false;x.t=.45;x.st="surge";J.puf(x.p,x.c,14,3) end
	elseif x.st=="surge" then if x.t<=0 then x.st="";x.t=1.3;J.leque(x,3,.36,4.6,f);J.som("tiro",-11,1.5) end
	else anda(x,-f,.8,d);if x.t<=0 then x.som_=true;x.t=rr(1,1.5);J.puf(x.p,x.c,10,3) end end end
function M.remedio(x,d,g,w,l,f) x.dir=-f;anda(x,un(-f+orto(f)*.5*sg(x.w.X)-x.p*.12),l<4.5 and 2.2 or .6,d)
	if x.t<=0 then x.t=2.6;x.sq=1.3;local fez=false;for _,y in J.mon do if y.k~="remedio" and y.hp<y.mx and (y.p-x.p).Magnitude<6 then y.hp=math.min(y.mx,y.hp+y.mx*(y.boss and .03 or .25));J.raio{a=x.p,b=y.p,t=.3,c=cor("#6aff9a")};J.puf(y.p,cor("#6aff9a"),8,3);fez=true end end;if fez then J.som("cura",-8,1.4) else J.anel(x,4,3.6,PI*.25) end end end
function M.espanador(x,d,g,w,l,f) x.dir=f;anda(x,orto(f)*sg(x.w.X),.7,d)
	if x.t<=0 then x.t=rr(2.6,3.4);J.puf(x.p,x.c,16,4);x.p=J.lugar(.6) or x.p;J.puf(x.p,x.c,16,4);J.som("cura",-9,.6);x.sq=1.4;if R()<.45 and #J.mon<10 then J.nasce("pulga",J.prende(x.p+f*.8,.4),.6) else for i=0,2 do J.bala(x,x.p,gira(f,i*.8-.8)*4.1,.24,{h=1.7,t=4,fg=3}) end end end end
function M.limao(x,d,g,w,l,f) x.dir=f;if x.t<=0 then x.t=x.fi and rr(.7,1.1) or rr(1,1.5);J.salta(x,x.p+gira(f,rr(-.6,.6))*math.min(l,1.9),.44,.9) end end
function M.sabonete(x,d,g,w,l,f)
	if x.st=="desliza" then anda(x,x.dir,x.vl,d);x.vl=math.max(0,x.vl-5.2*d);x.gt-=d
		if math.abs(x.p.X)>J.X-x.r-.02 then x.dir=V(-sg(x.p.X)*math.abs(x.dir.X),x.dir.Y) end;if math.abs(x.p.Y)>J.Z-x.r-.02 then x.dir=V(x.dir.X,-sg(x.p.Y)*math.abs(x.dir.Y)) end
		if x.gt<=0 then x.gt=.3;J.bala(x,x.p,-gira(x.dir,rr(-.9,.9))*.55,.24,{t=2.6});J.puf(x.p,cor("#e8f8ff"),2,1.5,.4) end;if x.vl<=.3 then x.st="";x.t=rr(.7,1.1) end
	else x.dir=f;if x.t<.3 then x.sq=1-.25*(.3-math.max(0,x.t))/.3 end;if x.t<=0 then x.st="desliza";x.vl=6.6;x.gt=.12;x.dir=gira(f,rr(-.35,.35));x.sq=1.3;J.som("dash",-10,1.5) end end end
function M.cebola(x,d,g,w,l,f) x.dir=f;anda(x,l>5 and f or l<3 and -f or orto(f)*sg(x.w.X),1.1,d)
	if x.t<=0 then x.t=rr(2.1,2.7);x.sq=1.4;J.som("tiro",-9,.6);local q=J.prende(g.p+g.v*.3,.3);J.arco(x,q,.9,.32);J.avisa(nil,{c=true,p=q,r=1.05},.9,function(a) J.poca(a.p,1.15,2.8,"gas",cor("#c05ae0"),x.nm);J.puf(a.p,x.c,14,3);J.som("boom",-15,1.7) end) end end
function M.escova(x,d,g,w,l,f) x.dir=f;anda(x,f,1.35,d);x.gt=math.max(0,(x.gt or 0)-d);if x.st=="mira" then if x.t<=0 then x.st="";x.gt=1.2;x.sq=1.35;J.anel(x,J.cap<5 and 6 or 8,4,R()*TAU,.18);J.som("tiro",-9,1.6) end elseif x.gt<=0 and x.hp<(x.hv or x.mx)-.01 then x.st="mira";x.t=.38 end;if x.st~="mira" then x.hv=x.hp end end
function M.pato(x,d,g,w,l,f) x.dir=f;anda(x,l>2.6 and un(f*.35+orto(f)*sg(x.w.X)*.8) or -f,1.3,d);if R()<d*.35 then x.w=V(-x.w.X,x.w.Y) end
	if x.t<=0 then x.t=rr(2.1,2.7);x.sq=1.45;J.som("miau",-10,2.4);J.fala(x.p,"QUAC!",x.c,.9);for j=0,(J.cap<6 and 2 or 3)-1 do J.bala(x,x.p+f*x.r*.6,gira(f,J.cap<6 and j*.75*sg(x.w.X+.01) or (j-1)*.75)*4.6,.24,{q=2,t=4.2}) end end end
function M.vassoura(x,d,g,w,l,f)
	if x.st=="varre" then if x.t<=0 then x.st="";x.t=rr(1.2,1.6) end elseif x.t>0 then x.dir=f;anda(x,f,1,d)
	else x.dir=f;anda(x,f,3.1,d);if l<1.75 then x.st="varre";x.t=1.05;x.sq=1.3;J.som("aviso",-11,.9);J.avisa(x,{c=true,p=x.p,r=1.75},.62,function(a) J.bate_zona(a,x.c,x.nm);x.giro=1;J.som("dash",-3,.8);for _,h in J.G do if (h.p-a.p).Magnitude<a.r+.4 then h.emp+=un(h.p-a.p)*9 end end end) end end end
function M.termometro(x,d,g,w,l,f) x.dir=f
	if x.st=="mira" then x.dir=x.al or f;if x.t<=0 then x.st="";x.t=rr(2.2,2.9) end
	else anda(x,l<4 and -f or orto(f)*sg(x.w.X),1.2,d);if x.t<=0 then x.st="mira";x.t=.85;local al=un(g.p+g.v*.18-x.p);x.al=al;J.som("aviso",-9,1.5);J.avisa(x,{c=false,p=x.p,d=al,l=J.ate_parede(x.p,al),w=.3},.8,function(a) J.bate_zona(a,x.c,x.nm);J.som("raio",-9,1.3);J.treme(.15) end) end end end
function M.guia(x,d,g,w,l,f) x.dir=f
	if x.st=="mira" then if x.t<=0 then x.st="";x.t=rr(2,2.6) end
	else anda(x,f,1.55,d);if x.t<=0 and l<5.2 and l>1.3 then x.st="mira";x.t=.75;J.avisa(x,{c=false,p=x.p,d=f,l=math.min(5.2,J.ate_parede(x.p,f)),w=.36},.6,function(a)
		J.raio{a=a.p,b=a.p+a.d*a.l,t=.28,c=x.c};J.som("dash",-4,1.5);for _,h in J.G do if h.pul<=0 and h.bote<=0 and J.na_zona(a,h.p,h.r) then h.emp+=U.lim(x.p-h.p,4)*5.2;J.fala(h.p,"PUXOU!",x.c,1.1);J.som("acerto",-4,.7) end end
		if x.hp>0 and x.tonto<=0 then J.salta(x,x.p+a.d*2.6,.5,.7) end end) end end end
function M.rojao(x,d,g,w,l,f) x.dir=f
	if x.st=="mira" then x.sq=1-.2*math.abs(math.sin(J.tt*30));if x.t<=0 then local q=J.prende(g.p+g.v*.25,.3);J.avisa(nil,{c=true,p=q,r=1.6},.72,nada);J.salta(x,q,.72,2.6);J.som("dash",-3,1.7) end
	else anda(x,l>4.2 and f or orto(f)*sg(x.w.X),1.5,d);if x.t<=0 and l<6.5 then x.st="mira";x.t=.55 end end end
function M.espelho(x,d,g,w,l,f) x.dir=f;anda(x,l>2.4 and un(f*.25+orto(f)*sg(x.w.X)) or -f,1.35,d);if R()<d*.4 then x.w=V(-x.w.X,x.w.Y) end;if x.t<=0 and (g.at~=Z0 or g.gol>0) then x.t=1.5;x.sq=1.25;J.leque(x,1,.3,4.8,f,.22);J.som("tiro",-10,1.7);J.puf(x.p+f*.4,x.c,5,3,.25) end end
function M.cone(x,d,g,w,l,f) x.dir=f;if x.t<=0 then local q=J.prende(g.p+g.v*.2,x.r);x.t=9;J.avisa(nil,{c=true,p=q,r=1.15},.95,function(a) if x.hp>0 then J.bate_zona(a,x.c,x.nm);J.anel(x,5,3.6,R(),.2);J.som("boom",-7,1.2) end end);J.salta(x,q,.95,3.6);J.som("dash",-5,.6) else anda(x,f,.9,d) end end
function M.fita(x,d,g,w,l,f) volta(x,f,d*2);anda(x,x.dir,3.2*(.34+.66*math.clamp(x.dir:Dot(f),0,1)),d);x.gt=(x.gt or 0)-d;if x.gt<=0 then x.gt=.42;J.poca(x.p,.55,4.5,"cola",cor("#b89aff"),x.nm) end end
function J.pensa(x,d)
	local g=J.G[1];if not g then return end;local w=g.p-x.p;local l=math.max(.01,w.Magnitude);local f=w/l
	if x.st=="pulo" then
		x.pu=math.min(1,x.pu+d/x.pT);x.p=x.pa:Lerp(x.pb,x.pu);x.y=math.sin(x.pu*PI)*x.ph_
		if x.pu>=1 then x.y=0;x.sq=.6;x.st="";J.puf(x.p,cor("#e8dcff"),4,2,.3)
			if x.k=="papelao" then x.n_=x.n_ or 0;for a=0,3 do J.bala(x,x.p,fa(a*PI*.5+x.n_*.785)*4.2) end;x.n_=1-x.n_;J.som("tiro",-14,.9)
			elseif x.k=="limao" and not x.fi then J.poca(x.p,.62,2.2,"acido",cor("#d8f02a"),x.nm);J.som("acerto",-14,.7)
			elseif x.k=="cone" then x.t=1.5;J.treme(.3)
			elseif x.k=="rojao" then x.st="bum";J.explode(x.p,1.6,24*J.esc(),cor("#8ab8ff"),true,x.nm);J.anel(x,5,3.6,R());if x.hp>0 then x.hp=0;J.morre(x) end end end
		return
	end
	x.t-=d*(x.lento>0 and .6 or 1);if M[x.k] then M[x.k](x,d,g,w,l,f) end
end
-- ---------- chefes: escolhem um golpe, avisam, batem, respiram
local function viva(x,i) return i==J.id and x.hp>0 and #J.G>0 end
local B={}
local function olha(x) return un(J.G[1].p-x.p) end
function B.leque(x,i,fu) for j=0,2+(fu and 2 or 0) do if not viva(x,i) then return end;local f=olha(x);x.dir=f;x.sq=1.25;J.leque(x,(j%2==0 and 5 or 6)+(J.cap>3 and 2 or 0),.27,5.4,f,.25);J.som("tiro",-5,.8);espera(.42) end end
function B.cruz(x,i,fu) local a=R()*TAU;local s=pega{-1,1};local n=fu and 4 or 3;for j=0,23+(fu and 10 or 0) do if not viva(x,i) then return end;for b=0,n-1 do J.bala(x,x.p,fa(a+b*TAU/n)*4.3,.24) end;a+=.21*s;x.sq=1.1;if j%3==0 then J.som("tiro",-14,1.1) end;espera(.095) end end
function B.chuva(x,i,fu) for j=0,7+(fu and 5 or 0) do if not viva(x,i) then return end;local g=J.G[1];J.morteiro(x,J.prende(j%2==0 and g.p+g.v*.3 or V(rr(-J.X,J.X),rr(-J.Z,J.Z)),.5),1.1,.95,(fu and j%3==0) and 4 or 0);x.sq=1.15;J.som("tiro",-9,.5);espera(.17) end;espera(.8) end
function B.pisao(x,i,fu) for _=0,1+(fu and 1 or 0) do if not viva(x,i) then return end;local q=J.prende(J.G[1].p,x.r);J.avisa(x,{c=true,p=q,r=x.r+.85},.8,function(a) J.bate_zona(a,x.c,x.nm);J.anel(x,10+J.cap+(fu and 4 or 0),4,R(),.24);J.som("boom",-2,.8);J.treme(.8) end);J.salta(x,q,.8,4.2);J.som("dash",0,.5);espera(1.05) end end
function B.corrida(x,i,fu) for _=0,1+(fu and 1 or 0) do if not viva(x,i) then return end;local f=olha(x);x.dir=f;local l=math.max(.5,J.ate_parede(x.p,f)-x.r);J.avisa(x,{c=false,p=x.p,d=f,l=l+x.r,w=x.r*.95},.55,nada);J.som("aviso",-5,.7);espera(.55);if not viva(x,i) then return end;J.salta(x,x.p+f*l,.12+l*.045,.15);J.som("dash",2,.6);espera(.2+l*.045);J.treme(.6);if viva(x,i) and fu then J.anel(x,8,4.2,R()) end;espera(.2) end end
function B.invoca(x,i,fu) J.som("cura",-3,.5);x.sq=1.4;for _=1,2+(fu and 1 or 0)+(J.cap>3 and 1 or 0) do local q=J.lugar(.5);if q and #J.mon<5 then J.nasce(pega{"pulga","pepino","balao","ratocorda","sabonete"},q,.6) end end;espera(.6) end
function B.puxa(x,i,fu) J.som("dash",2,.35);local t=0;while t<1.7 do if not viva(x,i) then return end;local a=J.tt;espera(0);local d=J.tt-a;t+=d;for _,g in J.G do local w=x.p-g.p;if w.Magnitude>x.r then g.emp+=w.Unit*d*(fu and 24 or 19) end end;if R()<.5 then J.puxo(x.p,x.c) end;x.sq=1+.1*math.sin(J.tt*30) end;if viva(x,i) then x.sq=1.4;J.anel(x,14+(fu and 4 or 0),5,R(),.25);J.som("boom",-4,1);J.treme(.5) end end
function B.paredao(x,i,fu) local s=sg(J.G[1].p.X+.01);for j=0,1+(fu and 1 or 0) do if not viva(x,i) then return end;J.avisa(x,{c=false,p=V(s*J.X*.5,-J.Z),d=V(0,1),l=2*J.Z,w=J.X*.47},j==0 and 1.05 or .85,function(a) J.bate_zona(a,x.c,x.nm);J.som("boom",-2,.7);J.treme(.7) end);s=-s;espera(j==0 and 1.1 or .95) end end
function B.teleporte(x,i,fu) for _=0,1+(fu and 1 or 0) do if not viva(x,i) then return end;local q=J.prende(J.G[1].p+fa(R()*TAU)*1.6,x.r+.1);J.avisa(x,{c=true,p=q,r=x.r+.7},.75,function(a) J.puf(x.p,x.c,26,5);x.p=a.p;J.bate_zona(a,x.c,x.nm);J.anel(x,9+(fu and 4 or 0),4.4,R(),.24);J.som("boom",-4,1.1) end);J.som("cura",-4,.45);espera(1.05) end end
function J.boss_vive(x)
	local i=J.id;espera(1.9)
	while i==J.id and x.hp>0 and J.fase~="fim" do
		if x.tonto>0 then espera(.2);continue end
		if x.hp<x.mx*.5 and not x.fu then x.fu=true;J.fala(x.p,"FÚRIA!",cor("#ff4a5a"),1.8);J.som("chefe",-2,1.3);x.sq=1.4;J.treme(.6) end
		local L={};for _,k in x.g do if k~=x.ug then table.insert(L,k) end end;local k=pega(L);x.ug=k;x.ocup=true;x.sq=1.2;B[k](x,i,x.fu)
		if i~=J.id or x.hp<=0 then return end;x.ocup=false;espera(x.fu and .55 or 1)
	end
end
J.CHEFE=B;J.MONS=M
end
