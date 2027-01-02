--!nonstrict
-- diretor dos ataques. Tudo acontece em cima do tabuleiro: a cena e calculada em espaco proprio (1 casa = 4) e W.base/W.e poem no lugar
-- W: peca(nome)->parte  mapa[nome]={c,s}  info[t]  cam(cf,fov)  emite(nome,pos,n,cor,escala)  som(nome,vol,tom)  tela(tipo,...)  base (CFrame)  e (escala)  move(partes,cfs)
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
	-- ---------- camera (em espaco da cena) e colocacao no tabuleiro
	local BASE,ESC=W.base or CF(),W.e or 1;local function mundoP(v) return (BASE*CF(v*ESC)).Position end
	local PT,CFS,NP={},{},0;local TAM={};local LONGE=W.longe or CF(0,-120,0)
	local function fixa(p,s,cf) s=s*ESC;local a=TAM[p];if not a or math.abs(a.X-s.X)+math.abs(a.Y-s.Y)+math.abs(a.Z-s.Z)>.0015 then TAM[p]=s;p.Size=s end;NP+=1;PT[NP]=p;CFS[NP]=BASE*(CF(cf.Position*ESC)*(cf-cf.Position)) end
	local GUA={};local function guarda(p) GUA[p]=true end
	local cam={p=V3(),l=V3(),f=40,r=0};local gid=0;local tremor=0
	local function corta(s) gid+=1;cam.p=s.p;cam.l=s.l;cam.f=s.f;cam.r=s.r or 0 end
	local function desliza(s,d,e,real) gid+=1;local id=gid;local a={p=cam.p,l=cam.l,f=cam.f,r=cam.r};TT(d,function(k) if id~=gid then return end;cam.p=a.p:Lerp(s.p,k);cam.l=a.l:Lerp(s.l,k);cam.f=mix(a.f,s.f,k);cam.r=mix(a.r,s.r or 0,k) end,e or E.io,real) end
	local function treme(v) tremor=math.max(tremor,v) end
	local asp=W.aspecto or .55
	local function fitD(w,f) local h=math.tan(math.rad(f/2));return math.max(w/2/(h*asp),w*.5/h) end
	-- ---------- cores
	local PAL={};local function cor(h) return Color3.fromHex(h) end
	local FIXA={d=cor("#241008"),w=cor("#ffffff"),m=cor("#5a2a10"),s=cor("#dfe8f2"),r=cor("#3a0712"),l=cor("#ff6b7d")}
	local function pinta(p,nome,pal) local k=string.sub(nome,-1);p.Color=pal[k] or FIXA[k] or FIXA.w;W.material(p,(k=="g" and string.sub(nome,1,3)=="lam") and "o" or k,pal) end
	local LIXO={};local function pega(nome,pal) local p=W.peca(nome);if not p then return nil end;local m=W.mapa[nome];pinta(p,nome,pal);LIXO[#LIXO+1]=p;return {p=p,c=V3(m.c[1],m.c[2],m.c[3]),s=V3(m.s[1],m.s[2],m.s[3]),n=nome} end
	local function grupo(pre,pal) local L={};for n in W.mapa do if string.sub(n,1,#pre+1)==pre.."_" and #n==#pre+2 then local q=pega(n,pal);if q then L[#L+1]=q end end end;return L end
	local function poe(L,cf,ex,ey,ez) for _,q in L do fixa(q.p,V3(q.s.X*ex,q.s.Y*ey,q.s.Z*ez),cf*CF(q.c.X*ex,q.c.Y*ey,q.c.Z*ez)) end end
	local function some(L) for _,q in L do guarda(q.p) end end
	-- ---------- olhos vivos
	local function olhos(t,pal) local I=W.info[t].F;local L={};for _,s in {-1,1} do local o={s=s};for k,n in {b="olho_w",i="iris_d",z="luzinha_w",sb="sobr_d",pa="palp_a",v="veias_r"} do local q=pega(n,pal);if k=="pa" then q.p.Color=I.pele=="c" and pal.c or pal.a elseif k=="v" then q.p.Color=cor("#ff3b4a") end;o[k]=q end;L[#L+1]=o end;return {F=I,L=L} end
	local function moveOlho(A,o,base,sx,sy) -- base: raiz da peca (ja com inclinacao)
		local F=A.ol.F;local r=F.r*(1+A.med*.16);local m=A.med;local raiz=base*CF(F.dx*o.s*sx,F.y*sy+(A.ey or 0),F.z*sx)*ANG(0,o.s*.22,0);local j=m*.03;local ox=(A.olx-o.s*A.vesgo)*r*.34+rnd(-j,j);local oy=A.oly*r*.34+rnd(-j,j);local k=1-m*.58
		local function um(q,cf,e,ey) fixa(q.p,V3(q.s.X*e,q.s.Y*e*(ey or 1),q.s.Z*e),cf*CF(q.c*e)) end
		um(o.b,raiz,r);um(o.i,raiz*CF(ox,oy,r*.42),r*k);um(o.z,raiz*CF(ox-.17*r*k,oy+.24*r*k,r*(.42+.17*k)),r*k)
		um(o.sb,raiz*CF(0,r*(1.30+m*.30-A.raiva*.2),r*.55)*ANG(0,0,-o.s*(A.raiva*-.42+m*.42)),r);local pi=A.pi;if A.pisca and m<.3 and (S.agora*.31+.2)%1>.965 then pi=1 end
		um(o.pa,raiz*ANG(-.55-m*.5+pi*1.75+A.raiva*.18,0,0),r);if m>.6 then um(o.v,raiz,r) else guarda(o.v.p) end
	end
	-- ---------- ator
	local function ator(t,pal) local A={t=t,pal=pal,p=V3(),ro=0,inc=0,sy=1,tr=0,cy=0,y=0,med=0,olx=0,oly=0,vesgo=0,pi=0,raiva=1,pisca=true,boca=1,vivo=true,esc=1};local I=W.info[t];A.I=I
		A.corpo=grupo(t.."_c",pal);A.arma=grupo(t.."_d",pal);A.bocas={};for i=1,3 do A.bocas[i]=grupo(t.."_b"..i,pal) end;A.ol=olhos(t,pal)
		function A.raiz() local tr=A.tr*.1;return CF(A.p+V3(tr*math.sin(S.agora*61),0,0))*ANG(0,A.ro,0)*ANG(0,0,A.inc+A.tr*math.sin(S.agora*47)*.02) end
		function A.up() if not A.vivo then return end;local b=A.raiz();local res=1+math.sin(S.agora*2.4+A.p.X)*.008;local sy=A.sy*res;local sx=1/math.sqrt(math.max(.05,A.sy))*(2-res);poe(A.corpo,b,sx,sy,sx);poe(A.arma,b*CF(0,A.cy,0),sx,sy,sx);for i,L in A.bocas do if i==A.boca then poe(L,b,sx,sy,sx) else some(L) end end;for _,o in A.ol.L do moveOlho(A,o,b,sx,sy) end end
		function A.pt(v) return (A.raiz()*CF(v+V3(0,A.cy,0))).Position end
		function A.esconde() A.vivo=false;some(A.corpo);some(A.arma);for _,L in A.bocas do some(L) end end
		VIVOS[#VIVOS+1]=A;return A end
	-- ---------- gelatina: cubinhos com fisica simples; no fim sao sugados por quem atacou
	local CUB={};for i=1,W.cubos or 70 do local p=W.peca("cubo_j");W.material(p,"j",{});guarda(p);LIXO[#LIXO+1]=p;CUB[i]={p=p,l=0,on=false} end;local ci=0;local RECH={};local suga=nil
	local function cacos(p,n,v,dir,esc) for _=1,n do ci=ci%#CUB+1;local q=CUB[ci];local d=V3(rnd(-1,1),rnd(.1,1.3),rnd(-.6,1)).Unit;if dir then d=d*.6+dir end;q.pos=p+V3(rnd(-.2,.2),rnd(-.2,.2),rnd(-.2,.2));q.v=d*(v*K*rnd(.4,1));q.s=rnd(.16,.42)*(esc or 1);q.z=V3(rnd(.6,1.2),1,rnd(.7,1.1));q.r=V3(rnd(0,6),rnd(0,6),0);q.w=V3(rnd(-14,14),rnd(-14,14),0);q.l=rnd(1.2,2.5);q.on=true;q.p.Color=RECH[rng:NextInteger(1,#RECH)] end end
	local function upCacos(dt) for _,q in CUB do if not q.on then guarda(q.p);continue end;if suga then local d=suga-q.pos;q.v=q.v:Lerp(d.Unit*34,math.min(1,dt*9));q.pos+=q.v*dt;if d.Magnitude<1.1 then q.on=false;continue end else q.l-=dt;if q.l<=0 then q.on=false;continue end;q.v-=V3(0,44*dt,0);q.pos+=q.v*dt;if q.pos.Y<q.s*.5 and q.v.Y<0 then q.pos=V3(q.pos.X,q.s*.5,q.pos.Z);q.v=V3(q.v.X*.6,-q.v.Y*.42,q.v.Z*.6);q.w*=.5 end end;q.r+=q.w*dt;local a=q.s*math.min(1,q.l*4);fixa(q.p,V3(a*q.z.X,a,a*q.z.Z)*1.1,CF(q.pos)*ANG(q.r.X,q.r.Y,0)) end end
	-- ---------- magia em malha neon: nasce, cresce, gira e some
	local FX={};local livre={};local function magia(nome,cor,d,f,mat) -- f(k)-> cf, tamanho(V3 multiplicador), transparencia
		local L=livre[nome];local p=L and table.remove(L);if not p then p=W.peca(nome.."_g");if not p then return end;LIXO[#LIXO+1]=p end;p.Color=cor;W.material(p,mat or "fx",{});local m=W.mapa[nome.."_g"];FX[#FX+1]={p=p,n=nome,t=0,d=d,f=f,c=V3(m.c[1],m.c[2],m.c[3]),s=V3(m.s[1],m.s[2],m.s[3])} end
	local function upFx(dt) local N={};for _,q in FX do q.t+=dt;local k=math.min(1,q.t/q.d);local cf,e,tr=q.f(k);q.p.Transparency=math.clamp(tr or 0,0,1);if k<1 then fixa(q.p,V3(q.s.X*e.X,q.s.Y*e.Y,q.s.Z*e.Z),cf*CF(q.c.X*e.X,q.c.Y*e.Y,q.c.Z*e.Z));N[#N+1]=q else guarda(q.p);livre[q.n]=livre[q.n] or {};table.insert(livre[q.n],q.p) end end;FX=N end
	local function claro(c,k) return c:Lerp(Color3.new(1,1,1),k or .45) end
	local function selo(p,r,d,cor,em_pe,gira) local g0=rnd(0,6);magia("selo",cor,d,function(k) local e=r*K*math.min(1,E.bk(math.min(1,k*d/.14)));return CF(p)*(em_pe and ANG(math.pi/2,0,0) or CF())*ANG(0,g0+k*d*(gira or 3.5),0),V3(e,em_pe and 2 or 2,e),k>.75 and (k-.75)*4 or 0 end) end
	local function onda(p,r,d,cor,em_pe) magia("onda",cor,d,function(k) local e=r*K*E.o(k);return CF(p)*(em_pe and ANG(math.pi/2,0,0) or CF()),V3(e,K*(1-k)+.1,e),k*k end) end
	local function pilar(p,r,h,d,cor) magia("pilar",cor,d,function(k) local w=r*K*(k<.15 and k/.15 or (1-k)^.6);return CF(p+V3(0,h*K/2,0)),V3(math.max(.02,w),h*K,math.max(.02,w)),.25+k*.6 end) end
	local function astro(p,r,d,cor) local g=ANG(rnd(0,6),rnd(0,6),0);magia("estouro",cor,d,function(k) local e=r*K*E.o(math.min(1,k*1.6));return CF(p)*g,V3(e,e,e),k<.35 and 0 or (k-.35)/.65 end) end
	local function lascas(p,n,r,d,cor,dir) for _=1,n do local v=V3(rnd(-1,1),rnd(-.5,1.1),rnd(-.5,1)).Unit;if dir then v=(v*.45+dir).Unit end;local l=rnd(.5,1.2);local q=rnd(.5,1)*r*K;local lado=math.abs(v.Y)>.95 and V3(1,0,0) or V3(0,1,0);local x=v:Cross(lado).Unit;local g=CFrame.fromMatrix(V3(),x,v);magia("lasca",cor,d*rnd(.7,1.2),function(k) return CF(p+v*(q*E.o(k)))*g,V3(3.2*(1-k)+.05,l*3.4*(1-k*.6),3.2*(1-k)+.05),k*.5 end) end end
	local function raio(a,b,cor,d) local w=b-a;if w.Magnitude<.2 then return end;local y=w.Unit;local x=y:Cross(V3(0,0,1));x=x.Magnitude<.05 and V3(1,0,0) or x.Unit;local n="raio"..rng:NextInteger(1,3);local g=rnd(0,1)>.5 and 1 or -1;magia(n,cor,d or .16,function(k) return CFrame.fromMatrix((a+b)/2,x*g,y),V3(3.2,w.Magnitude,3.2),k<.5 and 0 or (k-.5)*2 end) end
	local function golpeArco(p,an,r,d,cor) magia("arco",cor,d,function(k) local e=r*K*(.55+.55*E.o(k));return CF(p)*ANG(0,0,an)*ANG(0,0,.7-k*1.4),V3(e,e*(1-k*.55),K*1.2),k<.3 and 0 or (k-.3)/.7 end) end
	local function risca(p,an,c,d,cor) magia("lasca",cor,d,function(k) local w=(k<.2 and k*5 or (1-k)*1.25);return CF(p)*ANG(0,0,an),V3(.55*K*w+.02,c*K*math.min(1,k*7),.3*K*w+.02),k<.5 and 0 or (k-.5)*1.4 end) end
	local function runas(p,r,d,cor,n) for i=1,n do local a0=i/n*math.pi*2;local h=rnd(.3,2.4);magia("runa"..(i%3+1),cor,d,function(k) local a=a0+k*d*5;local e=K*.17*math.min(1,k*8,(1-k)*6);return CF(p+V3(math.cos(a)*r*K,(h+k*.7)*K*.5,math.sin(a)*r*K)),V3(e,e,e),0 end) end end
	local function trinca(p,r,d,cor) local g=rnd(0,6);magia("racha",cor,d,function(k) local e=r*K*math.min(1,k*d/.07);return CF(p+V3(0,.05,0))*ANG(0,g,0),V3(e,1,e),k<.5 and 0 or (k-.5)*2 end) end
	local function enrola(de,r,d,cor,n) for _=1,n do local a,h=rnd(0,6.28),rnd(-.4,1);local q=rnd(.7,1)*r*K;local o=V3(math.cos(a)*q,h*q,math.sin(a)*q);magia("bola",cor,d*rnd(.6,1),function(k) local u=1-k*k;local c,s=math.cos(k*2.5),math.sin(k*2.5);local p=de() ;local e=.34*(1-k*.6);return CF(p+V3(o.X*c-o.Z*s,o.Y,o.X*s+o.Z*c)*u),V3(e,e,e),0 end) end end
	local function poca(p,r_,d) local c=RECH[rng:NextInteger(1,#RECH)];local z=rnd(.7,1.3);local g=ANG(0,rnd(0,6),0);local y=rnd(.03,.09);magia("bola",c,d or 9,function(k) local e=r_*math.min(1,k*16)^.5;return CF(p.X,y,p.Z)*g,V3(e,.14,e*z),k>.9 and (k-.9)*10 or 0 end,"j") end
	local function sangue(p,n,f,dir) for _=1,n do local v=V3(rnd(-1,1),rnd(.3,1.4),rnd(-.5,1.1))*(rnd(4,11)*(f or 1));if dir then v+=dir end;local z=rnd(.22,.6)*(rnd(0,1)<.15 and 1.6 or 1);local d=rnd(.55,.95);magia("bola",RECH[rng:NextInteger(1,#RECH)],d,function(k) local t=k*d;local q=p+v*t-V3(0,19*t*t,0);if q.Y<.1 then q=V3(q.X,.1,q.Z) end;local w=v-V3(0,38*t,0);return CFrame.lookAt(q,q+w+V3(0,0,.01)),V3(z*.8,z*.8,z*1.7)*(1-k*.35),0 end,"j") end;if rnd(0,1)<.3 then poca(p+V3(rnd(-3.5,3.5),0,rnd(-1,3)),rnd(.8,2.2)) end end
	-- ---------- armas gigantes
	local function obj(nome,pal) local A={L=grupo(nome,pal),e=0,cf=CF(),g=CF()};function A.up() if A.e<=.001 then some(A.L) else poe(A.L,A.cf*A.g,A.e,A.e,A.e) end end;cada[#cada+1]=A.up;return A end
	-- ---------- corte: a peca vira pedacos que abrem numa dobradica na ponta da lamina
	local NV=V3(math.cos(.16),math.sin(.16),0);local DV=V3(math.sin(.16),-math.cos(.16),0);local NH=V3(math.sin(.26),math.cos(.26),0);local DH=V3(math.cos(.26),-math.sin(.26),0)
	local function corte(B,modo) -- modo "v","h","q"
		local I=W.info[B.t];local X={modo=modo,B=B,x=-99,a=0,G={},base=B.raiz(),B_=B};local nomes=modo=="q" and {"q1","q2","q3","q4"} or {modo.."1",modo.."2"};X.base0=X.base;X.dor=0;X.c=modo=="h" and V3(0,I.yh,0) or V3(0,I.h*.5,0);X.n=modo=="h" and NH or NV;X.d=modo=="h" and DH or DV
		B.vivo=false;some(B.corpo);some(B.arma);for _,L in B.bocas do some(L) end
		for i,n in nomes do local g={L=grupo(B.t.."_"..n,B.pal),olho={},a=0,off=V3(),pv=V3(),S=(modo=="q") and (i<=2 and 1 or -1) or (i==1 and 1 or -1),H=(modo=="q") and (i%2==1 and 1 or -1) or 0,on=true};X.G[i]=g end
		for _,o in B.ol.L do local k=1;if modo=="v" then k=o.s>0 and 1 or 2 elseif modo=="q" then k=o.s>0 and 1 or 3 end;table.insert(X.G[k].olho,o) end
		function X.cf(g) return X.base*CF(g.pv+g.off)*ANG(g.ax or 0,g.gy or 0,g.a)*CF(-g.pv) end
		function X.frente() return X.c+X.d*X.x end
		function X.mundo(v) return (X.base*CF(v)).Position end
		function X.muda(g,pv) local R=ANG(g.ax or 0,g.gy or 0,g.a);g.off=g.pv+g.off-R*g.pv+R*pv-pv;g.pv=pv end -- troca a dobradica sem pulo
		function X.up() local D=X.dor;if D>0 then local t=S.agora;X.base=X.base0*ANG(math.sin(t*6.3)*.07*D,math.sin(t*4.1)*.10*D,(math.sin(t*9.7)*.07+math.sin(t*33)*.018)*D) else X.base=X.base0 end;local sq=1+D*.055*math.sin(S.agora*12.5);if not X.solto then local f=X.frente();for _,g in X.G do g.pv=f;local k=modo=="h" and (g.S>0 and 1.7 or .25) or 1;g.a=-g.S*X.a*k end end;local j=X.treme or 0;for _,g in X.G do if g.on then local cf=X.cf(g);if j>0 then cf*=CF(rnd(-j,j),rnd(-j,j)*.5,0) end;local k=g.esc or 1;local kx,ky=k*(g.sx or 1)*(2-sq),k*(g.sy or 1)*sq;local c2=cf*CF(g.pv*V3(1-kx,1-ky,1-k));g.c2=c2;g.kx=kx;g.ky=ky;g.kz=k;poe(g.L,c2,kx,ky,k);for _,o in g.olho do moveOlho(B,o,c2,kx,ky) end else some(g.L);for _,o in g.olho do for k,q in o do if k~="s" then guarda(q.p) end end end end end end
		cada[#cada+1]=X.up;X.up()
		-- carne: gomos presos nas duas faces do corte, pulsando
		-- pontos medidos dentro do corpo de cada peca (u, z, folga ate a borda): nada sai pra fora da carne
		local function ponto(i,n) local m=modo=="q" and (i%2==0 and "v" or "h") or modo;local L=I.carne[m];local k=modo=="q" and rng:NextInteger(1,#L) or 1+math.floor((i-1)/math.max(1,n-1)*(#L-1)+.5);local o=L[k];local c=m=="h" and V3(0,I.yh,0) or V3(0,I.h*.5,0);local nn=m=="h" and NH or NV;local q=c+(m=="h" and DH or DV)*o[1]+V3(0,0,o[2])
			if modo~="q" then return o[1],q,nn,X.G[2],X.G[1],o[3] end
			if m=="v" then local cima=(q-V3(0,I.yh,0)):Dot(NH)>0;return 50,q,nn,X.G[cima and 3 or 4],X.G[cima and 1 or 2],o[3] else local dir=(q-V3(0,I.h*.5,0)):Dot(NV)>0;return 50,q,nn,X.G[dir and 2 or 4],X.G[dir and 1 or 3],o[3] end end
		local function lugar(g,q) return g.c2 and g.c2*CF(q.X*g.kx,q.Y*g.ky,q.Z*g.kz) or X.cf(g)*CF(q) end
		local GOM={};for i=1,24 do local p=W.peca("bola_g");if p then LIXO[#LIXO+1]=p;W.material(p,"j",{});p.Color=RECH[i%#RECH+1];guarda(p);local x,q,n,a,b,fo=ponto(i,24);local lado=i%2==0;GOM[#GOM+1]={p=p,x=x,q=q+n*(lado and .06 or -.06),g=lado and b or a,r=math.min(rnd(.6,1.1),fo*1.9),f=rnd(0,6)} end end
		cada[#cada+1]=function() for _,o in GOM do if X.x<o.x or not o.g.on then guarda(o.p);continue end;local k=(o.g.esc or 1)*(1+.13*math.sin(S.agora*9+o.f));local e=o.r*k;fixa(o.p,V3(e*.8,e,e*.9),lugar(o.g,o.q)) end end
		-- fios: esticam enquanto a lamina abre, e arrebentam um a um atras dela
		local F={};for i=1,26 do local p=W.peca("fio_j");LIXO[#LIXO+1]=p;W.material(p,"j",{});p.Color=i%6==0 and cor("#ffd9d2") or RECH[i%#RECH+1];guarda(p);local x,q,n,a,b,fo=ponto(i,26);F[i]={fo=fo*1.85,p=p,x=x,q=q,n=n,A=a,B=b,lim=rnd(.9,2.3),r=i%4==0 and rnd(.22,.32) or rnd(.09,.17),on=true} end;X.forca=modo=="h" and 1.05 or 1.6
		cada[#cada+1]=function() for _,f in F do if not f.on or X.x<f.x then guarda(f.p);continue end;local a=lugar(f.A,f.q-f.n*.10).Position;local b=lugar(f.B,f.q+f.n*.10).Position;local w=b-a;local ln=w.Magnitude;local lim=f.lim*X.forca;if ln>lim then f.on=false;guarda(f.p);local m=(a+b)/2;cacos(m,1,1.8,nil,.6);sangue(m,2,.6);W.som("fio",.35,rnd(.8,1.5));continue end;if ln<.06 then guarda(f.p);continue end;local te=math.min(1,ln/lim);local r=math.min(f.fo,f.r*(1.5-te*.95)*5.9)*math.min(1,ln/.5)*(1-te*.25);if te>.8 then a+=V3(rnd(-.04,.04),rnd(-.04,.04),0) end;fixa(f.p,V3(r,ln+.12,r),CFrame.fromMatrix((a+b)/2,(w:Cross(V3(0,0,1))).Unit,w.Unit)) end end
		return X end
	-- ---------- cena: vitima na origem, quem ataca cai do lado esquerdo dela, camera do lado de quem joga
	function S.comeca(t1,pal1,t2,pal2,op)
		op=op or {};RECH=op.recheio or {pal2.j,pal2.j,cor("#ffffff"),pal2.a};local P,B=ator(t1,pal1),ator(t2,pal2);S.P=P;S.B=B;cada[#cada+1]=upCacos;cada[#cada+1]=upFx
		local M1=cor(({p="#ff4b2e",n="#35e06a",b="#ffb31f",r="#ff7a14",q="#ff3fc4",k="#4f6bff"})[t1]);local M2=claro(M1,.35);local BR=Color3.new(1,1,1);local IP,IB=P.I,B.I;local fb=IB.F.y/K;local hb=IB.h/K;local hp=IP.h/K;local PX=-1.35
		local de=op.de or V3(-8,0,0);P.p=de;P.ro=op.ro1 or 0;B.ro=op.ro2 or 0;P.olx=.5;B.olx=-.5
		local function cen(y) return V(0,y or hb*.5,0) end
		local function qd(az,al,D,f,r,y,x) local l=V(x or 0,y or hb*.5,0);return {p=l+V(math.sin(az)*D,al,math.cos(az)*D),l=l,f=f,r=r or 0} end
		local function plano(w,y,al,x) local D=math.clamp(fitD(w,40),3.2,9);return qd(.0,al or D*.34,D,40,0,y,x) end
		local GR=({p=1.45,n=1,b=1.05,r=.72,q=1.25,k=.75})[t2];local dur=op.mate and 1.15 or 1
		local function grita(v) W.som("grito",v or .8,GR) end
		local function medo() B.raiva=0;B.boca=3;B.med=.5;B.tr=.8;B.oly=.5 end
		local function trava() B.med=1;B.boca=2;B.tr=0;B.vesgo=1;B.olx=0;B.oly=.4;B.sy=1;B.pisca=false end
		-- sofrimento: olho esbugalha, espreme, procura ajuda, chora e grita
		local dorX;local function olhoP(i) local o=B.ol.L[i];local F=B.ol.F;if dorX then for _,g in dorX.G do for _,q in g.olho do if q==o and g.on then return (dorX.cf(g)*CF(F.dx*o.s,F.y,F.z+F.r*.4)).Position end end end;return nil end;return B.vivo and B.pt(V3(F.dx*o.s,F.y-B.cy,F.z+F.r*.4)) or nil end
		local LAG=cor("#45b4ff");local function lagrima(f) for i=1,2 do local p=olhoP(i);if p then local v=V3((i==1 and -1 or 1)*rnd(1.5,5),rnd(3,7),rnd(2,5))*(f or 1);local z=rnd(.16,.32);magia("bola",LAG,.6,function(k) local t=k*.6;return CF(p+v*t-V3(0,15*t*t,0)),V3(z,z*1.7,z),.05+k*k*.5 end,"j") end end end
		local tl,tg,fim_=0,0,false;cada[#cada+1]=function(dt) if fim_ then return end;local D=dorX and dorX.dor or B.pav or 0;if D<=0 then return end;local t=S.agora;tl-=dt;tg-=dt;if tl<=0 then tl=dorX and .07 or .16;lagrima(D) end
			if dorX then B.med=1;B.raiva=-.6;B.olx=math.sin(t*5.1)*.8;B.oly=math.sin(t*3.3)*.55;B.vesgo=math.sin(t*2.2)>.3 and -.8 or .5;B.pi=math.sin(t*3.9)>.62 and .8 or 0;if tg<=0 then tg=rnd(.55,.95);W.som("grito",.55,GR*rnd(.85,1.3)) end
			else B.med=.45+.3*math.sin(t*4);B.raiva=-.5;B.olx=math.sin(t*3.4)*.7;B.oly=.55+.3*math.sin(t*2.1);if tg<=0 then tg=rnd(.6,.9);W.som("susto",.35,GR*rnd(1,1.3)) end end end
		local function pavor(d) medo();B.pav=1;local r0=B.ro;T(d,function(e,t) B.tr=.8+1.4*t;B.ro=r0+math.sin(t*d*7)*.22;B.sy=1-.10*t+.03*math.sin(t*d*26);B.boca=math.sin(t*d*5)>.1 and 3 or 2 end,E.l);B.pav=0;B.ro=r0;B.sy=1 end
		-- pancada: congela um instante, clarao, anel, estilhacos
		local function pancada(p,f,c) c=c or M1;S.ts=.04;TT(.045+.03*f,function(_,t) if t>=1 then S.ts=1 end end,nil,true);treme(.28*f);W.tela("flash",claro(c,.5),.22*f,.07);astro(p,.75*f,.3,claro(c));onda(p,1.3*f,.32,c,true);lascas(p,math.floor(9*f),1.7*f,.38,claro(c));W.emite("estouro",p,1,c,.8*f);W.emite("faisca",p,math.floor(16*f),claro(c));W.som("baque",.9*f,1.25-f*.2) end
		-- entra: voa da casa dele ate o lado da vitima
		local function entra() W.som("vush",.9,1.1);desliza(plano(3.1,hb*.48,nil,-.55),.2,E.o,true);local a=P.p;local b=V(PX,0,.1);local ro=P.ro;T(.2,function(e,t) P.p=a:Lerp(b,e)+V3(0,math.sin(t*math.pi)*4.2,0);P.ro=mix(ro,.95,e);P.inc=-.25*math.sin(t*math.pi);B.ro=mix(op.ro2 or 0,-.25,e);if rng:NextNumber()<.7 then lascas(P.p+V3(0,3,0),1,.3,.25,M1) end end,E.io);P.inc=0;onda(P.p+V3(0,.1,0),1.1,.35,M1);W.emite("po",P.p,8);W.som("baque",.5,1.5);selo(P.p+V3(0,.12,0),1.05,1.5,M1);TT(.16,function(_,t) P.sy=1-.2*math.sin(t*math.pi) end) end
		-- rasga: a lamina entra aos poucos, em vaivem, com a peca viva e berrando
		local function rasga(X,x0,x1,d,a1,cb) dorX=X;X.dor=.75;local a0=X.a;local n=0;local h=X.modo=="h";a1=h and .42 or .47;local NG=h and 4 or 5;local P_=d*8.2*dur/NG;local u0=0;S.serrando=true
			local function pos(u,el) X.x=mix(x0,x1,u);local k=math.max(0,u)^1.2;X.a=mix(a0,a1,k)+(el or 0);for _,g in X.G do if h then if g.S>0 then g.sy=1+.22*k end else g.sx=1+.22*k;g.sy=1-.05*k end end end
			local function chuva() n+=1;local p=X.mundo(X.frente()+V3(0,0,IB.F.z*.6));if n%2==0 then sangue(p,1,.9,V3(0,2,3)) end;if n%4==0 then cacos(p,2,3.4,V3(0,.3,.7)) end;if n%6==0 then W.emite("gota",p,6,RECH[1]) end;if n%14==0 then lascas(p,2,.8,.2,claro(M1),V3(0,.5,.8)) end end
			for i=1,NG do local u1=i/NG;W.som("serra",.85,1.05+.08*i,P_*.66);W.som("fio",.5,.6+.1*i);if i==2 then desliza(qd(rnd(-.12,.12),.12,2.5,36,.07,fb,0),.45,E.io) elseif i==4 then desliza(qd(.16,.3,3.7,42,-.05,hb*.55),.45,E.io) end
				X.dor=1;T(P_*.66,function(e,t) pos(mix(u0,u1,e));X.treme=.05+.06*t;if cb then cb(math.sin(t*P_*34)) end;chuva();treme(.05) end,E.io)
				-- estalo: a carne cede e espirra
				local f=X.mundo(X.frente());sangue(f,9,1.15);cacos(f,5,4);poca(f+V3(rnd(-2,2),0,rnd(0,2)),rnd(1.6,3));W.emite("gota",f,14,RECH[1]);W.som("gosma",.8,rnd(.9,1.3));treme(.16)
				if i<NG then X.dor=.7;X.treme=.02;local b=u1-.20/NG;T(P_*.34,function(e,t) pos(mix(u1,b,math.sin(e*math.pi*.5)),.05*math.sin(t*math.pi*2.5)*(1-t));if cb then cb(.3*math.sin(e*9)) end end,E.l);u0=b end end
			X.treme=0;S.serrando=false end
		-- corte em quatro: cada golpe abre mais um pouco, esticando
		local function quatro(X) X.x=99;X.solto=true;dorX=X;X.dor=.8;local I0={};for i,g in X.G do X.muda(g,V3(g.S*.7,g.H>0 and IB.yh+1 or IB.yh*.5,0));I0[i]={o=g.off,a=g.a} end
			return function(k) for i,g in X.G do local z=I0[i];g.off=z.o:Lerp(V3(g.S*1.5,g.H>0 and 2.0 or 0,0),k);g.a=mix(z.a,-g.S*.24*g.H,k);g.sx=1+.2*k end;X.forca=mix(2.2,1.45,k) end end
		-- explode: os pedacos voam, quicam e sao sugados por quem atacou
		local function explode(X,f) local h=X.modo=="h";local q4=X.modo=="q";X.solto=true;X.x=99;X.forca=0;X.dor=.35;local vs={};for _,g in X.G do X.muda(g,q4 and V3(g.S*.7,g.H>0 and IB.yh+1 or IB.yh*.5,0) or h and V3(0,g.S>0 and IB.yh+1.2 or IB.yh*.5,0) or V3(g.S*.8,IB.h*.45,0)) end
			W.tela("sangue");pancada(cen(h and IB.yh/K+.3 or nil),1.35,RECH[1]);sangue(cen(),26,1.7);for _=1,9 do poca(V(rnd(-1.5,1.5),0,rnd(-.7,1.2)),rnd(1.5,4.5)) end;TT(.3,function(_,t) local m=math.exp(-t*3)*math.cos(t*16)*(1-t);for _,g in X.G do g.sx=1+.22*m;g.sy=1-.12*m end end,E.l)
			for i,g in X.G do if q4 then vs[i]={v=V3(g.S*rnd(3.5,5.5),(g.H>0 and 15 or 9),rnd(1,4))*f,w=-g.S*rnd(5,9),y=rnd(-4,4)} elseif h then vs[i]=g.S>0 and {v=V3(4,15,3)*f,w=-8,y=5} or {v=V3(-2,7,0)*f,w=2.2,y=0} else vs[i]={v=V3(g.S*4.5,12,2)*f,w=-g.S*5.5,y=g.S*2.5} end end
			local at=true;cada[#cada+1]=function(dt) if not at then return end;for i,g in X.G do local q=vs[i];q.v-=V3(0,46*dt,0);g.off+=q.v*dt;g.a+=q.w*dt;g.gy=(g.gy or 0)+q.y*dt;if g.pv.Y+g.off.Y<1 and q.v.Y<0 then g.off=V3(g.off.X,1-g.pv.Y,g.off.Z);q.v=V3(q.v.X*.5,-q.v.Y*.38,q.v.Z*.5);q.w*=.4;q.y*=.4;if rnd(0,1)<.55 then q.v=V3(rnd(-3,3),rnd(5,8),0);q.w=rnd(-3,3) end;local m=X.mundo(g.pv+g.off);poca(m,rnd(1.5,3.2),6);sangue(m,3,.6) end end end
			grita(.9);W.som("gosma",1,1.1);cacos(cen(),24,5.2,nil,1.25);W.emite("gota",cen(),30,RECH[1]);pilar(V(0,0,0),.6,3.0*dur,.45,RECH[1]);trinca(V(0,0,0),1.35,1.3,M1);onda(V(0,.05,0),2.1,.5,RECH[1]);onda(V(0,.1,0),1.3,.38,claro(M1));desliza(plano(3.4,hb*.6,nil,-.1),.35,E.o)
			return function() fim_=true;X.dor=0;P.olx=.3;local alvo=P.p+V3(0,IP.h*.5,0);for _,g in X.G do local p=X.mundo(g.pv+g.off);astro(p,.55,.25,RECH[1]);cacos(p,6,2.2);W.emite("fumaca",p,4,RECH[1]) ;W.som("estouro",.7,rnd(1,1.5)) end;suga=alvo;W.som("carga",.5,2.2);T(.26,function(e) for _,g in X.G do g.esc=1-e;g.off=g.off:Lerp((X.base:PointToObjectSpace(alvo))-g.pv,e*.5) end end,E.i);at=false;for _,g in X.G do g.on=false end;astro(alvo,.7,.25,claro(M1));onda(alvo,1,.3,M1,true);W.som("moeda",.5,1.2) end end
		-- fim: cai na casa conquistada e a camera volta pro jogador
		local function termina() suga=nil;for _,q in CUB do q.on=false end;local a=P.p;local ro=P.ro;T(.2,function(e,t) P.p=a:Lerp(V3(),e)+V3(0,math.sin(t*math.pi)*3.4,0);P.ro=mix(ro,op.ro1 or 0,e);P.cy=P.cy*(1-e) end,E.io);P.inc=0;onda(V(0,.05,0),1.2,.35,M1);W.emite("po",V3(),8);W.som("passo",.9,.8);W.som("baque",.5,1.4);TT(.16,function(_,t) P.sy=1-.22*math.sin(t*math.pi) end)
			if op.mate then selo(V(0,.06,0),1.7,1.6,M1);for i=1,4 do pilar(V(math.cos(i*1.6)*1.1,0,math.sin(i*1.6)*.9),.3,3,.5,M1);astro(V(rnd(-.9,.9),hp*rnd(.7,1.4),.2),.7,.35,i%2==0 and M1 or BR);W.som("estouro",.7,1+i*.1);treme(.15);espera(.14) end;W.som("sino",.8,1);espera(.5) end
			if S.volta then local v=S.volta;desliza({p=v.p,l=v.l,f=v.f,r=0},.28,E.io,true);espera(.28,true) else espera(.15) end end
		local function carrega(p,d,n) W.som("carga",.6,1.7);enrola(p,1.1,d,claro(M1),n or 10) end
		local GOLPE={}
		-- BISPO: cajado no chao, tres selos no ceu, a lamina desce rachando tudo
		function GOLPE.b() local pt=function() return P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])) end;carrega(pt,.26,12);T(.16,function(e) P.cy=1.8*e end,E.o);medo();T(.05,function(e) P.cy=1.8*(1-e) end,E.i);onda(P.p+V3(1.7,.1,1),1.3,.3,claro(M1));W.som("baque",.9,1.2);W.som("sino",.7,1.3);treme(.15)
			selo(V(0,.06,0),1.15,1.1,M1,false,5);for i=0,2 do selo(V(0,hb+.55+i*.42,0),.95-i*.22,.75,i==1 and claro(M1) or M1,false,i%2==0 and 6 or -6) end;runas(V3(),.95,.8,claro(M1),6);raio(pt(),cen(hb+.6),claro(M1),.2)
			local Lm=obj("lam",pal1);local x={x=-IB.h*.5-3.6};local function lm(v) Lm.cf=CF(0,IB.h*.5,0)*CF(DV*x.x)*CFrame.fromMatrix(V3(),V3(0,0,1),-DV,NV)*CF((v or 0)*.5,0,0) end;lm();desliza(qd(.5,.9,3.6,42,-.06,hb*.72),.22,E.o);W.som("lamina",.9,1.2);T(.15,function(e) Lm.e=e*1.05 end,E.bk);astro(Lm.cf.Position,.8,.25,claro(M1));for i=1,3 do raio(cen(hb+1.9)+V3(rnd(-3,3),0,0),cen(hb*.9),claro(M1),.14) end
			pavor(1.0);local z=-IB.h*.5;T(.065,function(e) x.x=mix(z-3.6,z+.2,e);lm() end,E.i);trava();pancada(cen(hb),.8);local X=corte(B,"v");X.x=z+.2;X.a=.03;espera(.05);desliza(qd(.12,.35,2.9,40,.05,hb*.5),1,E.o);rasga(X,z+.2,IB.h*.5+.4,.36,.13,function(v) x.x=X.x;lm(v) end);W.som("lamina",1,.9);TT(.14,function(e) Lm.e=1.05*(1-e) end);local f=explode(X,1);espera(1.15);f() end
		-- TORRE: canhao dispara uma serra que passa rasgando de cima a baixo
		function GOLPE.r() local bo=function() return P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])) end;carrega(bo,.3,14);P.tr=.6;selo(bo(),.5,.5,M1,true,9);espera(.22);medo();espera(.1);P.tr=0
			local Sr=obj("serra",pal1);local giro,pos=0,bo();cada[#cada+1]=function(dt) giro-=dt*40;Sr.cf=CF(pos)*ANG(0,math.pi/2,0)*ANG(-.16,0,0);Sr.g=ANG(0,0,giro) end;W.som("canhao",1,1.3);pancada(bo(),.8);W.emite("fumaca",bo(),8);T(.05,function(e) P.p=V(PX-.3*e,0,.1);P.inc=.2*e end);TT(.2,function(e) P.p=V(PX-.3+.3*e,0,.1);P.inc=.2*(1-e) end)
			local a=bo();local z=-IB.h*.5;local R0=3.1;local function lugar(x) return V3(0,IB.h*.5,0)+DV*(x-R0) end;local alto=lugar(z-2.2);desliza(qd(-.25,.9,4,44,.05,hb*.8),.16,E.o);T(.16,function(e) pos=a:Lerp(alto,e)+V3(0,math.sin(e*math.pi)*1.6,0);Sr.e=.5+.55*e;if rng:NextNumber()<.8 then lascas(pos,2,.4,.2,claro(M1)) end end);pavor(1.0);raio(pos,cen(hb),claro(M1),.12);T(.05,function(e) pos=alto:Lerp(lugar(z+.3),e) end,E.i);trava();pancada(cen(hb),.9);local X=corte(B,"v");X.x=z+.3;X.a=.03
			desliza(qd(.3,.3,2.8,40,-.05,hb*.5),1,E.o);rasga(X,z+.3,IB.h*.5+.9,.4,.13,function() pos=lugar(X.x);if rng:NextNumber()<.5 then golpeArco(pos+V3(0,0,1.4),rnd(0,6),.95,.14,claro(M1)) end end);local p0=pos;TT(.2,function(e) pos=p0+V3(e*5,-e*1,0);Sr.e=1.05*(1-e) end);local f=explode(X,1);espera(1.15);f() end
		-- PEAO: some num risco, atravessa, e a cabeca escorrega
		function GOLPE.p() T(.14,function(e) P.sy=1-.3*e;P.inc=.22*e end,E.o);carrega(function() return P.p+V3(1.5,2.5,1) end,.2,8);desliza(qd(.05,.25,3.5,40,0,hb*.5,-.3),.4,E.io);W.emite("brilho",P.p+V3(2,3,1),1,BR,.7);W.som("lamina",.7,1.7);pavor(.9);W.som("vush",1,1.5);local a=P.p;local b=V(1.5,0,.35);local y=IB.yh;selo(V(-.55,y/K,0),.6,.35,M1,true,9)
			T(.05,function(e) P.p=a:Lerp(b,e);P.sy=.75;P.inc=-.3 end);for i=0,2 do risca(V(0,y/K+i*.05-.05,.35),math.pi/2-.26,3.6,.28,i==1 and BR or M1) end;golpeArco(V(.1,y/K,.3),-.26,1.35,.24,claro(M1));P.sy=1;P.inc=0;P.ro=-.8;trava();local X=corte(B,"h");local CH=IB.carne.h;local e0,e1=CH[1][1]-.35,CH[#CH][1]+.3;X.x=e0;X.a=.01;pancada(cen(y/K),1);desliza(qd(-.2,.3,3.3,40,-.05,hb*.5,.1),.22,E.o)
			for i=1,2 do W.som("lamina",.7,1.4+i*.2);golpeArco(V(rnd(-.1,.1),y/K+rnd(-.1,.1),.4),rnd(-1,1),1.2,.18,i==1 and M1 or claro(M1));lascas(cen(y/K),5,1.1,.25,claro(M1));espera(.06) end;rasga(X,e0,e1,.3,.1);P.ro=-.8;local f=explode(X,1);espera(1.1);P.ro=-.8;f() end
		-- REI: tesoura gigante de cima pra baixo, corta o corpo inteiro
		function GOLPE.k() T(.14,function(e) P.cy=.5*e;P.inc=.08*e end,E.o);W.som("sino",.8,.9);carrega(function() return P.pt(V3(IP.ponta[1],IP.ponta[2],IP.ponta[3])) end,.25,12);selo(V(0,hb+1.3,0),1.25,1.2,M1,false,-5);selo(V(0,.06,0),1.15,1.3,M1,false,5);runas(V3(),1,.9,claro(M1),6);medo()
			local A1,A2=obj("tesA",pal1),obj("tesB",pal1);local ab,ps=.55,-IB.h*.5-7.4;local G=1.25;local function lm() local b=CF(V3(0,IB.h*.5,0)+DV*ps+V3(0,0,.3))*CFrame.fromMatrix(V3(),-NV,DV,V3(0,0,1));A1.cf=b*ANG(0,0,ab);A2.cf=b*CF(0,0,-.35)*ANG(0,0,-ab) end;lm();desliza(qd(.2,.9,4.4,46,.05,hb*.85),.2,E.o);T(.16,function(e) A1.e=G*e;A2.e=G*e end,E.bk);W.som("lamina",.9,.8);astro(A1.cf.Position,.9,.25,claro(M1))
			pavor(.6);W.som("tesoura",.8,1.3);T(.06,function(e) ab=mix(.55,.12,e);lm() end);T(.07,function(e) ab=mix(.12,.6,e);lm() end);pavor(.5);local z=-IB.h*.5;local L=1.5*3.68*G;T(.07,function(e) ps=mix(z-7.4,z-L*.78,e);lm() end,E.i);trava();W.som("tesoura",1,1);T(.05,function(e) ab=mix(.6,.34,e);lm() end,E.i);pancada(cen(hb),.9);local X=corte(B,"v");X.x=z+.5;X.a=.03;desliza(qd(.1,.35,3.1,42,-.04,hb*.5),1,E.o)
			rasga(X,z+.5,IB.h*.5+.5,.36,.13,function(v) ps=X.x-L*.86;ab=.20+.10*v;lm() end);W.som("tesoura",1.2,.8);ab=.0;lm();golpeArco(cen(),1.4,1.7,.25,claro(M1));TT(.2,function(e) A1.e=G*(1-e);A2.e=G*(1-e) end);local f=explode(X,1.05);espera(1.15);f() end
		-- CAVALO: sobe num raio, cai como um meteoro
		function GOLPE.n() T(.1,function(e) P.sy=1-.3*e end);W.som("relincho",.9,1.15);selo(V(0,.06,0),1.3,1.1,M1,false,7);selo(V(0,hb+2.6,0),1.1,.8,claro(M1),false,-7);medo();local a=P.p;desliza(qd(.1,.5,4.9,50,.05,hb*.5+.95),.18,E.o);W.som("vush",1,.9);onda(P.p+V3(0,.1,0),1.2,.3,M1);T(.2,function(e) P.p=a:Lerp(V(0,hb+1.0,0),e);P.sy=1.2;P.ro=mix(.95,.3,e) end,E.o);for i=1,4 do raio(P.p+V3(rnd(-2,2),4,0),P.p+V3(rnd(-1,1),0,0),claro(M1),.16) end;W.som("lamina",.5,.6);pavor(.8);S.ts=1
			local b=P.p;W.som("vush",1,1.4);T(.07,function(e) P.p=b:Lerp(V(0,hb*.25,0),e);if e>.6 then B.sy=mix(1,.25,(e-.6)/.4) end;lascas(P.p+V3(0,5,0),2,.5,.25,M1,V3(0,1,0)) end,E.i);B.sy=.25;P.sy=.7;B.med=1;B.boca=2;B.tr=0;pancada(V(0,.35,0),1.5);trinca(V3(),1.9,1.6,M1);onda(V(0,.05,0),2.6,.5,M1);onda(V(0,.1,0),1.7,.4,BR);for i=1,6 do local an=i/6*6.28;raio(V(0,.1,0),V(math.cos(an)*1.6,rnd(.1,1),math.sin(an)*1.2),claro(M1),.2);pilar(V(math.cos(an)*1.25,0,math.sin(an)*1.0),.16,rnd(1,2),.35,M1) end;cacos(cen(.2),14,5)
			B.pav=1;B.med=1;B.boca=2;espera(.35);for i=1,2 do local c0=P.p;W.som("relincho",.5,1.2+i*.15);T(.2,function(e) P.p=c0+V3(0,7*e,0);B.sy=.25+.14*e;B.tr=1.5 end,E.o);T(.08,function(e) P.p=c0+V3(0,7*(1-e),0);B.sy=.39-.19*e end,E.i);pancada(V(0,.3,0),.9);grita(.9);cacos(cen(.2),9,4.5);onda(V(0,.1,0),1.6,.35,M1);P.sy=.75;T(.28,function(e) P.sy=.75+.25*e;B.sy=.2+.06*math.sin(e*18) end,E.o) end;B.sy=.25
			T(.12,function(e) P.sy=.7+.3*e end);local q=P.p;P.ro=.95;TT(.2,function(e,t) P.p=q:Lerp(a,e)+V3(0,math.sin(t*math.pi)*3,0) end);T(.16,function(e) B.sy=mix(.25,1.35,e);B.ey=(1-e) end,E.o);B.ey=0;T(.5,function(e,t) B.sy=1+.3*math.exp(-t*3)*math.cos(t*16);B.tr=2*t;B.boca=3 end,E.l);B.sy=1;local c0=P.p;W.som("relincho",.7,1.3);T(.25,function(e,t) P.p=c0:Lerp(V(0,hb+.15,0),e)+V3(0,math.sin(t*math.pi)*3,0);P.ro=mix(.95,.3,e) end,E.io);B.pav=0;B.tr=0;pancada(cen(hb),1);local X=corte(B,"q");local abre=quatro(X);desliza(qd(.12,.35,3.9,42,.05,hb*.6),.5,E.o)
			for i=1,5 do local y0,y1=mix(hb*.95,.05,(i-1)/5),mix(hb*.95,.05,i/5);W.som("gosma",.9,.8+i*.1);W.som("fio",.6,.6+i*.12);X.dor=1;T(.3*dur,function(e,t) P.p=V(0,mix(y0,y1,e),-.1);P.inc=.06*math.sin(t*20);X.treme=.06;abre((i-1+e)/5);treme(.06);if rnd(0,1)<.6 then sangue(P.p+V3(0,1,1),1,1) end end,E.i);local m=P.p+V3(0,1,1);sangue(m,8,1.2);cacos(m,5,4);poca(m,rnd(1.5,3));pancada(m,.4,RECH[1]);X.dor=.7;X.treme=.02;T(.10,function(e) abre((i-.12*math.sin(e*math.pi))/5) end,E.l) end
			X.treme=0;local f=explode(X,1);local q2=P.p;P.inc=0;TT(.3,function(e,t) P.p=q2:Lerp(a,e)+V3(0,math.sin(t*math.pi)*5,0);P.ro=mix(.3,.95,e) end);espera(1.2);f() end
		-- RAINHA: o tempo para, a tela vira cortes, e tudo cai de uma vez
		function GOLPE.q() W.som("lamina",.8,1.6);carrega(function() return P.pt(V3(2.2,5,1.6)) end,.2,10);desliza(qd(.05,.25,3.5,40,0,hb*.5,-.3),.4,E.io);pavor(.9);selo(V(0,hb*.5,-.8),1.5,1.1,M1,true,6);local onde=P.p;risca(V(-.7,.9,.2),math.pi/2,2.6,.25,claro(M1));W.som("vush",1,1.5);P.p=V(0,-90,0);W.tela("pb",1);B.tr=0;desliza(qd(0,.35,3.1,40,.0,hb*.5),.12,E.o);S.ts=1;espera(.08)
			trava();local X=corte(B,"q");local abre=quatro(X);local NC=18
			for i=1,NC do local an=i*2.4+rnd(-.3,.3);local p=cen(hb*rnd(.15,.9))+V(rnd(-.25,.25),0,.45);risca(p,an,rnd(2.4,4),.2,i%3==0 and BR or i%3==1 and M1 or claro(M1));if i%2==0 then golpeArco(p,an,rnd(.8,1.3),.16,claro(M1)) end;sangue(p,4,1.1,V3(math.cos(an)*6,math.sin(an)*4,2));if i%3==0 then poca(V(rnd(-1,1),0,rnd(-.3,.9)),rnd(1.2,2.6));cacos(p,3,4) end;W.som("lamina",.5,rnd(1.2,1.9));if i%3==1 then W.som("gosma",.6,rnd(1,1.4));W.som("fio",.5,.6+i*.05) end;treme(.09);X.dor=.7+.3*i/NC
				if i==6 then desliza(qd(.1,.12,2.5,36,.05,fb),.4,E.io) elseif i==12 then desliza(qd(-.12,.3,3.7,42,-.04,hb*.55),.4,E.io) end;T(mix(.17,.10,i/NC)*dur,function(e,t) abre((i-1+e)/NC*.9+.05*math.sin(t*math.pi));X.treme=.07*(1-t) end,E.o) end
			P.p=V(1.45,0,.3);P.ro=-.7;P.olx=0;astro(P.p+V3(0,3,0),.5,.2,claro(M1));W.som("tesoura",.9,1.6);for i=1,5 do risca(cen(hb*.18*i)+V3(0,0,1.6),i*1.3,4,.25,i%2==0 and BR or M1) end;T(.16,function(e) abre(.9+.25*e) end,E.i);X.treme=0;local f=explode(X,1);espera(1.2);f() end
		vai(function() W.tela("barras",true);W.tela("nome",t1);B.olx=-.6;entra();GOLPE[t1]();termina();W.tela("barras",false);S.fim=true end)
	end
	function S.daCamera(cf,f) local p=BASE:PointToObjectSpace(cf.Position)/ESC;local l=BASE:PointToObjectSpace((cf*CF(0,0,-20)).Position)/ESC;cam.p=p;cam.l=l;cam.f=f;cam.r=0;S.volta={p=p,l=l,f=f} end
	function S.passo(dt) dt=math.min(dt,.05);local r=dt*S.rapido;S.agora+=r*S.ts;NP=0;table.clear(PT);table.clear(CFS);table.clear(GUA)
		local N={};local L=TW;TW={};for _,w in L do w.t+=w.real and r or r*S.ts;local k=math.min(1,w.t/w.d);if w.f then w.f(w.e(k),k) end;if k>=1 then if w.co then N[#N+1]=w.co end else TW[#TW+1]=w end end;for _,co in N do volta(co) end
		for _,f in cada do f(r*S.ts) end;for _,A in VIVOS do A.up() end;local dentro={};for i=1,NP do dentro[PT[i]]=true end;for p in GUA do if not dentro[p] then NP+=1;PT[NP]=p;CFS[NP]=LONGE end end;W.move(PT,CFS)
		tremor*=math.exp(-r*9);local j=tremor*1.3;local p=cam.p+V3(rnd(-j,j),rnd(-j,j),rnd(-j,j));if (cam.l-p).Magnitude>.1 then W.cam(CFrame.lookAt(mundoP(p),mundoP(cam.l))*ANG(0,0,cam.r),cam.f) end end
	function S.limpa() for _,p in LIXO do if W.solta then W.solta(p) else p:Destroy() end end;table.clear(LIXO) end
	do local em=W.emite;local W0=W;W=setmetatable({emite=function(n,p,q,c,e,g) em(n,mundoP(p),q,c,(e or 1)*ESC,g) end},{__index=W0}) end
	return S
end
return C
