-- O livro do Dungeon Cats: as páginas são as do nosso jogo, com a luz dele. Aqui elas viram, abrem, respondem ao toque e o gato respira.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local RUN=game:GetService("RunService");local TW=game:GetService("TweenService");local LI=game:GetService("Lighting");local SS=game:GetService("SoundService");local CP=game:GetService("ContentProvider")
local eu=PL.LocalPlayer;local C=require(RS:WaitForChild("Comum"));local D=C.D;local L=D.livro;local ev=RS:WaitForChild("Ev");local cam=workspace.CurrentCamera
local IMG=D.ids.imagens or {};local SOM=D.ids.sons or {}
local function im(n) return IMG[n] and ("rbxassetid://"..IMG[n]) or "" end
local function novo(c,t,pai) local o=Instance.new(c);for k,v in t do o[k]=v end;o.Parent=pai;return o end
local function som(n,v,p) local id=SOM[n];if not id or eu:GetAttribute("som")==false then return end;local s=Instance.new("Sound");s.SoundId="rbxassetid://"..id;s.Volume=v or .4;s.PlaybackSpeed=p or 1;s.Parent=SS;s:Play();task.delay(4,function() s:Destroy() end) end
local BR=Color3.new(1,1,1)
if eu:GetAttribute("som")==nil then eu:SetAttribute("som",true) end
if eu:GetAttribute("vib")==nil then eu:SetAttribute("vib",true) end
local gui=novo("ScreenGui",{Name="Livro",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=30,Enabled=false},eu:WaitForChild("PlayerGui"))
local esc=novo("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(8,5,20),BackgroundTransparency=1,BorderSizePixel=0,Active=true},gui)
local S=C.S;local V3=Vector3.new;local W=1.936;local TAN=math.tan(math.rad(14))
local quadro3=novo("ViewportFrame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Ambient=BR,LightColor=Color3.new(0,0,0),LightDirection=V3(0,-1,0),ZIndex=2},esc)
local cv=novo("Camera",{FieldOfView=28},quadro3);quadro3.CurrentCamera=cv
local mesa=novo("Frame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=4},esc)
local borra=novo("BlurEffect",{Size=0,Name="LivroBorra"},LI)
local P={} -- peça -> {parte, centro}
for i,nm in {"livro3d","livrofolha"} do
	local mo=RS:WaitForChild("Modelos"):WaitForChild(nm,i==1 and 40 or 8);if mo then local n,t0=0,os.clock();for _ in D.mapa[nm] do n+=1 end;while #mo:GetChildren()<n and os.clock()-t0<20 do task.wait(.1) end end
	for _,o in mo and mo:GetChildren() or {} do local g=D.mapa[nm][o.Name];if g then local c=o:Clone();c.Parent=quadro3;P[o.Name]={p=c,c=C.vec(g.c)*S} end end
end
if P.lombada then local o=P.lombada.p;o.Size=o.Size*Vector3.new(1,1,.993) end -- um tico menor, para nao piscar contra as capas
local LE={} -- folha gigante da troca de sala
for i=0,L.nf-1 do for _,k in {"ff","fv"} do local n=string.format("%s%02d",k,i);local o=P[n];if o then local c=o.p:Clone();c.Parent=quadro3;c.Transparency=1;pcall(function() c.TextureID=im("pg_folha") end);LE[n]={p=c,c=o.c} end end end
local function sm(a,b,x) x=math.clamp((x-a)/(b-a),0,1);return x*x*(3-2*x) end
local function ff_(u) return .155*(1-math.exp(-u*13))*(1-.55*u) end
local function pinta(n,img) local o=P[n];if o then pcall(function() o.p.TextureID=im(img) end) end end
-- a dobra da folha: a mesma conta do shader do jogo
local function dobra(u,th)
	local x,y=0,0;for i=0,11 do local s=(i+.5)/12*u;local a=th+math.sin(th)*(1.15*(s-.30)*(1-2*th/math.pi)-.55*(1-s)*(1-s)*math.cos(th));x+=math.cos(a)*u/12;y+=math.sin(a)*u/12 end
	return x*W,y*W+ff_(u)*math.cos(th)^2+.012+math.sin(th)*.035*math.sin(th*2)*u
end
local function poe(n,cf) local o=P[n];if o then o.p.CFrame=cf*CFrame.new(o.c) end end
local function some(t,v) for _,o in t do o.p.Transparency=v and 1 or 0 end end
-- estado do livro, com os mesmos nomes do nosso
local vis,abr,k,sen,vira,t=0,0,1,1,false,0;local tela="capa";local aberto=false;local vs=-1;local ABA={"aventura","amigos","gatos","roupas","album","ajuda"};local ax={};for i=1,6 do ax[i]=W+.30 end
local gA=novo("ImageLabel",{BackgroundTransparency=1,ZIndex=4,AnchorPoint=Vector2.new(.5,.5),ImageRectSize=Vector2.new(340,340),ScaleType=Enum.ScaleType.Fit,Visible=false},mesa);local gB=gA:Clone();gB.ZIndex=5;gB.Parent=mesa
local ver=eu:GetAttribute("gato") or "caramelo";local gato=ver;local mv="pepino";local ocupado=true;local LIV=CFrame.new()
local function pagina() if tela=="aventura" then return "aventura_"..gato elseif tela=="gatos" then return "gatos_"..ver elseif tela=="album" then return "album_"..((mv=="pepino" or mv=="borrifador") and mv or "cone") end;return tela end
local function imgs(n) local x=L.tel[n];local d=x.d;if string.sub(n,1,8)=="aventura" then local s,b=eu:GetAttribute("som"),eu:GetAttribute("vib");if not (s and b) then d=x["d"..(s and "1" or "0")..(b and "1" or "0")] end end;return x.e,d end
local function naTela(v) -- ponto do livro -> ponto da tela
	local z=quadro3.AbsoluteSize;local q=cv.CFrame:PointToObjectSpace(LIV*(v*S));local h=-q.Z*TAN;return Vector2.new(.5+q.X/(2*h*z.X/math.max(1,z.Y)),.5-q.Y/(2*h)) end
local function ret(r) -- retângulo da página dupla -> retângulo na tela
	local a,b=Vector2.new(9,9),Vector2.new(-9,-9);for i=0,1 do for j=0,1 do local q=naTela(V3((r[1]+r[3]*i-.5)*2*W,.10,(r[2]+r[4]*j-.5)*2));a=Vector2.new(math.min(a.X,q.X),math.min(a.Y,q.Y));b=Vector2.new(math.max(b.X,q.X),math.max(b.Y,q.Y)) end end;return a,b-a end
-- botões invisíveis em cima do desenho
local bts={};local clica
local function limpaB() for _,b in bts do b.b:Destroy() end;table.clear(bts) end
local avisoL=novo("TextLabel",{BackgroundColor3=Color3.fromHex("#e0284e"),TextColor3=Color3.fromHex("#fff2dc"),Font=Enum.Font.PatrickHand,TextScaled=true,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.06),Size=UDim2.fromScale(.46,.085),ZIndex=12,BackgroundTransparency=1,TextTransparency=1,Text=""},mesa);novo("UICorner",{CornerRadius=UDim.new(.35,0)},avisoL);novo("UIPadding",{PaddingLeft=UDim.new(.04,0),PaddingRight=UDim.new(.04,0),PaddingTop=UDim.new(.1,0),PaddingBottom=UDim.new(.1,0)},avisoL)
local na=0;local function avisa(s) na+=1;local i=na;avisoL.Text=s;TW:Create(avisoL,TweenInfo.new(.2),{BackgroundTransparency=.05,TextTransparency=0}):Play();task.delay(2.4,function() if i==na then TW:Create(avisoL,TweenInfo.new(.4),{BackgroundTransparency=1,TextTransparency=1}):Play() end end) end
local function liga() local m=SS:FindFirstChild("Musica");if m and m:IsA("Sound") then m.Volume=eu:GetAttribute("som") and .32 or 0 end;if tela=="aventura" then local _,d=imgs(pagina());pinta("pagD",d) end end
-- turma: adesivo e nome de quem está no servidor
local vagas={};for i=1,4 do local f=novo("Frame",{BackgroundTransparency=1,ZIndex=4,Visible=false},mesa);local a=novo("ImageLabel",{BackgroundTransparency=1,ZIndex=4,Size=UDim2.fromScale(1,1),ScaleType=Enum.ScaleType.Fit},f);local n=novo("TextLabel",{BackgroundTransparency=1,ZIndex=4,AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,1),Size=UDim2.fromScale(1.7,.26),Font=Enum.Font.Fondamento,TextScaled=true,TextColor3=Color3.fromHex("#3a1d5a"),Text=""},f);vagas[i]={f=f,a=a,n=n} end
local function turma()
	local P=PL:GetPlayers();for i,v in vagas do local r=L.tel.amigos.b["vaga_"..(i-1)];local p=P[i];v.f.Visible=tela=="amigos" and p~=nil and r~=nil;if p and r then local o,z=ret(r);v.f.Position=UDim2.fromScale(o.X,o.Y);v.f.Size=UDim2.fromScale(z.X,z.Y);local k=p:GetAttribute("gato") or (p==eu and gato) or "caramelo";v.a.Image=im("s_g_"..k);v.n.Text=p.DisplayName end end
end
local function gatoVivo()
	local r=(tela=="aventura" and L.gato.aventura) or (tela=="gatos" and L.anim[ver] and L.gato.gatos) or nil
	for _,g in {gA,gB} do g.Visible=r~=nil end
	if r then local o,z=ret(r);local as=quadro3.AbsoluteSize;for _,g in {gA,gB} do g.Position=UDim2.fromScale(o.X+z.X/2,o.Y+z.Y/2);g.Size=UDim2.fromScale(z.Y*as.Y/math.max(1,as.X),z.Y) end end
end
local function ajeita() for _,b in bts do local o,z;if b.r then o,z=ret(b.r) else local i=b.a;local c=naTela(V3(ax[i]+.06,.05,-.80+(i-1)*.298));local e=naTela(V3(ax[i]+.37,.05,-.80+(i-1)*.298+.145));z=Vector2.new(math.abs(e.X-c.X),math.abs(e.Y-c.Y))*2;o=c-z/2 end;b.b.Position=UDim2.fromScale(o.X,o.Y);b.b.Size=UDim2.fromScale(z.X,z.Y) end;gatoVivo() end
local function monta()
	limpaB();local n=pagina();local e,d=imgs(n);pinta("pagE",e);pinta("pagD",d);turma()
	local function bot(kk,r,i)
		local b=novo("TextButton",{Name=kk,Text="",AutoButtonColor=false,BackgroundColor3=BR,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=10},mesa);novo("UICorner",{CornerRadius=UDim.new(.2,0)},b)
		b.InputBegan:Connect(function(q) if q.UserInputType==Enum.UserInputType.Touch or q.UserInputType==Enum.UserInputType.MouseButton1 then b.BackgroundTransparency=.78;TW:Create(b,TweenInfo.new(.35),{BackgroundTransparency=1}):Play() end end)
		b.Activated:Connect(function() clica(kk) end);table.insert(bts,{b=b,r=r,a=i})
	end
	for q,r in L.tel[n].b do bot(q,r) end;for i,q in ABA do bot("aba_"..q,nil,i) end;ajeita()
end
local ORD=ABA
local function espera(f,m) local t0=os.clock();while not f() and os.clock()-t0<(m or 3) do RUN.RenderStepped:Wait() end end
local function baixa(...) local l={};for _,n in {...} do table.insert(l,im(n)) end;local ok=false;task.spawn(function() pcall(function() CP:PreloadAsync(l) end);ok=true end);espera(function() return ok end,.6) end
local function vai(n) -- vira a folha
	if ocupado or n==tela then return end
	ocupado=true;local e0,d0=imgs(pagina());sen=table.find(ORD,n)>=table.find(ORD,tela) and 1 or -1;tela=n;local e1,d1=imgs(pagina());limpaB();for _,g in {gA,gB} do g.Visible=false end;for _,v in vagas do v.f.Visible=false end
	baixa(e1,d1);som("solta",.35,1.3)
	for i=0,L.nf-1 do pinta(string.format("ff%02d",i),sen>0 and d0 or d1);pinta(string.format("fv%02d",i),sen>0 and e1 or e0) end
	k=0;vira=true;if sen>0 then pinta("pagD",d1) else pinta("pagE",e1) end
	espera(function() return k>=1 end);vira=false;monta();ocupado=false
end
local function abreCapa()
	if ocupado then return end
	ocupado=true;limpaB();tela="aventura";local e,d=imgs(pagina());pinta("pagE",e);pinta("pagD",d);som("solta",.5,.8);espera(function() return abr>=1 end);task.wait(.12);monta();ocupado=false
end
local entrou=false
local function fecha()
	if ocupado then return end
	ocupado=true;aberto=false;limpaB();for _,g in {gA,gB} do g.Visible=false end;som("dash",.35,.8);TW:Create(esc,TweenInfo.new(.25),{BackgroundTransparency=1}):Play();TW:Create(borra,TweenInfo.new(.25),{Size=0}):Play();espera(function() return vis<=0 end,1);ocupado=false;eu:SetAttribute("livro",false)
end
clica=function(k)
	if ocupado then return end
	if string.sub(k,1,4)=="aba_" then vai(string.sub(k,5))
	elseif k=="capa" then abreCapa()
	elseif k=="comecar" then som("moeda",.4);if not entrou then entrou=true;ev:FireServer("pronto",gato) end;fecha()
	elseif k=="gatos" or k=="amigos" or k=="roupas" then vai(k)
	elseif k=="som" or k=="vib" then eu:SetAttribute(k,not eu:GetAttribute(k));liga();som("moeda",.4)
	elseif string.sub(k,1,2)=="v_" then ver=string.sub(k,3);som("moeda",.25,1.2);monta()
	elseif k=="eq" then if L.anim[ver] then gato=ver;if entrou then ev:FireServer("gato",gato) end;som("miau",.5);som("combo",.4);vai("aventura") end
	elseif string.sub(k,1,2)=="m_" then mv=string.sub(k,3);som("moeda",.25,1.2);monta()
	elseif k=="convida" then
		task.spawn(function() local S2=game:GetService("SocialService");local ok,pode=pcall(function() return S2:CanSendGameInviteAsync(eu) end);if ok and pode then pcall(function() S2:PromptGameInvite(eu) end) else avisa("O Roblox não liberou convites nesta conta") end end)
	elseif string.sub(k,1,2)=="r_" or k=="compra" or k=="veste" then avisa("As roupas ainda estão vindo para o Roblox") end
end
local bCapa=novo("TextButton",{Text="",BackgroundTransparency=1,Position=UDim2.fromScale(.25,.08),Size=UDim2.fromScale(.5,.84),ZIndex=9,Visible=false},mesa);bCapa.Activated:Connect(function() bCapa.Visible=false;clica("capa") end)
-- brilhos soltos em volta
local pin={};for i=1,30 do pin[i]=novo("ImageLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Image=im("brilho"),ZIndex=11,ImageColor3=Color3.fromHex(i%3>0 and "#ffdf9a" or "#c8a0ff")},mesa) end
local function fr(x) return x-math.floor(x) end
local function folha(TB,base,th,fim) -- arruma as tiras seguindo a curva
	local x0,y0=dobra(0,th);for i=0,L.nf-1 do local x1,y1=dobra((i+1)/L.nf,th);local a,b=fim(x0,y0),fim(x1,y1);x0,y0=x1,y1
		for _,q in {"ff","fv"} do local o=TB[string.format("%s%02d",q,i)];if o then local cf,z=base(a,b);o.p.Size=V3((b-a).Magnitude*1.03,o.p.Size.Y,z);o.p.CFrame=cf end end end
end
some(LE,true)
RUN.RenderStepped:Connect(function(d)
	d=math.min(d,.05);vis=aberto and math.min(1,vis+d*2.6) or math.max(0,vis-d*4.5);local on=vis>.01
	gui.Enabled=on or vs>=0;if not gui.Enabled then return end
	t+=d;if aberto then local m=tela=="capa" and 0 or 1;abr=abr<m and math.min(m,abr+d*1.15) or math.max(m,abr-d*1.15) end;if k<1 then k=math.min(1,k+d*1.5) end
	local a=sm(0,1,abr);local e=1-(1-vis)^3;local kk=sm(0,1,k);local th=vira and math.pi*(sen>0 and kk or 1-kk) or 0;local tab=tela~="capa"
	local z=quadro3.AbsoluteSize;local asp=z.X/math.max(1,z.Y);local DD=math.max(1.22,(tab and 2.62 or 2.16)/asp)/TAN;local inc=math.rad(21);cv.CFrame=CFrame.lookAt(V3(0,math.cos(inc)*DD,math.sin(inc)*DD+.04)*S,V3(0,.03,.04)*S,V3(0,0,-1))
	LIV=CFrame.new(V3(-1.02*(1-a)-.16*a,-3.2*(1-e),1.2*(1-e))*S)*CFrame.fromEulerAnglesYXZ(.35*(1-e)+.012*math.sin(t*.9),.02*math.sin(t*.6)-.5*(1-e),.010*math.sin(t*.75)-.12*(1-e))
	local esq=LIV*CFrame.new(V3(-.02*(1-a),.30*(1-a),0)*S)*CFrame.Angles(0,0,-math.pi*(1-a));local la=sm(.1,.9,a)
	for _,n in {"capaE","frente","mioloE","pagE"} do poe(n,esq) end;for _,n in {"capaD","mioloD","pagD"} do poe(n,LIV) end
	poe("lombada",LIV*CFrame.new(V3(-.13*(1-la),.115+(-.042-.115)*la,0)*S)*CFrame.Angles(0,0,math.pi*.5*(1-la)))
	for i=1,6 do local s=tab and sm(.75,1,a) or 0;local o=P["aba"..(i-1)];if o then o.p.Transparency=s>.01 and 0 or 1;ax[i]+=((W-.35+.72*s+(ABA[i]==tela and .10 or 0))-ax[i])*math.min(1,d*10);poe("aba"..(i-1),LIV*CFrame.new(V3(ax[i],.03,-.80+(i-1)*.298)*S)) end end
	for n,o in P do if string.sub(n,1,3)~="aba" then local fo=string.sub(n,1,2)=="ff" or string.sub(n,1,2)=="fv";o.p.Transparency=(not on or (fo and not vira)) and 1 or 0 elseif not on then o.p.Transparency=1 end end
	if vira then folha(P,function(p,q2) local x=(q2-p).Unit;local cf=CFrame.fromMatrix((p+q2)/2,x,V3(-x.Y,x.X,0),V3(0,0,1));return LIV*cf,2*S end,th,function(x,y) return V3(x,y,0)*S end) end
	if vs>=0 then -- troca de sala: uma folha gigante cobre e descobre a tela
		local seg=vs>=.5 and vs<.55;vs+=d*(seg and .2 or 1.55);local q1=vs<.5 and sm(0,1,math.clamp(vs*2.2,0,1)) or sm(0,1,math.clamp((vs-.55)*2.22,0,1));local di=9;local hh=TAN*di*1.06;local ww=hh*asp*1.03;local sx=2*ww/W;local l=vs>=.5 and 1 or -1
		folha(LE,function(p,q2) local x=(q2-p).Unit;local zz=V3(0,-1,0);local cf=CFrame.fromMatrix((p+q2)/2,x,zz:Cross(x),zz);return cv.CFrame*cf,2*hh*S end,vs<.5 and math.pi*(1-q1) or math.pi*q1,function(x,y) return V3(x*sx*l-ww*l,0,-y*sx*.55-di)*S end)
		some(LE,false);if vs>=1 then vs=-1;some(LE,true) end
	end
	if not on then return end
	local ve=.965+.035*math.sin(t*7.3)*math.sin(t*4.1);quadro3.Ambient=Color3.new(ve,ve,ve)
	if #bts>0 then ajeita() end
	for i,o in pin do local x,y,z2=fr(math.sin(i*12.9)*4375),fr(math.sin(i*78.2)*4375),fr(math.sin(i*37.7)*4375);local u=fr(t*(.05+.06*z2)+y);o.Position=UDim2.fromScale(x+.03*math.sin(t+i),1.05-u*1.1);local s=(.010+.024*z2)*math.sin(u*math.pi)*vis;o.Size=UDim2.fromScale(s,s*asp);o.ImageTransparency=.15 end
	if gA.Visible then
		local g0=tela=="gatos" and ver or gato;local A=L.anim[g0];if A then local p=(math.sin(t*.7)*.5+.5)*17;local i=math.floor(p);local f=p-i;local j=math.min(17,i+1)
			local function poeG(g,n) g.Image=im(A[n//9+1]);local m=n%9;g.ImageRectOffset=Vector2.new((m%3)*341,(m//3)*341) end;poeG(gA,i);poeG(gB,j);gB.ImageTransparency=1-f end
	end
end)
PL.PlayerAdded:Connect(function() task.wait(1);turma() end);PL.PlayerRemoving:Connect(function() task.defer(turma) end)
local function mostra()
	if aberto then return end
	aberto=true;ocupado=true;gato=eu:GetAttribute("gato") or gato
	TW:Create(esc,TweenInfo.new(.5),{BackgroundTransparency=.55}):Play();TW:Create(borra,TweenInfo.new(.5),{Size=16}):Play()
	espera(function() return vis>=1 end);if tela=="capa" then bCapa.Visible=true else tela="aventura";monta() end;ocupado=false
end
eu:GetAttributeChangedSignal("folha"):Connect(function() if vs<0 then vs=0;som("solta",.4,1) end end)
-- vibra quando perde vida
local vv=0;eu:GetAttributeChangedSignal("vidas"):Connect(function() local n=eu:GetAttribute("vidas") or 0;if n<vv and eu:GetAttribute("vib") then pcall(function() local h=Instance.new("HapticEffect");h.Type=Enum.HapticEffectType.GameplayCollision;h.Parent=workspace;h:Play();task.delay(1,function() h:Destroy() end) end) end;vv=n end)
eu:GetAttributeChangedSignal("livro"):Connect(function() if eu:GetAttribute("livro") then mostra() end end)
task.spawn(function() -- deixa as páginas prontas antes de alguém tocar nelas
	local l={};for n in IMG do if string.sub(n,1,2)=="l_" or string.sub(n,1,3)=="pg_" then table.insert(l,"rbxassetid://"..IMG[n]) end end;pcall(function() CP:PreloadAsync(l) end)
end)
if eu:GetAttribute("livro") then mostra() end
