-- depois da sala: três adesivos na tela, você fica com um
return function(J)
local Da=J.Da;local V=Vector2.new;local cor=J.u.cor;local novo=J.cria;local W=Color3.new(1,1,1);local E={};J.esco=E;local TI,CR=J.CO.TI,J.CO.CR;local rnd=J.rnd
local gui=novo("ScreenGui",{Name="Escolha",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=7,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},J.pg);local es=novo("UIScale",{},gui);local cam=workspace.CurrentCamera
local fu=novo("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#0a0316"),BackgroundTransparency=1,BorderSizePixel=0},gui)
local ti=J.letra(gui,{pos=UDim2.new(.5,0,.5,-268),anc=V(.5,0),w=1100,z=58,c=cor("#ffe08a"),b=TI,al=1,zi=4,t="Escolha um adesivo"});local re=J.mao(gui,"",26,CR,{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.5,214),Size=UDim2.fromOffset(700,34),TextStrokeColor3=TI,ZIndex=4})
local C_={"#ff8ac0","#7ad8ff","#ffc04a"};local K={}
for i=1,3 do local b=novo("ImageButton",{Name="ADESIVO"..i,BackgroundTransparency=1,Image="",AutoButtonColor=false,AnchorPoint=V(.5,.5),Position=UDim2.new(.5,(i-2)*318,.5,18),Size=UDim2.fromOffset(292,356),ZIndex=3},gui);local f=J.cx({Size=UDim2.fromScale(1,1),ZIndex=3},b,CR,cor(C_[i]));for _,o in f:GetChildren() do if o:IsA("UIStroke") then o.Thickness=6 end end
	local h=novo("ImageLabel",{BackgroundTransparency=1,Image=J.im("brilho"),ImageColor3=cor(C_[i]),ImageTransparency=.35,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(146,112),Size=UDim2.fromOffset(280,250),ZIndex=3},b)
	local q={b=b,s=novo("UIScale",{},b),ic=J.ade(b,"unhas",{AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(146,110),Size=UDim2.fromOffset(170,170),ZIndex=4}),n=J.letra(b,{x=14,y=200,w=264,z=33,c=J.CO.VE,al=1,zi=5}),d=J.mao(b,"",25,TI,{Position=UDim2.fromOffset(18,246),Size=UDim2.fromOffset(256,92),ZIndex=5})};K[i]=q
	b.Activated:Connect(function() if E.L and E.t>.75 then E.pega(i) end end) end
local function sorteia() local L={};for _=1,40 do local k=J.sorteia_ad();if not table.find(L,k) then table.insert(L,k);if #L==3 then break end end end;return L end
function E.abre() if E.L then return end;local L=sorteia();if #L<3 then return end;E.L=L;E.t=0;E.vis=false;E.id=J.id;if J.solta_dedos and not J.am.on then J.solta_dedos() end end
function E.some() E.L=nil;E.txt=nil;gui.Enabled=false end
function E.pega(i) local k=E.L and E.L[i];if not k then return end;E.some();local g=J.G[1];if g then g.seg=1.1 end;J.ganha(k,g and g.p or Vector2.zero) end
function E.trava() return E.L~=nil and not J.am.on end
function E.passo(d) if not E.L then return end;if E.id~=J.id or J.fase~="jogo" then E.some();return end;E.t+=d;local t=E.t-.45;if t<0 then return end
	if not E.vis then E.vis=true;for i,q in K do local k=E.L[i];local n=J.pl(k);J.troca(q.ic,k);q.n:set(Da.AD[k].n..(n>0 and " "..(n+1) or ""));q.d.Text=Da.AD[k].d end;J.som("pagina",-3,1.2) end
	local v=cam.ViewportSize;es.Scale=math.max(.2,math.min(v.X/1400,v.Y/720));gui.Enabled=J.tela=="" and not J.mapao;fu.BackgroundTransparency=1-.45*math.min(1,t*4)
	for i,q in K do local u=math.clamp((t-i*.07)*4,0,1);q.s.Scale=u<=0 and .01 or 1+.28*math.sin(u*math.pi)*(1-u)+(u-1)*.9;q.b.Rotation=(i-2)*1.6+math.sin(J.tt*2+i)*.7;q.ic.Rotation=4*math.sin(J.tt*2.4+i) end
	re.Text=E.txt or J.am.on and "Seus amigos estão esperando: "..math.max(0,math.ceil(10-t)).." s" or "";if J.robo and t>.6 or J.am.on and t>10 then E.pega(rnd:NextInteger(1,3)) end end
local TC={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.DPadLeft]=1,[Enum.KeyCode.DPadUp]=2,[Enum.KeyCode.DPadRight]=3}
game:GetService("UserInputService").InputBegan:Connect(function(i) local n=TC[i.KeyCode];if n and E.L and E.t>.75 then E.pega(n) end end)
end
