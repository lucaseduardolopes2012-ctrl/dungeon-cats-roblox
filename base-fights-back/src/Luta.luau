--!nonstrict
-- Regras da luta. Só tabelas e números: roda igual no servidor do Roblox e nos testes.
-- Medidas em metros; o gigante tem ~11,5 m. Postos: 1 pernas, 2 punho, 3 escudo, 4 cabeça.
local M={}
M.RAIO=30;M.POSTOS={"pernas","punho","escudo","cabeca"}
M.PERTO=11.6 -- distância de luta entre os dois centros
local ATQ={ -- aviso (s), cor do aviso, dano
	martelo={av=1.65,cor="vermelho",dano=34,raio=7.2},investida={av=1.45,cor="amarelo",dano=30},cracas={av=1.35,cor="azul",dano=10},facho={av=1.9,cor="roxo",dano=16},belisca={av=.85,cor="vermelho",dano=13,raio=5},
}
M.ATQ=ATQ
local function lim(x,a,b) return x<a and a or x>b and b or x end
local function num(x) return type(x)=="number" and x==x and x>-1e6 and x<1e6 end
local function giro(a) a=(a+math.pi)%(2*math.pi);return a-math.pi end
local function sorte(L) L.sem=(L.sem*16807)%2147483647;return L.sem/2147483647 end
local function ev(L,n,a,b,c) table.insert(L.ev,{n,a or 0,b or 0,c or 0}) end
function M.novo(sem,noite,pecas)
	noite=noite or 1;pecas=pecas or {};local k=noite-1;local vp=1550*(1+.20*k)
	local L={t=0,fase="intro",ft=0,noite=noite,sem=(math.floor(sem or 1)%2147483646)+1,ev={},voto={},pecas=pecas,
		g={x=0,z=-10.5,a=0,vx=0,vz=0,hp=255,hpm=255,est="livre",et=0,dur=0,dx=0,dz=0,fol=100,esc=100,escT=9,def=false,defT=0,fogo=0,fogoC=0,rugC=0,empC=0,esqC=0,soco="",st=0,carga=-1,forca=0,bateu=false,voa=0,contra=0,eq=0,junta=0},
		c={x=0,z=7.5,a=math.pi,hp=vp,hpm=vp,atq="",at=0,fz="",es=3.2,ax=0,az=0,exp=0,tonto=0,f2=false,ult="",n=0,lento=0},
		p={{},{},{},{}},ger={mx=0,mz=0}}
	for i=1,4 do L.p[i]={bot=true,esp=.5,junto=false,plano="",hab=.62} end
	return L
end
function M.ocupa(L,i,gente,hab) L.p[i].bot=not gente;L.p[i].hab=hab or .62;L.p[i].plano="";if i==1 then L.ger.mx=0;L.ger.mz=0 elseif i==2 then L.g.carga=-1 elseif i==3 then L.g.def=false end end
local function livre(g) return g.est=="livre" end
local function estado(g,e,d) g.est=e;g.et=0;g.dur=d;g.def=false;g.carga=-1;if e~="esquiva" then g.soco="" end end
local function equipe(L,q) local g=L.g;local a=g.eq;g.eq=lim(g.eq+q,0,100);if a<100 and g.eq>=100 then ev(L,"cheia") end end
local function longe(L) local g,c=L.g,L.c;return math.sqrt((g.x-c.x)^2+(g.z-c.z)^2) end
local function fere(L,d,tipo) -- dano no chefe
	local c=L.c;if L.fase~="luta" then return end
	if c.exp>0 or c.tonto>0 then d=d*1.5 end
	c.hp=math.max(0,c.hp-d);ev(L,"dano",math.floor(d+.5),tipo or "soco",(c.exp>0 or c.tonto>0) and 1 or 0)
	if not c.f2 and c.hp<c.hpm*.5 and c.hp>0 then c.f2=true;c.atq="";c.fz="";c.es=1.9;c.exp=0;ev(L,"fase2") end
	if c.hp<=0 then L.fase="vitoria";L.ft=0;c.atq="";c.fz="";L.g.soco="";L.g.def=false;L.g.fogo=0;ev(L,"venceu") end
