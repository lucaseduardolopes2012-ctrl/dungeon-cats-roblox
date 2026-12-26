-- livro3d.gd e livro.gd: o livro é um objeto 3D de verdade na frente da câmera, com o gato vivo em cima da página
return function(J)
local Da,D,C=J.Da,J.C.D,J.C;local U=J.u;local cor=U.cor;local L=D.livro;local V,V3,CF,ANG=Vector2.new,Vector3.new,CFrame.new,CFrame.Angles;local UI=game:GetService("UserInputService");local LI=game:GetService("Lighting");local CP=game:GetService("ContentProvider")
local cam=workspace.CurrentCamera;local im=J.im;local novo=J.cria;local PI=math.pi;local B=2;local W=1.936;local TI,T2,OU,VE,CR=J.CO.TI,J.CO.T2,J.CO.OU,J.CO.VE,J.CO.CR;local BR=Color3.new(1,1,1)
local pasta=Instance.new("Folder");pasta.Name="Livro3D"
local P={};for _,g in {"livro3d","livrofolha"} do local mo=J.MODELOS:FindFirstChild(g);for _,o in mo and mo:GetChildren() or {} do local q=D.mapa[g][o.Name];if q then local c=o:Clone();c.CastShadow=false;c.Size=V3(math.max(.02,q.s[1]*B),math.max(.02,q.s[2]*B),math.max(.02,q.s[3]*B));c.Parent=pasta;P[o.Name]={p=c,c=V3(q.c[1],q.c[2],q.c[3])*B} end end end
if P.lombada then P.lombada.p.Size*=V3(1,1,.993) end
local LE={};local pl=Instance.new("Folder");pl.Name="FolhaGigante"
for i=0,L.nf-1 do for _,k in {"ff","fv"} do local n=string.format("%s%02d",k,i);local o=P[n];if o then local c=o.p:Clone();pcall(function() c.TextureID=im("pg_folha") end);c.Parent=pl;LE[n]={p=c,c=o.c} end end end
local function sm(a,b,x) x=math.clamp((x-a)/(b-a),0,1);return x*x*(3-2*x) end
local function ff_(u) return .155*(1-math.exp(-u*13))*(1-.55*u) end
local function dobra(u,th) local x,y=0,0;for i=0,11 do local s=(i+.5)/12*u;local a=th+math.sin(th)*(1.15*(s-.30)*(1-2*th/PI)-.55*(1-s)*(1-s)*math.cos(th));x+=math.cos(a)*u/12;y+=math.sin(a)*u/12 end;return x*W,y*W+ff_(u)*math.cos(th)^2+.012+math.sin(th)*.035*math.sin(th*2)*u end
local function pinta(n,img) local o=P[n];if o and o.i~=img then o.i=img;pcall(function() o.p.TextureID=im(img) end) end end
local function poe(n,cf) local o=P[n];if o then o.p.CFrame=cf*CF(o.c) end end
local FOLHAS={};for i=0,L.nf-1 do table.insert(FOLHAS,string.format("ff%02d",i));table.insert(FOLHAS,string.format("fv%02d",i)) end
-- ---------- estado, com os nomes do original
local vis,abr,k,sen,vira,t,vs=0,0,1,1,false,0,-1;local vsf,vsv=nil,1.55;J.tela="";J.ver=J.sv.gato;J.mv="pepino";J.rv="";J.prova_=false;local ABAS={"aventura","amigos","gatos","roupas","album","ajuda"};local ORD={"capa","aventura","amigos","sala","gatos","roupas","album","ajuda","pausa","fim"};local ax={0,0,0,0,0,0};local LIV=CF();local bots={};local mx=0
local foco=novo("DepthOfFieldEffect",{Enabled=false,FocusDistance=7,InFocusRadius=6,FarIntensity=1,NearIntensity=0},LI);local veu=J.parte(V3(120,80,.1),CF(0,-90,0),cor("#080414"),pasta);veu.Transparency=.45
-- telas de texto em cima das páginas: letra nítida de verdade
local PX,PY=1000,1033;local R=PY*.001642
local G={};for _,l in {-1,1} do local p=J.parte(V3(W*B,2*B,.02),CF(),nil,pasta);p.Transparency=1;local g=novo("SurfaceGui",{Face=Enum.NormalId.Back,AlwaysOnTop=true,LightInfluence=0,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=V(PX,PY),Adornee=p,ResetOnSpawn=false,Name=l<0 and "PgE" or "PgD"},J.pg);G[l]={p=p,g=g} end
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
-- ---------- gato vivo na página
local vg,vk
local function vitrine(d,on)
	local n=J.tela;local r=n=="aventura" and L.gato.aventura or n=="gatos" and L.gato.gatos or nil;if n=="roupas" then local al=400*.001642;cv=1;r={.5+px(.5)/PX/2,py(.425)/PY-al/2,0,al} end
	if not on or not r then if vg then vg:some();vg=nil;vk=nil end;return end
	local kk=n=="gatos" and J.ver or J.sv.gato;local ro=table.clone(J.sv.roupa[kk] or {});if n=="roupas" and J.rv~="" and J.prova_ then ro[Da.ROUPA[J.rv].s]=J.rv end;local id=n..kk;for q,x in ro do id..=q..x end
	if id~=vk then vk=id;if vg then vg:some() end;vg=J.gato(kk,r[4]*2/2.29*B/C.S,ro,pasta);if not tem(J.sv.gatos,kk) then for _,p in vg.m:GetChildren() do if p:IsA("MeshPart") then p.Color=cor("#2a1a44") end end end end
	local u=r[4]*2/2.29;local x=(r[1]+(n=="roupas" and 0 or r[3]/2)-.5)*2*W;local z=(r[2]+r[4]/2-.5)*2+.98*u;local cos_=n=="roupas" and J.rv~="" and Da.ROUPA[J.rv].s=="cos"
	vg.giro=(vg.giro or 0)+((cos_ and 2.45 or 0)-(vg.giro or 0))*math.min(1,d*4);vg:passo(d,V(0,0),vg.giro+.42*math.sin(t*.7),{base=LIV*CFrame.fromMatrix(V3(x,.20,z)*B,V3(1,0,0),V3(0,0,-1),V3(0,1,0)),olha=-.2*math.sin(t*.7)})
