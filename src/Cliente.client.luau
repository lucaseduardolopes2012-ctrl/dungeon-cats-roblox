-- Dungeon Cats: tudo que se vê. Câmera, animação dos gatos, monstros lisos, efeitos, botões e placar.
local RS=game:GetService("ReplicatedStorage");local PL=game:GetService("Players");local UI=game:GetService("UserInputService");local RUN=game:GetService("RunService");local TW=game:GetService("TweenService");local LI=game:GetService("Lighting");local SS=game:GetService("SoundService")
local eu=PL.LocalPlayer;local C=require(RS:WaitForChild("Comum"));local D=C.D;local S=C.S;local X,Z=C.X,C.Z
local ev=RS:WaitForChild("Ev");local foto=RS:WaitForChild("Foto");local MODELOS=RS:WaitForChild("Modelos");local gatos=workspace:WaitForChild("Gatos");local cena=workspace:WaitForChild("Cena")
local cam=workspace.CurrentCamera;local rng=Random.new();local V3=Vector3.new;local function hx(h) return Color3.fromHex(h) end
local IMG=D.ids.imagens or {};local SOM=D.ids.sons or {}
local function im(n) return IMG[n] and ("rbxassetid://"..IMG[n]) or "" end
local toque=UI.TouchEnabled and not UI.MouseEnabled
-- ---------- sons
local function som(n,v,p) local id=SOM[n];if not id or eu:GetAttribute("som")==false then return end;local s=Instance.new("Sound");s.SoundId="rbxassetid://"..id;s.Volume=v or .5;s.PlaybackSpeed=p or 1;s.Parent=SS;s:Play();s.Ended:Once(function() s:Destroy() end);task.delay(6,function() if s.Parent then s:Destroy() end end) end
if SOM.m1 then local s=Instance.new("Sound");s.Name="Musica";s.SoundId="rbxassetid://"..SOM.m1;s.Volume=.32;s.Looped=true;s.Parent=SS;s:Play() end
-- ---------- clima
local fx=Instance.new("Folder");fx.Name="Efeitos";fx.Parent=workspace
local function parte(t,cf,c,mat) local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Size=t;p.CFrame=cf;p.Color=c or Color3.new(1,1,1);p.Material=mat or Enum.Material.SmoothPlastic;p.Parent=fx;return p end
local function tela(t,cf,img,cor,br) -- imagem acesa, que não depende da luz
	local p=parte(V3(t.X,t.Y,.05),cf);p.Transparency=1
	local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Back;g.LightInfluence=0;g.Brightness=br or 1;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=math.clamp(900/math.max(t.X,t.Y),8,120);g.Parent=p
	local i=Instance.new("ImageLabel");i.BackgroundTransparency=1;i.Size=UDim2.fromScale(1,1);i.AnchorPoint=Vector2.new(.5,.5);i.Position=UDim2.fromScale(.5,.5);i.Image=img;i.ImageColor3=cor or Color3.new(1,1,1);i.Parent=g;return i,p,g
end
local runa=tela(Vector2.new(1,1)*D.sala.rr*2.12*S,CFrame.new(0,.12,0)*CFrame.Angles(-math.pi/2,0,0),im("runa"),hx("#4afdff"),1)
local pz=-Z-.75
local e1,_,eg=tela(Vector2.new(2.1,2.5)*S,CFrame.new(0,1.12*S,(pz-.05)*S),im("espiral1"),hx("#7a4aff"),.75);local e2=tela(Vector2.new(2.0,2.4)*S,CFrame.new(0,1.12*S,(pz-.02)*S),im("espiral2"),hx("#c8a0ff"),.35)
local fundoP=parte(V3(1.7*S,2.3*S,.1),CFrame.new(0,1.1*S,(pz-.12)*S),hx("#0c0826"),Enum.Material.SmoothPlastic)
local pluz=Instance.new("PointLight");pluz.Color=hx("#7a4aff");pluz.Range=2.4*S;pluz.Brightness=.7;pluz.Parent=parte(V3(.2,.2,.2),CFrame.new(0,1.1*S,(pz+.8)*S));pluz.Parent.Transparency=1
-- névoa de verdade não existe aqui: são faixas acesas, uma atrás da outra, e o céu é uma parede no fundo
local ancora=parte(V3(1,1,1),CFrame.new(0,0,0));ancora.Transparency=1
local function faixa(a,b,l,img,cor,tr,em) local p0=Instance.new("Attachment");p0.Position=a*S;p0.Parent=ancora;local p1=Instance.new("Attachment");p1.Position=b*S;p1.Parent=ancora;local f=(b-a).Unit;local n=V3(0,0,1);if math.abs(f:Dot(n))>.9 then n=V3(0,1,0) end;p0.CFrame=CFrame.fromMatrix(a*S,f,n:Cross(f),n);p1.CFrame=CFrame.fromMatrix(b*S,f,n:Cross(f),n)
	local q=Instance.new("Beam");q.Attachment0=p0;q.Attachment1=p1;q.CurveSize0=0;q.CurveSize1=0;q.Width0=l*S;q.Width1=l*S;q.Segments=1;q.Texture=img;q.TextureMode=Enum.TextureMode.Stretch;q.TextureSpeed=0;q.Color=ColorSequence.new(cor);q.Transparency=NumberSequence.new(tr);q.LightInfluence=0;q.LightEmission=em or 0;q.Brightness=1;q.FaceCamera=true;q.Parent=ancora;return q end
