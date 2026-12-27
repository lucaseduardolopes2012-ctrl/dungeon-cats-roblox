-- sons, letra do jogo, painel por cima da sala e controles (mesa(), polegares() e entrada() do original)
return function(J)
local Da,D=J.Da,J.C.D;local U=J.u;local cor=U.cor;local V=Vector2.new;local W=Color3.new(1,1,1);local UI=game:GetService("UserInputService");local SS=game:GetService("SoundService");local GS=game:GetService("GuiService");local cam=workspace.CurrentCamera;local im=J.im;local novo=J.cria;local PI=math.pi
local TI,T2,OU,VE,CR=cor("#3a1d5a"),cor("#7a5a8a"),cor("#b8761a"),cor("#d02a50"),cor("#fff3d6");J.CO={TI=TI,T2=T2,OU=OU,VE=VE,CR=CR}
-- ---------- sons
local SOM=D.ids.sons or {};local ps={};local pi_=0
for i=1,14 do ps[i]=novo("Sound",{},SS) end;local mus=novo("Sound",{Looped=true},SS)
function J.som(n,v,p) if not J.sv.som or not SOM[n] then return end;pi_=pi_%#ps+1;local s=ps[pi_];s.SoundId="rbxassetid://"..SOM[n];s.Volume=math.clamp(10^(((v or 0)-3)/20)*.8,0,2);s.PlaybackSpeed=(p or 1)*(.96+.08*math.random());s.TimePosition=0;s:Play() end
local tocando;function J.toca(n) if not J.sv.som then mus:Stop();tocando=nil;return end;if tocando==n or not SOM[n] then return end;tocando=n;mus.SoundId="rbxassetid://"..SOM[n];mus.Volume=.28;mus:Play() end
function J.vibra() if not J.sv.vib then return end;pcall(function() local H=game:GetService("HapticService");H:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.Small,.6);task.delay(.08,function() H:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.Small,0) end) end) end
-- ---------- a letra do livro, desenhada com a fonte de verdade
local LT,LZ,LH,LF=D.livro.let.l,D.livro.let.z,D.livro.let.h,D.livro.let.f;local PAR=D.livro.par;local LG=D.livro.letg -- a mesma letra em folha maior, para título não ficar borrado
local Le={};Le.__index=Le
function J.letra(pai,q) -- q: x,y (px), w, z (altura da letra), c, al (0 esq, 1 meio, 2 dir), b (contorno), zi
	local f=novo("Frame",{BackgroundTransparency=1,Size=UDim2.fromOffset(q.w or 10,q.z*1.45),ZIndex=q.zi or 1},pai);if q.pos then f.Position=q.pos else f.Position=UDim2.fromOffset(q.x or 0,q.y or 0) end;if q.anc then f.AnchorPoint=q.anc end
	local o=setmetatable({f=f,q=q,g={},c=q.c or TI,a=0},Le);o:set(q.t or "");return o
end
function Le:set(t)
	if t==self.t then return end;self.t=t;local q=self.q;local k=q.z/LZ;local w=0;local L={};local an_="";local cs={};for _,c in utf8.codes(t) do table.insert(cs,c) end;local function le_(c) return c and (c>=65 and c<=90 or c>=97 and c<=122 or c>=192 and c<=255) end;for i_,c in cs do local s=utf8.char(c);local m=le_(c) and le_(cs[i_-1]) and not le_(cs[i_+1]) and LT[utf8.char(0xE000+c)] and utf8.char(0xE000+c) or s;local gl=LG.l[m];m=LT[m];local kp=(PAR[an_..s] or 0)*LZ;an_=s;table.insert(L,{m or false,kp,gl or false});w+=((m and m[4] or LZ*.2)+kp)*k end;self.larg=w
	if q.w and w>q.w and not q.livre then k*=q.w/w;w=q.w end;local x=(q.al==1 and ((q.w or 0)-w)/2) or (q.al==2 and (q.w or 0)-w) or 0;local n=0
	for _,mm in L do local m=mm[1];x+=mm[2]*k;if m then
		for z=(q.b and 1 or 2),2 do n+=1;local i=self.g[n];if not i then i=novo("ImageLabel",{BackgroundTransparency=1},self.f);self.g[n]=i end;local gr=z==2 and q.z>40 and mm[3];if gr then local kg=k*LZ/LG.z;i.Image=im("lg_letra"..gr[5]);i.ImageRectOffset=V(gr[1],gr[2]);i.ImageRectSize=V(gr[3],LG.h);i.Position=UDim2.fromOffset(x-LG.f*kg,-4*k);i.Size=UDim2.fromOffset(gr[3]*kg,LG.h*kg) else i.Image=im(z==1 and "lt_borda" or "lt_cheia");i.ImageRectOffset=V(m[1],m[2]);i.ImageRectSize=V(m[3],LH);i.Position=UDim2.fromOffset(x-LF*k,-4*k);i.Size=UDim2.fromOffset(m[3]*k,LH*k) end;i.ImageColor3=z==1 and (q.b or TI) or self.c;i.ImageTransparency=self.a;i.ZIndex=(q.zi or 1)+(z-1);i.Visible=true;i:SetAttribute("b",z==1) end end
		x+=(m and m[4] or LZ*.2)*k end
	for i=n+1,#self.g do self.g[i].Visible=false end
