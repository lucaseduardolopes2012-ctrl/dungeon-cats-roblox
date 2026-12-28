-- jogo.gd traduzido: mapa, salas, gato, golpes, tiros, itens. Mesmos nomes e mesmos números do original.
return function(J)
local Da=J.Da;local V=Vector2.new;local Z0=Vector2.zero;local PI=math.pi;local TAU=PI*2;local rnd=Random.new();J.rnd=rnd
local function rr(a,b) return rnd:NextNumber(a,b) end
local function ri(a,b) return rnd:NextInteger(a,b) end
local function pega_(L) return L[ri(1,#L)] end
local function emb(L) for i=#L,2,-1 do local j=ri(1,i);L[i],L[j]=L[j],L[i] end;return L end
local function cor(h) return Color3.fromHex(h) end
local function fa(a) return V(math.cos(a),math.sin(a)) end
local function gira(v,a) local c,s=math.cos(a),math.sin(a);return V(v.X*c-v.Y*s,v.X*s+v.Y*c) end
local function un(v) local m=v.Magnitude;return m>1e-6 and v/m or Z0 end
local function dif(a,b) return math.atan2(a.X*b.Y-a.Y*b.X,a.X*b.X+a.Y*b.Y) end
local function lim(v,m) return v.Magnitude>m and v.Unit*m or v end
local function seg(p,a,b) local w=b-a;local l=w:Dot(w);if l<1e-9 then return a end;return a+w*math.clamp((p-a):Dot(w)/l,0,1) end
local function cop(L) return table.clone(L) end
local function tira(L,x) local i=table.find(L,x);if i then table.remove(L,i) end end
local function sg(x) return x>0 and 1 or x<0 and -1 or 0 end
J.u={rr=rr,ri=ri,pega=pega_,emb=emb,cor=cor,fa=fa,gira=gira,un=un,dif=dif,lim=lim,seg=seg,cop=cop,tira=tira,sg=sg}
local W=Color3.new(1,1,1)
-- ---------- estado
J.sv={cap=0,salas=0,gato="caramelo",som=true,vib=true,alb={},ini=false,ponto=nil,mortes=0,fim=0,pag=0,gatos={"caramelo","mistica","bolota","faisca","pelado","sombra"},cofre=20,tem={"ac_laco","ac_gravata"},roupa={}}
J.fase="livro";J.cap=1;J.salas=0;J.mortos=0;J.limpo=false;J.vidas=6;J.vmax=6;J.ad={};J.ordAd={};J.bolha=0;J.moedas=0;J.chaves=1;J.bombas=1;J.carga=3;J.X=6;J.Z=3.2;J.id=0
J.mapa={};J.aqui="0,0";J.sl={};J.fim_por="";J.tempo=0;J.tt=0;J.tr=0;J.escT=1
for _,k in {"G","mon","obs","itens","tir","bal","bom","avs","poc","num","raios","cortes","aju","ecos","mortos_","port"} do J[k]={} end
-- relógio próprio: "espera" para junto com o jogo quando o livro abre
local fila={};local rel=0
function J.espera(t) table.insert(fila,{t=rel+t,co=coroutine.running()});coroutine.yield() end
function J.anda_fila(d) rel+=d;local L={};for i=#fila,1,-1 do if fila[i].t<=rel then table.insert(L,1,table.remove(fila,i)) end end;for _,q in L do local ok,e=coroutine.resume(q.co);if not ok then J.erro(e) end end end
function J.vai(f,...) local co=coroutine.create(f);local ok,e=coroutine.resume(co,...);if not ok then J.erro(e) end end
local espera=J.espera
local function pl(k) local q=J.Q;return (q and q.ad or J.ad)[k] or 0 end;J.pl=pl -- J.Q = de quem é o golpe que está sendo desenhado (nil = meu)
local function som(n,v,p) if J.Q then v=(v or 0)-7 end;J.som(n,v,p) end
local am=setmetatable({},{__index=function(_,k) return J.am[k] end,__newindex=function(_,k,v) J.am[k]=v end})
function J.todos() if J.pr then local L=table.clone(J.G);for _,g in J.pr.vl do table.insert(L,g) end;return L end;if not am.on then return J.G end;local L=table.clone(J.G);for _,g in am.vl do table.insert(L,g) end;return L end
function J.perto(p) local m;for _,g in J.todos() do if not g.fan and (not m or (g.p-p).Magnitude<(m.p-p).Magnitude) then m=g end end;return m or J.G[1] end -- gato de pé mais perto
function J.vit(x) local v=x.vit;if v and not v.fan and table.find(J.todos(),v) then return v end;return J.perto(x.p) end
function J.sopro(x,d) for _,g in J.G do local q=g.p-x.p;if q.Magnitude<5.5 and math.abs(math.atan2(x.dir.X*q.Y-x.dir.Y*q.X,x.dir:Dot(q)))<.5 then g.emp+=x.dir*d*14 end end end
function J.varrida(p,r) am.ev_d("va",{p,r});for _,h in J.G do if (h.p-p).Magnitude<r+.4 then h.emp+=J.u.un(h.p-p)*9 end end end
function J.puxada(a,p,c) am.ev_d("pu",{a,p,c});for _,h in J.G do if h.pul<=0 and h.bote<=0 and not h.fan and J.na_zona(a,h.p,h.r) then h.emp+=J.u.lim(p-h.p,4)*5.2;J.fala(h.p,"PUXOU!",c,1.1);J.som("acerto",-4,.7) end end end
function J.sorve(x,d) if x.fug then J.fug.suga(x,d);return end;for _,g in J.G do local w=x.p-g.p;if w.Magnitude>x.r then g.emp+=w.Unit*d*(x.fu and 24 or 19) end end end
function J.explodem(p,r,d,c,fg,nome) if fg==nil then fg=true end;am.ev_d("ex",{p,r,c,fg,nome or "Uma explosão"});J.explode(p,r,d,c,fg,nome) end
function J.somm(n,v,p) am.ev_d("so",{n,v or 0,p or 1});J.som(n,v,p) end
function J.falam(p,s,c,z) am.ev_d("fa",{p,s,c,z or 1});J.fala(p,s,c,z) end
function J.raiom(o) am.ev_d("ra",{table.clone(o)});J.raio(o) end
function J.tremem(f) am.ev_d("tr",{f});J.treme(f) end
function J.pufm(p,c,n,v,t) if (n or 10)>3 then am.ev_d("pf",{p,c,n or 10,v or 4,t or .5}) end;J.puf(p,c,n,v,t) end
local DV={N=V(0,-1),S=V(0,1),W=V(-1,0),E=V(1,0)};local OP={N="S",S="N",W="E",E="W"};local LD={"N","S","W","E"};J.DV=DV;J.OP=OP
local ORD={"cachorro","aspirador","lavadora","agulha","banheira","trovao","porta","caixa"}
local TIT={"O Quintal","A Casa","O Porão","A Clínica","A Rua Alagada","O Sótão","As Oito Portas","O Último Degrau"}
function J.nome_cap() if J.tut.eh() then return "Com o Seu Bigode" end;return J.fug.eh() and "Aguente o máximo que der" or "Capítulo "..J.cap end
function J.titulo(c) if J.tut.eh() then return "Primeiros passos" end;if J.fug.eh() then return "Fuja do Aspirador" end;return c<=8 and TIT[c] or ({"O Sonho Fundo","A Casa de Novo","O Fundo do Fundo","O Avesso"})[(c-9)%4+1] end
local function K(p) return p.X..","..p.Y end
function J.esc() local c=J.cap-1;return 1+.47*c+.09*c*c end
local esc_=J.esc
-- ---------- fluxo
function J.limpa()
	if J.pr then J.sai_praca() end;J.id+=1;J.escT=1;if J.fug then J.fug.para();J.tut.para() end
	for _,n in {"G","mon","obs","itens","bom","aju"} do for _,x in J[n] do x.b:some() end;table.clear(J[n]) end
	for _,o in J.avs do o.n:some() end;for _,o in J.poc do o.n:some() end;for _,o in J.mortos_ do o.b:some() end
	if J.solto then J.solto.b:some();J.solto=nil end
	for _,n in {"avs","poc","mortos_","tir","bal","num","raios","cortes","ecos"} do table.clear(J[n]) end
	J.boss=nil;if J.limpa_golpes then J.limpa_golpes() end
end
function J.marca() if J.fug.eh() or J.tut.eh() then return end;local q={cap=J.cap,ad=cop(J.ad),ordAd=cop(J.ordAd),vmax=J.vmax,vidas=J.vidas,moedas=J.moedas,chaves=J.chaves,bombas=J.bombas,salas=J.salas,mortos=J.mortos,tempo=J.tempo,gato=J.sv.gato};if am.on then q.run=am.run;J.sv.pontom=q else J.sv.ponto=q end;J.salva() end
function J.zera() J.sv.mortes=0;J.lut=0;local D=Da.GATOS[J.sv.gato];J.cap=1;J.salas=0;J.mortos=0;J.ad={};J.ordAd={};J.vidas=D.vid;J.vmax=D.vid;J.moedas=0;J.chaves=1;J.bombas=1;J.carga=3;J.bolha=0;J.tempo=0;J.fim_por="" end
function J.novo() am.modo="novo";J.zera();J.andar() end
function J.continua(ja) -- volta ao começo do capítulo, com um presente do Seu Bigode
	if J.fug.eh() then J.fug.novo();return end
	local q;if am.on then q=J.sv.pontom else q=J.sv.ponto end;if not q then J.novo();return end;am.modo="volta";J.restaura(q);if (J.sv.fim==1 and not am.on) or (am.on and J.cap>=9) then if am.on or ja then J.morte() else J.cine.comeca(J.cine.volta(),"m3",J.morte) end;return end;J.andar()
end
function J.morte() -- duelo final, numa sala só
	J.cap=9;J.mapa={["0,0"]={p=Z0,t="morte",sem=11,limpa=false,vista=false,sabe=true,itens=nil,obs={},dir={}}};J.vidas=J.vmax;J.carga=3;am.capitulo();J.aqui="0,0";if am.on then J.marca() end
	J.sala("")
end
function J.acabou()
	if am.on then am.acabou();return end
	J.sv.fim=2;if not table.find(J.sv.gatos,"cosmo") then table.insert(J.sv.gatos,"cosmo");J.resgate={k="cosmo",t=0} end
	J.cap=10;J.marca();J.cine.comeca(J.cine.final(),"abre",function() J.toca("m1");J.fundo();J.abre("aventura") end)
end
function J.restaura(q)
	J.cap=q.cap;J.ad=cop(q.ad or {});J.ordAd=cop(q.ordAd or {});local dv=q.gato~=J.sv.gato and Da.GATOS[J.sv.gato].vid-Da.GATOS[q.gato].vid or 0
	J.vmax=math.max(3,q.vmax+dv);J.vidas=math.clamp(q.vidas+dv,math.min(J.vmax,4),J.vmax);J.moedas=q.moedas;J.chaves=q.chaves;J.bombas=q.bombas;J.salas=q.salas;J.mortos=q.mortos;J.tempo=q.tempo;J.carga=3;J.fim_por=""
end
local function viz(M,c) local n=0;for _,d in DV do if M[K(c+d)] then n+=1 end end;return n end
local function dist(M,alvo)
	local a=K(alvo);local D={["0,0"]=0};local F={Z0};local i=1
	while F[i] do local c=F[i];i+=1;local k=K(c);if k==a then return D[k] end;for _,l in LD do local q=c+DV[l];local kq=K(q);if M[kq] and not D[kq] then D[kq]=D[k]+1;table.insert(F,q) end end end
	return 0
end
local function cela(p,t) return {p=p,t=t,sem=ri(1,2^30),limpa=false,vista=false,sabe=false,itens=nil,obs={},dir={}} end
function J.andar()
	if J.pedecap then J.pedecap(J.cap);J.pedecap(J.cap+1) end
	local n=math.min(13,6+J.cap+ri(0,1))
	for _=1,300 do
		local M={["0,0"]=true};local L={Z0};local f={Z0};local becos={};local i=1
		while f[i] do
			local c=f[i];i+=1;local pos=false
			for _,l in LD do
				local q=c+DV[l]
				if not (M[K(q)] or math.abs(q.X)>4 or math.abs(q.Y)>3 or #L>=n or rnd:NextNumber()<.5 or viz(M,q)>1) then M[K(q)]=true;table.insert(L,q);table.insert(f,q);pos=true end
			end
			if not pos and c~=Z0 then table.insert(becos,c) end
		end
		local b2={};for _,c in becos do if viz(M,c)==1 then table.insert(b2,c) end end;becos=b2
		if #L<n or #becos<3 then continue end
		local ds={};for _,c in becos do ds[K(c)]=dist(M,c) end;table.sort(becos,function(a,b) return ds[K(a)]>ds[K(b)] end)
		if ds[K(becos[1])]<3 then continue end
		J.mapa={};for _,c in L do J.mapa[K(c)]=cela(c,"luta") end
		J.mapa["0,0"].t="inicio";local bo=table.remove(becos,1);J.mapa[K(bo)].t="boss";emb(becos);local T={"premio","loja","dura","peixes","dura"}
		for k=1,math.min(#becos,#T) do J.mapa[K(becos[k])].t=T[k] end
		local ms,mv=nil,0 -- sala secreta: buraco vazio encostado em mais salas
		for _,c in L do for _,l in LD do local q=c+DV[l];local v=viz(M,q);if not (M[K(q)] or viz({[K(bo)]=true},q)>0) and (v>mv or (v==mv and rnd:NextNumber()<.3)) then mv=v;ms=q end end end
		if ms then J.mapa[K(ms)]=cela(ms,"segredo") end
		for _,m in J.mapa do for _,l in LD do local kq=K(m.p+DV[l]);local q=J.mapa[kq];if q then local sec=m.t=="segredo" or q.t=="segredo";m.dir[l]={c=kq,oculta=sec and m.t~="segredo",tranca=q.t=="loja" or (q.t=="premio" and J.cap>1)} end end end
		break
	end
	am.capitulo();J.chega()
end
function J.chega()
	J.aqui="0,0";if pl("mapa")>0 then J.revela() end
	J.sala("");if not J.folha then J.anuncio(J.titulo(J.cap),J.nome_cap()) end;J.marca()
end
function J.revela() for _,m in J.mapa do m.sabe=true end end
function J.guarda() if not J.sl.t then return end;J.sl.itens={};for _,q in J.itens do table.insert(J.sl.itens,{k=q.k,ad=q.ad,p=q.p,preco=q.preco}) end end
function J.ponto(d) if d=="N" then return V(0,-J.Z) elseif d=="S" then return V(0,J.Z) elseif d=="W" then return V(-J.X,-.2) end;return V(J.X,-.2) end
local ponto=J.ponto
function J.vago(p,r) for _,l in {J.obs,J.mon,J.itens} do for _,o in l do if (o.p-p).Magnitude<o.r+r then return false end end end;return true end
function J.lugar(r) for _=1,50 do local p=V(rr(-J.X+.7,J.X-.7),rr(-J.Z+.6,J.Z-.6));local longe=true;for _,g in J.todos() do if not g.fan and (p-g.p).Magnitude<3.2 then longe=false end end;if longe and J.vago(p,r) then return p end end;return nil end
function J.prende(p,r) return V(math.clamp(p.X,-J.X+r,J.X-r),math.clamp(p.Y,-J.Z+r,J.Z-r)) end
local prende=J.prende
function J.empurra(p,r) for _,o in J.obs do local w=p-o.p;local m=o.r+r;if w.Magnitude<m then p=o.p+(w.Magnitude>.01 and w.Unit or V(0,1))*m end end;return p end
function J.sala(de)
	J.limpa();am.sala_ini();local S=J.mapa[J.aqui];J.sl=S;local nova=not S.vista;S.vista=true;S.sabe=true
	local dirs={};for l,q in S.dir do dirs[l]=true end
	J.monta(J.gera(S.sem,J.cap,S.t,dirs));J.X=J.R.X;J.Z=J.R.Z;J.bolha=pl("bolha");J.fase="jogo"
	for _,l in LD do local q=S.dir[l];if q and not q.oculta then J.poe_porta(l,J.mapa[q.c].t);J.mapa[q.c].sabe=true end end
	local p=V(0,J.Z*.45);if de~="" then p=ponto(de)-DV[de]*.75 end
	if am.on then local n=am.eu-1;p=prende((de=="" or de=="N" or de=="S") and p+V((n-1.5)*.75,-.35*(n%2)) or p+V(0,(n-1.5)*.62),.4) end
	J.poe_gato(J.sv.gato,p);if am.on then am.sala_fim() end
	if S.t=="luta" or S.t=="dura" or S.t=="fuga" then
		for i,o in J.R.O do
			if S.obs["o"..i] then continue end
			local c=o[2];local cx=o[1]=="o_caixote";local longe=true;for l in S.dir do if (ponto(l)-c).Magnitude<(am.on and 2.2 or 1.75) then longe=false end end
			if not J.vago(c,.9) or not longe or (not am.on and (c-p).Magnitude<1.6) then continue end
			local e=cx and 1.05 or .92;local b=J.boneco("movel",o[1],e);if not b then continue end
			b:pose(c,0,0);table.insert(J.obs,{b=b,p=c,r=math.clamp(math.max(math.min(b.s.X,b.s.Z)*.5,math.max(b.s.X,b.s.Z)*.4)*e,.3,.85),cx=cx,sq=1,i=i})
		end
	end
	if am.on then J.G[1].p=prende(J.empurra(J.G[1].p,.45),.4) end
	if S.itens then for _,q in S.itens do J.poe_item(q.k,q.p,q.ad,q.preco) end end
	if S.limpa then J.portas(true)
	else
		if S.t=="luta" or S.t=="dura" then if not am.cli then J.povoa() end elseif S.t=="morte" then if not am.cli then J.cria_morte() end elseif S.t=="boss" then if not am.cli then J.cria_boss() end elseif S.t=="fuga" then J.fug.comeca() else S.limpa=true;if not S.itens then J.recheia() end;J.portas(true) end
		if #J.mon==0 and not S.limpa and not am.cli and S.t~="morte" then S.limpa=true;J.portas(true);am.ev_d("li",{}) end
	end
	if pl("sino")>0 then for _,x in J.mon do J.ef(x,{tonto=x.boss and .8 or 1.2+.6*pl("sino")}) end end
	if nova and S.t~="inicio" then J.salas+=1 end
	J.limpo=S.limpa;if am.on and J.vidas<=0 then am.vira_fan(J.G[1]) end;J.arruma_ajudantes();J.toca(((S.t=="boss" or S.t=="morte" or S.t=="fuga") and not J.limpo) and "m3" or (S.t=="loja" or S.t=="peixes" or S.t=="premio" or S.t=="segredo") and "m1" or "m2")
	if nova and S.t~="boss" and S.t~="morte" and S.t~="fuga" and S.t~="tutor" and S.t~="inicio" then J.nome_t=2.2 end;if S.t=="tutor" then J.tut.comeca() end
end
function J.portas(ab) for _,o in J.port do local q=J.sl.dir[o.d];J.pinta(o,ab and not q.tranca) end;if J.sl.t=="loja" and not J.lojista_ then J.lojista() end end
function J.faz_gato(k,p,ro) local D=Da.GATOS[k];return {b=J.gato(k,.94,ro),k=k,p=p,v=Z0,r=D.r,sq=1,ang=PI,cd=0,inv=.6,dor=0,mv=Z0,at=Z0,ua=V(0,1),car=0,n=0,bote=0,bd=Z0,emp=Z0,pul=0,pcd=0,gir=0,fst=0,seg=0,gol=0,lado=1,mt=0,cai=0,fan=false,rev=0} end
function J.poe_gato(k,p) table.insert(J.G,J.faz_gato(k,p,J.sv.roupa[k])) end
function J.povoa()
	local cap=J.cap;local pt=4.2+1.35*cap+rnd:NextNumber()*1.4;if J.sl.t=="dura" then pt*=1.55 end;pt=math.min(pt,17)*(1+.45*(am.np()-1))
	local op,nv={},{};for _,k in Da.ORD_MON do local a=Da.MON[k].a;if a<=cap then table.insert(op,k);if a>=cap-1 then table.insert(nv,k) end end end
	if #nv==0 then for _,k in op do if Da.MON[k].a>=4 then table.insert(nv,k) end end end
	local tema={pega_(nv),pega_(op),pega_(op)};local n=0
	while pt>.5 and n<(am.np()<3 and 11 or 13) do
		local k=pega_(tema);if Da.MON[k].p>pt+.5 then pt-=.3;continue end
		local q=J.lugar(.7);if not q then break end
		J.nasce(k,q,1,rnd:NextNumber()<.05+.03*cap);pt-=Da.MON[k].p;n+=1
	end
end
function J.recheia()
	local t=J.sl.t
	if t=="premio" then J.poe_item("ped",V(0,-.4),J.sorteia_ad())
	elseif t=="peixes" then for i=0,1 do J.poe_item("peixe",V(i*2.4-1.2,-.4)) end;J.poe_item("bau",V(0,-1.6))
	elseif t=="segredo" then J.poe_item("ped",V(0,-.6),J.sorteia_ad());if J.sv.pag<8 then J.poe_item("pagina",V(1.9,.9)) end;for i=0,4 do J.poe_item("moeda",V(math.cos(i*1.257),math.sin(i*1.257)*.7)*2+V(0,-.4)) end
	elseif t=="loja" then for i,q in {{"ped",15},{"ped",15},{"peixe",3},{"chave",5},{"bomba",5}} do i-=1;J.poe_item(q[1],V((i-2)*2.1,-.3+.25*math.abs(i-2)),i<2 and J.sorteia_ad() or "",q[2]) end end
end
function J.lojista() local x=not J.sl.dir.N and 0 or (J.X>5.9 and 3 or 2.6);local p=V(x,-J.Z+.35);local b=J.gato("bigode",.95);J.lojista_=true;table.insert(J.obs,{b=b,p=p,r=.75,cx=false,sq=1,i=-1,fixo=true}) end
function J.sorteia_ad()
	local L={};for _,k in Da.ORD_AD do if pl(k)<((k=="asas" or k=="mapa" or k=="alvo") and 1 or 4) then table.insert(L,k) end end
	for _,q in J.itens do if q.ad then tira(L,q.ad) end end;return #L>0 and pega_(L) or "unhas"
end
-- ---------- monstros: nascer, apanhar, morrer
function J.nasce(k,p,f,ouro,nid)
	f=f or 1;local D=Da.MON[k];local dis=k=="papelao" and f==1;local e=D.e*(ouro and 1.18 or 1);local b=dis and J.boneco("movel","o_caixote",1.05) or J.boneco("mon",k,e);b:pose(p,0,0);local h=D.hp*esc_()*f*(ouro and 1.9 or 1)*(1+.34*(am.np()-1))
	local x={b=b,k=k,p=p,r=D.r*(ouro and 1.15 or 1),hp=h,mx=h,t=rr(.5,1.4),st="",c=cor(D.c),pi=0,sq=1,y=0,dir=V(0,1),fo=0,fd=0,fc=W,ft=0,lento=0,tonto=0,dis=dis,som_=false,boss=false,vv=Z0,nm=D.n,ouro=ouro,nasc=.45,w=fa(rnd:NextNumber()*TAU),voa=k=="pulga" or k=="balao" or k=="meia" or k=="remedio",e=e,ph=0}
	if k=="limao" and f<.5 then x.fi=true;x.r=.27;b.e*=.6;b.h*=.6;x.nasc=.3 end
	table.insert(J.mon,x);J.puf(p,x.c,8,3);am.nasceu(x,nid,f);return x
end
function J.acorda(x) x.dis=false;x.b:some();x.b=J.boneco("mon","papelao",x.e);x.t=.35;som("chefe",-8,1.7);J.fala(x.p,"SURPRESA!",cor("#ff5a5a"),1.4);J.puf(x.p,x.c,18,5) end
function J.cria_boss(k_,fi,nid)
	local cap=J.cap;local k=k_ or (cap<=8 and ORD[cap]) or pega_(ORD);local D=Da.BOSS[k];local b=J.boneco("mon",k,1);local e=math.min(2.4/b.s.Y,3/math.max(b.s.X,b.s.Z));b.e=e;b.h*=e;local r=math.clamp(math.max(b.s.X,b.s.Z)*e*.36,.8,1.1)
	fi=fi or (cap<=9 and 1 or ri(1,#Da.FEIT));local fe=Da.FEIT[fi] or Da.FEIT[1];local g=cop(D.at);local o={};if cap>8 then for _,q in Da.GOLPES do if not table.find(g,q) then table.insert(o,q) end end;emb(o);for i=1,3 do table.insert(g,o[i]) end end
	local fg=J.fug.eh();local p=V(0,fg and -2.4 or -1);local c=cap-1;local h=fg and 520*(1+.6*(am.np()-1)) or 740*(1+.46*c+.10*c*c)*(1+.9*(am.np()-1))
	J.boss={b=b,k=k,p=p,r=r,hp=h,mx=h,t=1,st="",c=fe[2]~="" and cor(fe[2]) or cor(D.c),pi=0,sq=1,y=0,dir=V(0,1),fo=0,fd=0,fc=W,ft=0,lento=0,tonto=0,dis=false,som_=false,boss=true,g=g,ug="",vv=Z0,nm=fe[1]~="" and D.n.." "..fe[1] or D.n,nasc=1.6,fug=fg or nil,w=Z0,voa=true,fu=false,ocup=false,e=e,ph=0}
	table.insert(J.mon,J.boss);som("chefe",0);J.cine.entrada(J.boss,J.boss.nm,fg and "Não deixe ele te pegar" or "Chefe do capítulo "..cap,D.c);J.boss.fei=fi;am.nasceu(J.boss,nid,1);if not am.cli then J.vai(fg and J.fug.vive or J.boss_vive,J.boss) end
end
function J.cria_morte(nid)
	local b=J.gato("sombra",1.5);J.veste_morte(b,true);local h=(3600+330*#J.ordAd)*(1+.9*(am.np()-1))
	J.boss={b=b,k="morte",p=V(0,-1.4),r=.8,hp=h,mx=h,t=1,st="",c=cor("#d07aff"),pi=0,sq=1,y=0,dir=V(0,1),fo=0,fd=0,fc=W,ft=0,lento=0,tonto=0,dis=false,som_=false,boss=true,g={"ceifa","foice_volta","maos","sumico","ceifa","trovoada","invoca"},ug="",vv=Z0,nm="Dona Morte",nasc=1.6,w=Z0,voa=true,fu=false,ocup=false,e=1.5,ph=0}
	table.insert(J.mon,J.boss);som("chefe",0,.7);J.segura_foice(J.boss);J.cine.entrada(J.boss,"Dona Morte","Último capítulo","#c86aff");am.nasceu(J.boss,nid,1);if not am.cli then J.vai(J.boss_vive,J.boss) end
end
function J.dano() local D=Da.GATOS[J.sv.gato];return D.dmg*(1+.25*pl("unhas")+.08*pl("bigodes")+.15*pl("gigante"))*(J.vidas<=2 and 1+.6*pl("furia") or 1) end
function J.cad() return Da.GATOS[J.sv.gato].cad*.85^pl("cafe")*(1+.12*pl("gemeos")) end
function J.passoV() return Da.GATOS[J.sv.gato].vel*(1+.12*pl("erva")) end
function J.carga_mx() return math.max(1,3-pl("truque")) end
function J.atira(p,v,d,o)
	local q={p=p,v=v,d=d,r=.24,t=1,fg=3,c=W,h=0,q=pl("mola"),f=pl("espinha"),im={},frio=0,div=pl("dente")>0,volta=false,ida=0};for k,x in o or {} do q[k]=x end
	if J.Q then q.am=J.Q end;q.r*=1+.22*pl("gigante");if pl("alvo")>0 then q.h=math.max(q.h,4) end;table.insert(J.tir,q)
end
local atira=J.atira
function J.ataca(g,a,f,ajud)
	if am.on and not ajud and not g.am then am.ev("at",{math.atan2(a.Y,a.X),f or 1}) end
	J.Q=g.am and g or nil;J.ataca_(g,a,f,ajud);J.Q=nil
end
function J.ataca_(g,a,f,ajud)
	f=f or 1;local D=Da.GATOS[g.k];local c=cor(D.c);local d=(ajud or g.am) and D.dmg*f or J.dano()*f;local n=1+(ajud and 0 or pl("gemeos"));local o=g.p+a*.35;g.sq=.82;local vt=D.vt;local al=D.alc*(1+.22*pl("bigodes"));local vid=al/vt;g.gol=1;local at=D.at
	local function lados(i) return i==0 and 0 or i==1 and PI or PI*.5*(i%2==0 and 1 or -1) end
	local function abre(q) return function(i) return (i-(n-1)*.5)*q end end
	if at=="garra" or at=="espada" then
		g.n+=1;g.lado=g.n%2==0 and 1 or -1;if at=="garra" then som("dash",-13,1.9+.2*rnd:NextNumber()) else som("dash",-9,1.4+.1*(g.n%3)) end
		J.golpe(g.p,a,al,d,c,g.lado);for i=1,n-1 do J.golpe(g.p,gira(a,lados(i)),al*.9,d*.7,c,g.lado) end
		if at=="garra" then for _,x in J.mon do if (x.p-g.p).Magnitude<al+x.r and math.abs(dif(a,x.p-g.p))<1.2 then J.ef(x,{fo=2.6,fd=5*math.sqrt(esc_()),fc=2}) end end
		elseif g.n%3==0 then g.gir=1;atira(o,a*vt,d*.9,{r=.42,t=.55,fg=1,c=cor("#ff9a3a"),f=9,fogo=true});som("tiro",-10,.7) end
	elseif at=="martelo" then
		g.n+=1;g.lado=g.n%2==0 and 1 or -1;som("dash",-6,.7);local id=J.id
		J.vai(function() espera(.17);if id~=J.id then return end;J.Q=g.am and g or nil
			for i=0,n-1 do local q=prende(g.p+gira(a,lados(i))*1.35,.2);J.explode(q,al*.62*(1+.22*pl("gigante")),d,c,false);for _,ob in cop(J.obs) do if ob.cx and (ob.p-q).Magnitude<al*.62+ob.r then J.quebra(ob) end end end;J.Q=nil end)
	elseif at=="miado" then
		som("miau",-9,1.7+.2*rnd:NextNumber());g.n+=1
		for i=0,n-1 do
			local a2=gira(a,lados(i));for k=0,2 do table.insert(J.ecos,{p=g.p,a=math.atan2(a2.Y,a2.X),t=-.07*k,r=al,c=c}) end
			for _,x in cop(J.mon) do local w=x.p-g.p;if w.Magnitude<al+x.r and (math.abs(dif(a2,w))<.72 or w.Magnitude<x.r+.5) then J.acerta(x,d,un(w));if not x.boss then J.ef(x,{vv=un(w)*4.5}) end end end
			for _,ob in cop(J.obs) do if ob.cx and (ob.p-g.p).Magnitude<al*.7 and math.abs(dif(a2,ob.p-g.p))<.6 then J.quebra(ob) end end
			for j=#J.bal,1,-1 do local b=J.bal[j];local w=b.p-g.p;if w.Magnitude<al and math.abs(dif(a2,w))<.8 then J.puf(b.p,b.c,4,2,.3);table.remove(J.bal,j) end end
		end
	elseif at=="carta" then for i=0,1+n do atira(o,gira(a,(i-(1+n)*.5)*.17)*vt,d,{r=.22,t=vid,fg=3,c=i%2==0 and cor("#ff8a92") or W,f=1+pl("espinha"),carta=true}) end;som("pagina",-13,1.9)
	elseif at=="vento" then for i=0,n-1 do atira(o,gira(a,abre(.5)(i))*vt,d,{r=.42,t=vid*1.3,h=3,fg=7,c=cor("#a8fff4"),f=99,q=0,vento=true}) end;som("dash",-9,.8)
	elseif at=="planeta" then for i=0,n-1 do atira(o,gira(a,abre(.4)(i))*vt,d*.6,{r=.32,t=vid,fg=3,c=rnd:NextNumber()<.5 and cor("#ffb87a") or cor("#c89aff"),planeta=d}) end;som("tiro",-8,.8)
	elseif at=="estrela" then for i=0,n-1 do atira(o,gira(a,abre(.3)(i))*vt,d,{t=vid,h=5,fg=3,c=cor("#ffe48a")}) end;som("tiro",-12,1.7)
	elseif at=="neve" then for i=0,n-1 do atira(o,gira(a,abre(.38)(i))*vt,d,{r=.42,t=vid,fg=7,c=cor("#c8f4ff"),f=2+pl("espinha"),frio=1.6}) end;som("tiro",-8,.7)
	elseif at=="novelo" then for i=0,n-1 do atira(o,gira(a,abre(.22)(i)+rr(-.07,.07))*vt,d,{r=.2,t=vid,fg=12,c=cor("#8affb8"),q=2+pl("mola")}) end;som("tiro",-14,rr(1.9,2.2))
	elseif at=="raio" then for i=0,n-1 do J.relampago(g.p,gira(a,abre(.34)(i)),d,c) end;som("raio",-3);J.treme(.25)
	elseif at=="lua" then for i=0,n-1 do atira(o,gira(a,abre(.5)(i))*vt,d,{r=.34,t=9,fg=3,c=cor("#d0a8ff"),f=99,q=0,volta=true,ida=al,lua=true}) end;som("dash",-10,1.9) end
end
function J.golpe(p,a,al,d,c,l)
	table.insert(J.cortes,{p=p,a=math.atan2(a.Y,a.X),r=al,t=0,c=c,l=l or 1})
	for _,x in cop(J.mon) do local w=x.p-p;if w.Magnitude<al+x.r and (math.abs(dif(a,w))<1.2 or w.Magnitude<x.r+.4) then J.acerta(x,d,un(w)) end end
	for _,o in cop(J.obs) do local w=o.p-p;if o.cx and w.Magnitude<al+o.r and math.abs(dif(a,w))<1.1 then J.quebra(o) end end
	for i=#J.bal,1,-1 do local b=J.bal[i];local w=b.p-p;if w.Magnitude<al+.2 and math.abs(dif(a,w))<1.25 then J.puf(b.p,b.c,4,2,.3);table.remove(J.bal,i) end end
end
function J.ate_parede(p,d) local a=math.abs(d.X)>.01 and (J.X*sg(d.X)-p.X)/d.X or 99;local b=math.abs(d.Y)>.01 and (J.Z*sg(d.Y)-p.Y)/d.Y or 99;return math.max(.3,math.min(a,b)) end
function J.raio(o) table.insert(J.raios,o);o.T=o.t end
function J.relampago(p,a,d,c)
	local fim=p+a*J.ate_parede(p,a);J.raio{a=p,b=fim,t=.22,c=c,z=.16};J.raio{a=p,b=fim,t=.16,c=W}
	for _,x in cop(J.mon) do if not x.som_ and (seg(x.p,p,fim)-x.p).Magnitude<x.r+.3+.08*pl("gigante") then J.acerta(x,d,a) end end
	for _,o in cop(J.obs) do if o.cx and (seg(o.p,p,fim)-o.p).Magnitude<o.r+.2 then J.quebra(o) end end
	J.puf(fim,c,10,4)
	if pl("mola")>0 and d>4 then
		local v2=math.abs(fim.X)>J.X-.4 and V(-a.X,a.Y) or V(a.X,-a.Y);local f2=fim+v2*J.ate_parede(fim-a*.1,v2);J.raio{a=fim,b=f2,t=.2,c=c,z=.1}
		for _,x in cop(J.mon) do if not x.som_ and (seg(x.p,fim,f2)-x.p).Magnitude<x.r+.3 then J.acerta(x,d*.6,v2) end end
	end
end
function J.acerta(x,d,e,o)
	o=o or {};if x.hp<=0 or x.som_ then return end;if J.Q then J.puf(x.p-e*x.r,cor("#fff0b0"),3,3,.25);x.pi=math.max(x.pi,.7);return end;if x.dis and not am.cli then J.acorda(x) end
	local c=W;local z=1
	if x.k=="pantufa" and x.dir:Dot(-e)>.35 and not o.fura then d*=.3;J.fala(x.p,"CLANC",cor("#c8d8ff"),.8);som("acerto",-10,2.3) end
	if pl("tesoura")>0 and rnd:NextNumber()<.12*pl("tesoura") then d*=3;c=cor("#ffe04a");z=1.5 end
	if pl("fogo")>0 or o.fogo then J.ef(x,{fo=2,fd=(4+3*pl("fogo"))*math.sqrt(esc_()),fc=1}) end
	if pl("veneno")>0 then J.ef(x,{fo=4,fd=(3+2.5*pl("veneno"))*math.sqrt(esc_()),fc=2}) end
	if (o.frio or 0)>0 then J.ef(x,{lento=o.frio}) end
	if pl("gelo")>0 and rnd:NextNumber()<.3+.2*pl("gelo") then J.ef(x,{lento=1.5}) end
	som("acerto",-11,rr(1,1.3));J.puf(x.p-e*x.r,cor("#fff0b0"),4,3,.25);J.fere(x,d,e*1.6,c,z)
	if pl("raio")>0 then local m,md=nil,3.4;for _,y in J.mon do local l=(y.p-x.p).Magnitude;if y~=x and y.hp>0 and not y.som_ and l<md then md=l;m=y end end;if m then J.raio{a=x.p,b=m.p,t=.18,c=cor("#ffe88a")};J.fere(m,d*.3*pl("raio")) end end
end
function J.fere(x,d,e,c,z)
	e=e or Z0;if x.hp<=0 or x.nasc>.5 or J.Q then return end
	if am.cli then am.dano(x,d,e) else if x.dis then J.acorda(x) end;x.hp-=d end;x.pi=1;x.sq=x.boss and 1.05 or 1.18;x.vv+=e*(x.boss and .08 or 1);if d>0 then J.combo=(J.combo or 0)+1;J.combo_t=2.4 end
	if #J.num<40 then table.insert(J.num,{p=x.p+V(rr(-.3,.3),0),y=1.2,t=0,s=tostring(math.max(1,math.floor(d+.5))),c=c or W,z=(z or 1)*.72*(1+math.min(.8,d*.006))}) end
	if x.hp<=0 and not am.cli then if x.fug then J.fug.engasga(x) else J.morre(x) end end
end
local FC={W,cor("#ff8a3a"),cor("#8aff3a")};J.FC=FC
function J.ef(x,o) if J.Q then return end;if am.cli then am.efeito(x,o) end;if o.fo then x.fci=o.fc or 1; x.fo=math.max(x.fo,o.fo);x.fd=math.max(x.fd,o.fd);x.fc=FC[(o.fc or 1)+1] end;if o.lento then x.lento=math.max(x.lento,o.lento) end;if o.tonto then x.tonto=math.max(x.tonto,o.tonto) end;if o.vv and not am.cli then x.vv+=o.vv end end
function J.morre(x)
	am.morreu(x);J.mortos+=1;som("morre",-5,rr(.95,1.3));J.puf(x.p,x.c,x.boss and 60 or 20,x.boss and 9 or 5,x.boss and .9 or .5);J.treme(x.boss and 1.2 or .16)
	if x.k~="morte" and not table.find(J.sv.alb,x.k) then table.insert(J.sv.alb,x.k);J.mv=x.k;J.salva() end
	tira(J.mon,x);J.tira_avisos(x)
	if x.k=="balao" and x.st~="bum" and not am.cli then J.explodem(x.p,1.7,24*esc_(),cor("#ff8ab0"),false) end
	if x.k=="limao" and not x.fi and J.fase=="jogo" and not am.cli then for _,s in {-1,1} do local y=J.nasce("limao",prende(x.p+V(s*.45,.05),.25),.34);y.vv=V(s*2.5,0) end end
	J.defunto(x)
	if x.ouro then J.poe_item(pega_{"chave","bomba","peixe","bau"},x.p) elseif not x.boss and rnd:NextNumber()<.04+.02*pl("sorte")+.05*pl("peixe") then J.poe_item(rnd:NextNumber()<.3+.2*pl("peixe") and "peixe" or "moeda",x.p) end
	if x.boss then J.boss=nil;if not am.cli then for _,y in cop(J.mon) do J.Q=nil;y.nasc=0;J.fere(y,99999) end end;table.clear(J.bal);J.camera_lenta();J.cine.golpe_final(x) end
end
function J.defunto(x)
	if x.dis or x.k=="morte" then x.b:some();return end
	local w=lim(x.vv,3.2);if w.Magnitude<.4 then w=fa(rnd:NextNumber()*TAU)*.5 end;if #J.mortos_>14 then table.remove(J.mortos_,1).b:some() end
	table.insert(J.mortos_,{b=x.b,k=x.k,p=x.p,v=x.boss and Z0 or w*1.5,t=0,T=(x.k=="balao" or x.k=="rojao" or (x.k=="limao" and not x.fi)) and .18 or x.boss and .9 or .52,boss=x.boss,c=x.c,g=rnd:NextNumber()<.5 and 1 or -1,pf=0,ang=x.b.ang or 0,rx=0,rz=0})
end
function J.passo_mortos(d)
	for i=#J.mortos_,1,-1 do
		local o=J.mortos_[i];o.t+=d;local u=math.clamp(o.t/o.T,0,1);local b=o.b
		if o.boss then
			local k=u*u;b:pose(o.p,b.h*.12*k,o.ang,Vector3.new(-.25*u,0,.12*math.sin(J.tt*40)*(.3+k)),Vector3.new(1+.3*k,1+.12*k,1+.3*k));b:pisca(cor("#fff2cc"),(.5+.5*math.sin(J.tt*(20+50*u)))*(.25+.65*u));o.pf-=d
			if o.pf<=0 then o.pf=.07;J.puf(o.p+V(rr(-1,1),rr(-.5,.5)),o.c:Lerp(W,.3),7,4.5,.5) end
			if u>=1 then J.puf(o.p,o.c,46,9,.9);J.puf(o.p,cor("#fff4d0"),24,6,.7);J.onda(o.p,3.4,o.c:Lerp(W,.4));som("boom",-1,.7);J.treme(1.1) end
		elseif o.T<.3 then b:pose(o.p,0,o.ang,nil,Vector3.one*(1+.55*u))
		else o.p=prende(o.p+o.v*d,.2);o.rx-=7*d;o.rz+=5*o.g*d;local f=math.clamp((u-.62)/.38,0,1);f=f*f*(3-2*f);b:pose(o.p,.85*4*u*(1-u),o.ang,Vector3.new(o.rx,0,o.rz),Vector3.one*(1+.12*math.sin(u*PI))*(1-.92*f)) end
		if u>=1 then if not o.boss then J.puf(o.p,o.c:Lerp(W,.35),9,4,.35) end;b:some();table.remove(J.mortos_,i) end
	end
end
function J.camera_lenta() J.escT=.25;local i=J.id;task.delay(.7,function() if i==J.id then J.escT=1 end end) end
function J.explode(p,r,d,c,fg,nome)
	som("boom",-4,rr(1,1.3));J.treme(.5);J.puf(p,c,26,r*3.4,.5);J.onda(p,r,c)
	for _,x in cop(J.mon) do if not x.som_ and (x.p-p).Magnitude<r+x.r then J.fere(x,d,un(x.p-p)*3) end end
	if fg then for _,g in J.G do if (g.p-p).Magnitude<r+g.r*.4 then J.machuca(g,nome or "Uma explosão") end end end
end
function J.quebra(o)
	if o.fixo or J.Q then return end;am.ev("qb",{o.i});J.puf(o.p,o.cx and cor("#d8a060") or cor("#b8a8e0"),16,4.5);som("acerto",-3,.6);o.b:some();tira(J.obs,o);J.sl.obs["o"..o.i]=true
	if rnd:NextNumber()<(o.cx and .22 or .1)+.05*pl("sorte") then J.poe_item(pega_{"moeda","moeda","peixe","chave","bomba"},o.p) end
end
function J.machuca(g,nome)
	if g.fan or (am.on and J.tela~="") or J.entr then return end;J.combo=0;if J.vidas<=0 or g.inv>0 or J.fase~="jogo" then return end;g.sq=.5;g.dor=1;g.inv=1.0
	if J.bolha>0 then J.bolha-=1;J.fala(g.p,"BOLHA!",cor("#a0e8ff"),1.2);som("gelo",0,.7);J.puf(g.p,cor("#a0e8ff"),18,4);return end
	for _,x in J.mon do if x.nm==nome and x.an and (x.p-g.p).Magnitude<5 then x.an.ri=.75;break end end
	J.vidas-=1+J.cap//6;J.fim_por=nome;J.dorT=1;som("dano",0);som("miau",-3,.72);J.treme(.7);J.vibra();J.puf(g.p,cor("#ff5a6a"),14,4)
	if pl("miau")>0 then J.onda(g.p,3.2,cor("#ff9ad8"));table.clear(J.bal);for _,x in cop(J.mon) do if (x.p-g.p).Magnitude<3.2+x.r then J.fere(x,18*pl("miau")*esc_(),un(x.p-g.p)*4) end end end
	if J.vidas<=0 then if am.on then am.caiu(g) else J.perdeu() end end
end
function J.recorde() if J.cap>J.sv.cap or (J.cap==J.sv.cap and J.salas>J.sv.salas) then J.sv.cap=J.cap;J.sv.salas=J.salas;J.rec_novo=true end;J.salva() end
function J.perdeu()
	J.sv.mortes+=1;local fg=J.fug.eh();if fg then J.fug.fim() end;local po;if fg then po=nil elseif am.on then po=J.sv.pontom else po=J.sv.ponto end;if po then local pr=J.sorteia_ad();if not po.ad[pr] then table.insert(po.ordAd,pr) end;po.ad[pr]=(po.ad[pr] or 0)+1;J.presente=pr end
	J.fase="morte";som("fim");J.escT=.4;if not fg then J.recorde() end;local i=J.id;for _,g in J.todos() do J.puf(g.p,cor(Da.GATOS[g.k].c),24,5,.8) end
	task.delay(1.75,function() if i~=J.id then return end;J.escT=1;J.toca("m1");J.fase="fim";J.abre("fim") end)
end
-- ---------- truque e bomba
function J.truque()
	local g=J.G[1];if J.fase~="jogo" or not g or g.fan or g.preso then return end;if J.carga<J.carga_mx() then som("ui",-6,.6);return end
	J.carga=0;J.carimba(Da.GATOS[g.k].tn);J.vibra();am.ev("tq",{});J.truque_(g)
end
function J.truque_(g)
	local eu_=g.am and g or nil;J.Q=eu_;local D=Da.GATOS[g.k];local p=g.p;local c=cor(D.c);local u=(eu_ and 1 or J.dano()/D.dmg)*math.sqrt(esc_());local i=J.id;som("miau",-2,1.4);g.inv=math.max(g.inv,.7);local k=g.k
	local function vivos() local L={};for _,x in J.mon do if not x.som_ and x.hp>0 then table.insert(L,x) end end;table.sort(L,function(x,y) return (x.p-p).Magnitude<(y.p-p).Magnitude end);return L end
	local function espera(t) J.Q=nil;J.espera(t);J.Q=eu_ end
	J.vai(function()
		J.Q=eu_
		if k=="fraque" then som("pagina",-2,1.5);for j=0,25 do atira(p,fa(j*TAU/13+(j>12 and .24 or 0))*(j>12 and 8 or 11),12*u,{r=.26,t=1.7,fg=3,c=j%2==0 and cor("#ff8a92") or W,f=3,q=2,carta=true}) end
		elseif k=="pintado" then g.inv=1.6;local alv=vivos();for j=0,8 do if #alv==0 or i~=J.id then break end;local x=alv[j%#alv+1];if x.hp<=0 or not table.find(J.mon,x) then continue end;J.puf(g.p,c,10,4);local di=un(x.p-g.p);g.p=prende(x.p-di*(x.r+.5),.3);g.ua=di;J.golpe(g.p,di,2.2,21*u,c,j%2*2-1);J.ef(x,{fo=4,fd=9*u,fc=2});som("dash",-5,1.8);J.treme(.2);espera(.09) end
		elseif k=="nuvem" then som("miau",3,.8);som("boom",-5,1.4);J.treme(.8);table.clear(J.bal);for q=0,2 do J.onda(p,3+q*2,c) end;for _,x in cop(J.mon) do J.ef(x,{vv=un(x.p-p)*(x.boss and 1 or 11),tonto=x.boss and .9 or 2.2});J.fere(x,30*u) end
		elseif k=="barao" then som("boom",2,.6);J.treme(1.3);table.clear(J.bal);J.explode(p,5.4,40*u,c,false);for _,x in J.mon do J.ef(x,{tonto=x.boss and .7 or 1.8}) end;for _,ob in cop(J.obs) do if ob.cx then J.quebra(ob) end end
		elseif k=="brisa" then som("solta",-2,.6);table.clear(J.bal)
			for q=0,15 do J.onda(g.p,2.2+q%3,c);for _,x in cop(J.mon) do local w=x.p-g.p;if w.Magnitude<5.5 then local n=un(w);J.ef(x,{vv=(V(n.Y,-n.X)*1.5-n*.5)*(x.boss and .08 or 1)});if q%3==0 then J.fere(x,8*u) end end end;espera(.08);if i~=J.id then J.Q=nil;return end end;J.explode(g.p,3,26*u,c,false)
		elseif k=="cosmo" then som("cai",-1,.5);for q=0,9 do local L=vivos();local z=#L>0 and pega_(L).p or V(rr(-J.X,J.X),rr(-J.Z,J.Z));J.raio{a=z+V(-1.2,-2.6),b=z,t=.2,c=cor("#ffb0f0"),z=.16};J.explode(z,1.7,19*u,q%2==0 and cor("#c08aff") or cor("#ff9ad8"),false);espera(.13);if i~=J.id then return end end
		elseif k=="caramelo" then J.explode(p,3.2,38*u,c,false);table.clear(J.bal);for _,x in J.mon do if (x.p-p).Magnitude<3.4+x.r then J.ef(x,{fo=4,fd=9*u,fc=1}) end end
		elseif k=="mistica" then som("combo",-5,1.5);for j=0,11 do atira(p,fa(j*TAU/12)*7,14*u,{t=2.4,h=7,fg=3,c=cor("#ffe48a")}) end
		elseif k=="bolota" then som("gelo",0);som("boom",-3,.7);J.treme(.7);J.onda(p,6,c);J.puf(p,cor("#d0f4ff"),50,9);table.clear(J.bal);for _,x in cop(J.mon) do J.ef(x,{tonto=x.boss and 1.2 or 2.6,lento=5});J.fere(x,20*u) end
		elseif k=="faisca" then som("solta",-3,1.5);for j=0,19 do atira(p,fa(j*TAU/20)*11,9*u,{r=.24,t=1.8,fg=12,c=cor("#8affb8"),q=5}) end
		elseif k=="pelado" then local a=g.at~=Z0 and g.at or J.mira(g);g.bote=.32;g.bd=un(a);g.inv=1;som("solta",-1,1.5);J.relampago(p,g.bd,30*u,c);local L={};for _,x in vivos() do if math.abs(dif(g.bd,x.p-p))>.25 then table.insert(L,x) end end;for j=0,4 do J.relampago(p,L[j+1] and un(L[j+1].p-p) or gira(g.bd,(j+1)*TAU/6),16*u,c) end
		elseif k=="sombra" then local q=prende(p+g.ua*2.4,.5);som("cai",-3,.7);J.puf(q,c,40,6,.7);for _=1,14 do J.onda(q,2.6,c);for _,x in J.mon do if not x.boss and (x.p-q).Magnitude<6 then J.ef(x,{vv=(q-x.p)*.7}) end end;espera(.07);if i~=J.id then J.Q=nil;return end end;J.explode(q,2.8,44*u,c,false) end
		J.Q=nil
	end);J.Q=nil
end
function J.solta_bomba() local g=J.G[1];if J.fase~="jogo" or not g or J.bombas<=0 or g.fan then if J.bombas<=0 then som("ui",-6,.6) end;return end;J.bombas-=1;J.poe_bomba(g.p);am.ev("bo",{g.p}) end
function J.poe_bomba(p,q) local b=J.boneco("item","bomba",.85);b:pose(p,0,0);table.insert(J.bom,{b=b,p=p,r=.4,t=1.35,am=q});som("aviso",-6,1.2) end
function J.estoura(o)
	if o.am then J.Q=o.am;J.explode(o.p,2.1+.45*pl("bombona"),1,cor("#ffb04a"),false);J.Q=nil;am.sopra(o.p,2.4);return end -- bomba de amigo empurra, não machuca
	local r=2.1+.45*pl("bombona");J.explode(o.p,r,60*esc_()*(1+.4*pl("bombona")),cor("#ffb04a"),true,"Sua própria bomba")
	for _,q in cop(J.obs) do if (q.p-o.p).Magnitude<r+q.r then J.quebra(q) end end
	for l,q in J.sl.dir do if q.oculta and (ponto(l)-o.p).Magnitude<r+.6 then
		J.abre_segredo(l);am.ev("sg",{l}) end end
end
function J.abre_segredo(l) local q=J.sl.dir[l];q.oculta=false;J.poe_porta(l,J.mapa[q.c].t);J.portas(J.limpo);J.mapa[q.c].sabe=true;J.carimba("SEGREDO!");som("combo",0);J.puf(ponto(l),cor("#d8b0ff"),40,7,.8) end
-- ---------- coisas no chão
local EI={cx_simples=.62,cx_boa=.62,cx_ouro=.62,moeda=1.25,peixe=.7,chave=.5,bomba=.62,bau=.62,ped=.8,descer=1,pagina=.6};local RI={bau=.5,ped=.55,descer=.75}
function J.poe_item(k,p,a,preco)
	if k~="descer" and k~="ped" then p=prende(J.empurra(p,.32),.35) end;p=prende(p,.45);local b=J.boneco("item",k,EI[k]);b:pose(p,0,0)
	table.insert(J.itens,{b=b,k=k,p=p,r=RI[k] or .36,t=rnd:NextNumber()*6,ad=(a and a~="") and a or nil,preco=preco or 0,esp=.35});J.puf(p,cor("#ffe07a"),6,2.5)
end
function J.pega(q)
	local g=J.G[1];if g.fan then return end;if q.k=="descer" and am.on then am.porta="P";return end;if q.preco>0 then if J.moedas<q.preco then if q.esp<=0 then J.fala(q.p,"faltam "..(q.preco-J.moedas).." moedas",cor("#ffd04a"),.8);som("ui",-4,.6);q.esp=1.6 end;return end;if q.k=="peixe" and J.vidas>=J.vmax then return end end
	local k=q.k
	if k=="moeda" then J.moedas+=1;J.sv.cofre+=1;som("moeda",-6) elseif k=="chave" then J.chaves+=1;som("moeda",-4,.8) elseif k=="bomba" then J.bombas+=1;som("moeda",-4,.6)
	elseif k=="peixe" then if J.vidas>=J.vmax then return end;J.vidas=math.min(J.vmax,J.vidas+2);som("cura",-2,1.2);J.fala(q.p,"+2",cor("#ff9ac0"),1.2)
	elseif k=="bau" then som("poder",-4);J.puf(q.p,cor("#ffe07a"),30,5);tira(J.itens,q);q.b:some();if rnd:NextNumber()<.22+.06*pl("sorte") then J.poe_item("ped",q.p,J.sorteia_ad()) else for _=1,ri(3,5) do J.poe_item(pega_{"moeda","moeda","moeda","chave","bomba","peixe"},q.p+fa(rnd:NextNumber()*TAU)*rr(.7,1.2)) end end;return
	elseif string.sub(k,1,3)=="cx_" then J.fil.ganha_caixa(k);som("poder",-4,1.2);J.fala(q.p,"Caixinha!",cor("#ffe08a"),1.4);J.vibra()
	elseif k=="ped" then g.seg=1.1;J.ganha(q.ad,q.p)
	elseif k=="pagina" then J.sv.pag+=1;J.salva();som("pagina");som("poder",-6,.7);J.bilhete=J.sv.pag;J.bil_t=0
	elseif k=="descer" then J.desceu();return end
	J.moedas-=q.preco;J.puf(q.p,cor("#ffe07a"),10,3);tira(J.itens,q);q.b:some();g.sq=.8
end
function J.desceu() J.fase="vira";J.cap+=1;J.recorde();som("cai",-2);J.vidas=math.min(J.vmax,math.max(0,J.vidas)+2);local i=J.id;J.vira_sala(function() if i==J.id then J.desce() end end,1.55) end
function J.desce()
	if am.on then am.desce();return end;local K_=J.cine
	if J.cap<=8 then -- a história não segura o jogo: a abertura só vem depois do primeiro chefe, e cada cena aparece uma vez só
		local s=J.sv;if not s.cv then s.cv={};for c=2,math.min(8,s.cap-1) do table.insert(s.cv,c) end end
		if not s.viu then s.viu=true;J.salva();K_.comeca(K_.abertura(),"abre",J.andar) elseif not table.find(s.cv,J.cap) then table.insert(s.cv,J.cap);J.salva();K_.comeca(K_.capitulo(J.cap),"m1",J.andar) else J.andar() end
	elseif J.cap==9 and (J.sv.fim or 0)==0 then J.sv.fim=1;J.marca();K_.comeca(K_.falso_fim(),"abre",K_.fimfalso)
	else J.andar() end
end
function J.ganha(k,p)
	if not J.ad[k] then table.insert(J.ordAd,k) end;J.ad[k]=pl(k)+1;am.ev("ad",{J.ad});som("poder");som("combo",-3,1.2);J.puf(p,cor("#ffe07a"),34,6);J.vibra();J.cola(k)
	if k=="leite" then J.vmax=math.min(16,J.vmax+2);J.vidas=math.min(J.vmax,J.vidas+2) elseif k=="bolha" then J.bolha+=1 elseif k=="carteira" then J.moedas+=15 elseif k=="chaveiro" then J.chaves+=4 elseif k=="bombona" then J.bombas+=4 elseif k=="mapa" then J.revela() end
	J.arruma_ajudantes()
end
function J.arruma_ajudantes()
	for _,x in J.aju do x.b:some() end;table.clear(J.aju);local g=J.G[1];if not g then return end;local L={};for _,k in J.sv.gatos do if k~=J.sv.gato then table.insert(L,k) end end
	for i=0,pl("amigos")-1 do local k=L[i%#L+1];table.insert(J.aju,{b=J.gato(k,.60),k=k,t="amigo",p=g.p+V(-.8-.6*i,.3),cd=1,sq=1,ang=0,r=.24,n=0,gol=0,lado=1,ult=g.p,gir=0}) end
	for i=0,pl("ratinho")-1 do table.insert(J.aju,{b=J.boneco("mon","ratocorda",.5),k="ratinho",t="rato",p=g.p+V(.7+.5*i,.3),cd=0,sq=1,ang=0,r=.24}) end
	for i=0,pl("orbita")-1 do table.insert(J.aju,{b=J.boneco("movel","o_novelo",.6) or J.boneco("mon","bolapelo",.42),k="orbita",t="orb",p=g.p,cd=0,sq=1,ang=i*TAU/pl("orbita"),r=.32}) end
end
function J.fim_sala()
	am.ev_d("li",{})
	if J.sl.t=="morte" then J.limpo=true;J.sl.limpa=true;J.fase="vira";table.clear(J.bal);local i=J.id;J.vai(function() espera(1.6);if i==J.id then J.acabou() end end);return end
	for _,g in J.G do g.fst=J.sl.t~="boss" and .75 or 1.9 end;J.limpo=true;J.sl.limpa=true;J.carga=math.min(J.carga_mx(),J.carga+1);table.clear(J.bal);J.portas(true);som("cai",-7,1.5);local p=V(0,-.2)
	for _=1,20 do if J.vago(p,.5) then break end;p=V(rr(-2.5,2.5),rr(-1.5,1.5)) end
	if pl("almofada")>0 and J.vidas>0 and rnd:NextNumber()<.22*pl("almofada") and J.vidas<J.vmax then J.vidas+=1;som("cura",-4);J.fala(J.G[1].p,"+1",cor("#ff9ac0"),1.2) end
	if J.sl.t=="boss" then
		J.poe_item("descer",V(0,-J.Z*.35));J.esco.abre();for i=0,1 do J.poe_item("peixe",V(i*1.6-.8,1.4)) end;for i=0,5 do J.poe_item("moeda",V(math.cos(i*1.05)*3.4,math.sin(i*1.05)*1.6)) end
		J.poe_item(J.cap<4 and "cx_simples" or J.cap<7 and "cx_boa" or "cx_ouro",V(0,2.1));J.sv.cofre+=8+2*math.min(J.cap,8);J.toca("m1");J.carimba("CAPÍTULO LIMPO!");J.vai(J.resgata);J.salva();return
	end
	if rnd:NextNumber()<(J.sl.t=="dura" and .40 or .10) then J.poe_item(J.cap>=5 and rnd:NextNumber()<.35 and "cx_boa" or "cx_simples",p+V(-1.2,.5)) end
	J.lut=(J.lut or 0)+1;if J.sl.t=="dura" or J.lut%2==1 then J.esco.abre() end
	if J.sl.t=="dura" then J.poe_item("bau",p);J.poe_item("bau",p+V(1.3,0));return end
	local u=rnd:NextNumber()-.04*pl("sorte");if u<.34 then for i=0,ri(1,3)-1 do J.poe_item("moeda",p+V(i*.55-.5,0)) end elseif u<.5 then J.poe_item("peixe",p) elseif u<.63 then J.poe_item("chave",p) elseif u<.76 then J.poe_item("bomba",p) elseif u<.85 then J.poe_item("bau",p) end
end
function J.resgata() -- um gato perdido por capítulo
	local k;for _,q in Da.ORD_GATOS do if (Da.GATOS[q].onde or 0)==J.cap and not table.find(J.sv.gatos,q) then k=q end end;if not k then return end
	table.insert(J.sv.gatos,k);J.salva();local i=J.id;espera(1.5);if i~=J.id then return end
	local p=(not J.G[1] or (J.G[1].p-V(0,1)).Magnitude>1) and V(0,1) or V(0,-.6);J.solto={b=J.gato(k,.94),p=p,t=0};J.puf(p,cor(Da.GATOS[k].c),40,6,.8);som("fim",-4,1.3);som("miau",-1,1.3);J.resgate={k=k,t=0}
end
function J.entra(o)
	local q=J.sl.dir[o.d]
	if q.tranca then if J.chaves<=0 then if J.tt-(J.av_t or 0)>1.4 then J.av_t=J.tt;J.fala(o.p,"precisa de chave",cor("#ffd04a"),.9);som("ui",-4,.6) end;return end
		J.chaves-=1;J.destranca(o.d);am.ev("ch",{o.d});return end
	if am.on then am.porta=o.d;return end;J.passa(q.c,OP[o.d])
end
function J.destranca(l) local q=J.sl.dir[l];q.tranca=false;J.mapa[q.c].dir[OP[l]].tranca=false;for _,o in J.port do if o.d==l then J.pinta(o,true);J.puf(o.p,cor("#ffd04a"),20,4) end end;som("poder",-5,1.3) end
function J.passa(c,de)
	J.guarda();J.fase="vira";som("pagina",-5);local i=J.id
	J.vira_sala(function() if i~=J.id then return end;J.aqui=c;local m=J.mapa[c];if m.dir[de] then m.dir[de].oculta=false;m.dir[de].tranca=false end;J.sala(de) end,3.3)
end
function J.treme(f) J.tr=math.min(1.3,math.max(J.tr,f)) end
function J.fala(p,s,c,z) table.insert(J.num,{p=p,y=1.7,t=-.15,s=s,c=c,z=(z or 1)*.8,larga=true}) end
-- ---------- avisos no chão: enchem e disparam
function J.avisa(x,a,T,f) am.ev_d("av",{x and x.nid or -1,a,T});table.insert(J.avs,{n=J.avisoN(a),x=x,a=a,t=0,T=T,f=f}) end
function J.tira_avisos(x) for i=#J.avs,1,-1 do if J.avs[i].x==x then J.avs[i].n:some();table.remove(J.avs,i) end end end
function J.na_zona(a,p,r) if a.c then return (p-a.p).Magnitude<a.r+r*.4 end;return (seg(p,a.p,a.p+a.d*a.l)-p).Magnitude<a.w+r*.4 end
function J.bate_zona(a,c,nome)
	am.ev_d("bz",{a,c,nome})
	if a.c then J.puf(a.p,c,16,a.r*3,.4);J.onda(a.p,a.r,c) else for i=0,2 do J.puf(a.p+a.d*a.l*(i+.5)/3,c,6,2.4,.4) end;J.raio{a=a.p,b=a.p+a.d*a.l,t=.25,c=c,z=a.w} end
	for _,g in J.G do if J.na_zona(a,g.p,g.r) then J.machuca(g,nome) end end
end
function J.poca(p,r,t,k,c,nome) if am.cli and not am.rx then return end;am.ev_d("pc",{p,r,t,k,c,nome});if #J.poc>26 then table.remove(J.poc,1).n:some() end;table.insert(J.poc,{n=J.pocaN(p,r,c,k),p=p,r=r,t=t,T=t,k=k,c=c,nm=nome}) end
local function na_cola(p) for _,o in J.poc do if o.k=="cola" and (o.p-p).Magnitude<o.r then return true end end end
local function passo_poc(d)
	for i=#J.poc,1,-1 do local o=J.poc[i];if not o then continue end;o.t-=d;local id=o.T-o.t;o.n:quadro(.55+.45*math.min(1,id*3),math.min(1,id*3)*math.min(1,math.max(0,o.t)*2));if o.t<=0 then o.n:some();table.remove(J.poc,i);continue end
		if o.k~="cola" and id>.4 and o.t>.25 and pl("asas")==0 then for _,g in J.G do if g.pul<=0 and g.bote<=0 and (g.p-o.p).Magnitude<o.r*.86 then J.machuca(g,o.nm) end end end end
end
function J.bala(x,p,v,r,o) if #J.bal>150 or (am.cli and not am.rx) then return end;local q={p=p,v=v,r=r or .22,t=6,c=x.c,nm=x.nm,h=0,fg=1};for k,y in o or {} do q[k]=y end;table.insert(J.bal,q);am.bala(x,q) end
function J.arco(x,q,T,r) am.ev_d("mo",{x.nid or 0,q,T,r});table.insert(J.bal,{p=x.p,q0=x.p,z=q,arco=0,T=T,v=Z0,r=r,t=9,c=x.c,nm=x.nm,h=0,fg=12}) end
function J.leque(x,n,ab,vel,d,r) for i=0,n-1 do J.bala(x,x.p+d*x.r*.6,gira(d,(i-(n-1)*.5)*ab)*vel,r) end end
function J.anel(x,n,vel,a0,r) for i=0,n-1 do J.bala(x,x.p,fa((a0 or 0)+i*TAU/n)*vel,r) end end
-- ---------- quadro a quadro
function J.mira(g) -- monstro mais perto, com preferência para onde o gato anda
	local a=g.mv.Magnitude>.2 and g.mv.Unit or g.ua;local D=Da.GATOS[g.k];local pt=D.at=="espada" or D.at=="garra" or D.at=="martelo" or D.at=="miado";local alc=pt and D.alc+1 or 9;local me,o=99,a
	for _,x in J.mon do if not x.som_ and x.hp>0 then local q=x.p-g.p;local l=q.Magnitude-x.r;if l<alc then local n=math.max(l,0)+(pt and .55 or 1.3)*math.abs(dif(a,q))+(x.dis and 4 or 0);if n<me then me=n;o=un(q) end end end end
	return o
end
function J.pula() local g=J.G[1];if J.fase~="jogo" or not g or g.fan or g.preso or g.pcd>0 or g.bote>0 then return end;g.pul=.26;g.pcd=.85;g.bd=un(g.mv.Magnitude>.3 and g.mv or g.ua);g.inv=math.max(g.inv,.38);som("dash",-3,.9);J.puf(g.p,cor("#e8dcc8"),7,2,.3) end
local function passo_gato(g,d)
	g.pcd=math.max(0,g.pcd-d);if g.fan then am.passo_fan(g,d);return end;if g.preso then J.fug.passo_preso(g,d);return end;local D=Da.GATOS[g.k];g.cd-=d;g.inv=math.max(0,g.inv-d);local alvo=lim(g.mv,1)*J.passoV()*((g.pul<=0 and pl("asas")==0 and na_cola(g.p)) and .5 or 1)
	if g.bote>0 then g.bote-=d;alvo=g.bd*17;g.v=alvo end;if g.pul>0 then g.pul-=d;alvo=g.bd*11;g.v=alvo end
	g.v=g.v:Lerp(alvo,math.min(1,d*13));g.emp=g.emp:Lerp(Z0,math.min(1,d*7));g.p+=(g.v+g.emp)*d
	if g.at~=Z0 then g.ua=g.at elseif g.mv.Magnitude>.1 then g.ua=g.mv.Unit end
	if D.at=="raio" then
		if g.at~=Z0 then g.car=math.min(1,g.car+d/J.cad());if g.car>=1 and g.n==0 then g.n=1;som("ui",-6,1.8) end
		elseif g.car>0 then g.ua=J.mira(g);if g.car>=1 then J.ataca(g,g.ua) elseif g.car>.12 then J.ataca(g,g.ua,g.car*.35) end;g.car=0;g.n=0 end
	elseif g.at~=Z0 and g.cd<=0 then local luas=0;for _,q in J.tir do if q.lua and not q.am then luas+=1 end end;if D.at~="lua" or luas<2*(1+pl("gemeos")) then g.cd=J.cad();J.ataca(g,g.at) end end
	for _,o in J.port do local v=DV[o.d];local w=g.p-o.p;if math.abs(w:Dot(V(v.Y,-v.X)))<.72 and w:Dot(v)>-.34 and (g.mv:Dot(v)>.25 or (am.on and not J.sl.dir[o.d].tranca)) and J.limpo then J.entra(o);if J.fase~="jogo" then return end end end
	if pl("asas")==0 then g.p=J.empurra(g.p,g.r*.85) end;g.p=prende(g.p,g.r*.7)
end
local function passo_mon(d)
	for _,x in cop(J.mon) do
		if x.hp<=0 or not table.find(J.mon,x) then continue end;x.nasc=math.max(0,x.nasc-d);x.lento=math.max(0,x.lento-d)
		if x.fo>0 then x.fo-=d;x.ft-=d;if x.ft<=0 then x.ft=.5;J.fere(x,x.fd*.5,Z0,x.fc,.8);if x.hp<=0 then continue end end end
		x.p+=x.vv*d*3;x.vv=x.vv:Lerp(Z0,math.min(1,d*6));local g=J.perto(x.p);if not g then return end
		if x.tonto>0 then x.tonto-=d
		elseif x.dis then local so=true;for _,y in J.mon do if not y.dis then so=false end end;if (g.p-x.p).Magnitude<1.9 or so then J.acorda(x) end
		elseif x.boss then if x.st=="pulo" then J.pensa(x,d) elseif not x.ocup and x.nasc<=0 then local w=J.vit(x).p-x.p;x.dir=un(w);if w.Magnitude>(x.fug and .5 or 2) then x.p+=x.dir*(x.fug and J.fug.vel() or 1.1)*d end end
		elseif x.nasc<=0 then J.pensa(x,d) end
		if J.fase~="jogo" then return end;if x.hp<=0 then continue end
		if x.st~="pulo" and not x.voa then x.p=J.empurra(x.p,x.r*.85) end;x.p=prende(x.p,x.r)
		if x.nasc<=0 and not x.som_ and not x.dis and x.y<1 and x.st~="surge" then for _,g in J.G do if (g.p-x.p).Magnitude<math.min((x.r+g.r)*.82,x.r*(Da.CORPO[x.k] or .8)+g.r*.8) and g.bote<=0 and g.pul<=0 then J.machuca(g,x.nm) end end end
	end
	for i=1,#J.mon do for j=i+1,#J.mon do local a,b=J.mon[i],J.mon[j];local w=a.p-b.p;local m=(a.r+b.r)*.95;local l=w.Magnitude;if l<m and l>.01 then local k=w/l*(m-l)*.5*math.min(1,d*10);if not a.boss then a.p=prende(a.p+k,a.r) end;if not b.boss then b.p=prende(b.p-k,b.r) end end end end
	if #J.mon==0 and not J.limpo and J.fase=="jogo" then J.fim_sala() end
end
local function passo_tiros(d)
	local X,Z=J.X,J.Z
	for i=#J.tir,1,-1 do
		local p=J.tir[i];if not p then continue end;J.Q=p.am;p.t-=d;local fora=p.t<=0
		if p.h>0 then local m,md=nil,5;for _,x in J.mon do local l=(x.p-p.p).Magnitude;if x.hp>0 and not x.som_ and not x.dis and l<md then md=l;m=x end end;if m then local s=p.v.Magnitude;p.v=un(p.v:Lerp(un(m.p-p.p)*s,math.min(1,d*p.h)))*s end end
		if p.volta then if p.ida>0 then p.ida-=p.v.Magnitude*d;if p.ida<=0 then p.im={} end elseif p.am or J.G[1] then local w=(p.am or J.G[1]).p-p.p;p.v=p.v:Lerp(un(w)*12,math.min(1,d*9));if w.Magnitude<.5 then fora=true end end end
		p.p+=p.v*d
		if math.abs(p.p.X)>X or math.abs(p.p.Y)>Z then
			if p.volta then p.ida=math.min(p.ida,.001);p.p=prende(p.p,.02) elseif p.q>0 then p.q-=1;p.im={};p.v=V(math.abs(p.p.X)>X and -p.v.X or p.v.X,math.abs(p.p.Y)>Z and -p.v.Y or p.v.Y);p.p=prende(p.p,.03);J.puf(p.p,p.c,2,2,.25) else fora=true end end
		if not fora and not p.lua then for _,o in cop(J.obs) do local w=p.p-o.p;if w.Magnitude<o.r+p.r*.4 then
			if o.cx then J.quebra(o);fora=p.f<=0 elseif p.q>0 and p.v:Dot(w)<0 then p.q-=1;local n=un(w);p.v-=n*2*p.v:Dot(n);p.p=o.p+n*(o.r+p.r*.45) else fora=true end;break end end end
		if not fora then for _,x in cop(J.mon) do
			if x.som_ or x.hp<=0 or p.im[x] or (x.p-p.p).Magnitude>x.r+p.r then continue end
			p.im[x]=true;J.acerta(x,p.d,un(p.v),{frio=p.frio,fogo=p.fogo})
			if p.div then p.div=false;for _,k in {-1,1} do table.insert(J.tir,{p=p.p,v=gira(p.v,k*.8),d=p.d*.4,r=.17,t=.5,fg=p.fg,c=p.c,h=0,q=0,f=0,im={[x]=true},frio=0,div=false,volta=false,ida=0,am=J.Q}) end end
			if p.f<=0 then fora=true;break end;p.f-=1 end end
		if fora and p.planeta then J.explode(p.p,1.45*(1+.22*pl("gigante")),p.planeta,p.c,false) end
		if fora then J.puf(p.p,p.c,4,2.5,.25);tira(J.tir,p) end
	end
	J.Q=nil;local g=J.G[1]
	for i=#J.bal,1,-1 do
		local p=J.bal[i];if not p then continue end;p.t-=d
		if p.arco then p.arco+=d/p.T;p.p=p.q0:Lerp(p.z,math.min(1,p.arco));if p.arco>=1 then table.remove(J.bal,i) end;continue end
		if p.h>0 and g then local s=p.v.Magnitude;local al=J.perto(p.p);p.v=un(p.v:Lerp(un(al.p-p.p)*s,math.min(1,d*p.h)))*s end;p.p+=p.v*d
		if (p.q or 0)>0 and (math.abs(p.p.X)>X or math.abs(p.p.Y)>Z) then p.q-=1;J.puf(p.p,p.c,3,2,.25);p.v=V(math.abs(p.p.X)>X and -p.v.X or p.v.X,math.abs(p.p.Y)>Z and -p.v.Y or p.v.Y);p.p=prende(p.p,.03) end
		local fora=p.t<=0 or math.abs(p.p.X)>X+.1 or math.abs(p.p.Y)>Z+.1;if not fora then for _,o in J.obs do if (o.p-p.p).Magnitude<o.r+p.r*.2 then fora=true;break end end end
		if not fora and g and (g.p-p.p).Magnitude<g.r*.72+p.r*.7 then if g.inv<=0 and not g.fan then J.machuca(g,p.nm);if J.fase~="jogo" then return end end;fora=true end
		if am.on and not fora then for _,a in am.vl do if not a.fan and a.pul<=0 and (a.p-p.p).Magnitude<a.r*.72+p.r*.7 then fora=true end end end
		if fora then J.puf(p.p,p.c,3,2,.25);tira(J.bal,p) end
	end
end
local function passo_itens(d)
	for _,q in cop(J.itens) do q.t+=d;q.esp=math.max(0,q.esp-d);local g=J.G[1];local w=g.p-q.p;local l=w.Magnitude
		if q.preco==0 and (q.k=="moeda" or q.k=="chave" or q.k=="bomba") and l<1.7 and q.esp<=0 and not g.fan then q.p+=un(w)*d*5 end
		if q.esp<=0 and l<q.r+g.r*.8 then J.pega(q);if J.fase~="jogo" then return end end end
	for _,o in cop(J.bom) do o.t-=d;if o.t<=0 then tira(J.bom,o);o.b:some();J.estoura(o) end end
end
local function lang(a,b,t) local q=(b-a+PI)%TAU-PI;return a+q*t end;J.u.lang=lang
local function passo_aju(d)
	local g=J.G[1];if not g then return end;local ant=g.p
	for _,x in J.aju do
		x.cd-=d;x.sq+=(1-x.sq)*math.min(1,d*9)
		if x.t=="amigo" then local w=ant-x.p;if w.Magnitude>1.05 then x.p+=un(w)*math.min(w.Magnitude-1.05,d*7);x.ang=lang(x.ang,math.atan2(w.X,w.Y),math.min(1,d*8)) end;ant=x.p
			if x.cd<=0 and g.at~=Z0 then x.cd=Da.GATOS[x.k].cad*2.2;J.ataca(x,g.at,.55,true);x.ang=math.atan2(g.at.X,g.at.Y) end
		elseif x.t=="rato" then local m,md=nil,99;for _,y in J.mon do local l=(y.p-x.p).Magnitude;if not y.som_ and not y.dis and y.hp>0 and l<md then md=l;m=y end end
			local w=(m and m.p or g.p+V(.9,.2))-x.p;if w.Magnitude>.4 then x.p+=un(w)*5.6*d;x.ang=lang(x.ang,math.atan2(w.X,w.Y),math.min(1,d*10)) end;if m and md<m.r+.45 and x.cd<=0 then x.cd=.45;x.sq=.6;J.acerta(m,6*esc_(),un(w),{fura=true}) end
		else x.ang+=d*2.9;x.p=g.p+fa(x.ang)*1.35;for i=#J.bal,1,-1 do local b=J.bal[i];if not b.arco and (b.p-x.p).Magnitude<x.r+b.r then J.puf(b.p,b.c,4,2,.3);table.remove(J.bal,i) end end
			if x.cd<=0 then for _,y in cop(J.mon) do if (y.p-x.p).Magnitude<y.r+x.r then x.cd=.28;J.acerta(y,7*esc_(),un(y.p-g.p),{fura=true});break end end end end
	end
end
function J.quadro(dr)
	am.quadro(dr);if J.pausado and not am.on then if J.painel then J.painel(0) end;return end
	if J.cine then J.cine.quadro(math.min(dr,.05)) end
	local d=math.min(dr,.05)*J.escT;J.tt+=d;J.anda_fila(d);J.tr=math.max(0,J.tr-d*2.6)
	if J.fase=="jogo" then
		J.tempo+=d;J.manda();am.porta="";for _,g in J.G do if am.on and J.tela~="" then g.mv=Z0;g.at=Z0 end;passo_gato(g,d) end
		if J.fase=="jogo" then if am.cli then am.passo_mon(d) else passo_mon(d) end end;if J.fase=="jogo" then J.passo_golpes(d) end;if J.fase=="jogo" then passo_poc(d) end;if J.fase=="jogo" then am.passo(d) end;if J.fase=="jogo" then passo_tiros(d) end;if J.fase=="jogo" then passo_itens(d) end;if J.fase=="jogo" then passo_aju(d) end;if J.fase=="jogo" then am.portas(d) end
	end
	if J.fase=="jogo" and J.fug.on then J.fug.passo(d) end;J.esco.passo(d);J.tut.passo(d)
	if J.fase=="jogo" then for i=#J.avs,1,-1 do local a=J.avs[i];if not a then continue end;a.t+=d;if a.x and a.x.k=="balao" then a.a.p=a.x.p end;a.n:quadro(math.min(1,a.t/a.T),a.a);if a.t>=a.T then a.n:some();tira(J.avs,a);a.f(a.a) end end end
	if J.pr then J.passo_praca(d) end;J.passo_mortos(d);J.desenha(d);J.fil.passo(d)
end
end