end
-- ---------- trocar de página
local prox
local function pronto() return J.tela~="" and k>=1 and (J.tela=="capa" or abr>.96) and vis>.9 end;J.livro_pronto=pronto
local function monta() limpa_pg();local n=J.tela;local e,d=imgs(n);pinta("pagE",e);pinta("pagD",d);if n=="capa" then return end;caixas(n);if PG[n] then PG[n]() end end
J.remonta=monta
function J.abre(n)
	J.som("pagina",-2);if J.solta_dedos then J.solta_dedos() end;if n=="pausa" then J.pausado=true end
	if J.tela=="" or J.tela=="capa" or vis<.3 then if vis<.05 then abr=0 end;J.tela=n;k=1;vira=false;monta();return end
	if n==J.tela then monta();return end
	local e0,d0=imgs(J.tela);sen=(table.find(ORD,n) or 1)>=(table.find(ORD,J.tela) or 1) and 1 or -1;if J.ultE then e0,d0=J.ultE,J.ultD end;J.tela=n;local e1,d1=imgs(n);limpa_pg()
	for i=0,L.nf-1 do pinta(string.format("ff%02d",i),sen>0 and d0 or d1);pinta(string.format("fv%02d",i),sen>0 and e1 or e0) end;k=0;vira=true;if sen>0 then pinta("pagE",e0);pinta("pagD",d1) else pinta("pagE",e1);pinta("pagD",d0) end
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
function J.toca_livro(o,dr) -- raio da câmera até a página, igual ao original
	if not pronto() then return "" end;if J.tela=="capa" then return "capa" end;o=LIV:PointToObjectSpace(o);dr=LIV:VectorToObjectSpace(dr);if math.abs(dr.Y)<1e-4 then return "" end;local q=(o+dr*((.10*B-o.Y)/dr.Y))/B
	if ABAS and J.tela~="pausa" and J.tela~="fim" then for i,a in ABAS do if math.abs(q.X-ax[i])<.40 and math.abs(q.Z-(-.80+(i-1)*.298))<.148 and q.X>W-.02 then return a end end end
	local x,y=q.X/W*.5+.5,q.Z*.5+.5;for i=#bots,1,-1 do local b=bots[i];if x>=b[2] and x<=b[2]+b[4] and y>=b[3] and y<=b[3]+b[5] then return b[1] end end;return ""