local ceu_=parte(V3(60*S,30*S,1),CFrame.new(0,4*S,-13.5*S),hx("#0a2a48"),Enum.Material.Neon)
local nevoas={};for _,q in {{-10.6,16,.0},{-9.2,13,.12},{-7.7,9,.52},{-6.2,6,.74}} do table.insert(nevoas,faixa(V3(-26,.2,q[1]),V3(26,.2,q[1]),q[2],im("nevoa"),hx("#15666c"),q[3],0)) end
local raios={};for _,q in {{-3.4,-1.6,1.9},{.7,1.7,1.5},{3.6,4.0,2.2}} do table.insert(raios,faixa(V3(q[1],6.4,-Z-.8),V3(q[2],.1,-Z+2.2),q[3],im("raio"),hx("#bff4ff"),.86,1)) end
local function halo(p,t,cor,tr) local h=parte(V3(.2,.2,.2),CFrame.new(p*S));h.Transparency=1;local e=Instance.new("ParticleEmitter");e.Texture=im("brilho");e.Rate=1.5;e.Lifetime=NumberRange.new(2);e.Speed=NumberRange.new(0);e.Size=NumberSequence.new(t*S);e.Color=ColorSequence.new(cor);e.LightEmission=1;e.LightInfluence=0;e.LockedToPart=true;e.Brightness=1.4;e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,tr),NumberSequenceKeypoint.new(1,1)});e.Parent=h;e:Emit(1);return h end
for _,q in D.sala.pecas do local n=string.sub(q[1],3);if n=="velaf" then halo(V3(q[2],q[3]+.45,q[4]+.1),1.3,hx("#ffb050"),.45) elseif n=="arvore" then local f=V3(q[11],q[12],q[13]).Unit;local e=V3(q[8],q[9],q[10]).Magnitude;halo(V3(q[2],q[3]+1.5*e,q[4])+f*1.5*e,3.6*e,hx("#ff9a3a"),.78) elseif n=="cogu" then halo(V3(q[2],q[3]+.7,q[4]+.3),2.2,hx("#5a9aff"),.70) end end
halo(V3(0,1.15,pz/1+.35),2.6,hx("#8a5aff"),.72)
local function emissor(p,t) local e=Instance.new("ParticleEmitter");for k,v in t do e[k]=v end;e.Parent=p;return e end
local N=NumberSequence.new;local K=NumberSequenceKeypoint.new
local ar=parte(V3(2*X*S,3*S,2*Z*S),CFrame.new(0,1.8*S,0));ar.Transparency=1 -- vagalumes e poeira de luz
emissor(ar,{Texture=im("brilho"),Rate=9,Lifetime=NumberRange.new(5,8),Speed=NumberRange.new(.2,.8),SpreadAngle=Vector2.new(180,180),Size=N({K(0,0),K(.3,.32),K(.7,.26),K(1,0)}),Transparency=N({K(0,1),K(.2,.1),K(.5,.6),K(.7,.1),K(1,1)}),Color=ColorSequence.new(hx("#ffe9a0"),hx("#a0fff0")),LightEmission=1,LightInfluence=0,Brightness=3,Acceleration=V3(.1,.05,0)})
local cc=LI:FindFirstChildOfClass("ColorCorrectionEffect");local at=LI:FindFirstChildOfClass("Atmosphere")
local function tom(r)
	local t=C.TONS[(math.max(1,r)-1)%#C.TONS+1];local ti=TweenInfo.new(1.2)
	TW:Create(LI,ti,{Ambient=hx(t.amb),OutdoorAmbient=hx(t.amb),FogColor=hx(t.nev)}):Play();if at then TW:Create(at,ti,{Color=hx(t.nev),Decay=hx(t.nev)}):Play() end
	TW:Create(runa,ti,{ImageColor3=hx(t.runa)}):Play();TW:Create(ceu_,ti,{Color=hx(t.ceu)}):Play();for _,q in nevoas do q.Color=ColorSequence.new(hx(t.nev)) end;TW:Create(e1,ti,{ImageColor3=hx(t.por)}):Play();TW:Create(pluz,ti,{Color=hx(t.por)}):Play();if cc then TW:Create(cc,ti,{TintColor=hx(t.luz):Lerp(Color3.new(1,1,1),.55)}):Play() end
end
tom(1)
-- ---------- efeitos
local puffs={} -- emissores reaproveitados
for i=1,14 do local p=parte(V3(.2,.2,.2),CFrame.new(0,-50,0));p.Transparency=1;puffs[i]={p=p,e=emissor(p,{Enabled=false,Texture=im("brilho"),Rate=0,LightInfluence=.4,LightEmission=.5,SpreadAngle=Vector2.new(180,180),Drag=4,Rotation=NumberRange.new(0,360)})} end
local pi_=0
local function puf(p,y,c,n,v,t,tam,est)
	pi_=pi_%#puffs+1;local q=puffs[pi_];q.p.CFrame=CFrame.new(C.v(p,y));local e=q.e;e.Texture=im(est and "estrela" or "brilho");e.Color=ColorSequence.new(c);e.Speed=NumberRange.new(v*S*.35,v*S);e.Lifetime=NumberRange.new(t*.5,t);e.Size=N({K(0,tam or 1.1),K(1,0)});e.Transparency=N({K(0,.05),K(.6,.35),K(1,1)});e:Emit(n)
end
local treme_=0
local function molde(n) return MODELOS:FindFirstChild("objetos") and MODELOS.objetos:FindFirstChild(n) end
local function anel(p,r,c,t)
	local m=molde("anel");if not m then return end
	local q=m:Clone();q.Material=Enum.Material.Neon;q.Color=c;for _,f in q:GetChildren() do f:Destroy() end;q.Size=V3(.4,.05,.4)*S;q.CFrame=CFrame.new(C.v(p,.06));q.Parent=fx
	TW:Create(q,TweenInfo.new(t or .4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=V3(r*2,.05,r*2)*S,Transparency=1}):Play();task.delay(t or .4,function() q:Destroy() end)
end
local function corte(p,a,al,c,lado)
	local m=molde("corte");if not m then return end
	local q=m:Clone();local s=D.mapa.objetos.corte;q.Material=Enum.Material.Neon;q.Color=c;for _,f in q:GetChildren() do f:Destroy() end;q.Transparency=.1;q.Parent=fx
	local ang=math.atan2(a.X,a.Y);local t0=os.clock();local cn
	cn=RUN.RenderStepped:Connect(function()
		local u=(os.clock()-t0)/.20;if u>=1 then q:Destroy();cn:Disconnect();return end
		local e=al*(.70+.30*math.sqrt(u));q.Size=V3(s.s[1]*e*S,.06,s.s[3]*e*S);q.CFrame=CFrame.new(C.v(p(),.62))*CFrame.Angles(0,ang+lado*(.9-1.8*u),.14*lado)*CFrame.new(C.vec(s.c)*e*S);q.Transparency=.05+.95*u*u
	end)
end
local function numero(p,y,t,c,z)
	local a=parte(V3(.1,.1,.1),CFrame.new(C.v(p,y)));a.Transparency=1;local b=Instance.new("BillboardGui");b.Size=UDim2.fromOffset(160,60);b.LightInfluence=0;b.AlwaysOnTop=true;b.Parent=a
	local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,1);l.Font=Enum.Font.FredokaOne;l.Text=t;l.TextSize=z or 26;l.TextColor3=c;l.TextStrokeTransparency=.1;l.TextStrokeColor3=hx("#1a1030");l.Parent=b
	TW:Create(a,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CFrame=CFrame.new(C.v(p,y+.8))}):Play();TW:Create(l,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1,TextStrokeTransparency=1}):Play();task.delay(.72,function() a:Destroy() end)
