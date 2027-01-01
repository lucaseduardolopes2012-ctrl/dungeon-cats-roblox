--!nonstrict
-- efeitos, sons e materiais. serve ao diretor das cenas
local V={};local V3,CF=Vector3.new,CFrame.new;local DEB=game:GetService("Debris")
function V.material(p,k,rec) if k=="fx" then p.Material=Enum.Material.Neon;p.CastShadow=false;p.Reflectance=0 elseif k=="o" then p.Reflectance=.16;p.Material=Enum.Material.SmoothPlastic elseif k=="s" then p.Reflectance=.28 elseif k=="g" then p.Material=Enum.Material.Neon;p.Color=p.Color:Lerp(Color3.new(),.18) elseif k=="j" then p.Material=rec=="Neon" and Enum.Material.Neon or Enum.Material.SmoothPlastic;p.Reflectance=rec=="Neon" and 0 or .12 elseif k=="m" then p.Material=Enum.Material.Wood elseif k=="a" or k=="b" then p.Reflectance=.03 end end
local NS,NK=NumberSequence.new,NumberSequenceKeypoint.new
function V.novo(ids,pasta)
	local E={};local img=function(n) return ids.imagens[n] and "rbxassetid://"..ids.imagens[n] or "" end
	local function emissor(tex,t,f) local e=Instance.new("ParticleEmitter");e.Texture=img(tex);e.Enabled=false;e.Rate=0;e.LightEmission=1;e.LightInfluence=0;e.ZOffset=1;for k,v in t do e[k]=v end;if f then e.FlipbookLayout=f==4 and Enum.ParticleFlipbookLayout.Grid4x4 or Enum.ParticleFlipbookLayout.Grid2x2;e.FlipbookMode=f==4 and Enum.ParticleFlipbookMode.OneShot or Enum.ParticleFlipbookMode.Random end;return e end
	local some=NS({NK(0,0),NK(.7,.1),NK(1,1)});local NR=NumberRange.new;local PERP=Enum.ParticleOrientation.VelocityPerpendicular
	local function curva(a,b,c) return function(s) return NS({NK(0,a*s),NK(.25,b*s),NK(1,c*s)}) end end
	local T={
		faisca={"agulha",{Lifetime=NR(.25,.6),Speed=NR(12,34),SpreadAngle=Vector2.new(180,180),Acceleration=V3(0,-46,0),Drag=2,Transparency=some,Orientation=Enum.ParticleOrientation.VelocityParallel},nil,curva(.9,.7,0)},
		gota={"brilho",{Lifetime=NR(.4,.9),Speed=NR(8,20),SpreadAngle=Vector2.new(70,70),Acceleration=V3(0,-50,0),LightEmission=.5,Transparency=some},nil,curva(1.1,.9,0)},
		po={"fumaca",{Lifetime=NR(.5,1),Speed=NR(3,9),SpreadAngle=Vector2.new(85,85),Drag=4,LightEmission=.25,LightInfluence=.6,Transparency=NS({NK(0,.45),NK(1,1)}),Rotation=NR(0,360),RotSpeed=NR(-40,40)},4,curva(1.2,2.4,3.4)},
		fumaca={"fumaca",{Lifetime=NR(.5,1.1),Speed=NR(4,11),SpreadAngle=Vector2.new(180,180),Drag=5,LightEmission=.4,Transparency=NS({NK(0,.35),NK(1,1)}),Rotation=NR(0,360)},4,curva(1.6,3.2,4.4)},
		estouro={"estouro",{Lifetime=NR(.42,.46),Speed=NR(0,0),Transparency=NS(0),Rotation=NR(0,360),ZOffset=2},4,curva(9,11,12)},
		brilho={"estrela",{Lifetime=NR(.38,.42),Speed=NR(0,0),Transparency=NS(0),RotSpeed=NR(60,90),ZOffset=3},nil,curva(1,7,0)},
		onda={"anel",{Lifetime=NR(.55,.6),Speed=NR(.01,.01),Transparency=NS({NK(0,0),NK(1,1)}),Orientation=PERP,RotSpeed=NR(90,90)},nil,curva(1,9,14)},
		racha={"racha",{Lifetime=NR(1.8,2),Speed=NR(.01,.01),Transparency=NS({NK(0,0),NK(.5,.3),NK(1,1)}),Orientation=PERP,Rotation=NR(0,360)},nil,curva(8,9,9)},
		sigilo={"sigilo",{Lifetime=NR(1.9,2),Speed=NR(.01,.01),Transparency=NS({NK(0,0),NK(.75,.1),NK(1,1)}),Orientation=PERP,RotSpeed=NR(70,70)},nil,curva(0,9,9.5)},
		raio={"raio",{Lifetime=NR(.12,.3),Speed=NR(0,2),SpreadAngle=Vector2.new(180,180),Transparency=NS(0),Rotation=NR(0,360)},2,curva(6,7,5)},
		corte={"risco",{Lifetime=NR(.24,.28),Speed=NR(0,0),Transparency=NS({NK(0,0),NK(.5,0),NK(1,1)}),ZOffset=4},nil,curva(13,16,15)},
		risco={"risco",{Lifetime=NR(.18,.3),Speed=NR(0,0),Transparency=some,ZOffset=2},nil,curva(6,8,0)},
	}
	local LIG={estouro=true,raio=true,onda=true}
	function E.emite(nome,pos,n,cor,esc,giro)
		local q=T[nome];if nome=="suga" then for _=1,math.min(n,16) do local d=V3(math.random()-.5,math.random()-.3,math.random()-.5).Unit*(5+math.random()*4);local p=Instance.new("Part");p.Size=V3(.22,.22,.22);p.Shape=Enum.PartType.Ball;p.Material=Enum.Material.Neon;p.Color=cor or Color3.new(1,1,1);p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CastShadow=false;p.Position=pos+d;p.Parent=pasta;local t=.3+math.random()*.35;game:GetService("TweenService"):Create(p,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=pos,Size=V3(.05,.05,.05)}):Play();DEB:AddItem(p,t) end;return end
		if not q then return end;local p=Instance.new("Part");p.Size=V3(.2,.2,.2);p.Transparency=1;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CastShadow=false;p.CFrame=CF(pos);p.Parent=pasta
		local e=emissor(q[1],q[2],q[3]);e.Color=ColorSequence.new(cor or Color3.new(1,1,1));e.Size=q[4](esc or 1);local k=math.clamp(esc or 1,.3,1);if k<1 then e.Speed=NumberRange.new(e.Speed.Min*k,e.Speed.Max*k);e.Acceleration=e.Acceleration*k end;if nome=="corte" then local g=math.deg(giro or 0);e.Rotation=NumberRange.new(-g,-g) end;e.Parent=p;e:Emit(nome=="risco" and math.min(n,6) or n or 1)
		if LIG[nome] then local l=Instance.new("PointLight");l.Color=cor or Color3.new(1,1,1);l.Range=16;l.Brightness=2.5;l.Shadows=false;l.Parent=p;game:GetService("TweenService"):Create(l,TweenInfo.new(.4),{Brightness=0}):Play() end
		DEB:AddItem(p,2.3) end
	local SS=game:GetService("SoundService");local S={};for n,i in ids.sons do local s=Instance.new("Sound");s.Name=n;s.SoundId="rbxassetid://"..i;s.Volume=.5;s.Parent=SS;S[n]=s end;E.sons=S;E.volume=1
	function E.som(n,v,tom,dur) local s=S[n];if not s or E.mudo then return end;local c=s:Clone();c.Volume=(v or .6)*.75*E.volume;c.PlaybackSpeed=tom or 1;c.Parent=SS;if dur then c.Looped=true end;c:Play();DEB:AddItem(c,dur or 4) end
	return E
end
return V
