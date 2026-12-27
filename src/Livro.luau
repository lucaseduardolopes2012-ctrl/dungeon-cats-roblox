-- livro3d.gd e livro.gd: o livro é um objeto 3D de verdade na frente da câmera, com o gato vivo em cima da página
return function(J)
local Da,D,C=J.Da,J.C.D,J.C;local U=J.u;local cor=U.cor;local L=D.livro;local V=Vector2.new;local UI=game:GetService("UserInputService");local CP=game:GetService("ContentProvider")
local im=J.im;local novo=J.cria;local PI=math.pi;local TI,T2,OU,VE,CR=J.CO.TI,J.CO.T2,J.CO.OU,J.CO.VE,J.CO.CR;local BR=Color3.new(1,1,1);local cam=workspace.CurrentCamera
-- ---------- estado, com os nomes do original
local vis,abr,k,sen,vira,vs=0,0,1,1,false,-1;local vsf,vsv=nil,1.55;J.tela="";J.ver=J.sv.gato;J.mv="pepino";J.rv="";J.prova_=false;local ABAS={"aventura","amigos","gatos","roupas","album","ajuda"};local NOME={"Aventura","Amigos","Gatos","Roupas","Monstros","Como joga"};local CORA={"#e8486a","#ff7a3a","#3a9ad8","#b85ad8","#4aa85a","#e89a2a"};local ORD={"capa","aventura","amigos","sala","gatos","roupas","album","ajuda","pausa","fim"};local bots={}
local PX,PY=1000,1033;local R=PY*.001642
-- ---------- o livro é todo desenho: nenhuma peça 3D
local gui=novo("ScreenGui",{Name="Livro",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=10,Enabled=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},J.pg)
local veu=novo("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#0b0618"),BackgroundTransparency=.3,BorderSizePixel=0},gui)
local base=novo("Frame",{BackgroundTransparency=1,AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(2000,PY),ZIndex=2},gui);local esc=novo("UIScale",{},base)
local function mede() local v=cam.ViewportSize;esc.Scale=math.min(v.X/2420,v.Y/1130) end;mede();cam:GetPropertyChangedSignal("ViewportSize"):Connect(mede)
local ab_={};for i,a in ABAS do local f=novo("Frame",{BackgroundColor3=cor(CORA[i]),BorderSizePixel=0,Position=UDim2.fromOffset(1970,20+(i-1)*154),Size=UDim2.fromOffset(290,140),ZIndex=1},base);novo("UICorner",{CornerRadius=UDim.new(0,18)},f);novo("UIStroke",{Color=cor(CORA[i]):Lerp(Color3.new(),.35),Thickness=5},f);J.mao(f,NOME[i],58,cor("#fff6e0"),{Position=UDim2.fromOffset(44,0),Size=UDim2.new(1,-54,1,0)});ab_[i]=f end
local capas={};for _,l in {-1,1} do local f=novo("Frame",{BackgroundColor3=cor("#4a1f8c"),BorderSizePixel=0,Position=UDim2.fromOffset(l<0 and -40 or 1000,-36),Size=UDim2.fromOffset(1040,PY+72),ZIndex=2},base);novo("UICorner",{CornerRadius=UDim.new(0,22)},f);novo("UIStroke",{Color=cor("#e8b84a"),Thickness=7},f);capas[l]=f;for q=1,3 do novo("Frame",{BackgroundColor3=cor(q%2==0 and "#c9b48a" or "#f0dfba"),BorderSizePixel=0,Position=UDim2.fromOffset(l<0 and 40-q*7 or q*7,36+q*5),Size=UDim2.fromOffset(1000,PY),ZIndex=1},f) end end
local G={};for _,l in {-1,1} do local q=novo("ImageLabel",{BackgroundColor3=cor("#f0d6b8"),BorderSizePixel=0,Position=UDim2.fromOffset(l<0 and 0 or 1000,0),Size=UDim2.fromOffset(1000,PY),ZIndex=3},base);local g=novo("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=4},q);G[l]={p=q,g=g} end
local fl=novo("ImageLabel",{BackgroundColor3=cor("#f0d6b8"),BorderSizePixel=0,ZIndex=6,Visible=false},base);local fs=novo("Frame",{BackgroundColor3=Color3.new(),BorderSizePixel=0,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=7},fl)
local capa=novo("ImageLabel",{BackgroundTransparency=1,Image=im("pg_capa"),AnchorPoint=V(0,.5),Position=UDim2.new(0,1000,0,PY/2),Size=UDim2.fromOffset(1020,1090),ZIndex=8},base)
local lencol=novo("ImageLabel",{BackgroundColor3=cor("#f4e6c8"),BorderSizePixel=0,Image=im("pg_folha"),Visible=false,ZIndex=20},novo("ScreenGui",{Name="Folha",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=20},J.pg))
local FE,FD="",""
local function sm(a,b,x) x=math.clamp((x-a)/(b-a),0,1);return x*x*(3-2*x) end
local function pinta(l,img) if G[l].i~=img then G[l].i=img;G[l].p.Image=im(img) end end
local cv;local function limpa_pg() for _,q in G do for _,o in q.g:GetChildren() do o:Destroy() end end;bots={} end
local WP=.415/.928*2*PX -- largura útil da página
local function px(x) return (cv==-1 and (.029+x*.415)/.928*2 or (.491+x*.415)/.928*2-1)*PX end
local function py(y) return (.034+y*.79)/.859*PY end
local function bot(id,x,y,w,h) local a=cv==-1 and 0 or .5;table.insert(bots,{id,a+x/PX/2,y/PY,w/PX/2,h/PY}) end
local function gu() return G[cv].g end
local function tt_(x,y,s,z,c,al,w,b) z*=R;return J.letra(gu(),{x=x,y=y-z*1.02,t=s,z=z,c=c,al=al or 0,w=w or PX,b=b}) end -- y = linha de base, como no jogo
local function mao(x,y,s,z,c,w,al,h) return J.mao(gu(),s,z*R*1.08,c,{Position=UDim2.fromOffset(x,y-z*R),Size=UDim2.fromOffset(w,h or z*R*1.4),TextXAlignment=al==1 and Enum.TextXAlignment.Center or al==2 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top}) end
local function ade(n,x,y,z,rot,c,tr) z*=R;return J.ade(gu(),n,{AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(z,z),Rotation=math.deg(rot or 0),ImageColor3=c or BR,ImageTransparency=tr or 0}) end
local function carimbo(id,s,x,y,w,h,z,rot,c) w*=R;h*=R;local i=novo("ImageLabel",{BackgroundTransparency=1,Image=im("carimbo"),AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=math.deg(rot or -.03),ImageColor3=c or BR},gu());local zz=z*R;J.letra(i,{x=0,y=h*.5-zz*.68,t=s,z=zz,c=CR,al=1,w=w});bot(id,x-w/2,y-h/2,w,h) end
local function anelc(x,y,rr,c,g) local f=novo("Frame",{BackgroundTransparency=1,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(rr*2*R,rr*2*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f);novo("UIStroke",{Color=c,Thickness=g*R,Transparency=.2},f) end
local function pata(x,y,z) novo("ImageLabel",{BackgroundTransparency=1,Image=im("patinha"),AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(z*R,z*R)},gu()) end
local function titulo(y,s) tt_(px(0),py(y),s,54,TI,1,WP);local c=px(.5);local yy=py(y)+16*R;novo("Frame",{BackgroundColor3=OU,BackgroundTransparency=.3,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(c,yy),Size=UDim2.fromOffset(WP*.6,2.4*R)},gu());for q=-1,1 do local f=novo("Frame",{BackgroundColor3=OU,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(c+q*14*R,yy),Size=UDim2.fromOffset((q==0 and 9 or 6)*R,(q==0 and 9 or 6)*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f) end end
local function tem(l,x) return table.find(l,x)~=nil end
local gato3 -- {x,y (0..1 da página dupla), h}
local PG={}
local function lista_ad(vz)
	local n=#J.ordAd;local gd=n>12;tt_(px(0),py(.11),"Seus adesivos",44,TI,1,WP);if n==0 then mao(px(.1),py(.4),vz,28,T2,WP*.8,1,120*R);return end
	for i,a in J.ordAd do i-=1;local x=px(gd and .08+.168*(i%6) or .13+.247*(i%4));local y=py(gd and .22+.135*(i//6) or .265+.195*(i//4));ade(a,x,y,112*(gd and .68 or 1),.06*(i%3-1));tt_(x+18*R,y+52*R,"x"..J.ad[a],28,VE,0,90*R,CR);bot("a_"..a,x-56*R,y-56*R,112*R,112*R) end
	if J.ad[J.mv] then mao(px(0),py(.985),Da.AD[J.mv].n..": "..Da.AD[J.mv].d,22,T2,WP,1) end
end
function PG.aventura()
	local s=J.sv;cv=-1;mao(px(0),py(.945),s.cap>0 and (s.ponto and "Parou no capítulo "..s.ponto.cap..".   " or "").."Recorde: "..s.cap or "Boa sorte, bichano!",28,T2,WP,1)
	cv=1;for _,q in {{"som","Som: "..(s.som and "sim" or "não"),.2},{"vib","Vibrar: "..(s.vib and "sim" or "não"),.8}} do local x,y=px(q[3]),py(.96);mao(x-90*R,y,q[2],26,T2,180*R,1);novo("Frame",{BackgroundColor3=T2,BackgroundTransparency=.5,BorderSizePixel=0,Position=UDim2.fromOffset(x-52*R,y+7*R),Size=UDim2.fromOffset(104*R,2*R)},gu());bot(q[1],x-95*R,y-34*R,190*R,52*R) end
end
function PG.gatos()
	cv=-1;for i,q in Da.ORD_GATOS do i-=1;local x,y=px(.125+.25*(i%4)),py(.255+.275*(i//4));local t_=tem(J.sv.gatos,q);local v=J.ver==q;ade("g_"..q,x,y,v and 164 or 142,i%2==0 and .05 or -.05,t_ and BR or cor("#3d265c"),t_ and 0 or .38);if v then anelc(x,y+4*R,80,VE,4) end;if not t_ then tt_(x-40*R,y+16*R,"?",46,CR,1,80*R) end;mao(x-80*R,y+90*R,t_ and Da.GATOS[q].n or "???",23,TI,160*R,1);if J.sv.gato==q then pata(x+50*R,y-50*R,40) end;bot("v_"..q,x-76*R,y-76*R,152*R,170*R) end
	mao(px(0),py(1.025),#J.sv.gatos.." de "..#Da.ORD_GATOS.." gatos",25,T2,WP,1)
	if not tem(J.sv.gatos,J.ver) then cv=1;local o=Da.GATOS[J.ver].onde or 9;local f=novo("Frame",{BackgroundColor3=OU,BackgroundTransparency=.87,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(px(.2),py(.185)),Size=UDim2.fromOffset(210*R,210*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f);tt_(px(.44),py(.12),"Quem será?",44,TI);mao(px(.08),py(.52),"Tem um gato perdido lá embaixo.\n\n"..(o<9 and "Vença o chefe do capítulo "..o.." para soltar ele." or "Dizem que ele só aparece para quem termina a história."),30,TI,WP*.84,1,240*R) end
end
function PG.roupas()
	local s=J.sv;local g=s.gato;local ro=s.roupa[g] or {};cv=-1
	for i,q in Da.ORD_ROUPA do i-=1;local Q=Da.ROUPA[q];local x,y=px(.1+.2*(i%5)),py(.225+.172*(i//5));local t_=tem(s.tem,q);local on=ro[Q.s]==q
		if on then local f=novo("Frame",{BackgroundColor3=cor("#ffcf5a"),BackgroundTransparency=.45,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(100*R,100*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f) end;if J.rv==q then anelc(x,y,54,VE,4) end
		ade(q,x,y,J.rv==q and 112 or 100,.05*(i%3-1),t_ and BR or cor("#9e8cad"),t_ and 0 or .2);if not t_ then ade("moeda",x-17*R,y+39*R,26);tt_(x-3*R,y+49*R,tostring(Q.p),24,s.cofre<Q.p and VE or cor("#2a7a3a"),0,80*R,CR) end;if on then pata(x+38*R,y-34*R,30) end;bot("r_"..q,x-54*R,y-50*R,108*R,100*R) end
	ade("moeda",px(.64),py(.945)-10*R,44);tt_(px(.70),py(.945),s.cofre.." guardadas",27,TI)
	cv=1;tt_(px(0),py(.10),Da.GATOS[g].n,42,cor(Da.GATOS[g].c):Lerp(Color3.new(),.35),1,WP);local f=novo("Frame",{BackgroundColor3=OU,BackgroundTransparency=.87,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(px(.5),py(.425)),Size=UDim2.fromOffset(320*R,320*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f)
	ade("g_"..g,px(.5),py(.425),330);local vz=table.clone(ro);if J.rv~="" and J.prova_ then vz[Da.ROUPA[J.rv].s]=J.rv end;local n=0;for _,l in {"cab","ros","pes","cos"} do if vz[l] then ade(vz[l],px(.88),py(.22+n*.13),92,.05);n+=1 end end
	if J.rv=="" then mao(px(.1),py(.79),"Toque numa roupa para provar.\nAs moedas que você acha nas salas ficam guardadas aqui.",26,T2,WP*.8,1,150*R);return end
	local Q=Da.ROUPA[J.rv];tt_(px(0),py(.755),Q.n,36,TI,1,WP);mao(px(0),py(.812),Q.d,24,T2,WP,1);local t_=tem(s.tem,J.rv);local on=ro[Q.s]==J.rv;carimbo(not t_ and "compra" or on and "tira" or "veste",not t_ and "Comprar por "..Q.p or on and "Tirar" or "Vestir",px(.5),py(.915),330,88,34,.015,(not t_ and s.cofre<Q.p) and cor("#9e94ad") or on and cor("#b39ed9") or BR)
end
function PG.album()
	cv=-1;local n=0;local L_={};for _,q in Da.ORD_MON do table.insert(L_,q) end;for _,q in Da.ORD_BOSS do table.insert(L_,q) end
	for i,q in L_ do i-=1;local x,y=px(.085+.166*(i%6)),py(.21+.133*(i//6));local t_=tem(J.sv.alb,q);if t_ then n+=1 end;ade(q,x,y,J.mv==q and 116 or 100,.05*(i%3-1),t_ and BR or cor("#52336b"),t_ and 0 or .45);if not t_ then tt_(x-40*R,y+18*R,"?",44,CR,1,80*R) end;bot("m_"..q,x-45*R,y-45*R,90*R,90*R) end
	mao(px(0),py(1.02),n.." de "..#L_.." colados",26,T2,WP,1);cv=1;local q=J.mv;if not (Da.MON[q] or Da.BOSS[q]) then q="pepino" end;local t_=tem(J.sv.alb,q);local Q=Da.MON[q] or Da.BOSS[q];ade(q,px(.5),py(.33),380,0,t_ and BR or cor("#4d336b"),t_ and 0 or .4);if not t_ then tt_(px(0),py(.38),"?",130,CR,1,WP) end
	tt_(px(0),py(.70),t_ and Q.n or "Quem será?",46,TI,1,WP);mao(px(.1),py(.775),t_ and Q.d or "Vença esse monstro para colar o adesivo dele aqui.",28,T2,WP*.8,1,110*R);if Da.BOSS[q] then mao(px(0),py(.95),"Chefe de capítulo",26,VE,WP,1) end
end
function PG.pausa()
	cv=-1;titulo(.11,"Capítulo "..J.cap);mao(px(0),py(.21),J.R and J.R.nome or "",26,T2,WP,1);local w,h=WP*.84,PY/.859*.29;local m=novo("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(px(.08),py(.25)),Size=UDim2.fromOffset(w,h)},gu());J.mapa_ui(m,w,h,44*R,true)
	carimbo("segue","Continuar",px(.5),py(.70),320,108,46);carimbo("larga","Fechar o livro",px(.5),py(.86),270,76,28,.02,cor("#b39ed9"));mao(px(0),py(.985),"Som: "..(J.sv.som and "sim" or "não").." (toque para mudar)",24,T2,WP,1);bot("som",px(.1),py(.94),WP*.8,50*R);cv=1;lista_ad("Você ainda não tem nenhum. Ache a sala do tesouro!")
end
function PG.fim()
	cv=-1;titulo(.14,"Você caiu...");tt_(px(0),py(.33),"Capítulo "..J.cap,78,VE,1,WP);mao(px(0),py(.42),J.rec_novo and "NOVO RECORDE!" or "mas gato cai de pé",30,OU,WP,1);mao(px(.08),py(.51),string.format("Quem estragou tudo: %s.\n%d monstros em %d salas, %d min %02d s.",J.fim_por,J.mortos,J.salas,J.tempo//60,J.tempo%60),27,TI,WP*.84,1,130*R)
	carimbo("continua","Levantar",px(.5),py(.77),340,120,54);mao(px(0),py(.965),"voltar ao começo do livro",27,T2,WP,1);bot("casa",px(.1),py(.915),WP*.8,56*R);cv=1;lista_ad("Nenhum adesivo ainda.");if J.presente then mao(px(0),py(1.03),"Presente do Seu Bigode: "..Da.AD[J.presente].n,25,VE,WP,1) end
end
local function imgs(n) local T=L.tel;local s=J.sv;if n=="aventura" then return (s.ponto and T.aventura_c or T["aventura_"..s.gato]).e,T["aventura_"..s.gato].d elseif n=="gatos" then return T["gatos_"..J.ver].e,tem(s.gatos,J.ver) and T["gatos_"..J.ver].d or T.nada.d elseif T[n] then return T[n].e,T[n].d end;return T.nada.e,T.nada.d end
local function caixas(n) local T=L.tel;local s=J.sv;local function jun(b,l) for q,r in b do if (l==-1 and r[1]<.5) or (l==1 and r[1]>=.5) then table.insert(bots,{q,r[1],r[2],r[3],r[4]}) end end end
	if n=="aventura" then jun((s.ponto and T.aventura_c or T["aventura_"..s.gato]).b,-1);jun(T["aventura_"..s.gato].b,1) elseif n=="gatos" then if tem(s.gatos,J.ver) then jun(T["gatos_"..J.ver].b,1) end elseif T[n] then jun(T[n].b,-1);jun(T[n].b,1) end end
-- ---------- trocar de página
local prox
local function pronto() return J.tela~="" and k>=1 and (J.tela=="capa" or abr>.96) and vis>.9 end;J.livro_pronto=pronto
local function monta() limpa_pg();local n=J.tela;local e,d=imgs(n);pinta(-1,e);pinta(1,d);if n=="capa" then return end;caixas(n);if PG[n] then PG[n]() end end
J.remonta=monta
function J.abre(n)
	J.som("pagina",-2);if J.solta_dedos then J.solta_dedos() end;if n=="pausa" then J.pausado=true end
	if J.tela=="" or J.tela=="capa" or vis<.3 then if vis<.05 then abr=0 end;J.tela=n;k=1;vira=false;monta();return end
	if n==J.tela then monta();return end
	local e0,d0=imgs(J.tela);sen=(table.find(ORD,n) or 1)>=(table.find(ORD,J.tela) or 1) and 1 or -1;J.tela=n;local e1,d1=imgs(n);limpa_pg()
	FE=sen>0 and d0 or e0;FD=sen>0 and e1 or d1;k=0;vira=true;if sen>0 then pinta(-1,e0);pinta(1,d1) else pinta(-1,e1);pinta(1,d0) end
end
function J.fecha() J.tela="";J.pausado=false;limpa_pg() end
function J.fundo() J.limpa();J.cap=J.sv.ponto and J.sv.ponto.cap or 1;J.sl={};J.monta(J.gera(math.random(1,2^30),1,"menu",{}));J.X=J.R.X;J.Z=J.R.Z;J.fase="livro" end
function J.casa() J.pausado=false;J.fundo();J.toca("m1");J.abre("aventura") end
function J.vira_sala(f,v) vs=0;vsf=f;vsv=v;J.som("pagina",-6) end
local tc=J.letra(J.gui,{pos=UDim2.new(.5,0,.5,-60),anc=V(.5,0),w=1000,z=84,c=TI,al=1,zi=9});tc:alfa(1)
function J.clica(id)
	local s=J.sv
	if id=="capa" then J.abre("aventura") elseif id=="comecar" or id=="continua" then J.som("miau",-2);J.fecha();J.rec_novo=false;s.ini=true;if id=="comecar" then s.ponto=nil end;J.fase="vira";J.vira_sala(id=="comecar" and J.novo or J.continua,1.55)
	elseif id=="segue" then J.fecha();J.som("ui") elseif id=="larga" or id=="casa" then J.casa()
	elseif id=="som" then s.som=not s.som;J.salva();J.toca(J.fase=="livro" and "m1" or "m2");J.som("ui");monta() elseif id=="vib" then s.vib=not s.vib;J.salva();J.som("ui");monta()
	elseif id=="eq" then s.gato=J.ver;J.salva();J.som("miau",-2);J.abre("aventura")
	elseif id=="compra" then local Q=Da.ROUPA[J.rv];if s.cofre<Q.p then J.som("aviso",-6,.7);return end;s.cofre-=Q.p;table.insert(s.tem,J.rv);J.som("poder",-3);J.clica("veste")
	elseif id=="veste" or id=="tira" then local l=Da.ROUPA[J.rv].s;s.roupa[s.gato]=s.roupa[s.gato] or {};s.roupa[s.gato][l]=id=="veste" and J.rv or nil;if id=="tira" then J.prova_=false end;J.salva();J.som("miau",-5,1.4);monta()
	else local p,r=string.sub(id,1,2),string.sub(id,3)
		if p=="v_" then J.ver=r;if tem(s.gatos,r) then s.gato=r;J.salva() end;J.som("miau",-7,1.3);monta() elseif p=="r_" then J.rv=r;J.prova_=true;J.som("ui",-4);monta() elseif p=="m_" or p=="a_" then J.mv=r;J.som("ui",-4);monta()
		else if id=="roupas" then J.rv="";J.prova_=false elseif id=="gatos" then J.ver=s.gato end;if id~=J.tela then J.abre(id) end end end
end
function J.toca_livro(p) -- ponto da tela -> botão da página
	if not pronto() then return "" end;if J.tela=="capa" then return "capa" end;local o,z=base.AbsolutePosition,base.AbsoluteSize;local x,y=(p.X-o.X)/z.X,(p.Y-o.Y)/z.Y
	if J.tela~="pausa" and J.tela~="fim" and x>1 then for i,f in ab_ do local a,b=f.AbsolutePosition,f.AbsoluteSize;if p.X>=a.X and p.X<=a.X+b.X and p.Y>=a.Y and p.Y<=a.Y+b.Y then return ABAS[i] end end end
	for i=#bots,1,-1 do local b=bots[i];if x>=b[2] and x<=b[2]+b[4] and y>=b[3] and y<=b[3]+b[5] then return b[1] end end;return ""
end
UI.InputBegan:Connect(function(i) if J.tela=="" or not (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then return end;local id=J.toca_livro(V(i.Position.X,i.Position.Y));if id~="" then J.clica(id) end end)
function J.quadro_livro(d)
	d=math.min(d,.05);local on=J.tela~=""
	if vs>=0 then
		local a0=vs;local seg=vsv<2 and vs>=.5 and vs<.56;vs+=d*(seg and .09 or vsv);if a0<.5 and vs>=.5 then local f=vsf;vsf=nil;if f then f() end end;local q=vs<.5 and sm(0,1,math.clamp(vs*2.2,0,1)) or 1-sm(0,1,math.clamp((vs-.55)*2.22,0,1))
		lencol.Visible=true;lencol.AnchorPoint=V(vs<.5 and 1 or 0,0);lencol.Position=UDim2.fromScale(vs<.5 and 1 or 0,0);lencol.Size=UDim2.fromScale(q,1)
		if vsv<2 then tc:set("Capítulo "..J.cap);tc:alfa(1-sm(.42,.5,vs)*(1-sm(.56,.64,vs))) end;if vs>=1 then vs=-1;lencol.Visible=false;tc:alfa(1) end
	end
	if not on and vis<=0 then return end;vis=on and math.min(1,vis+d*3) or math.max(0,vis-d*6);local ve=vis>0;if gui.Enabled~=ve then gui.Enabled=ve end;if not ve then return end
	local ant=abr;local m=J.tela=="capa" and 0 or 1;if on then abr=abr<m and math.min(m,abr+d*2.2) or math.max(m,abr-d*2.2) end;local e=1-(1-vis)^3
	local tab=on and J.tela~="capa" and J.tela~="pausa" and J.tela~="fim"
	if vis<1 or ant~=abr or J.ulT~=J.tela then -- só mexe no que mudou
		J.ulT=J.tela;local a=sm(0,1,abr);base.Position=UDim2.new(.5,(-510*(1-a)-(tab and 105 or 0)*a)*esc.Scale,.5+(1-e)*1.1,0);veu.BackgroundTransparency=1-.7*vis
		local ab=a>=.5;capa.Visible=not ab;capa.Size=UDim2.fromOffset(1020*math.max(0,1-a*2),1090);capas[-1].Visible=ab;G[-1].p.Visible=ab;capas[1].Visible=a>0;G[1].p.Visible=a>0
		if ab and a<1 then local w=a*2-1;G[-1].p.Size=UDim2.fromOffset(1000*w,PY);G[-1].p.Position=UDim2.fromOffset(1000-1000*w,0);capas[-1].Size=UDim2.fromOffset(1040*w,PY+72);capas[-1].Position=UDim2.fromOffset(1000-1040*w,-36) elseif ab then G[-1].p.Size=UDim2.fromOffset(1000,PY);G[-1].p.Position=UDim2.fromOffset(0,0);capas[-1].Size=UDim2.fromOffset(1040,PY+72);capas[-1].Position=UDim2.fromOffset(-40,-36) end
		for i,f in ab_ do f.Visible=tab and a>.8;f.Position=UDim2.fromOffset(ABAS[i]==J.tela and 2010 or 1970,20+(i-1)*154) end
	end
	if k<1 then
		k=math.min(1,k+d*2.6);local dir=sen>0;local p1=k<.5;local w=p1 and 1-sm(0,1,k*2) or sm(0,1,k*2-1);local lado=(dir==p1) and 1 or -1 -- metade sai de um lado, metade entra do outro
		fl.Visible=k<1;local ig=p1 and FE or FD;if fl:GetAttribute("i")~=ig then fl:SetAttribute("i",ig);fl.Image=im(ig) end;fl.Size=UDim2.fromOffset(1000*w,PY);fl.Position=UDim2.fromOffset(lado>0 and 1000 or 1000-1000*w,0);fs.BackgroundTransparency=.62+.38*w
		if k>=1 then vira=false;fl.Visible=false;monta() end
	end
end
-- baixa as páginas antes de precisar delas
task.spawn(function() local l={};for _,n in {"pg_folha","lt_cheia","lt_borda","ic_ad","ic_gatos","ic_mon","ic_roupa","carimbo","patinha","brilho"} do table.insert(l,im(n)) end;for _,n in {"nada","aventura_c","aventura_"..J.sv.gato} do table.insert(l,im(L.tel[n].e));table.insert(l,im(L.tel[n].d)) end;table.insert(l,im("pg_capa"));pcall(function() CP:PreloadAsync(l) end) end)
end