end
function Le:cor(c) if c==self.c then return end;self.c=c;for _,i in self.g do if not i:GetAttribute("b") then i.ImageColor3=c end end end
function Le:alfa(a) a=math.clamp(a,0,1);if math.abs(a-self.a)<.01 then return end;self.a=a;for _,i in self.g do i.ImageTransparency=a end end
-- letra miúda da casa: se comporta como um TextLabel (Text, TextTransparency, Visible...), mas desenha com a nossa fonte e quebra linha
local MT=D.livro.mao;local Mi={}
local function refaz(o) local r_=o.r;local z=r_.z;local k=z/MT.z;local f=r_.f;local wmx=r_.w or 1e9;if wmx<=0 then wmx=1e9 end;local lin={};local esp=MT.z*.24*k
	for par_ in string.gmatch(r_.t.."\n","(.-)\n") do local at={w=0};for pal in string.gmatch(par_,"%S+") do local g={};local w=0;for _,c in utf8.codes(pal) do local m=MT.l[utf8.char(c)];if m then table.insert(g,{m,w});w+=m[4]*k end end
		if #at>0 and at.w+esp+w>wmx then table.insert(lin,at);at={w=0} end;local x0=at.w+(#at>0 and esp or 0);table.insert(at,{g,x0});at.w=x0+w end;table.insert(lin,at) end
	local n=0;local alt=z*1.34;local y0=r_.topo and 0 or ((r_.h or alt)-#lin*alt)/2
	for i,l in lin do local x0=r_.al==1 and ((r_.w or 0)-l.w)/2 or r_.al==2 and (r_.w or 0)-l.w or 0;for _,p in ipairs(l) do for _,q in p[1] do for c=(r_.b and 1 or 2),2 do local m=q[1];n+=1;local g=r_.g[n];if not g then g=novo("ImageLabel",{BackgroundTransparency=1},f);r_.g[n]=g end;g.Image=im(c==1 and "lm_borda" or "lm_cheia");g.ImageRectOffset=V(m[1],m[2]);g.ImageRectSize=V(m[3],MT.h);g.Size=UDim2.fromOffset(m[3]*k,MT.h*k);g.Position=UDim2.fromOffset(x0+p[2]+q[2]-MT.f*k,y0+(i-1)*alt-4*k);g.ImageColor3=c==1 and r_.b or r_.c;g.ImageTransparency=r_.a;g.ZIndex=r_.zi+c-1;g.Visible=true end end end end
	for i=n+1,#r_.g do r_.g[i].Visible=false end end
Mi.__newindex=function(o,k,v) local r_=o.r;if k=="Text" then if v~=r_.t then r_.t=v;refaz(o) end elseif k=="TextTransparency" then v=math.clamp(v,0,1);if math.abs(v-r_.a)>.01 then r_.a=v;for _,g in r_.g do g.ImageTransparency=v end end elseif k=="TextStrokeTransparency" then return else r_.f[k]=v end end
function J.mao(pai,t,z,c,o) o=o or {};local s_=o.Size or UDim2.fromOffset(100,30);local f=novo("Frame",{BackgroundTransparency=1,Size=s_,Position=o.Position or UDim2.fromScale(0,0),AnchorPoint=o.AnchorPoint or V(0,0),ZIndex=o.ZIndex or 1},pai);local pw=s_.X.Scale~=0 and s_.X.Scale*pai.Size.X.Offset or 0;local ph=s_.Y.Scale~=0 and s_.Y.Scale*pai.Size.Y.Offset or 0
	local r_={f=f,t=t,z=z*.92,c=c,g={},a=0,b=o.TextStrokeColor3,zi=o.ZIndex or (pai:IsA("GuiObject") and pai.ZIndex) or 1,w=s_.X.Offset+pw,h=s_.Y.Offset+ph,topo=o.TextYAlignment==Enum.TextYAlignment.Top,al=(o.TextXAlignment==Enum.TextXAlignment.Left and 0) or (o.TextXAlignment==Enum.TextXAlignment.Right and 2) or 1};local q=setmetatable({r=r_},Mi);if t~="" then refaz(q) end;return q end
local IC=D.livro.ico;function J.ade(pai,n,o) local p={BackgroundTransparency=1};for k,v in o or {} do p[k]=v end;local i=novo("ImageLabel",p,pai);J.troca(i,n);return i end
function J.troca(i,n) local q=IC[n];if q then i.Image=im(q[1]);i.ImageRectOffset=V(q[2],q[3]);i.ImageRectSize=V(q[4],q[4]) end end
-- ---------- painel, nas medidas do original (1400 x 720)
local gui=novo("ScreenGui",{Name="Tela",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=5,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},J.pg);local esc=novo("UIScale",{},gui);local r=1
local function mede() local v=cam.ViewportSize;r=math.max(.2,math.min(v.X/1400,v.Y/720));esc.Scale=r end;mede();cam:GetPropertyChangedSignal("ViewportSize"):Connect(mede)
local function F(o,p) o.BorderSizePixel=0;return novo("Frame",o,p or gui) end
local function cx(o,p,c,b) local f=F(o,p);f.BackgroundColor3=c or CR;novo("UICorner",{CornerRadius=UDim.new(0,16)},f);novo("UIStroke",{Color=b or OU,Thickness=2.5},f);return f end;J.cx=cx
local dor=F{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#e61a40"),BackgroundTransparency=1};local J0=F{Name="Jogo",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false}
local canto=F({Position=UDim2.fromOffset(18,16),Size=UDim2.fromOffset(400,140),BackgroundTransparency=1},J0)
local function foge() pcall(function() local q=GS.TopbarInset;if q.Min.X>40 then canto.Position=UDim2.fromOffset(q.Min.X/r+10,14) end end) end;foge();pcall(function() GS:GetPropertyChangedSignal("TopbarInset"):Connect(foge) end);cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() task.defer(foge) end)
local pat={};for i=0,15 do pat[i+1]=novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(40,40),Position=UDim2.fromOffset(i%8*41,i//8*40),Image=im("patinha")},canto) end
local bols={};for i=1,4 do bols[i]=J.ade(canto,"bolha",{Size=UDim2.fromOffset(44,44),Visible=false}) end
local bolso=F({Size=UDim2.fromOffset(300,46),BackgroundTransparency=1},canto);local bt={};for i,k in {"moeda","chave","bomba"} do J.ade(bolso,k,{Size=UDim2.fromOffset(46,46),Position=UDim2.fromOffset((i-1)*96,0)});bt[i]=J.letra(bolso,{x=(i-1)*96+46,y=4,w=50,z=30,c=CR,b=TI,t="0"}) end
-- mapinha e fita de pausa
local mp=cx({AnchorPoint=V(1,0),Position=UDim2.new(1,-116,0,10),Size=UDim2.fromOffset(176,118),BackgroundTransparency=.14,ClipsDescendants=true},J0,cor("#f2dcae"));local mpi=F({Size=UDim2.new(1,-16,1,-16),Position=UDim2.fromOffset(8,8),BackgroundTransparency=1,ClipsDescendants=true},mp)
function J.mapa_ui(pai,larg,alt,z,cheio) -- planta do andar, rabiscada
	for _,o in pai:GetChildren() do if o:IsA("Frame") then o:Destroy() end end;local x0,y0,x1,y1=99,99,-99,-99;for _,m in J.mapa do if m.sabe then x0=math.min(x0,m.p.X);y0=math.min(y0,m.p.Y);x1=math.max(x1,m.p.X);y1=math.max(y1,m.p.Y) end end;if x0>50 then return end
	local n=V(x1-x0+1,y1-y0+1);local u=math.min(z,larg/n.X/1.35,alt/n.Y);if not cheio then u=z end;local ux=u*1.35;local o=V((larg-n.X*ux)/2,(alt-n.Y*u)/2);local aq=J.mapa[J.aqui];if not cheio and aq then o=V(larg/2-(aq.p.X-x0+.5)*ux,alt/2-(aq.p.Y-y0+.5)*u) end
	for k,m in J.mapa do if m.sabe then local at=k==J.aqui;local f=F({Position=UDim2.fromOffset(o.X+(m.p.X-x0+.06)*ux,o.Y+(m.p.Y-y0+.06)*u),Size=UDim2.fromOffset(ux*.88,u*.88),BackgroundColor3=at and CR or m.vista and cor("#c9a56a") or cor("#8a6a4a"),BackgroundTransparency=(at or m.vista) and 0 or .55},pai);novo("UIStroke",{Color=at and VE or TI,Thickness=at and 3.2 or 1.8},f);local ic=Da.SALA[m.t].i;if ic then J.ade(f,ic,{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(u*.96,u*.96)}) end end end
end
local fita=novo("ImageButton",{BackgroundColor3=VE,BorderSizePixel=0,AnchorPoint=V(1,0),Position=UDim2.new(1,-30,0,0),Size=UDim2.fromOffset(52,78),Image="",Name="FITA",AutoButtonColor=true},J0);for i=0,1 do F({BackgroundColor3=CR,Position=UDim2.fromOffset(16+i*14,26),Size=UDim2.fromOffset(6,24)},fita) end;for i=0,1 do F({BackgroundColor3=VE,Position=UDim2.new(i*.5,0,1,-7),Size=UDim2.new(.5,0,0,14),Rotation=i==0 and -16 or 16,ZIndex=0},fita) end;fita.Activated:Connect(function() if J.fase=="jogo" then J.abre("pausa") end end)
-- fita do alto: nome da sala ou vida do chefe
local al=novo("ImageLabel",{BackgroundTransparency=1,Image=im("fita"),AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,0,2),Size=UDim2.fromOffset(470,114),Visible=false},J0);local alT=J.mao(al,"",25,cor("#ffe8f0"),{Position=UDim2.fromOffset(66,28),Size=UDim2.fromOffset(338,34)});local alC=J.letra(al,{x=75,y=12,w=320,z=25,c=CR,al=1});local bv=F({Position=UDim2.fromOffset(86,46),Size=UDim2.fromOffset(298,17),BackgroundColor3=TI},al);local bv2=F({Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(292,11),BackgroundColor3=cor("#ffd04a")},bv)
-- ---------- botões do celular
local function roda_(pos,R,c,tr,st) local b=novo("ImageButton",{AnchorPoint=V(.5,.5),Position=pos,Size=UDim2.fromOffset(R*2,R*2),BackgroundColor3=c,BackgroundTransparency=tr,Image="",AutoButtonColor=false},J0);novo("UICorner",{CornerRadius=UDim.new(1,0)},b);local s=novo("UIStroke",{Color=st or CR,Thickness=4,Transparency=.25},b);return b,s end
local jb,js=roda_(UDim2.new(0,160,1,-150),86,cor("#14082e"),.8);jb.Interactable=false;local jk=F({AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(80,80),BackgroundColor3=cor("#6a4ab8"),BackgroundTransparency=.3},jb);novo("UICorner",{CornerRadius=UDim.new(1,0)},jk);novo("UIStroke",{Color=CR,Thickness=3,Transparency=.2},jk);local jg=J.ade(jk,"g_caramelo",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.86,.86)})
local bA=roda_(UDim2.new(1,-150,1,-150),88,W,.05,cor("#ffe9c0"));local gr=J.ade(bA,"unhas",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.7,.7)});local carga=F({AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(0,0),BackgroundColor3=cor("#fff6b0"),BackgroundTransparency=.55,ZIndex=0},bA);novo("UICorner",{CornerRadius=UDim.new(1,0)},carga)
local bP,bPs=roda_(UDim2.new(1,-322,1,-78),56,cor("#081f33"),.38,cor("#9affc8"));local pt=J.letra(bP,{x=0,y=36,w=112,z=27,c=cor("#e0fff0"),al=1,t="pular"})
local bT=roda_(UDim2.new(1,-292,1,-222),50,cor("#14082e"),.5);local ti=J.ade(bT,"truque",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.82,.82)});local tp={};for i=1,3 do tp[i]=F({AnchorPoint=V(.5,.5),Position=UDim2.new(.5,(i-2)*24,1,10),Size=UDim2.fromOffset(18,12),BackgroundColor3=cor("#ffd04a")},bT);novo("UICorner",{CornerRadius=UDim.new(1,0)},tp[i]);novo("UIStroke",{Color=TI,Thickness=2},tp[i]) end
local bB=roda_(UDim2.new(1,-120,1,-318),46,cor("#14082e"),.5);local bi=J.ade(bB,"bomba",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.82,.82)});bA.Name="ataca";bP.Name="pula";bT.Name="truque";bB.Name="bomba"
local dica1=J.letra(J0,{pos=UDim2.new(0,50,1,-296),w=220,z=32,c=cor("#ffe08a"),b=TI,al=1,t="ande aqui"});local dica2=J.letra(J0,{pos=UDim2.new(1,-262,1,-56),w=220,z=32,c=cor("#ffe08a"),b=TI,al=1,t="segure aqui"})
local bt_=false;local atk=0;local jd,jo;J.jv=Vector2.zero;local mb=false
local function dedo(b,f,g) b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then f() end end);if g then b.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then g() end end) end end
dedo(bA,function() bt_=true;atk=.15 end,function() bt_=false end);dedo(bP,function() J.pula() end);dedo(bT,function() J.truque() end);dedo(bB,function() J.solta_bomba() end)
local function livre() return J.tela=="" and not J.bilhete end
UI.InputBegan:Connect(function(i,gp)
	if J.bilhete and (J.bil_t or 0)>.6 and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then J.bilhete=nil;return end
	if J.tela~="" then return end;local k=i.KeyCode
	if i.UserInputType==Enum.UserInputType.Touch then if not gp and not jd and i.Position.X<cam.ViewportSize.X*.5 then jd=i;jo=V(i.Position.X,i.Position.Y);J.jv=Vector2.zero end
	elseif i.UserInputType==Enum.UserInputType.MouseButton1 then if not gp and not UI.TouchEnabled then mb=true end elseif i.UserInputType==Enum.UserInputType.MouseButton2 then J.truque()
	elseif k==Enum.KeyCode.E or k==Enum.KeyCode.ButtonY then J.solta_bomba() elseif k==Enum.KeyCode.Q or k==Enum.KeyCode.ButtonB then J.truque() elseif k==Enum.KeyCode.Space or k==Enum.KeyCode.LeftShift or k==Enum.KeyCode.ButtonA then J.pula() elseif k==Enum.KeyCode.P or k==Enum.KeyCode.ButtonStart then if J.fase=="jogo" then J.abre("pausa") end end
end)
UI.InputChanged:Connect(function(i) if i==jd then local R=cam.ViewportSize.Y*.12;local p=V(i.Position.X,i.Position.Y);local w=p-jo;if w.Magnitude>R*1.25 then jo=p-w.Unit*R*1.25;w=p-jo end;J.jv=U.lim(w/R,1) end end)
UI.InputEnded:Connect(function(i) if i==jd then jd=nil;J.jv=Vector2.zero end;if i.UserInputType==Enum.UserInputType.MouseButton1 then mb=false end end)
local function tk(a) return UI:IsKeyDown(Enum.KeyCode[a]) and 1 or 0 end
function J.solta_dedos() bt_=false;atk=0;mb=false;jd=nil;J.jv=Vector2.zero end
function J.manda()
	local g=J.G[1];if not g then return end;local k=V(tk"D"-tk"A",tk"S"-tk"W");local a=V(tk"Right"-tk"Left",tk"Down"-tk"Up");g.mv=J.jv.Magnitude>.12 and J.jv or U.lim(k,1);g.at=Vector2.zero
	if J.robo then J.robo(g) elseif a.Magnitude>.2 then g.at=a.Unit elseif bt_ or atk>0 or tk"J"==1 then g.at=J.mira(g)
	elseif mb then local m=UI:GetMouseLocation();local ry=cam:ViewportPointToRay(m.X,m.Y);if ry.Direction.Y<-.02 then local q=ry.Origin+ry.Direction*((.45*4-ry.Origin.Y)/ry.Direction.Y);local w=V(q.X/4,q.Z/4)-g.p;g.at=w.Magnitude>.15 and w.Unit or g.ua end end
	atk=math.max(0,atk-1/60)
