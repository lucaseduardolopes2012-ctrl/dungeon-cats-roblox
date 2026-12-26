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
local mesa=novo("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,1.7),Size=UDim2.fromOffset(100,100)},esc)
local function mede() local v=cam.ViewportSize;local h=math.min(v.Y*.93,v.X*.985/L.asp);mesa.Size=UDim2.fromOffset(h*L.asp,h) end
mede();cam:GetPropertyChangedSignal("ViewportSize"):Connect(mede)
local borra=novo("BlurEffect",{Size=0,Name="LivroBorra"},LI)
-- páginas
local pgE=novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(L.meio,1),ZIndex=2},mesa)
local pgD=novo("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromScale(L.meio,0),Size=UDim2.fromScale(1-L.meio,1),ZIndex=2},mesa)
local function troco(l) return novo("ImageLabel",{BackgroundTransparency=1,ZIndex=3,Visible=false,Size=UDim2.fromScale(.1,.1)},l) end
-- quadros (folha virando e capa abrindo): cada folha de imagem tem dois
local q=L.quad;local function fila(t) local r={};for i,n in t do r[i]=novo("ImageLabel",{BackgroundTransparency=1,Position=UDim2.fromScale(q[1],q[2]),Size=UDim2.fromScale(q[3],q[4]),ZIndex=6,Image=im(n),ImageRectSize=Vector2.new(1024,L.qh[2]),Visible=false},mesa) end;return r end
local fV=fila(L.vira);local fC=fila(L.capa)
local function quadro(t,i) for k,o in t do o.Visible=i~=nil and k==i//2+1 end;if i then t[i//2+1].ImageRectOffset=Vector2.new(0,(i%2)*L.qh[1]) end end
-- gato vivo: 18 quadros, um se desfazendo no outro
local gA=novo("ImageLabel",{BackgroundTransparency=1,ZIndex=4,ImageRectSize=Vector2.new(340,340),ScaleType=Enum.ScaleType.Fit,Visible=false},mesa);local gB=gA:Clone();gB.ZIndex=5;gB.Parent=mesa
local tela="capa";local ver=eu:GetAttribute("gato") or "caramelo";local gato=ver;local mv="pepino";local ocupado=true;local aberto=false;local abr=0
local function pagina() if tela=="aventura" then return "aventura_"..gato elseif tela=="gatos" then return "gatos_"..ver elseif tela=="album" then return "album_"..((mv=="pepino" or mv=="borrifador") and mv or "cone") end;return tela end
-- botões invisíveis em cima do desenho
local bts={};local clica
local function limpaB() for _,b in bts do b:Destroy() end;table.clear(bts) end
local avisoL=novo("TextLabel",{BackgroundColor3=Color3.fromHex("#e0284e"),TextColor3=Color3.fromHex("#fff2dc"),Font=Enum.Font.PatrickHand,TextScaled=true,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.06),Size=UDim2.fromScale(.46,.085),ZIndex=12,BackgroundTransparency=1,TextTransparency=1,Text=""},mesa);novo("UICorner",{CornerRadius=UDim.new(.35,0)},avisoL);novo("UIPadding",{PaddingLeft=UDim.new(.04,0),PaddingRight=UDim.new(.04,0),PaddingTop=UDim.new(.1,0),PaddingBottom=UDim.new(.1,0)},avisoL)
local na=0;local function avisa(s) na+=1;local i=na;avisoL.Text=s;TW:Create(avisoL,TweenInfo.new(.2),{BackgroundTransparency=.05,TextTransparency=0}):Play();task.delay(2.4,function() if i==na then TW:Create(avisoL,TweenInfo.new(.4),{BackgroundTransparency=1,TextTransparency=1}):Play() end end) end
-- "Som: não" e "Vibrar: não": pedaço da página desligada por cima da ligada
local tS,tV=troco(pgD),troco(pgD)
local function liga()
	local on=tela=="aventura";local t=L.tel["aventura_"..gato]
	for _,x in {{tS,"som"},{tV,"vib"}} do
		local o,k=x[1],x[2];o.Visible=on and not eu:GetAttribute(k);local r=t.b[k]
		local w=1-L.meio;o.Image=im(L.tel.off.d);o.Position=UDim2.fromScale((r[1]-L.meio)/w,r[2]);o.Size=UDim2.fromScale(r[3]/w,r[4]);local H=1024*(1/L.asp)/w;o.ImageRectOffset=Vector2.new((r[1]-L.meio)/w*1024,r[2]*H);o.ImageRectSize=Vector2.new(r[3]/w*1024,r[4]*H)
	end
	local m=SS:FindFirstChild("Musica");if m and m:IsA("Sound") then m.Volume=eu:GetAttribute("som") and .32 or 0 end