end
UI.InputBegan:Connect(function(i) if J.tela=="" or not (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then return end;local g=game:GetService("GuiService"):GetGuiInset();local y=cam:ScreenPointToRay(i.Position.X,i.Position.Y);local id=J.toca_livro(y.Origin,y.Direction);if id~="" then J.clica(id) end end)
local po_={};for i=1,26 do local p=J.parte(V3(.05,.05,.05),CF(),nil,pasta);p.Transparency=1;po_[i]={p=p,g=novo("BillboardGui",{Size=UDim2.fromScale(.1,.1),LightInfluence=0},p)};novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=im("brilho"),ImageColor3=cor(i%3>0 and "#ffdf9a" or "#c8a0ff")},po_[i].g) end
local function fr(x) return x-math.floor(x) end
local function folha(TB,base,th,fim) local x0,y0=dobra(0,th);for i=0,L.nf-1 do local x1,y1=dobra((i+1)/L.nf,th);local a,b=fim(x0,y0),fim(x1,y1);x0,y0=x1,y1;local cf,z=base(a,b);for _,q in {"ff","fv"} do local o=TB[string.format("%s%02d",q,i)];if o then o.p.Size=V3((b-a).Magnitude*1.03,o.p.Size.Y,z);o.p.CFrame=cf end end end end
function J.quadro_livro(d)
	d=math.min(d,.05);t+=d;local on=J.tela~="";vis=on and math.min(1,vis+d*2.6) or math.max(0,vis-d*4.5);local ve=vis>.01;local cf=cam.CFrame;local TAN=math.tan(math.rad(cam.FieldOfView/2));local v=cam.ViewportSize;local asp=v.X/math.max(1,v.Y)
	foco.Enabled=ve;local fv=LI:FindFirstChild("Foco");if fv then fv.Enabled=not ve end;if vs>=0 then
		local a0=vs;local seg=vsv<2 and vs>=.5 and vs<.56;vs+=d*(seg and .09 or vsv);if a0<.5 and vs>=.5 then local f=vsf;vsf=nil;if f then f() end end;local q1=vs<.5 and sm(0,1,math.clamp(vs*2.2,0,1)) or sm(0,1,math.clamp((vs-.55)*2.22,0,1))
		local di=4;local hh=TAN*di*1.06;local ww=hh*asp*1.03;local sx=2*ww/W;local l=vs>=.5 and 1 or -1;pl.Parent=workspace;local cc=cam.CFrame
		folha(LE,function(p,q2) local x=(q2-p).Unit;local zz=V3(0,-1,0);return cc*CFrame.fromMatrix((p+q2)/2,x,zz:Cross(x),zz),2*hh*B end,vs<.5 and PI*(1-q1) or PI*q1,function(x,y) return V3(x*sx*l-ww*l,0,-y*sx*.55-di)*B end)
		if vsv<2 then tc:set("Capítulo "..J.cap);tc:alfa(1-sm(.42,.5,vs)*(1-sm(.56,.64,vs))) end;if vs>=1 then vs=-1;pl.Parent=nil;tc:alfa(1) end end
	pasta.Parent=ve and workspace or nil;for _,q in G do q.g.Enabled=ve end;if not ve then vitrine(d,false);return end
	if on then local m=J.tela=="capa" and 0 or 1;abr=abr<m and math.min(m,abr+d*1.15) or math.max(m,abr-d*1.15) end
	if k<1 then k=math.min(1,k+d*1.5);if k>=1 then vira=false;monta() end end
	local a=sm(0,1,abr);local e=1-(1-vis)^3;local kk=sm(0,1,k);local th=vira and PI*(sen>0 and kk or 1-kk) or 0;local tab=on and J.tela~="capa" and J.tela~="pausa" and J.tela~="fim"
	local DD=math.max(1.22,(tab and 2.92 or 2.42)/asp)/TAN;local inc=math.rad(21);local base=cf*CFrame.lookAt(V3(0,math.cos(inc)*DD,math.sin(inc)*DD+.04)*B,V3(0,.03,.04)*B,V3(0,0,-1)):Inverse();foco.FocusDistance=DD*B;foco.InFocusRadius=5;veu.CFrame=cf*CF(0,0,-(DD+2.6)*B);veu.Transparency=1-.42*vis
	LIV=base*CF(V3(-1.02*(1-a)-.16*a,-3.2*(1-e),1.2*(1-e))*B)*CFrame.fromEulerAnglesYXZ(.35*(1-e)+.012*math.sin(t*.9),.02*math.sin(t*.6)-.5*(1-e),.010*math.sin(t*.75)-.12*(1-e))
	local esq=LIV*CF(V3(-.02*(1-a),.30*(1-a),0)*B)*ANG(0,0,-PI*(1-a));local la=sm(.1,.9,a);for _,n in {"capaE","frente","mioloE","pagE"} do poe(n,esq) end;for _,n in {"capaD","mioloD","pagD"} do poe(n,LIV) end
	poe("lombada",LIV*CF(V3(-.13*(1-la),.115+(-.042-.115)*la,0)*B)*ANG(0,0,PI*.5*(1-la)))
	for i=1,6 do local s=tab and sm(.75,1,a) or 0;local o=P["aba"..(i-1)];if o then o.p.Transparency=s>.01 and 0 or 1;ax[i]+=((W-.35+.72*s+(ABAS[i]==J.tela and .10 or 0))-ax[i])*math.min(1,d*10);poe("aba"..(i-1),LIV*CF(V3(ax[i],.03,-.80+(i-1)*.298)*B)) end end
	for _,n in FOLHAS do local o=P[n];if o then o.p.Transparency=vira and 0 or 1 end end
	if vira then folha(P,function(p,q2) local x=(q2-p).Unit;return LIV*CFrame.fromMatrix((p+q2)/2,x,V3(-x.Y,x.X,0),V3(0,0,1)),2*B end,th,function(x,y) return V3(x,y,0)*B end) end
	local pro=J.tela~="capa" and abr>.97 and k>=1 and on;for l,q in G do q.g.Enabled=pro;local s=-.06/W;q.p.CFrame=(l<0 and esq or LIV)*CF(V3(l*W/2,.118,0)*B)*ANG(0,0,l*s)*ANG(-PI/2,0,0) end
	vitrine(d,on and k>=1 and abr>.7);if J.tela=="album" then end
	for i,o in po_ do local x,y,z=fr(math.sin(i*12.9)*4375),fr(math.sin(i*78.2)*4375),fr(math.sin(i*37.7)*4375);local u=fr(t*(.05+.06*z)+y);o.p.Position=(base*CF(V3((x-.5)*5.6+.2*math.sin(t+i),.15+u*1.5,(y-.5)*2.8+.2*math.cos(t*.7+i))*B)).Position;local s=(.05+.08*z)*math.sin(u*PI)*B;o.g.Size=UDim2.fromScale(s,s) end
end
-- baixa as páginas antes de precisar delas
task.spawn(function() local l={};for _,n in {"pg_folha","lt_cheia","lt_borda","ic_ad","ic_gatos","ic_mon","ic_roupa","carimbo","patinha","brilho"} do table.insert(l,im(n)) end;for n,q in L.tel do table.insert(l,im(q.e));table.insert(l,im(q.d)) end;pcall(function() CP:PreloadAsync(l) end) end)
end