end
local function tonteia(L,d) local c=L.c;if L.t<(c.firme or 0) then d=d*.45 end;c.firme=L.t+d+4.5;c.atq="";c.fz="";c.at=0;c.tonto=d;c.es=d+.7;ev(L,"tonto",d) end
local function leva(L,d,tipo) -- dano no gigante; devolve se acertou
	local g=L.g;if L.fase~="luta" then return false end
	if g.est=="esquiva" and g.et<.46 then ev(L,"desviou");equipe(L,9);g.voa=1.1;return false end
	if g.est=="queda" or g.est=="casa" then return false end
	if g.def and tipo~="facho" then
		if g.defT<.32 then ev(L,"aparou");equipe(L,16);g.contra=2.2;if tipo~="craca" then tonteia(L,1.7) end;return false end
		g.esc=g.esc-d*1.25;d=d*.18;ev(L,"defendeu",math.floor(d+.5));equipe(L,3);if g.esc<=0 then g.esc=0;g.escT=0;estado(g,"tropeca",1.1);ev(L,"quebrou") end
		g.hp=math.max(0,g.hp-d)
	else
		local pulo=g.est=="esquiva";g.hp=math.max(0,g.hp-d);ev(L,"levou",math.floor(d+.5),tipo)
		if pulo then estado(g,"queda",1.45);ev(L,"cara") elseif d>=15 then estado(g,"tropeca",.75) end
	end
	if g.hp<=0 then L.fase="derrota";L.ft=0;estado(g,"cai",9);L.c.atq="";L.c.fz="";ev(L,"perdeu") end
	return true
end
-- ---------------------------------------------------------------- comandos dos jogadores
function M.entrada(L,i,ac,a,b)
	if type(L)~="table" or (i~=1 and i~=2 and i~=3 and i~=4) or type(ac)~="string" then return false end
	local g=L.g;if L.fase~="luta" and L.fase~="intro" then return false end
	if i==1 and ac=="anda" then if not num(a) or not num(b) then return false end;local m=math.sqrt(a*a+b*b);if m>1 then a=a/m;b=b/m end;L.ger.mx=a;L.ger.mz=b;return true end
	if L.fase~="luta" then return false end
	if ac=="junta" then if g.eq>=100 and livre(g) then if g.junta<=0 then g.junta=2.5;ev(L,"chama",i);for k=1,4 do L.p[k].junto=false;if L.p[k].bot then L.p[k].esp=.25+sorte(L)*.7;L.p[k].plano="junta" end end end;L.p[i].junto=true;return true end;return false end
	if i==1 and ac=="A" then
		if not livre(g) or g.esqC>0 then return false end
		local x,z=L.ger.mx,L.ger.mz;if x*x+z*z<.04 then x,z=0,-1 end;local m=math.sqrt(x*x+z*z);g.dx=x/m;g.dz=z/m;estado(g,"esquiva",.62);g.esqC=1.5;ev(L,"esquiva");return true
	elseif i==2 then
		if ac=="A" then if (livre(g) or g.est=="esquiva") and g.soco=="" and g.carga<0 then g.carga=0;return true end;return false end
		if ac=="a" then
			if g.carga<0 then return false end;local k=g.carga;g.carga=-1;if not (livre(g) or g.est=="esquiva") or g.soco~="" then return false end
			local forte=k>=.32;local custo=forte and 27 or 9;if g.fol<custo then ev(L,"semfolego");return false end
			g.fol=g.fol-custo;g.soco=forte and "forte" or "rapido";g.forca=forte and lim((k-.32)/.75,0,1) or 0;g.st=0;g.bateu=false
			if g.def then g.soco="toc";ev(L,"toc") end;if g.est=="esquiva" or g.voa>0 and forte then g.soco=forte and "voadora" or g.soco;g.voa=0 end;ev(L,"soco",g.soco);return true
		end
	elseif i==3 then
		if ac=="A" then if not livre(g) or g.esc<8 then return false end;if not g.def then g.def=true;g.defT=0;ev(L,"ergue") end;return true end
		if ac=="a" then g.def=false;return true end
		if ac=="B" then if not livre(g) or g.empC>0 then return false end;g.empC=5;ev(L,"empurra");if longe(L)<M.PERTO+2.6 then local c=L.c;local d=longe(L);local px,pz=(c.x-g.x)/d,(c.z-g.z)/d;c.x=c.x+px*2.4;c.z=c.z+pz*2.4;fere(L,9,"empurrao");equipe(L,4);if c.atq=="belisca" then tonteia(L,.9) end end;return true end
	elseif i==4 then
		if ac=="A" then if not (livre(g) or g.est=="esquiva") or g.fogoC>0 then return false end;g.fogo=1.7;g.fogoC=6.5;ev(L,"fogo");return true end
		if ac=="B" then if not livre(g) or g.rugC>0 then return false end;g.rugC=12;L.c.lento=3;equipe(L,8);ev(L,"ruge");return true end
	end
	return false
