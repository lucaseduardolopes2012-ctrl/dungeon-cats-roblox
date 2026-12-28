-- "Fuja do Aspirador": até 4 gatos numa casa, um aspirador que cresce sem parar. Ele suga, o gato entala no bocal e os amigos puxam. Não tem fim: vale quanto tempo a turma aguenta.
return function(J)
local Da=J.Da;local V=Vector2.new;local V3=Vector3.new;local Z0=Vector2.zero;local U=J.u;local cor,un,fa,dif,rr,pega=U.cor,U.un,U.fa,U.dif,U.rr,U.pega;local A=J.am;local rnd=J.rnd;local PI=math.pi;local TAU=PI*2;local sin,cos,min,max=math.sin,math.cos,math.min,math.max;local W=Color3.new(1,1,1);local espera=J.espera
local F={on=false,t=0,nv=1};J.fug=F;Da.SALA.fuga={n="Fuga",c="#ff5a4a",i="perigo"}
local PASSO=25 -- segundos de cada nível
local AZ=cor("#bfe6ff")
function F.eh() local m=J.mapa["0,0"];return m~=nil and m.t=="fuga" end
function F.hora(t) t=math.floor(t);return string.format("%d:%02d",t//60,t%60) end
function F.novo() -- só quem comanda a turma
	J.zera();J.cap=2;J.mapa={["0,0"]={p=Z0,t="fuga",sem=rnd:NextInteger(1,2^30),limpa=false,vista=false,sabe=true,obs={},dir={}}};A.modo="novo";A.capitulo();J.chega() end
function F.comeca() F.on=true;F.dk=nil;F.t=0;F.nv=1;F.tm=3;F.tp=9;F.ta=0;F.pre=nil;J.nome_t=0;if not A.cli then J.cria_boss("aspirador",1) end end
function F.para() F.on=false end
function F.vel() return min(3.3,1.45+.17*F.nv) end
function F.sug(x) return x.puxa or (x.ocup and x.ug=="puxa") end
-- ---------- entalar e puxar
local function solta(g,txt) g.preso=nil;g.rev=0;g.inv=1.6;local x=J.boss;local d=x and un(g.p-x.p) or V(0,1);g.emp=d*9;J.puf(g.p,cor("#fff0b0"),20,5,.5);J.som("solta",-3,1.3);J.som("miau",-3,1.3);J.fala(g.p,txt,cor("#ffe08a"),1.3);J.vibra() end
function F.prende(g) if g.preso or g.fan or g.inv>0 or g.pul>0 then return end;g.preso=0;g.esc=0;g.rev=0;g.ap=true;g.v=Z0;g.emp=Z0;J.som("solta",-1,.5);J.som("miau",0,.75);J.treme(.5);J.vibra();J.fala(g.p,"ENTALOU!",cor("#ff7a6a"),1.4) end
function F.suga(x,d) local L=5+.25*F.nv;for _,g in J.G do local w=x.p-g.p;local l=w.Magnitude
	if g.fan or g.preso or l>L+x.r or l<.05 or math.abs(dif(x.dir,-w))>.66 then continue end
	if g.pul<=0 then g.emp+=w.Unit*d*(1-.5*min(1,(l-x.r)/L))*(25+1.4*F.nv) end;if l<x.r+.62 then F.prende(g) end end end
function F.passo_preso(g,d) -- preso no bocal: aperta sem parar para sair, ou um amigo chega perto e puxa
	local x=J.boss;g.cd=.3;g.inv=.3;if not x or x.tonto>0 then solta(g,"LIVRE!");return end
	g.preso+=d;local ap=g.at~=Z0;if ap and not g.ap then g.esc+=A.np()>1 and .10 or .125;J.som("ui",-9,1.2+g.esc);g.sq=.8 end;g.ap=ap
	local m=g.mv;if m.Magnitude>.3 then if g.um and m:Dot(g.um)<-.1 then g.esc+=.07 end;g.um=m end
	local aj=false;for _,a in A.vl do if not a.fan and not a.preso and (a.p-g.p).Magnitude<1.9 then aj=true end end
	if aj then g.esc+=d/1.0;F.ta-=d;if F.ta<=0 then F.ta=.5;J.falam(g.p,"PUXA!",cor("#8affb8"),1.1) end else g.esc=max(0,g.esc-d*.10) end
	g.rev=math.clamp(g.esc,0,1);local alvo=J.prende(x.p+x.dir*(x.r+.30),.3);g.v=(alvo-g.p)*6;g.p=g.p:Lerp(alvo,min(1,d*14));if x.dir.Magnitude>.5 then g.ua=-x.dir end;g.bote=0;g.pul=0
	if g.esc>=1 then solta(g,aj and "TE PUXARAM!" or "ESCAPOU!") elseif g.preso>5.5 then -- engolido
		g.preso=nil;g.rev=0;J.som("morre",0,.6);J.som("dano",0);J.treme(.9);J.vibra();J.fim_por="O Aspirador"
		J.vidas-=A.np()>1 and 99 or 3;J.vidas=max(0,J.vidas);J.dorT=1;if J.vidas<=0 then A.caiu(g) else solta(g,"CUSPIU!");g.inv=2.4 end end end
-- ---------- engasgar: bater nele enche a barriga
local function moedas(p,n) for i=1,n do J.poe_item(i==1 and "peixe" or "moeda",p+fa(i*TAU/n)*rr(1.2,2)) end end
function F.engasga(x) x.mx*=1.22;x.hp=x.mx;x.tonto=3.4;x.sq=1.5;J.falam(x.p,"ENGASGOU!",cor("#ffe08a"),1.9);J.somm("boom",-1,.8);J.tremem(.9);J.pufm(x.p,cor("#d8c8b0"),40,7,.8);A.ev_d("fe",{x.p});moedas(x.p,5) end
F.moedas=moedas
-- ---------- cabeça do aspirador (só no aparelho de quem comanda)
local B=J.CHEFE;local function viva(x,i) return i==J.id and x.hp>0 and #J.G>0 and x.tonto<=0 and J.fase=="jogo" end
local function passa(f) local a=J.tt;espera(0);return J.tt-a end
local GO={}
function GO.suga(x,i,n) for _=1,n>=6 and 2 or 1 do if not viva(x,i) then return end;x.dir=un(J.vit(x).p-x.p);if x.dir.Magnitude<.5 then x.dir=V(0,1) end;local L=5+.25*n;J.avisa(x,{c=false,p=x.p,d=x.dir,l=L,w=1.0},.80,function() end);J.somm("dash",2,.35);local t=0;while t<.85 do if not viva(x,i) then return end;t+=passa();x.sq=1+.08*sin(J.tt*34) end
	x.ug="puxa";t=0;local D=min(3.6,2.1+.16*n);while t<D and viva(x,i) do local d=passa();t+=d;local a=dif(x.dir,J.vit(x).p-x.p);x.dir=U.gira(x.dir,math.clamp(a,-1,1)*min(2.2,.75+.12*n)*d);x.p=J.prende(x.p+x.dir*F.vel()*.55*d,x.r);J.sorve(x,d);x.sq=1+.06*sin(J.tt*40);if math.floor(t*4)~=math.floor((t-d)*4) then J.somm("dash",-9,.45) end end;x.ug="suga";espera(.35) end end
function GO.corrida(x,i,n) B.corrida(x,i,n>=5) end
function GO.mangueira(x,i,n) B.mangueira(x,i,n>=7) end
function GO.cospe(x,i,n) B.roupa_suja(x,i,n>=6) end
function GO.filhos(x,i,n) J.somm("cura",-3,.5);x.sq=1.4;for _=1,min(3,1+n//3) do local q=#J.mon<5 and J.lugar(.5);if q then J.nasce(pega{"robozinho","pulga","sabonete"},q,.55) end end;espera(.5) end
function F.vive(x) local i=J.id;espera(3.0);local ult="corrida";local n0=0
	while i==J.id and x.hp>0 and J.fase~="fim" do if x.tonto>0 or J.fase~="jogo" then espera(.2);continue end
		local n=F.nv;local L={"suga","suga","corrida"};if n>=2 then table.insert(L,"cospe") end;if n>=3 then table.insert(L,"mangueira");table.insert(L,"filhos") end;local K={};for _,k in L do if k~=ult then table.insert(K,k) end end;local k=n0==0 and "suga" or pega(K);n0+=1;ult=k
		local T={};for _,g in J.todos() do if not g.fan and not g.preso then table.insert(T,g) end end;x.vit=#T>0 and pega(T) or nil;x.ug=k;x.ocup=true;GO[k](x,i,n);if i~=J.id or x.hp<=0 then return end;x.ocup=false;espera(max(.7,1.9-.12*n)) end end
-- ---------- a cada quadro, em todos os aparelhos
function F.sobe() J.carimba("Nível "..F.nv.."!");J.som("chefe",-4,1.2);local x=J.boss;if x then J.puf(x.p,x.c,26,6,.6);J.onda(x.p,3,x.c) end
	local q=J.lugar(.5);if q then J.poe_item("ped",q,J.sorteia_ad()) end end
function F.passo(d) local x=J.boss;if not x or J.entr then return end
	if not J.sv.tf then local k=F.t<1 and 0 or F.t<8 and 1 or F.t<16 and 2 or 3;if k~=F.dk then F.dk=k;local tx=k==1 and "Ele suga quem fica na frente do bocal. Corra para os lados!" or k==2 and "Bata nele! Quando a barra zerar, ele engasga e solta moedas." or k==3 and (A.np()>1 and "Um amigo entalou? Chegue bem perto para puxar ele." or "Se entalar, aperte o ataque sem parar para sair!");if tx then J.tut.dica(tx,6) end;if k==3 then J.sv.tf=true;J.salva() end end end
	F.t+=d;local n=1+F.t//PASSO;if n~=F.nv then local s=n>F.nv;F.nv=n;if s then F.sobe() end end
	if not x.e0 then x.e0=x.b.e;x.h0=x.b.h;x.r0=x.r;x.rs0=x.b.rs;x.cr=1 end;local al=min(1.85,1+.11*(F.nv-1));if math.abs(al-x.cr)>.004 then x.cr+=(al-x.cr)*min(1,d*2.5);x.b.e=x.e0*x.cr;x.e=x.b.e;x.b.h=x.h0*x.cr;x.r=x.r0*x.cr;if x.rs0 then x.b.rs=x.rs0*x.cr end end
	if A.dono then F.tz=(F.tz or 0)-d;if F.tz<=0 then F.tz=1;A.ev_d("fg",{F.t}) end;for _,o in table.clone(J.obs) do if not o.fixo and x.y<1 and (o.p-x.p).Magnitude<x.r+o.r*.45 then J.quebra(o) end end end
	F.tm-=d;if F.tm<=0 then F.tm=3.2;local n_=0;for _,q in J.itens do if q.k=="moeda" then n_+=1 end end;local q=n_<7 and J.lugar(.4);if q then J.poe_item("moeda",q) end end
	F.tp-=d;if F.tp<=0 then F.tp=15;local n_=0;for _,q in J.itens do if q.k=="peixe" then n_+=1 end end;local q=n_<2 and J.lugar(.4);if q then J.poe_item("peixe",q) end end end
function F.recebe(t) if type(t)~="number" then return end;if math.abs(t-F.t)>.6 then local n=1+t//PASSO;F.t=t;if n>F.nv+1 or n<F.nv then F.nv=n end end end
function F.desenha(tt) local x=J.boss;local br=J.brilha
	if x and F.sug(x) then local L=5+.25*F.nv;local a=math.atan2(x.dir.Y,x.dir.X);for j=0,21 do local u=1-(tt*1.35+j*.137)%1;local w=(((j*7)%11)/11-.5)*1.15;local f=fa(a+w*(.35+.65*u));local p=x.p+f*(x.r*.7+L*u);br(V3(p.X,.2+.55*(1-u)+.12*((j*5)%4),p.Y),.16+.16*(1-u),j%3==0 and W or AZ,.95*min(1,(1-u)*5)) end;br(V3(x.p.X+x.dir.X*x.r,.7,x.p.Y+x.dir.Y*x.r),2.2+.3*sin(tt*30),AZ,.4) end
	for _,g in J.todos() do if g.preso then for j=0,math.floor((g.rev or 0)*22)-1 do local q=j*TAU/22-PI*.5;br(V3(g.p.X+cos(q)*1.0,.10,g.p.Y+sin(q)*1.0),.32,cor("#8affb8"),.95) end;for j=0,2 do local q=tt*9+j*2.1;br(V3(g.p.X+cos(q)*.5,1.5+.1*sin(tt*12+j),g.p.Y+sin(q)*.3),.34,cor("#ff7a6a"),1,9,(tt*200+j*40)%360) end end end end
-- ---------- fim: prêmio pelo tempo
function F.fim() local s=J.sv;local t=math.floor(F.t);local cx=t>=240 and "cx_ouro" or t>=130 and "cx_boa" or t>=50 and "cx_simples" or nil;local m=3+t//5;s.cofre+=m;if cx then J.fil.ganha_caixa(cx) end;F.pre={t=t,m=m,cx=cx,nv=F.nv,novo=t>(s.fug or 0)};if F.pre.novo then s.fug=t end;J.salva() end
end