end
local function mancha(p,r,c,t) -- aviso no chão
	local i,pt=tela(Vector2.new(1,1)*r*2*S,CFrame.new(C.v(p,.045))*CFrame.Angles(-math.pi/2,0,0),im("brilho"),c,1.6);i.ImageTransparency=.35;i.Size=UDim2.fromScale(.2,.2);TW:Create(i,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromScale(1.25,1.25)}):Play();anel(p,r,c,t);task.delay(t,function() pt:Destroy() end)
end
-- ---------- gatos animados
local G={}
local function R3(x,y,z) return CFrame.Angles(0,0,z)*CFrame.Angles(x,0,0)*CFrame.Angles(0,y,0) end
local function dono(m) return PL:GetPlayerByUserId(m:GetAttribute("dono") or 0) end
local function novo(m)
	local r=m:WaitForChild("HumanoidRootPart",10);if not r then return end
	local g={m=m,r=r,k=m:GetAttribute("gato") or "caramelo",j={},c0={},pis=0,t=rng:NextNumber(0,9),g=0,lado=1,pisca=rng:NextNumber(1,4),pv=0,dor=0,in_=Vector2.zero,inv=Vector2.zero,rab=0,rv=0,vel=0,fecha=false,pl=dono(m)}
	task.wait()
	for _,d in m:GetDescendants() do if d:IsA("Motor6D") then g.j[d.Name]=d;g.c0[d.Name]=d.C0 end end
	g.palp={m:FindFirstChild("palpE"),m:FindFirstChild("palpD")};G[m]=g
	local b=Instance.new("BillboardGui");b.Size=UDim2.fromOffset(200,46);b.StudsOffsetWorldSpace=V3(0,4.6,0);b.LightInfluence=0;b.Adornee=r;b.Parent=r
	local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,1);l.Font=Enum.Font.FredokaOne;l.TextSize=19;l.TextColor3=C.GATOS[g.k].cor:Lerp(Color3.new(1,1,1),.45);l.TextStrokeTransparency=.2;l.TextStrokeColor3=hx("#1a1030");l.Text=(g.pl==eu or not g.pl) and "" or g.pl.DisplayName;l.Parent=b;g.txt=l
	puf(C.P(r.Position),.6,Color3.new(1,1,1),16,2.4,.6)
