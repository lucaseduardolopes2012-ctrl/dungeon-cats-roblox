-- a praça dos gatos: todo mundo do servidor anda aqui, com a própria roupa. Daqui se vai para a aventura, sozinho ou em turma.
return function(J)
local Da=J.Da;local V=Vector2.new;local V3=Vector3.new;local Z0=Vector2.zero;local S=J.C.S;local U=J.u;local cor=U.cor;local PI=math.pi;local rnd=Random.new();local A=J.am;local RE=J.MP
local COR_T={cor("#ff8ac0"),cor("#7ad8ff"),cor("#a8f07a")}
-- móveis: nome, x, z, giro, tamanho, raio de quem tromba (0 = dá para passar)
local MOV={{"s_fonte",0,-.9,0,1.35,1.35},{"s_lampiao",-3.1,-3.3,0,1.05,.35},{"s_lampiao",6.0,-3.1,0,1.05,.35},{"s_lampiao",-8.7,1.2,.4,1.05,.35},{"s_lampiao",8.7,1.2,-.4,1.05,.35},
	{"s_banco",-3.3,-.7,1.1,1,.6},{"s_banco",3.3,-.7,-1.1,1,.6},{"o_armario",-8.4,-3.9,.45,.95,.95},{"o_espelho",-6.4,-4.5,.2,1,.6},{"o_arranhador",8.3,-3.7,-.4,1.05,.75},{"o_novelo",6.5,-4.5,.3,.9,.7},{"o_ursinho",8.9,-1.8,-.9,.8,.5},
	{"s_flor",-1.7,-4.9,0,1,.4},{"s_flor",1.75,-4.9,.6,1,.4},{"o_vaso",-9,-1.4,.6,.9,.5}}
local PT={{k="roupas",p=V(-6.6,-2.5),r=.95,t="Roupas",c=cor("#d08aff")},{k="gatos",p=V(6.6,-2.5),r=.95,t="Gatos",c=cor("#ffb04a")},{k=1,p=V(-5.4,2.9),r=1.45,t="Turma 1",c=COR_T[1]},{k=2,p=V(0,3.5),r=1.6,t="Fuja do Aspirador",c=cor("#ff5a4a")},{k=3,p=V(5.4,2.9),r=1.45,t="Turma 2",c=COR_T[2]},{k="caixas",p=V(3.6,-3.55),r=.85,t="Caixinhas",c=cor("#ff8ac0")}}
local rol={};local eu=0 -- quem está na praça, segundo o servidor
local function roupa_ok(r) local o={};if type(r)=="table" then for l,q in r do if Da.ROUPA[q] and Da.ROUPA[q].s==l then o[l]=q end end end;return o end
local function assina(g,r) local s=g;for _,l in {"cab","ros","pes","cos"} do s..="/"..(r[l] or "") end;return s end
local function meu() return J.sv.gato,J.sv.roupa[J.sv.gato] or {} end
function J.fundo()
	J.limpa();J.cap=1;J.ad={};J.ordAd={};J.bolha=0;J.mapa={};J.aqui="";J.sl={t="praca",dir={}};J.limpo=true
	local R=J.gera(77,1,"praca",{N=true});for _,q in MOV do table.insert(R.M,{q[1],V(q[2],q[3]),q[4],q[5]}) end
	J.monta(R);J.X=R.X;J.Z=R.Z;J.fase="praca";local P={v={},vl={},em=0,te=0,tp=0,ts=0,ta=0,obs={},rot={}};J.pr=P
	for _,q in MOV do if q[6]>0 then table.insert(P.obs,{p=V(q[2],q[3]),r=q[6]}) end end
	J.poe_porta("N","luta");local o=J.port[1];o.c=cor("#ffc04a");J.pinta(o,true)
	for i,q in PT do local z=q.r*2;q.i=J.chao_(q.p,z*1.35,"brilho",q.c,.05);q.i.ImageTransparency=.72;q.a=J.chao_(q.p,z*1.12,"fx_anel",q.c,.075);q.u=J.chao_(q.p,z*.92,type(q.k)=="number" and "runa" or "fx_anel",q.c,.06);q.u.ImageTransparency=.35;P.rot[i]={p=type(q.k)=="number" and q.p-V(0,q.r*.55) or q.p-V(0,.4),y=type(q.k)=="number" and .1 or 1.9,t=q.t,s="",c=q.c:Lerp(Color3.new(1,1,1),.45)} end
	P.av={p=V(0,-J.Z+.1),y=.75,t="Aventura",s="",c=cor("#ffe08a")};table.insert(P.rot,P.av);J.fil.praca(P)
	local bp=V(2.5,-4.6);local b=J.gato("bigode",.95);table.insert(J.obs,{b=b,p=bp,r=.75,cx=false,sq=1,i=-1,fixo=true})
	local k,ro=meu();P.as=assina(k,ro);table.insert(J.G,J.faz_gato(k,V(rnd:NextNumber(-2,2),1.5+rnd:NextNumber(0,.5)),ro));J.G[1].inv=0
	local ab=J.boneco("mon","aspirador",.42);if ab then local p=V(-2.15,2.75);P.ab=ab;P.abp=p;ab:pose(p,0,.35);table.insert(P.obs,{p=p,r=.5}) end
	RE:FireServer("praca",true,A.ficha())
