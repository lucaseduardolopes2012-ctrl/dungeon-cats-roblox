-- filhotes: caixinhas, coleção, quintal da casinha que junta moedas e os favoritos que andam atrás do gato
return function(J)
local Da=J.Da;local M=Da;local D=J.C.D;local S=J.C.S;local U=J.u;local cor=U.cor;local V,V3,CF,ANG=Vector2.new,Vector3.new,CFrame.new,CFrame.Angles;local PI=math.pi;local rnd=Random.new();local s=J.sv;local im=J.im
M.FILHO={laranjinha={n="Laranjinha",r=1,d="Só tem um neurônio, e hoje ele tirou folga."},frajola={n="Frajolinha",r=1,d="De smoking para um jantar que é ração."},fumaca={n="Fumaça",r=1,d="Aparece do nada e some com o seu lanche."},malhada={n="Malhadinha",r=1,d="Três cores e zero paciência."},branquelo={n="Floquinho",r=1,d="Branquinho por fora. Já rolou na lama hoje."},biscoito={n="Biscoito",r=1,d="Deixou no forno um minutinho a mais."},pao={n="Pãozinho",r=2,d="Quentinho, macio e não deixa ninguém passar manteiga."},sushi={n="Sushizinho",r=2,d="Peixe em cima, gato embaixo. Todo mundo sai ganhando."},caixinha={n="Encaixotado",r=2,d="O brinquedo custou caro. Ele preferiu a caixa."},lixeirinha={n="Lixeirinha",r=2,d="Revirou o lixo e achou um lar."},melancia={n="Melancinha",r=2,d="Refrescante. Cuidado com os caroços."},abelhinha={n="Abelhinha",r=3,d="Faz mel, faz zum-zum e faz birra."},cacto={n="Espetinho",r=3,d="Quer carinho. Ninguém tem coragem."},bruxinho={n="Bruxinho",r=3,d="Transformou a ração em ração. Ficou igual."},astronauta={n="Astronautinha",r=3,d="Foi à Lua conferir se era de queijo."},dragaozinho={n="Dragãozinho",r=4,d="Cuspiu fogo uma vez. Foi soluço."},unicornio={n="Unicorninha",r=4,d="Brilha no escuro. Dorme no claro."},fantasminha={n="Buuuzinho",r=4,d="Tem medo de aspirador, mesmo já estando morto."},galaxia={n="Via Láctea",r=5,d="Tem um universo inteiro na barriga. E ainda pede ração."},aspiradorzinho={n="Aspiradorzinho",r=5,d="Ninguém desconfia dele. Aja naturalmente."}}
M.ORD_FILHO={"laranjinha","frajola","fumaca","malhada","branquelo","biscoito","pao","sushi","caixinha","lixeirinha","melancia","abelhinha","cacto","bruxinho","astronauta","dragaozinho","unicornio","fantasminha","galaxia","aspiradorzinho"}
local RAR={{n="Comum",m="comum",c="#6fbf7a",g=4},{n="Raro",m="raro",c="#4aa3ff",g=10},{n="Épico",m="épico",c="#b56bff",g=25},{n="Lendário",m="lendário",c="#ff9a2a",g=60},{n="Secreto",m="secreto",c="#ff3a6a",g=150}};M.RAR=RAR
-- chance de cada raridade, em mil
M.CAIXA={cx_simples={n="Caixinha simples",p=30,o={780,190,28,2,0}},cx_boa={n="Caixinha boa",p=120,o={350,480,145,24,1}},cx_ouro={n="Caixinha de ouro",p=400,o={0,350,450,180,20}}};M.ORD_CAIXA={"cx_simples","cx_boa","cx_ouro"}
local VAGA={60,120,250,500};local HORAS=8
s.fi=s.fi or {};s.fo=s.fo or {};s.cx=s.cx or {cx_simples=1};s.mora=s.mora or {};s.seg=s.seg or {};s.vg=s.vg or 4;s.pend=s.pend or 0
local F={};J.fil=F;local function agora() local ok,t=pcall(function() return workspace:GetServerTimeNow() end);return ok and type(t)=="number" and t or os.time() end
function F.le(id) local o=string.sub(id,-1)=="*";return o and string.sub(id,1,-2) or id,o end -- "pao*" é o pão dourado
function F.tem(id) local k,o=F.le(id);return (o and s.fo or s.fi)[k] or 0 end
function F.rende(id) local k,o=F.le(id);local q=M.FILHO[k];return q and RAR[q.r].g*(o and 4 or 1) or 0 end
function F.taxa(l) local n=0;for _,id in l or s.mora do n+=F.rende(id) end;return n end
function F.limpa() for _,q in {{s.mora,s.vg},{s.seg,3}} do local l=q[1];local c={};for i=#l,1,-1 do local id=l[i];c[id]=(c[id] or 0)+1;if not M.FILHO[(F.le(id))] or c[id]>F.tem(id) or i>q[2] then table.remove(l,i) end end end end
function F.acerta() local t=agora();local r=F.taxa();if s.jt and t>s.jt then local tx=r*HORAS;s.pend=math.max(s.pend,math.min(tx,s.pend+r*(t-s.jt)/3600)) end;s.jt=t end -- junta até 8 horas, mesmo com o jogo fechado
function F.junto() F.acerta();return math.floor(s.pend) end
function F.pega() local n=F.junto();if n<1 then return 0 end;s.pend-=n;s.cofre+=n;J.salva();J.som("moeda",-3);J.som("combo",-6,1.2);return n end
function F.descob() local n=0;for _,k in M.ORD_FILHO do if (s.fi[k] or 0)+(s.fo[k] or 0)>0 then n+=1 end end;return n end
function F.caixas() local n=0;for _,k in M.ORD_CAIXA do n+=s.cx[k] or 0 end;return n end
function F.ganha_caixa(k,n) s.cx[k]=(s.cx[k] or 0)+(n or 1);J.salva() end
local function mudou() J.salva();if J.am then J.am.diz_ficha() end end
F.limpa();F.acerta()
function F.abre(k)
	if (s.cx[k] or 0)<1 or F.rev then return end;s.cx[k]-=1;local u=rnd:NextInteger(1,1000);local r=1;for i,p in M.CAIXA[k].o do if u<=p then r=i;break end;u-=p end
	local L={};for _,q in M.ORD_FILHO do if M.FILHO[q].r==r then table.insert(L,q) end end;local q=L[rnd:NextInteger(1,#L)];local nov=(s.fi[q] or 0)+(s.fo[q] or 0)==0;s.fi[q]=(s.fi[q] or 0)+1
	F.acerta();if nov and #s.mora<s.vg then table.insert(s.mora,q) end;if nov and #s.seg<3 then table.insert(s.seg,q) end;mudou();J.fv=q;F.mostra(k,q,nov)
end
-- cliques do livro que são daqui
function F.clica(id)
	local v=J.fv or "laranjinha";local function vai(l,mx) local i=table.find(l,v);if i then table.remove(l,i) elseif #l<mx then table.insert(l,v) else J.som("aviso",-6,.7);return end;J.som("miau",-6,1.5);mudou();J.remonta() end
	if string.sub(id,1,3)=="fv_" then J.fv=string.sub(id,4);J.som("miau",-9,1.6);J.remonta();return true
	elseif id=="f_casa" then F.acerta();vai(s.mora,s.vg);return true elseif id=="f_seg" then vai(s.seg,3);return true
	elseif id=="f_ouro" then local k=F.le(v);if (s.fi[k] or 0)<3 then return true end;F.acerta();s.fi[k]-=3;local nv=(s.fo[k] or 0)==0;s.fo[k]=(s.fo[k] or 0)+1;F.limpa();if nv then if #s.mora<s.vg then table.insert(s.mora,k.."*") end;if #s.seg<3 then table.insert(s.seg,k.."*") end end;mudou();J.fv=k.."*";F.mostra(nil,k.."*",nv);J.remonta();return true
	elseif id=="f_pega" then F.pega();J.remonta();return true
	elseif id=="f_vaga" then local p=VAGA[s.vg-3];if not p or s.cofre<p then J.som("aviso",-6,.7);return true end;F.acerta();s.cofre-=p;s.vg+=1;J.som("poder",-3);mudou();J.remonta();return true
	elseif string.sub(id,1,3)=="ab_" then F.abre(string.sub(id,4));return true
	elseif string.sub(id,1,3)=="cp_" then local k=string.sub(id,4);local q=M.CAIXA[k];if s.cofre<q.p then J.som("aviso",-6,.7);J.am.diz("Faltam "..(q.p-s.cofre).." moedas") else s.cofre-=q.p;F.ganha_caixa(k);J.som("moeda",-3) end;J.remonta();return true end
end
function F.vaga() return VAGA[s.vg-3] end
-- ---------- a caixinha abrindo na tela
local novo=J.cria;local gui=J.gui;local MEIO=V(.5,.5);local W=Color3.new(1,1,1);local TI=cor("#3a1d5a")
local gz=novo("ScreenGui",{Name="AbreCaixa",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=8,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},J.pg);local ez=novo("UIScale",{},gz);local function mede() local v=workspace.CurrentCamera.ViewportSize;ez.Scale=math.max(.2,math.min(v.X/1400,v.Y/720)) end;mede();workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(mede)
local tl=novo("ImageButton",{Name="Caixinha",Size=UDim2.fromScale(1,1),BackgroundColor3=cor("#0a0316"),BackgroundTransparency=.2,Image="",AutoButtonColor=false,Visible=false,ZIndex=40},gz)
local function disco(i,z,c,tr,zi) return novo("ImageLabel",{BackgroundTransparency=1,Image=im(i),ImageColor3=c,ImageTransparency=tr,AnchorPoint=MEIO,Position=UDim2.fromScale(.5,.42),Size=UDim2.fromOffset(z,z),ZIndex=zi},tl) end
local ha,r1,r2=disco("brilho",760,W,.3,41),disco("runa",520,W,.35,42),disco("runa",380,W,.4,42);local fig=J.ade(tl,"fi_cx_simples",{AnchorPoint=MEIO,Position=UDim2.fromScale(.5,.42),Size=UDim2.fromOffset(300,300),ZIndex=44})
local nN=J.letra(tl,{pos=UDim2.new(.5,0,.42,170),anc=V(.5,0),w=900,z=64,c=W,b=cor("#1a0529"),al=1,zi=45});local nR=J.mao(tl,"",32,W,{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.42,-262),Size=UDim2.fromOffset(700,42),ZIndex=45,TextStrokeColor3=TI});local nD=J.mao(tl,"",27,cor("#fff3d6"),{AnchorPoint=V(.5,0),Position=UDim2.new(.5,0,.42,252),Size=UDim2.fromOffset(900,36),ZIndex=45,TextStrokeColor3=TI})
local bt=novo("ImageButton",{BackgroundTransparency=1,Image=im("carimbo"),AnchorPoint=MEIO,Position=UDim2.new(.5,0,1,-58),Size=UDim2.fromOffset(330,84),Rotation=-1.5,ZIndex=46,Visible=false},tl);local btT=J.letra(bt,{x=15,y=20,w=300,z=32,c=cor("#fff3d6"),al=1,zi=47})
function F.mostra(cx,id,nov) local k,o=F.le(id);local q=M.FILHO[k];F.rev={t=0,cx=cx,id=id,nov=nov,q=q,o=o,c=cor(o and "#ffd23a" or RAR[q.r].c)};if J.solta_dedos then J.solta_dedos() end;tl.Visible=true;bt.Visible=false;nN:set("");nR.Text="";nD.Text="";J.troca(fig,"fi_"..(cx or k));if not cx then F.rev.t=.55 end end
local function fecha() F.rev=nil;tl.Visible=false;F.fechou=os.clock();if J.tela~="" and J.remonta then J.remonta() end end
tl.Activated:Connect(function() local R=F.rev;if R and R.t>2.1 then fecha() end end)
bt.Activated:Connect(function() local R=F.rev;if R and R.t>1.7 and R.cx and (s.cx[R.cx] or 0)>0 then local c=R.cx;fecha();F.abre(c) end end)
function F.ocupado() return F.rev~=nil or os.clock()-(F.fechou or -9)<.25 end
local function anima(d)
	local R=F.rev;if not R then return end;R.t+=d;local t=R.t;local c=R.c;r1.Rotation=t*40;r2.Rotation=-t*30;r1.ImageColor3=c;r2.ImageColor3=c;ha.ImageColor3=c
	if t<1.15 then local a=t/1.15;local z=280*(1+.12*a);fig.Size=UDim2.fromOffset(z*(1+.05*math.sin(t*34)*a),z*(1-.06*math.sin(t*34)*a));fig.Rotation=math.sin(t*46)*13*a*a;ha.ImageTransparency=1-.55*a;r1.ImageTransparency=1-.6*a*a;r2.ImageTransparency=1-.6*a*a;if math.floor(t*6)~=R.ti then R.ti=math.floor(t*6);J.som("ui",-8,.8+t*.7) end;return end
	if not R.ab then R.ab=true;J.som("poder");J.som("miau",-2,1.6);J.vibra();J.troca(fig,(R.o and "fo_" or "fi_")..(F.le(R.id)));fig.Rotation=0;nN:cor(c:Lerp(W,.35));nN:set(R.q.n..(R.o and " de ouro" or ""));nR.Text=(R.nov and "Novo!  " or "")..RAR[R.q.r].n;local n=F.tem(R.id);nD.Text=R.nov and R.q.d or "Agora você tem "..n..(not R.o and n>=3 and ". Dá para juntar 3 e fazer um dourado!" or ".") end
	local u=t-1.15;local k=1-math.exp(-u*7)*math.cos(u*16);local z=340*k;fig.Size=UDim2.fromOffset(z,z);fig.Rotation=4*math.sin(t*2.2);local fl=math.max(0,1-u*3);ha.ImageTransparency=.35-.35*fl;ha.Size=UDim2.fromOffset(760+500*fl,760+500*fl);r1.ImageTransparency=.35;r2.ImageTransparency=.4
	if u>.55 and R.cx and (s.cx[R.cx] or 0)>0 and not bt.Visible then bt.Visible=true;btT:set("Abrir outra ("..s.cx[R.cx]..")") end
end
-- ---------- no mundo
local pasta=Instance.new("Folder");pasta.Name="Filhotes";pasta.Parent=workspace;local G=J.MODELOS:FindFirstChild("filhotes");local MP=D.mapa.filhotes or {}
local function peca(n,e,sombra) local o=G and G:FindFirstChild(n);local q=MP[n];if not (o and q) then return nil end;local m=o:Clone();m.Anchored=true;m.CanCollide=false;m.CanTouch=false;m.CanQuery=false;m.CastShadow=sombra==true and J.leve==0;m.Size=V3(q.s[1],q.s[2],q.s[3])*e*S;m.Parent=pasta;return {m=m,c=CF(q.c[1]*e*S,q.c[2]*e*S,q.c[3]*e*S)} end
local function bicho(id,e) local k,o=F.le(id);local b=peca(k,e,true);if b and o and D.ids.imagens["fo_"..k] then b.m.TextureID="rbxassetid://"..D.ids.imagens["fo_"..k] end;return b end
local function poe(b,x,y,z,ry,rz) b.m.CFrame=CF(x*S,y*S,z*S)*ANG(rz or 0,ry,0)*b.c end
F.peca=peca
-- fila que segue um gato: cada filhote mira o lugar do da frente e vai aos pulinhos
local fila={};local function larga_fila(q) for _,b in q.l do b.m:Destroy() end end
local function segue(dono,l,d) local q=fila[dono];local ch=table.concat(l,",");if not q or q.ch~=ch then if q then larga_fila(q) end;q={ch=ch,l={}};fila[dono]=q;for i,id in l do if i>3 then break end;local b=bicho(id,.60);if b then b.p=dono.p-V(0,.3*i);b.ang=0;b.f=i*1.7;table.insert(q.l,b) end end end
	q.vivo=true;local v=dono.v or Vector2.zero;q.h=q.h or V(0,1);if v.Magnitude>.8 then local n=q.h:Lerp(v.Unit,math.min(1,d*6));if n.Magnitude>.05 then q.h=n.Unit end end;local h=q.h;local la=V(-h.Y,h.X)
	for i,b in q.l do local al=dono.p+(i==1 and la*.80-h*.18 or i==2 and la*-.80-h*.18 or h*-.95);local w=al-b.p;local di=w.Magnitude;if di>5 then b.p=al;w=Vector2.zero;di=0 end -- um de cada lado e um atrás
		b.anda=di>(b.anda and .06 or .30);if b.anda then b.p+=w.Unit*math.min(math.min(di*6,8)*d,di);local df=(math.atan2(w.X,w.Y)-b.ang+PI)%(2*PI)-PI;b.ang+=df*math.min(1,d*10);b.f+=d*13 else local df=(-b.ang+PI)%(2*PI)-PI;b.ang+=df*math.min(1,d*2);b.f+=d*2.2 end
		poe(b,b.p.X,b.anda and .20*math.abs(math.sin(b.f)) or 0,b.p.Y,b.ang,b.anda and .12*math.cos(b.f*2) or .035*math.sin(b.f)) end end
-- os 16 quintais da praça, em duas ruas de cada lado
local LX={};for i=0,15 do local l=i%2==0 and -1 or 1;LX[i+1]=V(l*(13.7+(i//4)*3.95),(i//2)%2==0 and -3.35 or 3.05) end;F.LX=LX;F.lote=0;local casas={}
function F.recebe(l,meu) casas={};for _,q in l do casas[q.l]=q end;F.lote=meu or 0;if J.pr and J.pr.lotes then for i,L in J.pr.lotes do L.velho=true end end end
local function tira_l(L) for _,b in L.b or {} do b.m:Destroy() end;if L.casa then L.casa.m:Destroy();L.casa=nil end;if L.pote then L.pote.m:Destroy();L.pote=nil end;L.b={};L.ch=nil end
function F.praca(P) P.lotes={};for i,p in LX do local L={p=p,b={},i=i,ch=nil,rot={p=p-V(0,1.0),y=2.3,t="",s="",c=cor("#fff3d6"),some=true}};local ch=peca("lote",1);if ch then poe(ch,p.X,.05,p.Y,0);L.chao=ch end;table.insert(P.rot,L.rot);P.lotes[i]=L end
	for i=0,3 do for l=-1,1,2 do local r=peca("rua",1);if r then poe(r,l*(13.7+i*3.95),.02,-.15,0) end end end
	table.insert(P.obs,{p=V(4.55,-4.95),r=.55});for i,k in M.ORD_CAIXA do local b=peca(k,.72,true);if b then local x=3.75+(i-1)*.80;poe(b,x,0,-4.95,(2-i)*.18);P.cxs=P.cxs or {};table.insert(P.cxs,{b=b,x=x,f=i}) end end end
function F.larga() pasta:ClearAllChildren();fila={} end
local function lotes(P,g,d)
	for i,L in P.lotes do local q=casas[i];local perto=math.abs(L.p.X-g.p.X)<10.5;local meu=i==F.lote
		local ch=q and perto and (q.n.."|"..table.concat(meu and s.mora or q.c,",")) or "";if ch~=L.ch then local nv=L.ch==nil or L.ch=="";tira_l(L);L.ch=ch;L.rot.some=ch==""
			if ch~="" then L.casa=peca("casa",.82,true);if L.casa then poe(L.casa,L.p.X,.05,L.p.Y-.92,0) end;L.q=q;for j,id in meu and s.mora or q.c do if j>8 then break end;local b=bicho(id,.78);if b then b.x=L.p.X-1.42+((j-1)%4)*.76;b.z=L.p.Y+.42+((j-1)//4)*.78;b.f=i*1.3+j*2.1;b.r=rnd:NextNumber(-.35,.35);table.insert(L.b,b) end end
				if meu then L.pote=peca("pote",.95,true);if L.pote then poe(L.pote,L.p.X+1.42,.05,L.p.Y-.55,0) end end;L.rot.t=meu and "Sua casinha" or "Casa de "..q.n;L.rot.c=meu and cor("#ffe08a") or cor("#fff3d6");L.rot.s=#(meu and s.mora or q.c).." filhotes" end end
		if ch~="" then for _,b in L.b do local t=J.tt+b.f;local pu=math.max(0,math.sin(t*.9+b.f*3)-.86)*7;poe(b,b.x,.075+.10*pu*math.abs(math.sin(t*9)),b.z,b.r+.22*math.sin(t*.7),.03*math.sin(t*1.7)) end
			if meu then L.tj=(L.tj or 0)-d;if L.tj<=0 then L.tj=1;L.nj=F.junto();L.rot.s=L.nj>0 and "tem "..L.nj.." moedas no pote" or "rende "..F.taxa().." por hora" end
				if J.fase=="praca" and J.tela=="" and (g.p-(L.p+V(1.42,-.35))).Magnitude<.85 and (L.nj or 0)>0 then local n=F.pega();L.nj=0;L.tj=0;if n>0 then J.fala(L.p+V(1.42,-.55),"+"..n.." moedas",cor("#ffe08a"),1.3);J.puf(L.p+V(1.42,-.55),cor("#ffd84a"),26,5) end end end end end end
function F.vai_casa() local g=J.G[1];local L=LX[F.lote];if not g or not L or J.fase~="praca" then return end;local em=(g.p-L).Magnitude<2.6;g.p=em and V(0,1.7) or L+V(1.42,1.05);g.v=Vector2.zero;J.som("cai",-8,1.6);J.puf(g.p,g.c or cor("#ffe08a"),16,4);return not em end
function F.perto_casa() local g=J.G[1];local L=LX[F.lote];return g and L and (g.p-L).Magnitude<2.6 end
function F.passo(d)
	anima(d);for _,q in fila do q.vivo=false end;local P=J.pr
	if P and J.G[1] then lotes(P,J.G[1],d);for _,q in P.cxs or {} do poe(q.b,q.x,.05*math.abs(math.sin(J.tt*2.4+q.f)),-4.95,.12*math.sin(J.tt*1.3+q.f)) end;segue(J.G[1],s.seg,d);for _,g in P.vl do if g.filh and g.longe<9 then segue(g,g.filh,d) end end
	elseif J.fase=="jogo" and J.G[1] and not J.camLivre and not J.G[1].fan then segue(J.G[1],s.seg,d) end
	for k,q in fila do if not q.vivo then larga_fila(q);fila[k]=nil end end
end
end