end
for _,m in gatos:GetChildren() do task.spawn(novo,m) end
gatos.ChildAdded:Connect(novo);gatos.ChildRemoved:Connect(function(m) G[m]=nil end)
local function meu() for _,g in G do if g.pl==eu then return g end end end
local function sua(x) x=math.clamp(x,0,1);return x*x*(3-2*x) end
local function anima(g,d)
	if not g.r.Parent then return end
	g.t+=d;local v=g.r.AssemblyLinearVelocity;local h=Vector2.new(v.X,v.Z)/S;local a=math.clamp(h.Magnitude/3.5,0,1);local caido=g.pl and g.pl:GetAttribute("caido")
	local lv=g.r.CFrame.LookVector;local fr=Vector2.new(lv.X,lv.Z);local ld=Vector2.new(-fr.Y,fr.X)
	local ac=(h-(g.h or h))/math.max(d,.001);g.h=h;ac=ac.Magnitude>60 and ac.Unit*60 or ac;g.ac=(g.ac or Vector2.zero):Lerp(ac,math.min(1,d*10));local pux=Vector2.new(-g.ac:Dot(ld),-g.ac:Dot(fr))*.011
	g.inv+=((pux-g.in_)*150-g.inv*14)*math.min(d,.03);g.in_+=g.inv*math.min(d,.03);if g.in_.Magnitude>.5 then g.in_=g.in_.Unit*.5 end
	g.pis+=d*h.Magnitude*3.1;local c=math.sin(g.pis);local t=g.t;local noar=math.abs(v.Y)>4
	g.rv+=((-pux.X*2.2+.55*math.sin(t*1.9)+.35*c*a)-g.rab)*90*math.min(d,.03)-g.rv*9*math.min(d,.03);g.rab=math.clamp(g.rab+g.rv*math.min(d,.03),-1.3,1.3)
	local E=V3(-.12+.72*c*a,0,-.62+.14*a+.02*math.sin(t*2.6));local Dt=V3(-.42-.42*c*a+.03*math.sin(t*2.6),0,.60);local cE,cD=-.35-.65*a,-.70-.15*a;local T=V3(.13*a+g.in_.Y,.17*c*a,.045*c*a+g.in_.X);local cb=V3(math.sin(t*.7)*.10*(1-a),math.sin(t*1.1)*.03,.03*math.sin(t*1.3));local fecha=false;local ax=.95
	if g.g>0 then
		g.g=math.max(0,g.g-d/.30);local gg=1-g.g;local L=g.lado;local p=sua(gg/.18)*(1-sua((gg-.22)/.12));local q=sua((gg-.20)/.12)*(1-sua((gg-.62)/.38))
		Dt=Dt:Lerp(V3(-2.5,0,.25-.55*L),p);Dt=Dt:Lerp(V3(-1.2,.45*L,.62+.95*L),q);cD+=(-1.05-cD)*p;cD+=(-.05-cD)*q;T+=V3(-.20*p+.30*q,(.75*q-.60*p)*L,.10*L*q);E=E:Lerp(V3(.75,0,-.35),math.max(p,q));ax+=.5*math.max(p,q)
	end
	if noar then local k=v.Y>0 and 1 or .6;E=E:Lerp(V3(-2.3,0,-.7),k);Dt=Dt:Lerp(V3(-2.3,0,.7),k);T+=V3(-.14*k,0,0) end
	if g.dor>0 then g.dor=math.max(0,g.dor-d*2.2);local k=sua(g.dor);E=E:Lerp(V3(-2,0,-1.3+.3*math.sin(t*38)),k);Dt=Dt:Lerp(V3(-2,0,1.3-.3*math.sin(t*38)),k);T+=V3(-.42*k,.22*math.sin(t*30)*k,0);fecha=fecha or k>.35 end
	if caido then T+=V3(.55,0,.1*math.sin(t*2));E=V3(-.4,0,-.3);Dt=V3(-.4,0,.3);cb+=V3(0,.35,0);fecha=true end
	cb+=V3(-T.Y*.7,-T.X*.6,0)
	g.pisca-=d;if g.pisca<0 then g.pisca=rng:NextNumber()>.2 and rng:NextNumber(1.8,5) or .28;g.pv=.11 end
	g.pv-=d;fecha=fecha or g.pv>0;if fecha~=g.fecha then g.fecha=fecha;for _,p in g.palp do p.Transparency=fecha and (caido and .4 or 0) or 1 end end
	local J,Q=g.j,g.c0;local function po(n,r) if J[n] then J[n].C0=Q[n]*r end end
	local y=(math.abs(c)*.045*a+.008*math.sin(t*2.6)+(caido and .10 or 0))*S
	po("torso",CFrame.new(0,y,0)*R3(T.X,T.Y,T.Z));po("cabeca",CFrame.Angles(0,0,cb.Z)*CFrame.Angles(cb.Y,0,0)*CFrame.Angles(0,cb.X,0))
	po("bracoE",R3(E.X,E.Y,E.Z));po("maoE",CFrame.Angles(cE,0,0));po("bracoD",R3(Dt.X,Dt.Y,Dt.Z));po("maoD",CFrame.Angles(cD,0,0))
	po("pernaE",CFrame.new(0,math.max(0,math.cos(g.pis))*.075*a*S,0)*CFrame.Angles(-c*.62*a-(noar and .5 or 0),0,0));po("pernaD",CFrame.new(0,math.max(0,-math.cos(g.pis))*.075*a*S,0)*CFrame.Angles(c*.62*a+(noar and .4 or 0),0,0))
	po("rabo1",CFrame.Angles(0,g.rab*.35,0));po("rabo2",CFrame.Angles(0,g.rab*.35,0));po("rabo3",CFrame.Angles(.1*math.sin(t*1.7),g.rab*.45,.12*math.sin(t*2.3)))
	po("capa",CFrame.Angles(.10+.62*a+.05*math.sin(t*7)*a+.02*math.sin(t*2)+math.clamp(-v.Y*.02,-.2,.7),0,.05*math.sin(t*3.2)*(.4+a)-g.in_.X*.6))
	if J.arma then J.arma.C0=CFrame.new(Q.arma.Position)*CFrame.Angles(0,0,-.15)*CFrame.Angles(ax,0,0) end
	if caido~=g.caido then g.caido=caido;for _,p in g.m:GetChildren() do if p:IsA("MeshPart") and string.sub(p.Name,1,4)~="palp" then p.Transparency=caido and .55 or 0 end end;local hl=g.m:FindFirstChildOfClass("Highlight");if caido then hl=Instance.new("Highlight");hl.FillColor=hx("#8ad8ff");hl.FillTransparency=.55;hl.OutlineColor=hx("#d8f4ff");hl.OutlineTransparency=.3;hl.DepthMode=Enum.HighlightDepthMode.Occluded;hl.Parent=g.m elseif hl then hl:Destroy() end end
	if g.pl and g.pl~=eu then g.txt.Text=caido and (g.pl.DisplayName.."\nfique perto para levantar") or g.pl.DisplayName end
end
-- ---------- monstros
local mon={}
local function nasce(id,k,x,z,hp)
	if mon[id] then return end
	local b=MODELOS:FindFirstChild("bichos");local o=b and b:FindFirstChild(k);if not o then return end
	local q=D.mapa.bichos[k];local M=C.MON[k];local p=o:Clone();p.CastShadow=true;p.Parent=fx
	local s,sp=tela(Vector2.new(1,.8)*M.r*3.2*S,CFrame.new(0,-50,0),im("sombra"),Color3.new(1,1,1),1);s.ImageTransparency=.35
	local bb=Instance.new("BillboardGui");bb.Size=UDim2.fromOffset(56,8);bb.StudsOffsetWorldSpace=V3(0,q.s[2]*M.e*S*.62,0);bb.LightInfluence=0;bb.Adornee=p;bb.Enabled=false;bb.Parent=p
	local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=hx("#1a1030");f.BorderSizePixel=0;f.Parent=bb;local v=Instance.new("Frame");v.Size=UDim2.new(1,-2,1,-2);v.Position=UDim2.fromOffset(1,1);v.BackgroundColor3=hx("#ff5a6a");v.BorderSizePixel=0;v.Parent=f
	local pt=Vector2.new(x,z);mon[id]={id=id,k=k,p=pt,rp=pt,rv=Vector2.zero,d=Vector2.new(0,1),rd=Vector2.new(0,1),idade=0,m=p,s=sp,bb=bb,barra=v,c=C.vec(q.c),z=C.vec(q.s),e=M.e,r=M.r,sq=1,sv=0,nasc=.7,y=0,t=rng:NextNumber(0,9),pi=0,st=0,and_=0}
	puf(pt,.4,hx("#d8b0ff"),18,2.6,.6);anel(pt,.9,hx("#d8b0ff"),.5)