end
function M.votar(L,quem,n) if L.fase=="vitoria" and (n==1 or n==2 or n==3) and type(quem)=="string" then L.voto[quem]=n;return true end;return false end
function M.escolhida(L) local q={0,0,0};for _,n in L.voto do q[n]=q[n]+1 end;local m=1;for i=2,3 do if q[i]>q[m] then m=i end end;if q[1]+q[2]+q[3]==0 then m=1+math.floor(sorte(L)*2.99) end;return ({"garra","casco","lampada"})[m] end
-- ---------------------------------------------------------------- ajudantes dos postos vazios
local function robo(L,i,dt)
	local p=L.p[i];local g,c=L.g,L.c;p.esp=p.esp-dt;local d=longe(L)
	if p.plano=="junta" then if p.esp<=0 then p.plano="";M.entrada(L,i,"junta");p.esp=.4 end;return end
	if g.eq>=100 and g.junta<=0 and L.t%4<dt then local gente=false;for k=1,4 do if not L.p[k].bot then gente=true end end;if not gente then M.entrada(L,i,"junta") end end
	if c.atq~="" and p.viu~=c.n then p.viu=c.n;p.age=sorte(L)<p.hab;p.quando=(1-p.hab)*.25+sorte(L)*.22 end
	local av=c.atq~="" and ATQ[c.atq].av or 1;local falta=c.fz=="aviso" and av-c.at or 0
	if i==1 then
		local mx,mz=0,0;if d>M.PERTO+.6 then mz=1 elseif d<M.PERTO-1.6 then mz=-.7 end
		if c.atq=="martelo" or c.atq=="belisca" then if p.age and c.fz=="aviso" and falta<.28 then L.ger.mx=sorte(L)<.5 and 1 or -1;L.ger.mz=-.2;M.entrada(L,1,"A");p.age=false;return end end
		if c.tonto>0 or c.exp>0 then mx=0 elseif p.esp<=0 then p.lado=(sorte(L)-.5)*1.2;p.esp=1+sorte(L)*1.5 end;L.ger.mx=c.exp>0 and 0 or (p.lado or 0);L.ger.mz=mz
	elseif i==2 then
		local alvo=d<M.PERTO+1.9
		if g.carga>=0 then if g.carga>=(p.segura or 0) then M.entrada(L,2,"a");p.esp=.22+sorte(L)*(1.05-p.hab) end;return end
		if c.atq=="investida" then if p.age and (c.fz=="aviso" and falta<.30 or c.fz=="corre") then p.segura=0;M.entrada(L,2,"A") end;return end
		if p.esp<=0 and alvo and g.fol>38 then p.segura=(c.tonto>.9 or c.exp>.9) and .75 or 0;M.entrada(L,2,"A") end
	elseif i==3 then
		if g.def then local ameaca=c.atq=="cracas" or (c.atq=="investida" or c.atq=="martelo") and p.age;if not ameaca then M.entrada(L,3,"a") end;return end
		if c.atq=="cracas" and p.age and (c.fz=="solta" or falta<.2+p.quando) then M.entrada(L,3,"A")
		elseif c.atq=="belisca" and p.age and falta<.3 then M.entrada(L,3,"B") elseif (c.tonto>0 or c.exp>0) and p.esp<=0 then p.esp=3;M.entrada(L,3,"B") end
	else
		if c.atq=="facho" and p.age and falta<av*.7 then M.entrada(L,4,"A") elseif p.esp<=0 and d<M.PERTO+2 then p.esp=1.5+sorte(L)*3;if not c.f2 or c.tonto>0 or c.exp>0 then M.entrada(L,4,"A") end;if sorte(L)<.4 then M.entrada(L,4,"B") end end
	end
