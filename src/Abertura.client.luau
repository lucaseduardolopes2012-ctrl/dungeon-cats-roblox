-- telinha de espera: mostra quanto falta e deixa pular se demorar demais
local RF=game:GetService("ReplicatedFirst");local eu=game:GetService("Players").LocalPlayer;local TW=game:GetService("TweenService");local RUN=game:GetService("RunService");local cor=Color3.fromHex
local g=Instance.new("ScreenGui");g.Name="Abertura";g.IgnoreGuiInset=true;g.DisplayOrder=50;g.ResetOnSpawn=false;g.Parent=eu:WaitForChild("PlayerGui")
local function novo(c,t,p) local o=Instance.new(c);for k,v in t do o[k]=v end;o.Parent=p;return o end
local f=novo("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#160c30"),BorderSizePixel=0},g);novo("UIGradient",{Rotation=70,Color=ColorSequence.new(cor("#ffffff"),cor("#6a4ab0"))},f)
local function t(s,y,h,c) return novo("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,y),Size=UDim2.fromScale(.9,h),Font=Enum.Font.Fondamento,TextScaled=true,Text=s,TextColor3=cor(c),ZIndex=2},f) end
local a=t("Dungeon Cats",.36,.2,"#ffd98a");local b=t("Acordando os gatos",.56,.07,"#e4d8ff");local n=t("0%",.735,.055,"#ffd98a")
local bar=novo("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.66),Size=UDim2.fromScale(.5,.035),BackgroundColor3=cor("#2c1a58"),BorderSizePixel=0,ZIndex=2},f);novo("UICorner",{CornerRadius=UDim.new(1,0)},bar);novo("UIStroke",{Color=cor("#ffd98a"),Thickness=2},bar)
local ch=novo("Frame",{Size=UDim2.fromScale(.02,1),BackgroundColor3=cor("#e8486a"),BorderSizePixel=0,ZIndex=3},bar);novo("UICorner",{CornerRadius=UDim.new(1,0)},ch)
local pu=novo("TextButton",{Visible=false,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.87),Size=UDim2.fromScale(.34,.085),BackgroundColor3=cor("#3b2475"),TextColor3=cor("#fff3d6"),Font=Enum.Font.Fondamento,TextScaled=true,Text="Entrar sem esperar",ZIndex=3},f);novo("UICorner",{CornerRadius=UDim.new(.4,0)},pu);pu.Activated:Connect(function() eu:SetAttribute("pula",true) end)
RF:RemoveDefaultLoadingScreen();local v=0;local t0=os.clock()
while not eu:GetAttribute("carregou") and os.clock()-t0<330 do
	v=math.max(v,eu:GetAttribute("prog") or 0);ch.Size=UDim2.fromScale(math.max(.03,v),1);n.Text=math.floor(v*100).."%";b.Text=eu:GetAttribute("progt") or b.Text;if os.clock()-t0>50 then pu.Visible=true end;task.wait(.08)
end
for _,l in {a,b,n} do TW:Create(l,TweenInfo.new(.4),{TextTransparency=1}):Play() end;bar.Visible=false;pu.Visible=false;TW:Create(f,TweenInfo.new(.6),{BackgroundTransparency=1}):Play();task.wait(.7);g:Destroy()