end
local function tira(x) mon[x.id]=nil;x.m:Destroy();x.s:Destroy() end
local tiros={}
local itens={}
foto.OnClientEvent:Connect(function(b)
	for o=0,buffer.len(b)-12,12 do
		local x=mon[buffer.readu16(b,o)]
		if x then
			local p=Vector2.new(buffer.readi16(b,o+2)/1000,buffer.readi16(b,o+4)/1000);local dt=math.clamp(x.idade,.03,.3);x.rv=(p-x.rp).Magnitude<2 and (p-x.rp)/dt or Vector2.zero;x.rp=p;x.idade=0;x.rd=Vector2.new(buffer.readi16(b,o+6)/1000,buffer.readi16(b,o+8)/1000);x.st=buffer.readu8(b,o+11)
		end
	end
end)
local function quadroMon(x,d)
	x.t+=d;x.idade+=d;x.nasc=math.max(0,x.nasc-d);x.pi=math.max(0,x.pi-d*5)
	if x.salto then
		local s=x.salto;s.u=math.min(1,s.u+d/s.T);x.p=s.a:Lerp(s.b,s.u);x.y=math.sin(s.u*math.pi)*1.35;if s.u>=1 then x.salto=nil;x.y=0;x.sq=.55;x.rp=x.p;x.rv=Vector2.zero end
	else x.p=x.p:Lerp(x.rp+x.rv*math.min(x.idade,.12),1-math.exp(-d*14)) end
	local vel=x.salto and 0 or x.rv.Magnitude;x.and_+=d*(4+vel*4.5);x.d=x.d:Lerp(x.rd,math.min(1,d*9));if x.d.Magnitude<.01 then x.d=Vector2.new(0,1) end
	local alvo=1;if x.st==1 then alvo=.80+.03*math.sin(x.t*50) elseif x.salto then alvo=1.16 end
	x.sv+=((alvo-x.sq)*260-x.sv*15)*math.min(d,.03);x.sq+=x.sv*math.min(d,.03);x.sq=math.clamp(x.sq,.4,1.5)
	local n=1-sua(x.nasc/.7);local e=x.e*S*(.05+.95*n);local w=math.clamp(vel,0,1);local h=math.abs(math.sin(x.and_))*.07*w;local la=1/math.sqrt(x.sq);local bal=math.sin(x.and_)*.10*w
	local base=CFrame.new(C.v(x.p,x.y+h))*CFrame.Angles(0,math.atan2(x.d.X,x.d.Y),0)*CFrame.Angles((x.salto and .35 or .08*w),0,bal);local k=V3(la,x.sq,la)
	x.m.Size=x.z*e*k;x.m.CFrame=base*CFrame.new(x.c*e*k);x.s.CFrame=CFrame.new(C.v(x.p,.035))*CFrame.Angles(-math.pi/2,0,0)
	if x.pi>.5 and not x.hl then x.hl=Instance.new("Highlight");x.hl.FillColor=Color3.new(1,1,1);x.hl.FillTransparency=.25;x.hl.OutlineTransparency=1;x.hl.DepthMode=Enum.HighlightDepthMode.Occluded;x.hl.Parent=x.m elseif x.pi<=.5 and x.hl then x.hl:Destroy();x.hl=nil end
end
-- ---------- meu gato: bater, tomar, mirar
local cd=0;local inv=0;local segura=false;local miraP=nil;local g_mouse=false
local function ferido() if os.clock()<inv or eu:GetAttribute("caido") or workspace:GetAttribute("fase")~="luta" then return end;inv=os.clock()+1;ev:FireServer("ai") end
local function bate()
	local g=meu();if not g or os.clock()<cd or eu:GetAttribute("caido") then return end
	local q=C.GATOS[g.k];cd=os.clock()+q.cd;local p=C.P(g.r.Position);local lv=g.r.CFrame.LookVector;local a=Vector2.new(lv.X,lv.Z);local m,b=nil,3.1
	if miraP then local w=miraP-p;if w.Magnitude>.2 then a=w.Unit end
	else for _,x in mon do local l=(x.p-p).Magnitude;if l<b then b=l;m=x end end;if m and b>.05 then a=(m.p-p).Unit end end
	if a.Magnitude<.01 then a=Vector2.new(0,-1) end
	a=a.Unit;g.lado=-g.lado;g.g=1;g.vira={a=a,t=.22};corte(function() return C.P(g.r.Position) end,a,q.al,q.cor:Lerp(Color3.new(1,1,1),.35),g.lado);som("solta",.35,rng:NextNumber(.95,1.15));ev:FireServer("golpe",a.X,a.Y)
	task.delay(.07,function() -- a faísca sai na hora; quem conta a vida é o servidor
		local ok=false;p=C.P(g.r.Position)
		for _,x in mon do local w=x.p-p;local l=w.Magnitude;if l<q.al+x.r and x.nasc<=.3 and (l<.7 or a:Dot(w/math.max(l,.01))>.30) then ok=true;x.pi=1;x.sq=.72;puf(x.p-w*.15,.55,hx("#fff0b0"),7,3.4,.35,1.2,true) end end
		if ok then treme_=math.max(treme_,.16);som("acerto",.5,rng:NextNumber(.9,1.1)) end
	end)