end
-- turma: adesivo e nome de quem está no servidor
local vagas={};for i=1,4 do local f=novo("Frame",{BackgroundTransparency=1,ZIndex=4,Visible=false},mesa);local a=novo("ImageLabel",{BackgroundTransparency=1,ZIndex=4,Size=UDim2.fromScale(1,1),ScaleType=Enum.ScaleType.Fit},f);local n=novo("TextLabel",{BackgroundTransparency=1,ZIndex=4,AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,1),Size=UDim2.fromScale(1.7,.26),Font=Enum.Font.Fondamento,TextScaled=true,TextColor3=Color3.fromHex("#3a1d5a"),Text=""},f);vagas[i]={f=f,a=a,n=n} end
local function turma()
	local P=PL:GetPlayers();for i,v in vagas do local r=L.tel.amigos.b["vaga_"..(i-1)];local p=P[i];v.f.Visible=tela=="amigos" and p~=nil and r~=nil;if p and r then v.f.Position=UDim2.fromScale(r[1],r[2]);v.f.Size=UDim2.fromScale(r[3],r[4]);local k=p:GetAttribute("gato") or (p==eu and gato) or "caramelo";v.a.Image=im("s_g_"..k);v.n.Text=p.DisplayName end end
end
local function gatoVivo()
	local r=(tela=="aventura" and L.gato.aventura) or (tela=="gatos" and L.anim[ver] and L.gato.gatos) or nil
	for _,g in {gA,gB} do g.Visible=r~=nil;if r then g.Position=UDim2.fromScale(r[1]-(r[4]/L.asp-r[3])*.5,r[2]);g.Size=UDim2.fromScale(r[4]/L.asp,r[4]) end end
end
local function monta()
	limpaB();local t=L.tel[pagina()];pgE.Image=im(t.e);pgD.Image=im(t.d);liga();turma();gatoVivo()
	for k,r in t.b do
		local b=novo("TextButton",{Name=k,Text="",AutoButtonColor=false,BackgroundColor3=BR,BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromScale(r[1],r[2]),Size=UDim2.fromScale(r[3],r[4]),ZIndex=10},mesa);novo("UICorner",{CornerRadius=UDim.new(.2,0)},b)
		b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then b.BackgroundTransparency=.78;TW:Create(b,TweenInfo.new(.35),{BackgroundTransparency=1}):Play() end end)
		b.Activated:Connect(function() clica(k) end);table.insert(bts,b)
	end
end
local ORD={"aventura","amigos","gatos","roupas","album","ajuda"}
local function vai(n)
	if ocupado or n==tela then return end
	ocupado=true;local sen=table.find(ORD,n)>=table.find(ORD,tela) and 1 or -1;tela=n;limpaB();for _,g in {gA,gB,tS,tV} do g.Visible=false end;for _,v in vagas do v.f.Visible=false end
	local t=L.tel[pagina()];som("solta",.35,1.3);if sen>0 then pgD.Image=im(t.d) else pgE.Image=im(t.e) end
	local t0=os.clock();while true do local k=(os.clock()-t0)/.62;if k>=1 then break end;k=k*k*(3-2*k);local i=math.clamp(math.floor(k*L.nv),0,L.nv-1);quadro(fV,sen>0 and i or L.nv-1-i);RUN.RenderStepped:Wait() end
	monta();quadro(fV,nil);ocupado=false
end
local function abreCapa()
	if ocupado then return end
	ocupado=true;limpaB();tela="aventura";som("solta",.5,.8);local t0=os.clock();while true do local k=(os.clock()-t0)/.95;if k>=1 then break end;quadro(fC,math.clamp(math.floor(k*k*(3-2*k)*L.nc),0,L.nc-1));RUN.RenderStepped:Wait() end
	pgE.Visible=true;pgD.Visible=true;monta();quadro(fC,nil);ocupado=false