end
-- ---------------------------------------------------------------- chefe
local function escolhe(L)
	local c=L.c;local d=longe(L);local W={{"martelo",3},{"investida",2.4},{"cracas",2.2}};if c.f2 then table.insert(W,{"facho",2}) end;if d<M.PERTO-.6 then table.insert(W,{"belisca",1.6}) end
	if c.n<3 then return ({"martelo","investida","cracas"})[c.n+1] end -- as três primeiras ensinam
	local s=0;for _,w in W do if w[1]==c.ult then w[2]=w[2]*.25 end;s=s+w[2] end;local r=sorte(L)*s;for _,w in W do r=r-w[2];if r<=0 then return w[1] end end;return "martelo"
end
local function chefe(L,dt)
	local g,c=L.g,L.c;local k=L.noite-1;local d=math.max(longe(L),.01);local ux,uz=(g.x-c.x)/d,(g.z-c.z)/d;local rapido=(1+.10*k)*(c.f2 and 1.16 or 1)
	c.exp=math.max(0,c.exp-dt);c.lento=math.max(0,c.lento-dt)
	if c.tonto>0 then c.tonto=math.max(0,c.tonto-dt);return end
	if c.atq=="" then
		c.a=c.a+lim(giro(math.atan2(ux,uz)-c.a),-1.5*dt,1.5*dt);if c.exp<=0 then local v=d>M.PERTO+.4 and 4.4 or d<M.PERTO-2.4 and -2.6 or 0;c.x=c.x+ux*v*dt;c.z=c.z+uz*v*dt end
		c.es=c.es-dt;if c.es<=0 and c.exp<=0 and (d<20) then c.atq=escolhe(L);c.ult=c.atq;c.n=c.n+1;c.at=0;c.fz="aviso";c.ax=g.x;c.az=g.z;c.tiros=0;ev(L,"aviso",c.atq,ATQ[c.atq].cor) end
		return
	end
	local q=ATQ[c.atq];local vel=c.fz=="aviso" and (c.lento>0 and .62 or 1)*(1+.055*k) or 1;c.at=c.at+dt*vel;local dano=q.dano*(1+.17*k)
	local function fim(e) c.atq="";c.fz="";c.at=0;c.es=(e or 1.5)/rapido end
	if c.fz=="aviso" then
		if c.atq~="investida" or c.at<q.av*.8 then c.a=c.a+lim(giro(math.atan2(ux,uz)-c.a),-2.2*dt,2.2*dt) end
		if c.at<q.av*.55 then c.ax=g.x;c.az=g.z end
		if c.atq=="facho" and g.fogo>0 and d<M.PERTO+3.2 then ev(L,"apagou");equipe(L,14);tonteia(L,2.4);return end
		if c.at<q.av then return end;c.at=0
		if c.atq=="martelo" or c.atq=="belisca" then
			local dd=math.sqrt((g.x-c.ax)^2+(g.z-c.az)^2);ev(L,c.atq=="martelo" and "martelou" or "beliscou",c.ax,c.az)
			local ok=dd<q.raio*.62 and leva(L,dano,c.atq);if L.fase~="luta" then return end;if c.tonto>0 then return end
			local era=c.atq;fim(1.35);if not ok and era=="martelo" then c.exp=2.4;c.es=2.9;ev(L,"preso") end
		elseif c.atq=="investida" then c.fz="corre";c.vx=math.sin(c.a);c.vz=math.cos(c.a);ev(L,"correu")
		elseif c.atq=="cracas" then c.fz="solta";ev(L,"solta")
		else ev(L,"brilhou");if leva(L,dano,"facho") then g.cego=2.6 end;if L.fase=="luta" then fim(1.4) end end
	elseif c.fz=="corre" then
		c.x=c.x+c.vx*17*dt;c.z=c.z+c.vz*17*dt;local dd=longe(L)
		if dd<9 then local px,pz=c.vx,c.vz;local ok=leva(L,dano,"investida");if L.fase~="luta" then return end;if ok then g.x=g.x+px*3;g.z=g.z+pz*3 end;if c.tonto<=0 then fim(1.5) end
		elseif c.at>1.15 or c.x^2+c.z^2>(M.RAIO-3)^2 then c.exp=1.5;fim(2.1);ev(L,"passou") end
	elseif c.fz=="solta" then
		local n=c.f2 and 7 or 5;if c.at>(c.tiros+1)*.38 then c.tiros=c.tiros+1;ev(L,"craca",g.x,g.z);if leva(L,dano,"craca") and L.fase~="luta" then return end end;if c.tiros>=n then fim(1.3) end
	end
