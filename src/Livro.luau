-- livro3d.gd e livro.gd: o livro é um objeto 3D de verdade na frente da câmera, com o gato vivo em cima da página
return function(J)
local Da,D,C=J.Da,J.C.D,J.C;local U=J.u;local cor=U.cor;local L=D.livro;local V,V3,CF,ANG=Vector2.new,Vector3.new,CFrame.new,CFrame.Angles;local UI=game:GetService("UserInputService");local LI=game:GetService("Lighting");local CP=game:GetService("ContentProvider")
local cam=workspace.CurrentCamera;local im=J.im;local novo=J.cria;local PI=math.pi;local B=2;local W=1.936;local TI,T2,OU,VE,CR=J.CO.TI,J.CO.T2,J.CO.OU,J.CO.VE,J.CO.CR;local BR=Color3.new(1,1,1)
local pasta=Instance.new("Folder");pasta.Name="Livro3D"
-- o livro é uma peça só, com um esqueleto dentro: capas, lombada, abas e a folha que dobra são ossos do mesmo corpo
local NB=12;local function traz(g,n) local mo=J.MODELOS:FindFirstChild(g);local m=mo and mo:FindFirstChild(n);local q=D.mapa[g][n];if not (m and q) then return nil end;local c=m:Clone();c.CastShadow=false;local o={p=c,q=q,cen=V3(q.c[1],q.c[2],q.c[3]),s=V3(q.s[1],q.s[2],q.s[3]),os={}};c.Size=o.s*B
	local raiz;for _,b in c:GetChildren() do if b:IsA("Bone") then raiz=b end end;if raiz then local rr=raiz.CFrame.Rotation;o.raiz=raiz;o.rr=rr;for _,b in raiz:GetChildren() do if b:IsA("Bone") then local k=string.match(b.Name,"_([^_]+)$");if k then o.os[k]={o=b,r=rr*b.CFrame.Rotation} end end end;raiz.CFrame=CF(-o.cen*B)*rr;o.k=V3(B,1,B) end;return o end