end
local function larga(q) if q.b then q.b:some();q.b=nil end end
function J.sai_praca() local P=J.pr;if not P then return end;J.pr=nil;if P.ab then P.ab:some() end;for _,g in P.v do larga(g) end;J.fil.larga();RE:FireServer("praca",false) end
-- ---------- os outros
local function falta(P,f) return f and P.v[f.i]==nil end
function J.pr_recebe(q,a,b)
	if q=="prr" then rol={};for _,f in a do rol[f.i]=f end;eu=b;local P=J.pr;if P then for i,g in table.clone(P.v) do local f=rol[i];if not f or i==eu or assina(f.g,f.r or {})~=g.as then if not f then J.puf(g.p,g.c,14,4) end;larga(g);P.v[i]=nil;if f and i~=eu then rol[i].px=g.rp end elseif f then g.filh=f.f or {} end end end;return end
	if typeof(a)~="buffer" then return end;for o=0,buffer.len(a)-9,9 do local f=rol[buffer.readu8(a,o)];if f and f.i~=eu then
		f.px=V(buffer.readi16(a,o+1)/100,buffer.readi16(a,o+3)/100);f.pv=V(buffer.readi8(a,o+5)/15,buffer.readi8(a,o+6)/15);local e=buffer.readu8(a,o+7);local P=J.pr;local g=P and P.v[f.i]
		if g then g.rp=f.px;g.rv=f.pv;g.id=0;if g.em and e~=g.em then g.fst=.75;if g.b and J.G[1] and (g.p-J.G[1].p).Magnitude<5 then J.som("miau",-12,.9+.05*(f.i%6)) end end;g.em=e;g.livro=buffer.readu8(a,o+8)>0 end end end
end
local function outros(P,d)
	local g1=J.G[1];P.ts-=d;P.criou=false
	for i,f in rol do if i~=eu and f.px and not P.v[i] then local k=Da.GATOS[f.g] and f.g or "caramelo";local r=f.r or {};P.v[i]={i=i,k=k,ro=roupa_ok(r),filh=f.f or {},as=assina(f.g,r),nome=f.n,p=f.px,rp=f.px,rv=Z0,id=0,c=cor(Da.GATOS[k].c),longe=99};P.ts=0 end end
	if P.ts<=0 then P.ts=.5;local L={};for _,g in P.v do g.longe=(g.rp-g1.p).Magnitude;table.insert(L,g) end;table.sort(L,function(a,b) return a.longe<b.longe end);local mx=J.leve==0 and 10 or J.leve==1 and 7 or 5;for n,g in L do g.mostra=n<=mx end end
	P.vl={};for _,g in P.v do
		if g.mostra and not g.b and not P.criou then P.criou=true;local n=J.faz_gato(g.k,g.rp,g.ro);for k,v in n do if g[k]==nil or k=="p" or k=="v" then g[k]=v end end;g.am=true;J.puf(g.p,g.c,12,3) elseif not g.mostra and g.b then larga(g) end -- só os mais perto aparecem: não pesa no celular
		if g.b then g.id+=d;local al=J.prende(g.rp+g.rv*math.min(g.id,.2),.1);if (al-g.p).Magnitude>4 then g.p=al end;g.p=g.p:Lerp(al,1-math.exp(-d*12));g.v=g.v:Lerp(g.id<1 and g.rv or Z0,math.min(1,d*11));g.mv=g.rv.Magnitude>.5 and g.id<1 and g.rv.Unit or Z0;g.at=Z0;g.inv=0;table.insert(P.vl,g) end end
