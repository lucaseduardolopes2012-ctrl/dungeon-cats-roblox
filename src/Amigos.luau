-- jogar junto (amigos.gd traduzido): cada aparelho move o próprio gato na hora; quem comanda a turma cuida dos monstros e avisa os outros. O servidor só repassa os recados.
return function(J)
local Da=J.Da;local V=Vector2.new;local Z0=Vector2.zero;local U=J.u;local cor=U.cor;local PI=math.pi;local rnd=J.rnd
local TIQUE=1/15;local STS={"","pulo","acende","mira","corre","tonto","sopra","surge","varre","desliza","bum"};local PORTAS={"","N","S","W","E","P"}
local A={on=false,dono=false,cli=false,rx=false,A={},vl={},porta="",run=0,modo="segue",ser=0,ser_alvo=0,jog={},eu=0,chefe=0,cap=0,ct={p="",s=0,t=0},aviso="",tav=0,tur={},tt0=0};J.am=A
local RE=J.MP;local ev_={};local bb={};local dm={};local tk=0;local seg={};local nid=0;local M={};local nov={};local tp=0;local tq=0;local atras=0
local NOMES={};for _,L in {Da.MON,Da.BOSS} do for _,q in L do NOMES[q.n]=true end end;for _,s in {"Uma explosão","Um monstro"} do NOMES[s]=true end
local FALAS={};for _,s in {"SURPRESA!","CLANC","QUAC!","FÚRIA!","PUXOU!","PUXA!","ENGASGOU!"} do FALAS[s]=true end
local function nome_ok(s) if type(s)~="string" then return "Um monstro" end;if NOMES[s] then return s end;for n in NOMES do if string.sub(s,1,#n)==n then return n end end;return "Um monstro" end
local function n_(x) return type(x)=="number" and x==x and math.abs(x)<1e6 and x or 0 end
local function v_(x) return typeof(x)=="Vector2" and x.X==x.X and x.Y==x.Y and x or Z0 end
local function conta_(t) local n=0;for _ in t do n+=1 end;return n end
function A.ficha() return {g=J.sv.gato,r=J.sv.roupa[J.sv.gato] or {},f=J.sv.seg or {},c=J.sv.mora or {}} end
function A.diz_ficha() if A.eu>0 or J.pr then RE:FireServer("ficha",A.ficha()) end end
function A.no_po(k) for _,q in A.tur do if q.po==k then return q,q.t>=0 and math.max(0,q.t-(os.clock()-A.tt0)) or -1 end end end -- turma que está no círculo k e quanto falta
function A.np() return A.on and math.max(1,conta_(A.jog)) or 1 end
function A.dentro() return A.eu>0 end
function A.sou() return A.eu>0 and A.eu==A.chefe end
function A.nome(i) local q=A.jog[i or A.chefe];return q and q.n or "" end
function A.diz(s) A.aviso=s;A.tav=3.4 end
function A.espera_txt() if not A.on then return "" end;if J.fase=="espera" then return "Esperando os amigos..." end;if A.cli and A.sem>2.5 then return "Sem sinal de quem comanda a turma..." end;return "" end
A.sem=0
local function manda(p,t,a) RE:FireServer("m",p,t,a) end
-- ---------- entrar e sair
function A.entra(id) RE:FireServer("entra",A.ficha(),id or 0) end
function A.sai() RE:FireServer("sai");A.desliga() end
local function some(i) local g=A.A[i];if not g then return end;A.A[i]=nil;for k=#A.vl,1,-1 do if A.vl[k]==g then table.remove(A.vl,k) end end;if J.Q==g then J.Q=nil end
	for k=#J.tir,1,-1 do if J.tir[k].am==g then table.remove(J.tir,k) end end;for _,o in J.bom do if o.am==g then o.t=0;o.am={p=o.p,ad={}} end end;if g.perto then J.puf(g.p,cor(Da.GATOS[g.k].c),16,4) end;g.b:some() end
local function cria(i)
	some(i);local f=A.jog[i];if not f then return end;local k=Da.GATOS[f.g] and f.g or "caramelo";local ro={};if type(f.r)=="table" then for l,q in f.r do if Da.ROUPA[q] and Da.ROUPA[q].s==l then ro[l]=q end end end
	local g=J.faz_gato(k,V(0,1),ro);g.am=true;g.ad={};g.i=i;g.nome=f.n;g.vid=Da.GATOS[k].vid;g.vmx=g.vid;g.ser=-9;g.id=9;g.rp=g.p;g.rv=Z0;g.porta="";g.livro=false;g.novo_=true;A.A[i]=g end
local function liga(d) A.on=true;A.dono=d;A.cli=not d;A.ser=d and 0 or -1;A.ser_alvo=0;seg={};nov={};ev_={};dm={};bb={};M={};A.sem=0;tp=0;tq=0;atras=0;A.modo="segue";A.ct.p="";J.pausado=false;for i in A.jog do if i~=A.eu then cria(i) end end end
function A.desliga() A.on=false;A.dono=false;A.cli=false;A.rx=false;seg={};nov={};ev_={};dm={};bb={};M={};J.Q=nil;for i in table.clone(A.A) do some(i) end;A.vl={};J.escT=1 end
function A.para(msg) A.diz(msg);A.tav=6;A.desliga();J.pausado=false;J.fundo();J.toca("m1");J.abre("amigos") end
function A.comeca(cont) if not A.sou() then return end;liga(true);J.fecha();J.rec_novo=false;J.fase="vira";J.vira_sala(cont=="fuga" and J.fug.novo or cont and J.continua or J.novo,1.55) end
-- ---------- recados que saem
function A.ev(n,a) if A.on and not A.rx then table.insert(ev_,{n,a}) end end
function A.ev_d(n,a) if A.dono and A.on then table.insert(ev_,{n,a}) end end
function A.bala(x,q) if A.dono and A.on then table.insert(bb,{x.nid or 0,q.p,q.v,q.r,q.h,q.t,q.fg,q.q or 0}) end end
function A.dano(x,d,e) if not x.nid then return end;local q=dm[x.nid];if not q then q={x.nid,0,Z0,{}};dm[x.nid]=q end;q[2]+=d;q[3]+=e;return q end
function A.efeito(x,o) local z=A.dano(x,0,Z0);if not z then return end;local q=z[4];for k,v in o do if k=="vv" then q.vv=(q.vv or Z0)+v elseif k=="fc" then q.fc=v else q[k]=math.max(q[k] or 0,v) end end end
local function conta(x) return {x.k,x.p,x.f_ or 1,x.ouro==true,x.nid,x.hp,x.mx,x.fei or 0,x.dis==true} end
function A.nasceu(x,n,f) if not n then nid=nid%60000+1;n=nid end;x.nid=n;x.f_=f;x.rp=x.p;x.rv=Z0;x.id=0;x.sqm=0;if not A.on then return end;M[n]=x;if A.dono then table.insert(ev_,{"na",conta(x)}) elseif J.pl("sino")>0 then J.ef(x,{tonto=x.boss and .8 or 1.2+.6*J.pl("sino")}) end end
function A.morreu(x) if not A.on or not x.nid then return end;M[x.nid]=nil;if A.dono then table.insert(ev_,{"mr",{x.nid,x.p,x.vv}}) end end
local TM=44
local function foto() local b=buffer.create(#J.mon*TM);local o=0
	for _,x in J.mon do buffer.writeu16(b,o,x.nid or 0);local i=o+2;for _,v in {x.p.X,x.p.Y,x.dir.X,x.dir.Y,x.y,math.clamp(x.hp/math.max(1,x.mx),0,1),math.max(x.sqm or 0,x.sq),x.t,x.pu or 0} do buffer.writef32(b,i,v);i+=4 end
		buffer.writeu8(b,i,table.find(STS,x.st) or 1);buffer.writeu8(b,i+1,(x.ocup and 1 or 0)+(x.som_ and 2 or 0)+(x.dis and 4 or 0)+(x.fu and 8 or 0)+((x.ocup and x.ug=="puxa") and 16 or 0)+(x.lento>0 and 32 or 0)+(x.tonto>0 and 64 or 0));buffer.writeu8(b,i+2,x.fo>0 and (x.fci or 1)+1 or 0);buffer.writeu8(b,i+3,math.floor(math.clamp(x.nasc,0,2)*100));x.sqm=0;o+=TM end;return b end
local function estado() local g=J.G[1];if not g or (J.fase~="jogo" and J.fase~="morte") then return false end;local b=buffer.create(30);for i,v in {g.p.X,g.p.Y,g.v.X,g.v.Y,g.ua.X,g.ua.Y} do buffer.writef32(b,(i-1)*4,v) end
	buffer.writeu8(b,24,(g.at~=Z0 and 1 or 0)+(g.pul>0 and 2 or 0)+(g.bote>0 and 4 or 0)+(g.fan and 8 or 0)+(J.tela~="" and 16 or 0)+(g.preso and 32 or 0));buffer.writeu8(b,25,table.find(PORTAS,A.porta) or 1);buffer.writeu8(b,26,math.clamp(J.vidas,0,99));buffer.writeu8(b,27,math.clamp(J.vmax,0,99));buffer.writeu8(b,28,math.floor(math.clamp(g.car,0,1)*255));buffer.writeu8(b,29,math.floor(math.clamp(g.rev or 0,0,1)*255));return b end
local function tique() tk=0;if #bb>0 then table.insert(ev_,1,{"ba",{bb}});bb={} end;if next(dm) then local L={};for _,q in dm do table.insert(L,q) end;table.insert(ev_,{"da",{L}});dm={} end
	manda(0,1,{A.ser,estado(),ev_,(A.dono and J.fase=="jogo") and foto() or false});ev_={} end
-- ---------- recados que chegam
local trata
local function vira_fan(g) g.fan=true;g.rev=0;g.inv=99;g.dor=0;g.car=0;g.at=Z0;J.puf(g.p,cor("#a8d8ff"),24,4,.7) end;A.vira_fan=vira_fan
local function desvira(g) g.fan=false;g.rev=0;g.inv=2;J.puf(g.p,cor("#fff0b0"),30,5,.7);J.onda(g.p,1.8,cor("#fff0b0"));J.som("cura",-2);J.fala(g.p,"LEVANTOU!",cor("#ffe08a"),1.3);g.fst=.75 end
local function nasce_cli(a)
	if M[a[5]] then return end;local x
	if Da.MON[a[1]] then x=J.nasce(a[1],v_(a[2]),n_(a[3]),a[4]==true,a[5]);if x.dis and not a[9] then J.acorda(x) end elseif Da.BOSS[a[1]] then J.cria_boss(a[1],a[8],a[5]);x=J.boss elseif a[1]=="morte" then J.cria_morte(a[5]);x=J.boss else return end
	x.hp=n_(a[6]);x.mx=math.max(1,n_(a[7])) end
local function poe_foto(b)
	for o=0,buffer.len(b)-TM,TM do local x=M[buffer.readu16(b,o)];if not x then continue end;local function h(i) return n_(buffer.readf32(b,o+2+i*4)) end
		local f=buffer.readu8(b,o+39);local st=STS[buffer.readu8(b,o+38)] or "";local hf=h(5);x.hp=math.max(.01,hf)*x.mx;if hf<(x.hf or 1)-.001 then x.pi=math.max(x.pi,.75) end;x.hf=hf
		if x.dis and bit32.band(f,4)==0 then J.acorda(x) end;x.som_=bit32.band(f,2)>0;x.ocup=bit32.band(f,1)>0;if x.boss then x.fu=bit32.band(f,8)>0 end;x.puxa=bit32.band(f,16)>0;x.lento=bit32.band(f,32)>0 and .25 or 0;x.tonto=bit32.band(f,64)>0 and .25 or 0
		local fc=buffer.readu8(b,o+40);if fc>0 then x.fo=.25;x.fc=J.FC[fc] or x.fc end;local sq=h(6);if sq>1.09 and sq>(x.sqv or 1)+.02 then x.sq=math.max(x.sq,sq) end;x.sqv=sq;x.t=h(7);local di=V(h(2),h(3));if di.Magnitude>.1 then x.dir=di end
		if x.st=="pulo" and (x.pu or 1)<1 then continue end;if st=="pulo" then continue end
		x.st=st;local p=V(h(0),h(1));local dt=math.clamp(x.id,.03,.3);x.rv=(p-x.rp).Magnitude<2.2 and U.lim((p-x.rp)/dt,14) or Z0;if (p-x.p).Magnitude>2.2 then x.p=p end;x.rp=p;x.id=0;x.ry=h(4) end end
local function poe_estado(g,s,b)
	local function h(i) return n_(buffer.readf32(b,i*4)) end;local p=V(h(0),h(1));local f=buffer.readu8(b,24);if s~=g.ser or (p-g.p).Magnitude>4 then g.p=p end
	g.ser=s;g.rp=p;g.rv=V(h(2),h(3));g.ua=V(h(4),h(5));g.at=bit32.band(f,1)>0 and g.ua or Z0
	if bit32.band(f,2)>0 and g.pul<=0 and g.id<.5 and not g.fp then g.pul=.26;g.bd=g.rv.Magnitude>.1 and g.rv.Unit or g.ua end;g.fp=bit32.band(f,2)>0;g.bote=bit32.band(f,4)>0 and .12 or 0;local fan=bit32.band(f,8)>0;g.livro=bit32.band(f,16)>0;local pr_=bit32.band(f,32)>0;if pr_ and not g.preso then A.diz(g.nome.." entalou! Chegue perto para puxar") end;g.preso=pr_ or nil;g.porta=PORTAS[buffer.readu8(b,25)] or ""
	local vi=buffer.readu8(b,26);if vi<g.vid and not fan and not g.novo_ then g.dor=1;g.sq=.6;if s==A.ser then J.som("dano",-9) end end;g.novo_=false;g.vid=vi;g.vmx=buffer.readu8(b,27);g.car=g.k=="pelado" and buffer.readu8(b,28)/255 or 0;g.rev=buffer.readu8(b,29)/255;g.id=0
	if fan and not g.fan then vira_fan(g);A.diz(g.nome.." caiu! Fique perto para levantar");J.som("miau",-6,.7) elseif not fan and g.fan then desvira(g);A.diz(g.nome.." levantou") end end
local function entra_(f) J.bilhete=nil;J.pausado=false;if J.tela~="" then J.fecha() end;if J.cine and J.cine.ativo then J.cine.troca(f);return end;if J.fase=="espera" then f() else J.fase="vira";J.vira_sala(f,1.55) end end
local function kit(c) J.zera();J.cap=c;for _=1,2*(c-1) do local q=J.sorteia_ad();if not J.ad[q] then table.insert(J.ordAd,q) end;J.ad[q]=(J.ad[q] or 0)+1;if q=="leite" then J.vmax=math.min(16,J.vmax+2);J.vidas=J.vmax end end;J.moedas=5+3*c end
local function prepara(c,ru,mo) A.run=ru;local p=J.sv.pontom;if mo=="novo" then J.zera() elseif mo=="volta" then if p and p.run==ru and p.cap==c then J.restaura(p) else kit(c) end end;J.cap=c;if J.vidas<=0 then J.vidas=math.min(3,J.vmax) end;J.carga=math.max(J.carga,0) end
local function novo_cap(m,c,ru,mo,s) A.ser_alvo=s;entra_(function() prepara(c,ru,mo);J.mapa=m;J.sl={};local k=next(m);if k and m[k].t=="morte" then J.aqui="0,0";J.vidas=J.vmax;J.carga=3;J.marca();J.sala("") else J.chega() end end) end
local CLI={}
function CLI.cap(a) novo_cap(a[1],n_(a[2]),n_(a[3]),a[4],n_(a[5])) end
function CLI.vai(a) A.ser_alvo=n_(a[3]);J.bilhete=nil;if J.fase=="jogo" and J.mapa[a[1]] then if J.tela~="" then J.fecha() end;J.passa(a[1],a[2]) end end
function CLI.de() J.bilhete=nil;A.ser_alvo=A.ser;if J.fase=="jogo" then if J.tela~="" then J.fecha() end;J.desceu() end end
function CLI.pe() J.perdeu() end
function CLI.li() if J.fase=="jogo" and not J.limpo then J.fim_sala() end end
CLI.na=nasce_cli
function CLI.mr(a) local x=M[a[1]];if not x then return end;x.hp=0;x.vv=v_(a[3]);if (x.p-v_(a[2])).Magnitude>1.2 then x.p=v_(a[2]) end;J.morre(x) end
function CLI.ba(a) A.rx=true;for _,q in a[1] do local x=M[q[1]] or {c=cor("#ff6a7a"),nm="Um monstro"};J.bala(x,v_(q[2]),v_(q[3]),n_(q[4]),{h=n_(q[5]),t=n_(q[6]),fg=n_(q[7]),q=q[8]>0 and q[8] or nil}) end;A.rx=false end
function CLI.av(a) J.avisa(M[a[1]],a[2],n_(a[3]),function() end) end
function CLI.bz(a) J.bate_zona(a[1],a[2],nome_ok(a[3])) end
function CLI.pc(a) A.rx=true;J.poca(v_(a[1]),n_(a[2]),n_(a[3]),a[4],a[5],nome_ok(a[6]));A.rx=false end
function CLI.mo(a) local x=M[a[1]];if x then J.arco(x,v_(a[2]),n_(a[3]),n_(a[4])) end end
function CLI.sa(a) local x=M[a[1]];if x then x.p=x.p:Lerp(v_(a[2]),.5);J.salta(x,v_(a[3]),n_(a[4]),n_(a[5])) end end
function CLI.gv(a) J.golpe_cli(M[a[1]],a[2],a[3]) end
function CLI.va(a) J.varrida(v_(a[1]),n_(a[2])) end
function CLI.pu(a) J.puxada(a[1],v_(a[2]),a[3]) end
function CLI.ex(a) J.explode(v_(a[1]),n_(a[2]),0,a[3],a[4],nome_ok(a[5])) end
function CLI.so(a) J.som(a[1],n_(a[2]),n_(a[3])) end
function CLI.fa(a) if FALAS[a[2]] then J.fala(v_(a[1]),a[2],a[3],n_(a[4])) end end
function CLI.ra(a) local o=a[1];J.raio{a=v_(o.a),b=v_(o.b),t=n_(o.t),c=o.c,z=o.z} end
function CLI.fg(a) if J.fug.on then J.fug.recebe(a[1]) end end
function CLI.fe(a) if J.fug.on then J.fug.moedas(v_(a[1]),5) end end
function CLI.tr(a) J.treme(n_(a[1])) end
function CLI.pf(a) J.puf(v_(a[1]),a[2],math.min(60,n_(a[3])),n_(a[4]),n_(a[5])) end
function CLI.ct(a) A.ct={p=a[1],s=n_(a[2]),t=1.4} end
local TOD={}
function TOD.at(g,a) if J.fase=="jogo" then g.ua=U.fa(n_(a[1]));J.ataca(g,g.ua,n_(a[2])) end end
function TOD.tq(g) if J.fase=="jogo" then J.truque_(g) end end
function TOD.bo(g,a) if J.fase=="jogo" then J.poe_bomba(v_(a[1]),g) end end
function TOD.ad(g,a) g.ad=type(a[1])=="table" and a[1] or {} end
function TOD.qb(g,a) for _,o in table.clone(J.obs) do if o.i==a[1] then A.rx=true;J.quebra(o);A.rx=false end end end
function TOD.sg(g,a) local q=J.sl.dir and J.sl.dir[a[1]];if q and q.oculta then J.abre_segredo(a[1]) end end
function TOD.ch(g,a) local q=J.sl.dir and J.sl.dir[a[1]];if q and q.tranca then J.destranca(a[1]) end end
function TOD.da(g,a) if not (A.dono and J.fase=="jogo") then return end
	for _,q in a[1] do local x=M[q[1]];if not x or x.hp<=0 then continue end;J.Q=nil;local e=q[4];local n0=#J.num;if n_(q[2])>0 then J.fere(x,q[2],v_(q[3])) end;if #J.num>n0 then J.num[#J.num].z*=.62 end
		if x.hp>0 and type(e)=="table" and next(e) then if x.dis then J.acorda(x) end;if x.boss and e.vv then e.vv*=.6 end;J.ef(x,e) end end end
local function faz(i,n,a) if i==A.chefe and A.cli and CLI[n] then CLI[n](a);return end;local g=A.A[i];if g and TOD[n] then TOD[n](g,a) end end
function trata(i,a)
	local g=A.A[i];if g and typeof(a[2])=="buffer" and buffer.len(a[2])>=30 then poe_estado(g,a[1],a[2]) end
	if a[1]>A.ser then if #seg<600 then table.insert(seg,{i,{a[1],false,a[3],a[4]}}) end;return end
	local velho=a[1]<A.ser;for _,e in a[3] do if velho and e[1]~="ad" then continue end;if A.on then local ok,er=xpcall(faz,function(x) return tostring(x).." "..debug.traceback() end,i,e[1],e[2]);if not ok then A.rx=false;J.Q=nil;J.erro("MP "..tostring(e[1]).." "..er) end end end
	if not velho and A.cli and A.on and i==A.chefe and typeof(a[4])=="buffer" then poe_foto(a[4]) end end
local function boas(a) liga(false);A.ser=n_(a[5])-1;A.ser_alvo=n_(a[5]);entra_(function() prepara(n_(a[2]),n_(a[3]),"volta");J.mapa=a[1];J.sl={};J.aqui=a[4];if J.pl("mapa")>0 then J.revela() end;J.sala("");J.marca();for _,q in a[6] do nasce_cli(q) end;if a[7] then J.poe_item("descer",V(0,-J.Z*.35)) end end) end
local function limpo_mapa() local m={};for c,q0 in J.mapa do local q=table.clone(q0);q.itens=nil;q.obs=table.clone(q.obs);q.dir=table.clone(q.dir);if not (q.t=="luta" or q.t=="dura" or q.t=="boss" or q.t=="morte") then q.limpa=false end;m[c]=q end;return m end
local function manda_boas(i) if not J.sl.t then return end;local L={};for _,x in J.mon do table.insert(L,conta(x)) end;manda(i,2,{limpo_mapa(),J.cap,A.run,J.aqui,A.ser,L,J.sl.t=="boss" and J.limpo});manda(i,1,{A.ser,false,{{"ad",{J.ad}}},false}) end
RE.OnClientEvent:Connect(function(q,a,b,c)
	if q=="tur" then A.tur=a;A.tt0=os.clock();if J.tela=="amigos" and not A.on and J.remonta then J.remonta() end;return end
	if q=="cas" then if J.fil then J.fil.recebe(a,b) end;return end
	if q=="prr" or q=="pp" then if J.pr_recebe then J.pr_recebe(q,a,b) end;return end
	if q=="vai" then if A.sou() and not A.on then J.sv.ini=true;if a==3 then A.comeca("fuga") else A.comeca(a==2 or a==0 and J.sv.pontom~=nil) end end;return end
	if q=="jog" then
		local antes=A.jog;local era=A.chefe;local dentro=A.eu>0;A.jog={};for _,f in a do A.jog[f.i]=f end;A.eu=b.eu;A.chefe=b.chefe;A.cap=b.cap
		if A.on then
			if A.eu<=0 then A.para(b.mot and b.mot~="" and b.mot or "Você saiu da turma.");return end;if era~=A.chefe then A.para("Quem comandava a turma saiu. O capítulo ficou guardado.");return end
			for i,f in antes do if not A.jog[i] then A.diz(f.n.." saiu");some(i) end end
			for i,f in A.jog do if not antes[i] and i~=A.eu then A.diz(f.n.." entrou");cria(i);if A.dono then table.insert(nov,i) end end end
		elseif J.tela=="amigos" and J.remonta then J.remonta() end;return end
	if q~="m" or type(c)~="table" or A.eu<=0 then return end;local i,t,p=a,b,c
	if t==2 then if i==A.chefe then boas(p) end;return elseif t==3 then if A.dono and not table.find(nov,i) then table.insert(nov,i) end;return end
	if type(p[1])~="number" or type(p[3])~="table" then return end;if i==A.chefe then A.sem=0 end
	if not A.on then local tem=false;for _,e in p[3] do if e[1]=="cap" then tem=true end end;if i~=A.chefe or not tem then return end;liga(false);A.ser=p[1] end
	trata(i,p) end)
-- ---------- a cada quadro
function A.quadro(d)
	A.tav=math.max(0,A.tav-d);A.ct.t=math.max(0,A.ct.t-d);if not A.on then return end;tk+=d;A.sem+=d;if tk>=TIQUE then tique() end
	if #seg>0 and seg[1][2][1]<=A.ser then local L=seg;seg={};for _,e in L do trata(e[1],e[2]) end end
	if A.cli then atras=(#seg>0 and J.fase=="jogo") and atras+d or 0;if atras>5 then atras=0;seg={};manda(A.chefe,3,{}) end end -- ficou para trás: pede a sala de novo
	if A.cli and A.sem>14 then A.para("A conexão com a turma caiu.") end end
function A.passo(d)
	A.vl={};for i,g in A.A do g.id+=d;if g.ser~=A.ser or g.id>4 then continue end;table.insert(A.vl,g)
		local alvo=J.prende(g.rp+g.rv*math.min(g.id,.14),.1);g.p=g.p:Lerp(alvo,1-math.exp(-d*16));g.v=g.v:Lerp(g.rv,math.min(1,d*13));g.mv=g.rv.Magnitude>.7 and g.rv.Unit or Z0;g.pul=math.max(0,g.pul-d);g.bote=math.max(0,g.bote-d);g.inv=0 end
	if A.on and A.dono then
		while #nov>0 do manda_boas(table.remove(nov,1)) end;for _,x in J.mon do x.sqm=math.max(x.sqm or 0,x.sq) end
		local todos=J.G[1]~=nil and J.G[1].fan;for _,g in A.A do if not (g.fan or g.id>4) then todos=false end end;tq=todos and tq+d or 0;if tq>.5 then tq=0;table.insert(ev_,{"pe",{}});tique();J.perdeu() end end end
local function vai(q) A.ct.p="";A.ct.t=0;tp=0;if q=="P" then table.insert(ev_,{"de",{}});tique();J.desceu();return end;local k=J.sl.dir[q];if not k or k.tranca then return end;table.insert(ev_,{"vai",{k.c,J.OP[q],A.ser+1}});tique();J.passa(k.c,J.OP[q]) end
function A.portas(d) -- muda de sala quando todo mundo encosta na mesma porta, ou quando acaba a contagem
	if not A.dono or J.fase~="jogo" then return end;local c={};local vivos=0;local L=table.clone(A.vl);table.insert(L,J.G[1])
	for _,g in L do if g.fan then continue end;vivos+=1;local q=g.am and g.porta or not g.am and A.porta or "";if q~="" then c[q]=(c[q] or 0)+1 end end
	if not next(c) or not J.limpo then if A.ct.p~="" then A.ct.p="";A.ct.t=0;table.insert(ev_,{"ct",{"",0}}) end;tp=0;return end
	local m=next(c);for k,n in c do if n>c[m] then m=k end end;tp+=d;local fora=0;for _,g in A.A do if g.ser~=A.ser and g.id<4 then fora+=1 end end;local s=math.ceil(8-tp)
	if (c[m]>=vivos and fora==0) or tp>=8 then vai(m);return end;if m~=A.ct.p or s~=A.ct.s then A.ct={p=m,s=s,t=1.4};table.insert(ev_,{"ct",{m,s}}) else A.ct.t=1.4 end end
function A.sala_ini() if not A.on then return end;if A.dono then tique();A.ser+=1 else A.ser=A.ser_alvo end;M={};ev_={};dm={};bb={};A.porta="";tp=0;A.ct.p="";tq=0;A.vl={} end
function A.sala_fim() A.ev("ad",{J.ad}) end
function A.capitulo() if not (A.on and A.dono) then return end;if A.modo=="novo" then A.run=rnd:NextInteger(1,10^9) elseif A.modo=="volta" then A.run=J.sv.pontom and J.sv.pontom.run or 0 end;table.insert(ev_,{"cap",{limpo_mapa(),J.cap,A.run,A.modo,A.ser+1}});A.modo="segue";RE:FireServer("cap",J.cap) end
function A.desce() local function f() if not A.dono then J.fase="espera" elseif J.cap>=9 then J.morte() else J.andar() end end;local K=J.cine;if J.cap>=9 then K.comeca(K.volta(),"m3",f) else f() end end
function A.acabou() if not table.find(J.sv.gatos,"cosmo") then table.insert(J.sv.gatos,"cosmo");J.resgate={k="cosmo",t=0} end;J.sv.pontom=nil;J.salva();J.cine.comeca(J.cine.final(),"abre",function() A.sai();J.toca("m1");J.fundo();J.abre("amigos") end) end
function A.caiu(g) vira_fan(g);J.som("fim",-6,1.2);J.vibra() end
function A.passo_fan(g,d)
	g.v=g.v:Lerp(U.lim(g.mv,1)*3.8,math.min(1,d*6));g.p=J.prende(g.p+g.v*d,.4);if g.mv.Magnitude>.1 then g.ua=g.mv.Unit end;g.at=Z0;g.emp=Z0;local perto=false;for _,a in A.vl do if not a.fan and (a.p-g.p).Magnitude<1.55 then perto=true end end
	g.rev=math.clamp(g.rev+(perto and d/(J.limpo and 1.4 or 3) or -d*.4),0,1);if g.rev>=1 then J.vidas=math.min(J.vmax,2);desvira(g) end end
function A.sopra(p,r) for _,g in J.G do if not g.fan and (g.p-p).Magnitude<r then g.emp+=U.un(g.p-p)*11 end end end
-- ---------- monstros vistos por quem não comanda
function A.passo_mon(d)
	for _,x in table.clone(J.mon) do
		x.nasc=math.max(0,x.nasc-d);x.lento=math.max(0,x.lento-d);x.tonto=math.max(0,x.tonto-d);x.fo=math.max(0,x.fo-d);x.t-=d;x.id+=d;x.vv=x.vv:Lerp(Z0,math.min(1,d*6))
		if x.st=="pulo" then
			if not x.pT then x.st="" else x.pu=math.min(1,x.pu+d/x.pT);x.p=x.pa:Lerp(x.pb,x.pu);x.y=math.sin(x.pu*PI)*x.ph_;if x.pu>=1 then x.y=0;x.sq=.6;x.st="";x.rp=x.pb;x.rv=Z0;x.id=.05;x.ry=0 end end
		else local alvo=J.prende(x.rp+x.rv*math.min(x.id,.13),x.r*.5);x.p=x.p:Lerp(alvo,1-math.exp(-d*15));x.y+=((x.ry or 0)-x.y)*math.min(1,d*18) end
		if x.st=="sopra" then J.sopro(x,d) end;if x.puxa then J.sorve(x,d);if rnd:NextNumber()<.4 then J.puxo(x.p,x.c) end end
		if x.nasc<=0 and not x.som_ and not x.dis and x.y<1 and x.st~="surge" then for _,g in J.G do if (g.p-x.p).Magnitude<math.min((x.r+g.r)*.82,x.r*(Da.CORPO[x.k] or .8)+g.r*.8) and g.bote<=0 and g.pul<=0 then J.machuca(g,x.nm);if J.fase~="jogo" then return end end end end end end
end
