-- telinha de espera: mostra quanto falta e deixa pular se demorar demais
local RF=game:GetService("ReplicatedFirst");local eu=game:GetService("Players").LocalPlayer;local TW=game:GetService("TweenService");local RUN=game:GetService("RunService");local cor=Color3.fromHex
local g=Instance.new("ScreenGui");g.Name="Abertura";g.IgnoreGuiInset=true;g.DisplayOrder=50;g.ResetOnSpawn=false;g.Parent=eu:WaitForChild("PlayerGui")
local function novo(c,t,p) local o=Instance.new(c);for k,v in t do o[k]=v end;o.Parent=p;return o end
local f=novo("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#160c30"),BorderSizePixel=0},g);novo("UIGradient",{Rotation=70,Color=ColorSequence.new(cor("#ffffff"),cor("#6a4ab0"))},f)
local function t(s,y,h,c) return novo("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,y),Size=UDim2.fromScale(.9,h),Font=Enum.Font.Fondamento,TextScaled=true,Text=s,TextColor3=cor(c),ZIndex=2},f) end
local bar_=true
local a=t("Dungeon Cats",.36,.2,"#ffd98a");local b=t("Acordando os gatos",.60,.06,"#e4d8ff");local n=t("0%",.765,.055,"#ffd98a")
-- o nome com a letra do jogo, assim que a imagem chegar
task.spawn(function() pcall(function() local d=game:GetService("HttpService"):JSONDecode(require(game:GetService("ReplicatedStorage"):WaitForChild("Dados",30)));local id=d.ids.imagens.logo;if not id then return end;local l=novo("ImageLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.29),Size=UDim2.fromScale(1,.52),Image="rbxassetid://"..id,ZIndex=3},f);novo("UIAspectRatioConstraint",{AspectRatio=1.469},l);local t1=os.clock();while not l.IsLoaded and os.clock()-t1<40 do task.wait(.1) end;if l.IsLoaded then a.Visible=false end;while bar_ do task.wait(.05) end;TW:Create(l,TweenInfo.new(.4),{ImageTransparency=1}):Play() end) end)
local bar=novo("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.69),Size=UDim2.fromScale(.5,.035),BackgroundColor3=cor("#2c1a58"),BorderSizePixel=0,ZIndex=2},f);novo("UICorner",{CornerRadius=UDim.new(1,0)},bar);novo("UIStroke",{Color=cor("#ffd98a"),Thickness=2},bar)
local ch=novo("Frame",{Size=UDim2.fromScale(.02,1),BackgroundColor3=cor("#e8486a"),BorderSizePixel=0,ZIndex=3},bar);novo("UICorner",{CornerRadius=UDim.new(1,0)},ch)
local pu=novo("TextButton",{Visible=false,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.87),Size=UDim2.fromScale(.34,.085),BackgroundColor3=cor("#3b2475"),TextColor3=cor("#fff3d6"),Font=Enum.Font.Fondamento,TextScaled=true,Text="Entrar sem esperar",ZIndex=3},f);novo("UICorner",{CornerRadius=UDim.new(.4,0)},pu);pu.Activated:Connect(function() eu:SetAttribute("pula",true) end)
RF:RemoveDefaultLoadingScreen();local v=0;local t0=os.clock()
while not eu:GetAttribute("carregou") and os.clock()-t0<330 do
	v=math.max(v,eu:GetAttribute("prog") or 0);ch.Size=UDim2.fromScale(math.max(.03,v),1);n.Text=math.floor(v*100).."%";b.Text=eu:GetAttribute("progt") or b.Text;if os.clock()-t0>50 then pu.Visible=true end;task.wait(.08)
end
bar_=false;for _,l in {a,b,n} do TW:Create(l,TweenInfo.new(.4),{TextTransparency=1}):Play() end;bar.Visible=false;pu.Visible=false;TW:Create(f,TweenInfo.new(.6),{BackgroundTransparency=1}):Play();task.wait(.7);g:Destroy()
