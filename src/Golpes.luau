-- golpes de verdade: garrada, mordida, chicote que gira, onda com passagem, estacas do chão, coisas que caem, anel com brecha, raio que varre, foice que volta, estocada e arremesso.
-- Quem comanda decide o golpe e manda um recado só; cada aparelho desenha igual e vê se acertou o próprio gato.
return function(J)
local U,D,S=J.u,J.C.D,J.C.S;local cor,fa,gira,un,sg,dif,rr,pega=U.cor,U.fa,U.gira,U.un,U.sg,U.dif,U.rr,U.pega
local V,V3,CF,ANG=Vector2.new,Vector3.new,CFrame.new,CFrame.Angles;local Z0=Vector2.zero;local PI=math.pi;local TAU=PI*2;local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max;local W=Color3.new(1,1,1)
local am=J.am;local espera=J.espera;local p3=J.p3;local move=J.move;local tela=J.tela;local parte=J.parte;local im=J.im;local rnd=J.rnd
local fx=Instance.new("Folder");fx.Name="Golpes";fx.Parent=workspace;local VM=cor("#ff3850")
J.gol={}
local function R() return rnd:NextNumber() end
local function sua(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function yaw(d) return math.atan2(-d.X,-d.Y) end -- gira o "para cima" da figura até d
-- ---------- depósito: tudo nasce no carregamento e é reaproveitado; criar e apagar no meio da luta é o que fazia o celular engasgar
local LONGE=CF(0,-60,0);local dep={};local dono={}
local function tira_dep(k,f) dep[k]=dep[k] or {};local o=table.remove(dep[k]);if not o then o=f();dono[o.m]={k,o} end;return o end
local function solta(m) local q=dono[m];if q then if not q[2].livre then q[2].livre=true;move(m,LONGE);table.insert(dep[q[1]],q[2]) end else m:Destroy() end end
local ACESO={g_raio="#ffd83a",g_feixe="#ffffff",g_anel="#ff9a3a"} -- estas brilham: cor lisa acesa em vez de textura
local EX;local function nova_peca(n)
	EX=EX or J.MODELOS:FindFirstChild("extras");local m=EX and EX:FindFirstChild(n);local q=D.mapa.extras[n];local o={e=V3(0,0,0)};if not (m and q) then o.m=parte(V3(1,1,1),LONGE,W,fx);o.s=V3(.4,.8,.4);o.c=V3(0,.4,0) else o.m=m:Clone();o.m.CastShadow=false;o.m.CFrame=LONGE;if ACESO[n] then o.m.TextureID="";for _,q in o.m:GetChildren() do if q:IsA("SurfaceAppearance") then q:Destroy() end end;o.m.Material=Enum.Material.Neon;o.m.Color=cor(ACESO[n]) end;o.m.Parent=fx;o.s=V3(q.s[1],q.s[2],q.s[3]);o.c=V3(q.c[1],q.c[2],q.c[3]) end;return o end
local function peca(n,c,tr_) local o=tira_dep(n,function() return nova_peca(n) end);o.livre=false;if ACESO[n] then o.m.Color=c or cor(ACESO[n]);o.m.Transparency=tr_ or 0 end;return o end
-- e: número ou vetor; o tamanho só muda quando a diferença aparece
local function poe(o,cf,e) e=e or 1;if type(e)=="number" then e=max(.05,e);e=V3(e,e,e) end;local v=o.e;if abs(v.X-e.X)>e.X*.06 or abs(v.Y-e.Y)>e.Y*.06 or abs(v.Z-e.Z)>e.Z*.06 then o.e=e;v=e;o.m.Size=o.s*e*S end;move(o.m,cf*CF(o.c*v*S)) end
local SETOR={.70,1.08,1.48,PI} -- meia abertura
local function folha(k,img,z) return tira_dep(k,function() local i,m=tela(V(z,z),LONGE,im(img),VM,fx);return {i=i,m=m} end) end
local function zona(p,d,r,h) local o=h>=4 and folha("z4","fx_aviso",12) or folha("z"..h,"fx_zona",16);o.livre=false;if h<4 and not o.rc then o.rc=true;o.i.ImageRectOffset=V((h-1)%2*512,(h-1)//2*512);o.i.ImageRectSize=V(512,512) end;local e=r*2*S;if abs(o.m.Size.X-e)>.1 then o.m.Size=V3(e,e,.05) end;o.p=p;o.d=d;o.r=r;o.h=h;return o end
local function zq(z,u,p) p=p or z.p;z.i.ImageTransparency=math.floor((.12+.35*(1-u)+.10*sin(J.tt*22)*u)*25)/25;move(z.m,CF(p3(p,.035))*ANG(0,z.h>=4 and 0 or yaw(z.d),0)*ANG(-PI/2,0,0)) end
local function barra(c,tr) local o=tira_dep("barra",function() local m=parte(V3(.1,.1,.1),LONGE,W,fx,Enum.Material.Neon);return {m=m} end);o.livre=false;o.m.Color=c;o.m.Transparency=tr;return o.m end
local function deita(b,a,c,y,w,h) local l=(c-a).Magnitude;if l<.02 then return end;l=math.ceil(l/.35)*.35;local z=V3(w*S,h*S,l*S);if (b.Size-z).Magnitude>.12 then b.Size=z end;move(b,CFrame.lookAt(p3(a+un(c-a)*l*.5,y),p3(c+un(c-a),y))) end
-- fila de peças ao longo de uma linha (mangueira, jato, raio): cada uma tem tamanho fixo, só aparece ou some
local function fila(L,a,f,y,comp,gr,tam,giro_) local r=CFrame.lookAt(p3(a,y),p3(a+f,y));for j,q in L do local d=(j-.5)*comp;if d-comp*.5>tam then move(q.m,LONGE) else poe(q,r*CF(0,0,-d*S)*ANG(0,PI/2,0)*ANG(giro_+j*.9,0,0),V3(comp*1.04,gr,gr)) end end end
local function some_(o) for _,m in o.lixo do solta(m) end;table.clear(o.lixo) end
local function guarda(o,...) for _,q in {...} do table.insert(o.lixo,q) end end
local ESTOQUE={g_dentes=4,g_onda=8,g_ondap=2,g_ondaq=2,g_pata=4,g_mao=16,g_raio=12,g_agulha=12,g_espinho=26,g_osso=5,g_trouxa=8,g_porta=14,g_terra=1,g_bocal=1,g_foice=2,g_mang=8,g_jato=26,g_feixe=48,g_anel=78}
function J.enche_golpes() local n=0;local function pausa() n+=1;if n%6==0 then task.wait() end end
	for k,q in ESTOQUE do for _=1,q do local o=nova_peca(k);dono[o.m]={k,o};o.livre=true;dep[k]=dep[k] or {};table.insert(dep[k],o);pausa() end end
	local L={};for _=1,20 do table.insert(L,zona(Z0,V(0,1),1,4).m);pausa() end;for h=1,3 do for _=1,3 do table.insert(L,zona(Z0,V(0,1),2,h).m);pausa() end end;for _=1,10 do table.insert(L,barra(W,.5));pausa() end;for _=1,4 do local o=folha("corte","fx_corte",16);o.livre=false;table.insert(L,o.m);pausa() end;for _,m in L do solta(m) end
	-- mostra uma de cada bem pequena atrás da tela de carregar, para o celular já guardar a textura
	local c=workspace.CurrentCamera;local V_={};for k in ESTOQUE do local o=dep[k] and dep[k][#dep[k]];if o then table.insert(V_,o.m) end end;for _=1,8 do for i,m in V_ do m.CFrame=c.CFrame*CF((i%6-2.5)*3,(i//6-1.5)*3,-22) end;task.wait() end;for _,m in V_ do m.CFrame=LONGE end;J.descarrega() end
-- corpo do dono durante o golpe: giro, inclinação, braços e avanço
local function corpo(o,t) o.x.gpz=t end
local function anteve(o,u,s,l) -- u: preparo 0..1, s: batida 0..1 (some depois)
	local v=s and sin(min(1,s)*PI)^.6 or 0;local pr=s and max(0,1-s*5) or sua(u);l=l or 1
	corpo(o,{ry=-l*.75*pr+l*.85*v,rx=-.16*pr+.34*v,y=.05*pr,f=-.18*pr+.42*v,E=V(l>0 and -1.0*pr+2.1*v or -.3*pr,l>0 and 1.1*pr+.25*v or .4),D=V(l<0 and -1.0*pr+2.1*v or -.3*pr,l<0 and 1.1*pr+.25*v or .4)}) end
local K={}
-- ---------- garrada: leque curto na frente (h: 1 fino, 2 médio, 3 largo, 4 volta inteira)
K.arco={ini=function(o) local a=o.a;o.zn=zona(a.p,a.d,a.r,a.h);guarda(o,o.zn.m);o.A=SETOR[a.h] end,
	z=function(o,p,r) local w=p-o.a.p;local l=w.Magnitude;return l<o.a.r+r and (l<.4 or abs(dif(o.a.d,w))<o.A+.12) end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;if t<0 then zq(o.zn,o.t/o.T);anteve(o,o.t/o.T,nil,a.l);if a.h==4 then o.x.gpz.ry=-.5*sua(o.t/o.T) end;o.x.gpz.fz=-1.9*(a.l or 1)*sua(o.t/o.T*1.5);o.x.gpz.ME=V3(-1.5,0,0);return end
		if not o.bt then o.bt=true;some_(o);J.som("dash",-1,a.h==4 and .8 or 1.15);if a.r>2.4 then J.treme(.45) end;for j=0,(a.h==4 and 11 or 6) do local w=gira(a.d,(j/(a.h==4 and 12 or 6)-(a.h==4 and 0 or .5))*2*o.A);J.puf(a.p+w*a.r*.8,o.c:Lerp(W,.5),1,2.5,.3) end
			for k=0,(a.h==4 and 1 or 0) do local q=folha("corte","fx_corte",16);q.livre=false;q.i.ImageColor3=o.c:Lerp(W,.35);local e=a.r*2.1*S;q.m.Size=V3(e,e,.05);local l=a.l or 1;q.i.ImageRectOffset=V(l>0 and 0 or 512,0);q.i.ImageRectSize=V(l>0 and 512 or -512,512);guarda(o,q.m);o["c"..k]=q end end
		local u=min(1,t/.30);for k=0,1 do local q=o["c"..k];if q then local l=a.l or 1;move(q.m,CF(p3(a.p,.45))*ANG(0,math.atan2(a.d.X,a.d.Y)+PI*(1+k)-l*(-1.1+1.35*sua(u/.7))*(a.h==4 and 2.4 or 1),0)*ANG(-PI/2,0,0));q.i.ImageTransparency=1-min(1,sua(u/.12)*sua((1-u)/.5)) end end
		o.viva=t<.17;anteve(o,1,t/.42,a.l);if a.h==4 then o.x.gpz.ry=TAU*sua(t/.40)*(a.l or 1) end;o.x.gpz.fz=(a.l or 1)*(-1.9+(a.h==4 and 7.5 or 3.6)*sua(t/.20));o.x.gpz.ME=V3(-1.7,0,0);return t>.42 end}
-- ---------- mordida: duas arcadas fecham em cima do lugar marcado
K.mordida={ini=function(o) local a=o.a;o.zn=zona(a.p,a.d,a.r,4);o.c1=peca("g_dentes");o.c2=peca("g_dentes");guarda(o,o.zn.m,o.c1.m,o.c2.m) end,
	z=function(o,p,r) return (p-o.a.p).Magnitude<o.a.r+r end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local e=a.r*1.35;local ab;if t<0 then local u=o.t/o.T;zq(o.zn,u);ab=1.15*sua(u*1.6)+.05*sin(J.tt*30)*u;ab+=1.2*(1-sua(u*3));anteve(o,u,nil,1);local g=o.x.gpz;g.ry=0;g.E=V(-.6*u,1.2*u);g.D=g.E
		else if not o.bt then o.bt=true;move(o.zn.m,LONGE);J.som("acerto",2,.6);J.som("dash",-4,.8);J.treme(.35);J.puf(a.p,W,8,3.5,.3) end;ab=max(0,1-t/.06)*1.1+.05*max(0,sin(t*40))*max(0,1-t*4);local s=min(1,t/.36);corpo(o,{rx=.42*sin(s*PI),f=.55*sin(s*PI),E=V(1.3*(1-s),.3),D=V(1.3*(1-s),.3)});if t>.30 then ab+=2.2*sua((t-.30)/.12) end end
		local r=CF(p3(a.p,0))*ANG(0,yaw(a.d)+PI,0);poe(o.c1,r*CF(0,(.38+ab)*S*e*.8,0)*ANG(-.35*ab,0,0),e);poe(o.c2,r*CF(0,(.20-ab*.30)*S*e*.8,.03*S)*ANG(PI,0,0)*ANG(0,PI,0)*ANG(-.35*ab,0,0),e);o.viva=t>=0 and t<.14;return t>.42 end}
-- ---------- chicote: braço comprido rodando em volta do dono
K.giro={ini=function(o) local a=o.a;o.n=a.n or 1;o.sg={};o.nj=a.m=="agua" and 5 or 7
	for k=1,o.n do o.sg[k]={};for j=1,o.nj do o.sg[k][j]=peca(a.m=="agua" and "g_jato" or "g_mang");guarda(o,o.sg[k][j].m) end;if a.b then local q=peca(a.b);o.sg[k].b=q;guarda(o,q.m) end end;o.zn=zona(o.x.p,V(0,1),a.L+.2,4);guarda(o,o.zn.m);o.ang=a.a0 end,
	z=function(o,p,r) local w=p-o.x.p;local l=w.Magnitude;if l>o.a.L+.25+r or l<.3 then return false end;for k=0,o.n-1 do local q=o.ang+k*TAU/o.n-sg(o.a.w)*.30*(l/o.a.L)^2;if abs(dif(fa(q),w))*l<.24+r then return true end end;return false end,
	z2=function(o,p,r) local w=p-o.x.p;local l=w.Magnitude;if l>o.a.L+.3+r then return false end;for k=0,o.n-1 do local q=dif(fa(o.ang+k*TAU/o.n),w)*sg(o.a.w);if q>-.25 and q<1.15 then return true end end;return false end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local u=min(1,o.t/o.T);local L=a.L*sua(u)*(t>a.D-.25 and max(.05,(a.D-t)/.25) or 1);if t<0 then zq(o.zn,u*.6,o.x.p);o.ang=a.a0-sg(a.w)*.5*sua(u) else if not o.bt then o.bt=true;J.som("dash",0,.6) end;o.zn.i.ImageTransparency=.72;move(o.zn.m,CF(p3(o.x.p,.035))*ANG(-PI/2,0,0));o.ang+=a.w*d*min(1,.35+t*1.6);o.sm=(o.sm or 0)+d;if o.sm>.45 then o.sm=0;J.som("dash",-12,.7) end end
		local cp=(a.L-.35)/o.nj;local ag=a.m=="agua";o.pt=o.pt or {};for k=1,o.n do local pa;for j=0,o.nj do local l=.35+cp*j;local q=o.ang+(k-1)*TAU/o.n-sg(a.w)*(t<0 and .12 or .30)*(l/a.L)^2+.05*sin(J.tt*14-j)*(j/o.nj);local p=o.x.p+fa(q)*l;if pa then local s=o.sg[k][j];if l>L+cp*.5 then move(s.m,LONGE) else o.pt[k]=p;o.qa=q;poe(s,CFrame.lookAt(p3((pa+p)*.5,ag and .34 or .22+.10*sin(j*.9+J.tt*6)),p3(p,ag and .34 or .22+.10*sin(j*.9+.5+J.tt*6)))*ANG(0,PI/2,0)*ANG(ag and J.tt*13+j*.8 or 0,0,0),V3(cp*1.16,ag and .52 or 1.35,ag and .52 or 1.35)) end end;pa=p end
			if o.sg[k].b and o.pt[k] then poe(o.sg[k].b,CF(p3(o.pt[k],.02))*ANG(0,math.atan2(fa(o.qa).X,fa(o.qa).Y),0)*CF(0,0,.42*S),1.25) end;if t>0 and ag and o.pt[k] and R()<d*24 then J.puf(o.pt[k],cor("#c8f2ff"),1,2,.35) end end
		corpo(o,{ry=t>0 and sin(o.t*9)*.12 or 0,rx=.05,E=V(.9,1),D=V(.9,1)});o.x.dir=fa(o.ang);o.viva=t>=.05 and t<a.D-.2;return t>a.D end}
-- ---------- onda: parede que atravessa a sala; só dá para passar pela brecha
K.onda={solto=true,ini=function(o) local a=o.a;o.s={};local n=math.ceil(J.Z*2/.95);local w=J.Z*2/n;for j=0,n-1 do local z=-J.Z+(j+.5)*w;if abs(z-a.g)>a.gw then local nn=a.m or "g_onda";if nn=="g_onda" then local viz=function(y) return abs(z+y*w-a.g)<=a.gw end;if viz(1) then nn=a.s>0 and "g_ondaq" or "g_ondap" elseif viz(-1) then nn=a.s>0 and "g_ondap" or "g_ondaq" end end;local q=peca(nn);q.z=z;q.w=w;table.insert(o.s,q);guarda(o,q.m) end end;o.fx1=barra(VM,.88);o.fx2=barra(VM,.88);o.vd=barra(cor("#7affb0"),.80);guarda(o,o.fx1,o.fx2,o.vd) end,
	px=function(o) return -o.a.s*(J.X+.5)+o.a.s*max(0,o.t-o.T)*o.a.v end,
	z=function(o,p,r) return abs(p.X-K.onda.px(o))<.42+r*.6 and abs(p.Y-o.a.g)>o.a.gw-.10 end,
	z2=function(o,p,r) return abs(p.Y-o.a.g)>o.a.gw-.35 and (p.X-K.onda.px(o))*o.a.s>-.5 end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local x=K.onda.px(o);local u=min(1,o.t/o.T);local X=J.X;local ini,fim=max(-X,min(X,x)),a.s*X
		for i,b in {o.fx1,o.fx2} do local z0,z1=-J.Z,a.g-a.gw;if i==2 then z0,z1=a.g+a.gw,J.Z end;if z1-z0>.1 and abs(fim-ini)>.1 then local z=V3(abs(fim-ini)*S,.06,(z1-z0)*S);if abs(b.Size.X-z.X)>1.6 then b.Size=z end;move(b,CF(p3(V((ini+fim)/2,(z0+z1)/2),.03))) else move(b,LONGE) end end
		if abs(fim-ini)>.1 then local z=V3(abs(fim-ini)*S,.06,a.gw*1.7*S);if abs(o.vd.Size.X-z.X)>1.6 then o.vd.Size=z end;move(o.vd,CF(p3(V((ini+fim)/2,a.g),.03))) else move(o.vd,LONGE) end
		if t>=0 and not o.bt then o.bt=true;J.som("boom",-6,.6);J.treme(.5) end;local porta=a.m=="g_porta" or a.m=="g_mao"
		for i,q in o.s do local y=t<0 and -1.5*(1-sua(u)) or .05*sin(J.tt*9+i);local e=a.m=="g_porta" and .86 or porta and .92 or V3(q.w*1.03,1.12,1.05);poe(q,CF(p3(V(x+(porta and 0 or .08*sin(i*1.7+J.tt*5)),q.z),y))*ANG(0,a.s*PI/2,0)*ANG(a.m=="g_porta" and .10*sin(J.tt*16+i) or 0,0,0),e) end
		if t>0 and R()<d*30 then J.puf(V(x+a.s*.3,rr(-J.Z,J.Z)),porta and cor("#e8dcc8") or cor("#e8fbff"),1,2,.4) end;if t<0 then anteve(o,u,nil,a.s) elseif t<.5 then anteve(o,1,t/.5,a.s) else corpo(o,nil) end;o.viva=t>.05;return a.s*x>X+.7 end}
-- ---------- estacas: saem do chão uma depois da outra (agulha, mão de sombra, jato d'água)
K.estaca={solto=true,ini=function(o) o.L={};for i,q in o.a.L do o.L[i]={p=q[1],t=q[2]} end end,
	z=function(o,p,r) for _,q in o.L do local t=o.t-o.T-q.t;if t>=0 and t<.28 and (p-q.p).Magnitude<o.a.r+r then return true end end;return false end,
	z2=function(o,p,r) for _,q in o.L do local t=o.t-o.T-q.t;if t>-.75 and t<.3 and (p-q.p).Magnitude<o.a.r+r+.15 then return true end end;return false end,
	q=function(o,d) local a=o.a;local vivo=false;for _,q in o.L do local t=o.t-o.T-q.t;if t<-.75 then vivo=true;continue end;if t>.75 then if q.ok then q.ok=false;for _,m in q.l do solta(m) end end;continue end;vivo=true
			if not q.ok then q.ok=true;q.zn=zona(q.p,V(0,1),a.r,4);if a.m=="jato" then q.b=peca("g_jato");q.l={q.zn.m,q.b.m} else q.m=peca(a.m);q.g=R()*TAU;q.l={q.zn.m,q.m.m} end;for _,m in q.l do table.insert(o.lixo,m) end end
			if t<0 then zq(q.zn,1+t/.75) elseif not q.bt then q.bt=true;move(q.zn.m,LONGE);J.puf(q.p,a.m=="g_mao" and cor("#8a3ad8") or a.m=="jato" and cor("#c8f2ff") or cor("#d8c8b0"),6,3.5,.4);J.som("acerto",-8,.7) end
			local y=t<0 and -1.6-(-t>.12 and 0 or -1.6*(1+t/.12))*.12 or t<.09 and -1.4*(1-t/.09) or t<.45 and 0 or -1.6*sua((t-.45)/.3)
			if a.m=="jato" then local h=t<0 and -.2 or 2.7*sua(t/.12)*sua((.75-t)/.35);poe(q.b,CF(p3(q.p,h-1.4))*ANG(0,J.tt*11+q.t*7,0)*ANG(0,0,PI/2),V3(2.8,a.r*1.15,a.r*1.15)) else local w=a.m=="g_mao" and math.atan2((J.vit(o.x).p-q.p).X,(J.vit(o.x).p-q.p).Y) or q.g;poe(q.m,CF(p3(q.p,y))*ANG(a.m=="g_mao" and .15*sin(J.tt*10+q.t*9) or 0,w,0),a.e or 1) end end
		local t=o.t-o.T;if t<0 then anteve(o,min(1,o.t/o.T),nil,1);o.x.gpz.ry=0;o.x.gpz.E=V(.2,1.6);o.x.gpz.D=V(.2,1.6) elseif t<.4 then corpo(o,{rx=.4*sin(t/.4*PI),E=V(1.4,.2),D=V(1.4,.2)}) else corpo(o,nil) end;o.viva=t>=0;return not vivo end}
-- ---------- cai do céu: pata gigante, raio, agulha
K.cai={solto=true,ini=function(o) local a=o.a;o.zn=zona(a.p,V(0,1),a.r,4);o.m=peca(a.m);guarda(o,o.zn.m,o.m.m);o.g=a.m=="g_pata" and 0 or R()*TAU end,
	z=function(o,p,r) return (p-o.a.p).Magnitude<o.a.r+r end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local e=a.e or 1;if t<0 then zq(o.zn,o.t/o.T) elseif not o.bt then o.bt=true;move(o.zn.m,LONGE);if a.m=="g_raio" then J.som("raio",-3,1);J.treme(.4);J.puf(a.p,cor("#ffe88a"),12,4.5,.35);J.onda(a.p,a.r,cor("#ffe88a")) else J.som("boom",a.m=="g_pata" and -4 or -14,a.m=="g_pata" and .8 or 1.6);if a.m=="g_pata" then J.treme(.7);J.onda(a.p,a.r*1.15,o.c) end;J.puf(a.p,cor("#e8dcc8"),a.m=="g_pata" and 18 or 5,4,.5) end end
		if a.m=="g_raio" then poe(o.m,t<-.03 and LONGE or CF(p3(a.p,0))*ANG(0,o.g+math.floor(o.t*30)*1.9,0),V3(t<.16 and e or e*max(.1,1-(t-.16)/.14),e,t<.16 and e or e*max(.1,1-(t-.16)/.14))) else local y=t<-.22 and 9 or t<0 and 9*(-t/.22)^1.3 or t<.45 and 0 or 9*sua((t-.45)/.35);local c=CF(p3(a.p,y))*ANG(0,o.g,0);if a.m=="g_agulha" then c=CF(p3(a.p,min(y,9)+(t>0 and .05*sin(t*70)*max(0,1-t*5) or 0)))*ANG(PI,o.g,0)*CF(0,-1.75*e*S,0) end;poe(o.m,c,e) end
		o.viva=t>=0 and t<.16;return t>(a.m=="g_raio" and .30 or .82) end}
-- ---------- anel que cresce, com brechas para passar
K.anelao={solto=true,ini=function(o) o.b={};o.N=26;for i=1,o.N do o.b[i]=peca("g_anel",(o.a.c or o.c):Lerp(W,i%2==0 and .45 or .12));guarda(o,o.b[i].m) end end,
	livre=function(o,q) for _,g in o.a.g do if abs(dif(fa(g),fa(q)))<o.a.gw then return true end end;return false end,
	rai=function(o) return o.t<o.T and .75 or .75+(o.t-o.T)*o.a.v end,
	z=function(o,p,r) local w=p-o.a.p;local l=w.Magnitude;return abs(l-K.anelao.rai(o))<.17+r*.7 and l>.2 and not K.anelao.livre(o,math.atan2(w.Y,w.X)) end,
	z2=function(o,p,r) local w=p-o.a.p;local l=w.Magnitude;return l>K.anelao.rai(o)-.4 and l-K.anelao.rai(o)<2.4 and not K.anelao.livre(o,math.atan2(w.Y,w.X)) end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local rai=K.anelao.rai(o);local u=min(1,o.t/o.T);if t>=0 and not o.bt then o.bt=true;J.som("boom",-6,1.1);J.treme(.35) end;o.fq=(o.fq or 0)+1;local w=rai*TAU/o.N*1.18+.06;local h=t<0 and .30+.35*u or 1
		for i,b in o.b do local q=(i-.5)*TAU/o.N;local p=a.p+fa(q)*rai;if K.anelao.livre(o,q) or abs(p.X)>J.X+.2 or abs(p.Y)>J.Z+.2 then move(b.m,LONGE) else local e=b.e;if (o.fq+i)%5==0 or e.X==0 or t<0 then e=V3(w,h,.8+.4*h) end;poe(b,CF(p3(p,-.05+.06*sin(J.tt*20+i*1.7)))*ANG(0,PI/2-q,0),e) end end
		if t<0 then anteve(o,u,nil,1);o.x.gpz.ry=0;o.x.gpz.y=.5*sua(u);o.x.gpz.E=V(0,1.8);o.x.gpz.D=V(0,1.8) elseif t<.3 then corpo(o,{y=.5*max(0,1-t*12),rx=.3*sin(t/.3*PI),E=V(1,.1),D=V(1,.1)}) else corpo(o,nil) end;o.viva=t>=0;return rai>(a.R or 9) end}
-- ---------- raio que varre a sala
K.laser={ini=function(o) local a=o.a;o.w=a.w or .2;o.cp=1.5;o.f={};for j=1,math.ceil(min(a.L or 99,2*J.X+1)/o.cp) do o.f[j]=peca(a.m or "g_feixe",W);guarda(o,o.f[j].m) end;if not a.m then o.fo={};for j=1,#o.f do o.fo[j]=peca("g_feixe",a.c or o.c,.5);guarda(o,o.fo[j].m) end end;o.g=barra(VM,.6);o.h=barra(VM,.82);guarda(o,o.g,o.h);o.ang=a.a0 end,
	z=function(o,p,r) local w=p-o.x.p;local f=fa(o.ang);local l=w:Dot(f);return l>.2 and l<(o.a.L or 99) and abs(w.X*f.Y-w.Y*f.X)<o.w+r end,
	z2=function(o,p,r) local w=p-o.x.p;if w.Magnitude>(o.a.L or 99)+r then return false end;local s=sg(o.a.a1-o.a.a0);local q=dif(fa(o.ang),w)*s;return q>-.22 and q<min(1.0,abs(o.a.a1-o.ang)+.3) end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local x=o.x;local f;if t<0 then o.ang=a.a0;f=fa(a.a0);local u=o.t/o.T;local L=min(a.L or 99,J.ate_parede(x.p,f)+.2);deita(o.g,x.p+f*.3,x.p+f*L,.05,o.w*2*u+.04,.02);local f1=fa(a.a1);deita(o.h,x.p+f1*.3,x.p+f1*min(a.L or 99,J.ate_parede(x.p,f1)),.04,.06,.02);x.dir=f;anteve(o,u,nil,1);x.gpz.ry=0;return end
		if not o.bt then o.bt=true;J.som("raio",-3,.7);J.treme(.3);move(o.g,LONGE) end;local u=min(1,t/a.D);o.ang=a.a0+(a.a1-a.a0)*(u*.7+.3*sua(u));f=fa(o.ang);x.dir=f;local L=min(a.L or 99,J.ate_parede(x.p,f)+.15);local k=o.w*(1+.18*sin(J.tt*50))*(t>a.D and max(.02,1-(t-a.D)/.15) or min(1,t*12))
		fila(o.f,x.p+f*.45,f,.55,o.cp,max(.12,o.w*(a.m and 2.3 or 1.15))*(t>a.D and .5 or 1),L-.4,J.tt*(a.m=="g_jato" and 12 or 26));if o.fo then fila(o.fo,x.p+f*.45,f,.55,o.cp,max(.2,o.w*2.9)*(t>a.D and .5 or 1),L-.4,-J.tt*19) end;if R()<d*34 then J.puf(x.p+f*(L-.1),a.c or o.c,1,3,.3) end;if R()<d*20 then J.puf(x.p+f*rr(.6,L),W,1,1,.25) end;corpo(o,{rx=.16,f=-.10+.03*sin(J.tt*60),E=V(1.35,.5),D=V(1.35,.5)});o.viva=t<a.D;return t>a.D+.15 end}
-- ---------- foice que vai e volta
K.foice={ini=function(o) o.m=peca("g_foice");o.g=barra(VM,.72);guarda(o,o.m.m,o.g);o.x.semf=true end,fim=function(o) o.x.semf=false end,
	pos=function(o,t) local a=o.a;local u=math.clamp(t/a.D,0,1);return a.p+a.d*a.R*sin(u*PI)+V(-a.d.Y,a.d.X)*(a.b or 1)*sin(u*TAU) end,
	z=function(o,p,r) return (p-K.foice.pos(o,o.t-o.T)).Magnitude<.98+r end,
	z2=function(o,p,r) for j=0,5 do if (p-K.foice.pos(o,o.t-o.T+j*.13)).Magnitude<1.1+r then return true end end;return false end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local p=K.foice.pos(o,t);if t<0 then local u=o.t/o.T;deita(o.g,a.p,a.p+a.d*a.R*u,.04,1.7,.02);poe(o.m,CF(p3(a.p,1.5))*ANG(0,-u*u*14,0)*CF(0,0,-1.1*S),1);corpo(o,{ME=V3(-2.8,0,0),y=.2*u});return end
		if not o.bt then o.bt=true;J.som("dash",2,.6) end;o.sm=(o.sm or 0)+d;if o.sm>.22 then o.sm=0;J.som("dash",-8,1.2) end;o.g.Transparency=.86;poe(o.m,CF(p3(p,.55))*ANG(0,-t*17,0)*CF(.35*S,0,-1.1*S),1);if R()<d*30 then J.puf(p,cor("#c86aff"),1,2.5,.35) end;corpo(o,{ME=V3(-1.4,0,0)});o.viva=true;return t>a.D end}
-- ---------- estocada: linha reta; o corpo vai junto, ou sai uma agulha comprida
K.lanca={ini=function(o) local a=o.a;o.g=barra(VM,.70);o.h=barra(VM,.45);guarda(o,o.g,o.h);if a.m then o.m=peca(a.m);guarda(o,o.m.m) end end,
	z=function(o,p,r) local w=p-o.a.p;local l=w:Dot(o.a.d);return l>-.1 and l<o.a.l+r and abs(w.X*o.a.d.Y-w.Y*o.a.d.X)<o.a.w+r end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;local e=a.l/1.77;if t<0 then local u=o.t/o.T;deita(o.g,a.p,a.p+a.d*a.l,.03,a.w*2,.02);deita(o.h,a.p,a.p+a.d*a.l*max(.05,u),.045,a.w*2,.02);corpo(o,{rx=-.28*sua(u),f=-.30*sua(u),E=V(-.9*u,.7*u),D=V(-.9*u,.7*u)});if o.m then poe(o.m,CF(p3(a.p,.55))*ANG(0,math.atan2(a.d.X,a.d.Y),0)*ANG(PI/2,0,0)*CF(0,-.25*S*u,0),e*.62) end;return end
		if not o.bt then o.bt=true;move(o.g,LONGE);move(o.h,LONGE);J.som("dash",-2,1.4);J.puf(a.p+a.d*a.l*.8,W,5,3,.25) end;local s=min(1,t/.34);local v=s<.22 and sua(s/.22) or 1-sua((s-.22)/.78);corpo(o,{rx=.40*v,f=(o.m and .35 or max(.3,a.l-.35))*v,E=V(1.5*v,.2),D=V(1.5*v,.2)})
		if o.m then poe(o.m,CF(p3(a.p,.55))*ANG(0,math.atan2(a.d.X,a.d.Y),0)*ANG(PI/2,0,0)*CF(0,-(1-v)*1.2*e*S,0),e*(v<.05 and .62 or 1)) end;o.viva=t<.15;return t>.36 end}
-- ---------- arremesso: um objeto voa e se espatifa
K.joga={solto=true,ini=function(o) local a=o.a;o.zn=zona(a.q,V(0,1),a.r,4);o.m=peca(a.m);guarda(o,o.zn.m,o.m.m) end,z=function(o,p,r) return (p-o.a.q).Magnitude<o.a.r+r end,
	q=function(o,d) local a=o.a;local t=o.t-o.T;if t<0 then local u=o.t/o.T;zq(o.zn,u);local p=a.p:Lerp(a.q,u);poe(o.m,CF(p3(p,.7*(1-u)+.25+sin(u*PI)*2.6))*ANG(o.t*9,o.t*6,0),a.e or 1.2);if u<.3 then corpo(o,{rx=.35*sin(u/.3*PI),E=V(1.6*sin(u/.3*PI),.8),D=V(1.6*sin(u/.3*PI),.8)}) elseif not o.lz then o.lz=true;corpo(o,nil) end;return end
		if not o.bt then o.bt=true;some_(o);J.som("acerto",-1,.55);J.som("boom",-14,1.4);J.treme(.2);J.puf(a.q,o.c:Lerp(W,.4),14,4.5,.4);J.onda(a.q,a.r,o.c) end;o.viva=t<.12;return t>.14 end}
-- ---------- cavando: monte de terra que anda
K.monte={ini=function(o) o.m=peca("g_terra");guarda(o,o.m.m) end,q=function(o,d) local u=min(1,o.t*5)*min(1,max(0,(o.a.D-o.t)*5));poe(o.m,CF(p3(o.x.p,-.8*(1-u)+.04*sin(J.tt*34)))*ANG(0,J.tt*5,.08*sin(J.tt*27)),1.35);if R()<d*22 then J.puf(o.x.p,cor("#8a5a34"),2,3,.4) end;return o.t>=o.a.D end}
-- a foice na mão da Dona Morte
K.segura={ini=function(o) o.m=peca("g_foice");guarda(o,o.m.m) end,q=function(o,d) local x=o.x;local g=x.gpz;if x.semf or x.som_ then move(o.m.m,LONGE) else if g and g.fz then poe(o.m,CF(p3(x.p,x.y+.62))*ANG(0,x.b.ang+g.fz,0)*CF(0,0,.25*S)*ANG(0,0,g.fz>0 and 0 or 0),1.12) else poe(o.m,CF(p3(x.p,x.y+.02+.06*sin(J.tt*2)))*ANG(0,x.b.ang,0)*CF(.62*S,0,.22*S)*ANG(-PI/2,0,0)*ANG(0,.06*sin(J.tt*1.3),0),1.12) end end end}
local function acaba(o) some_(o);if o.x.gpz and not o.quer then o.x.gpz=nil end;if K[o.k].fim then K[o.k].fim(o) end;o.fora=true end
local function cria(x,k,a) if not K[k] or #J.gol>46 then return end;local o={x=x,k=k,a=a,t=0,T=a.T or .6,nm=x.nm,c=x.c,lixo={},viva=false};K[k].ini(o);table.insert(J.gol,o);return o end
function J.ataque_mon(x,k,a) am.ev_d("gv",{x.nid or 0,k,a});return cria(x,k,a) end
function J.segura_foice(x) cria(x,"segura",{T=0}) end
local PQ={arco=true,mordida=true,giro=true,onda=true,estaca=true,cai=true,anelao=true,laser=true,foice=true,lanca=true,joga=true,monte=true}
function J.golpe_cli(x,k,a) if x and PQ[k] and type(a)=="table" then cria(x,k,a) end end
function J.limpa_golpes() for _,o in J.gol do acaba(o) end;table.clear(J.gol) end
J.golmax={};function J.passo_golpes(d)
	if #J.gol>0 and J.dreal then for _,o in J.gol do if o.k~="segura" and J.dreal>(J.golmax[o.k] or 0) then J.golmax[o.k]=J.dreal end end end
	for i=#J.gol,1,-1 do local o=J.gol[i];if not o then continue end;local q=K[o.k];o.t+=d;local x=o.x
		if o.k~="segura" and ((x.hp<=0 and not (q.solto and o.t>o.T)) or (not x.boss and x.tonto>0 and o.t<o.T)) or (o.k=="segura" and x.hp<=0) then acaba(o);table.remove(J.gol,i);continue end
		if q.q(o,d) then acaba(o);local k=table.find(J.gol,o);if k then table.remove(J.gol,k) end;continue end
		if o.viva and q.z then for _,g in J.G do if g.pul<=0 and g.bote<=0 and not g.fan and q.z(o,g.p,g.r*.35) then J.machuca(g,o.nm);if J.fase~="jogo" then return end end end end end end
function J.perigo(p) for _,o in J.gol do local q=K[o.k];if (q.z2 and q.z2(o,p,.25)) or (not q.z2 and q.z and o.t<o.T+.17 and q.z(o,p,.30)) then return true end end;for _,a in J.avs do if J.na_zona(a.a,p,.5) then return true end end;return false end
-- ==================== chefes ====================
local B=J.CHEFE;local G=J.ataque_mon;local function viva(x,i) return i==J.id and x.hp>0 and #J.G>0 end;local function alvo(x) return J.vit(x) end
local function chega(x,i,dist,vel,tm) local t=0;while t<tm and viva(x,i) do local w=alvo(x).p-x.p;x.dir=un(w);if w.Magnitude<=dist then break end;local a=J.tt;espera(0);local d=J.tt-a;t+=d;if x.tonto<=0 then x.p=J.prende(x.p+x.dir*vel*d,x.r) end end;return viva(x,i) end
local function garra(x,l,r,h,T) local f=un(alvo(x).p-x.p);x.dir=f;G(x,"arco",{p=x.p,d=f,r=r,h=h,l=l,T=T}) end
local function brechas(n) local a=R()*TAU;local L={};for k=0,n-1 do L[k+1]=a+k*TAU/n end;return L end
local function anelao(x,n,v,T,p) G(x,"anelao",{p=p or x.p,v=v,g=brechas(n),gw=n>2 and .42 or .55,R=2*J.X,T=T}) end
-- Cachorro
function B.mordidas(x,i,fu) for j=1,fu and 4 or 3 do if not chega(x,i,1.5,5.2,.7) then return end;local g=alvo(x);local w=g.p+g.v*.10-x.p;local f=un(w);x.dir=f;G(x,"mordida",{p=x.p+f*min(w.Magnitude,1.9),d=f,r=1.05,T=j==1 and .55 or .40});espera(j==1 and .75 or .60) end end
function B.rabada(x,i,fu) for j=1,fu and 2 or 1 do if not chega(x,i,1.7,4.6,.9) then return end;G(x,"arco",{p=x.p,d=x.dir,r=2.35,h=4,l=j%2==0 and -1 or 1,T=.62});espera(1.0) end;if fu then anelao(x,3,3.6,.35);espera(.6) end end
function B.enterra(x,i,fu) for _=1,fu and 2 or 1 do if not viva(x,i) then return end;J.pufm(x.p,cor("#8a5a34"),24,4,.6);J.somm("dash",-2,.5);x.som_=true;local D=1.7;G(x,"monte",{D=D+.5,T=0});local t=0;while t<D and viva(x,i) do local a=J.tt;espera(0);local d=J.tt-a;t+=d;local w=alvo(x).p-x.p;if w.Magnitude>.15 then x.p=J.prende(x.p+un(w)*min(4.4,1.5+t*2.4)*d,x.r) end end;if not viva(x,i) then x.som_=false;return end
	G(x,"mordida",{p=x.p,d=x.dir,r=1.45,T=.50});espera(.50);x.som_=false;x.sq=1.5;J.pufm(x.p,cor("#8a5a34"),34,6,.7);J.tremem(.8);if fu and viva(x,i) then anelao(x,2,3.4,.2) end;espera(.75) end end
function B.patada(x,i,fu) for j=1,fu and 5 or 3 do if not viva(x,i) then return end;local g=alvo(x);x.dir=un(g.p-x.p);x.sq=1.3;G(x,"cai",{p=J.prende(g.p+g.v*.35,.4),r=1.25,m="g_pata",T=.80,e=1.05});espera(j==(fu and 5 or 3) and 1.1 or .55) end end
-- Rei Aspirador
function B.mangueira(x,i,fu) local s=pega{-1,1};local a=math.atan2(x.dir.Y,x.dir.X)+PI*.6*s*-1;G(x,"giro",{a0=a,L=4.3,w=2.0*s,D=3.3,T=.8,b="g_bocal",c=cor("#7a8aa0")});espera(4.15);if fu and viva(x,i) then G(x,"giro",{a0=a,L=4.3,w=-2.5*s,D=2.6,T=.5,b="g_bocal",c=cor("#7a8aa0")});espera(3.2) end end
local function chove(x,i,n,m,dt,r,e) for j=1,n do if not viva(x,i) then return end;local g=alvo(x);local q=j%2==1 and g.p+g.v*.4 or J.prende(g.p+fa(R()*TAU)*rr(1,2.6),.4);x.dir=un(q-x.p);x.sq=1.2;G(x,"joga",{p=x.p,q=J.prende(q,.4),m=type(m)=="table" and pega(m) or m,r=r,T=.85,e=e});J.somm("tiro",-8,.6);espera(dt) end end
function B.engole(x,i,fu) J.somm("dash",2,.35);x.ug="puxa";local t=0;while t<1.5 do if not viva(x,i) then return end;local a=J.tt;espera(0);local d=J.tt-a;t+=d;J.sorve(x,d);if R()<.5 then J.puxo(x.p,x.c) end;x.sq=1+.1*sin(J.tt*30) end;x.ug="engole";garra(x,1,2.2,4,.32);espera(.6);chove(x,i,fu and 8 or 5,{"g_trouxa","g_osso"},.20,.85,1.15);espera(.9) end
function B.escovao(x,i,fu) for j=1,fu and 4 or 2 do if not chega(x,i,2.0,4.8,.7) then return end;garra(x,j%2==0 and -1 or 1,2.7,3,j==1 and .60 or .45);espera(j==1 and .82 or .68) end end
-- Lavadora e Banheira
function B.enxurrada(x,i,fu) local s=pega{-1,1};for j=1,fu and 3 or 2 do if not viva(x,i) then return end;G(x,"onda",{s=s,g=rr(-J.Z+1.1,J.Z-1.1),gw=1.05,v=fu and 4.1 or 3.6,T=1.05,m="g_onda"});J.somm("aviso",-6,.7);s=fu and -s or s;espera(fu and 2.0 or 2.2) end;espera(1.2) end
function B.centrifuga(x,i,fu) local s=pega{-1,1};G(x,"giro",{a0=R()*TAU,n=fu and 3 or 2,L=3.7,w=1.55*s,D=3.8,T=.85,m="agua",c=cor("#6ad0ff")});local t=0;while t<4.4 and viva(x,i) do local a=J.tt;espera(0);local d=J.tt-a;t+=d;if t>1 then x.p=J.prende(x.p+un(alvo(x).p-x.p)*.9*d,x.r) end end end
function B.roupa_suja(x,i,fu) chove(x,i,fu and 10 or 7,"g_trouxa",.24,.95,1.35);espera(.9);if fu and viva(x,i) then anelao(x,3,3.4,.35);espera(.8) end end
function B.tampada(x,i,fu) for j=1,fu and 3 or 2 do if not chega(x,i,1.9,4.2,.8) then return end;garra(x,j%2==0 and -1 or 1,2.5,j==3 and 4 or 2,.62);espera(.88) end end
function B.jatao(x,i,fu) for j=1,fu and 2 or 1 do if not viva(x,i) then return end;local f=alvo(x).p-x.p;local a=math.atan2(f.Y,f.X);local s=pega{-1,1};G(x,"laser",{a0=a-1.05*s,a1=a+1.15*s,D=1.75,T=.85,w=.30,m="g_jato",c=cor("#5ac8ff")});espera(2.75) end end
function B.geiser(x,i,fu) local L={};local n=fu and 13 or 9;for j=0,n-1 do L[j+1]={J.prende(j%3==0 and alvo(x).p+fa(R()*TAU)*.3*j/3 or V(rr(-J.X,J.X),rr(-J.Z,J.Z)),.5),j*.16} end;G(x,"estaca",{L=L,r=.85,m="jato",T=.80});espera(.8);if viva(x,i) then local g=alvo(x);G(x,"estaca",{L={{g.p,0},{J.prende(g.p+g.v*.6,.4),.25},{J.prende(g.p-g.v*.5,.4),.5}},r=.85,m="jato",T=.75}) end;espera(n*.16+.5) end
-- Doutora Agulha
function B.espetadas(x,i,fu) for j=1,fu and 5 or 3 do if not viva(x,i) then return end;local g=alvo(x);local f=un(g.p+g.v*.16-x.p);x.dir=f;G(x,"lanca",{p=x.p,d=f,l=min(6.5,J.ate_parede(x.p,f)),w=.30,T=j==1 and .60 or .38,m="g_agulha"});espera(j==1 and .82 or .58) end end
function B.costura(x,i,fu) for _=1,fu and 3 or 2 do if not viva(x,i) then return end;local f=un(alvo(x).p-x.p);x.dir=f;local L={};local n=math.floor(J.ate_parede(x.p,f)/.75);for j=1,n do for _,s in fu and {-.42,0,.42} or {-.22,.22} do table.insert(L,{x.p+gira(f,s)*(.6+j*.75),j*.085}) end end;G(x,"estaca",{L=L,r=.48,m="g_espinho",T=.80,e=.85});espera(1.25) end;espera(.4) end
function B.injecoes(x,i,fu) for j=1,fu and 14 or 9 do if not viva(x,i) then return end;local g=alvo(x);G(x,"cai",{p=J.prende(j%3==1 and g.p+g.v*.3 or g.p+fa(R()*TAU)*rr(.8,3),.3),r=.62,m="g_agulha",T=.80});espera(.15) end;espera(.9) end
-- Trovão
function B.raios(x,i,fu) for _=1,fu and 3 or 2 do if not viva(x,i) then return end;local g=alvo(x);local a=R()*TAU;G(x,"cai",{p=g.p,r=.80,m="g_raio",T=.72});for k=1,2 do for s=0,3 do G(x,"cai",{p=J.prende(g.p+fa(a+s*PI/2)*k*1.35,.3),r=.66,m="g_raio",T=.72+k*.16}) end end;J.somm("aviso",-6,1.3);espera(1.35) end end
function B.varredura(x,i,fu) local s=pega{-1,1};local a=R()*TAU;for k=0,fu and 2 or 1 do G(x,"laser",{a0=a+k*TAU/(fu and 3 or 2),a1=a+k*TAU/(fu and 3 or 2)+s*2.7,D=2.5,T=.90,w=.20,c=cor("#ffe05a")}) end;espera(3.7) end
function B.trovoada(x,i,fu) for _=1,fu and 5 or 3 do if not viva(x,i) then return end;anelao(x,2,3.5,.50);espera(.95) end;espera(.7) end
-- Porta e Caixa
function B.portadas(x,i,fu) for j=1,fu and 4 or 3 do if not chega(x,i,2.1,4.4,.6) then return end;garra(x,j%2==0 and -1 or 1,2.8,2,j==1 and .70 or .56);espera(j==1 and .95 or .84) end end
function B.corredor(x,i,fu) local s=pega{-1,1};for _=1,fu and 3 or 2 do if not viva(x,i) then return end;G(x,"onda",{s=s,g=rr(-J.Z+1,J.Z-1),gw=1.05,v=3.7,T=1.05,m="g_porta"});s=-s;espera(1.9) end;espera(1.4) end
function B.maos(x,i,fu) for _=1,fu and 3 or 2 do if not viva(x,i) then return end;local g=alvo(x);local L={{g.p,0}};for j=0,6 do L[j+2]={J.prende(g.p+fa(j*TAU/7+R()*.3)*1.55,.3),.30} end;G(x,"estaca",{L=L,r=.58,m="g_mao",T=.75});espera(1.35) end end
function B.bote(x,i,fu) for _=1,fu and 4 or 3 do if not viva(x,i) then return end;local g=alvo(x);local q=J.prende(g.p+g.v*.25,x.r);J.pufm(x.p,x.c,22,5);x.som_=true;G(x,"mordida",{p=q,d=un(g.p-x.p+V(0,.01)),r=1.5,T=.68});J.somm("cura",-6,.5);espera(.62);x.som_=false;if not viva(x,i) then return end;x.p=q;x.sq=1.4;J.pufm(x.p,x.c,16,4);espera(.55) end end
function B.tesouros(x,i,fu) chove(x,i,fu and 9 or 6,{"g_osso","g_trouxa"},.22,.9,1.3);espera(.8) end
-- Dona Morte
function B.ceifa(x,i,fu) for j=1,fu and 4 or 3 do if not chega(x,i,2.2,4.6,.55) then return end;local l=j%2==0 and -1 or 1;garra(x,l,3.25,j==4 and 4 or 3,j==1 and .68 or .48);espera(j==1 and .92 or .72) end end
function B.foice_volta(x,i,fu) for j=1,fu and 3 or 2 do if not viva(x,i) then return end;local f=un(alvo(x).p-x.p);x.dir=f;G(x,"foice",{p=x.p,d=f,R=min(7.5,J.ate_parede(x.p,f)+.3),b=(j%2==0 and -1 or 1)*(fu and 1.7 or 1.1),D=1.55,T=j==1 and .70 or .45});espera(j==1 and 2.35 or 2.1) end end
function B.sumico(x,i,fu) for j=1,fu and 3 or 2 do if not viva(x,i) then return end;local g=alvo(x);J.pufm(x.p,x.c,26,5);J.somm("cura",-4,.45);x.som_=true;espera(.35);if not viva(x,i) then x.som_=false;return end;x.p=J.prende(g.p+fa(R()*TAU)*1.7,x.r);x.som_=false;J.pufm(x.p,x.c,20,4);garra(x,j%2==0 and -1 or 1,2.9,3,.52);espera(.95) end;if fu and viva(x,i) then anelao(x,2,3.6,.4);espera(.8) end end
-- ==================== monstros ====================
local M=J.MONS;local antes={};for k,f in M do antes[k]=f end
local function fim_mira(x,a,b) if x.t<=0 then x.st="";x.t=rr(a,b);return true end end
local function ang(f) return math.atan2(f.Y,f.X) end
function M.pepino(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,.7,1.1);return end;if l<2.1 and x.t<=.25 then x.st="mira";x.t=.80;x.dir=f;G(x,"lanca",{p=x.p,d=f,l=2.1,w=.32,T=.45}) else antes.pepino(x,d,g,w,l,f) end end
function M.papelao(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,.8,1.2);return end;x.dir=f;x.p+=f*1.55*d*(x.lento>0 and .5 or 1);if l<1.75 and x.t<=0 then x.st="mira";x.t=.92;G(x,"mordida",{p=x.p+f*min(l,1.15),d=f,r=.82,T=.50}) end end
function M.borrifador(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,1.5,2.1);return end;x.dir=f;x.p+=(l>3.9 and f or l<2.4 and -f or V(f.Y,-f.X)*sg(x.w.X))*1.5*d*(x.lento>0 and .5 or 1);if x.t<=0 and l<4.6 then x.st="mira";x.t=1.30;local s=pega{-1,1};local a=ang(f);G(x,"laser",{a0=a-.42*s,a1=a+.42*s,D=.62,T=.50,L=4.4,w=.20,m="g_jato",c=cor("#6ac8ff")}) end end
function M.cortador(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,.9,1.3);return end;x.dir=f;x.p+=(l>1.5 and f*2.3 or V(f.Y,-f.X)*sg(x.w.X))*d*(x.lento>0 and .5 or 1);if l<1.9 and x.t<=0 then x.st="mira";x.t=1.02;local s=pega{-1,1};G(x,"arco",{p=x.p,d=f,r=1.75,h=1,l=s,T=.38});local i=J.id;J.vai(function() espera(.42);if i==J.id and x.hp>0 and x.tonto<=0 then local q=un(J.perto(x.p).p-x.p);x.dir=q;G(x,"arco",{p=x.p,d=q,r=1.9,h=2,l=-s,T=.30}) end end) end end
function M.pantufa(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,1.1,1.6);return end;if l<1.45 and x.t<=0 then x.st="mira";x.t=.98;x.dir=f;G(x,"arco",{p=x.p,d=f,r=1.7,h=2,l=pega{-1,1},T=.55}) else antes.pantufa(x,d,g,w,l,f) end end
function M.despertador(x,d,g,w,l,f) x.dir=f;x.p+=f*.9*d*(x.lento>0 and .5 or 1);if x.t<=0 then x.t=rr(2.5,3.1);x.sq=1.5;J.somm("aviso",-6,.8);G(x,"anelao",{p=x.p,v=3.2,g=brechas(J.cap<5 and 3 or 2),gw=.55,R=4.2,T=.55}) end end
function M.meia(x,d,g,w,l,f) if x.st=="surge" and x.t<=0 then x.st="mira";x.t=.85;x.dir=f;G(x,"mordida",{p=x.p+f*min(l,1.6),d=f,r=.85,T=.42});return end;if x.st=="mira" then fim_mira(x,1.0,1.4);return end;if x.som_ and x.t<=0 then x.p=J.prende(g.p+fa(R()*TAU)*1.9,x.r);x.som_=false;x.t=.40;x.st="surge";J.pufm(x.p,x.c,14,3);return end;antes.meia(x,d,g,w,l,f) end
function M.espanador(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,1.9,2.6);return end;if x.t<=0 then J.pufm(x.p,x.c,16,4);if R()<.35 and #J.mon<10 then x.p=J.lugar(.6) or x.p;J.nasce("pulga",J.prende(x.p+f*.8,.4),.6);x.t=rr(1.6,2.2) else x.p=J.prende(g.p+fa(R()*TAU)*1.9,x.r);x.st="mira";x.t=1.9;G(x,"giro",{a0=R()*TAU,L=1.9,w=5.2*pega{-1,1},D=1.15,T=.55,c=cor("#b08aff")}) end;J.pufm(x.p,x.c,16,4);J.somm("cura",-9,.6);x.sq=1.4 else antes.espanador(x,d,g,w,l,f) end end
function M.escova(x,d,g,w,l,f) x.gt=max(0,(x.gt or 0)-d);if x.st=="mira" then if x.t<=0 then x.st="";x.gt=1.4 end else x.dir=f;x.p+=f*1.45*d*(x.lento>0 and .5 or 1);if x.gt<=0 and x.hp<(x.hv or x.mx)-.01 then x.st="mira";x.t=.95;local L={};for j=0,7 do L[j+1]={J.prende(x.p+fa(j*TAU/8)*1.05,.2),0} end;G(x,"estaca",{L=L,r=.46,m="g_espinho",T=.50,e=.6}) end end;x.hv=x.hp end
function M.pato(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,1.3,1.8);return end;x.dir=f;x.p+=(l>1.6 and un(f+V(f.Y,-f.X)*.4*sg(x.w.X)) or Z0)*1.9*d*(x.lento>0 and .5 or 1);if l<2.2 and x.t<=0 then x.st="mira";x.t=1.42;J.somm("miau",-10,2.4);J.falam(x.p,"QUAC!",x.c,.9);local i=J.id;J.vai(function() for j=1,3 do if i~=J.id or x.hp<=0 or x.tonto>0 then return end;local q=un(J.perto(x.p).p-x.p);x.dir=q;G(x,"lanca",{p=x.p,d=q,l=2.0,w=.28,T=j==1 and .42 or .24});espera(j==1 and .52 or .40) end end) end end
function M.espelho(x,d,g,w,l,f) if x.st=="mira" then fim_mira(x,1.2,1.7);return end;x.dir=f;x.p+=(l>2.6 and un(f*.25+V(f.Y,-f.X)*sg(x.w.X)) or -f)*1.35*d;if R()<d*.4 then x.w=V(-x.w.X,x.w.Y) end;if x.t<=0 and (g.at~=Z0 or g.gol>0) then x.st="mira";x.t=1.25;local a=ang(f);local s=pega{-1,1};G(x,"laser",{a0=a-.30*s,a1=a+.30*s,D=.55,T=.50,w=.15,c=cor("#c8f6ff")}) end end
function M.cone(x,d,g,w,l,f) x.dir=f;if x.t<=0 then local q=J.prende(g.p+g.v*.2,x.r);x.t=9;J.avisa(nil,{c=true,p=q,r=1.25},.95,function(a) if x.hp>0 then J.bate_zona(a,x.c,x.nm);J.somm("boom",-7,1.2);G(x,"anelao",{p=a.p,v=3.3,g=brechas(2),gw=.55,R=3.8,T=.08}) end end);J.salta(x,q,.95,3.6);J.somm("dash",-5,.6) else x.p+=f*.9*d end end
end