local LV=traz("livro3d","livro");if LV then LV.p.Parent=pasta end;local pl=Instance.new("Folder");pl.Name="FolhaGigante";local LE=traz("livrofolha","folha");if LE then LE.p.Parent=pl end
local function sm(a,b,x) x=math.clamp((x-a)/(b-a),0,1);return x*x*(3-2*x) end
local function ff_(u) return .155*(1-math.exp(-u*13))*(1-.55*u) end
local function dobra(u,th) local x,y=0,0;for i=0,11 do local s=(i+.5)/12*u;local a=th+math.sin(th)*(1.15*(s-.30)*(1-2*th/PI)-.55*(1-s)*(1-s)*math.cos(th));x+=math.cos(a)*u/12;y+=math.sin(a)*u/12 end;return x*W,y*W+ff_(u)*math.cos(th)^2+.012+math.sin(th)*.035*math.sin(th*2)*u end
-- o papel nunca troca de textura: o Roblox baixa textura de peça 3D aos poucos (borrada ou cinza no começo). Tudo que muda é desenhado por cima.
local lp,lc,ln={},{},0;local function mv(p,c) ln+=1;lp[ln]=p;lc[ln]=c end;local function solta() if ln>0 then for i=#lp,ln+1,-1 do lp[i]=nil;lc[i]=nil end;workspace:BulkMoveTo(lp,lc,Enum.BulkMoveMode.FireCFrameChanged);ln=0 end end
local LIV=CF();local inv_;local function poe(n,cf) local q=LV and LV.os[n];if q then q.o.CFrame=inv_*(CF(-LV.cen*B)*LIV:ToObjectSpace(cf)*q.r) end end
-- a folha dobra seguindo a curva do papel; y0 abaixa a folha quando ela está guardada
local function curva(o,inv,cen,ex,ey,th,y0) for i=0,NB do local u=i/NB;local x,y=dobra(u,th);local xa,ya=dobra(math.max(0,u-.04),th);local xb,yb=dobra(math.min(1,u+.04),th);local q=o.os["b"..i];if q then q.o.CFrame=inv*(CF(V3(x*ex,y*ey+y0,0)-cen)*ANG(0,0,math.atan2((yb-ya)*ey,(xb-xa)*ex))*q.r) end end end
local function gigante(base,ex,ey,ez,th) if not LE then return end;local k=V3(ex,1,ez);if (LE.k-k).Magnitude>.01 then LE.k=k;LE.p.Size=V3(LE.s.X*ex,math.max(.05,LE.s.Y*B),LE.s.Z*ez);if LE.raiz then LE.raiz.CFrame=CF(-LE.cen*k)*LE.rr end end;mv(LE.p,base*CF(LE.cen*k));if LE.raiz then curva(LE,LE.raiz.CFrame:Inverse(),LE.cen*k,ex,ey,th,0) end end
local function guarda_folha() pl.Parent=workspace;gigante(CF(0,-60,0),B,B,B,0);solta() end;guarda_folha()
-- ---------- estado, com os nomes do original
local vis,abr,k,sen,vira,t,vs=0,0,1,1,false,0,-1;local vsf,vsv=nil,1.55;J.tela="";J.ver=J.sv.gato;J.mv="pepino";J.rv="";J.prova_=false;local ABAS={"aventura","amigos","gatos","roupas","album","filhotes"};local ORD={"capa","aventura","amigos","sala","gatos","roupas","album","filhotes","caixas","ajuda","pausa","fim"};local ax={0,0,0,0,0,0};local bots={};local mx=0
local veu=J.parte(V3(120,80,.1),CF(0,-90,0),cor("#080414"),pasta);veu.Transparency=.45
-- telas de texto em cima das páginas: letra nítida de verdade
local H3=6.5;local PX,PY=1000,1033;local R=PY*.001642
-- com o livro aberto a câmera fica bem de cima: a página vira um retângulo e o texto é desenhado direto na tela, no tamanho certo, sem passar por textura (era isso que borrava)
local tl=novo("ScreenGui",{Name="LivroTela",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=4,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},J.pg)
local G={};for _,l in {-1,1} do local g=novo("Frame",{BackgroundTransparency=1,Size=UDim2.fromOffset(PX,PY),Name=l<0 and "PgE" or "PgD"},tl);G[l]={g=g,s=novo("UIScale",{},g)} end
local ab_=novo("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Name="Abas"},tl);local abt={};for i,n in {"Aventura","Amigos","Gatos","Roupas","Monstros","Filhotes"} do local f=novo("Frame",{BackgroundTransparency=1,AnchorPoint=V(.5,.5),Size=UDim2.fromOffset(200,50)},ab_);abt[i]={f=f,s=novo("UIScale",{},f)};J.letra(f,{x=0,y=2,w=200,z=34,c=CR,b=cor("#2a1040"),al=1,t=n}) end
local cv;local pag;local velha;local guard={};local ordg={} -- pag: {E,D,b,ch}; as páginas que não mudam ficam guardadas prontas
local corta;local function mostra_pg(p,e,d) corta(p,-1,0,e and 1 or 0);corta(p,1,0,d and 1 or 0) end
local function larga_pg(p) if not p then return end;if p.ch and guard[p.ch]==p then mostra_pg(p,false,false) else p.E:Destroy();p.D:Destroy() end end
local function folha_nova() local p={b={},c={}};for _,q in {{"E",-1},{"D",1}} do local f=novo("Frame",{BackgroundTransparency=1,ClipsDescendants=false,Size=UDim2.fromOffset(PX,PY),ZIndex=2},G[q[2]].g);p[q[1]]=f;p["i"..q[1]]=novo("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(PX,PY)},f) end;return p end
-- mostra só o pedaço da página entre a e b (0 a 1): o texto aparece e some acompanhando a beirada da folha
function corta(p,l,a,b) local k=l<0 and "E" or "D";local f=p[k];a=math.clamp(a,0,1);b=math.clamp(b,0,1);local ch=math.floor(a*400)*1000+math.floor(b*400);if p.c[l]==ch then return end;p.c[l]=ch;local on=b-a>.01;f.Visible=on;if not on then return end;local int=a<=0 and b>=1;f.ClipsDescendants=not int;f.Position=UDim2.fromOffset(a*PX,0);f.Size=UDim2.fromOffset((b-a)*PX,PY);local d_=p["i"..k];d_.Position=UDim2.fromOffset(-a*PX,0)
	local rk="r"..k;if not int or p[rk] then p[rk]=not int;for _,o in d_:GetChildren() do if o:IsA("GuiObject") and (o.Rotation or 0)~=0 then local ap=o.AnchorPoint;local x=o.Position.X.Offset-(ap and ap.X or 0)*o.Size.X.Offset;o.Visible=int or (x>=a*PX-4 and x+o.Size.X.Offset<=b*PX+4) end end end end
local function limpa_pg() larga_pg(pag);larga_pg(velha);pag=nil;velha=nil;bots={} end
local WP=.415/.928*2*PX -- largura útil da página
local function px(x) return (cv==-1 and (.029+x*.415)/.928*2 or (.491+x*.415)/.928*2-1)*PX end
local function py(y) return (.034+y*.79)/.859*PY end
local function bot(id,x,y,w,h) local a=cv==-1 and 0 or .5;table.insert(bots,{id,a+x/PX/2,y/PY,w/PX/2,h/PY}) end
local function gu() return cv==-1 and pag.iE or pag.iD end
local function tt_(x,y,s,z,c,al,w,b) z*=R;return J.letra(gu(),{x=x,y=y-z*1.02,t=s,z=z,c=c,al=al or 0,w=w or PX,b=b}) end -- y = linha de base, como no jogo
local function mao(x,y,s,z,c,w,al,h) return J.mao(gu(),s,z*R*1.08,c,{Position=UDim2.fromOffset(x,y-z*R),Size=UDim2.fromOffset(w,h or z*R*1.4),TextXAlignment=al==1 and Enum.TextXAlignment.Center or al==2 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top}) end
local function ade(n,x,y,z,rot,c,tr) z*=R;return J.ade(gu(),n,{AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(z,z),Rotation=math.deg(rot or 0),ImageColor3=c or BR,ImageTransparency=tr or 0}) end
local function carimbo(id,s,x,y,w,h,z,rot,c) w*=R;h*=R;local i=novo("ImageLabel",{BackgroundTransparency=1,Image=im("carimbo"),AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=math.deg(rot or -.03),ImageColor3=c or BR},gu());local zz=z*R;J.letra(i,{x=0,y=h*.5-zz*.68,t=s,z=zz,c=CR,al=1,w=w});bot(id,x-w/2,y-h/2,w,h) end
local function anelc(x,y,rr,c,g) local f=novo("Frame",{BackgroundTransparency=1,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(rr*2*R,rr*2*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f);novo("UIStroke",{Color=c,Thickness=g*R,Transparency=.2},f) end
local function pata(x,y,z,a) novo("ImageLabel",{BackgroundTransparency=1,Image=im("patinha"),ImageColor3=a and cor("#6a5a78") or BR,ImageTransparency=a or 0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(z*R,z*R)},gu()) end
local function vivo(q,x,y,al,apag,rp) al*=R;local f=novo("Frame",{BackgroundColor3=OU,BackgroundTransparency=.87,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y+al*.02),Size=UDim2.fromOffset(al*.8,al*.8)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f)
	local w=L.ggr;local g=w.l[q];if g then local im_=novo("ImageLabel",{BackgroundTransparency=1,Image=im(g[1]),ImageRectOffset=V(g[2]+2,g[3]+2),ImageRectSize=V(g[4]-4,g[5]-4),AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x+w.cx*al,y+w.cy*al),Size=UDim2.fromOffset(w.w*al,w.h*al),ImageColor3=apag and cor("#2a1840") or BR,ImageTransparency=apag and .1 or 0},gu());if not apag then pag.g3={k=q,l=cv,x=x,y=y+(w.cy+w.h/2)*al,h=w.h*al,im=im_,ro=rp} end end end
-- o gato de verdade em cima da página, respirando e com a roupa que está vestindo; a foto só aparece enquanto a folha vira
local g3;local ch3="";local function tira3() if g3 then g3:some();g3=nil;ch3="" end end
local function gato_vivo(d,on) local q=on and pag and pag.g3;if not q or not q.im.Parent then if g3 then tira3() end;return end
	local ro=q.ro or J.sv.roupa[q.k] or {};local s=q.k;for _,l in {"cab","ros","pes","cos"} do s..="/"..tostring(ro[l]) end;local e=q.h/PY*2*B/H3
	if s~=ch3 then tira3();ch3=s;g3=J.gato(q.k,e,ro,pasta);g3.sb.Transparency=1 end;if q.im.Visible then q.im.Visible=false end
	local x=(q.l<0 and -W or 0)+q.x/PX*W;local z=-1+q.y/PY*2;local o=(LIV*V3(x*B,.62*B*e,z*B));J.move_tr(CFrame.fromMatrix(o,LIV.Rotation*V3(1,0,0),LIV.Rotation*V3(0,0,-1),LIV.Rotation*V3(0,1,0)));g3:passo(d,V(0,0),.42*math.sin(t*.7),{});J.move_tr(nil);J.descarrega() end
local AZ,RX,AM=Color3.new(.35,.75,1),Color3.new(.7,.62,.85),Color3.new(1,.85,.45)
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
	local s=J.sv;local pt=s.ponto;cv=-1;titulo(.13,"Aventura");mao(px(.08),py(.25),(s.fim or 0)<2 and "Oito andares, e uma lembrança que falta. Seu Bigode já desceu na frente." or "A história terminou, mas a casa continua. Quantos andares você aguenta?",28,TI,WP*.84,1,130*R)
	if not pt then carimbo("comecar","Começar",px(.5),py(.57),380,132,62) else carimbo("continua",s.fim==1 and "Voltar" or "Continuar",px(.5),py(.50),360,112,50);carimbo("comecar","Começar de novo",px(.5),py(.645),270,68,26,.02,RX) end
	carimbo("amigos",J.am.dentro() and "Voltar para a turma" or "Jogar com amigos",px(.5),py(.80),344,84,32,.015,AM)
	mao(px(0),py(.945),s.cap>0 and (pt and "Parou no capítulo "..pt.cap..".   " or "").."Recorde: "..s.cap or "Boa sorte, bichano!",28,T2,WP,1)
	cv=1;local D_=Da.GATOS[s.gato];tt_(px(0),py(.12),"Seu gato",44,TI,1,WP);vivo(s.gato,px(.5),py(.39),360);tt_(px(0),py(.765),D_.n,46,cor(D_.c):Lerp(Color3.new(),.35),1,WP)
	carimbo("gatos","Trocar gato",px(.27),py(.85),224,76,27,.02,AZ);carimbo("roupas","Vestir",px(.75),py(.85),184,76,27,-.02,Color3.new(1,.6,1))
	for _,q in {{"som","Som: "..(s.som and "sim" or "não"),.16},{"ajuda","Como joga",.5},{"vib","Vibrar: "..(s.vib and "sim" or "não"),.84}} do local x,y=px(q[3]),py(.96);mao(x-90*R,y,q[2],26,T2,180*R,1);novo("Frame",{BackgroundColor3=T2,BackgroundTransparency=.5,BorderSizePixel=0,Position=UDim2.fromOffset(x-52*R,y+7*R),Size=UDim2.fromOffset(104*R,2*R)},gu());bot(q[1],x-95*R,y-34*R,190*R,52*R) end
end
local function item(x,y,ic,z,rot,t,c,d) ade(ic,px(x+.11),py(y+.06),z,rot);tt_(px(x+.25),py(y+.035),t,29,c);mao(px(x+.25),py(y+.085),d,23,TI,WP*.74,0,110*R) end
function PG.ajuda()
	cv=-1;titulo(.11,"Como joga");for _,q in {{.18,"Polegar esquerdo anda","Encoste em qualquer lugar da metade esquerda e arraste.","erva"},{.38,"Botão de ataque","Segure para continuar batendo. O gato mira sozinho no monstro mais perto.","unhas"},{.58,"Bomba","Machuca todo mundo por perto e abre paredes suspeitas.","bomba"},{.78,"Truque","Golpe especial. Recarrega limpando salas.","truque"}} do item(0,q[1],q[4],104,-.05,q[2],VE,q[3]) end;carimbo("tutorial","Fazer o tutorial",px(.5),py(.965),290,66,26,.01)
	cv=1;for _,q in {{.02,"Limpe a sala","As portas só abrem quando não sobra monstro.","caveira"},{.22,"Tesouro e adesivos","Cada adesivo muda seu gato, e eles se somam.","coroa"},{.42,"Loja","Custa uma chave para entrar. Encoste no que quiser comprar.","loja"},{.62,"Sala secreta","Todo andar tem uma escondida. Exploda a parede certa.","segredo"},{.82,"Chefe","Vença e desça para o próximo capítulo.","coracao"}} do item(0,q[1],q[4],98,.05,q[2],cor("#2a7ab8"),q[3]) end
end
local function ficha_gato(D_,q)
	cv=1;vivo(q,px(.20),py(.185),262);tt_(px(.44),py(.10),D_.n,48,TI);mao(px(.44),py(.165),"Elemento: "..D_.el,26,cor(D_.c):Lerp(Color3.new(),.35),WP*.56);mao(px(.44),py(.22),D_.d,24,T2,WP*.54,0,130*R)
	for j,b in {{"Dano",D_.dmg/D_.cad/40},{"Pressa",(D_.vel-3.4)/2},{"Alcance",math.min(1,D_.alc/9)}} do j-=1;mao(px(.08),py(.42+j*.062),b[1],25,TI,WP*.3);local n=math.floor(math.clamp(b[2],.2,1)*5+.5);for l=0,4 do pata(px(.40+l*.085),py(.409+j*.062),32,l>=n and .5 or nil) end end
	mao(px(.84),py(.42),"Vida",25,TI,WP*.2);tt_(px(.84),py(.485),tostring(D_.vid),40,VE)
	local f=novo("Frame",{BackgroundColor3=cor("#ffe6b0"),BorderSizePixel=0,Position=UDim2.fromOffset(px(.03),py(.586)),Size=UDim2.fromOffset(WP*.94,PY/.859*.226)},gu());novo("UICorner",{CornerRadius=UDim.new(0,16*R)},f);novo("UIStroke",{Color=OU,Thickness=2.5*R,Transparency=.2},f)
	tt_(px(.07),py(.638),D_.an,28,VE);mao(px(.07),py(.677),D_.ad_ or D_.ad or "",22,TI,WP*.86,0,70*R);tt_(px(.07),py(.768),"Truque: "..D_.tn,28,cor("#2a7ab8"));mao(px(.07),py(.807),D_.td,22,TI,WP*.86,0,70*R)
	carimbo("eq",J.sv.gato==q and "Jogando com ele" or "Jogar com ele",px(.5),py(.925),300,84,J.sv.gato==q and 30 or 34,-.015)
end
function PG.gatos()
	cv=-1;titulo(.11,"Gatos");for i,q in Da.ORD_GATOS do i-=1;local x,y=px(.125+.25*(i%4)),py(.255+.275*(i//4));local t_=tem(J.sv.gatos,q);local v=J.ver==q;ade("g_"..q,x,y,v and 164 or 142,i%2==0 and .05 or -.05,t_ and BR or cor("#3d265c"),t_ and 0 or .38);if v then anelc(x,y+4*R,80,VE,4) end;if not t_ then tt_(x-40*R,y+16*R,"?",46,CR,1,80*R) end;mao(x-80*R,y+90*R,t_ and Da.GATOS[q].n or "???",23,TI,160*R,1);if J.sv.gato==q then pata(x+50*R,y-50*R,40) end;bot("v_"..q,x-76*R,y-76*R,152*R,170*R) end
	mao(px(0),py(1.025),#J.sv.gatos.." de "..#Da.ORD_GATOS.." gatos",25,T2,WP,1)
	if tem(J.sv.gatos,J.ver) then ficha_gato(Da.GATOS[J.ver],J.ver) else cv=1;local o=Da.GATOS[J.ver].onde or 9;vivo(J.ver,px(.2),py(.185),262,true);tt_(px(.44),py(.12),"Quem será?",44,TI);mao(px(.08),py(.52),"Tem um gato perdido lá embaixo.\n\n"..(o<9 and "Vença o chefe do capítulo "..o.." para soltar ele." or "Dizem que ele só aparece para quem termina a história."),30,TI,WP*.84,1,240*R) end
end
function PG.roupas()
	local s=J.sv;local g=s.gato;local ro=s.roupa[g] or {};cv=-1;titulo(.09,"Guarda-roupa")
	for i,q in Da.ORD_ROUPA do i-=1;local Q=Da.ROUPA[q];local x,y=px(.1+.2*(i%5)),py(.225+.172*(i//5));local t_=tem(s.tem,q);local on=ro[Q.s]==q
		if on then local f=novo("Frame",{BackgroundColor3=cor("#ffcf5a"),BackgroundTransparency=.45,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(100*R,100*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f) end;if J.rv==q then anelc(x,y,54,VE,4) end
		ade(q,x,y,J.rv==q and 112 or 100,.05*(i%3-1),t_ and BR or cor("#9e8cad"),t_ and 0 or .2);if not t_ then ade("moeda",x-17*R,y+39*R,26);tt_(x-3*R,y+49*R,tostring(Q.p),24,s.cofre<Q.p and VE or cor("#2a7a3a"),0,80*R,CR) end;if on then pata(x+38*R,y-34*R,30) end;bot("r_"..q,x-54*R,y-50*R,108*R,100*R) end
	ade("moeda",px(.64),py(.945)-10*R,44);tt_(px(.70),py(.945),s.cofre.." guardadas",27,TI)
	cv=1;tt_(px(0),py(.10),Da.GATOS[g].n,42,cor(Da.GATOS[g].c):Lerp(Color3.new(),.35),1,WP);local vz=table.clone(ro);if J.rv~="" and J.prova_ then vz[Da.ROUPA[J.rv].s]=J.rv end;vivo(g,px(.5),py(.425),400,false,vz);local n=0;for _,l in {"cab","ros","pes","cos"} do if vz[l] then ade(vz[l],px(.88),py(.22+n*.13),92,.05);n+=1 end end
	if J.rv=="" then mao(px(.1),py(.79),"Toque numa roupa para provar.\nAs moedas que você acha nas salas ficam guardadas aqui.",26,T2,WP*.8,1,150*R);return end
	local Q=Da.ROUPA[J.rv];tt_(px(0),py(.755),Q.n,36,TI,1,WP);mao(px(0),py(.812),Q.d,24,T2,WP,1);local t_=tem(s.tem,J.rv);local on=ro[Q.s]==J.rv;carimbo(not t_ and "compra" or on and "tira" or "veste",not t_ and "Comprar por "..Q.p or on and "Tirar" or "Vestir",px(.5),py(.915),330,88,34,.015,(not t_ and s.cofre<Q.p) and cor("#9e94ad") or on and cor("#b39ed9") or BR)
end
function PG.filhotes()
	local s=J.sv;local F=J.fil;J.fv=J.fv or "laranjinha";local v=J.fv;local vk,vo=F.le(v);cv=-1;titulo(.09,"Filhotes")
	for i,q in Da.ORD_FILHO do i-=1;local x,y=px(.1+.2*(i%5)),py(.215+.178*(i//5));local a,b=s.fi[q] or 0,s.fo[q] or 0;local C=cor(Da.RAR[Da.FILHO[q].r].c)
		local f=novo("Frame",{BackgroundColor3=C,BackgroundTransparency=a+b>0 and .55 or .85,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(98*R,98*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f);if vk==q then anelc(x,y,54,VE,4) end
		if a+b>0 then ade((a==0 and "fo_" or "fi_")..q,x,y,vk==q and 116 or 104) else ade("fi_"..q,x,y,96,0,cor("#3a2458"),.35);tt_(x-40*R,y+15*R,"?",40,CR,1,80*R) end
		if a>1 then tt_(x+4*R,y+50*R,"x"..a,25,TI,1,60*R,CR) end;if b>0 then ade("fo_"..q,x-36*R,y+34*R,42) end;bot(a+b>0 and "fv_"..(a==0 and q.."*" or q) or "fv_"..q,x-52*R,y-52*R,104*R,104*R) end
	mao(px(0),py(.965),F.descob().." de "..#Da.ORD_FILHO,25,T2,WP*.3,1);local n=F.caixas();carimbo("caixas",n>0 and "Abrir caixinhas ("..n..")" or "Caixinhas",px(.66),py(.955),300,70,28,.012,AM)
	cv=1;local Q=Da.FILHO[vk];local n1=F.tem(v);local Ra=Da.RAR[Q.r];local C=cor(vo and "#e0a010" or Ra.c):Lerp(Color3.new(),.2)
	local f=novo("Frame",{BackgroundColor3=C,BackgroundTransparency=.78,BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(px(.5),py(.27)),Size=UDim2.fromOffset(300*R,300*R)},gu());novo("UICorner",{CornerRadius=UDim.new(1,0)},f)
	if n1==0 then ade("fi_"..vk,px(.5),py(.27),300,0,cor("#3a2458"),.3);tt_(px(0),py(.60),"Quem será?",44,TI,1,WP);tt_(px(0),py(.655),Ra.n,28,C,1,WP);mao(px(.1),py(.72),"Este mora em alguma caixinha. Você acha caixinhas nas salas, com os chefes, ou com o Seu Bigode.",27,T2,WP*.8,1,150*R);return end
	ade((vo and "fo_" or "fi_")..vk,px(.5),py(.27),330);tt_(px(0),py(.545),Q.n..(vo and " de ouro" or ""),44,TI,1,WP);tt_(px(0),py(.595),Ra.n.."   rende "..F.rende(v).." por hora",27,C,1,WP);mao(px(.06),py(.655),Q.d,25,T2,WP*.88,1,80*R)
	local ca,sg=tem(s.mora,v),tem(s.seg,v);carimbo("f_casa",ca and "Tirar da casa" or #s.mora<s.vg and "Morar na casa" or "Casa cheia",px(.27),py(.79),232,74,27,.015,ca and RX or #s.mora<s.vg and AZ or cor("#9e94ad"));carimbo("f_seg",sg and "Deixar em casa" or #s.seg<3 and "Levar comigo" or "Já tem 3 com você",px(.74),py(.79),232,74,26,-.015,sg and RX or #s.seg<3 and Color3.new(1,.6,1) or cor("#9e94ad"))
	if not vo then local a=s.fi[vk] or 0;if a>=3 then carimbo("f_ouro","Juntar 3 e fazer dourado",px(.5),py(.915),390,78,29,.01,AM) else mao(px(0),py(.915),"Junte 3 iguais para fazer um dourado ("..a.." de 3)",24,T2,WP,1) end end
	if (s.fi[vk] or 0)>0 and (s.fo[vk] or 0)>0 then carimbo("fv_"..(vo and vk or vk.."*"),vo and "Ver normal" or "Ver dourado",px(.86),py(.06),150,48,19,.03,vo and RX or AM) end
end
function PG.caixas()
	local s=J.sv;local F=J.fil;cv=-1;titulo(.09,"Caixinhas")
	for i,q in Da.ORD_CAIXA do local Q=Da.CAIXA[q];local y=.25+(i-1)*.265;local n=s.cx[q] or 0;ade("fi_"..q,px(.15),py(y),150);tt_(px(.32),py(y-.075),Q.n,31,TI,0,WP*.66);local o="";for r=1,5 do if Q.o[r]>0 then o..=(o=="" and "" or ", ")..Da.RAR[r].m.." "..(string.gsub(tostring(Q.o[r]/10),"%.",",")).."%" end end;mao(px(.32),py(y-.035),o,19,T2,WP*.68,0,60*R)
		if n>0 then carimbo("ab_"..q,"Abrir ("..n..")",px(.47),py(y+.085),176,62,27,.01) end;carimbo("cp_"..q,"Comprar "..Q.p,px(n>0 and .82 or .60),py(y+.085),n>0 and 172 or 230,62,n>0 and 23 or 27,-.01,s.cofre<Q.p and cor("#9e94ad") or AZ) end
	ade("moeda",px(.36),py(.965)-9*R,42);tt_(px(.42),py(.965),s.cofre.." guardadas",27,TI)
	cv=1;titulo(.09,"Sua casinha");ade("fi_casa",px(.5),py(.25),230);local n=F.junto();mao(px(0),py(.425),#s.mora.." de "..s.vg.." vagas, rendendo "..F.taxa().." moedas por hora",25,TI,WP,1)
	for i=1,8 do local x,y=px(.14+.24*((i-1)%4)),py(.535+.145*((i-1)//4));local id=s.mora[i];if id then local k_,o=F.le(id);ade((o and "fo_" or "fi_")..k_,x,y,100);bot("fv_"..id,x-50*R,y-50*R,100*R,100*R) else anelc(x,y,40,i<=s.vg and OU or T2,3);if i>s.vg then mao(x-50*R,y+8*R,"trancada",17,T2,100*R,1) end end end
	mao(px(.05),py(.775),"Eles juntam moedas até 8 horas, mesmo com o jogo fechado.",22,T2,WP*.9,1,60*R)
	if n>0 then carimbo("f_pega","Pegar "..n.." moedas",px(.5),py(.865),320,76,30,.01,AM) end;local p=F.vaga();if p then carimbo("f_vaga","Mais uma vaga por "..p,px(.5),py(.96),320,62,25,-.01,s.cofre<p and cor("#9e94ad") or AZ) end;carimbo("filhotes","Coleção",px(.88),py(.05),140,50,22,.03,RX)
end
function PG.album()
	cv=-1;titulo(.09,"Álbum de monstros");local n=0;local L_={};for _,q in Da.ORD_MON do table.insert(L_,q) end;for _,q in Da.ORD_BOSS do table.insert(L_,q) end
	for i,q in L_ do i-=1;local x,y=px(.085+.166*(i%6)),py(.21+.133*(i//6));local t_=tem(J.sv.alb,q);if t_ then n+=1 end;ade(q,x,y,J.mv==q and 116 or 100,.05*(i%3-1),t_ and BR or cor("#52336b"),t_ and 0 or .45);if not t_ then tt_(x-40*R,y+18*R,"?",44,CR,1,80*R) end;bot("m_"..q,x-45*R,y-45*R,90*R,90*R) end
	mao(px(0),py(1.02),n.." de "..#L_.." colados",26,T2,WP,1);cv=1;local q=J.mv;if not (Da.MON[q] or Da.BOSS[q]) then q="pepino" end;local t_=tem(J.sv.alb,q);local Q=Da.MON[q] or Da.BOSS[q];ade(q,px(.5),py(.33),380,0,t_ and BR or cor("#4d336b"),t_ and 0 or .4);if not t_ then tt_(px(0),py(.38),"?",130,CR,1,WP) end
	tt_(px(0),py(.70),t_ and Q.n or "Quem será?",46,TI,1,WP);mao(px(.1),py(.775),t_ and Q.d or "Vença esse monstro para colar o adesivo dele aqui.",28,T2,WP*.8,1,110*R);if Da.BOSS[q] then mao(px(0),py(.95),"Chefe de capítulo",26,VE,WP,1) end
end
function PG.amigos()
	local A=J.am;local dentro=A.dentro();local don=A.sou();local n=0;for _ in A.jog do n+=1 end;cv=-1
	if not dentro then titulo(.11,"Com amigos");mao(px(.08),py(.23),"Na praça, pise num círculo de turma e espere os outros pisarem também. A contagem começa sozinha.",28,TI,WP*.84,1,150*R)
		mao(px(.08),py(.47),"Ou crie uma turma aqui e chame quem você quiser.",28,TI,WP*.84,1,110*R);carimbo("mp_entra","Criar turma",px(.5),py(.68),340,104,42);carimbo("mp_chama","Chamar amigos",px(.5),py(.86),300,80,30,.015,AZ);if A.tav>0 then mao(px(0),py(1.01),A.aviso,24,VE,WP,1) end
		cv=1;titulo(.11,"Turmas daqui");if #A.tur==0 then mao(px(.08),py(.42),"Nenhuma turma aberta neste servidor.",28,T2,WP*.84,1,110*R) end
		for i,q in A.tur do if i>5 then break end;local y=.24+(i-1)*.155;tt_(px(.04),py(y),q.n,30,TI,0,WP*.56);mao(px(.04),py(y+.055),q.q.." de 4 gatos"..(q.cap>0 and ", capítulo "..q.cap or ", na praça"),22,T2,WP*.58);if q.q<4 then carimbo("mp_e_"..q.id,"Entrar",px(.80),py(y+.02),168,60,27,.01) else mao(px(.62),py(y+.03),"cheia",25,T2,WP*.34,1) end end;return end
	titulo(.11,don and "Sua turma" or "Turma de "..A.nome())
	for i=1,4 do local x,y=px(.27+.46*((i-1)%2)),py(.335+.385*((i-1)//2));local f=A.jog[i]
		if f then local g=Da.GATOS[f.g] and f.g or "caramelo";ade("g_"..g,x,y,158,i%2==1 and -.04 or .04);mao(x-150*R,y+104*R,f.n,28,cor(Da.GATOS[g].c):Lerp(Color3.new(),.45),300*R,1);if i==A.chefe then pata(x-56*R,y-58*R,44) end;if i==A.eu then mao(x-140*R,y+130*R,"você",21,T2,280*R,1) end
		else anelc(x,y,62,T2,3);mao(x-90*R,y+8*R,"livre",25,T2,180*R,1) end end
	mao(px(0),py(1.01),A.tav>0 and A.aviso or n.." de 4 gatos",24,A.tav>0 and VE or T2,WP,1);cv=1
	local k=J.sv.gato;vivo(k,px(.5),py(.20),236);tt_(px(0),py(.437),Da.GATOS[k].n,38,cor(Da.GATOS[k].c):Lerp(Color3.new(),.35),1,WP);carimbo("gatos","Trocar gato",px(.5),py(.50),214,64,25,.02,AZ)
	if don then carimbo("mp_novo","Começar",px(.5),py(.645),320,96,43);if J.sv.pontom then carimbo("mp_cont","Continuar do capítulo "..J.sv.pontom.cap,px(.5),py(.785),370,72,25,.015,AM) end
	else mao(px(.08),py(.66),A.cap>0 and "Entrando na partida..." or "Esperando "..A.nome().." começar...",30,TI,WP*.84,1,120*R) end
	carimbo("mp_chama","Chamar amigos",px(.27),py(.93),250,66,23,.015,AZ);carimbo("mp_sai","Sair da turma",px(.75),py(.93),230,66,23,-.015,cor("#b39ed9"))
end
function PG.pausa()
	cv=-1;titulo(.11,J.fug.eh() and "Fuga" or J.tut.eh() and "Tutorial" or "Capítulo "..J.cap);mao(px(0),py(.21),J.R and J.R.nome or "",26,T2,WP,1);local w,h=WP*.84,PY/.859*.29;local m=novo("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(px(.08),py(.25)),Size=UDim2.fromOffset(w,h)},gu());J.mapa_ui(m,w,h,44*R,true)
	carimbo("segue","Continuar",px(.5),py(.70),320,108,46);carimbo("larga","Voltar para a praça",px(.5),py(.86),270,76,28,.02,cor("#b39ed9"));mao(px(0),py(.985),"Som: "..(J.sv.som and "sim" or "não").." (toque para mudar)",24,T2,WP,1);bot("som",px(.1),py(.94),WP*.8,50*R);cv=1;lista_ad("Você ainda não tem nenhum. Ache a sala do tesouro!")
end
function PG.fim()
	if J.fug.eh() and J.fug.pre then local q=J.fug.pre;cv=-1;titulo(.14,"O Aspirador venceu");tt_(px(0),py(.33),J.fug.hora(q.t),100,VE,1,WP);mao(px(0),py(.43),q.novo and "NOVO RECORDE!" or "Recorde: "..J.fug.hora(J.sv.fug or 0),32,OU,WP,1);mao(px(.08),py(.52),"Ele chegou no nível "..q.nv..". Você ganhou "..q.m.." moedas"..(q.cx and " e uma caixinha!" or ". Aguente 50 segundos para ganhar uma caixinha."),28,TI,WP*.84,1,130*R)
		if J.am.cli then mao(px(.08),py(.77),"Esperando "..J.am.nome().." começar de novo...",30,TI,WP*.84,1,120*R) else carimbo("continua","De novo!",px(.5),py(.77),340,120,54) end;mao(px(0),py(.965),"voltar para a praça",27,T2,WP,1);bot("casa",px(.1),py(.915),WP*.8,56*R);cv=1;lista_ad("Nenhum adesivo ainda.");return end
	cv=-1;titulo(.14,"Você caiu...");tt_(px(0),py(.33),"Capítulo "..J.cap,78,VE,1,WP);mao(px(0),py(.42),J.rec_novo and "NOVO RECORDE!" or "mas gato cai de pé",30,OU,WP,1);mao(px(.08),py(.51),string.format("Quem estragou tudo: %s.\n%d monstros em %d salas, %d min %02d s.",J.fim_por,J.mortos,J.salas,J.tempo//60,J.tempo%60),27,TI,WP*.84,1,130*R)
	if J.am.cli then mao(px(.08),py(.77),"Todos caíram. Esperando "..J.am.nome().." levantar a turma...",30,TI,WP*.84,1,120*R) else carimbo("continua","Levantar",px(.5),py(.77),340,120,54) end;mao(px(0),py(.965),"voltar para a praça",27,T2,WP,1);bot("casa",px(.1),py(.915),WP*.8,56*R);cv=1;lista_ad("Nenhum adesivo ainda.");if J.presente then mao(px(0),py(1.03),"Presente do Seu Bigode: "..Da.AD[J.presente].n,25,VE,WP,1) end
end
local function chave(n) local s=J.sv;if n=="aventura" then return table.concat({"av",s.gato,tostring(s.ponto and s.ponto.cap),tostring(s.cap),tostring(s.som),tostring(s.vib),tostring(s.fim),tostring(J.am.dentro())},"/") elseif n=="ajuda" then return "aj" elseif n=="gatos" then return "ga/"..J.ver.."/"..s.gato.."/"..#s.gatos end end
local function faz_pg(n) -- devolve a página pronta e escondida
	local c=chave(n);local p=c and guard[c];if p then local i=table.find(ordg,c);if i then table.remove(ordg,i) end;table.insert(ordg,c);return p end
	p=folha_nova();p.E.Visible=false;p.D.Visible=false;local a,b=pag,bots;pag=p;bots=p.b;if PG[n] then PG[n]() end;pag=a;bots=b
	if c then p.ch=c;guard[c]=p;table.insert(ordg,c);if #ordg>7 then for i,k_ in ordg do local v=guard[k_];if v~=p and v~=pag and v~=velha then guard[k_]=nil;table.remove(ordg,i);v.E:Destroy();v.D:Destroy();break end end end end;return p end
-- ---------- trocar de página
local prox
local function pronto() return J.tela~="" and k>=1 and (J.tela=="capa" or abr>.96) and vis>.9 end;J.livro_pronto=pronto
local function monta() local n=J.tela;local p=n~="capa" and n~="" and faz_pg(n) or nil;if p~=pag then larga_pg(pag);pag=p end;if velha and velha~=p then larga_pg(velha) end;velha=nil;bots=p and p.b or {};if p then mostra_pg(p,true,true) end end
function J.prepara_livro() for _,n in {"ajuda","gatos","aventura"} do faz_pg(n);task.wait() end end
J.remonta=monta
function J.abre(n)
	J.som("pagina",-2);if J.solta_dedos then J.solta_dedos() end;if n=="pausa" then J.pausado=true end
	if J.tela=="" or J.tela=="capa" or vis<.3 then if vis<.05 then abr=0 end;J.tela=n;k=1;vira=false;monta();return end
	if n==J.tela then monta();return end
	sen=(table.find(ORD,n) or 1)>=(table.find(ORD,J.tela) or 1) and 1 or -1;J.tela=n;if velha then larga_pg(velha) end;velha=pag;pag=nil;local p=faz_pg(n);if p==velha then velha=nil end;pag=p;bots=p.b;mostra_pg(p,false,false);k=0;vira=true
end
function J.fecha() J.tela="";J.pausado=false;limpa_pg() end
function J.casa() if J.am.on then J.am.sai() end;J.pausado=false;J.fecha();J.fundo();J.toca("m1");J.conta() end
local BG={"Já voltou? O chá nem esfriou.","Gato que cai de pé também cansa. Senta um pouco.","Tem uma porta lá embaixo que ninguém abre. Eu não abriria.","Você lembra de como chegou aqui? Pois é. Ninguém lembra.","Todo mundo aqui está esperando alguém. Até eu.","Cuidado com o Aspirador. Ele nunca está cheio.","Ontem ouvi uma menina chamar um nome lá em cima. Era o seu?","Nove vidas parece muito, até você começar a contar.","A dona da casa de baixo usa preto e não gosta de visita.","Se achar uma página rasgada, guarda. Eu não consigo mais ler.","Um dia eu desci também. Foi por isso que fiquei velho.","Ela disse que já vinha. Faz tempo. Mas ela disse."}
function J.conta() local s=J.sv;s.bg=(s.bg or 0)%#BG+1;J.am.diz("Seu Bigode: "..BG[s.bg]);J.am.tav=8;J.salva() end
function J.vira_sala(f,v) vs=0;J.folha=v<2 and 2 or 1;vsf=f;vsv=v;J.som("pagina",-6) end
local tc=J.letra(J.gui,{pos=UDim2.new(.5,0,.5,-52),anc=V(.5,0),w=1200,z=128,c=TI,al=1,zi=9});tc:alfa(1);local tc2=J.letra(J.gui,{pos=UDim2.new(.5,0,.5,-128),anc=V(.5,0),w=700,z=58,c=J.CO.VE,al=1,zi=9});tc2:alfa(1)
function J.clica(id)
	local s=J.sv
	if id=="capa" then J.som("pagina",-2);J.fecha();if J.fil.caixas()>0 and not J.tut.precisa() then J.am.diz("Você tem uma caixinha para abrir! Procure o Seu Bigode.") end elseif id=="praca" then J.som("ui");J.fecha() elseif id=="comecar" or id=="continua" then if J.am.cli then return end;if id=="comecar" and s.fim==1 then s.fim=0 end;J.som("miau",-2);J.fecha();J.rec_novo=false;s.ini=true;if J.am.on then J.fase="vira";J.vira_sala(J.continua,1.55);return end;if J.am.dentro() then J.am.sai() end;local tu=id=="comecar" and J.tut.precisa();if id=="comecar" then s.ponto=nil end;J.fase="vira";J.vira_sala(tu and J.tut.novo or id=="comecar" and J.novo or J.continua,1.55)
	elseif id=="mp_entra" then J.som("ui");J.am.entra() elseif string.sub(id,1,5)=="mp_e_" then J.som("ui");J.am.entra(tonumber(string.sub(id,6))) elseif id=="mp_sai" then J.som("ui");J.am.sai()
	elseif J.fil.clica(id) then return
	elseif id=="mp_chama" then J.som("ui");task.spawn(function() local SO=game:GetService("SocialService");local p=game:GetService("Players").LocalPlayer;local ok,pode=pcall(function() return SO:CanSendGameInviteAsync(p) end);if ok and pode then pcall(function() SO:PromptGameInvite(p) end) else J.am.diz("O Roblox não deixou abrir o convite aqui.");if J.tela=="amigos" then monta() end end end)
	elseif id=="mp_novo" or id=="mp_cont" then s.ini=true;J.am.comeca(id=="mp_cont")
	elseif id=="tutorial" then if J.am.on or J.am.dentro() or J.fase~="praca" then J.som("aviso",-6,.7);J.am.diz("Volte para a praça e saia da turma para fazer o tutorial");J.fecha();return end;J.som("miau",-2);J.fecha();J.tut.volta=true;J.fase="vira";J.vira_sala(J.tut.novo,1.55)
	elseif id=="segue" then J.fecha();J.som("ui") elseif id=="larga" or id=="casa" then J.casa()
	elseif id=="som" then s.som=not s.som;J.salva();J.toca(J.fase=="praca" and "m1" or "m2");J.som("ui");monta() elseif id=="vib" then s.vib=not s.vib;J.salva();J.som("ui");monta()
	elseif id=="eq" then s.gato=J.ver;J.salva();J.am.diz_ficha();J.som("miau",-2);J.abre(J.am.dentro() and "amigos" or "aventura")
	elseif id=="compra" then local Q=Da.ROUPA[J.rv];if s.cofre<Q.p then J.som("aviso",-6,.7);return end;s.cofre-=Q.p;table.insert(s.tem,J.rv);J.som("poder",-3);J.clica("veste")
	elseif id=="veste" or id=="tira" then local l=Da.ROUPA[J.rv].s;s.roupa[s.gato]=s.roupa[s.gato] or {};s.roupa[s.gato][l]=id=="veste" and J.rv or nil;if id=="tira" then J.prova_=false end;J.salva();J.am.diz_ficha();J.som("miau",-5,1.4);monta()
	else local p,r=string.sub(id,1,2),string.sub(id,3)
		if p=="v_" then J.ver=r;if tem(s.gatos,r) then s.gato=r;J.salva();J.am.diz_ficha() end;J.som("miau",-7,1.3);monta() elseif p=="r_" then J.rv=r;J.prova_=true;J.som("ui",-4);monta() elseif p=="m_" or p=="a_" then J.mv=r;J.som("ui",-4);monta()
		else if id=="roupas" then J.rv="";J.prova_=false elseif id=="gatos" then J.ver=s.gato end;if id~=J.tela then J.abre(id) end end end
end
function J.toca_livro(o,dr) -- raio da câmera até a página, igual ao original
	if not pronto() then return "" end;if J.tela=="capa" then return "capa" end;o=LIV:PointToObjectSpace(o);dr=LIV:VectorToObjectSpace(dr);if math.abs(dr.Y)<1e-4 then return "" end;local q=(o+dr*((.128*B-o.Y)/dr.Y))/B
	if ABAS and J.tela~="pausa" and J.tela~="fim" then for i,a in ABAS do if math.abs(q.X-ax[i])<.40 and math.abs(q.Z-(-.80+(i-1)*.298))<.148 and q.X>W-.02 then return a end end end
	local x,y=q.X/W*.5+.5,q.Z*.5+.5;for i=#bots,1,-1 do local b=bots[i];if x>=b[2] and x<=b[2]+b[4] and y>=b[3] and y<=b[3]+b[5] then return b[1] end end;return ""
end
UI.InputBegan:Connect(function(i) if J.tela=="" or J.fil.ocupado() or not (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then return end;local g=game:GetService("GuiService"):GetGuiInset();local y=cam:ScreenPointToRay(i.Position.X,i.Position.Y);local id=J.toca_livro(y.Origin,y.Direction);if id~="" then J.clica(id) end end)
local po_={};for i=1,12 do local p=J.parte(V3(.05,.05,.05),CF(),nil,pasta);p.Transparency=1;po_[i]={p=p,g=novo("BillboardGui",{Size=UDim2.fromScale(.1,.1),LightInfluence=0},p)};novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=im("brilho"),ImageColor3=cor(i%3>0 and "#ffdf9a" or "#c8a0ff")},po_[i].g) end
local function fr(x) return x-math.floor(x) end
local dd_,lx_;
local abs_,max_,min_=math.abs,math.max,math.min;local function s_fim() return J.sv.fim or 0 end
local LUZ_=game:GetService("Lighting");local lon=false
function J.quadro_livro(d)
	local la=J.tela~="" and J.fase~="cine";if la~=lon and J.lb then lon=la;local q=J.lb;LUZ_.Ambient=la and q.a:Lerp(Color3.new(1,.98,.95),.86) or q.a;LUZ_.OutdoorAmbient=LUZ_.Ambient;LUZ_.Brightness=la and math.max(q.b*.62,1.1) or q.b end -- com o livro aberto, luz boa para ler
	d=math.min(d,.05);t+=d;local on=J.tela~="";vis=on and math.min(1,vis+d*2.6) or math.max(0,vis-d*4.5);local ve=vis>.01;local cf=cam.CFrame;local TAN=math.tan(math.rad(cam.FieldOfView/2));local v=cam.ViewportSize;local asp=v.X/math.max(1,v.Y)
	if vs>=0 then
		local a0=vs;local seg=vsv<2 and vs>=.5 and vs<.56;vs+=d*(seg and .045 or vsv);if a0<.5 and vs>=.5 then local f=vsf;vsf=nil;if f then f() end end;local q1=vs<.5 and sm(0,1,math.clamp(vs*2.2,0,1)) or sm(0,1,math.clamp((vs-.55)*2.22,0,1))
		local di=4;local hh=TAN*di*1.13;local ww=hh*asp*1.03;local sx=2*ww/W;local l=vs>=.5 and 1 or -1;pl.Parent=workspace;local cc=cam.CFrame
		gigante(cc*CFrame.fromMatrix(V3(-ww*l,0,-di)*B,V3(l,0,0),V3(0,0,l),V3(0,-1,0)),sx*B,-l*sx*.55*B,hh*B,vs<.5 and PI*(1-q1) or PI*q1)
		solta();if vsv<2 then if vs>=.5 then local a=1-sm(.502,.512,vs)*(1-sm(.556,.60,vs));if a<1 then tc2:set((J.cap<9 or s_fim()==2) and J.nome_cap() or "");tc:set((J.cap<9 or s_fim()==2) and J.titulo(J.cap) or "...") end;tc:alfa(a);tc2:alfa(a) end end;if vs>=1 then vs=-1;guarda_folha();tc:alfa(1);tc2:alfa(1);J.folha=nil end end
	pasta.Parent=ve and workspace or nil;if not ve then if tl.Enabled then tl.Enabled=false end;gato_vivo(0,false) end;if not ve then return end
	if on then local m=J.tela=="capa" and 0 or 1;abr=abr<m and math.min(m,abr+d*1.15) or math.max(m,abr-d*1.15) end
	if k<1 then k=math.min(1,k+d*1.5);if k>=1 then vira=false;monta() end end
	local a=sm(0,1,abr);local e=1-(1-vis)^3;local kk=sm(0,1,k);local th=vira and PI*(sen>0 and kk or 1-kk) or 0;local tab=on and J.tela~="capa" and J.tela~="pausa" and J.tela~="fim"
	local DA=math.max(J.tela=="capa" and 1.44 or 1.17,(tab and 2.47 or 2.26)/asp)/TAN;dd_=(dd_ and vis>.02) and dd_+(DA-dd_)*math.min(1,d*6) or DA;local DD=dd_;local LA=tab and -.29 or 0;lx_=(lx_ and vis>.02) and lx_+(LA-lx_)*math.min(1,d*6) or LA;local inc=math.rad(21)*(1-a);local base=cf*CFrame.lookAt(V3(0,math.cos(inc)*DD,math.sin(inc)*DD+.04)*B,V3(0,.03,.04)*B,V3(0,0,-1)):Inverse();mv(veu,cf*CF(0,0,-(DD+2.6)*B));veu.Transparency=1-.55*vis
	local bl=1-a;LIV=base*CF(V3(-1.02*(1-a)+lx_*a,-3.2*(1-e),1.2*(1-e))*B)*CFrame.fromEulerAnglesYXZ(.35*(1-e)+.012*bl*math.sin(t*.9),.02*bl*math.sin(t*.6)-.5*(1-e),.010*bl*math.sin(t*.75)-.12*(1-e))
	if LV then mv(LV.p,LIV*CF(LV.cen*B));inv_=LV.raiz and LV.raiz.CFrame:Inverse() or CF() end
	poe("capaE",LIV*CF(V3(-.02*(1-a),.30*(1-a),0)*B)*ANG(0,0,-PI*(1-a)));poe("capaD",LIV);local la=sm(.1,.9,a)
	poe("lombada",LIV*CF(V3(.030*(1-la),.15+(-.042-.15)*la,0)*B)*ANG(0,0,-PI*.5*(1-la)))
	for i=1,6 do local s=tab and sm(.75,1,a) or 0;ax[i]+=((W-.35+.72*s+(ABAS[i]==J.tela and .10 or 0))-ax[i])*math.min(1,d*10);poe("aba"..(i-1),LIV*CF(V3(s>.01 and ax[i] or W-.40,s>.01 and .03 or .022,-.80+(i-1)*.298)*B)) end
	if LV and LV.raiz and (vira or not LV.deit) then curva(LV,inv_,LV.cen*B,B,vira and B or 0,vira and th or 0,vira and 0 or -.045*B);LV.deit=not vira end
	local pro=J.tela~="capa" and abr>.97 and on and e>.97 and not J.folha;if not pro then gato_vivo(0,false) end;if tl.Enabled~=pro then tl.Enabled=pro end
	if pro then
		local function na(v3) local q=cam:WorldToViewportPoint(LIV*(v3*B));return q.X,q.Y end
		for l,q in G do local x0,y0=na(V3(l<0 and -W or 0,.128,-1));local x1,y1=na(V3(l<0 and 0 or W,.128,1));local s=(x1-x0)/PX;if abs_(s-(q.v or 0))>.0004 then q.v=s;q.s.Scale=s end;q.g.Position=UDim2.fromOffset(x0,(y0+y1)/2-PY*s/2);q.x0=x0;q.x1=x1 end
		if vira and pag then local ex,ey=dobra(1,th);local X=na(V3(ex,ey,0));local gx=G[1].x0;local w=G[1].x1-gx;X=(X-gx)/w;local fr_=sen>0;local novo_,ant=pag,velha
			local baixoD,folhaD=fr_ and novo_ or ant,fr_ and ant or novo_;local baixoE,folhaE=fr_ and ant or novo_,fr_ and novo_ or ant
			if baixoD then corta(baixoD,1,max_(X,0),1) end;if folhaD then corta(folhaD,1,0,X>.45 and X or 0) end;if baixoE then corta(baixoE,-1,0,1+min_(X,0)) end;if folhaE then corta(folhaE,-1,X<-.45 and 1+X or 1,1) end end
		ab_.Visible=tab;gato_vivo(d,not vira);if tab then for i,q in abt do local x0,y=na(V3(ax[i]-.31,.052,-.80+(i-1)*.298));local x1=na(V3(ax[i]+.31,.052,-.80+(i-1)*.298));local xi=max_(x0,G[1].x1);q.f.Position=UDim2.fromOffset((xi+x1)/2,y);local s=min_((x1-xi)*.86/200,(x1-x0)/200*.9);if abs_(s-(q.v or 0))>.004 then q.v=s;q.s.Scale=s end end end
	end
	for i,o in po_ do local x,y,z=fr(math.sin(i*12.9)*4375),fr(math.sin(i*78.2)*4375),fr(math.sin(i*37.7)*4375);local u=fr(t*(.05+.06*z)+y);mv(o.p,base*CF(V3((x-.5)*5.6+.2*math.sin(t+i),.15+u*1.5,(y-.5)*2.8+.2*math.cos(t*.7+i))*B));local s=(.05+.08*z)*math.sin(u*PI)*B;o.g.Size=UDim2.fromScale(s,s) end
	solta()
end
end
