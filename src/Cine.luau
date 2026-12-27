-- cine.gd traduzido: as cenas da história em 3D, dentro do jogo. Um relógio só, planos com duração; pular = ir para o fim.
return function(J)
local Da,D=J.Da,J.C.D;local U=J.u;local cor,lang=U.cor,U.lang;local S=J.C.S;local V=Vector2.new;local V3=Vector3.new;local Z=Vector3.zero;local CF=CFrame.new;local ANG=CFrame.Angles;local PI=math.pi;local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max;local W=Color3.new(1,1,1)
local cam=workspace.CurrentCamera;local LI=game:GetService("Lighting");local novo=J.cria;local im=J.im;local R=Random.new();local function rr(a,b) return R:NextNumber(a,b) end
local C={ativo=false};J.cine=C;local A,P,i,s,T,treme_,fim={},{},0,0,0,0,nil;J.cbr={}
local BI,MO=cor("#ffc890"),cor("#d8a0ff")
-- ---------- a tela: tarja, legenda, pálpebras, clarão, título
local gui=novo("ScreenGui",{Name="Cine",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=9,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},J.pg);local esc=novo("UIScale",{},gui);local r,LW,LA=1,1400,720
local function F(o) o.BorderSizePixel=0;return novo("Frame",o,gui) end;local PR=cor("#030008")
local fl=F{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#d9e6ff"),BackgroundTransparency=1,ZIndex=1};local pr=F{Size=UDim2.fromScale(1,1),BackgroundColor3=PR,BackgroundTransparency=1,ZIndex=3}
local pal={};for k=1,2 do local a=V(0,k==1 and 0 or 1);pal[k]={F{AnchorPoint=a,Position=UDim2.fromScale(0,k-1),BackgroundColor3=PR,ZIndex=2,Visible=false},novo("ImageLabel",{BackgroundTransparency=1,Image=im("fx_palpebra"),ImageRectOffset=V(0,k==1 and 0 or 256),ImageRectSize=V(1024,k==1 and 256 or -256),AnchorPoint=V(0,k==1 and 1 or 0),Position=UDim2.fromScale(0,.5),ZIndex=2,Visible=false},gui)} end
local b1=F{Size=UDim2.new(1,0,0,0),BackgroundColor3=Color3.new(),ZIndex=4};local b2=F{AnchorPoint=V(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.new(1,0,0,0),BackgroundColor3=Color3.new(),ZIndex=4}
local quem=J.letra(gui,{x=0,y=0,z=30,c=BI,zi=6});local dito=J.mao(gui,"",42,cor("#fff8e6"),{Size=UDim2.fromOffset(1300,56),ZIndex=6,TextXAlignment=Enum.TextXAlignment.Left})
local t1=J.letra(gui,{pos=UDim2.new(.5,0,.5,-104),anc=V(.5,0),w=1300,z=120,c=cor("#ffe08a"),b=cor("#1a0840"),al=1,zi=6});t1:set("Meowgeon");t1:alfa(1);local t2=J.letra(gui,{pos=UDim2.new(.5,0,.62,-46),anc=V(.5,0),w=1300,z=52,c=cor("#e8d8ff"),b=cor("#1a0840"),al=1,zi=6});t2:set("A Nona Vida");t2:alfa(1)
local pul=novo("ImageButton",{Name="PULA",AnchorPoint=V(1,0),Position=UDim2.new(1,-6,0,0),Size=UDim2.fromOffset(190,90),BackgroundTransparency=1,Image="",ZIndex=7,Visible=false},gui);local pulT=J.mao(pul,"pular",30,W,{Size=UDim2.fromOffset(150,90),ZIndex=7});for k=0,1 do for l=-1,1,2 do novo("Frame",{BackgroundColor3=W,BackgroundTransparency=.45,BorderSizePixel=0,AnchorPoint=V(.5,.5),Size=UDim2.fromOffset(11,3),Position=UDim2.fromOffset(128+k*13,45+l*3.4),Rotation=-l*42,ZIndex=7},pul) end end;pulT.TextTransparency=.45
local ff=F{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(),Visible=false,ZIndex=10};local f1=J.letra(ff,{pos=UDim2.new(.5,0,.46,-130),anc=V(.5,0),w=1200,z=150,c=cor("#ffe6b0"),al=1,zi=11});f1:set("Fim");local f2=J.mao(ff,"Você saiu.",42,cor("#c8d8e8"),{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.55,-10),Size=UDim2.fromOffset(700,56),ZIndex=11});local f3=J.letra(ff,{pos=UDim2.new(.5,0,.80,-60),anc=V(.5,0),w=700,z=64,c=cor("#ffb870"),al=1,zi=11});f3:set("Voltar")
local fb=novo("TextButton",{Name="VOLTA",AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.78),Size=UDim2.fromScale(.4,.2),BackgroundTransparency=1,Text="",ZIndex=12},ff)
local te={barra=0,preto=0,flash=0,palp=1,txt="",quem="",tq=0,tit=0,ult=0,n={}};C.te=te
local MT=D.livro.mao;local function larg(t,z) local w=0;for _,c in utf8.codes(t) do local m=MT.l[utf8.char(c)];w+=m and m[4] or MT.z*.24 end;return w*z/MT.z end
local function mede() local v=cam.ViewportSize;r=max(.2,min(v.X/1400,v.Y/720));esc.Scale=r;LW=v.X/r;LA=v.Y/r end;mede();cam:GetPropertyChangedSignal("ViewportSize"):Connect(mede)
local function cala() te.txt="";te.quem="" end
local function fala(q,t,c)
	te.quem=q;te.txt=t;te.tq=0;te.ult=0;local h=LA*.125;local z=42*.92;local wt=larg(t,z);quem:set(q~="" and q..":" or "");quem:cor(c);local wq=q~="" and quem.larg+20 or 0;local x=(LW-wt-wq)/2
	quem.f.Position=UDim2.fromOffset(x,LA-h/2-18);dito.Position=UDim2.fromOffset(x+wq,LA-h/2-29);dito.Text=t;te.n={};local n=0;for _,k in utf8.codes(t) do if k~=32 then n+=1 end;table.insert(te.n,n) end;te.v=-1