end
-- ---------------------------------------------------------------- um passo do tempo
function M.passo(L,dt)
	dt=lim(num(dt) and dt or 0,0,.1);L.t=L.t+dt;L.ft=L.ft+dt;local g,c=L.g,L.c
	if L.fase=="intro" then if L.ft>=4.2 then L.fase="luta";L.ft=0;ev(L,"valendo") end;return L end
	if L.fase~="luta" then g.et=g.et+dt;return L end
	for i=1,4 do if L.p[i].bot then robo(L,i,dt) end end
	for _,k in {"fogoC","rugC","empC","esqC","voa","contra"} do g[k]=math.max(0,g[k]-dt) end;g.cego=math.max(0,(g.cego or 0)-dt)
	-- pernas
	local d=math.max(longe(L),.01);local fx,fz=(c.x-g.x)/d,(c.z-g.z)/d;local lx,lz=-fz,fx;g.et=g.et+dt
	if g.est=="livre" then local v=(g.def and 3 or g.carga>=0 and 3.6 or 6)*(g.soco~="" and .35 or 1);local x=(fx*L.ger.mz+lx*L.ger.mx)*v;local z=(fz*L.ger.mz+lz*L.ger.mx)*v;g.vx=g.vx+(x-g.vx)*math.min(1,dt*7);g.vz=g.vz+(z-g.vz)*math.min(1,dt*7)
	elseif g.est=="esquiva" then local v=15*(1-g.et/g.dur*.75);g.vx=(fx*g.dz+lx*g.dx)*v;g.vz=(fz*g.dz+lz*g.dx)*v
	else g.vx=g.vx*(1-math.min(1,dt*6));g.vz=g.vz*(1-math.min(1,dt*6)) end
	g.x=g.x+g.vx*dt;g.z=g.z+g.vz*dt;g.a=g.a+giro(math.atan2(fx,fz)-g.a)*math.min(1,dt*6)
	if g.est~="livre" and g.et>=g.dur then local e=g.est;g.est="livre";g.et=0;if e=="casa" then ev(L,"casacaiu");fere(L,115,"casa");if L.fase=="luta" then tonteia(L,2.2) end end end
	if L.fase~="luta" then return L end
	-- punho
	if g.carga>=0 then g.carga=math.min(g.carga+dt,1.4);if not (livre(g) or g.est=="esquiva") then g.carga=-1 end end
	g.fol=lim(g.fol+dt*(g.soco=="" and g.carga<0 and 24 or 8),0,100)
	if g.soco~="" then
		g.st=g.st+dt;local T=g.soco=="rapido" and {.17,.42} or g.soco=="toc" and {.17,.6} or g.soco=="voadora" and {.26,.75} or {.27,.80}
		if not g.bateu and g.st>=T[1] then g.bateu=true
			if g.soco~="toc" then local alc=M.PERTO+(g.soco=="rapido" and 2 or g.soco=="voadora" and 4.6 or 2.7)
				if longe(L)<=alc then
					local b=g.soco=="rapido" and 10 or g.soco=="voadora" and 34 or 20+18*g.forca;local tp=g.soco;if L.pecas.garra then b=b*1.3 end;if g.fogo>0 then b=b*1.55;tp="fogo";equipe(L,5) end;if g.contra>0 then b=b*1.4;tp="contra";g.contra=0;equipe(L,5) end
					equipe(L,g.soco=="rapido" and 1.6 or 4)
					if c.atq=="investida" and (c.fz=="corre" or c.at>ATQ.investida.av*.66) then ev(L,"parou");equipe(L,15);tonteia(L,2.6) end;if g.soco=="voadora" then equipe(L,6);if c.tonto<=0 and c.exp<=0 then tonteia(L,1.2) end end
					fere(L,b,tp)
				else ev(L,"vento",g.soco);if g.soco~="rapido" then estado(g,"gira",1.15);ev(L,"girou") end end
			else ev(L,"tocou") end
		end
		if g.soco~="" and g.st>=T[2] then g.soco="" end
	end
	if L.fase~="luta" then return L end
	-- escudo e fogo
	if g.def then g.defT=g.defT+dt;g.esc=g.esc-dt*13;g.escT=0;if g.esc<=0 then g.esc=0;g.def=false;ev(L,"cansou") end else g.escT=g.escT+dt;if g.escT>.7 then g.esc=math.min(100*(L.pecas.casco and 1.4 or 1),g.esc+dt*20) end end
	if g.fogo>0 then g.fogo=math.max(0,g.fogo-dt);g.fq=(g.fq or 0)+dt;if g.fq>=.25 then g.fq=g.fq-.25;if longe(L)<M.PERTO+3.4 then fere(L,3.4*(L.pecas.lampada and 1.5 or 1),"chama") end end end
	if L.fase~="luta" then return L end
	-- golpe dos quatro
	if g.junta>0 then g.junta=g.junta-dt;local n=0;for i=1,4 do if L.p[i].junto then n=n+1 end end;if n==4 and livre(g) then g.junta=0;g.eq=0;g.soco="";estado(g,"casa",1.35);ev(L,"casa") elseif g.junta<=0 then g.junta=0;g.eq=60;ev(L,"falhou") end end
	chefe(L,dt)
	-- não atravessam um ao outro nem saem da arena
	local dd=math.max(longe(L),.01);if dd<8.6 and L.fase=="luta" then local e=(8.6-dd)/2;local px,pz=(g.x-c.x)/dd,(g.z-c.z)/dd;g.x=g.x+px*e;g.z=g.z+pz*e;c.x=c.x-px*e;c.z=c.z-pz*e end
	for _,o in {g,c} do local r=math.sqrt(o.x^2+o.z^2);if r>M.RAIO then o.x=o.x/r*M.RAIO;o.z=o.z/r*M.RAIO end end
	return L
end
function M.eventos(L) local e=L.ev;L.ev={};return e end
return M
