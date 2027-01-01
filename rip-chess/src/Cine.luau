--!nonstrict
-- diretor das cenas: cada peca tem um jeito de cortar. Nao sabe nada de tela nem de som: pede tudo para W
-- W: peca(nome)->parte  mapa[nome]={c,s}  info[t]  cam(cf,fov)  emite(nome,pos,n,cor,escala)  som(nome,vol,tom)  tela(tipo,...)  origem (Vector3)
local C={}
local V3,CF,ANG=Vector3.new,CFrame.new,CFrame.Angles;local K=4
local function V(x,y,z) return V3(x*K,y*K,z*K) end
local E={l=function(t) return t end,o=function(t) return 1-(1-t)^3 end,i=function(t) return t*t*t end,io=function(t) return t<.5 and 4*t*t*t or 1-(-2*t+2)^3/2 end,bk=function(t) return 1+2.7*(t-1)^3+1.7*(t-1)^2 end}
local function mix(a,b,t) return a+(b-a)*t end
function C.novo(W)
	local S={ts=1,rapido=1,agora=0,fim=false};local TW={};local VIVOS={};local rng=Random.new(W.semente or os.time());local function rnd(a,b) return a+(b-a)*rng:NextNumber() end
	-- ---------- tempo
	local function volta(co,...) local ok,e=coroutine.resume(co,...);if not ok then S.erro=tostring(e).."\n"..debug.traceback(co);S.fim=true end end
	local function TT(d,f,e,real,co) TW[#TW+1]={d=d,f=f,e=e or E.l,t=0,real=real,co=co} end
	local function T(d,f,e,real) TT(d,f,e,real,coroutine.running());coroutine.yield() end
	local function espera(d,real) T(d,nil,nil,real) end
	local function vai(f) volta(coroutine.create(f)) end
	local cada={} -- funcoes chamadas todo quadro
	-- ---------- camera
	local cam={p=V3(),l=V3(),f=40,r=0};local gid=0;local tremor=0
	local function corta(s) gid+=1;cam.p=s.p;cam.l=s.l;cam.f=s.f;cam.r=s.r or 0 end
	local function desliza(s,d,e,real) gid+=1;local id=gid;local a={p=cam.p,l=cam.l,f=cam.f,r=cam.r};TT(d,function(k) if id~=gid then return end;cam.p=a.p:Lerp(s.p,k);cam.l=a.l:Lerp(s.l,k);cam.f=mix(a.f,s.f,k);cam.r=mix(a.r,s.r or 0,k) end,e or E.io,real) end
	local function treme(v) tremor=math.max(tremor,v) end
	local O=W.origem;local asp=W.aspecto or .55
	local function fitD(w,f) local h=math.tan(math.rad(f/2));return math.max(w/2/(h*asp),w*.5/h) end
	local function aberta(w,y,x) local D=math.min(9.5,fitD(w,38));return {p=O+V(x or 0,y+D*.14,D),l=O+V(x or 0,y,0),f=38} end
	-- ---------- cores
	local PAL={};local function cor(h) return Color3.fromHex(h) end
	local FIXA={d=cor("#241008"),w=cor("#ffffff"),m=cor("#5a2a10"),s=cor("#dfe8f2"),r=cor("#3a0712"),l=cor("#ff6b7d")}
	local function pinta(p,nome,pal) local k=string.sub(nome,-1);p.Color=pal[k] or FIXA[k] or FIXA.w;W.material(p,(k=="g" and string.sub(nome,1,3)=="lam") and "o" or k,pal) end
	local LIXO={};local function pega(nome,pal) local p=W.peca(nome);if not p then return nil end;local m=W.mapa[nome];pinta(p,nome,pal);LIXO[#LIXO+1]=p;return {p=p,c=V3(m.c[1],m.c[2],m.c[3]),s=V3(m.s[1],m.s[2],m.s[3]),n=nome} end
	local function grupo(pre,pal) local L={};for n in W.mapa do if string.sub(n,1,#pre+1)==pre.."_" and #n==#pre+2 then local q=pega(n,pal);if q then L[#L+1]=q end end end;return L end
	local LONGE=CF(0,-5000,0)
	local function poe(L,cf,ex,ey,ez) for _,q in L do q.p.Size=V3(q.s.X*ex,q.s.Y*ey,q.s.Z*ez);q.p.CFrame=cf*CF(q.c.X*ex,q.c.Y*ey,q.c.Z*ez) end end
	local function some(L) for _,q in L do q.p.CFrame=LONGE end end
	local function apaga(L) for _,q in L do q.p:Destroy() end;table.clear(L) end
	-- ---------- olhos vivos
	local function olhos(t,pal) local I=W.info[t].F;local L={};for _,s in {-1,1} do local o={s=s};for k,n in {b="olho_w",i="iris_d",z="luzinha_w",sb="sobr_d",pa="palp_a",v="veias_r"} do local q=pega(n,pal);if k=="pa" then q.p.Color=I.pele=="c" and pal.c or pal.a elseif k=="v" then q.p.Color=cor("#ff3b4a") end;o[k]=q end;L[#L+1]=o end;return {F=I,L=L} end
	local function moveOlho(A,o,base,sx,sy) -- base: raiz da peca (ja com inclinacao)
		local F=A.ol.F;local r=F.r*(1+A.med*.16);local m=A.med;local raiz=base*CF(F.dx*o.s*sx,F.y*sy+(A.ey or 0),F.z*sx)*ANG(0,o.s*.22,0);local j=m*.03;local ox=(A.olx-o.s*A.vesgo)*r*.34+rnd(-j,j);local oy=A.oly*r*.34+rnd(-j,j);local k=1-m*.58
		local function um(q,cf,e,ey) q.p.Size=V3(q.s.X*e,q.s.Y*e*(ey or 1),q.s.Z*e);q.p.CFrame=cf*CF(q.c*e) end
		um(o.b,raiz,r);um(o.i,raiz*CF(ox,oy,r*.42),r*k);um(o.z,raiz*CF(ox-.17*r*k,oy+.24*r*k,r*(.42+.17*k)),r*k)
		um(o.sb,raiz*CF(0,r*(1.30+m*.30-A.raiva*.2),r*.55)*ANG(0,0,-o.s*(A.raiva*-.42+m*.42)),r);local pi=A.pi;if A.pisca and m<.3 and (S.agora*.31+.2)%1>.965 then pi=1 end
		um(o.pa,raiz*ANG(-.55-m*.5+pi*1.75+A.raiva*.18,0,0),r);if m>.6 then um(o.v,raiz,r) else o.v.p.CFrame=LONGE end
	end
	-- ---------- ator
	local function ator(t,pal) local A={t=t,pal=pal,p=V3(),ro=0,inc=0,sy=1,tr=0,cy=0,y=0,med=0,olx=0,oly=0,vesgo=0,pi=0,raiva=1,pisca=true,boca=1,vivo=true,esc=1};local I=W.info[t];A.I=I
		A.corpo=grupo(t.."_c",pal);A.arma=grupo(t.."_d",pal);A.bocas={};for i=1,3 do A.bocas[i]=grupo(t.."_b"..i,pal) end;A.ol=olhos(t,pal)
		function A.raiz() local tr=A.tr*.1;return CF(O+A.p+V3(tr*math.sin(S.agora*61),0,0))*ANG(0,A.ro,0)*ANG(0,0,A.inc+A.tr*math.sin(S.agora*47)*.02) end
		function A.up() if not A.vivo then return end;local b=A.raiz();local res=1+math.sin(S.agora*2.4+A.p.X)*.008;local sy=A.sy*res;local sx=1/math.sqrt(math.max(.05,A.sy))*(2-res);poe(A.corpo,b,sx,sy,sx);poe(A.arma,b*CF(0,A.cy,0),sx,sy,sx);for i,L in A.bocas do if i==A.boca then poe(L,b,sx,sy,sx) else some(L) end end;for _,o in A.ol.L do moveOlho(A,o,b,sx,sy) end end
		function A.pt(v) return (A.raiz()*CF(v+V3(0,A.cy,0))).Position end
		function A.esconde() A.vivo=false;some(A.corpo);some(A.arma);for _,L in A.bocas do some(L) end end
		VIVOS[#VIVOS+1]=A;return A end
	-- ---------- gelatina: cubinhos com fisica simples
	local CUB={};for i=1,W.cubos or 70 do local p=W.peca("cubo_j");W.material(p,"j",{});p.CFrame=LONGE;LIXO[#LIXO+1]=p;CUB[i]={p=p,l=0,on=false} end;local ci=0;local RECH={}
	local function cacos(p,n,v,dir,esc) for _=1,n do ci=ci%#CUB+1;local q=CUB[ci];local d=V3(rnd(-1,1),rnd(.1,1.3),rnd(-.6,1)).Unit;if dir then d=d*.6+dir end;q.pos=p+V3(rnd(-.2,.2),rnd(-.2,.2),rnd(-.2,.2));q.v=d*(v*K*rnd(.4,1));q.s=rnd(.14,.36)*(esc or 1);q.z=V3(rnd(.6,1.2),1,rnd(.7,1.1));q.r=V3(rnd(0,6),rnd(0,6),0);q.w=V3(rnd(-12,12),rnd(-12,12),0);q.l=rnd(1.2,2.5);q.on=true;q.p.Color=RECH[rng:NextInteger(1,#RECH)] end end
	local function upCacos(dt) for _,q in CUB do if not q.on then continue end;q.l-=dt;if q.l<=0 then q.on=false;q.p.CFrame=LONGE;continue end;q.v-=V3(0,38*dt,0);q.pos+=q.v*dt;if q.pos.Y<O.Y+q.s*.5 and q.v.Y<0 and math.abs(q.pos.X-O.X)<24 and math.abs(q.pos.Z-O.Z)<24 then q.pos=V3(q.pos.X,O.Y+q.s*.5,q.pos.Z);q.v=V3(q.v.X*.6,-q.v.Y*.42,q.v.Z*.6);q.w*=.5 end;q.r+=q.w*dt;local a=q.s*math.min(1,q.l*4);local e=1+math.clamp(math.abs(q.v.Y)*.012,0,.5);q.p.Size=V3(a*q.z.X,a*e,a*q.z.Z)*1.1;q.p.CFrame=CF(q.pos)*ANG(q.r.X,q.r.Y,0) end end
	-- ---------- armas gigantes
	local function obj(nome,pal) local A={L=grupo(nome,pal),e=0,cf=CF(),g=CF()};function A.up() if A.e<=.001 then some(A.L) else poe(A.L,A.cf*A.g,A.e,A.e,A.e) end end;cada[#cada+1]=A.up;return A end
	-- ---------- corte: a peca vira pedacos que abrem numa dobradica na ponta da lamina
	local NV=V3(math.cos(.16),math.sin(.16),0);local DV=V3(math.sin(.16),-math.cos(.16),0);local NH=V3(math.sin(.26),math.cos(.26),0);local DH=V3(math.cos(.26),-math.sin(.26),0)
	local function corte(B,modo) -- modo "v","h","q"
		local I=W.info[B.t];local X={modo=modo,B=B,x=-99,a=0,G={},base=B.raiz(),B_=B};local nomes=modo=="q" and {"q1","q2","q3","q4"} or {modo.."1",modo.."2"};X.c=modo=="h" and V3(0,I.yh,0) or V3(0,I.h*.5,0);X.n=modo=="h" and NH or NV;X.d=modo=="h" and DH or DV
		B.vivo=false;some(B.corpo);some(B.arma);for _,L in B.bocas do some(L) end
		for i,n in nomes do local g={L=grupo(B.t.."_"..n,B.pal),olho={},a=0,off=V3(),pv=V3(),S=(modo=="q") and (i<=2 and 1 or -1) or (i==1 and 1 or -1),H=(modo=="q") and (i%2==1 and 1 or -1) or 0,on=true};X.G[i]=g end
		for _,o in B.ol.L do local k=1;if modo=="v" then k=o.s>0 and 1 or 2 elseif modo=="q" then k=o.s>0 and 1 or 3 end;table.insert(X.G[k].olho,o) end
		function X.cf(g) return X.base*CF(g.pv+g.off)*ANG(g.ax or 0,0,g.a)*CF(-g.pv) end
		function X.frente() return X.c+X.d*X.x end
		function X.mundo(v) return (X.base*CF(v)).Position end
		function X.livre() X.solto=true;local f=X.frente();for _,g in X.G do if not g.pv0 then g.pv=f;g.pv0=true end end end
		function X.up() if not X.solto then local f=X.frente();for _,g in X.G do g.pv=f;local k=modo=="h" and (g.S>0 and 1.7 or .25) or 1;g.a=-g.S*X.a*k end end;local j=X.treme or 0;for _,g in X.G do if g.on then local cf=X.cf(g);if j>0 then cf*=CF(rnd(-j,j),rnd(-j,j)*.5,0) end;poe(g.L,cf,1,1,1);for _,o in g.olho do moveOlho(B,o,cf,1,1) end else some(g.L);for _,o in g.olho do for k,q in o do if k~="s" then q.p.CFrame=LONGE end end end end end end
		cada[#cada+1]=X.up;X.up()
		-- fios de gelatina
		local F={};if modo~="q" then for i=1,13 do local p=W.peca("fio_j");LIXO[#LIXO+1]=p;W.material(p,"j",{});p.Color=RECH[1];p.CFrame=LONGE;local u=(i-7)/6.5;F[i]={p=p,x=(modo=="h" and 1.5 or I.h*.42)*u+rnd(-.1,.1),z=rnd(-.2,1.0)*(math.abs(u)<.9 and 1 or .3),lim=rnd(.9,2.2),r=rnd(.07,.14),on=true} end end;X.forca=1
		cada[#cada+1]=function() for _,f in F do if not f.on or X.x<f.x then f.p.CFrame=LONGE;continue end;local q=X.c+X.d*f.x+V3(0,0,f.z);local a=(X.cf(X.G[2])*CF(q-X.n*.04)).Position;local b=(X.cf(X.G[1])*CF(q+X.n*.04)).Position;local w=b-a;local ln=w.Magnitude;local lim=f.lim*X.forca;if ln>lim then f.on=false;f.p.CFrame=LONGE;cacos((a+b)/2,1,1.2,nil,.6);W.som("fio",.25,rnd(.9,1.5));continue end;if ln<.06 then f.p.CFrame=LONGE;continue end;local r=f.r*(1-.7*math.min(1,ln/lim))*2*2.95;f.p.Size=V3(r,ln+.08,r);f.p.CFrame=CFrame.fromMatrix((a+b)/2,(w:Cross(V3(0,0,1))).Unit,w.Unit) end end
		return X end
	-- ---------- cena
	function S.comeca(t1,pal1,t2,pal2,op)
		op=op or {};RECH=op.recheio or {pal2.j,pal2.j,cor("#ffffff"),pal2.a};local P,B=ator(t1,pal1),ator(t2,pal2);S.P=P;S.B=B;cada[#cada+1]=upCacos;local brilho=pal1.g;local IP,IB=P.I,B.I;local fp,fb=IP.F.y/K,IB.F.y/K;local hb=IB.h/K
		local VX=.85;P.p=V(-2.1,0,0);B.p=V(VX,0,0);P.ro=.75;B.ro=-.35;P.olx=.5;B.olx=-.5;local ROB=.28
		local function cen(y) return O+V(VX,y or hb*.5,0) end
		local function ros(az,al,D,f,r,ly) local l=O+V(VX,ly or fb,0);local a=ROB+az;return {p=l+V(math.sin(a)*D,al,math.cos(a)*D),l=l,f=f,r=r or 0} end
		local function fot(dy,D,f,r,ly) local l=O+V(-.84,ly or fp,0);return {p=l+V(.55*D/3,dy,D),l=l,f=f or 42,r=r or 0} end
		local function salto(A,x,h,d) local a=A.p.X/K;T(d,function(e,t) A.p=V(mix(a,x,e),math.sin(t*math.pi)*h,0);A.sy=1+.08*math.sin(t*math.pi) end);W.som("passo",.5,1);W.emite("po",O+A.p,6);T(.08,function(_,t) A.sy=1-.14*math.sin(t*math.pi) end);A.sy=1 end
		local function escuro(v,d) TT(d,function(e) W.tela("escuro",mix(1-v,v,e)) end) end
		local function faisca(p,n,c) W.emite("faisca",p,n,c or brilho) end
		local function impacto(p,c,esc) W.emite("estouro",p,1,c or brilho,esc or 1);W.emite("brilho",p,1,c or brilho,esc or 1) end
		local function medo() B.raiva=0;B.boca=3;TT(.16,function(e) B.med=.5*e end);B.tr=.6;W.som("susto",.7,({p=1.5,n=1,b=1.05,r=.75,q=1.3,k=.8})[t2]) end
		local GR=({p=1.45,n=1,b=1.05,r=.72,q=1.25,k=.75})[t2]
		local function grita() W.som("grito",.8,GR) end
		local function vira() B.ro=ROB;B.olx=0;B.oly=.9 end
		local function trava() B.med=1;B.boca=2;B.tr=0;B.vesgo=1;B.olx=0;B.oly=.6;B.sy=1;B.pisca=false end
		local pisc=function() B.pi=1;espera(.1);B.pi=0 end
		-- serra: a lamina vai de x0 a x1; cb recebe a posicao e o vaivem
		local function serra(X,x0,x1,d,a1,cb,mudo) S.serrando=true;W.tela("dica",true);local a0=X.a;local ant=0;if not mudo then W.som("serra",.7,1,d) end;T(d,function(_,t) local fa=t*d*11;local v=math.sin(fa);X.x=mix(x0,x1,t);X.a=mix(a0,a1,t);X.treme=t>.98 and 0 or .035;cb(v);local k=math.floor(fa/math.pi);if k~=ant then ant=k;local p=X.mundo(X.frente()+V3(0,0,IB.F.z+.35));cacos(p,3,2.3,V3(0,0,.5));W.emite("gota",p,7,RECH[1]);faisca(p,4);treme(.05);if k%5==0 then grita() end end end);X.treme=0;S.serrando=false;W.tela("dica",false) end
		-- final em duas metades
		local function separa(X) X.x=99;X.forca=2.4;X.livre();local h=X.modo=="h"
			for _,g in X.G do g.pv=h and V3(1.4,IB.yh,0) or V3(g.S*1.55,0,0);g.a=0 end
			S.ts=.35;TT(.5,function(e) S.ts=.35+.65*e end,nil,true);desliza(ros(.10,.30,math.min(6.4,fitD(h and 1.7 or 2.0,36)),36,0,hb*.48),1,E.o);B.vesgo=-1;B.olx=0;B.oly=0;local alvo=h and 1 or .15;local ve={};for i in X.G do ve[i]=0 end;local at=true
			if h then local g=X.G[1];g.pv=V3(0,IB.yh,0);cada[#cada+1]=function(dt) if at then ve[1]+=((alvo-g.off.Y)*70-ve[1]*5)*dt;g.off=V3(0,g.off.Y+ve[1]*dt,0);g.a=math.sin(S.agora*5)*.06*math.min(1,g.off.Y) end end;ve[1]=7
			else for i,g in X.G do ve[i]=-g.S*2.4;cada[#cada+1]=function(dt) if at then ve[i]+=((-g.S*alvo-g.a)*95-ve[i]*5.5)*dt;g.a+=ve[i]*dt;g.off=V3(g.S*math.min(.55,math.abs(g.a)*3.4),0,0) end end end end
			espera(.6);B.vesgo=h and 0 or 1;B.oly=h and -.9 or 0;W.som("hm",.5,GR);espera(.3);pisc();espera(.14);pisc();espera(.25);B.oly=-.8;espera(.22);alvo=h and 1.9 or .36;X.forca=1.3;W.som("gosma",.7,1.2);espera(.34);at=false
			for _,g in X.G do local p=X.mundo((h and V3(0,g.S>0 and IB.yh+1.6 or IB.yh*.5,0)) or V3(g.S*1.5,IB.h*.45,0));g.on=false;cacos(p,16,3.4);W.emite("fumaca",p,8,RECH[1]);impacto(p,RECH[1],.8);W.som("estouro",.8,rnd(.9,1.2));treme(.08);espera(.16) end;X.forca=0
		end
		local function quebra(X,forca) -- quatro pedacos voam
			desliza(ros(.06,.7,math.min(6.5,fitD(2.5,38)),38,0,hb*.5),.5,E.o)
			X.solto=true;local vs={};for i,g in X.G do g.pv=V3(g.S*.7,g.H>0 and IB.yh+1 or IB.yh*.5,0);vs[i]={v=V3(g.S*rnd(2.2,4),(g.H>0 and 13 or 6),rnd(0,3))*forca,w=-g.S*rnd(2,5)} end;local at=true;cada[#cada+1]=function(dt) if not at then return end;for i,g in X.G do local q=vs[i];q.v-=V3(0,34*dt,0);g.off+=q.v*dt;g.a+=q.w*dt;if g.pv.Y+g.off.Y<.9 and q.v.Y<0 then g.off=V3(g.off.X,.9-g.pv.Y,g.off.Z);q.v=V3(q.v.X*.5,-q.v.Y*.4,q.v.Z*.5);q.w*=.4;W.emite("po",X.mundo(g.pv+g.off),4) end end end;return function() for _,g in X.G do local p=X.mundo(g.pv+g.off);g.on=false;cacos(p,9,3);W.emite("fumaca",p,5,RECH[1]);impacto(p,RECH[1],.6);W.som("estouro",.7,rnd(1,1.4));espera(.09) end;at=false end end
		local function termina() desliza(aberta(2.2,math.max(.8,IP.h/K*.5),.55),.7,E.io);P.olx=0;P.cy=0;local ax=P.p.X/K;for i=1,2 do salto(P,mix(ax,VX,i/2),.32,.22) end;TT(.3,function(e) P.ro=mix(.75,.15,e) end);espera(.2);W.emite("brilho",P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])),1,brilho,.7);W.som("sino",.6,1);espera(op.mate and .9 or .35);if op.mate then for _=1,3 do impacto(O+P.p+V(rnd(-.5,.5),IP.h/K*rnd(.6,1.3),.1),brilho,1.2);W.som("estouro",.6,1.3);espera(.16) end end end
		local function batida(f) local p=O+P.p;if IP.pe then p=P.pt(V3(IP.pe[1],0,IP.pe[3])) end;W.emite("onda",p+V3(0,.1,0),1,brilho);W.emite("racha",p+V3(0,.06,0),1,brilho);W.emite("po",p,10);faisca(p,20);W.som("baque",f,1);treme(.1*f) end
		local function bate(f) TT(.3,function(e) P.cy=1.4*e;P.sy=1+.05*e end,E.o);espera(.34);T(.06,function(e) P.cy=1.4*(1-e);P.sy=1.05-.15*e end,E.i);batida(f);TT(.3,function(e) P.sy=.9+.1*e end,E.bk) end
		local cai=function(A,x0,x1,d) T(d,function(e) A.x=mix(x0,x1,e) end,E.i) end
		local GOLPE={}
		-- BISPO: tres batidas, lamina sagrada no meio dos olhos
		function GOLPE.b() corta(fot(-.35,3.1,42,-.04));desliza(fot(-.28,2.85,42),.8,E.o);W.som("carga",.5,1);W.emite("suga",P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])),26,brilho);espera(.2);bate(.9);W.som("sino",.7,1);W.tela("flash",brilho,.3,.2);W.emite("sigilo",O+P.p+V3(0,.08,0),1,brilho,1);espera(.15);vira()
			local Lm=obj("lam",pal1);local x={x=-1.75*K};local function lm(v) Lm.cf=CF(O+B.p)*ANG(0,ROB,0)*CF(V3(0,IB.h*.5,0)+DV*x.x)*CFrame.fromMatrix(V3(),V3(0,0,1),-DV,NV)*CF((v or 0)*.6,0,0) end;lm();corta({p=O+V(VX+1.6,.4,4.6),l=O+V(VX-.15,hb*.5+.85,0),f=46,r=.05});desliza({p=O+V(VX+1.35,.45,4.3),l=O+V(VX-.1,hb*.5+.85,0),f=44},.8,E.o);W.emite("sigilo",cen(hb*.5+2.35),1,brilho,1);T(.36,function(e) Lm.e=e end,E.bk);W.som("lamina",.8,1);impacto(Lm.cf.Position,brilho,.8);espera(.18);corta(ros(.05,.2,2.3,34,.05));desliza(ros(.05,.15,2.05,34,.03),.7);espera(.12);medo();espera(.42)
			corta(fot(-.3,3.2,44,.06,fp*.85));bate(1);espera(.05);corta(ros(.55,.4,3.5,36,-.04,hb*.62));W.som("vush",.8,1);local topo=-hb*K*.5;T(.1,function(e) x.x=mix(-1.75*K,topo-.1,e);lm() end,E.i);W.som("lamina",1,.8);W.som("baque",1,1.1);treme(.3);local p=cen(hb);impacto(p,brilho,1.2);cacos(p,7,2.6);B.med=1;B.boca=2;T(.07,function(e) B.sy=1-.24*e;x.x=topo-.1+1.1*e;lm() end);T(.26,function(e) B.sy=.76+.24*e;x.x=topo+1-.9*e;lm() end,E.bk);trava()
			local X=corte(B,"v");local z=-IB.h*.5;local function cb(v) x.x=X.x;lm(v) end;X.x=z+.35;X.a=.03;local a=z+.35;local m1=z+IB.h*.26;local m2=(IB.h*.5-IB.F.y)+.15;espera(.18);corta(ros(.42,.22,2.25,34,.05,fb+.08));desliza(ros(.22,.1,1.75,34,-.03,fb),1.5);serra(X,a,m1,.95,.06,cb);corta(ros(-.62,.6,2.3,34,.07,fb+.05));desliza(ros(-.4,.4,1.85,34,0,fb),1.1);serra(X,m1,m2,.85,.10,cb)
			corta(ros(.03,.04,1.5,32,0,fb-.02));desliza(ros(.03,.03,1.36,32,0,fb-.02),1);espera(.3);pisc();espera(.12);pisc();B.vesgo=-.3;B.olx=-.9;espera(.3);corta(fot(.1,2.5,36,-.06));desliza(fot(.1,2.25,34,-.06),.5,E.o);W.som("carga",.5,1.3);bate(1.3);W.tela("flash",brilho,.4,.15);espera(.06)
			corta(ros(.3,.16,3.3,36,.05,hb*.55));B.vesgo=1;B.olx=0;W.som("vush",1,.8);S.ts=.25;local a0=X.a;T(.16,function(e) X.x=mix(m2,IB.h*.6,e);X.a=a0+.02*e;cb(0);if rng:NextNumber()<.7 then cacos(X.mundo(X.frente()+V3(0,0,1.2)),2,3) end end);S.ts=1;W.som("lamina",1,1);W.som("baque",1.2,.8);treme(.35);W.tela("flash",cor("#ffffff"),.35,.12);local c=cen();impacto(c,brilho,1.5);cacos(c,18,4,nil,1.2);W.emite("racha",O+B.p+V3(0,.06,0),1,brilho,1.5);TT(.35,function(e) Lm.e=1-e end,E.i);separa(X) end
		-- TORRE: atira uma serra giratoria que vai comendo a cabeca
		function GOLPE.r() corta(fot(-.1,2.7,42,-.05));desliza(fot(-.05,2.2,42,.03),.9,E.i);W.som("carga",.8,.8);local bo=function() return P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])) end;P.tr=.5;for _=1,3 do W.emite("suga",bo(),14,brilho);faisca(bo(),6);espera(.2) end;vira();P.tr=0;W.tela("escuro2",.5);espera(.14);W.tela("escuro2",0)
			local Sr=obj("serra",pal1);local giro=0;local pos=bo();local dd=V3();cada[#cada+1]=function(dt) giro-=dt*22;Sr.cf=CF(pos)*ANG(0,Sr.ry or 0,0)*ANG(0,math.pi/2,0)*ANG(Sr.rx or 0,0,0);Sr.g=ANG(0,0,giro) end;Sr.e=.55;W.som("canhao",1,1);treme(.25);impacto(bo(),brilho,1.3);W.emite("fumaca",bo(),10);TT(.1,function(e) P.p=V(-.84-.22*e,0,0);P.inc=.14*e end);corta(aberta(3.4,1.3,0));local a=pos;local alto=cen(hb+1.15);local m=a:Lerp(alto,.5)+V(0,.9,0);T(.5,function(e) pos=a:Lerp(m,e):Lerp(m:Lerp(alto,e),e);Sr.e=.55+.45*e end,E.o);TT(.3,function(e) P.p=V(-1.06+.22*e,0,0);P.inc=.14*(1-e) end);W.som("serra",.5,1.3,1.2)
			corta(ros(.1,.35,2.6,38,.05,fb+.25));desliza(ros(.05,.28,2.35,38,.03,fb+.2),.7);espera(.16);medo();espera(.45);corta(ros(.5,.35,3.1,38,-.05,hb*.7));Sr.ry=ROB;Sr.rx=-.16;local x={x=-IB.h*.5-3.9};local R0=3.1;local function lm(v) pos=(CF(O+B.p)*ANG(0,ROB,0)*CF(V3(0,IB.h*.5,0)+DV*(x.x-R0)+V3(0,0,(v or 0)*.25))).Position end;x.x=-IB.h*.5-2.4;lm();T(.16,function(e) x.x=mix(-IB.h*.5-2.4,-IB.h*.5+.3,e);lm() end,E.i);trava();W.som("lamina",1,1.3);treme(.25);impacto(cen(hb),brilho,1)
			local X=corte(B,"v");local z=-IB.h*.5;X.x=z+.3;X.a=.03;local function cb(v) x.x=X.x;lm(v);faisca(X.mundo(X.frente()+V3(0,0,1.3)),2) end;local m2=(IB.h*.5-IB.F.y)+.1;corta(ros(.42,.3,2.3,34,.05,fb+.08));desliza(ros(.15,.12,1.7,34,-.03,fb),1.7);serra(X,z+.3,m2,1.5,.10,cb);corta(ros(-.5,.25,2.6,36,.06,fb-.1));desliza(ros(-.2,.15,2.9,36,0,hb*.5),.9);serra(X,m2,IB.h*.5+.6,.7,.13,cb);W.som("baque",1,1);treme(.25);impacto(cen(.2),brilho,1.2);cacos(cen(),12,3.6);TT(.4,function(e) x.x=X.x+e*3;Sr.e=1-e end);separa(X) end
		-- PEAO: pula na cara e serra na mao, de lado
		function GOLPE.p() corta(fot(.0,2.7,38,.08));desliza(fot(.0,2.3,38,.1),.6,E.o);P.inc=.1;espera(.25);W.emite("brilho",P.pt(V3(IB and 1.5 or 0,3.6,1)),1,cor("#ffffff"),.8);W.som("lamina",.6,1.5);espera(.35);vira();B.raiva=1;local Fa=obj("faca",pal1);local x={x=-5};local function lm(v) Fa.cf=CF(O+B.p)*ANG(0,ROB,0)*CF(V3(0,IB.yh,0)+DH*(x.x-.35)+V3(0,0,1.3+(v or 0)*.9))*CFrame.fromMatrix(V3(),DH,V3(0,0,-1),NH) end;lm()
			corta(aberta(3.2,.95,.1));P.inc=-.1;W.som("vush",.9,1.3);local a=P.p;T(.34,function(e,t) P.p=a:Lerp(V(VX-1.05,IB.yh/K-.62,.15),e)+V(0,math.sin(t*math.pi)*.8,0);P.inc=-.35*math.sin(t*math.pi) end);P.inc=0;P.ro=1.1;TT(.2,function(e) Fa.e=e end,E.bk);W.som("passo",.8,.8);corta(ros(.05,.12,2.6,36,.05,fb));desliza(ros(.05,.1,2.3,36,.02,fb),.6);espera(.1);medo();B.olx=-1;B.oly=-.3;espera(.45);x.x=-3.4;lm();T(.12,function(e) x.x=mix(-3.4,-1.5,e);lm() end,E.i);trava();B.vesgo=0;B.olx=-.6;B.oly=-.9;W.som("lamina",.9,1.2);treme(.2)
			local X=corte(B,"h");X.x=-1.5;X.a=.02;local sobe=P.p;local function cb(v) x.x=X.x;lm(v);P.p=sobe+V3((X.x+1.5)*.55,0,v*.5);P.inc=v*.05;P.sy=1+.05*v end;corta(ros(-.25,.1,2.15,36,-.05,fb-.12));desliza(ros(.1,.05,1.85,34,.02,fb-.15),1.4);serra(X,-1.5,.0,1.25,.09,cb);corta(ros(.35,-.12,1.9,36,.08,fb-.1));desliza(ros(.25,-.05,1.7,34,0,fb-.1),.5);espera(.25);pisc();espera(.1);P.boca=3;W.som("susto",.4,1.8);espera(.1);corta(ros(-.1,.18,2.7,38,.03,fb-.1));serra(X,0,1.9,.6,.13,cb);P.boca=1;W.som("vush",1,1.2);W.som("gosma",.9,1);treme(.15);cacos(cen(IB.yh/K),12,3.4);TT(.25,function(e) Fa.e=1-e end);vai(function() local b=P.p;T(.4,function(e,t) P.p=b:Lerp(V(-.84,0,0),e)+V(0,math.sin(t*math.pi)*.5,0) end);P.ro=.75;P.inc=0;P.sy=1 end);separa(X) end
		-- REI: tesoura gigante, duas mordidas
		function GOLPE.k() corta(fot(-.35,2.9,40,-.04));desliza(fot(-.3,2.6,40),.7,E.o);W.som("sino",.8,.7);TT(.4,function(e) P.cy=.25*e;P.inc=.05*e end,E.o);W.emite("suga",P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])),22,brilho);espera(.5);vira();local A1,A2=obj("tesA",pal1),obj("tesB",pal1);local ab,ps=.75,-6;local function lm() local b=CF(O+B.p)*ANG(0,ROB,0)*CF(V3(0,IB.yh,0)+DH*ps+V3(0,0,.2))*CFrame.fromMatrix(V3(),-NH,DH,V3(0,0,1));A1.cf=b*ANG(0,0,ab);A2.cf=b*CF(0,0,-.3)*ANG(0,0,-ab) end;lm()
			W.emite("sigilo",cen(hb+.9),1,brilho,1);corta(aberta(3.6,1.15,.2));T(.36,function(e) A1.e=e;A2.e=e end,E.bk);W.som("lamina",.9,.8);impacto(A1.cf.Position,brilho,1);corta(ros(.08,.15,3.3,38,.05,fb+.1));desliza(ros(.05,.12,2.9,38,.02,fb+.05),.9);for _=1,2 do W.som("tesoura",.8,1);T(.12,function(e) ab=mix(.75,.15,e);lm() end);T(.14,function(e) ab=mix(.15,.75,e);lm() end) end;medo();B.olx=-1;espera(.35)
			corta(ros(.3,.3,3.1,38,-.05,fb-.05));T(.16,function(e) ps=mix(-6,-3.7,e);lm() end,E.i);espera(.1);local X;W.som("tesoura",1,.8);T(.09,function(e) ab=mix(.75,.30,e);lm() end,E.i);trava();B.vesgo=0;B.oly=-.9;X=corte(B,"h");X.x=-1.2;X.a=.05;treme(.25);W.som("gosma",1,1);cacos(X.mundo(X.frente()+V3(0,0,1.2)),10,2.8);grita();corta(ros(-.2,.08,2.0,34,.05,fb-.1));desliza(ros(.05,.05,1.75,34,0,fb-.1),1.2);local function cb(v) ab=.26+.05*v;ps=-3.7+(X.x+1.2)*.9;lm() end;serra(X,-1.2,.1,1.05,.10,cb)
			corta(fot(.0,2.3,34,-.05));espera(.25);P.pi=1;espera(.09);P.pi=0;espera(.12);T(.1,function(e) P.cy=.25*(1-e);P.inc=-.06*e end);corta(ros(.25,.2,3.0,38,.04,fb-.1));S.ts=.3;local p0,a0=ps,X.a;T(.14,function(e) ab=mix(.26,.0,e);ps=mix(p0,-1.9,e);X.x=mix(.1,2.2,e);X.a=mix(a0,.14,e);lm() end);S.ts=1;W.som("tesoura",1.2,.7);W.som("baque",1,1.2);treme(.3);W.tela("flash",cor("#ffffff"),.35,.12);impacto(cen(IB.yh/K),brilho,1.3);cacos(cen(IB.yh/K),16,3.8);TT(.35,function(e) A1.e=1-e;A2.e=1-e end,E.i);P.inc=0;separa(X) end
		-- CAVALO: salto, panqueca, explosao em quatro
		function GOLPE.n() corta(fot(-.25,2.7,42,-.06));T(.3,function(e) P.inc=.30*e;P.p=V(-.84,.15*e,0) end,E.o);W.som("relincho",.9,1);W.emite("fumaca",P.pt(V3(.9,2.9,2)),5);espera(.34);T(.1,function(e) P.sy=1-.3*e;P.inc=.3*(1-e);P.p=V(-.84,.15*(1-e),0) end);W.emite("onda",O+P.p,1,brilho,.7);W.emite("po",O+P.p,10);W.som("vush",1,.9);vira();corta({p=O+V(.2,1.6,7.5),l=O+V(0,2.0,0),f=46});T(.34,function(e) P.p=V(mix(-.84,VX-.1,e),3.1*e,0);P.sy=1.18 end,E.o)
			corta({p=O+V(VX+.9,.9,3.2),l=O+V(VX-.1,3.4,0),f=56,r=.14});desliza({p=O+V(VX+.6,.9,2.9),l=O+V(VX-.1,3.5,0),f=46,r=.05},.5,E.l);W.emite("sigilo",cen(5.4),1,brilho,1.5);B.boca=3;B.raiva=0;B.med=.6;W.som("susto",.8,GR);W.emite("raio",O+P.p,6,brilho);espera(.42);corta(ros(.1,.3,3.5,42,.06,hb*.9));S.ts=1.3;local b=P.p;T(.14,function(e) P.p=b:Lerp(V(VX,hb*.24,0),e);if e>.72 then B.sy=mix(1,.2,(e-.72)/.28) end end,E.i);S.ts=1;B.sy=.2;P.sy=.75;W.som("baque",1.4,.8);W.som("gosma",1,.8);treme(.5);W.tela("flash",brilho,.45,.16);W.emite("onda",O+B.p,1,brilho,1.6);W.emite("racha",O+B.p+V3(0,.06,0),1,brilho,2);W.emite("po",O+B.p,20);W.emite("raio",O+B.p,8,brilho);cacos(cen(.25),10,4);B.med=1;B.boca=2;B.tr=0
			TT(.3,function(e) P.sy=.75+.25*e end,E.bk);desliza(ros(.1,.6,3.6,38,0,.6),.8);espera(.5);W.som("vush",.8,1.2);local q=P.p;T(.36,function(e,t) P.p=q:Lerp(V(-.84,0,0),e)+V(0,math.sin(t*math.pi)*.9,0) end);W.som("passo",.6,1);corta(ros(.04,.95,2.9,36,.04,.32));desliza(ros(.04,.85,2.6,36,0,.34),1.2);T(.18,function(e) B.ey=1.25*e end,E.bk);W.som("fio",.8,.7);B.olx=-.8;B.oly=.2;espera(.25);pisc();espera(.14);pisc();W.som("hm",.6,GR);espera(.32);corta(ros(.2,.25,3.7,40,0,hb*.7));T(.16,function(e) B.sy=mix(.2,1.35,e);B.ey=1.25*(1-e) end,E.o);B.tr=1;T(.3,function(_,t) B.sy=1.35-.3*t+.1*math.sin(t*30) end);B.sy=1;B.tr=0;local X=corte(B,"q");X.x=0;X.a=0;W.som("estouro",1.2,.8);W.som("baque",1,1);treme(.35);W.tela("flash",cor("#ffffff"),.35,.1);impacto(cen(),RECH[1],1.8);cacos(cen(),30,5,nil,1.3);W.emite("gota",cen(),40,RECH[1]);S.ts=.35;TT(.6,function(e) S.ts=.35+.65*e end,nil,true);local f=quebra(X,1);B.vesgo=-1;B.oly=0;espera(.95);f() end
		-- RAINHA: para o tempo, corta tudo, e so depois desmonta
		function GOLPE.q() corta(fot(-.1,2.6,36,.04));desliza(fot(-.05,2.25,36),.8,E.o);W.som("sino",.7,1.3);espera(.4);W.emite("brilho",P.pt(V3(2.45,6.6,2.1)),1,cor("#ffffff"),.9);W.som("lamina",.7,1.4);espera(.35);vira();corta(aberta(3.3,1.0,0));espera(.14);P.p=V(0,-60,0);W.emite("risco",O+V(-.84,.9,0),8,brilho);W.som("vush",1,1.3);W.tela("pb",1);espera(.22);corta(ros(.05,.12,2.3,36,0,fb));medo();B.tr=0;W.som("tempo",.8,1);espera(.4)
			local pos={{-.45,.15,2.3,.12},{.45,.45,2.7,-.1},{0,-.05,2.1,.06}};for i=1,12 do if i%4==1 then local c=pos[(i-1)//4+1];corta(ros(c[1],c[2],c[3],40,c[4],fb-.1)) end;local p=cen(hb*rnd(.2,.95))+V(rnd(-.15,.15),0,.3);W.emite("corte",p,1,brilho,rnd(.8,1.3),rnd(0,6.28));W.som("lamina",.45,rnd(1.1,1.7));faisca(p,5);treme(.06);espera(.07) end;B.tr=0
			P.p=V(VX+1.05,0,.25);P.ro=-.2;P.olx=0;corta(ros(-.55,.1,2.5,34,0,hb*.6));desliza(ros(-.45,.08,2.25,34,0,hb*.6),.8);B.med=.3;B.boca=1;B.oly=0;espera(.25);pisc();espera(.2);P.pi=1;W.som("lamina",1,1.1);W.som("passo",.7,1.6);espera(.22);W.tela("pb",0);P.pi=0;B.med=1;B.boca=2;B.vesgo=0;B.sy=1;local X=corte(B,"q");corta(ros(0,.2,3.1,38,-.04,hb*.55));W.som("gosma",1,1);W.som("baque",1,1.1);treme(.25);W.tela("flash",brilho,.35,.14);for i=1,4 do W.emite("corte",cen(hb*.25*i),1,brilho,1.3,i*.9) end;impacto(cen(),brilho,1.4);cacos(cen(),14,3.4);grita();X.solto=true
			S.ts=.5;desliza(ros(.05,.15,2.9,38,0,hb*.5),1);T(.34,function(e) for _,g in X.G do g.off=V3(g.S*.45+g.H*.35,g.H*.28,0)*e end end,E.o);B.vesgo=1;pisc();S.ts=1;espera(.14);local f=quebra(X,.72);cacos(cen(),12,3);espera(.85);f();P.p=V(VX+1.05,0,.25) end
		vai(function()
			W.tela("barras",true);W.tela("nome",t1);corta(aberta(3.5,math.max(.9,hb*.6),-.05));desliza(aberta(3.0,math.max(.9,hb*.6),-.05),.8,E.o)
			if op.curta then P.p=V(-.84,0,0);vira();espera(.2);medo();W.som("vush",1,1);espera(.25);trava();local m=(t1=="p" or t1=="k") and "h" or (t1=="n" or t1=="q") and "q" or "v";local X=corte(B,m);corta(ros(.1,.2,2.9,38,0,hb*.55));W.som("lamina",1,1);W.som("gosma",1,1);treme(.3);impacto(cen(),brilho,1.4);cacos(cen(),18,4);W.emite("corte",cen(),1,brilho,1.4,m=="h" and -.26 or 1.4);if m=="q" then local f=quebra(X,1);espera(.8);f() else separa(X) end
			else salto(P,-1.45,.28,.2);salto(P,-.84,.28,.2);espera(.1);GOLPE[t1]() end
			termina();W.tela("barras",false);S.fim=true end)
	end
	function S.passo(dt) dt=math.min(dt,.05);local r=dt*S.rapido;S.agora+=r*S.ts
		local N={};local L=TW;TW={};for _,w in L do w.t+=w.real and r or r*S.ts;local k=math.min(1,w.t/w.d);if w.f then w.f(w.e(k),k) end;if k>=1 then if w.co then N[#N+1]=w.co end else TW[#TW+1]=w end end;for _,co in N do volta(co) end
		for _,f in cada do f(r*S.ts) end;for _,A in VIVOS do A.up() end;tremor*=math.exp(-r*7);local j=tremor*1.1
		local p=cam.p+V3(rnd(-j,j),rnd(-j,j),rnd(-j,j));if (cam.l-p).Magnitude>.1 then W.cam(CFrame.lookAt(p,cam.l)*ANG(0,0,cam.r),cam.f) end end
	function S.limpa() for _,p in LIXO do p:Destroy() end;table.clear(LIXO) end
	return S
end
return C