end
-- ---------- eu
local function emote() local P=J.pr;local g=J.G[1];if P.te>0 then return end;P.te=.8;P.em=(P.em+1)%200;g.fst=.75;J.som("miau",-5,1);J.puf(g.p,cor(Da.GATOS[g.k].c),8,3,.5) end
local function manda_pos(P,g) local b=buffer.create(9);buffer.writei16(b,1,math.floor(g.p.X*100));buffer.writei16(b,3,math.floor(g.p.Y*100));buffer.writei8(b,5,math.clamp(math.floor(g.v.X*15+.5),-127,127));buffer.writei8(b,6,math.clamp(math.floor(g.v.Y*15+.5),-127,127));buffer.writeu8(b,7,P.em);buffer.writeu8(b,8,J.tela~="" and 1 or 0);local s=buffer.tostring(b);P.tp-=1;if s~=P.ul or P.tp<=0 then P.ul=s;P.tp=8;RE:FireServer("pp",b) end end
function J.passo_praca(d)
	local P=J.pr;local g=J.G[1];if not g then return end
	local k,ro=meu();local as=assina(k,ro);if as~=P.as then P.as=as;local n=J.faz_gato(k,g.p,ro);n.ang=g.ang;n.inv=0;g.b:some();J.G[1]=n;g=n;A.diz_ficha() end
	P.te=math.max(0,P.te-d);local anda=J.fase=="praca" and J.tela=="" and not J.fil.rev
	if anda then J.manda();if g.at~=Z0 then emote() end else g.mv=Z0 end;g.at=Z0;g.car=0
	g.v=g.v:Lerp(U.lim(g.mv,1)*5.4,math.min(1,d*13));g.p+=g.v*d;if g.mv.Magnitude>.1 then g.ua=g.mv.Unit end
	for _,o in P.obs do local w=g.p-o.p;local m=o.r+.38;if w.Magnitude<m then g.p=o.p+(w.Magnitude>.01 and w.Unit or V(0,1))*m end end;g.p=J.prende(J.empurra(g.p,.38),.35)
	if P.ab then local w=g.p-P.abp;local a=math.atan2(w.X,w.Y);P.aa=U.lang(P.aa or .35,a,math.min(1,d*3));P.ab:pose(P.abp,.03*math.abs(math.sin(J.tt*3)),P.aa,nil,Vector3.new(1,1+.04*math.sin(J.tt*5),1)) end
	outros(P,d);P.ta-=d;if P.ta<=0 then P.ta=.13;manda_pos(P,g) end
	for i,q in PT do local dentro=(g.p-q.p).Magnitude<q.r;q.a.Rotation=J.tt*(dentro and 60 or 18)%360;q.u.Rotation=-J.tt*12%360;q.i.ImageTransparency=(dentro and .35 or .72)+.06*math.sin(J.tt*3+i) end
	-- letreiros
	P.rot[6].s=J.fil.caixas()>0 and "você tem "..J.fil.caixas().." para abrir" or "do Seu Bigode"
	for i=3,5 do local q=A.no_po(PT[i].k);local _,t=A.no_po(PT[i].k);P.rot[i].s=q and q.q.." de 4, sai em "..math.ceil(t) or PT[i].k==2 and (J.sv.fug and "recorde "..J.fug.hora(J.sv.fug) or "1 a 4 gatos") or "pise para juntar";P.rot[i].y=q and 2.9 or .1 end
	local po=J.sv.ponto;for i,q in PT do P.rot[i].some=P.em_==q.k end;P.av.s=po and "continuar, capítulo "..po.cap or J.tut.precisa() and "comece por aqui" or "sozinho"
	if J.fase~="praca" then return end
	-- pisou em quê?
	local em;for _,q in PT do if (g.p-q.p).Magnitude<q.r*(q.k==P.em_ and 1.1 or .92) then em=q.k end end
	if em~=P.em_ and anda then local ant=P.em_;P.em_=em
		if type(ant)=="number" then RE:FireServer("pisa",0) end
		if type(em)=="number" then RE:FireServer("pisa",em,A.ficha());J.som("ui",-3) elseif em then J.clica(em) end end
	local t=type(P.em_)=="number" and P.em_ or nil;local q=t and A.no_po(t);P.bot=anda and q~=nil and A.sou() and A.dentro();P.dica=anda and J.tut.precisa() and "Ande até o portal lá em cima para começar" or ""
	if t and anda then if q and A.dentro() then P.dica=q.q.." de 4 gatos. Sai em "..math.ceil(select(2,A.no_po(t))).."!"..(A.sou() and "" or " Fique no círculo.") elseif q and q.q>=4 then P.dica="Esta turma está cheia" elseif A.dentro() then P.dica="Você já está em outra turma. Saia dela no livro, em Amigos" end end
	if anda and g.p.Y<-J.Z+.75 and math.abs(g.p.X)<.95 and g.mv.Y<-.25 then J.clica(J.sv.ponto and "continua" or "comecar") end
end
end