end
local vz=nil
local function pinta_tela()
	local h=LA*.125*te.barra;b1.Size=UDim2.new(1,0,0,h);b2.Size=UDim2.new(1,0,0,h);pr.BackgroundTransparency=1-math.clamp(te.preto,0,1);fl.BackgroundTransparency=1-math.clamp(te.flash,0,1)
	if vz~=te.palp then vz=te.palp;local on=te.palp<1;local y=te.palp*.62;for k=1,2 do for _,q in pal[k] do q.Visible=on end;pal[k][1].Size=UDim2.new(1,0,max(0,.5-y),1);pal[k][2].Size=UDim2.new(1,0,y,0) end end
	local on=te.txt~="";quem.f.Visible=on;dito.Visible=on;if on then local n=te.n[min(#te.n,math.floor(te.tq*24))] or 0;if n~=te.v then te.v=n;for k,g in dito.r.g do g.Visible=k<=n and k<=(te.n[#te.n] or 0) end end;quem:alfa(1-math.clamp(te.tq*5,0,1)) end
	t1:alfa(1-math.clamp(te.tit,0,1));t2:alfa(1-math.clamp(te.tit-1,0,1));pul.Visible=te.barra>.9 and C.ativo
end
-- ---------- luz e cor da cena
local L0;local foc=LI:FindFirstChild("Foco") or novo("DepthOfFieldEffect",{Name="Foco",Enabled=false},LI);local FO={0,1,0};local mono,onda=0,0;local cc=LI:FindFirstChild("Cor")
local function guarda_luz() if not L0 then L0={a=LI.Ambient,o=LI.OutdoorAmbient,b=LI.Brightness,s=cc and cc.Saturation or 0} end end
local function luz_normal() if L0 then if J.lb then LI.Ambient=J.lb.a;LI.OutdoorAmbient=J.lb.a;LI.Brightness=J.lb.b end;if cc then cc.Saturation=L0.s end end;mono=0;onda=0 end
local function noite(k) local p=Color3.new();local f=1-math.clamp(.42+.56*k,0,1);LI.Ambient=J.lb.a:Lerp(p,f*.8);LI.OutdoorAmbient=LI.Ambient;LI.Brightness=J.lb.b*(1-f*.9);for _,q in J.lumi do q[1].ImageTransparency=1-(1-q[2])*(1-f)*(1-f) end end
local function foco(y,l,f) FO={y,l,f} end
local function mono_(v) mono=v;if cc then cc.Saturation=(1+L0.s)*(1-v)-1 end end
-- ---------- ferramentas de direção
local function cl(u) return math.clamp(u,0,1) end
local function sv(u) return u*u*u*(u*(u*6-15)+10) end -- arranca e para devagar
local alvo=8
local function olha(a,b,fov,rolo) alvo=(a-b).Magnitude;cam.CFrame=CFrame.lookAt(a*S,b*S)*ANG(0,0,rolo or 0);cam.FieldOfView=fov+onda*1.2*sin(T*2.4) end
local function viaja(u,a0,a1,b0,b1,f0,f1) local k=sv(u);olha(a0:Lerp(a1,k),b0:Lerp(b1,k),f0+(f1-f0)*k) end
function C.perto(p,x,y,z,yb,fov) olha(V3(p.X+x,y,p.Y+z),V3(p.X,yb,p.Y),fov) end
local function ator(k,p,ang,e)
	local mt=k=="morte";local b=J.gato(mt and "sombra" or k,e or 1,(k==J.sv.gato) and J.sv.roupa[k] or nil);if mt then J.veste_morte(b,true) elseif b.q.arma then b.q.arma[1]:Destroy();b.q.arma=nil end;local f={b=b,p=p,ang=ang,rx=0,rz=0,vis=true,mexeu=true};function f:some() b:some() end
	if J.leve<1 then local t=b.m:FindFirstChild("torso");if t then novo("PointLight",{Color=cor("#ffe6c8"),Brightness=.6,Range=2.6*S*(e or 1),Shadows=false},t) end end;return f
end
local function velho(p,ang,ida,e) local f=ator("bigode",p,ang,e or 1.12);J.envelhece(f.b,ida);return f end
local function vive(f,d,vel,K,E,Dt,Tr)
	f.mexeu=true;local v=V(sin(f.ang),cos(f.ang))*(vel or 0);local rot=f.ang;local base=CF(f.p*S)*ANG(0,rot,0)*ANG(f.rx,0,0)*ANG(0,0,f.rz)*ANG(0,-rot,0)
	f.b:passo(d,f.vis and V(f.p.X,f.p.Z) or V(0,-900),f.ang,{v=v,base=f.vis and base or nil,K=K or Z,E=E,D=Dt,T=Tr,quieto=true})
end
local function anda(f,a,b,u,d,K)
	local q=a:Lerp(b,cl(u));local v=(q-f.p).Magnitude/max(d,.001);if v>.05 and v<9 then f.ang=lang(f.ang,math.atan2(b.X-a.X,b.Z-a.Z),min(1,d*9)) end;f.p=q;vive(f,d,math.clamp(v,0,4),K)
end
local function falando(f,d,K) -- fala com o corpo: abre as mãos, inclina, acena com a cabeça no ritmo da frase
	local m=(te.txt~="" and te.tq*24<#te.n) and 1 or 0;f.m=(f.m or 0)+(m-(f.m or 0))*min(1,d*7);m=f.m;local z,w=sin(T*4.1),sin(T*2.3+1);local g1=max(0,sin(T*1.15));vive(f,d,0,K+V3(.07*sin(T*2.6)*m,.07*sin(T*8.2)*m,.07*w*m),V3(-.16-(.75+.25*z)*g1*m,0,-.62-.22*g1*m),V3(-.42-.70*m-.22*z*m,0,.45+.18*w*m)) end
local function some(k) if A[k] then if A[k].some then A[k]:some() end end;A[k]=nil end
local function em(t,d,q) return t>=q and t-d<q end
local feix={};local function limpa_feixe() for _,g in feix do if g.Parent and g.Parent.Parent then g.Parent.Parent:Destroy() end end;table.clear(feix) end
local function palco(c,o,dirs) table.clear(J.cbr);limpa_feixe();J.sl={};local q=J.gera(7,c,"cena",dirs or {});q.rr=0;q.O={};for k,v in o do q[k]=v end;J.monta(q);J.X=q.X;J.Z=q.Z;if c~=5 then for l=-1,1 do local g=J.placa3(V(1.5,7),CF((V3(l*2.6+rr(-.5,.5),2.7,-q.Z+rr(-.9,-.2)))*S)*ANG(-.12,0,-.34+l*.10),"fx_feixe",cor(q.A.lz):Lerp(W,.2));g.ImageTransparency=.80;table.insert(feix,g) end end end
local function brilho(p,c,z) local q={p,c,z};table.insert(J.cbr,q);return q end
local function olhos(p,c) return {brilho(p-V3(.11,0,0),c,0),brilho(p+V3(.11,0,0),c,0)} end
local function chove(l) J.chuva.Enabled=l end
local function raio() te.flash=.65;treme_=1;J.som("trovao",1,rr(.9,1.05)) end
local function gotas(p,c) for _=1,3 do J.puf(p,c,26,rr(4,7),.7) end end
local function poca(p,z) local g,q=J.placa3(V(z*1.4,z*.8)*2,CF((p+V3(0,.045,0))*S)*ANG(-PI/2,0,0),"fx_poca",cor("#1c4aa8"));return {some=function() q:Destroy() end} end
local function eu() return J.sv.gato end
local IDA={.05,.08,.16,.28,.38,.50,.64,.76,.86};local function idade(n) return IDA[math.clamp(n,0,8)+1] end
local function o_(k,x,z,a,e) return {k,V(x,z),a,e} end
-- ---------- cenários de filme
local function rua(ch,dia) if ch==nil then ch=true end;local A5=Da.TEMA[5];if dia then A5=table.clone(A5);A5.fog="#ffb890" end
	palco(5,{A=A5,dia=dia,X=7,Z=3.4,M={o_("o_candelabro",-2.7,-1.9,0,1.7),o_("o_casinha",-5.2,-3.6,.2,1.7),o_("o_casinha",4.6,-4,-.2,1.9),o_("o_chamine",1.4,-4.8,0,1.5),o_("o_arbusto",-.4,-4.1,0,1.2),o_("o_caixote",3.2,-2,.3,1.1),o_("o_caixote",4,-1.5,-.2,.9),o_("o_candelabro",6.3,-.8,0,1.7),o_("o_candelabro",-6.6,.6,0,1.6)}});noite(ch and .34 or dia and 1.06 or .7);chove(ch) end
local function corredor() local M={};local K={"o_estante","o_relogio","o_portal","o_guarda","o_candelabro","o_portal","o_estatua","o_estante","o_portal","o_relogio"};for k=0,6 do for l=-1,1,2 do table.insert(M,o_(K[(k*2+(l<0 and 0 or 5))%#K+1],l*2.7,1.8-k*2.4,-l*PI*.5,1.15)) end end;luz_normal();palco(7,{X=4.6,Z=13,M=M}) end
local function lojinha(c) luz_normal();palco(c or 2,{X=5,Z=2.6,M={o_("o_estante",-2.9,-3.3,0,1.2),o_("o_estante",3,-3.3,0,1.2),o_("o_livros",-1.5,-2.8,.3,.9),o_("o_candelabro",1.7,-1.9,0,1.05),o_("o_pocoes",.3,-3.4,0,1.05),o_("o_portal",-4.6,0,PI*.5,1.1),o_("o_abajur",4.4,-1.2,0,1.1)}}) end
-- ---------- abertura
function C.abertura()
	local g=eu();return {
	{d=5.6,ini=function() rua();A.f=ator(g,V3(1,0,-.5),.5,.62);foco(.6,.2,.9) end,q=function(u,t,d) -- a rua
		te.preto=max(0,1-t*.6);viaja(u,V3(-3.6,1.7,7.8),V3(-.5,1,4.6),V3(-.4,1.7,-2.5),V3(.8,.75,-1),40,34);vive(A.f,d,0,V3(.15*sin(t),.25,0),V3(-.9,0,.35),V3(-.9,0,-.35),V3(.12+.02*sin(T*40),0,0));if em(t,d,3.4) then raio() end end},
	{d=4.6,ini=function() foco(.52,.26,1) end,q=function(u,t,d) -- o filhote
		viaja(u,V3(1.75,.62,1.5),V3(1.45,.60,1.05),V3(1,.60,-.5),V3(1,.62,-.5),32,29);local x=t>2.4 and 1 or 0;if em(t,d,2.4) then raio();J.som("miau",-6,1.9) end
		vive(A.f,d,0,V3(.35-.85*sv(cl((t-1)*1.1))+x*.35,.10-.2*x,.05),V3(-.95,0,.35),V3(-.95,0,-.35),V3(.12+.018*sin(T*46),0,0)) end},
	{d=4.2,ini=function() A.ag=poca(V3(1,0,.75),1.15);foco(.55,.3,.8) end,q=function(u,t,d) -- escorrega
		olha(V3(-.8,1.05,3.3),V3(1,.35,.2),38);local k=cl(t/.8);local w=cl((t-.8)/.4);A.f.p=V3(1,-1.5*w*w,-.5+1.1*k+.2*w);A.f.rx=.9*w;A.f.ang=.1;A.f.rz=.35*w;A.f.vis=w<1;vive(A.f,d,3*(1-w),Z,V3(-1.6*k,0,-.8),V3(-1.6*k,0,.8))
		if em(t,d,.8) then J.som("miau",0,2.1) end;if em(t,d,1.1) then J.som("splash",3);treme_=1;gotas(V(1,.8),cor("#a8c8ff")) end;if em(t,d,1.4) then te.preto=1 end
		if em(t,d,2.1) then fala("???","FILHOTE!",BI) end;if em(t,d,2.75) then J.som("splash",-9,.7) end;if t>=3.6 then cala() end end},
	{d=4.6,ini=function() some("f");some("ag");corredor();chove(false);te.palp=0;te.preto=0;J.som("gota",-4);foco(.5,.2,1) end,q=function(u,t,d) -- abre os olhos
		local a={0,0,.22,.05,.6,.35,1.1,1.6};local x=min(6.99,t*1.7);local j=math.floor(x);te.palp=a[j+1]+(a[min(7,j+1)+1]-a[j+1])*sv(x-j);local k=sv(cl((t-.8)/3));foco(.5,.10+.4*k,1-.7*k);onda=1-k;olha(V3(0,.28+.5*k,3.6),V3(.5*(1-k),1.9-.75*k,-6),58,.7*(1-k));if em(t,d,2.5) then J.som("gota",-8,.8) end end},
	{d=5.6,ini=function() te.palp=1;onda=0;A.f=ator(g,V3(0,0,.8),PI,.62);foco(.62,.22,.8) end,q=function(u,t,d) -- não acaba
		viaja(u,V3(.35,.75,2.6),V3(0,2.5,7),V3(0,.6,-2),V3(0,1.2,-7),44,52);A.f.ang=PI+.35*sin(t*1.3);vive(A.f,d,0,V3(.4*sin(t*1.5),.12,0)) end},
	{d=3.8,ini=function() A.o=olhos(V3(1.05,1.25,-2.6),cor("#ffe04a"));foco(.5,.2,1) end,q=function(u,t,d) -- atrás de você
		viaja(u,V3(.75,.80,2.75),V3(.62,.78,2.45),V3(.1,.62,.8),V3(0,.66,.7),36,33);local ol=cl((t-.6)*2)*(abs(t-1.5)<.06 and 0 or 1);for _,q in A.o do q[3]=.13*ol end
		local v=sv(cl((t-2)*6));A.f.ang=.25-2.85*v;A.f.p=V3(0,.16*sin(PI*cl((t-2)*4)),.8);vive(A.f,d,0,V3(.1*sin(t),0,0));if em(t,d,1.85) then J.som("aviso",-2,.55);treme_=.5 end end},
	{d=5.6,ini=function() some("f");A.o=nil;lojinha();A.b=velho(V3(.2,0,-1),PI,idade(1));A.f=ator(g,V3(-2.6,0,.7),1.4,.62);te.preto=1;foco(.52,.22,.8) end,q=function(u,t,d) -- a lojinha
		te.preto=max(0,1-t*1.6);viaja(u,V3(-2.3,1.45,4.4),V3(-1.2,1.3,3.5),V3(0,.95,-.6),V3(.1,.95,-.6),38,34);A.b.ang=PI+(-.35-PI)*sv(cl((t-1.5)*1.4));falando(A.b,d,V3(-.2,-.14,0));anda(A.f,V3(-2.6,0,.7),V3(-.95,0,.35),t/1.4,d,V3(0,t>1.4 and .28 or 0,0));if t>1.4 then A.f.ang=lang(A.f.ang,2.5,min(1,d*6)) end
		if em(t,d,2.5) then fala("Seu Bigode","Perdido, né? Todo mundo chega aqui assim.",BI) end end},
	{d=3.4,ini=function() A.f.vis=false;foco(.45,.25,1) end,q=function(u,t,d) viaja(u,V3(-.75,1.55,1.35),V3(-.62,1.52,1.1),V3(.2,1.36,-1),V3(.2,1.36,-1),34,31);A.b.ang=-.45;falando(A.b,d,V3(0,-.05,.03));if em(t,d,.02) then fala("Seu Bigode","A saída é pra baixo.",BI) end end},
	{d=2.6,ini=function() A.b.vis=false;A.f.vis=true;cala();J.som("miau",-9,1.75);A.f.p=V3(-.95,0,.35);A.f.ang=2.4 end,q=function(u,t,d) viaja(u,V3(.55,1.15,-.75),V3(.42,1.1,-.62),V3(-.95,.68,.35),V3(-.95,.68,.35),32,29);vive(A.f,d,0,V3(0,.22,.26*sv(cl((t-.6)*2.2)))) end},
	{d=6.2,ini=function() A.b.vis=true;A.f.vis=false;foco(.45,.25,1) end,q=function(u,t,d) -- a frase
		viaja(u,V3(-.62,1.50,1.2),V3(-.45,1.46,.72),V3(.2,1.36,-1),V3(.2,1.33,-1),32,29);A.b.ang=-.45;local k=sv(cl((t-4.5)*.9));falando(A.b,d,V3(.25*k,-.05-.2*k,0));if em(t,d,.02) then fala("Seu Bigode","Vai na frente.",BI) end;if em(t,d,2.7) then fala("Seu Bigode","Que eu já vou.",BI) end;if t>=5.4 then cala() end end},
	{d=3.4,ini=function() A.f.vis=true;foco(.55,.25,.8) end,q=function(u,t,d) viaja(u,V3(1.1,1.1,3.3),V3(-.2,1,3),V3(-1.4,.65,.3),V3(-3,.7,.1),38,35);anda(A.f,V3(-.95,0,.35),V3(-3.6,0,.05),t/2.2,d);if t>2.3 then A.f.ang=lang(A.f.ang,1.2,min(1,d*7)) end;A.b.ang=-.9;vive(A.b,d) end},
	{d=2.8,ini=function() A.b.vis=false;J.som("cai",-10,.5);foco(.5,.3,.7) end,q=function(u,t,d) viaja(u,V3(-3.9,1.05,1.3),V3(-3.7,1.05,1.1),V3(.3,.95,-1.2),V3(.4,1,-1.2),40,35);vive(A.f,d,0,V3(.1,.1,0)) end}, -- ninguém
	{d=5.6,ini=function() foco(.5,.3,.6) end,q=function(u,t,d) -- título
		viaja(cl(t/2.4),V3(-1.8,1.1,1.1),V3(-3.7,1.1,.3),V3(-4.4,1,.1),V3(-4.6,1.02,0),40,34);A.f.vis=t<1;anda(A.f,V3(-3.6,0,.05),V3(-4.9,0,0),t,d);if em(t,d,1) then J.som("dash",-6,.5) end;te.preto=cl((t-1.5)*1.3)*.96;te.tit=t<4.8 and math.clamp((t-1.7)*1.4,0,2) or max(0,(5.55-t)*2.7) end}}
end
-- ---------- encontros entre capítulos
local FALAS={
	[2]={{"Demorou, hein?",2.6},{"Repara nos monstros. Você conhece todos.",4.2},{"São os seus medos de filhote.",3.8}},
	[3]={{"Se você cair aqui embaixo, você volta.",4},{"Alguém paga a conta. Não se preocupe com isso.",4.6}},
	[4]={{"Não olha pra ela.",3},{"Ela só olha de volta pra quem tá acabando.",4.6}},
	[5]={{"Você já viu essa rua.",3.6},{"Naquela noite chovia igualzinho.",4}},
	[6]={{"O filhote da rua era você.",3.8},{"E você não saiu da água.",4.4}},
	[7]={{"Eu pulei atrás de você.",3.6},{"Cada andar custou uma vida minha.",4},{"Já foram sete.",3.4}},
	[8]={{"Sobrou uma.",3},{"E a saída só deixa passar um.",4.2}}}
local function coleira() -- anel vermelho com guizo dourado
	local m=novo("Folder",{Name="Coleira"},workspace);local L={};for k=0,43 do local a=k*PI/22;table.insert(L,{J.parte(V3(.055,.055,.055)*S,CF(),cor("#d8343c"),m,Enum.Material.SmoothPlastic,Enum.PartType.Ball),V3(cos(a)*.175,sin(a)*.175,0)}) end;table.insert(L,{J.parte(V3(.13,.13,.13)*S,CF(),cor("#ffc53a"),m,Enum.Material.SmoothPlastic,Enum.PartType.Ball),V3(0,-.24,0)})
	local q={};function q:poe(p,a) for _,x in L do x[1].CFrame=CF(p*S)*ANG(0,a,0)*CF(x[2]*S) end end;function q:some() m:Destroy() end;return q
end
function C.capitulo(n)
	local g=eu();local id=idade(n);local L={}
	if n==2 then table.insert(L,{d=6.4,ini=function() luz_normal();palco(1,{X=6,Z=3});A.f=ator(g,V3(-2.4,0,.6),1.5,.8);A.c=coleira();foco(.55,.24,.8);brilho(V3(.45,.2,.45),cor("#ffd070"),.10) end,q=function(u,t,d) -- a coleira
		te.preto=max(0,1-t*1.4);A.c:poe(V3(.45,.34,.6),T*1.4)
		if t<3 then viaja(cl(t/3),V3(-1.4,1.2,4),V3(-.2,.95,3.3),V3(-1.2,.7,.4),V3(.1,.6,.4),38,34);anda(A.f,V3(-2.4,0,.6),V3(-.35,0,.6),t/2.4,d) else viaja(cl((t-3)/3.4),V3(1.5,.95,2.7),V3(1.25,.85,2.3),V3(0,.68,.6),V3(.1,.60,.6),34,31);vive(A.f,d,0,V3(.2,-.3,0),V3(-1.1,0,-.3),V3(-1.1,0,.3),V3(.25,0,0)) end
		if em(t,d,3.2) then fala("","Uma coleira velha. Com o seu nome.",BI);J.som("poder",-6,.6) end;if t>6.1 then cala() end end}) end
	if n==5 then table.insert(L,{d=5.2,ini=function() rua();A.x=ator(g,V3(1,0,-.5),.4,.62);A.f=ator(g,V3(-2.3,0,1.3),1.2,.8);mono_(.55);foco(.55,.25,.9) end,q=function(u,t,d) -- a mesma rua
		te.preto=max(0,1-t*1.4);viaja(u,V3(-3.6,1.35,3.4),V3(-3.1,1.2,2.9),V3(.2,.7,-.4),V3(.6,.6,-.3),38,30);vive(A.f,d,0,V3(.15,.05,0));local w=cl((t-2.6)/.5);A.x.p=V3(1,-1.6*w*w,-.5+.9*w);A.x.rx=.9*w;A.x.vis=w<1;vive(A.x,d,0,V3(.3*sin(t),.1,0))
		if em(t,d,2.6) then raio();J.som("miau",-4,2) end;if em(t,d,3) then J.som("splash",1);gotas(V(1,.4),cor("#a8c8ff")) end;if em(t,d,3.7) then J.som("aviso",-6,.4) end end}) end
	if n==6 then table.insert(L,{d=5.4,ini=function() luz_normal();palco(6,{X=5,Z=2.8,M={o_("o_espelho",.2,-2,0,1.5),o_("o_guarda",-2.6,-3.4,0,1.2),o_("o_bauzao",2.6,-3.2,-.2,1.2),o_("o_caixote",3.7,-1.6,.3,1),o_("o_abajur",-3.8,-1.5,0,1.1)}});A.f=ator(g,V3(-1.6,0,.9),PI,.8);foco(.52,.25,.9) end,q=function(u,t,d) -- o espelho
		te.preto=max(0,1-t*1.4);viaja(u,V3(1.5,1.4,3.3),V3(.75,1.15,1.9),V3(-.2,.9,-1),V3(.15,1,-1.8),38,31);anda(A.f,V3(-1.6,0,.9),V3(0,0,-.5),t/2.4,d,V3(0,.12,0));onda=.9*sv(cl((t-2.8)*.8));if t>2.8 and R:NextNumber()<d*9 then J.puf(V(rr(-.3,.6),-1.7),cor("#8ab8ff"),2,.6,.6) end
		if em(t,d,3) then J.som("gota",0);fala("","No espelho, você está molhado.",BI) end;if t>5.1 then cala() end end}) end
	if n==7 then table.insert(L,{d=5.6,ini=function() luz_normal();palco(7,{X=6,Z=3,rr=3.1});A.f=ator(g,V3(0,0,2.6),PI,.8);foco(.5,.25,.6) end,q=function(u,t,d) -- oito portas
		te.preto=max(0,1-t*1.2);viaja(u,V3(0,1.1,4.6),V3(0,3.4,7.4),V3(0,1.3,-2),V3(0,1,-3),40,50);anda(A.f,V3(0,0,2.6),V3(0,0,1),t/2.6,d,V3(.3*sin(t*1.4),.1,0));if em(t,d,2.6) then fala("","Oito portas. Sete apagadas.",MO);J.som("cai",-4,.4) end;if t>5.3 then cala() end end}) end
	table.insert(L,{d=2.9,ini=function() some("f");some("c");some("x");cala();luz_normal();palco(n,{X=5.4,Z=2.9});chove(n==5);noite(n==5 and .55 or 1);A.b=velho(V3(.9,0,-.7),-.5,id);A.f=ator(g,V3(-3.2,0,.7),1.5,.8);foco(.55,.24,.8) end,q=function(u,t,d) -- ele já está lá
		te.preto=max(0,1-t*1.6);viaja(u,V3(-2.6,1.7,4.6),V3(-1.5,1.45,3.8),V3(-.4,.9,-.2),V3(.2,.9,-.4),40,35);anda(A.f,V3(-3.2,0,.7),V3(-.75,0,.45),t/2.1,d);vive(A.b,d,0,V3(-.2,-.08,0));if n>=6 and em(t,d,1.8) then J.som("voz2",-4,.6) end end})
	if n==4 then table.insert(L,{d=2.8,ini=function() A.m=ator("morte",V3(3.4,1.5,-3),-.4,.95);J.som("aviso",-4,.4);foco(.5,.2,1) end,q=function(u,_,d) viaja(u,V3(1.9,2.2,.6),V3(2.2,2.3,-.4),V3(3.4,2.65,-3),V3(3.4,2.75,-3),34,28);vive(A.m,d,0,V3(-.25,-.12,0),V3(-.5,0,.1),V3(-.5,0,-.1)) end}) end -- quem observa
	for k,f in FALAS[n] do local q=k-1
		table.insert(L,{d=f[2],ini=function() A.f.p=V3(-.75,0,.45);A.f.ang=2.2;A.f.vis=q%2==1;some("m");foco(.47,.25,1);fala("Seu Bigode",f[1],BI) end,q=function(u,t,d)
			if q%2==0 then viaja(u,V3(-.35,1.60,1.7),V3(-.15,1.56,1.35),V3(.9,1.36,-.7),V3(.9,1.36,-.7),33,30) else viaja(u,V3(2.5,1.65,1.3),V3(2.3,1.55,1.1),V3(.3,1.1,-.3),V3(.4,1.12,-.3),34,31) end
			A.b.ang=-.62;falando(A.b,d,V3(0,n<7 and -.10 or -.2,.02));vive(A.f,d,0,V3(0,.22,.12*sin(t)));if n>=5 and q==0 and em(t,d,.1) then J.som("voz1",-6,.5) end end}) end
	table.insert(L,{d=4.6,ini=function() A.f.vis=true;foco(.5,.24,.9);fala("Seu Bigode","Vai na frente, que eu já vou.",BI) end,q=function(u,t,d)
		viaja(u,V3(1.7,1.5,3.7),V3(1.2,1.4,4.1),V3(.1,1,-.2),V3(-1.3,.9,.1),36,41);A.b.ang=-.9;falando(A.b,d,V3(0,-.08,0));if t>1.9 then anda(A.f,V3(-.75,0,.45),V3(-4.6,0,1.2),(t-1.9)/2.4,d) else vive(A.f,d,0,V3(0,.2,0)) end;if t>4 then cala() end;te.preto=cl((t-3.9)*1.8) end})
	return L
end
-- ---------- falso fim, volta e final
local function degrau() luz_normal();palco(8,{X=6,Z=3.2,rr=2.7,M={o_("o_portal",0,-3.4,0,1.9),o_("o_estatua",-3,-3.2,.2,1.3),o_("o_estatua",3,-3.2,-.2,1.3),o_("o_candelabro",-1.7,-3,0,1.2),o_("o_candelabro",1.7,-3,0,1.2),o_("o_nuvem",-5,-1,0,1.3),o_("o_nuvem",5,-1.2,0,1.4)}});brilho(V3(0,1.7,-3),cor("#fff0c8"),.9) end
function C.falso_fim()
	local g=eu();return {
	{d=5,ini=function() degrau();A.b=velho(V3(1.1,0,-.6),-.5,idade(8));A.f=ator(g,V3(-.6,0,1.4),PI,.8);foco(.5,.3,.6) end,q=function(u,t,d) te.preto=max(0,1-t);viaja(u,V3(0,2.6,7.6),V3(0,1.5,5.2),V3(0,1.6,-3),V3(0,1.4,-3),46,40);vive(A.f,d,0,V3(0,.2,0));vive(A.b,d,0,V3(-.2,-.1,0)) end},
	{d=3.6,ini=function() fala("Seu Bigode","Olha só. Chegamos.",BI);foco(.47,.25,1);A.f.vis=false;vive(A.f,0) end,q=function(u,_,d) viaja(u,V3(-.1,1.6,1.9),V3(.1,1.55,1.5),V3(1.1,1.36,-.6),V3(1.1,1.36,-.6),33,30);A.b.ang=-.6;falando(A.b,d,V3(0,-.18,0)) end},
	{d=6.6,ini=function() fala("Seu Bigode","Vai na frente.",BI) end,q=function(u,t,d) viaja(u,V3(.1,1.55,1.5),V3(.35,1.52,1),V3(1.1,1.36,-.6),V3(1.1,1.33,-.6),31,27);falando(A.b,d,V3(0,-.16,0));if em(t,d,3.2) then fala("Seu Bigode","Que eu já vou.",BI) end;if t>5.9 then cala() end end},
	{d=5.6,ini=function() A.f.vis=true;foco(.5,.3,.7) end,q=function(u,t,d) -- até a porta
		viaja(u,V3(.9,1.2,3.6),V3(.3,1.2,1.4),V3(-.2,.8,0),V3(0,1.1,-3),38,34);anda(A.f,V3(-.6,0,1.4),V3(0,0,-2.4),t/3.6,d);A.b.ang=PI-.35;vive(A.b,d,0,V3(0,.05,0));if t>3.8 then A.f.ang=lang(A.f.ang,.35,min(1,d*5)) end end},
	{d=4.6,ini=function() foco(.5,.25,1) end,q=function(u,t,d) -- olha para trás
		viaja(u,V3(.35,1,-.75),V3(.25,.98,-.95),V3(0,.88,-2.4),V3(0,.88,-2.4),34,30);A.f.ang=.2;vive(A.f,d,0,V3(.25*sin(t*.8),.12,0));te.flash=cl((t-3)*.8)*.98;if em(t,d,3.2) then J.som("cura",-3,.5) end end},
	{d=4,ini=function() some("f");foco(.5,.25,1) end,q=function(u,t,d) -- ele fica
		viaja(u,V3(-.6,1.5,2.8),V3(-1.2,1.7,4.4),V3(1.1,1,-.6),V3(.9,.9,-.8),36,40);A.b.ang=PI-.2;local k=sv(cl(t*.5));vive(A.b,d,0,V3(0,-.3*k,0),nil,nil,V3(.22*k,0,0));te.preto=cl((t-1.6)*.6);if em(t,d,1.2) then J.som("boom",-2,.45) end end}}
end
function C.volta()
	local g=eu();local ZN={"pepino","pulga","robozinho","pantufa","meia","espanador"};return {
	{d=5.6,ini=function() rua(false);A.f=ator(g,V3(.9,0,-.3),.3,.72);foco(.55,.24,.8) end,q=function(u,t,d) -- a rua, de manhã, sozinho
		te.preto=max(0,1-t*.8);viaja(u,V3(-2.4,1.4,5.6),V3(-.2,1,3.2),V3(.4,.9,-1),V3(.8,.7,-.4),40,33);vive(A.f,d,0,V3(.45*sin(t*1.1),.05,0));if em(t,d,2.6) then fala("","Ele disse que já vinha.",BI) end end},
	{d=4.6,ini=function() cala();A.ag=poca(V3(1.2,0,1.1),1.1);foco(.5,.3,.8) end,q=function(u,t,d) -- pula, de propósito
		viaja(u,V3(-1.2,1.1,3.7),V3(-.6,.9,3.2),V3(1,.5,.4),V3(1.1,.4,.7),38,34)
		if t<2.2 then A.f.ang=lang(A.f.ang,.25,min(1,d*4));vive(A.f,d,0,V3(0,-.32,0)) else local w=cl((t-2.2)/.62);A.f.p=V3(.9+.3*w,1.1*sin(w*PI*.75)-w*w,-.3+1.4*w);A.f.rx=1.1*w;A.f.vis=w<1;vive(A.f,d,0,Z,V3(-2.6,0,-.3),V3(-2.6,0,.3)) end
		if em(t,d,2.2) then J.som("dash",0,.8) end;if em(t,d,2.8) then J.som("splash",3);treme_=.8;gotas(V(1.2,1.1),cor("#a8c8ff")) end;te.preto=cl((t-3.4)*1.2) end},
	{d=7,ini=function() some("f");some("ag");luz_normal();palco(7,{X=6,Z=3.4,rr=3.1,M={o_("o_portal",0,-4,0,1.7),o_("o_candelabro",-2,-3.6,0,1.2),o_("o_candelabro",2,-3.6,0,1.2)}});A.f=ator(g,V3(0,0,5),PI,.8);for k,n in ZN do A["z"..k]=J.boneco("mon",n,.9) end;foco(.55,.28,.7) end,q=function(u,t,d) -- os monstros abrem caminho
		te.preto=max(0,1-t*1.2);viaja(u,V3(1.4,1.5,7.6),V3(0,1.7,4.8),V3(0,.7,2),V3(0,.9,-2),42,40);anda(A.f,V3(0,0,5),V3(0,0,-.6),t/6.6,d,V3(.3*sin(t*1.2),0,0))
		for k=0,5 do local b=A["z"..(k+1)];if b then local q=sv(cl(t*1.1-1.2-(k//2)*.9));local l=k%2==0 and -1 or 1;b:pose(V(l*1.25*(1.05+.35*q),2.6-(k//2)*1.8),0,-l*PI*.5,V3(.42*q,0,0)) end end
		if em(t,d,2.4) then fala("","Os monstros reconhecem você.",BI) end;if t>6.4 then cala() end end},
	{d=4.8,ini=function() for k=1,6 do some("z"..k) end;A.m=ator("morte",V3(0,0,-2.6),0,1.5);A.f.p=V3(0,0,.4);A.f.ang=PI;foco(.5,.28,.8);J.som("chefe",0,.6);fala("Dona Morte","Ninguém volta.",MO) end,q=function(u,t,d) viaja(u,V3(1.9,1,2.6),V3(1.5,.9,2.1),V3(-.1,1.25,-1.6),V3(-.1,1.45,-2.2),40,37);A.m.p=V3(0,.25+.1*sin(T*2),-2.6);falando(A.m,d,V3(0,-.18,0));vive(A.f,d,0,V3(0,.35,0)) end},
	{d=4.6,ini=function() fala("Dona Morte","Por que você voltou?",MO);foco(.45,.25,1);A.f.vis=false;vive(A.f,0) end,q=function(u,t,d) viaja(u,V3(-.5,2.1,.6),V3(-.35,2.1,.1),V3(0,2.15,-2.6),V3(0,2.2,-2.6),33,28);A.m.p=V3(0,.25+.1*sin(T*2),-2.6);falando(A.m,d,V3(0,-.1,.08));te.preto=cl((t-4.1)*2.2) end}}
end
function C.final()
	local g=eu();local G=Da.GATOS[g];local gc=cor(G.c);return {
	{d=4.4,ini=function() luz_normal();palco(7,{X=6,Z=3.4,rr=3.1,M={o_("o_portal",0,-4,0,1.7),o_("o_candelabro",-2,-3.6,0,1.2),o_("o_candelabro",2,-3.6,0,1.2)}});A.m=ator("morte",V3(.9,0,-1.6),-.4,1.25);A.f=ator(g,V3(-.6,0,.7),2.5,.8);foco(.5,.27,.8);fala("Dona Morte","Regra é regra.",MO) end,q=function(u,t,d) te.preto=max(0,1-t*1.4);viaja(u,V3(-2.2,1.6,3.6),V3(-1.7,1.5,3.1),V3(.2,1.1,-.6),V3(.3,1.1,-.7),38,35);falando(A.m,d,V3(0,-.2,0));vive(A.f,d,0,V3(0,.3,0)) end},
	{d=5.2,ini=function() fala("Dona Morte","Só fica preso quem ninguém vem buscar.",MO);foco(.45,.25,1);A.f.vis=false;vive(A.f,0) end,q=function(u,_,d) viaja(u,V3(-.3,1.85,1.1),V3(-.1,1.85,.6),V3(.9,1.78,-1.6),V3(.9,1.78,-1.6),34,30);A.m.ang=-.55;falando(A.m,d,V3(0,-.12,.05)) end},
	{d=4.4,ini=function() A.f.vis=true;fala("Dona Morte","E você veio.",MO) end,q=function(u,t,d) viaja(u,V3(1,1.2,-.5),V3(.75,1.1,-.3),V3(-.6,.88,.7),V3(-.6,.88,.7),34,30);vive(A.f,d,0,V3(0,.2,.1*sin(t)));if t>3.8 then cala() end end},
	{d=5.4,ini=function() some("m");A.b=velho(V3(0,0,-3),0,.97);A.f.p=V3(0,0,1.2);A.f.ang=PI;brilho(V3(0,1.5,-3.4),cor("#ffe8b0"),.9);J.som("cura",0,.6);foco(.5,.3,.6) end,q=function(u,t,d) -- a porta abre para os dois
		viaja(u,V3(2.6,1.4,3.4),V3(2,1.2,2.4),V3(0,1,-1.8),V3(0,.95,-.4),40,36);te.flash=max(te.flash,.9*(1-cl(t*.8)));anda(A.b,V3(0,0,-3),V3(0,0,-.5),t/3.4,d);if t>1.6 then anda(A.f,V3(0,0,1.2),V3(0,0,.55),(t-1.6)/1.2,d,V3(0,.3,0)) else vive(A.f,d,0,V3(0,.2,0)) end end},
	{d=5.2,ini=function() some("b");some("f");rua(false,true);if cc then cc.TintColor=cor("#ffdcc0") end;A.b=velho(V3(.7,0,-.2),-.6,.97);A.f=ator(g,V3(-.5,0,.2),1,.8);foco(.55,.26,.7) end,q=function(u,t,d) te.preto=max(0,1-t*.8);viaja(u,V3(-3.2,2,6.4),V3(-1.2,1.3,4),V3(0,1.2,-1.5),V3(.1,.95,-.2),42,34);vive(A.f,d,0,V3(.1,.15,0));vive(A.b,d,0,V3(0,-.1,0)) end}, -- manhã
	{d=6.4,ini=function() foco(.5,.26,1);fala(G.n,"Vai na frente.",gc);A.b.vis=false;vive(A.b,0) end,q=function(u,t,d) viaja(u,V3(.75,1.05,2.2),V3(.45,1,1.7),V3(-.5,.88,.2),V3(-.5,.88,.2),34,30);A.f.ang=.9;falando(A.f,d,V3(0,.15,0));if em(t,d,3) then fala(G.n,"Que eu já vou.",gc) end;if t>5.8 then cala() end end}, -- agora é você quem diz
	{d=9.5,ini=function() A.b.vis=true;cala();foco(.5,.35,.5) end,q=function(u,t,d) -- os dois, lado a lado
		viaja(u,V3(-.4,1.2,4.6),V3(-1.8,2.8,7.6),V3(1,.9,-.5),V3(3.4,1.4,-1.8),36,44);anda(A.b,V3(.7,0,-.2),V3(6.4,0,-.9),t/8,d);if t>1 then anda(A.f,V3(-.5,0,.2),V3(5.4,0,-.5),(t-1)/7.2,d) else vive(A.f,d,0,V3(0,.1,0)) end
		te.preto=cl((t-5.4)*.6)*.97;te.tit=t<8.7 and math.clamp((t-5.8)*1.2,0,2) or max(0,(9.4-t)*2.8) end}}
end
-- ---------- entrada do chefe e golpe final: a câmera sai da sala, chega perto e volta sozinha, sem parar o jogo
local FR={cachorro="Ele só queria brincar. Você não sabia.",aspirador="O barulho que engole tudo.",lavadora="Roda, roda, e a porta não abre.",agulha="Não vai doer nada.",banheira="A água nunca foi sua amiga.",trovao="Debaixo da cama ninguém te acha.",porta="Ela fechou, e ninguém veio abrir.",caixa="Quando ela aparece, alguém vai embora.",morte="Fica quem ninguém vem buscar."}
local en,gf;local fx_=F{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.76),Size=UDim2.new(1.1,0,0,112),BackgroundColor3=W,BackgroundTransparency=1,Rotation=-2,ZIndex=4};local grad=novo("UIGradient",{Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.22,.12),NumberSequenceKeypoint.new(.78,.12),NumberSequenceKeypoint.new(1,1)}},fx_)
local n1=J.letra(gui,{pos=UDim2.new(.5,0,.76,-62),anc=V(.5,0),w=1100,z=88,c=cor("#fff3d6"),b=cor("#1a0529"),al=1,zi=6});n1:alfa(1);local n2=J.mao(gui,"",32,cor("#ffe0a8"),{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.76,52),Size=UDim2.fromOffset(1200,44),ZIndex=6});n2.TextTransparency=1;local n3=J.mao(gui,"",27,cor("#ffb8c8"),{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.76,-94),Size=UDim2.fromOffset(1200,38),ZIndex=6});n3.TextTransparency=1
function C.entrada(x,nome,sub,c) if C.ativo then return end;guarda_luz();en={x=x,t=0,id=J.id,c=type(c)=="string" and cor(c) or cor("#ff4a5a")};n1:set(nome);n2.Text=FR[x.k] or "";n3.Text=sub;fx_.BackgroundColor3=en.c:Lerp(Color3.new(),.62);J.entr=true;J.sem_anuncio();gui.Enabled=true;te.palp=1;te.tit=0;cala() end
function C.golpe_final(x) J.gf=true;gf={p=x.p,t=0,id=J.id,h=x.k=="morte" and 1.2 or 1};if en then en=nil;J.entr=false end end
local function cenas_vivas(d)
	if en then en.t+=d;local t=en.t;local x=en.x;if en.id~=J.id or x.hp<=0 then t=9 end;local k=sv(cl(t/.32))*(1-sv(cl((t-2.35)/.55)));local mt=x.k=="morte";local al=mt and 2.0 or x.b.s.Y*x.e;local lg=mt and 1.4 or max(x.b.s.X,x.b.s.Z)*x.e;local h=al*.40;local w=-.50+.30*t;local R_=max(al*2.3,lg*1.9)+1.1-.30*min(t,2.4);local a=V3(x.p.X+sin(w)*R_,al*.34+.16*t,x.p.Y+cos(w)*R_);x.cdir=t<2.6 and V(sin(w),cos(w)) or nil;J.camMix={cf=CFrame.lookAt(a*S,V3(x.p.X,h+.05*sin(t*2),x.p.Y)*S)*ANG(0,0,-.05*(1-min(1,t*.5))),fov=44-3*min(t,2.4),k=k}
		te.barra=.86*k;local q=cl((t-.55)*5)*(1-cl((t-2.35)*3.4));fx_.BackgroundTransparency=1-q;fx_.Size=UDim2.new(1.1,0,0,112*(.3+.7*q));n1:alfa(1-q);n1.f.Position=UDim2.new(.5,(1-sv(q))*(t<1.4 and -160 or 160),.76,-62);n2.TextTransparency=1-q*cl((t-.95)*4);n3.TextTransparency=1-q;te.flash=max(te.flash-d*3,abs(t-.52)<d and .5 or 0)
		if t>=2.9 then x.cdir=nil;en=nil;J.entr=false;J.camMix=nil;te.barra=0;n1:alfa(1);n2.TextTransparency=1;n3.TextTransparency=1;fx_.BackgroundTransparency=1 end;pinta_tela();return true end
	if gf then gf.t+=d;local t=gf.t;local k=.80*sv(cl(t/.16))*(1-sv(cl((t-.85)/.6)));local w=.5-.25*t;J.camMix={cf=CFrame.lookAt(V3(gf.p.X+sin(w)*4.6,2.2,gf.p.Y+cos(w)*4.6)*S,V3(gf.p.X,gf.h,gf.p.Y)*S),fov=42,k=k};te.flash=t<d*1.5 and .55 or max(0,te.flash-d*2.2);te.barra=.7*k;gui.Enabled=true;if t>1.5 or gf.id~=J.id then gf=nil;J.gf=false;J.camMix=nil;te.barra=0;te.flash=0 end;pinta_tela();return true end
end
-- ---------- o projetor
local function proximo() i+=1;s=0;if not P[i] then C.acaba();return end;if P[i].ini then P[i].ini() end end
function C.comeca(L,trilha,f)
	if C.ativo then C.limpa() end;en=nil;gf=nil;J.gf=false;J.camMix=nil;J.entr=false;n1:alfa(1);n2.TextTransparency=1;n3.TextTransparency=1;fx_.BackgroundTransparency=1;guarda_luz();J.limpa();J.fase="cine";J.camLivre=true;fim=f;P=L;i=0;T=0;A={};C.ativo=true;te.barra=0;te.preto=1;te.palp=1;te.flash=0;te.tit=0;cala();gui.Enabled=true;cam.CameraType=Enum.CameraType.Scriptable;foc.Enabled=J.leve<1;J.toca(trilha);proximo();pinta_tela()
end
function C.limpa() for _,k in (function() local L={};for k in A do table.insert(L,k) end;return L end)() do if k~="o" then some(k) end end;A={};table.clear(J.cbr);limpa_feixe();chove(false);luz_normal();if cc then cc.TintColor=W end;foc.Enabled=false;J.camLivre=false;C.ativo=false;cala();te.tit=0;te.palp=1;te.flash=0 end
function C.acaba() if not C.ativo then return end;C.limpa();te.preto=1;te.barra=0;local f=fim;fim=nil;if f then f() end end
function C.troca(f) fim=f;C.acaba() end -- a turma já desceu: pula para lá
pul.Activated:Connect(function() if C.ativo and T>.4 then J.som("ui");C.acaba() end end)
game:GetService("UserInputService").InputBegan:Connect(function(k) if C.ativo and T>.4 and (k.KeyCode==Enum.KeyCode.Space or k.KeyCode==Enum.KeyCode.ButtonB or k.KeyCode==Enum.KeyCode.ButtonStart) then C.acaba() end end)
-- o falso fim: tela preta, "Fim", e a porta de volta
local ft=-1;function C.fimfalso() J.fase="fimfalso";ft=0;ff.Visible=true;gui.Enabled=true;f3:alfa(1) end
function C.volta_() ff.Visible=false;ft=-1;C.comeca(C.volta(),"m3",function() J.continua(true) end) end
fb.Activated:Connect(function() if ft>8 then J.som("ui");C.volta_() end end)
function C.quadro(d)
	if ft>=0 then ft+=d;local a=cl(ft-.6)*(1-.75*cl(ft-6));f1:alfa(1-a);f2.TextTransparency=1-a*cl(ft-2);f3:alfa(ft>7.5 and 1-cl((ft-7.5)*.6)*(.7+.3*sin(ft*2.4)) or 1);if J.robo and ft>8 then C.volta_() end;return end
	if not C.ativo then if cenas_vivas(d) then return end;if gui.Enabled then te.preto=max(0,te.preto-d*2.4);pinta_tela();if te.preto<=0 then gui.Enabled=false end end;return end
	if J.folha then local p=P[i];p.q(0,0,0);te.preto=1;pinta_tela();return end -- espera a página virar
	T+=d;s+=d;te.barra=min(1,te.barra+d*1.6);te.flash=max(0,te.flash-d*3.2);te.tq+=d;treme_=max(0,treme_-d*1.6)
	if te.txt~="" and te.quem~="" then local n=math.floor(min(#te.n,te.tq*24)/3);if n>te.ult then te.ult=n;J.som("voz"..math.random(0,2),-9,te.quem=="Seu Bigode" and .92 or 1.7) end end
	local p=P[i];for _,f in A do if f.b then f.mexeu=false end end;p.q(min(1,s/p.d),s,d);if not C.ativo then return end
	for _,f in A do if f.b and not f.mexeu then vive(f,d) end end -- quem está fora do plano continua respirando
	cam.CFrame*=CF(sin(T*.83)*.018*S,sin(T*1.13+1)*.014*S,0)*ANG(sin(T*.71)*.0035,sin(T*.57)*.0045,sin(T*.43)*.004) -- câmera na mão
	if treme_>0 then cam.CFrame*=CF(rr(-1,1)*treme_*.06*S,rr(-1,1)*treme_*.06*S,0) end
	if foc.Enabled then foc.FocusDistance=alvo*S;foc.InFocusRadius=(1.2+FO[2]*5)*S;foc.FarIntensity=.42*FO[3];foc.NearIntensity=.35*FO[3] end
	pinta_tela();if s>=p.d then proximo() end
end
end
