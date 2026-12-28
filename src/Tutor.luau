-- tutorial jogável: Seu Bigode ensina uma coisa por vez, e só passa quando a pessoa faz. Também mostra as dicas rápidas da fuga.
return function(J)
local Da=J.Da;local V=Vector2.new;local U=J.u;local cor=U.cor;local novo=J.cria;local W=Color3.new(1,1,1);local TI,CR=J.CO.TI,J.CO.CR;local cam=workspace.CurrentCamera;local UI=game:GetService("UserInputService")
local T={on=false,p=0};J.tut=T;Da.SALA.tutor={n="Tutorial",c="#8affb8"}
function T.eh() local m=J.mapa["0,0"];return m~=nil and m.t=="tutor" end
function T.precisa() local s=J.sv;return not s.tut and not s.viu and not s.ponto and (s.cap or 0)==0 end
-- ---------- faixa de fala, brilho no botão e "pular"
local gui=novo("ScreenGui",{Name="Tutorial",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=6,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},J.pg);local es=novo("UIScale",{},gui)
local bx=J.cx({AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,0,96),Size=UDim2.fromOffset(640,112)},gui,CR);local bq=J.letra(bx,{x=26,y=6,w=420,z=26,c=J.CO.VE,al=0,zi=2,t="Seu Bigode"});local bt=J.mao(bx,"",29,TI,{Position=UDim2.fromOffset(26,36),Size=UDim2.fromOffset(592,72),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=2})
local pt={};for i=1,7 do local f=novo("Frame",{BorderSizePixel=0,AnchorPoint=V(.5,.5),Position=UDim2.fromOffset(462+i*21,22),Size=UDim2.fromOffset(13,13),ZIndex=2},bx);novo("UICorner",{CornerRadius=UDim.new(.5,0)},f);pt[i]=f end
local pu=novo("ImageButton",{Name="PULATUT",BackgroundTransparency=1,Image=J.im("carimbo"),AnchorPoint=V(1,0),Position=UDim2.new(1,-16,0,104),Size=UDim2.fromOffset(176,56),Rotation=-1.5,ZIndex=5},gui);J.letra(pu,{x=8,y=12,w=160,z=23,c=CR,al=1,zi=6,t="Pular tutorial"})
local an=novo("ImageLabel",{BackgroundTransparency=1,Image=J.im("fx_anel"),ImageColor3=cor("#8affb8"),AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Visible=false,ZIndex=9})
local function brilha(b) if an.Parent~=b then an.Parent=b end;an.Visible=b~=nil end
local function diz(t,tot) bt.Text=t;pu.Visible=tot~=nil;for i,f in pt do f.Visible=tot~=nil and i<=tot;f.BackgroundColor3=i<T.p and cor("#5ac07a") or i==T.p and cor("#ffb04a") or cor("#d8c4a0") end end
-- ---------- lições
local luz;local LUZ_P=V(2.7,-.5)
local function caixa(p,i) local b=J.boneco("movel","o_caixote",1.05);if not b then return end;b:pose(p,0,0);local o={b=b,p=p,r=.5,cx=true,sq=1,i=i};table.insert(J.obs,o);J.puf(p,cor("#d8a060"),10,3);return o end
local function some_luz() if luz then for _,o in luz do o:Destroy() end;luz=nil end end
local function zona() local g=J.G[1];local p=g.p;J.som("aviso",-6,1);J.avisa(nil,{c=true,p=p,r=1.35},1.35,function(a) if not T.on or T.p~=4 then return end;local ok=not J.na_zona(a,J.G[1].p,J.G[1].r);J.bate_zona(a,cor("#ff7a6a"),"O treino do Seu Bigode");if ok then T.n+=1;J.fala(J.G[1].p,"DESVIOU!",cor("#8affb8"),1.1) end;T.z=.5 end) end
local L={
	{b="anda",t=function(q) return q and "Arraste o polegar no lado esquerdo da tela e ande até a luz verde." or "Ande até a luz verde com W, A, S e D." end,ini=function() luz={};for i,q in {{3.0,"brilho",.06},{2.1,"fx_anel",.08},{1.5,"runa",.09}} do J.chao_(LUZ_P,q[1],q[2],cor("#6affa8"),q[3]);local o=J.chao_ult;if o then table.insert(luz,o) end end end,ok=function() return (J.G[1].p-LUZ_P).Magnitude<.85 end},
	{b="ataca",t=function(q) return q and "Segure o botão da garra para atacar. Quebre as três caixas!" or "Segure o botão do mouse para atacar. Quebre as três caixas!" end,ini=function() some_luz();T.cx={caixa(V(-2.6,-1.2),901),caixa(V(-3.2,.9),902),caixa(V(-.4,-1.6),903)} end,ok=function() for _,o in T.cx do if table.find(J.obs,o) then return false end end;return true end},
	{b="ataca",t=function() return "Um pepino! O golpe mira sozinho no monstro mais perto. Acabe com ele!" end,ini=function() J.nasce("pepino",J.lugar(.6) or V(0,-1.5),.8) end,ok=function() return #J.mon==0 end},
	{b="anda",t=function() return "Vermelho no chão é golpe chegando. Saia de cima antes de encher! Desvie de três." end,ini=function() T.n=0;T.z=1.2 end,q=function(d) if T.z then T.z-=d;if T.z<=0 then T.z=nil;if T.n<3 then zona() end end end end,ok=function() return T.n>=3 end},
	{b="truque",t=function(q) return (q and "Aperte a varinha" or "Aperte Q").." para soltar o truque do seu gato. Cada sala limpa ajuda a recarregar." end,ini=function() J.carga=J.carga_mx();for _=1,3 do J.nasce("pulga",J.lugar(.5) or V(1,-1.5),.7) end end,q=function() if J.carga<J.carga_mx() then T.us=true;brilha(nil) end end,ok=function() return T.us and #J.mon==0 end},
	{b="bomba",t=function(q) return (q and "Aperte a bomba" or "Aperte E").." e corra! Ela quebra tudo, até parede com sala secreta. Mas também machuca você." end,ini=function() J.bombas=1;T.cx={caixa(V(0,-1.4),911),caixa(V(1,-1.6),912),caixa(V(-1,-1.6),913)} end,q=function() if #J.bom>0 then T.us=true;brilha(nil) end end,ok=function() return T.us and #J.bom==0 end},
	{t=function() return "" end,ini=function() J.esco.abre();J.esco.txt="Cada adesivo deixa seu gato mais forte até o fim da partida" end,ok=function() return J.esco.L==nil end}}
local function passo_(i) T.p=i;T.t=0;T.us=false;T.es=nil;local q=L[i];if q.ini then q.ini() end;diz(q.t(UI.TouchEnabled),#L);brilha(UI.TouchEnabled and q.b and J.botoes[q.b] or nil) end
function T.mostra(o) if not T.on then return true end;return o==J.botoes.anda or (o==J.botoes.ataca and T.p>=2) or (o==J.botoes.truque and T.p>=5) or (o==J.botoes.bomba and T.p>=6) end
function T.novo() J.am.modo="segue";J.zera();J.mapa={["0,0"]={p=V(0,0),t="tutor",sem=4,limpa=true,vista=false,sabe=true,itens={},obs={},dir={}}};J.aqui="0,0";J.sala("");if not J.folha then J.anuncio(J.titulo(1),J.nome_cap()) end end
function T.comeca() T.on=true;T.fi=nil;T.pr=nil;T.p=0;T.w=1.1;diz("Olá, gatinho novo! Eu sou o Seu Bigode. Vou te ensinar rapidinho.",#L);if not J.lojista_ then J.lojista() end end
function T.para() if T.on or gui.Enabled then T.on=false;some_luz();brilha(nil);gui.Enabled=false end;T.dic=nil end
local function acaba() if T.fi then return end;T.fi=true;brilha(nil);local s=J.sv;local vai=T.volta;T.volta=nil;s.tut=true;J.salva();J.fase="vira";if vai then J.vira_sala(function() J.casa() end,3.3) else J.vira_sala(J.novo,1.55) end end
pu.Activated:Connect(function() if T.on and not T.fi then J.som("ui");acaba() end end)
-- ---------- dica rápida, sem travar nada (fuga)
function T.dica(t,s) T.dic={t=0,s=s};T.p=0;diz(t,nil) end
function T.passo(d)
	if T.dic and not T.on then local q=T.dic;q.t+=d;if q.t>q.s or J.fase~="jogo" then T.dic=nil end end
	local on=(T.on and not T.fi or T.dic~=nil) and J.fase=="jogo" and J.tela=="" and not J.mapao and not J.entr and not J.folha and not (T.on and T.p==#L);if gui.Enabled~=on then gui.Enabled=on end;if on then local v=cam.ViewportSize;es.Scale=math.max(.2,math.min(v.X/1400,v.Y/720));if T.on then bx.Position=UDim2.new(.5,74,0,92) else bx.Position=UDim2.new(.5,0,0,128) end end
	if not T.on or T.fi or J.fase~="jogo" or J.folha then return end
	if J.vidas<3 then J.vidas=J.vmax;J.fala(J.G[1].p,"De novo, com calma",cor("#8affb8"),1.1) end;local z=1.35+.16*math.sin(J.tt*7);if an.Visible then an.Size=UDim2.fromScale(z,z);an.ImageTransparency=.05+.25*math.abs(math.sin(J.tt*3.5)) end
	if T.w then T.w-=d;if T.pr and T.w<1.2 then T.pr=nil;J.carimba("Você está pronto!") end;if T.w<=0 then T.w=nil;if T.p>=#L then acaba() else passo_(T.p+1) end end;return end
	local q=L[T.p];T.t+=d;if q.q then q.q(d) end;if T.t>.4 and q.ok() then J.som("combo",-3,1.2);J.G[1].fst=.75;brilha(nil);if T.p<#L then J.carimba(T.p%2==1 and "Boa!" or "Isso aí!");T.w=1.0 else T.w=3.7;T.pr=true end end end
end