end
-- ---------- recados do servidor
local anuncio
local H={}
H.nasce=nasce
H.some=function(id) if mon[id] then tira(mon[id]) end;if itens[id] then itens[id].m:Destroy();itens[id]=nil end end
H.golpe=function(uid,ax,az) if uid==eu.UserId then return end;for _,g in G do if g.pl and g.pl.UserId==uid then g.lado=-g.lado;g.g=1;local a=Vector2.new(ax,az);g.vira={a=a,t=.22};corte(function() return C.P(g.r.Position) end,a,C.GATOS[g.k].al,C.GATOS[g.k].cor:Lerp(Color3.new(1,1,1),.35),g.lado) end end end
H.dano=function(id,n,uid,f) local x=mon[id];if not x then return end;x.pi=1;x.sq=math.min(x.sq,.8);x.bb.Enabled=true;x.barra.Size=UDim2.new(f,-2,1,-2);local m=uid==eu.UserId;numero(x.p,1.3,tostring(math.floor(n+.5)),m and hx("#fff2c0") or hx("#b8c8e8"),m and 27 or 18) end
H.morre=function(id,x_,z_,ex,ez) local x=mon[id];if not x then return end;puf(x.p,.6,x.k=="pepino" and hx("#7adf5a") or hx("#6ac8ff"),30,4.6,.7,1.5);puf(x.p,.6,hx("#fff0b0"),10,5,.5,1.4,true);anel(x.p,1.3,hx("#fff0b0"),.4);treme_=math.max(treme_,.28);som("morre",.5,rng:NextNumber(.9,1.2));tira(x) end
H.aviso=function(id,x,z,r,t) local q=mon[id];if q then q.st=1 end;mancha(Vector2.new(x,z),r,hx("#ff4a5a"),t) end
H.mira=function(id) local q=mon[id];if q then q.st=1;puf(q.p,1.1,hx("#8ad8ff"),8,1.4,.45,.7) end end
H.pula=function(id,ax,az,bx,bz,T) local q=mon[id];if q then q.salto={a=q.p:Lerp(Vector2.new(ax,az),.5),b=Vector2.new(bx,bz),u=0,T=T};q.sq=1.3;som("dash",.3,.8) end end
H.pousa=function(id,x,z,r) local p=Vector2.new(x,z);puf(p,.15,hx("#bfe8c0"),16,3.4,.45,1.1);anel(p,r,hx("#ff8a7a"),.3);treme_=math.max(treme_,.2);som("pousa",.4);local g=meu();if g and (C.P(g.r.Position)-p).Magnitude<r+.28 and g.r.Position.Y<C.ALT+2.2 then ferido() end end
H.tiro=function(id,x,z,dx,dz,n)
	local q=mon[id];local p=q and q.p or Vector2.new(x,z);local a=math.atan2(dz,dx);if q then q.sq=1.3 end;som("tiro",.35)
	for i=1,n do local b=a+(i-(n+1)/2)*.24;local m=parte(V3(.34,.34,.34)*S,CFrame.new(C.v(p,.6)),hx("#7ad8ff"),Enum.Material.Neon);m.Shape=Enum.PartType.Ball;local l=Instance.new("PointLight");l.Color=m.Color;l.Range=5;l.Brightness=.5;l.Parent=m;table.insert(tiros,{m=m,p=p+Vector2.new(math.cos(b),math.sin(b))*.4,v=Vector2.new(math.cos(b),math.sin(b))*4.3,t=3.2}) end
end
H.ai=function(uid) for _,g in G do if g.pl and g.pl.UserId==uid then g.dor=1;puf(C.P(g.r.Position),.8,hx("#ff6a7a"),16,3.6,.5,1.2);if uid==eu.UserId then treme_=.5;som("dano",.6);local f=eu.PlayerGui:FindFirstChild("Tela");if f then f.Dor.BackgroundTransparency=.45;TW:Create(f.Dor,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() end end end end end
H.levanta=function(uid) for _,g in G do if g.pl and g.pl.UserId==uid then local p=C.P(g.r.Position);puf(p,.7,hx("#fff0b0"),30,3.6,.8,1.4,true);anel(p,1.8,hx("#fff0b0"),.5);numero(p,1.8,"LEVANTOU!",hx("#ffe08a"),30);som("cura",.5) end end end
H.item=function(id,k,x,z) if itens[id] then return end;local o=molde(k);if not o then return end;local m=o:Clone();local q=D.mapa.objetos[k];local e=k=="moeda" and 1.5 or 1.35;m.Size=C.vec(q.s)*S*e;m.Parent=fx;local l=Instance.new("PointLight");l.Color=k=="moeda" and hx("#ffd04a") or hx("#ff6a8a");l.Range=5;l.Brightness=.5;l.Parent=m;itens[id]={m=m,p=Vector2.new(x,z),t=rng:NextNumber(0,6)};puf(Vector2.new(x,z),.5,l.Color,10,2,.5,1,true) end
H.pega=function(id,uid) local i=itens[id];if not i then return end;puf(i.p,.6,hx("#fff0a0"),14,3,.5,1.2,true);som("moeda",.5);i.m:Destroy();itens[id]=nil end
H.rodada=function(r) tom(r);anuncio("Quintal","Rodada "..r);e2.ImageTransparency=.75;e1.ImageTransparency=.55 end
H.limpou=function() e1.ImageTransparency=0;e2.ImageTransparency=0;pluz.Brightness=6;anuncio("Sala limpa!","Entre no portal");som("combo",.5);puf(Vector2.new(0,-Z-.2),1.2,hx("#d8b0ff"),40,4,.9,1.6,true) end
H.fim=function(r) anuncio("Todos caíram...","Vocês chegaram na rodada "..r);som("fim",.5) end
ev.OnClientEvent:Connect(function(n,...) if H[n] then H[n](...) end end)
-- ---------- tela
local gui=Instance.new("ScreenGui");gui.Name="Tela";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=5;gui.Parent=eu:WaitForChild("PlayerGui")
local function novoGui(c,t,pai) local o=Instance.new(c);for k,v in t do o[k]=v end;o.Parent=pai or gui;return o end
local dor=novoGui("Frame",{Name="Dor",Size=UDim2.fromScale(1,1),BackgroundColor3=hx("#ff2a4a"),BackgroundTransparency=1,ZIndex=0})
local pre=novoGui("Frame",{Name="Preto",Size=UDim2.fromScale(1,1),BackgroundColor3=hx("#0a0618"),BackgroundTransparency=1,ZIndex=20,BorderSizePixel=0})
local esc=novoGui("UIScale",{});local function ajusta() local v=cam.ViewportSize;esc.Scale=math.clamp(math.min(v.X/1100,v.Y/560),.62,1.5) end;ajusta()
local GS=game:GetService("GuiService");cam:GetPropertyChangedSignal("ViewportSize"):Connect(ajusta)
local vidas=novoGui("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(22,54),Size=UDim2.fromOffset(330,44)});novoGui("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)},vidas);local patas={}
local function topo() -- foge dos botões do próprio Roblox
	local ok,r=pcall(function() return GS.TopbarInset end);if ok and r and r.Min.X>40 then vidas.Position=UDim2.fromOffset(r.Min.X/esc.Scale+16,14) end