end
local entrou=false
local function fecha()
	if ocupado then return end
	ocupado=true;aberto=false;som("dash",.35,.8);TW:Create(mesa,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(.5,1.7)}):Play();TW:Create(esc,TweenInfo.new(.4),{BackgroundTransparency=1}):Play();TW:Create(borra,TweenInfo.new(.4),{Size=0}):Play();task.wait(.4);gui.Enabled=false;ocupado=false;eu:SetAttribute("livro",false)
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
local bCapa=novo("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=9,Visible=false},mesa);bCapa.Activated:Connect(function() bCapa.Visible=false;clica("capa") end)
-- brilhos soltos em volta
local pin={};for i=1,30 do pin[i]=novo("ImageLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Image=im("brilho"),ZIndex=11,ImageColor3=Color3.fromHex(i%3>0 and "#ffdf9a" or "#c8a0ff")},mesa) end
local function fr(x) return x-math.floor(x) end
local t=0
RUN.RenderStepped:Connect(function(d)
	if not gui.Enabled then return end
	t+=math.min(d,.1);local ve=.965+.035*math.sin(t*7.3)*math.sin(t*4.1);local c=Color3.new(ve,ve,ve);pgE.ImageColor3=c;pgD.ImageColor3=c;tS.ImageColor3=c;tV.ImageColor3=c;for _,o in fC do o.ImageColor3=c end;for _,o in fV do o.ImageColor3=c end
	mesa.Rotation=.45*math.sin(t*.75);for i,o in pin do local x,y,z=fr(math.sin(i*12.9)*4375),fr(math.sin(i*78.2)*4375),fr(math.sin(i*37.7)*4375);local u=fr(t*(.05+.06*z)+y);o.Position=UDim2.fromScale(x*1.1-.05+.03*math.sin(t+i),1.05-u*1.1);local s=(.012+.030*z)*math.sin(u*math.pi);o.Size=UDim2.fromScale(s,s*L.asp);o.ImageTransparency=.15 end
	if gA.Visible then
		local k=tela=="gatos" and ver or gato;local a=L.anim[k];if a then local p=(math.sin(t*.7)*.5+.5)*17;local i=math.floor(p);local f=p-i;local j=math.min(17,i+1)
			local function poe(g,n) g.Image=im(a[n//9+1]);local m=n%9;g.ImageRectOffset=Vector2.new((m%3)*341,(m//3)*341) end;poe(gA,i);poe(gB,j);gB.ImageTransparency=1-f end
	end
end)
PL.PlayerAdded:Connect(function() task.wait(1);turma() end);PL.PlayerRemoving:Connect(function() task.defer(turma) end)
local function mostra()
	if aberto then return end
	aberto=true;gui.Enabled=true;ocupado=true;gato=eu:GetAttribute("gato") or gato
	TW:Create(esc,TweenInfo.new(.5),{BackgroundTransparency=.55}):Play();TW:Create(borra,TweenInfo.new(.5),{Size=16}):Play();mesa.Position=UDim2.fromScale(.5,1.7);TW:Create(mesa,TweenInfo.new(.6,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.fromScale(.5,.5)}):Play()
	if tela=="capa" then pgE.Visible=false;pgD.Visible=false;quadro(fC,0);bCapa.Visible=true else tela="aventura";monta() end
	task.wait(.45);ocupado=false
end
-- vibra quando perde vida
local vv=0;eu:GetAttributeChangedSignal("vidas"):Connect(function() local n=eu:GetAttribute("vidas") or 0;if n<vv and eu:GetAttribute("vib") then pcall(function() local h=Instance.new("HapticEffect");h.Type=Enum.HapticEffectType.GameplayCollision;h.Parent=workspace;h:Play();task.delay(1,function() h:Destroy() end) end) end;vv=n end)
eu:GetAttributeChangedSignal("livro"):Connect(function() if eu:GetAttribute("livro") then mostra() end end)
task.spawn(function() -- deixa as páginas prontas antes de alguém tocar nelas
	local l={};for n in IMG do if string.sub(n,1,2)=="l_" then table.insert(l,"rbxassetid://"..IMG[n]) end end;pcall(function() CP:PreloadAsync(l) end)
end)
if eu:GetAttribute("livro") then mostra() end