end
-- ---------- avisos grandes
local an=F({Position=UDim2.fromScale(0,.33),Size=UDim2.new(1,0,0,230),BackgroundColor3=cor("#02000a"),BackgroundTransparency=1});local gd=novo("UIGradient",{Rotation=90,Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.28),NumberSequenceKeypoint.new(1,1)}},an);local an1=J.letra(gui,{pos=UDim2.new(.5,0,.33,72),anc=V(.5,0),w=1200,z=84,c=cor("#ffedc7"),b=cor("#1a0529"),al=1});local an2=J.mao(gui,"",29,cor("#ffe0a8"),{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.33,46),Size=UDim2.fromOffset(900,40)});an2.TextTransparency=1;an1:alfa(1);local AN={t=9}
function J.anuncio(a,b) AN.t=0;an1:set(a);an2.Text=b end
local ca=novo("ImageLabel",{BackgroundTransparency=1,Image=im("carimbo"),AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.24),Rotation=-3,Size=UDim2.fromOffset(460,110),Visible=false},gui);local caT=J.letra(ca,{x=30,y=26,w=400,z=44,c=CR,al=1});local CA={t=9};function J.carimba(s) CA.t=0;caT:set(s) end
local co=F({AnchorPoint=V(.5,0),Position=UDim2.fromScale(.5,.12),Size=UDim2.fromOffset(900,330),BackgroundTransparency=1,Visible=false});local coI=J.ade(co,"unhas",{AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(450,130),Size=UDim2.fromOffset(210,210)});local coN=J.letra(co,{x=0,y=230,w=900,z=50,c=cor("#ffe08a"),b=TI,al=1});local coD=J.mao(co,"",31,CR,{Position=UDim2.fromOffset(0,292),Size=UDim2.fromOffset(900,40),TextStrokeTransparency=0,TextStrokeColor3=TI});local COL={}
function J.cola(k) table.insert(COL,{k=k,t=0}) end
local re=F({Position=UDim2.fromScale(0,.6),Size=UDim2.fromScale(1,.27),BackgroundColor3=cor("#080314"),BackgroundTransparency=.4,Visible=false});local reI=J.ade(re,"g_fraque",{AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.27,.45),Size=UDim2.fromOffset(250,250)});J.mao(re,"Você achou um gato perdido!",30,cor("#ffe0a8"),{Position=UDim2.fromScale(.37,.14),Size=UDim2.fromOffset(700,40),TextXAlignment=Enum.TextXAlignment.Left});local reN=J.letra(re,{pos=UDim2.fromScale(.37,.32),w=700,z=74,c=CR,b=TI});local reD=J.mao(re,"",27,CR,{Position=UDim2.fromScale(.37,.76),Size=UDim2.fromOffset(800,36),TextXAlignment=Enum.TextXAlignment.Left})
local BIL={"Todo gato que cai na água acorda aqui.","Eu só guardo a porta. Não fui eu quem fez a regra.","A regra é velha: fica quem ninguém vem buscar.","Ninguém nunca vem.","Um gato velho pulou na água ontem. De propósito.","Ele me deu uma vida por andar. Eu nem pedi.","Eu também já esperei alguém nesta porta.","Era uma menina. Ela disse: vai na frente, que eu já vou."}
local bl=F({Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#05000d"),BackgroundTransparency=.38,Visible=false,ZIndex=8});local blc=cx({AnchorPoint=V(.5,0),Position=UDim2.fromScale(.5,.26),Size=UDim2.fromOffset(760,300),ZIndex=8},bl,cor("#e8dcff"),cor("#7a4ab8"));local bl1=J.mao(blc,"",28,cor("#7a4ab8"),{Position=UDim2.fromOffset(0,30),Size=UDim2.new(1,0,0,34)});local bl2=J.mao(blc,"",40,cor("#2a1040"),{Position=UDim2.fromOffset(50,84),Size=UDim2.new(1,-100,0,140)});J.mao(blc,"toque para fechar",24,cor("#7a5aa0"),{Position=UDim2.new(0,0,1,-52),Size=UDim2.new(1,0,0,30)})
-- ---------- plaquinhas presas no mundo: adesivos, preços, portas e vida dos monstros
local pool={};local pn=0
local function placa(w,h,p,y) pn+=1;local q=pool[pn];if not q then local f=F({AnchorPoint=V(.5,.5),BackgroundTransparency=1},J0);q={f=f,ic=novo("ImageLabel",{BackgroundTransparency=1,AnchorPoint=V(.5,.5)},f)};q.bx=cx({Visible=false,AnchorPoint=V(.5,1)},f);q.t=J.letra(q.bx,{x=5,y=2,w=260,z=26,c=VE,al=1});q.d=J.mao(q.bx,"",20,TI,{Position=UDim2.fromOffset(8,38),Size=UDim2.fromOffset(254,46)});q.pr=cx({Visible=false,AnchorPoint=V(.5,.5),Size=UDim2.fromOffset(88,40)},f);J.ade(q.pr,"moeda",{Position=UDim2.fromOffset(4,3),Size=UDim2.fromOffset(34,34)});q.n=J.letra(q.pr,{x=42,y=2,w=44,z=28,c=TI});q.br=F({BackgroundColor3=TI,Size=UDim2.fromOffset(54,9),AnchorPoint=V(.5,.5),Visible=false},f);q.b2=F({BackgroundColor3=cor("#ff5a7a"),Position=UDim2.fromOffset(2,2),Size=UDim2.fromOffset(50,5)},q.br);pool[pn]=q end
	local v=cam:WorldToViewportPoint(J.p3(p,y));q.f.Position=UDim2.fromOffset(v.X/r,v.Y/r);q.f.Visible=v.Z>0;q.ic.Visible=false;q.bx.Visible=false;q.pr.Visible=false;q.br.Visible=false;if q.nm then q.nm.Visible=false end;return q end
local av=J.mao(J0,"",27,CR,{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,0,120),Size=UDim2.fromOffset(900,40),TextStrokeColor3=TI});local ctT=J.letra(J0,{pos=UDim2.new(.5,0,.70,0),anc=V(.5,0),w=900,z=36,c=cor("#ffe08a"),b=TI,al=1});local fi={}
for i=1,3 do local f=F({Position=UDim2.fromOffset(18,190+(i-1)*52),Size=UDim2.fromOffset(300,48),BackgroundTransparency=1,Visible=false},J0);local q={f=f,ic=J.ade(f,"g_caramelo",{Size=UDim2.fromOffset(48,48)}),n=J.mao(f,"",20,CR,{Position=UDim2.fromOffset(54,-2),Size=UDim2.fromOffset(240,26),TextXAlignment=Enum.TextXAlignment.Left,TextStrokeColor3=TI}),p={}};for k=1,8 do q.p[k]=novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(20,20),Position=UDim2.fromOffset(54+(k-1)*21,26),Image=im("patinha")},f) end;fi[i]=q end
local PN={N="pela porta de cima",S="pela porta de baixo",W="pela porta da esquerda",E="pela porta da direita",P="para descer"}
local function turma() -- amigos: vidas, avisos e contagem da porta
	local A=J.am;local n=0;if A.on then for i=1,4 do local g=A.A[i];if g and n<3 then n+=1;local q=fi[n];q.f.Visible=true;if q.k~=g.k then q.k=g.k;J.troca(q.ic,"g_"..g.k) end;q.n.Text=g.nome..(g.fan and " caiu!" or g.livro and " (no livro)" or "");q.ic.ImageColor3=g.fan and cor("#6a8ab0") or W;for k,p in q.p do p.Visible=k<=g.vmx;p.ImageColor3=k<=g.vid and W or cor("#403059") end end end end;for i=n+1,3 do fi[i].f.Visible=false end
	local e=A.espera_txt();local g=J.G[1];if e=="" and g and g.fan then e="Você caiu! Peça para um amigo chegar perto" end;av.Text=e~="" and e or A.tav>0 and A.aviso or "";ctT:set(A.ct.t>0 and A.ct.p~="" and "Indo "..(PN[A.ct.p] or "").." em "..A.ct.s or "") end