end
topo();pcall(function() GS:GetPropertyChangedSignal("TopbarInset"):Connect(topo) end);cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() task.defer(topo) end)
for i=1,C.VIDAS do patas[i]=novoGui("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(38,38),Image=im("patinha")},vidas) end
local moe=novoGui("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(22,98),Size=UDim2.fromOffset(140,34)});novoGui("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(32,32),Image=im("s_moeda")},moe)
local function txt(t,pai) t.BackgroundTransparency=1;t.Font=t.Font or Enum.Font.Fondamento;t.TextColor3=t.TextColor3 or hx("#fff2dc");t.TextStrokeColor3=hx("#1a1030");t.TextStrokeTransparency=t.TextStrokeTransparency or 0;return novoGui("TextLabel",t,pai) end
local moT=txt({Position=UDim2.fromOffset(40,0),Size=UDim2.fromOffset(90,32),TextSize=26,Text="0",TextXAlignment=Enum.TextXAlignment.Left},moe)
local an1=txt({AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.27),Size=UDim2.fromOffset(900,70),TextSize=58,Text="",TextTransparency=1,TextStrokeTransparency=1});local an2=txt({AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.27,48),Size=UDim2.fromOffset(900,40),TextSize=27,Text="",TextTransparency=1,TextStrokeTransparency=1,TextColor3=hx("#ffd98a")})
local aviso=txt({AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-24),Size=UDim2.fromOffset(900,40),TextSize=24,Text="",TextTransparency=.05})
local na=0
anuncio=function(a,b) na+=1;local i=na;an1.Text=a;an2.Text=b;for _,l in {an1,an2} do l.TextTransparency=1;l.TextStrokeTransparency=1;TW:Create(l,TweenInfo.new(.35),{TextTransparency=0,TextStrokeTransparency=.1}):Play() end;task.delay(2.2,function() if i==na then for _,l in {an1,an2} do TW:Create(l,TweenInfo.new(.6),{TextTransparency=1,TextStrokeTransparency=1}):Play() end end end) end
H.muda=function() TW:Create(pre,TweenInfo.new(.35),{BackgroundTransparency=0}):Play();som("dash",.5,.7);task.delay(.7,function() TW:Create(pre,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() end);pluz.Brightness=.7 end
-- fita vermelha: abre o livro
local fi=novoGui("ImageButton",{BackgroundColor3=hx("#e0284e"),BorderSizePixel=0,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-34,0,0),Size=UDim2.fromOffset(50,84),AutoButtonColor=true,Image=""})
for i=0,1 do novoGui("Frame",{BackgroundColor3=hx("#fff2dc"),BorderSizePixel=0,Position=UDim2.fromOffset(13+i*15,40),Size=UDim2.fromOffset(9,28)},fi) end
novoGui("Frame",{BackgroundColor3=hx("#a81838"),BorderSizePixel=0,Position=UDim2.new(0,0,1,0),Size=UDim2.new(1,0,0,7)},fi)
fi.Activated:Connect(function() eu:SetAttribute("livro",true) end)
local function tampa() gui.Enabled=not eu:GetAttribute("livro");if eu:GetAttribute("livro") then segura=false end end
eu:GetAttributeChangedSignal("livro"):Connect(tampa)
-- botões do celular
local function redondo(t,pos,cor,img,rot)
	local b=novoGui("ImageButton",{AnchorPoint=Vector2.new(.5,.5),Position=pos,Size=UDim2.fromOffset(t,t),BackgroundColor3=cor,BackgroundTransparency=.28,Image="",AutoButtonColor=false,Visible=UI.TouchEnabled});novoGui("UICorner",{CornerRadius=UDim.new(1,0)},b);novoGui("UIStroke",{Thickness=4,Color=hx("#fff2dc"),Transparency=.15},b)
	if img~="" then novoGui("ImageLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.68,.68),Image=img},b) else txt({Size=UDim2.fromScale(1,1),TextSize=21,Text=rot},b) end
	return b
end
local bA=redondo(136,UDim2.new(1,-104,1,-104),hx("#d0702a"),im("s_unhas"),"bater");local bP=redondo(86,UDim2.new(1,-222,1,-70),hx("#1f4a6a"),im("s_mola"),"pular")
bA.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then segura=true;miraP=nil;TW:Create(bA,TweenInfo.new(.06),{Size=UDim2.fromOffset(122,122)}):Play() end end)
bA.InputEnded:Connect(function() segura=false;TW:Create(bA,TweenInfo.new(.1),{Size=UDim2.fromOffset(136,136)}):Play() end)
local function pula() local g=meu();local h=g and g.m:FindFirstChildOfClass("Humanoid");if h and not eu:GetAttribute("caido") then h.Jump=true end end
bP.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then pula() end end)
task.spawn(function() local pg=eu:WaitForChild("PlayerGui");local tg=pg:WaitForChild("TouchGui",8);if tg then for _=1,40 do local j=tg:FindFirstChild("JumpButton",true);if j then j.Visible=false;j:GetPropertyChangedSignal("Visible"):Connect(function() if j.Visible then j.Visible=false end end);break end;task.wait(.25) end end end)
local mouse=eu:GetMouse()
local function noChao() local r=cam:ViewportPointToRay(mouse.X,mouse.Y+game:GetService("GuiService"):GetGuiInset().Y);if math.abs(r.Direction.Y)<.01 then return nil end;local t=(1.6-r.Origin.Y)/r.Direction.Y;return C.P(r.Origin+r.Direction*t) end
UI.InputBegan:Connect(function(i,gp) if gp then return end;if i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonX or i.KeyCode==Enum.KeyCode.ButtonR2 or i.KeyCode==Enum.KeyCode.J then segura=true;miraP=i.UserInputType==Enum.UserInputType.MouseButton1 and noChao() or nil;g_mouse=i.UserInputType==Enum.UserInputType.MouseButton1 end end)
UI.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonX or i.KeyCode==Enum.KeyCode.ButtonR2 or i.KeyCode==Enum.KeyCode.J then segura=false;g_mouse=false end end)
-- ---------- câmera e quadro a quadro
local foco=V3(0,0,0);local CP=V3(0,7.2,7.65);local CA=V3(0,.35,-.62);local tt=0
RUN:BindToRenderStep("DC",Enum.RenderPriority.Camera.Value+1,function(d)
	d=math.min(d,.1);tt+=d;local g=meu();local a=V3(0,0,0)
	if g and g.r.Parent then local p=C.P(g.r.Position);local f=math.max(0,X-4.6)/X;a=V3(p.X*(.22+f*.5),0,p.Y*.20) end
	foco=foco:Lerp(a,math.min(1,d*4));local v=cam.ViewportSize;local r=math.clamp(v.X/math.max(1,v.Y),1.2,2.4);cam.CameraType=Enum.CameraType.Scriptable;cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(20.8))*math.max(1,1.86/r)))
	treme_=math.max(0,treme_-d*1.6);local k=treme_*treme_*1.5;local tr=V3(math.noise(tt*28,1)*k,math.noise(tt*28,7)*k,0);cam.CFrame=CFrame.lookAt((CP+foco+tr)*S,(CA+foco+tr*.6)*S);cam.Focus=CFrame.new(foco*S)
