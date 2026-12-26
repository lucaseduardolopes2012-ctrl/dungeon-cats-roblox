-- tela de carregamento
local RF=game:GetService("ReplicatedFirst");local eu=game:GetService("Players").LocalPlayer;local TW=game:GetService("TweenService")
local g=Instance.new("ScreenGui");g.IgnoreGuiInset=true;g.DisplayOrder=50;g.ResetOnSpawn=false;g.Parent=eu:WaitForChild("PlayerGui")
local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=Color3.fromHex("#160c30");f.BorderSizePixel=0;f.Parent=g
local gr=Instance.new("UIGradient");gr.Rotation=70;gr.Color=ColorSequence.new(Color3.fromHex("#ffffff"),Color3.fromHex("#6a4ab0"));gr.Parent=f
local function t(s,y,z,c) local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.AnchorPoint=Vector2.new(.5,.5);l.Position=UDim2.fromScale(.5,y);l.Size=UDim2.fromScale(.9,.2);l.Font=Enum.Font.FredokaOne;l.TextScaled=false;l.TextSize=z;l.Text=s;l.TextColor3=Color3.fromHex(c);l.Parent=f;return l end
local a=t("Dungeon Cats",.44,64,"#ffd98a");local b=t("Abrindo o livro",.58,24,"#d8c8ff");RF:RemoveDefaultLoadingScreen()
local n=0;local t0=os.clock()
while not eu:GetAttribute("carregou") and os.clock()-t0<90 do n+=1;b.Text="Abrindo o livro"..string.rep(".",n%4);task.wait(.35) end
for _,l in {a,b} do TW:Create(l,TweenInfo.new(.5),{TextTransparency=1}):Play() end;TW:Create(f,TweenInfo.new(.7),{BackgroundTransparency=1}):Play();task.wait(.8);g:Destroy()