local up=0
local function chv(m) return m.t..tostring(m.vista)..tostring(m.sabe) end;local mk=""
function J.painel(d)
	local jogo=J.fase~="livro" and J.fase~="fim" and J.fase~="cine" and J.tela=="" and J.folha~=2;J0.Visible=jogo;J.dorT=math.max(0,(J.dorT or 0)-d*2);dor.BackgroundTransparency=1-.38*J.dorT;local tt=J.tt
	AN.t+=d;local a=math.clamp(math.min(AN.t*2.4,(2.55-AN.t)*2),0,1);an.BackgroundTransparency=1-a;an1:alfa(1-a);an2.TextTransparency=1-a;CA.t+=d;ca.Visible=CA.t<1.1;if ca.Visible then local k=1+math.max(0,.14-CA.t)*7;ca.Size=UDim2.fromOffset(460*k,110*k) end
	local q=COL[1];co.Visible=q~=nil;if q then if q.t==0 then J.troca(coI,q.k);coN:set(Da.AD[q.k].n);coD.Text=Da.AD[q.k].d end;q.t+=d;local e=math.clamp(math.min(q.t*3,(2.2-q.t)*3),0,1);coI.Size=UDim2.fromOffset(210*(1.4-.4*e),210*(1.4-.4*e));coI.ImageTransparency=1-e;coN:alfa(1-e);coD.TextTransparency=1-e;coD.TextStrokeTransparency=1-e;if q.t>2.2 then table.remove(COL,1) end end
	re.Visible=J.resgate~=nil and J.tela=="";if J.resgate then local s=J.resgate;if s.t==0 then J.troca(reI,"g_"..s.k);reN:cor(cor(Da.GATOS[s.k].c):Lerp(W,.3));reN:set(Da.GATOS[s.k].n);reD.Text=Da.GATOS[s.k].an..". Já está no livro, em Gatos." end;s.t+=d;if s.t>4.6 then J.resgate=nil end end
	bl.Visible=J.bilhete~=nil;if J.bilhete then J.bil_t=(J.bil_t or 0)+d;bl1.Text="Página perdida "..J.bilhete.." de 8";bl2.Text=BIL[J.bilhete] or "" end
	if not jogo then return end;up+=d;local cheio=up>=.09;if cheio then up=0 end;J.nome_t=math.max(0,(J.nome_t or 0)-d)
	local tc=UI.TouchEnabled;local g=J.G[1];if jd then jk.Position=UDim2.fromScale(.5+J.jv.X*.31,.5+J.jv.Y*.31) end
	if cheio then turma() -- o painel só se refaz 11 vezes por segundo
	for i,p in pat do p.Visible=i<=J.vmax;p.ImageColor3=i<=J.vidas and W or cor("#403059");p.ImageTransparency=i<=J.vidas and 0 or .5 end;for i,b in bols do b.Visible=i<=J.bolha;b.Position=UDim2.fromOffset(math.min(8,J.vmax)*41+(i-1)*36,-2) end
	bolso.Position=UDim2.fromOffset(0,40*((J.vmax-1)//8)+46);bt[1]:set(tostring(J.moedas));bt[2]:set(tostring(J.chaves));bt[3]:set(tostring(J.bombas))
	local b=J.boss;al.Visible=b~=nil or J.nome_t>0;al.Position=UDim2.new(.5,0,0,b and 2 or 2-90*(1-math.clamp(J.nome_t*2,0,1)));bv.Visible=b~=nil;alT.Visible=not b;alC:set(b and b.nm or "");if b then bv2.Size=UDim2.fromOffset(292*math.clamp(b.hp/b.mx,0,1),11);bv2.BackgroundColor3=b.fu and cor("#ff6a4a") or cor("#ffd04a") else alT.Text=J.R and J.R.nome or "" end
	local s=J.aqui;for k,m in J.mapa do s..=k..chv(m) end;if #s~=#mk or s~=mk then mk=s;J.mapa_ui(mpi,160,102,33) end
	for _,o in {jb,bA,bP,bT,bB} do o.Visible=tc end;
	if tc and g then local gc=cor(Da.GATOS[J.sv.gato].c);bA.BackgroundColor3=gc:Lerp(Color3.new(),(bt_ or atk>0) and .05 or .3);local ra=(bt_ or atk>0) and 162 or 176;bA.Size=UDim2.fromOffset(ra,ra);carga.Size=UDim2.fromScale(g.car,g.car);local ok=g.pcd<=0;bPs.Transparency=ok and .05 or .6;pt:alfa(ok and 0 or .5)
		local mx=J.carga_mx();local ch=J.carga>=mx;ti.ImageColor3=ch and W or cor("#8c80a6");local z=.82+(ch and .05*math.sin(tt*7) or 0);ti.Size=UDim2.fromScale(z,z);for i,p in tp do p.Visible=i<=mx;p.Position=UDim2.new(.5,(i-(mx+1)/2)*24,1,10);p.BackgroundColor3=i<=J.carga and cor("#ffd04a") or cor("#5a5070") end;bi.ImageColor3=J.bombas>0 and W or cor("#8c80a6")
		jb.Position=jd and UDim2.fromOffset(jo.X/r,jo.Y/r) or UDim2.new(0,160,1,-150);jk.Position=UDim2.fromScale(.5+J.jv.X*.31,.5+J.jv.Y*.31);jb.BackgroundTransparency=jd and .7 or .84;J.troca(jg,"g_"..J.sv.gato) end
	end
	local d1=tc and J.fase=="jogo" and J.cap==1 and J.sl.t=="inicio" and J.salas==0;dica1.f.Visible=d1;dica2.f.Visible=d1
	pn=0;if J.folha then for i=1,#pool do pool[i].f.Visible=false end;return end
	for _,x in J.mon do if not x.dis and not x.boss and not x.som_ and x.hp<x.mx then local p=placa(1,1,x.p,x.b.h*2.15+.2+x.y);p.br.Visible=true;p.b2.Size=UDim2.fromOffset(50*math.clamp(x.hp/x.mx,0,1),5) end end
	for _,a in J.am.vl do local p=placa(1,1,a.p,2.0);if not p.nm then p.nm=J.mao(p.f,"",21,CR,{AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(260,28),TextStrokeColor3=TI}) end;p.nm.Text=a.nome;p.nm.Visible=true end
	for _,q in J.itens do
		if q.k=="ped" and q.ad then local p=placa(1,1,q.p,1.25+.07*math.sin(q.t*3));p.ic.Visible=true;J.troca(p.ic,q.ad);p.ic.Size=UDim2.fromOffset(92,92);p.ic.Rotation=3*math.sin(q.t*2);if g and (g.p-q.p).Magnitude<2.4 then p.bx.Visible=true;p.bx.Position=UDim2.fromOffset(0,-62);p.bx.Size=UDim2.fromOffset(270,88);local n=J.pl(q.ad);p.t:set(Da.AD[q.ad].n..(n>0 and " "..(n+1) or ""));p.d.Text=Da.AD[q.ad].d end end
		if q.preco>0 then local p=placa(1,1,q.p+V(0,.75),0);p.pr.Visible=true;p.n:set(tostring(q.preco));p.n:cor(J.moedas<q.preco and VE or TI) end end
	for _,o in J.port do local T=Da.SALA[o.k];local v=J.DV[o.d];local di=J.sl.dir[o.d];if T.i then local p=placa(1,1,o.p+V(v.X*.75,v.Y*.6),o.d=="N" and 1.2 or o.d=="S" and .35 or 1.95);p.ic.Visible=true;J.troca(p.ic,T.i);p.ic.Size=UDim2.fromOffset(66,66);p.ic.Rotation=0 end;if di and di.tranca then local p=placa(1,1,o.p+V(v.X*.75,v.Y*.6),o.d=="N" and .75 or 1.5);p.ic.Visible=true;J.troca(p.ic,"chave");p.ic.Size=UDim2.fromOffset(62,62);p.ic.Rotation=6*math.sin(tt*3) end end
	for i=pn+1,#pool do pool[i].f.Visible=false end
end
J.gui=gui
-- deixa todas as folhas de desenho sempre na tela, quase invisíveis: assim o celular nunca joga fora e nada pisca ao abrir uma página
do local f=F{Name="Segura",Size=UDim2.fromOffset(60,2),Position=UDim2.fromScale(0,0),BackgroundTransparency=1};local n=0;for nm in D.vivas do if string.match(nm,"^l[tmg]_") or string.match(nm,"^ic_") or nm=="carimbo" or nm=="patinha" or nm=="fita" or nm=="brilho" then novo("ImageLabel",{BackgroundTransparency=1,Image=im(nm),ImageTransparency=.985,Size=UDim2.fromOffset(2,2),Position=UDim2.fromOffset(n*2,0)},f);n+=1 end end end
end