end)
RUN.RenderStepped:Connect(function(d)
	d=math.min(d,.1);if g_mouse and segura then miraP=noChao() end;if segura then bate() end
	local g=meu();local p=g and g.r.Parent and C.P(g.r.Position) or nil;local alto=g and g.r.Position.Y>C.ALT+2.0
	for m,q in G do if m.Parent then anima(q,d) else G[m]=nil end end
	if g and g.vira and g.r.Parent then g.vira.t-=d;local a=g.vira.a;local pos=g.r.Position;g.r.CFrame=g.r.CFrame:Lerp(CFrame.lookAt(pos,pos+V3(a.X,0,a.Y)),math.min(1,d*22));if g.vira.t<=0 then g.vira=nil end end
	for _,x in mon do quadroMon(x,d);if p and x.nasc<=0 and not x.salto and not alto and (x.p-p).Magnitude<x.r+.22 then ferido() end end
	for i=#tiros,1,-1 do local t=tiros[i];t.t-=d;t.p+=t.v*d;local f=t.t<=0 or math.abs(t.p.X)>X+.3 or math.abs(t.p.Y)>Z+.9;for _,o in C.OBST do if math.abs(t.p.X-o.x)<o.hx and math.abs(t.p.Y-o.z)<o.hz then f=true end end;if p and not f and not alto and (t.p-p).Magnitude<.48 then ferido();f=true end;t.m.CFrame=CFrame.new(C.v(t.p,.6));if f then puf(t.p,.6,hx("#8adcff"),7,2,.35,.8);t.m:Destroy();table.remove(tiros,i) end end
	for _,i in itens do i.t+=d;i.m.CFrame=CFrame.new(C.v(i.p,.55+.10*math.sin(i.t*2.6)))*CFrame.Angles(0,i.t*1.8,0) end
	e1.Rotation=(tt*38)%360;e2.Rotation=(-tt*62)%360;runa.ImageTransparency=.10+.10*math.sin(tt*1.4)
	local n=eu:GetAttribute("vidas") or 0;for i,q in patas do q.ImageTransparency=i<=n and 0 or .75;local z=(i==n and n<=2) and 38+4*math.sin(tt*8) or 38;q.Size=UDim2.fromOffset(z,z) end
	moT.Text=tostring(eu:GetAttribute("moedas") or 0)
	if eu:GetAttribute("caido") then local r=eu:GetAttribute("rev") or 0;aviso.Text=r>0 and ("Levantando... "..math.floor(r*100).."%") or "Você caiu! Vá até um amigo para ele te levantar.";aviso.TextColor3=hx("#a8e4ff") elseif workspace:GetAttribute("fase")=="portal" then aviso.Text="Pegue os corações e entre no portal";aviso.TextColor3=hx("#ffe08a") else aviso.Text="" end
end)
-- ---------- chegada
if not game:IsLoaded() then game.Loaded:Wait() end
local t0=os.clock();while not cena:GetAttribute("pronta") and os.clock()-t0<70 do task.wait(.1) end
pcall(function() local L={};for _,m in MODELOS:GetDescendants() do if m:IsA("MeshPart") then table.insert(L,m) end end;for _,id in IMG do table.insert(L,"rbxassetid://"..id) end;local f=false;task.spawn(function() game:GetService("ContentProvider"):PreloadAsync(L);f=true end);local t1=os.clock();while not f and os.clock()-t1<14 do task.wait(.1) end end)
eu:SetAttribute("livro",true);eu:SetAttribute("carregou",true)
-- ---------- conta para o servidor como este aparelho está indo
do
	local n=0;game:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageError and n<15 then n+=1;ev:FireServer("diario",m) end end)
	local q=0;RUN.RenderStepped:Connect(function() q+=1 end)
	task.spawn(function() for i=1,10 do q=0;task.wait(10);local v=cam.ViewportSize;ev:FireServer("diario",string.format("fps=%d tela=%dx%d toque=%s rodada=%s",q/10,v.X,v.Y,tostring(UI.TouchEnabled),tostring(workspace:GetAttribute("rodada")))) end end)
end
