-- tudo que se vê: bonecos, gatos, salas, efeitos e câmera (cena.gd, anima.gd, felino.gd e o desenha() do jogo.gd)
return function(J)
local Da,C,D=J.Da,J.C,J.C.D;local S=C.S;local U=J.u;local cor,lang,un,gira=U.cor,U.lang,U.un,U.gira
local V=Vector2.new;local V3=Vector3.new;local Z0=Vector2.zero;local CF=CFrame.new;local ANG=CFrame.Angles;local PI=math.pi;local TAU=PI*2;local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max;local W=Color3.new(1,1,1)
local MODELOS=J.MODELOS;local cam=workspace.CurrentCamera;local rng=Random.new();local im=J.im
local fx=Instance.new("Folder");fx.Name="Efeitos";fx.Parent=workspace;local sala=Instance.new("Folder");sala.Name="Sala";sala.Parent=workspace;local vivos=Instance.new("Folder");vivos.Name="Vivos";vivos.Parent=workspace
local function novo(c,t,p) local o=Instance.new(c);for k,v in t do o[k]=v end;o.Parent=p;return o end;J.cria=novo
local function parte(t,cf,c,pai,mat,forma) local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.TopSurface=0;p.BottomSurface=0;if forma then p.Shape=forma end;p.Size=t;p.CFrame=cf;p.Color=c or W;p.Material=mat or Enum.Material.SmoothPlastic;p.Parent=pai or fx;return p end;J.parte=parte
-- tudo que se mexe no quadro vai numa lista e muda de lugar numa chamada só
local bp,bc,bn={},{},0;local TR;function J.move_tr(c) TR=c end;local function move(p,c) bn+=1;bp[bn]=p;bc[bn]=TR and TR*c or c end;function J.descarrega() if bn>0 then for i=#bp,bn+1,-1 do bp[i]=nil;bc[i]=nil end;workspace:BulkMoveTo(bp,bc,Enum.BulkMoveMode.FireCFrameChanged);bn=0 end end
J.move=move;local function p3(p,y) return V3(p.X*S,(y or 0)*S,p.Y*S) end;J.p3=p3
local DEIT=ANG(0,0,PI/2)
local function disco(r,c,tr,y,pai,mat) local q=parte(V3(.06,r*2*S,r*2*S),CF(0,-60,0),c,pai,mat or Enum.Material.Neon,Enum.PartType.Cylinder);q.Transparency=tr;return q end
local function tela(t,cf,img,c,pai) local p=parte(V3(t.X,t.Y,.05),cf,nil,pai);p.Transparency=1;local g=novo("SurfaceGui",{Face=Enum.NormalId.Back,LightInfluence=0,Brightness=1,SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud,PixelsPerStud=math.clamp(900/max(t.X,t.Y),8,120)},p);local i=novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),AnchorPoint=V(.5,.5),Position=UDim2.fromScale(.5,.5),Image=img,ImageColor3=c or W},g);return i,p end
J.tela=tela;function J.placa3(t,cf,n,c) return tela(t*S,cf,im(n),c,fx) end
-- ---------- clarão branco ou vermelho em quem apanha (poucos de cada vez, o celular agradece)
local hl={};for i=1,4 do hl[i]=novo("Highlight",{Enabled=false,OutlineTransparency=1,FillTransparency=1,DepthMode=Enum.HighlightDepthMode.Occluded},fx) end;local hn=0
local function pisca(o,c,a) if a<.06 or hn>=#hl then return end;hn+=1;local h=hl[hn];h.Adornee=o;h.FillColor=c;h.FillTransparency=1-min(.9,a);h.Enabled=true end
local function solta_hl() for i=hn+1,#hl do if hl[i].Enabled then hl[i].Enabled=false;hl[i].Adornee=nil end end;hn=0 end
-- ---------- bonecos de uma peça só
local ITM={moeda="moeda",peixe="o_peixe",chave="o_chave",bomba="o_bomba",bau="bau",ped="o_pedestal",pagina="o_livros"}
local function molde(g,n) local m=MODELOS:FindFirstChild(g);return m and m:FindFirstChild(n),D.mapa[g] and D.mapa[g][n] end
local function acha(g,n)
	if g=="mon" then local o,q=molde("monstros",n);if not q then return molde("chefes",n) end;return o,q elseif g=="item" then if string.sub(n,1,3)=="cx_" then return molde("filhotes",n) end;return molde("itens",ITM[n] or n) end
	local o,q=molde("cap"..(J.R and J.R.te or (J.cap-1)%8+1),n);if not o then for i=1,8 do o,q=molde("cap"..i,n);if o then break end end end;if not o then o,q=molde("extras",n) end;return o,q
end
local Bo={};Bo.__index=Bo
-- esqueleto: cada osso guarda onde nasce (na medida da malha); a pose vem do corpo(), com as mesmas contas do shader bicho
local function Rx(a) return ANG(a,0,0) end
local POSE0={bx=0,by=0,tw=0,bEx=0,bEy=0,bDx=0,bDy=0,pax=0,pay=0,pis=0}
local function liga_ossos(b,q)
	if not q.ossos then return end;local m=b.m;local raiz;for _,o in m:GetChildren() do if o:IsA("Bone") then raiz=o end end;if not raiz then return end
	local c=V3(q.c[1],q.c[2],q.c[3]);local O={};local rr=raiz.CFrame.Rotation;for _,o in raiz:GetChildren() do if o:IsA("Bone") then local n=string.match(o.Name,"_([^_]+)$");local p=q.ossos[n];if p then O[n]={o=o,p=V3(p[1],p[2],p[3]),r=rr*o.CFrame.Rotation} end end end
	b.os=O;b.raiz={o=raiz,p=-c,r=rr};b.cen=c;b.alt=q.c[2]+q.s[2]*.5;b.fundo=q.s[3]
end
function Bo:ossos(k,P) -- k = escala (vetor) da malha para o mundo; P = pose
	local O,Q=self.os,self.raiz;local inv=(CF(Q.p*k)*Q.r):Inverse();if self.kz~=k then self.kz=k;Q.o.CFrame=CF(Q.p*k)*Q.r end;local r=self.an;local y0,alt=r.y0 or 0,self.alt;local bx,by,tw=P.bx,P.by,P.tw
	local function col(h) h=max(0,h);local x,z=bx*h*h*alt,by*h*h*alt;return CF(x,-(x*x+z*z)/max(.3,alt)*.45,z)*ANG(0,tw*h,0) end
	local function poe(q,d) local w=d*CF(q.p);q.o.CFrame=inv*(CF((w.Position-self.cen)*k)*w.Rotation*q.r) end
	for i=1,4 do local q=O["col"..i];if q then poe(q,col(i/4)) end end
	local function sobe(p) return col((p.Y-y0)/max(.2,alt-y0)) end
	for l=-1,1,2 do local q=O[l>0 and "bE" or "bD"];if q then local a,b=l>0 and P.bEx or P.bDx,l>0 and P.bEy or P.bDy;poe(q,sobe(q.p)*CF(q.p)*Rx(-a)*ANG(0,0,b*l)*CF(-q.p)) end end
	local an=r.an or 0;if an>0 then for _,n in {"pE","pD","pEF","pET","pDF","pDT"} do local q=O[n];if q then local ph=P.pax+(string.sub(n,2,2)=="E" and 0 or PI)+(string.sub(n,3,3)=="T" and PI or 0);poe(q,CF(0,max(0,sin(ph))*P.pay*max(.09,an*.42),cos(ph)*P.pay*max(.10,an*.48))) end end end
	local f=P.pis;for _,n in {"palA","palF"} do local q=O[n];if q then local on=n=="palF" and (f>.72 or (f>.26 and not O.palA)) or n=="palA" and f>.26 and f<=.72;poe(q,on and sobe(q.p) or CF(0,-7,0)*sobe(q.p)) end end
end
function Bo:pose(p,y,ang,rot,esc)
	if self.morto then return end;self.p=p;if ang then self.ang=ang end;y=y or 0;esc=esc or Vector3.one;local e=self.e
	local z=self.t*esc*e*S;if not self.z or (self.z-z).Magnitude>.05 then self.z=z;self.m.Size=z end;local r=CF(p3(p,self.h*esc.Y+y))*ANG(0,self.ang,0);if rot then r*=CFrame.fromEulerAnglesYXZ(rot.X,rot.Y,rot.Z) end
	if self.os then self.qo=(self.qo or 0)+1;if J.leve<1 or self.boss_ or self.qo%2==0 or self.kz==nil then self:ossos(esc*e*S,self.pose_ or POSE0) end end;move(self.m,r*CF((self.c+V3(self.cx/e,-self.h/e,self.cz/e))*esc*e*S));if self.sb then move(self.sb,CF(p3(p,.03))*DEIT) end
end
function Bo:pisca(c,a) if not self.morto then pisca(self.m,c,a) end end
function Bo:ver(t) if self.vt~=t and not self.morto then self.vt=t;self.m.Transparency=t;if self.sb then self.sb.Transparency=t>.3 and 1 or .74 end end end
function Bo:some() if self.morto then return end;self.morto=true;self.m:Destroy();if self.sb then self.sb:Destroy() end;if self.luz then self.luz:Destroy() end end
function J.boneco(g,n,e,pai,semsb)
	local b=setmetatable({e=e,ang=0,cx=0,cz=0,p=Z0},Bo)
	if n=="descer" then b.s=V3(1.6,.1,1.6);b.t=b.s;b.c=V3(0,0,0);b.h=.05;b.m=disco(.8,cor("#1a5a9a"),.15,.04,vivos);b.pose=function(s,p) s.p=p;s.m.CFrame=CF(p3(p,.05))*DEIT end;local i,pt=tela(V(1.9,1.9)*S,CF(),im("espiral1"),cor("#7ad8ff"),b.m);b.gira=pt;return b end
	local o,q=acha(g,n);if not o and g=="item" and ITM[n] then o,q=acha("movel",ITM[n]) end;if not o then if g=="movel" then return nil end;o,q=molde("itens","o_presente");if not o then error("sem modelo "..g.." "..n) end end
	if g=="mon" then if Da.NOVO[n] then b.e*=Da.NOVO[n][2] end;local cc=Da.CEN[n];if cc then b.cx=-cc[1];b.cz=-cc[2] end end
	b.m=o:Clone();b.m.CastShadow=true;b.m.Parent=pai or vivos;b.s=V3(q.s[1],q.s[2],q.s[3]);b.t=V3(max(q.s[1],.01),max(q.s[2],.01),max(q.s[3],.01));b.c=V3(q.c[1],q.c[2],q.c[3]);b.h=b.s.Y*.45*b.e;if g=="mon" then b.an=Da.ANIMA[n] or {};liga_ossos(b,q) end
	if not semsb then b.rs=max(b.s.X,b.s.Z)*b.e*.95;b.sb=disco(b.rs*.42,cor("#050210"),.74,.03,vivos,Enum.Material.SmoothPlastic) end
	return b
end
-- ---------- corpo dos monstros: o mesmo passo() do anima.gd
local function sua(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end;J.sua=sua
local function volta(u) u=math.clamp(u,0,1)-1;return 1+2.7*u*u*u+1.7*u*u end
local function corpo(x,d,t)
	if not x.an then x.an={ult=x.p,vel=Z0,b=Z0,bv=Z0,ph=rng:NextNumber(0,6),a=0,golpe=0,dano=0,ri=0,cai=0,ps=0,pis=rng:NextNumber(0,3),sqa=1,ar=false,tw=0,pia=0,bate=false} end
	local A=x.an;local r=Da.ANIMA[x.k] or {mo="passo",mol=.3};local bo=x.boss;local peso=bo and .55 or 1
	local v=(x.p-A.ult)/max(d,.001);A.ult=x.p;if v.Magnitude>14 then v=Z0 end;A.vel=A.vel:Lerp(v,min(1,d*12));local vl=A.vel.Magnitude;A.a+=(math.clamp(vl/1.1,0,1)-A.a)*min(1,d*9)
	if x.sq>1.09 and A.sqa<=1.09 and A.dano<=0 then A.golpe=1 end;A.sqa=x.sq;if x.pi>A.pia+.15 and A.dano<.55 then A.dano=1;A.bate=true end;A.pia=x.pi
	A.golpe=max(0,A.golpe-d/(bo and .6 or .42));A.dano=max(0,A.dano-d/(bo and .22 or .3));A.ri=max(0,A.ri-d);A.cai=max(0,A.cai-d/.28)
	local ar=x.st=="pulo";if A.ar and not ar then A.cai=1;A.bv*=.3 end;A.ar=ar;local pre=0
	if x.st=="mira" or x.st=="acende" or x.st=="varre" then pre=1 elseif not bo and not ar and x.nasc<=0 and x.st=="" and x.t>0 and x.t<.24 and x.tonto<=0 then pre=1-x.t/.24 elseif bo and x.ocup and A.golpe<=0 and not ar then pre=.45 end
	A.ps+=(pre-A.ps)*min(1,d*16);pre=A.ps;local g=1-A.golpe;local go=A.golpe<=0 and 0 or (g<.22 and sua(g/.22) or 1-sua((g-.22)/.78))
	local loc=gira(A.vel,x.b.ang);local alvo=V(-loc.X*.05,-loc.Y*.045)+V(0,-.2*pre+.3*go);if x.tonto>0 then alvo+=V(cos(t*6),sin(t*6))*.16 end
	if A.bate and x.vv.Magnitude>.05 then A.bv+=gira(x.vv.Unit,x.b.ang)*(bo and 1.1 or 3.4);A.tw+=(rng:NextNumber()<.5 and 1 or -1)*(bo and .12 or .5) end;A.bate=false
	for _=1,2 do local h=d*.5;A.bv+=((alvo-A.b)*210-A.bv*13)*h;A.b+=A.bv*h end;A.b=U.lim(A.b,.62);A.tw-=A.tw*min(1,d*9)
	local m=(r.mol or .3);local bx,by=A.b.X*m,A.b.Y*m;local rx,ry,rz,y=0,0,0,0;local ex,ey,ez=1,1,1;local a=A.a;local res=sin(t*2.6+A.pis);ey+=.022*res*(1-a);ex-=.012*res*(1-a);ez-=.012*res*(1-a);local mo=r.mo;local P=x.b.pose_ or {};x.b.pose_=P;local Ex,Ey,Dx,Dy=.06*res,.05*res,-.05*res,.05*res;local pax,pay=0,0
	if mo=="passo" then A.ph+=d*(vl*(bo and 3.2 or 5.6)+1.2*a);local s=sin(A.ph);rz=.13*s*a*peso;y=.055*abs(cos(A.ph))*a;rx=.08*a;ry=.1*cos(A.ph)*a;pax=A.ph;pay=a;Ex+=.75*s*a;Ey+=.12*a;Dx-=.75*s*a;Dy+=.12*a
	elseif mo=="pulo" then A.ph+=d*(3.6+vl*1.9)*(.35+.65*a);local h=abs(sin(A.ph));local ch=(1-h)^3;y=.19*h*a;ey*=1+(.1*h-.16*ch)*a;ex*=1-(.05*h-.09*ch)*a;ez*=1-(.05*h-.09*ch)*a;rx=.14*cos(A.ph)*a*U.sg(sin(A.ph));rz=.05*sin(A.ph*.5)*a;Ex-=.5*h*a;Ey+=.65*h*a;Dx-=.5*h*a;Dy+=.65*h*a
	elseif mo=="voa" then y=.05*sin(t*3.1+A.pis);rx=math.clamp(loc.Y*.1,-.3,.35);rz=math.clamp(-loc.X*.12,-.35,.35)+.05*sin(t*2.1+A.pis);Ex+=.3*sin(t*4);Ey+=.25+.25*sin(t*4.4);Dx-=.3*sin(t*4);Dy+=.25+.25*sin(t*4.4+.6)
	elseif mo=="desliza" then rx=math.clamp(-loc.Y*.035,-.16,.12);rz=math.clamp(loc.X*.05,-.18,.18)+.02*sin(t*9)*a;y=.012*abs(sin(t*17))*a;Ex-=.35*a;Ey+=.55*a;Dx-=.35*a;Dy+=.55*a
	elseif mo=="boia" then rx=.09*sin(t*2.6+A.pis)+.04*a;rz=.13*sin(t*2.1+A.pis*2);y=.03*sin(t*2.6)+.03;Ey+=.25+.25*sin(t*7)*a;Dx=0;Dy=Ey
	elseif mo=="corda" then y=.02*abs(sin(t*31))*a;rz=.05*sin(t*37)*a;rx=-.05*a
	elseif mo=="cobra" then A.ph+=d*(2.4+vl*3);bx+=.16*sin(A.ph);by+=.05*cos(A.ph*.7);y=.05*abs(sin(A.ph))*a;rz=.05*cos(A.ph)
	elseif mo=="aranha" then A.ph+=d*(vl*3.6+1);y=.07*abs(sin(A.ph))*max(a,.15);local s=sin(A.ph);rz=.06*s*a;Ex=.45*s*a;Ey=.22*max(0,s)*max(a,.2);Dx=-.45*s*a;Dy=.22*max(0,-s)*max(a,.2)
	elseif mo=="treme" then local k=.35+.65*max(a,pre);y=.03*abs(sin(t*23))*k;rz=.035*sin(t*29)*k;ry=.04*sin(t*19)*k;Ex+=.25*sin(t*8);Ey+=.2;Dx-=.25*sin(t*8);Dy+=.2 end
	ey*=1-.15*pre+.15*go;ex*=1+.09*pre-.07*go;ez*=1+.09*pre-.03*go;rx+=-.12*pre+.24*go;if pre>.4 then rz+=.025*sin(t*48)*(pre-.4)*1.6 end;local fr=1.35*go-.75*pre;local fy=.55*pre+.35*go;Ex+=fr;Dx+=fr;Ey+=fy;Dy+=fy
	if ar then local u=math.clamp(x.pu,0,1);rx+=(-.35+.75*u)*peso;ey*=1+.16*abs(cos(u*PI));Ex=-.3;Ey=1.5;Dx=-.3;Dy=1.5;pax=1.6;pay=.8 end
	if A.cai>0 then local u=A.cai;ey*=1-.3*u*u;ex*=1+.2*u*u;ez*=1+.2*u*u;Ey+=.8*u;Dy+=.8*u end
	if A.dano>0 then local u=A.dano*peso;rx-=.3*u;ry+=A.tw*u*1.2;y+=.1*sin(u*PI);Ex-=.4*u;Ey+=1.3*u;Dx-=.4*u;Dy+=1.1*u end
	if A.ri>0 then local u=min(1,A.ri*4);y+=.12*abs(sin(t*15))*u;rx-=.18*u;ey*=1+.07*sin(t*30)*u;Ex+=(.2-Ex)*u;Ey+=(1.5+.3*sin(t*15)-Ey)*u;Dx+=(.2-Dx)*u;Dy+=(1.5-.3*sin(t*15)-Dy)*u end;if x.tonto>0 then Ex,Ey,Dx,Dy=0,-.3,0,-.3;rz+=.1*sin(t*6) end
	A.pc=(A.pc or rng:NextNumber(.5,3))-d;if A.pc<0 then A.pc=rng:NextNumber(1.6,4.2);A.pv=1 end;A.pv=max(0,(A.pv or 0)-d*6.5);local f=max(sin(A.pv*PI)*1.05,.3*pre);if A.dano>.15 then f=1 end;if A.ri>.1 then f=max(f,.62) end;if x.tonto>0 then f=max(f,.55) end
	if r.asa then local fl=r.asa*sin(t*(a>.2 and 9 or 5)+A.pis)*.35;Ey+=fl;Dy+=fl end;if r.orelha then Ex=0;Ey=-.1+A.b.Y*.9+.25*abs(sin(A.ph))*a+.5*go;Dx=Ex;Dy=Ey end;local gz=x.gpz;if gz then rx+=gz.rx or 0;ry+=gz.ry or 0;y+=gz.y or 0;if gz.E then Ex,Ey=gz.E.X,gz.E.Y end;if gz.D then Dx,Dy=gz.D.X,gz.D.Y end end;local lv=r.lev or 2;P.bEx=Ex;P.bEy=min(Ey,lv);P.bDx=Dx;P.bDy=min(Dy,lv);P.pax=pax;P.pay=pay;P.bx=bx;P.by=by;A.qq=(A.qq or rng:NextNumber(0,9));P.tw=A.tw*.5+.06*sin(t*1.3+A.qq)*(1-a);P.pis=f
	if x.b.os then return rx,ry,rz,y,ex,ey,ez end
	rx+=by*.9;rz-=bx*.9;return rx,ry+A.tw*.4,rz,y,ex,ey,ez -- sem ossos, a coluna vira inclinação do corpo todo
end
-- ---------- gatos: esqueleto montado, animado a cada quadro
local Ga={};Ga.__index=Ga
local function R3(x,y,z) return ANG(0,0,z)*ANG(x,0,0)*ANG(0,y,0) end
local ONDE={cab="cabeca",ros="cabeca",pes="torso",cos="torso"}
function J.gato(k,e,ro,pai)
	local q=C.montaGato(k,MODELOS,e);assert(q,"sem gato "..k);local m=q.m;local f=setmetatable({m=m,q=q,k=k,pis=0,t=rng:NextNumber(0,9),in_=Z0,inv=Z0,rab=0,rv=0,h=Z0,ac=Z0,pis_=rng:NextNumber(1,4),pv=0,e=e,ang=0,gt=0,L=1,R={},F={}},Ga)
	for _,n in ro or {} do local o,w=molde("roupas",n);local dono=ONDE[Da.ROUPA[n] and Da.ROUPA[n].s or "cab"];if o then local p=o:Clone();local EE=S*e;p.Size=V3(max(w.s[1],.01),max(w.s[2],.01),max(w.s[3],.01))*EE;p.Anchored=true;p.CastShadow=true;p.Parent=m;table.insert(q.X,{p,dono,CF(V3(w.c[1],w.c[2],w.c[3])*EE-q.piv(dono))}) end end
	f.palp={m:FindFirstChild("palpE"),m:FindFirstChild("palpD")};f.sb=disco(.34*e,cor("#050210"),.74,.03,vivos,Enum.Material.SmoothPlastic);m.Parent=pai or vivos;return f
end
function Ga:some() if self.morto then return end;self.morto=true;self.m:Destroy();self.sb:Destroy() end
function Ga:pisca(c,a) pisca(self.m,c,a) end
local JEITO={caramelo="corte",mistica="aponta",bolota="dois",faisca="aponta",pelado="aponta",sombra="lanca",barao="esmaga",pintado="arranha",brisa="varre",fraque="aponta",nuvem="aponta",cosmo="aponta",bigode="corte"}
function Ga:passo(d,p,ang,o)
	if self.morto then return end;local g=self;local v=o.v or Z0;g.t+=d;local t=g.t;g.ang=ang;g.p=p;local vl=v.Magnitude;local a=o.rola and 0 or math.clamp(vl/4,0,1)
	local ac=gira(U.lim((v-g.h)/max(d,.001),70),ang);g.h=v;g.ac=g.ac:Lerp(ac,min(1,d*14));local pux=V(g.ac.X,-g.ac.Y)*.0065
	local dd=min(d,.03);g.inv+=((pux-g.in_)*150-g.inv*14)*dd;g.in_+=g.inv*dd;g.in_=U.lim(g.in_,.5);g.pis+=d*vl*3.1;local c=sin(g.pis)
	g.rv+=((-pux.X*2.2+.55*sin(t*1.9)+.35*c*a)-g.rab)*90*dd-g.rv*9*dd;g.rab=math.clamp(g.rab+g.rv*dd,-1.3,1.3)
	-- anda: corpo inclina, quadril gira, braço contrário, patinha sobe; parado: respira e troca o peso de lado
	local c2=cos(g.pis);local i_=1-a;local E=V3(-.12+.95*c*a,0,-.62+.12*a+.03*sin(t*2.6));local Dt=V3(-.42-.66*c*a+.04*sin(t*2.6),0,.60);local cE,cD=-.35-.80*a-.25*a*max(0,c),-.70-.20*a
	local T=V3(.20*a+g.in_.Y+.022*sin(t*2.6)*i_,.24*c*a+.05*sin(t*.55)*i_,.065*c*a+g.in_.X+.045*sin(t*.83)*i_);local cb=V3((sin(t*.7)*.10+sin(t*.31)*.12)*i_,sin(t*1.1)*.03+.07*cos(g.pis*2)*a,.03*sin(t*1.3));if o.olha then cb=V3(o.olha,cb.Y,cb.Z) end;if o.K then cb=o.K+V3(.03*sin(t*.9),.02*sin(t*1.7),.03*sin(t*1.3)) end;local fecha=0;local ax=.95;local alto,volta_,av,lado_,rx_=0,0,0,0,0
	local gol=o.gol or 0;local acao=gol>0 or a>.06 or (o.festa or 0)>0 or (o.segura or 0)>0 or (o.dor or 0)>0 or (o.morto or 0)>0 or o.rola or (o.carga or 0)>0
	if acao or o.base or o.quieto then g.oc=0;g.man=nil else g.oc=(g.oc or 0)+d end
	if (g.oc or 0)>1.8 then -- manias de gato parado
		if not g.man then repeat g.man=rng:NextInteger(0,8) until g.man~=g.man0;g.man0=g.man end;local u=g.oc-1.8;local M=g.man;local D_=M==7 and 1.5 or M==5 and 2.6 or 2.3;local w=sua(u/.35)*(1-sua((u-D_+.4)/.4))
		if M==0 then cb+=V3(.80*sin(u*2.9),.10*sin(u*2),.12*sin(u*2.9))*w;T+=V3(0,.22*sin(u*2.9-.4),0)*w -- olha em volta
		elseif M==1 then E=E:Lerp(V3(-2.5,0,.25+.14*sin(u*26)),w);cE+=(-1.2+.35*sin(u*26)-cE)*w;cb+=V3(.15,.10,.34+.05*sin(u*26))*w;T+=V3(0,0,.10*w);fecha=.75*w -- coça a orelha
		elseif M==2 then E=E:Lerp(V3(-2.9,0,-.35),w);Dt=Dt:Lerp(V3(-2.9,0,.35),w);cE+=(-.05-cE)*w;cD+=(-.05-cD)*w;T+=V3(-.24*w,0,0);cb-=V3(0,.38*w,0);alto=.05*w;fecha=w -- espreguiça
		elseif M==3 then local z=sin(u*7);T+=V3(0,.24*sin(u*3.5),.15*z)*w;cb+=V3(0,0,-.16*z)*w;E=E:Lerp(V3(-1.2+.4*z,0,-.75),w);Dt=Dt:Lerp(V3(-1.2-.4*z,0,.75),w);alto=.06*abs(z)*w;g.rab+=.5*z*w*d*8 -- dança
		elseif M==4 then E=E:Lerp(V3(-1.9+.22*sin(u*11),0,.30),w);cE+=(-1.5-cE)*w;cb+=V3(.10,.24+.10*sin(u*11),0)*w;fecha=.85*w -- lambe a pata
		elseif M==5 then local k=sua((u-.3)/.7)*(1-sua((u-1.5)/.6));cb-=V3(0,.42*k,0);T-=V3(.16*k,0,0);E=E:Lerp(V3(-.5,0,-1.15),k);fecha=k -- boceja
		elseif M==6 then local z=sin(u*9);cb+=V3(.55*w,.12*w,.08*z*w);T+=V3(.10*w,.40*w,0);g.rab+=(1.1*z-g.rab)*min(1,d*14)*w -- brinca com o próprio rabo
		elseif M==7 then local k=math.clamp((u-.25)/.6,0,1);volta_=TAU*sua(k);alto=.42*sin(k*PI);E=E:Lerp(V3(-1.9,0,-.9),sin(k*PI));Dt=Dt:Lerp(V3(-1.9,0,.9),sin(k*PI));T-=V3(.12*sin(k*PI),0,0);if k<=0 or k>=1 then T+=V3(.18*w,0,0);alto-=.05*w end -- pirueta
		else local z=sin(u*13);Dt=Dt:Lerp(V3(-2.5,0,.35+.35*z),w);cD+=(-.45-cD)*w;cb+=V3(0,-.08,.16*z*.4)*w;alto=.03*abs(z)*w end -- acena
		if u>D_ then g.oc=rng:NextNumber(-2.2,1);g.man=nil end end
	if (o.carga or 0)>0 then local k=min(1,o.carga);Dt=Dt:Lerp(V3(-1.45,0,.22),k);cD+=(-.10-cD)*k;T+=V3(-.16*k+.02*sin(t*50)*k,.18*k,0);alto-=.06*k end
	if gol>0 then local gg=1-gol;local L=o.lado or 1;local p_=sua(gg/.18)*(1-sua((gg-.22)/.12));local q=sua((gg-.20)/.12)*(1-sua((gg-.62)/.38));local j=JEITO[g.k] or "corte";local m=max(p_,q);av=-.10*p_+.26*q;alto=.05*p_-.05*q
		if j=="corte" then Dt=Dt:Lerp(V3(-2.5,0,.25-.55*L),p_):Lerp(V3(-1.2,.45*L,.62+.95*L),q);cD+=(-1.05-cD)*p_;cD+=(-.05-cD)*q;T+=V3(-.20*p_+.34*q,(.85*q-.65*p_)*L,.12*L*q);E=E:Lerp(V3(.75,0,-.35),m);ax+=.5*m
		elseif j=="esmaga" then Dt=Dt:Lerp(V3(-3,0,.15),p_):Lerp(V3(-.75,0,.10),q);E=E:Lerp(V3(-3,0,-.15),p_):Lerp(V3(-.75,0,-.10),q);cD+=(-.1-cD)*m;cE=cD;T+=V3(-.42*p_+.70*q,0,0);alto=.24*p_*(1-q)-.08*q;fecha=max(fecha,.6*q)
		elseif j=="arranha" then local A1,A2=V3(-2.2,0,-.5*L),V3(-1.1,0,.9*L);T+=V3(.30*q-.12*p_,(.95*q-.6*p_)*L,.10*L*q);if L>0 then Dt=Dt:Lerp(A1,p_):Lerp(A2,q);cD+=(-.05-cD)*q;E=E:Lerp(V3(.5,0,-.5),q) else E=E:Lerp(A1,p_):Lerp(A2,q);cE+=(-.05-cE)*q;Dt=Dt:Lerp(V3(.5,0,.5),q) end
		elseif j=="varre" then Dt=Dt:Lerp(V3(-1.5,.2,1.2),p_):Lerp(V3(-1.4,-.2,-.5),q);cD+=(-.05-cD)*q;T+=V3(.14*q,-.75*p_+.80*q,0);volta_-=.35*q
		else local k=max(p_*.35,q);Dt=Dt:Lerp(V3(-.9,0,.45),p_):Lerp(V3(-1.55,0,.16),q);cD+=(-1.3-cD)*p_;cD+=(-.02-cD)*q;local co=sua((gg-.30)/.12)*(1-sua((gg-.42)/.33));T+=V3(-.12*p_+.20*q-.24*co,.22*k,0);cb-=V3(0,.14*co,0);av=.16*q-.16*co;ax+=.25*q;E=E:Lerp(V3(.5,0,-.5),q)
			if j=="dois" then E=E:Lerp(V3(-2.4,0,-.4),p_):Lerp(V3(-1.4,0,-.16),q);Dt=Dt:Lerp(V3(-2.4,0,.4),p_*.8);cE+=(-.05-cE)*q;T+=V3(.18*q-.15*p_,-.22*k,0)
			elseif j=="lanca" then Dt+=V3(-.6*p_,0,.9*p_-.7*q);T+=V3(0,.75*p_-.55*q,0) end end end
	if o.rola then local k=sin(PI*math.clamp(o.rola,0,1));E=E:Lerp(V3(-1.5,0,.25),k);Dt=Dt:Lerp(V3(-1.5,0,-.25),k);cE+=(-1.6-cE)*k;cD=cE;T=T:Lerp(V3(.62,0,0),k);cb+=V3(0,.45*k,0);fecha=max(fecha,.6*k) end
	if (o.segura or 0)>0 then local k=sua((1.1-o.segura)/.18);E=E:Lerp(V3(-2.75,0,-.55),k);Dt=Dt:Lerp(V3(-2.75,0,.55),k);cE+=(-.12-cE)*k;cD=cE;T-=V3(.10*k,0,0);cb-=V3(0,.34*k,0);alto+=.05*abs(sin(t*9))*k end
	if (o.festa or 0)>0 then local k=sua(o.festa/.2);local z=sin(t*13);E=E:Lerp(V3(-2.7,0,-.45+.28*z),k*(1-.45*a));Dt=Dt:Lerp(V3(-2.7,0,.45+.28*z),k*(1-.45*a));cE+=(-.25-cE)*k;cD=cE;T+=V3(0,0,.10*z*k);cb-=V3(0,.16*k,0);fecha=max(fecha,k) end
	if (o.dor or 0)>0 then local k=sua(o.dor);E=E:Lerp(V3(-2,0,-1.3+.3*sin(t*38)),k);Dt=Dt:Lerp(V3(-2,0,1.3-.3*sin(t*38)),k);cE+=(-.2-cE)*k;cD=cE;T+=V3(-.42*k,.22*sin(t*30)*k,0);cb-=V3(0,.30*k,0);fecha=max(fecha,k);av-=.10*k end
	if (o.morto or 0)>0 then E=V3(-1.9,0,-1.25);Dt=V3(-1.9,0,1.25);cE=-.3;cD=-.3;T=V3(-.15,0,0);fecha=1 end
	-- chega em cada pose com suavidade, menos no golpe e na dor, que têm que ser secos
	local sz=(gol>0 or (o.dor or 0)>0 or d<=0) and 1 or min(1,d*20);g.sE=(g.sE or E):Lerp(E,sz);g.sD=(g.sD or Dt):Lerp(Dt,sz);g.sT=(g.sT or T):Lerp(T,sz);g.cE_=(g.cE_ or cE)+(cE-(g.cE_ or cE))*sz;g.cD_=(g.cD_ or cD)+(cD-(g.cD_ or cD))*sz;E,Dt,T,cE,cD=g.sE,g.sD,g.sT,g.cE_,g.cD_;if o.T2 then T+=o.T2 end
	cb+=V3(-T.Y*.7,-T.X*.6,0);g.sC=(g.sC or cb):Lerp(cb,d<=0 and 1 or min(1,d*13));cb=g.sC;g.pis_-=d;if g.pis_<0 then g.pis_=rng:NextNumber()>.2 and rng:NextNumber(1.8,5) or .28;g.pv=.11 end;g.pv-=d;local fe=fecha>.5 or g.pv>0;if fe~=g.fecha then g.fecha=fe;for _,q in g.palp do q.Transparency=fe and 0 or 1 end end
	E=o.E or E;Dt=o.D or Dt;T=o.T or T;local Sc=S*g.e*(o.ey or 1);local R=g.R;local function po(n,r) R[n]=r end
	local y=(abs(c)*.05*a+.010*sin(t*2.6)-.05*max(0,T.X-.25))*Sc;po("torso",CF(0,y,0)*R3(T.X,T.Y,T.Z));po("cabeca",ANG(0,0,cb.Z)*ANG(cb.Y,0,0)*ANG(0,cb.X,0));po("bracoE",R3(E.X,E.Y,E.Z));po("maoE",ANG(cE,0,0));po("bracoD",R3(Dt.X,Dt.Y,Dt.Z));po("maoD",ANG(cD,0,0))
	local pas=av>0 and av*1.5 or 0;po("pernaE",CF(0,max(0,c2)*.115*a*Sc,0)*ANG(-c*.86*a-pas+T.Z*0,0,T.Z*.35));po("pernaD",CF(0,max(0,-c2)*.115*a*Sc,0)*ANG(c*.86*a+pas*.6,0,T.Z*.35))
	g.r2=(g.r2 or 0)+(g.rab-(g.r2 or 0))*min(1,d*9);g.r3=(g.r3 or 0)+(g.r2-(g.r3 or 0))*min(1,d*7);local on=sin(t*2.1)*.16;po("rabo1",ANG(.10*a+.07*sin(t*1.3),g.rab*.45,0));po("rabo2",ANG(.10*sin(t*1.7-.6),g.r2*.60+on*.6,0));po("rabo3",ANG(.16*sin(t*1.7-1.3)-.12*a,g.r3*.85+on,.12*sin(t*2.3)));po("capa",ANG(.10+.62*a+.05*sin(t*7)*a+.02*sin(t*2),0,.05*sin(t*3.2)*(.4+a)-g.in_.X*.6))
	local h=(o.y or 0)+alto+.10*abs(c)*a+.16*abs(sin(t*9))*min(1,(o.festa or 0)*3)+.30*sin((1-(o.dor or 0))*PI)*((o.dor or 0)>0 and 1 or 0);local r=o.base and o.base or CF(p3(p,h));local ce=CF(0,.55*g.e*S,0);local gx=ANG(0,ang+volta_,0)*CF(0,0,av*S)
	if o.rola then local u=sua(o.rola);h=.55*sin(o.rola*PI);local dl=o.bd;if dl.Magnitude<.01 then dl=V(0,1) end;r=CF(p3(p,h))*ce*CFrame.fromAxisAngle(V3(dl.Y,0,-dl.X),TAU*u)*ce:Inverse() end
	if (o.gir or 0)>0 then gx*=ANG(0,-TAU*(o.lado or 1)*sua((1-o.gir)/.62),0) end
	if (o.morto or 0)>0 then local z=min(1,o.morto/.62);local q=math.clamp((o.morto-.62)/.26,0,1);r=CF(p3(p,.62*sin(z*PI)+.14*sin(q*PI)+.12*z));gx*=CF(0,0,-.85*z*S)*ce*ANG(-PI*.5*sua(z*1.05),0,0)*ce:Inverse() end
	local F=g.F;F.raiz=r*gx;for _,j in g.q.O do local w=F[j[2]]*j[3];local q=R[j[1]];if q then w*=q end;F[j[1]]=w;if j[4] then move(j[4],w*j[5]) end end
	for _,x in g.q.X do move(x[1],F[x[2]]*x[3]) end;local a_=g.q.arma;if a_ and F.maoD then move(a_[1],F.maoD*a_[2]*ANG(0,0,-.15)*ANG(ax,0,0)*a_[3]) end;move(g.sb,CF(p3(p,.03))*DEIT)
end
-- pinturas trocadas na hora: o Seu Bigode que vai ficando branco e a Dona Morte
local PELO={"torso","cabeca","rabo1","rabo2","rabo3","bracoE","maoE","bracoD","maoD","pernaE","pernaD"}
local function pinta_gato(g,n) if im(n)=="" then return end;for _,k in PELO do local q=g.q.P[k];if q then q.p.TextureID=im(n) end end end
function J.envelhece(g,ida) local n=ida<.12 and 0 or ida<.30 and 1 or ida<.55 and 2 or ida<.80 and 3 or 4;if n>0 then pinta_gato(g,"v_bigode"..n) end end
function J.veste_morte(g,sem) pinta_gato(g,"v_morte");for _,k in {"olhoE","olhoD"} do local q=g.q.P[k];if q then q.p.TextureID=im("v_olho") end end;local bg=g.q.P.bigode;if bg then bg.p.Transparency=.55 end;if sem and g.q.arma then g.q.arma[1]:Destroy();g.q.arma=nil end;novo("Highlight",{FillTransparency=1,OutlineColor=cor("#c86aff"),OutlineTransparency=.15,DepthMode=Enum.HighlightDepthMode.Occluded,Adornee=g.m},g.m) end
function Ga:pose(p,y,ang) self:passo(0,p,ang or 0,{y=y}) end
function Ga:ver(on,fan) local z=on and (fan and .55 or 0) or 1;if z~=self.von then self.von=z;for _,p in self.m:GetChildren() do if p:IsA("MeshPart") and string.sub(p.Name,1,4)~="palp" then p.LocalTransparencyModifier=z end end end end
-- ---------- sala sorteada: a mesma receita do gera()
local FIMN=Da.FIM
function J.gera(sem,cap,tipo,dirs)
	local r=Random.new(sem);local function f(a,b) return r:NextNumber(a,b) end;local te=(cap-1)%8+1;if cap>9 and tipo~="cena" then te=r:NextInteger(1,8) end;if tipo=="morte" then te=7 end;local A=Da.TEMA[te];local R={te=te,tipo=tipo,X=f(5.5,6.3),Z=f(3,3.4),ab=A.muro<0,A=A}
	if tipo=="peixes" or tipo=="premio" or tipo=="loja" or tipo=="segredo" or tipo=="inicio" or tipo=="tutor" then R.X=5.4;R.Z=3 elseif tipo=="boss" or tipo=="morte" then R.X=6.6;R.Z=3.5 elseif tipo=="praca" then R.X=27.6;R.Z=5.6 elseif tipo=="fuga" then R.X=9.2;R.Z=5.2 end
	R.nome=A.n.." "..FIMN[r:NextInteger(1,#FIMN)];R.rr=(tipo=="boss" or tipo=="morte" or tipo=="fuga") and 3.1 or (tipo=="inicio" or tipo=="tutor") and 1.9 or tipo=="praca" and 2.5 or f(0,1)<.5 and f(1.7,2.7) or 0
	local function pk(L) return L[r:NextInteger(1,#L)] end;local M={};local ult="";local X,Z=R.X,R.Z;local x=-X-.9
	while x<X+1 do local ok=not dirs.N or abs(x)>=1.95
		if ok and (f(0,1)<.9 or te==1) then local gd=f(0,1)<.78 or te==1;local L=gd and A.m or A.p;local k=pk(L);if k==ult then k=pk(L) end;ult=k;local arv=k=="s_arvore";table.insert(M,{k,V(x,-Z-(arv and 1.9 or .95)-f(0,.35)),f(-.18,.18)-x*.035,arv and f(.92,1.12) or f(.95,1.15)});x+=arv and f(2.6,3.3) or f(1.7,2.4) else x+=.4 end end
	for _,l in {-1,1} do local z=-Z+.3+f(0,.6);while z<Z+.9 do local livre=not dirs[l<0 and "W" or "E"] or abs(z+.2)>1.65;if livre and f(0,1)<.85 then local k=pk(f(0,1)<.42 and A.m or A.p);table.insert(M,{k,V(l*(X+(k=="s_arvore" and 2.1 or 1)+f(0,.35)),z),-l*f(.8,1.35),f(.8,1.05)}) end;z+=f(1.6,2.6) end end
	R.M=M;local O={}
	if (tipo=="luta" or tipo=="dura") and f(0,1)<.9 then local modo=r:NextInteger(0,4);local P={};for _,k in A.p do if k~="o_nuvem" then table.insert(P,k) end end;local k1,k2=pk(P),pk(P)
		for i=0,r:NextInteger(1,3)-1 do local q=V(f(1.4,X-1.5),f(-Z+1,Z-1.2));if modo<2 then local k=i%2==0 and k1 or k2;table.insert(O,{k,q});table.insert(O,{k,V(-q.X,q.Y)}) elseif modo==2 then table.insert(O,{k1,q});table.insert(O,{k1,-q}) elseif modo==3 then if i==0 then table.insert(O,{k1,V(0,f(-1,0))}) end else table.insert(O,{k2,V(q.X*(i%2==0 and 1 or -1),q.Y)}) end end
		for _=1,r:NextInteger(0,3) do table.insert(O,{"o_caixote",V(f(-X+1.2,X-1.2),f(-Z+1,Z-1))}) end end
	if tipo=="fuga" then local L={"o_sofa","o_caixote","o_vaso","o_novelo","o_livros","o_abajur"};for i=1,12 do local q=V(f(-X+1.2,X-1.2),f(-Z+1,Z-1));if q.Magnitude>2.6 then table.insert(O,{L[(i-1)%#L+1],q}) end end end
	R.O=O;local vl={};for _=1,r:NextInteger(2,5) do table.insert(vl,V3(f(-X,X),f(2.2,3),f(-Z-.9,-Z+.6))) end;R.V=vl;R.f=f;return R
end
local function fixo(n,pos,ry,e,escuro) local b=J.boneco("movel",n,e,sala,true);if not b then return end;b.m.Size=b.t*e*S;b.m.CFrame=CF(pos*S)*ANG(0,ry,0)*CF(b.c*e*S);if string.sub(n,1,2)=="d_" or n=="o_velaf" or escuro then b.m.CastShadow=false end;if escuro then b.m.Color=Color3.new(.42,.45,.5);b.m.Transparency=0 end;return b end
function J.chao_(p,z,img,c,h) local i,m=tela(V(z,z)*S,CF(p.X*S,h*S,p.Y*S)*ANG(-PI/2,0,0),im(img),c,sala);J.chao_ult=m;return i end
local LUZ=Da.LUZ;local halos={};local lamp={};local sign=U.sg
local MOTE={[0]={"#ffe88a",nil,0,.2,.8},[1]={"#ffe88a",nil,0,.2,.8},[2]={"#ffffff","#ffffff",-.05,.2,.6},[3]={"#ffb0dc",nil,-.05,.2,.8},[4]={"#a8e8ff","#a8e8ff",.12,.1,.4},[5]={"#ffa04a",nil,.15,.1,.5},[6]={"#ffffff","#ffffff",0,.05,.2}} -- poeira, vaga-lumes, bolhas: por capítulo
local function halo(p,t,c,tr) table.insert(halos,{p,t,c,tr}) end
J.extra={};J.lumi={};J.leve=0 -- 0 bonito, 1 leve, 2 mínimo: o jogo escolhe sozinho pelo celular
function J.monta(R)
	J.R=R;for _,o in sala:GetChildren() do o:Destroy() end;table.clear(J.port);table.clear(halos);table.clear(lamp);table.clear(J.lumi);J.lojista_=nil;table.clear(J.extra);local X,Z=R.X,R.Z;local A=R.A;local fog,lz,run=cor(A.fog),cor(A.lz),cor(A.runa);local g="chao"..(R.te==1 and "" or R.te);local pr=MODELOS:FindFirstChild(g);local tinge;if not pr then g="chao";pr=MODELOS:FindFirstChild(g);tinge=cor(A.cB):Lerp(W,.35) end
	local prc=R.tipo=="praca";local longa=Z>5;local ex,ez=(prc and 9.5 or X)/D.sala.X,longa and 1 or Z/D.sala.Z;local rr=R.rr/D.sala.rr
	if pr then for _,o in pr:GetChildren() do local c=string.sub(o.Name,1,7)=="circulo"
		if c and R.rr<=0 then continue end;local en=string.sub(o.Name,1,2)=="d_" or string.sub(o.Name,1,5)=="grama";if J.leve>1 and string.sub(o.Name,1,2)=="d_" then continue end;if tinge and not c and string.sub(o.Name,1,4)~="solo" then continue end;local q=D.mapa[g][o.Name];local p=o:Clone();p.CastShadow=false;local k=c and V3(rr,1,rr) or V3(prc and en and 1.12 or ex,1,ez);if string.find(o.Name,"cipo") then k=V3(prc and 1 or ex,1,1) end;p.Size=V3(max(.02,q.s[1]*S),max(.02,q.s[2]*S),max(.02,q.s[3]*S))*k;local pos=V3(q.c[1],q.c[2],q.c[3])*k*S;if string.sub(o.Name,1,4)=="muro" then local n=string.sub(o.Name,5);if n=="0" then pos=V3(0,2.1,-Z-1.5)*S;p.Size=V3((2*(X+1.9)+.4)*S,4.2*S,.02) else pos=V3((n=="1" and -1 or 1)*(X+1.9),2.1,-Z+5.5)*S;p.Size=V3(.02,4.2*S,14*S) end end;if string.find(o.Name,"cipo") then pos+=V3(0,0,(D.sala.Z-Z)*S) end
		p.CFrame=CF(pos);if longa and string.match(o.Name,"^solo%d") then for l=-1,1,2 do local p2=p:Clone();p2.CFrame=CF(pos+V3(0,0,l*13.5*S));p2.Parent=sala end end;if prc and not c and not en and not string.find(o.Name,"cipo") then for l=-1,1,2 do local so=string.match(o.Name,"^solo%d");for z=so and -1 or 0,so and 1 or 0 do local p2=p:Clone();p2.CFrame=CF(pos+V3(l*(so and 27*ex or 19)*S,0,z*13.5*S));p2.Parent=sala end end end;if tinge then p.Color=tinge end;p.Parent=sala;if o.Name=="circulo_luz" then J.cirL=p end end end
	if R.ab then
		local i=tela(V(33,18.6)*S,CF(-.6*S,5.2*S,(-Z-9.5)*S)*ANG(-.3,0,0),im(R.te==1 and "fundo" or "fundo2"),R.te==1 and W or fog:Lerp(W,.22),sala);if prc then for _,l in {-1,1} do tela(V(33,18.6)*S,CF((l*30-.6)*S,5.2*S,(-Z-9.3)*S)*ANG(-.3,0,0),im("fundo"),W,sala) end end
		for _,l in {-1,1} do tela(V(28,18.6)*S,CF(l*(prc and X+9 or 17)*S,5.2*S,-S)*ANG(-.1,-l*1.35,0),im(R.te==1 and "fundo" or "fundo2"),fog:Lerp(W,.08),sala) end
		if R.te==1 and J.leve<1 then for k=0,3 do fixo("s_arvore",V3(-7.5+k*5+R.f(-.8,.8),0,-Z-4.6-R.f(0,1)),R.f(-.3,.3),R.f(1,1.25)) end end
		if R.te==7 or R.te==8 or R.dia then local g=tela(V(R.dia and 34 or 17,14)*S,CF(0,4*S,(-Z-7.5)*S),im("brilho"),fog:Lerp(W,.6),sala);g.ImageTransparency=R.te==7 and .45 or .3 end
		local fa=A.f;if fa=="cidade" then local nv=parte(V3(40*S,14*S,.2),CF(0,6*S,(-Z-1.75)*S),R.dia and fog or fog:Lerp(Color3.new(),.55),sala,R.dia and Enum.Material.Neon or nil);nv.Transparency=R.dia and .66 or .56; for i=0,6 do fixo(({"o_casinha","o_chamine","o_casinha"})[i%3+1],V3(-9+i*3+R.f(-.4,.4),0,-Z-2.6-R.f(0,.8)),R.f(-.2,.2),R.f(1.5,2.1),true) end
		elseif fa=="magia" then for i=0,6 do fixo("o_portal",V3(-9+i*3,.2+.28*abs(i-3),-Z-3.2-abs(i-3)*.3),(3-i)*.12,1.35) end
		elseif fa=="aurora" then for i=0,8 do fixo("o_nuvem",V3(-10+i*2.5,-.3+R.f(0,.4),-Z-3-R.f(0,2)),R.f(-.3,.3),R.f(1.3,2.2)) end end
	else
		local zp,xp=-Z-1.5,X+1.9;local mA=A.muro==1 and cor(A.mB) or cor(A.mA);local c1=mA:Lerp(cor(A.lz),.22):Lerp(Color3.new(),.35) -- pilares e viga
		local pn="pilar"..R.te;local ex_=MODELOS:FindFirstChild("extras");local pm=ex_ and ex_:FindFirstChild(pn);local function mu(t,p,deit) if pm then local o=pm:Clone();o.CastShadow=false;o.Size=deit and V3(t.Y,t.X,t.Z)*S or t*S;o.CFrame=CF(p*S)*(deit and ANG(0,0,PI/2) or CF());o.Parent=sala else parte(t*S,CF(p*S),c1,sala) end end
		for _,l in {-1,1} do for _,q in {xp-.05,xp*.52} do mu(V3(.42,4.2,.42),V3(l*q,2.1,zp+.12));mu(V3(.58,.34,.58),V3(l*q,.17,zp+.14));mu(V3(.56,.22,.56),V3(l*q,3.35,zp+.14)) end
			for _,z in {zp+3.1,zp+6.1} do mu(V3(.4,4.2,.4),V3(l*(xp-.06),2.1,z)) end;mu(V3(xp,.26,.2),V3(l*xp*.5,3.62,zp+.1),true);mu(V3(xp-1.2,.2,.1),V3(l*(xp*.5+.6),.1,zp+.06),true) end
		local xs=-X+.3;while xs<X do if (not J.sl.dir or not J.sl.dir.N or abs(xs)>=1.5) and R.f(0,1)<.5 and A.w then fixo(A.w[1+math.floor(R.f(0,.999)*#A.w)],V3(xs,R.f(2.35,2.6),zp+.12),0,.95);xs+=2.5 else xs+=.7 end end
	end
	if R.te~=1 then for _,q in A.d or {} do local vs={};local cp=MODELOS:FindFirstChild("cap"..R.te);for i=0,5 do local n="d_"..q[1].."_v"..i;if cp and cp:FindFirstChild(n) then table.insert(vs,n) end end -- miudezas: quase tudo encosta na beirada
		if #vs>0 then for _=1,min(J.leve>0 and 6 or 16,q[2]) do local p;for _=1,6 do p=V(R.f(-X-1.2,X+1.2),R.f(-Z-.7,Z+1.3));if max(abs(p.X)/X,abs(p.Y)/Z)>.62 then break end end;if not (abs(p.X)<1.1 and p.Y<-Z+.5) then fixo(vs[1+math.floor(R.f(0,.999)*#vs)],V3(p.X,.01,p.Y),R.f(0,TAU),1) end end end end end
	for _,q in R.M do fixo(q[1],V3(q[2].X,0,q[2].Y),q[3],q[4]);local L=LUZ[q[1]];if L then local v=ANG(0,q[3],0)*V3(L[1][1],L[1][2],L[1][3]);halo(V3(q[2].X,0,q[2].Y)+v*q[4],2.5*L[3]*q[4],cor(L[2]),.70);table.insert(lamp,{V3(q[2].X,0,q[2].Y)+v*q[4],cor(L[2]),L[3]*q[4]}) end end
	for i=0,(A.lu or 0)-1 do local q=V3((i==0 and -1 or 1)*X*.52,2.75,-Z+.1);fixo("s_lustre",q,R.f(0,1),1.05);halo(q+V3(0,.2,.3),3.4,cor("#ffc060"),.62);table.insert(lamp,{q+V3(0,.2,.3),cor("#ffc060"),1.5}) end
	local fr=({[1]={"o_arbusto","s_flor"},[5]={"o_arbusto","s_barril"},[3]={"s_barril","o_cogumelo"},[8]={"o_nuvem","s_coluna"},[7]={"o_cristais2","o_cristais"}})[R.te] or {"o_vaso","o_livros"};for i,l in {-1,1} do fixo(fr[i],V3(l*(X+.55),-.25,Z+2.15),R.f(-.6,.6),1.25,true) end
	local pal={lz,cor(A.bor),run,cor("#ffb060")};local z0=-Z-1;local P={-X-1.5,-X*.5,X*.5,X+1.5} -- varal de luzes
	for i=1,3 do local a=V3(P[i],3.25+R.f(0,.3),z0);local b=V3(P[i+1],3.25+R.f(0,.3),z0);local ba=R.f(.45,.75);local ant=a;for k=1,10 do local u=k/10;local q=a:Lerp(b,u)-V3(0,4*ba*u*(1-u),0);local w=q-ant;parte(V3(.05,.05,w.Magnitude*S),CFrame.lookAt((ant+w/2)*S,q*S),fog:Lerp(Color3.new(),.75),sala);ant=q;if k<10 then local c=pal[(k+i)%4+1];if A.v=="bandeira" then local bd=MODELOS:FindFirstChild("extras");bd=bd and bd:FindFirstChild("bandeira");local f=bd and bd:Clone() or parte(V3(.28*S,.32*S,.05),CF(),W,sala);f.Color=Color3.fromHSV((k*.17+i*.3)%1,.55,.62);if bd then pcall(function() f.TextureID="" end);f.Material=Enum.Material.SmoothPlastic;f.CastShadow=false end;f.Size=V3(.3*S,.32*S,.12);f.CFrame=CF((q-V3(0,.16,0))*S);f.Parent=sala else local f=parte(V3(.15,.19,.15)*S,CF((q-V3(0,.13,0))*S),c:Lerp(W,.35),sala,Enum.Material.Neon,Enum.PartType.Ball);if k%3==0 then halo(q-V3(0,.13,0),.9,c,.6) end end end end end
	J.ar.CFrame=CF(0,1.8*S,0);J.ar.Size=V3(2*X,3,2*Z)*S
	table.sort(halos,function(a,b) return a[2]>b[2] end);for i,h in halos do if i>(J.leve>0 and 4 or 14) then break end; local i=novo("BillboardGui",{Size=UDim2.fromScale(h[2]*S,h[2]*S),LightInfluence=0,Adornee=nil},parte(V3(.1,.1,.1),CF(h[1]*S),W,sala));i.Parent.Transparency=1;table.insert(J.lumi,{novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=im("brilho"),ImageColor3=h[3],ImageTransparency=h[4]},i),h[4]}) end
	local ext=MODELOS:FindFirstChild("extras");local cap_=ext and ext:FindFirstChild("capim"..R.te);if cap_ and J.leve<2 then local q=D.mapa.extras["capim"..R.te];local o=cap_:Clone();o.CastShadow=false;o.Size=V3(q.s[1]*(prc and 6.8 or X)/6*S,q.s[2]*S,q.s[3]*Z/3.25*S);o.CFrame=CF(q.c[1]*X/6*S,q.c[2]*S,q.c[3]*Z/3.25*S);o.Parent=sala end
	if R.te==1 or R.te==4 or R.te==6 or R.te==8 then for _,q in {{-2.8,.30},{1,-.06},{3.9,-.34}} do local i=tela(V(2.4,9.5)*S,CF(q[1]*S,3.9*S,(-Z-.6)*S)*ANG(-.30,0,q[2]),im("fx_feixe"),cor(A.bor):Lerp(lz,.4),sala);i.ImageTransparency=.86 end end
	J.chuva.Enabled=A.fx==7;J.chP.CFrame=CF(0,9*S,0);local mt=MOTE[A.fx] or MOTE[6];J.arE.Color=ColorSequence.new(mt[1] and cor(mt[1]) or run,mt[2] and cor(mt[2]) or run);J.arE.Acceleration=V3(0,mt[3]*S,0);J.arE.Speed=NumberRange.new(mt[4],mt[5]);J.arE.Enabled=A.fx~=7
	if R.te==3 or R.te==5 or R.te==6 or R.te==8 then local cp=MODELOS:FindFirstChild("cap"..R.te);local L={};for i=0,5 do local o=cp and cp:FindFirstChild("d_folha_cipo_v"..i);if o then table.insert(L,"d_folha_cipo_v"..i) end end;if #L>0 then for i=1,J.leve>0 and 4 or 9 do local x=R.f(-X-1.6,X+1.6);local co=R.f(.9,2.4);local lado=R.f(0,1)<.3;if abs(x)>=1.3 then local q=lado and V3(sign(x)*(X+1.7),3.7,R.f(-Z,1)) or V3(x,3.7,-Z-(R.ab and .95 or 1.1));local y=0;while y<co do local b=fixo(L[1+math.floor(R.f(0,.999)*#L)],q+V3(sin(y*5+i)*.05,-y,.04*cos(y*4)),0,R.f(.75,1.1)*(1-.35*y/co));if b then b.m.CFrame*=ANG(R.f(-.3,.3),R.f(-1,1),R.f(-.7,.7)) end;y+=.17 end end end end end
	-- poças de luz no chão, embaixo de cada lâmpada, e luz de verdade nas mais fortes
	table.sort(lamp,function(a,b) return a[3]>b[3] end);for i,h in lamp do if i>8 then break end;local z=(2.6+h[3]*1.5)*2*S;local g=tela(V(z,z*.8),CF(h[1].X*S,.045*S,h[1].Z*S)*ANG(-PI/2,0,0),im("brilho"),h[2],sala);g.ImageTransparency=1-min(.13,.05+.05*h[3])*(R.te==1 and .7 or 1);table.insert(J.lumi,{g,g.ImageTransparency});if i<=4 and J.leve<1 then novo("PointLight",{Color=h[2],Brightness=(R.ab and .8 or 1.25)*h[3],Range=(3.4+h[3]*1.7)*S,Shadows=i<=2},parte(V3(.1,.1,.1),CF(h[1]*S),W,sala)).Parent.Transparency=1 end end
	local cc=game:GetService("Lighting"):FindFirstChild("Cor");if cc then cc.TintColor=R.tipo=="dura" and cor("#ffe4de") or R.tipo=="segredo" and cor("#ece0ff") or Color3.fromHSV(R.f(0,1),J.cap>9 and R.tipo~="cena" and R.tipo~="morte" and .11 or .035,1) end
	J.luz_sala(R)
	if J.ceu then J.ceu(fog) end
end
-- luz de verdade: sombra fria, sol quente, e lâmpada mandando nos lugares fechados
local LI=game:GetService("Lighting");local FORCA={{.48,2.7},{.46,2.1},{.44,2.0},{.52,2.2},{.46,2.4},{.44,2.1},{.48,2.3},{.52,2.7}}
function J.luz_sala(R)
	local f=FORCA[R.te] or FORCA[1];local a=cor(R.A.amb):Lerp(W,.55);local m=max(a.R,a.G,a.B);a=Color3.new(a.R/m,a.G/m,a.B/m);local k,b=f[1],f[2];if R.dia then k,b=.58,3.0 end;local on=J.leve<1;if not on then k,b=min(1,k+.36),b*.3 end
	J.lb={a=Color3.new(a.R*k,a.G*k,a.B*k),b=b};LI.GlobalShadows=on;LI.Ambient=J.lb.a;LI.OutdoorAmbient=J.lb.a;LI.Brightness=b;if J.tela and J.tela~="" and J.fase~="cine" then LI.Ambient=J.lb.a:Lerp(Color3.new(1,.98,.95),.86);LI.OutdoorAmbient=LI.Ambient;LI.Brightness=b*.62 end
end
function J.poe_porta(d,k)
	local a=J.ponto(d);if d~="N" and d~="S" then a=V((d=="W" and -1 or 1)*J.R.X,-.2) else a=V(0,(d=="N" and -1 or 1)*J.R.Z) end;local v=J.DV[d];local c=cor(Da.SALA[k].c);if k=="boss" then c=cor("#ff2a4a") end;local o={p=a,d=d,k=k,c=c,ab=false}
	if d=="S" then -- portal deitado no chão: em pé ele taparia a tela
		local function ch(z,h,img,c_) return tela(V(z,z)*S,CF(0,h*S,(J.R.Z+.18)*S)*ANG(-PI/2,0,0),im(img),c_,sala) end
		o.bs=ch(3.3,.05,"brilho",c);o.bs.ImageTransparency=.45;o.fd=parte(V3(.14,2.2,2.2)*S,CF(0,.05*S,(J.R.Z+.18)*S)*ANG(0,0,PI/2),cor("#0c0826"),sala,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder);o.fd.CastShadow=false;o.i,o.pt=ch(2.15,.14,"espiral1",c);o.an=ch(2.7,.15,"fx_anel",c)
	else local g=d=="N" and 0 or d=="W" and PI/2 or -PI/2;local p=V3(a.X+v.X*.85,0,a.Y+v.Y*.75);fixo("o_portal",p,g,1.05);local bx=CF(p*S)*ANG(0,g,0);o.fd=parte(V3(1.62*S,2.15*S,.05),bx*CF(0,1.02*S,-.12*S),cor("#0c0826"),sala);o.i,o.pt=tela(V(1.8,2.3)*S,bx*CF(0,1.05*S,.04*S),im("espiral1"),c,sala) end
	table.insert(J.port,o);J.pinta(o,false)
end
function J.pinta(o,on) o.ab=on;local c=on and o.c or o.c:Lerp(Color3.new(),.75);o.i.ImageColor3=c;o.i.ImageTransparency=on and .05 or .45;if o.fd then o.fd.Color=c:Lerp(cor("#0c0826"),.7) end;if o.an then o.an.ImageColor3=c;o.an.ImageTransparency=on and 0 or .5;o.bs.ImageColor3=c;o.bs.ImageTransparency=on and .2 or .8 end end
-- ---------- efeitos
local N,K=NumberSequence.new,NumberSequenceKeypoint.new
J.ar=parte(V3(40,12,20),CF(0,7,0));J.ar.Transparency=1;J.arE=novo("ParticleEmitter",{Texture=im("fx_ponto"),Rate=7,Lifetime=NumberRange.new(4,7),Speed=NumberRange.new(.2,.8),SpreadAngle=V(180,180),Size=N{K(0,0),K(.3,.55),K(.5,.3),K(.7,.55),K(1,0)},Transparency=N{K(0,1),K(.2,.25),K(.8,.25),K(1,1)},LightEmission=.3,LightInfluence=0},J.ar)
J.chP=parte(V3(26*S,1,17*S),CF(0,40,0));J.chP.Transparency=1;J.chuva=novo("ParticleEmitter",{Enabled=false,Texture=im("fx_chuva"),Rate=230,Lifetime=NumberRange.new(.8,.95),Speed=NumberRange.new(10*S,12*S),EmissionDirection=Enum.NormalId.Bottom,SpreadAngle=V(0,0),Acceleration=V3(-4,0,0),Size=N{K(0,1.5),K(1,1.5)},Squash=N{K(0,2.2),K(1,2.2)},Transparency=N{K(0,.55),K(1,.7)},Color=ColorSequence.new(cor("#a8c4ff")),LightEmission=.6,LightInfluence=0,Orientation=Enum.ParticleOrientation.VelocityParallel},J.chP)
-- luzes que andam: a do gato, a do golpe e a do tiro mais perto
local lm={};for i=1,4 do local p=parte(V3(.1,.1,.1),CF(0,-60,0));p.Transparency=1;lm[i]={p=p,l=novo("PointLight",{Brightness=0,Range=14,Shadows=false},p)} end
local function luz(i,p,c,f,al) local q=lm[i];if f<=.01 then if q.f~=0 then q.f=0;q.l.Brightness=0 end;return end;q.f=f;move(q.p,CF(p*S));q.l.Color=c;q.l.Brightness=f;q.l.Range=al*S end
local pf={};for i=1,12 do local p=parte(V3(.2,.2,.2),CF(0,-50,0));p.Transparency=1;pf[i]={p=p,e=novo("ParticleEmitter",{Enabled=false,Texture=im("fx_ponto"),Rate=0,LightInfluence=0,LightEmission=.5,SpreadAngle=V(180,180),Drag=3,Acceleration=V3(0,-9,0)},p)} end;local pi_=0
function J.puf(p,c,n,v,t) n=n or 10;v=v or 4;t=t or .5;pi_=pi_%#pf+1;local q=pf[pi_];q.p.CFrame=CF(p3(p,.5));local e=q.e;e.Color=ColorSequence.new(c);e.Speed=NumberRange.new(v*S*.3,v*S);e.Lifetime=NumberRange.new(t*.6,t*1.2);e.Size=N{K(0,1.4),K(1,.3)};e.Transparency=N{K(0,.05),K(.6,.35),K(1,1)};e:Emit(math.ceil(min(n,26)*(J.leve>0 and .4 or 1))) end
function J.puxo(p,c) local a=rng:NextNumber(0,TAU);J.puf(p+V(cos(a),sin(a))*3,c,2,1,.3) end
local rl={} -- brilhos reaproveitados: tiros, balas e luzinhas
local FG=im("fx_fig")
for i=1,230 do local p=parte(V3(.1,.1,.1),CF(0,-60,0));p.Transparency=1;local g=novo("BillboardGui",{Size=UDim2.fromScale(1,1),LightInfluence=0,Enabled=false},p);local function lab(z) return novo("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=im("brilho"),ZIndex=z},g) end;rl[i]={p=p,g=g,i=lab(1),j=lab(2),n="brilho"};rl[i].j.Visible=false;rl[i].j.Image=FG;rl[i].j.ImageRectSize=V(126,126) end
local k_=0;local ka=0
-- a<.5: só o brilho macio; a>=.5: bolinha com miolo branco; fig: 1 bala, 2 lua, 3 onda, 4 bolha, 6+n figura n do shader, 19 carta
local function poe(p,s,c,a,fig,rot) if k_>=#rl then return end;k_+=1;local q=rl[k_];move(q.p,CF(p*S));s=max(.01,s);if not q.s or abs(q.s-s)>.02+s*.03 then q.s=s;q.g.Size=UDim2.fromScale(s*S,s*S) end
	if q.c~=c then q.c=c;q.i.ImageColor3=c end;a=min(1,a);local n=fig or (a<.5 and "brilho" or 0)
	if q.n~=n then q.n=n;if n=="brilho" then q.i.Image=im("brilho");q.i.ImageRectSize=Vector2.zero;q.i.ImageRectOffset=Vector2.zero;q.j.Visible=false else q.i.Image=FG;q.i.ImageRectSize=V(126,126);local x,y=n%8*128+1,n//8*128+1;q.i.ImageRectOffset=V(x,y);q.j.ImageRectOffset=V(x,y+512);q.j.Visible=true end end
	if not q.a or abs(q.a-a)>.04 then q.a=a;q.i.ImageTransparency=1-a;q.j.ImageTransparency=1-a end;local gr=fig and rot or 0;if q.gr~=gr then q.gr=gr;q.i.Rotation=gr;q.j.Rotation=gr end;if not q.on then q.on=true;q.g.Enabled=true end end
-- raios agora são bolinhas de luz tremendo, como no original
local ondas={};local on_={};function J.onda(p,r,c) if #ondas>14 then return end;local q=table.remove(on_);local i,m;if q then i,m=q[1],q[2];i.ImageColor3=c;i.ImageTransparency=0;m.CFrame=CF(p3(p,.05))*ANG(-PI/2,0,0) else i,m=tela(V(r*2,r*2)*S,CF(p3(p,.05))*ANG(-PI/2,0,0),im("fx_anel"),c,fx) end;table.insert(ondas,{m=m,i=i,p=p,r=r,t=0}) end
local av_={};local Av={};Av.__index=Av
function J.avisoN(a) local v=setmetatable({},Av);if a.c and #av_>0 then local q=table.remove(av_);v.i,v.a,v.b=q.i,q.a,q.b;v.c=true;v.a.Size=V3(a.r*2*S,a.r*2*S,.05) elseif a.c then v.c=true;v.i,v.a=tela(V(a.r*2,a.r*2)*S,CF(p3(a.p,.035))*ANG(-PI/2,0,0),im("fx_aviso"),cor("#ff3850"),fx);v.b=disco(.1,cor("#ff3850"),.5) else local c=cor("#ff3850");v.a=parte(V3(a.w*2*S,.06,a.l*S),CF(),c,fx,Enum.Material.Neon);v.a.Transparency=.75;v.b=parte(V3(a.w*2*S,.08,.1),CF(),c,fx,Enum.Material.Neon);v.b.Transparency=.5 end;v:quadro(0,a);return v end
function Av:quadro(u,a) if a.c then self.a.CFrame=CF(p3(a.p,.035))*ANG(-PI/2,0,0);self.b.CFrame=CF(p3(a.p,.05))*DEIT;local z=max(.05,a.r*2*u*S);self.b.Size=V3(.08,z,z) else local r=CFrame.lookAt(p3(a.p,.035),p3(a.p+a.d,.035));self.a.CFrame=r*CF(0,0,-a.l*.5*S);local l=max(.05,a.l*u*S);self.b.Size=V3(a.w*2*S,.08,l);self.b.CFrame=r*CF(0,.05,-l*.5) end end
function Av:some() if self.c then self.a.CFrame=CF(0,-90,0);self.b.CFrame=CF(0,-90,0);table.insert(av_,self) else self.a:Destroy();self.b:Destroy() end end
local po_={};local Po={};Po.__index=Po
function J.pocaN(p,r,c,k) local z=r*2.24*S;local cf=CF(p3(p,.03+rng:NextNumber(0,.01)))*ANG(-PI/2,0,0)*ANG(0,0,rng:NextNumber(0,TAU));local q=table.remove(po_);local i,m;if q then i,m=q[1],q[2];i.ImageColor3=c;m.CFrame=cf else i,m=tela(V(z,z),cf,im("fx_poca"),c,fx) end;local v=setmetatable({r=r,k=k,m=m,i=i,z=z},Po);return v end
function Po:quadro(e,a) local z=max(.05,self.z*e);self.m.Size=V3(z,z,.05);self.i.ImageTransparency=1-a*(self.k=="gas" and .6 or .9) end
function Po:some() self.m.CFrame=CF(0,-90,0);table.insert(po_,{self.i,self.m}) end
local ct={};for i=1,6 do ct[i]=false end
local function arco(i) if not ct[i] then local g,m=tela(V(4,4),CF(0,-90,0),im("fx_corte"),W,fx);g.Parent.LightInfluence=0;ct[i]={m=m,i=g} end;return ct[i] end
-- números e falas
-- números de dano com a letra do jogo
local LT=J.C.D.livro.let;local im=J.im
local function numero(q,s) if q.t==s then return end;q.t=s;local L={};local w=0;for _,c in utf8.codes(s) do local m=LT.l[utf8.char(c)];table.insert(L,m or false);w+=m and m[4] or LT.z*.2 end;local e=.80/LT.z;local as=5.5;local k=math.min(1,as/(w*e));e*=k;local x=(as-w*e)/2;local n=0
	for _,m in L do if m then for c=1,2 do n+=1;local g=q.l[n];if not g then g=novo("ImageLabel",{BackgroundTransparency=1,ZIndex=c},q.g);q.l[n]=g end;g.ZIndex=c;g.Image=im(c==1 and "lt_borda" or "lt_cheia");g.ImageRectOffset=Vector2.new(m[1],m[2]);g.ImageRectSize=Vector2.new(m[3],LT.h);g.Position=UDim2.fromScale((x-LT.f*e)/as,.5-.62*k);g.Size=UDim2.fromScale(m[3]*e/as,LT.h*e);g.Visible=true end end;x+=(m and m[4] or LT.z*.2)*e end
	for i=n+1,q.n do q.l[i].Visible=false end;q.n=math.max(q.n,n);q.u=n end
local CB=cor("#3a1d5a")
local nu={};for i=1,14 do local p=parte(V3(.1,.1,.1),CF(0,-60,0));p.Transparency=1;local g=novo("BillboardGui",{Size=UDim2.fromScale(12,3),LightInfluence=0,AlwaysOnTop=true,Enabled=false},p);nu[i]={p=p,g=g,l={},t="",n=0} end
-- ---------- câmera
local CP,CA=V3(0,7.2,7.65),V3(0,.35,-.62);local foco=Vector3.zero;local zoom=.76;local alto=0
function J.camera(d)
	if J.camLivre then return end;local a=Vector3.zero;local g=J.G[1];local zq=1;local aq=0
	if g then -- segue o gato de perto; abre para caber quem está brigando com ele
		local x,z=g.p.X,g.p.Y;local lx,lz,n,longe=0,0,0,0
		for _,m in J.mon do if m.p then local dx,dz=m.p.X-x,m.p.Y-z;local w=math.max(math.abs(dx)/1.9,math.abs(dz)*(dz>0 and 1.15 or .8));longe=max(longe,w);lx+=dx;lz+=dz;n+=1 end end
		zq=math.clamp(.76+(longe-2)*.10,.76,.92);if J.pr then zq=.94 elseif J.fug.on then zq=max(zq,.98) end;local bo=J.boss;if bo and bo.p then zq=max(zq,bo.fug and 1.0+min(.12,.02*J.fug.nv) or .90);local dz=bo.p.Y-z;aq=math.clamp(1.5-math.abs(bo.p.X-x)*.75,0,1)*math.clamp(dz*2+.4,0,1)*math.clamp(4-dz,0,1);zq+=aq*.06 end -- chefe na frente do gato: olha mais de cima
		if n>0 then lx=math.clamp(lx/n*.35,-1.5,1.5);lz=math.clamp(lz/n*.35,-1.1,1.1) end
		local fx,fz=max(.8,J.X-2.1),max(.6,J.Z-.7);a=V3(math.clamp(x+lx,-fx,fx),0,math.clamp(z+lz-.15,-fz,fz))
	elseif J.fase=="livro" then a=V3(sin(J.tt*.12)*1.2,-.8,-.8) end
	alto+=(aq-alto)*min(1,d*2.4);zoom+=(zq-zoom)*min(1,d*(zq>zoom and 2.6 or 1.1))
	foco=(foco-a).Magnitude<4 and foco:Lerp(a,min(1,d*4.5)) or a;local v=cam.ViewportSize;local as=math.clamp(v.X/max(1,v.Y),1.2,2.4);cam.CameraType=Enum.CameraType.Scriptable;cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(20.8))*max(1,1.86/as)))
	local s=V3(rng:NextNumber(-1,1)*J.tr*.13,rng:NextNumber(-1,1)*J.tr*.13,0);local cf=CFrame.lookAt((CA+(CP-CA+V3(0,alto*1.7,-alto*3.6))*zoom+foco)*S,(CA+foco)*S)*CF(s*S);local M=J.camMix;if M and M.k>0 then cf=cf:Lerp(M.cf*CF(s*S*.5),M.k);cam.FieldOfView+=(M.fov-cam.FieldOfView)*M.k end;cam.CFrame=cf
end
local COR_B=cor("#ff3a5a")
function J.passo_morte(x,d) -- gata de sombra que flutua e abre os braços quando vai bater
	local tt=J.tt;local b=x.b;if x.som_~=x.sv_ then x.sv_=x.som_;b:ver(not x.som_) end;x.pi=max(0,x.pi-d*7);x.sq+=(1-x.sq)*min(1,d*8);local v=(x.p-(x.ult or x.p))/max(d,.001);x.ult=x.p;if v.Magnitude>14 then v=Z0 end;b.ang=lang(b.ang,math.atan2((x.cdir or x.dir).X,(x.cdir or x.dir).Y),min(1,d*9))
	b:passo(d,x.p,b.ang,{v=U.lim(v,3),y=x.y+.25+.10*sin(tt*2)+(x.nasc>0 and (x.nasc/1.6)^2*2.5 or 0),K=V3(0,.12*sin(tt*1.3),0),E=x.gpz and x.gpz.ME or x.ocup and V3(-1.5,0,-.5) or nil,D=x.gpz and x.gpz.ME or x.ocup and V3(-1.5,0,.5) or nil,dor=x.pi>.7 and .3 or 0})
	if x.pi>.05 then b:pisca(W,x.pi*.55) elseif x.fu then b:pisca(cor("#ff3a6a"),.12+.08*sin(tt*7)) end
	for j=0,5 do local u=(tt*.5+j/6)%1;poe(V3(x.p.X+sin(j*2.4+tt)*.7*(1-u*.5),.15+u*2.1,x.p.Y+cos(j*2.4+tt)*.45),.34*sin(u*PI)+.01,j%2==0 and cor("#c86aff") or cor("#6a2ab8"),.75) end;poe(V3(x.p.X,.9,x.p.Y-.2),3.4+.2*sin(tt*3),cor("#8a3ad8"),.36)
	if x.tonto>0 then for j=0,2 do local a=tt*5+j*TAU/3;poe(V3(x.p.X+cos(a)*x.r,2.1,x.p.Y+sin(a)*.6*x.r),.32,cor("#ffe07a"),1,9,(tt*60+j*40)%360) end end
end
J.brilha=poe
local EST={[3]="estrela"}
local function fantasma(g) local tt=J.tt;poe(V3(g.p.X,.65,g.p.Y),2.5+.2*sin(tt*3),cor("#8ad0ff"),.42)
	for j=0,4 do local u=(tt*.45+j*.2)%1;poe(V3(g.p.X+sin(j*2.4+tt)*.35,.2+u*1.3,g.p.Y+cos(j*2.4)*.35),.2*sin(u*PI)+.01,cor("#d8f0ff"),.8) end
	for j=0,math.floor((g.rev or 0)*24)-1 do local q=j*TAU/24-PI*.5;poe(V3(g.p.X+cos(q)*1.05,.08,g.p.Y+sin(q)*1.05),.3,cor("#ffe07a"),.95) end end
function J.desenha(d)
	local tt=J.tt;k_=0;J.camera(d)
	for _,g in J.am.A do if not table.find(J.am.vl,g) then if g.perto then g.perto=false;g.b:passo(d,V(0,-400),0,{}) end else g.perto=true end end -- amigo em outra sala some
	for _,g in J.todos() do -- meu gato e os dos amigos
		g.sq+=(1-g.sq)*min(1,d*9);g.dor=max(0,g.dor-d*2);g.gol=max(0,g.gol-d/(g.k=="barao" and .46 or .34));g.fst=max(0,g.fst-d);g.seg=max(0,g.seg-d);if g.gir>0 then g.gir=max(0,g.gir-d/.34) end
		local ol=g.at~=Z0 and g.at or g.mv.Magnitude>.1 and g.mv or Z0;if ol~=Z0 then g.ang=lang(g.ang,math.atan2(ol.X,ol.Y),min(1,d*16)) end;if J.fase=="morte" or J.fase=="fim" then g.mt+=d/max(.05,J.escT) else g.mt=0 end
		g.b:passo(d,g.p,g.ang,{v=(J.fase=="jogo" or J.fase=="praca") and g.v or Z0,gol=g.gol,carga=g.car,lado=g.lado,dor=g.dor,rola=g.pul>0 and 1-math.clamp(g.pul/.26,0,1) or nil,bd=g.bd,gir=g.gir,festa=g.fst,segura=g.seg,morto=g.mt,y=g.preso and .35+.10*sin(tt*24) or nil});g.b:ver(J.fase~="jogo" or g.inv<=0 or g.dor>0 or g.inv%.16<.1 or g.inv>1.2,g.fan)
		if g.dor>0 then g.b:pisca(cor("#ff5a5a"),.75*g.dor^3) elseif g.car>0 then g.b:pisca(cor("#ffffd8"),.35*g.car*(.5+.5*sin(tt*22))) end
		if J.fase~="morte" then local c=cor(Da.GATOS[g.k].c);if g.car>0 then local u=g.ua;poe(V3(g.p.X+u.X*.5,.6,g.p.Y+u.Y*.5),.4+1.1*g.car,c,.6*g.car+.2) end;if g.fan then fantasma(g) end;if J.bolha>0 and not g.am then poe(V3(g.p.X,.55,g.p.Y),1.7,cor("#a0e8ff"),.3) end;if not g.am and J.pl("furia")>0 and J.vidas<=2 then poe(V3(g.p.X,.5,g.p.Y),2.4,cor("#ff3a3a"),.35) end;if g.seg>0 then local u=math.clamp((1.1-g.seg)*5,0,1);poe(V3(g.p.X,1.75,g.p.Y),1.5*u+.2*sin(tt*12),cor("#ffe07a"),.49*min(1,g.seg*4));poe(V3(g.p.X,1.76,g.p.Y),.42*u,cor("#fff6d0"),1,9) end end
	end
	if J.fug.on then J.fug.desenha(tt) end
	for _,x in J.aju do
		if x.t=="amigo" then x.gol=max(0,x.gol-d/.34);x.b:passo(d,x.p,x.ang,{v=(x.p-x.ult)/max(d,.001)*.8,gol=x.gol,lado=x.lado});x.ult=x.p else x.b:pose(x.p,(x.t=="orb" and .25 or .1*abs(sin(tt*7))),x.t=="orb" and tt*4 or x.ang,nil,V3(2-x.sq,x.sq,2-x.sq)) end end
	for _,q in J.cbr or {} do if q[3]>.004 then local v=cam.CFrame.LookVector*-.12;poe(q[1]+v,q[3]*(q[3]>.5 and 3 or 5),q[2],.45);poe(q[1]+v*1.1,q[3]*(q[3]>.5 and 1 or 1.9),q[2]:Lerp(W,q[3]>.5 and .5 or .15),q[3]>.5 and .3 or .97) end end
	for _,x in J.mon do
		if x.k=="morte" then J.passo_morte(x,d);continue end
		local b=x.b;local ang=lang(b.ang,x.dis and 0 or math.atan2((x.cdir or x.dir).X,(x.cdir or x.dir).Y),min(1,d*9));x.pi=max(0,x.pi-d*7);local pc,pa=W,x.pi*.8
		if x.dis then b:pose(x.p,0,0,nil,Vector3.one*(1+((tt+x.mx)%3.1<.25 and .05 or 0)*sin(tt*50)))
		else
			b.ang=ang;local rx,ry,rz,y,ex,ey,ez=corpo(x,d,tt);x.sq+=(1-x.sq)*min(1,d*8);local e=1;local cy,gx=0,0;ex*=1.5-x.sq*.5;ey*=x.sq;ez*=1.5-x.sq*.5
			if x.giro and x.giro>0 then x.giro=max(0,x.giro-d/.4);gx=TAU*2*(1-x.giro) end
			if x.nasc>0 then
				if not x.boss then local u=1-x.nasc/.45;e=max(.02,volta(u));gx=(1-u)*(1-u)*7;cy=.55*sin(PI*u)
				else local u=1-x.nasc/1.6;if u<.3 then cy=7*(1-(u/.3)^2);ex*=.88;ey*=1.2;ez*=.88 else if not x.caiu then x.caiu=true;J.treme(1.3);J.som("boom",-1,.6);J.puf(x.p,cor("#e8dcc8"),34,7,.8);J.onda(x.p,2.6,x.c);x.an.cai=1 end;local v=(u-.3)/.7;local k=sua((v-.3)/.12)*sua((1-v)/.2);ey*=1+.14*k;rz+=.05*sin(tt*46)*k;rx-=.22*k;local P=b.pose_;if P then P.bEx=-.3*k;P.bDx=-.3*k;P.bEy=1.35*k;P.bDy=1.35*k end end end end
			b.boss_=x.boss;local pp=x.p;if x.gpz and x.gpz.f then pp+=V(sin(ang),cos(ang))*x.gpz.f end;b:pose(pp,x.y+y*b.e+cy+((x.voa and not x.boss) and .2 or 0),ang,V3(rx,ry+gx,rz),V3(ex*e,ey*e,ez*e)) end
		if x.pi<=.05 then if x.tonto>0 or x.lento>0 then pc=cor("#80d8ff");pa=.42 elseif x.ouro then pc=cor("#ffcc33");pa=.38 end;if x.st=="acende" or x.st=="mira" then pc=cor("#ff4c33");pa=.35+.35*sin(tt*30) end end
		if x.som_ then b:ver(.85) elseif x.st=="surge" then b:ver(.4) else b:ver(0) end;b:pisca(pc,pa)
		if x.fo>0 then for j=0,2 do local u=(tt*1.6+j*.33)%1;poe(V3(x.p.X+sin(tt*7+j*2)*x.r*.6,.3+u*1.1,x.p.Y+.1),.45*(1-u),x.fc,.9) end end
		if x.tonto>0 then for j=0,2 do local a=tt*5+j*TAU/3;poe(V3(x.p.X+cos(a)*x.r,b.h*2.2+.1,x.p.Y+sin(a)*.6*x.r),.32,cor("#ffe07a"),1,9,(tt*60+j*40)%360) end end
	end
	for _,o in J.obs do if o.fixo then local w=J.G[1] and J.G[1].p-o.p or V(0,1);o.b:passo(d,o.p,0,{olha=math.clamp(math.atan2(w.X,w.Y),-.9,.9)}) end end
	if J.solto then local s=J.solto;s.t+=d;s.b:passo(d,s.p,0,{festa=1,y=abs(sin(s.t*6))*.32*max(0,1-s.t*.3)}) end
	for _,q in J.itens do local b=q.b;if b.gira then b:pose(q.p);b.gira.CFrame=CF(p3(q.p,.08))*ANG(-PI/2,0,0)*ANG(0,0,tt*1.5) elseif q.k=="ped" then b:pose(q.p,0,0) elseif q.k=="bau" then b:pose(q.p,0,0,nil,V3(1,1+.04*sin(q.t*5),1)) else b:pose(q.p,.1+.09*sin(q.t*3),q.k~="bomba" and q.t*2.2 or sin(q.t*2)*.3) end
		local c=({peixe="#ff9ac0",chave="#ffd84a",moeda="#ffcf4a",bomba="#a08aff",bau="#ffd07a",ped="#ffe07a",descer="#7ad8ff",pagina="#d08aff"})[q.k] or "#ffa0c8";poe(V3(q.p.X,.6,q.p.Y),((q.k=="ped" or q.k=="descer") and 3 or 1.5)+.15*sin(q.t*3),cor(c),.32);if q.k=="ped" or q.k=="descer" then for j=0,4 do local u=(q.t*.4+j*.2)%1;poe(V3(q.p.X+sin(j*2.4+q.t)*.6,.3+u*1.6,q.p.Y+cos(j*2.4+q.t)*.36),.16*sin(u*PI),cor(c):Lerp(W,.4),.9) end end end
	for _,o in J.bom do o.b:pose(o.p,0,0,nil,Vector3.one*(1+.14*abs(sin(o.t*(o.t<.6 and 16 or 8)))));o.b:pisca(cor("#ff8050"),.6*abs(sin(o.t*12)));poe(V3(o.p.X+.1,.85,o.p.Y),.5+.2*sin(tt*40),cor("#ffb03a"),.9) end
	for _,o in J.port do if o.ab then o.pt.CFrame=o.d=="S" and o.pt.CFrame or o.pt.CFrame;o.i.Rotation=tt*40%360;local v=J.DV[o.d];poe(V3(o.p.X+v.X*.3,o.d~="S" and .9 or .25,o.p.Y+v.Y*.3),2.6+.2*sin(tt*3),o.c,.32);for j=0,2 do local u=(tt*.8+j/3)%1;poe(V3(o.p.X-v.X*(.9-u*1.1),.12,o.p.Y-v.Y*(.9-u*1.1)),.34*sin(u*PI),o.c:Lerp(W,.5),.9) end end end
	for i=1,6 do local c=J.cortes[i];local q=c and arco(i) or ct[i];if c and q then c.t+=d;local u=min(1,c.t/.26);local an=math.atan2(cos(c.a),sin(c.a))-c.l*(-1.1+1.22*sua(u/.7));local e=c.r*(.92+.2*u)*2*S;q.m.Size=V3(e,e,.05);q.m.CFrame=CF(p3(c.p,.5))*ANG(0,an+PI,.10*c.l)*ANG(-PI/2,0,0);if q.l~=c.l then q.l=c.l;q.i.ImageRectOffset=V(c.l>0 and 0 or 512,0);q.i.ImageRectSize=V(c.l>0 and 512 or -512,512) end;q.i.ImageTransparency=1-min(1,sua(u/.12)*sua((1-u)/.5)*1.05)
			local w=c.a+c.l*(-1+1.9*u);poe(V3(c.p.X+cos(w)*c.r*.8,.75,c.p.Y+sin(w)*c.r*.8),1.5,cor("#ffb050"),.34*(1-u)) elseif q and q.l then q.l=nil;q.m.CFrame=CF(0,-90,0) end end
	for i=#J.cortes,1,-1 do if J.cortes[i].t>=.26 then table.remove(J.cortes,i) end end
	for i=#J.ecos,1,-1 do local o=J.ecos[i];o.t+=d*2.6;if o.t>=1 then table.remove(J.ecos,i) elseif o.t>0 then for j=0,10 do local q=o.a+(j/10-.5)*1.45;local r=o.r*(.15+.85*o.t);poe(V3(o.p.X+cos(q)*r,.55,o.p.Y+sin(q)*r),.45*(1.1-o.t*.5),o.c:Lerp(W,.35),1-o.t) end end end
	for _,p in J.tir do local q=V3(p.p.X,.55,p.p.Y);local a=(tt*(p.lua and 3 or 1.6)+p.p.X*.1)%1*342
		if p.carta then poe(q-V3(0,.05,0),p.r*4.5,p.c,.32);poe(q,p.r*3.1,W,1,19,(tt*13+p.p.X)%TAU*57.3);continue end;poe(q,p.r*4,p.c,.4)
		if p.vento then for j=0,12 do local u=j/13;local w=tt*11-u*9;poe(V3(q.X+cos(w)*p.r*(.25+u),.12+u*1.25,q.Z+sin(w)*.8*p.r*(.25+u)),.16+.16*u,p.c:Lerp(W,.4*(1-u)),.85) end;continue end
		if p.planeta then poe(q,p.r*2.7,p.c,1,1);for j=0,11 do local w=j*TAU/12+tt*3;poe(V3(q.X+cos(w)*p.r*2,.56+.18*cos(w+.6),q.Z+sin(w)*.55*p.r*2),.13,cor("#ffe8b0"),.9) end;continue end
		if p.lua then for j=0,6 do local w=tt*14+j*.26;poe(q+V3(cos(w)*p.r*.8,.01,sin(w)*p.r*.8),p.r*1.1*(1-abs(j-3)/4)+.04,p.c:Lerp(W,.3),.95) end else poe(q+V3(0,.02,0),p.r*2.9,p.c,1,6+(p.fg or 3),a) end
		for j=1,3 do poe(q-V3(p.v.X*.022*j,.05,p.v.Y*.022*j),p.r*(1.9-j*.4),p.c,.3) end end
	for _,p in J.bal do local y=.55+(p.arco and sin(min(1,p.arco)*PI)*3.2 or 0);local q=V3(p.p.X,y,p.p.Y);if p.arco then poe(q,p.r*3.2,p.c,1,6+(p.fg or 12),tt*1.5%1*342) else poe(q,p.r*4.2,COR_B,.49);poe(q+V3(0,.01,0),p.r*2.5,p.c:Lerp(cor("#ff5a6a"),.35),1,1);poe(q+V3(0,.02,0),p.r*1.1,W,.95) end end
	for _,r in J.raios do local l=(r.a-r.b).Magnitude;local z=r.z or 0;local n=l<7 and 12 or 22;local e=z<=0 and .36 or (z>.3 and min(z,1)*2.3 or .8)*r.t/.25;for i=0,n-1 do local p=r.a:Lerp(r.b,i/(n-1));poe(V3(p.X+rng:NextNumber(-.13,.13),.6,p.Y+rng:NextNumber(-.13,.13)),e,r.c,z<=0 and .95 or .6) end end
	for i=k_+1,ka do rl[i].g.Enabled=false;rl[i].on=false end;ka=k_
	for i=#J.raios,1,-1 do J.raios[i].t-=d;if J.raios[i].t<=0 then table.remove(J.raios,i) end end
	for i=#ondas,1,-1 do local o=ondas[i];o.t+=d*3.6;local k=min(1,o.t);local z=o.r*2*(.3+.8*k)*S;o.m.Size=V3(z,z,.05);o.i.ImageTransparency=k;if k>=1 then o.m.CFrame=CF(0,-90,0);table.insert(on_,{o.i,o.m});table.remove(ondas,i) end end
	for i=#J.num,1,-1 do J.num[i].t+=d;if J.num[i].t>.8 then table.remove(J.num,i) end end
	for i,q in nu do local n=J.num[#J.num-i+1];q.g.Enabled=n~=nil and not J.folha;if n then local a=math.clamp(2.4-n.t*3,0,1);local z=.46*n.z*(1+max(0,.12-abs(n.t))*4);q.p.Position=p3(n.p,n.y+max(0,n.t)*1.5);q.g.Size=UDim2.fromScale(11*z*S*.5,z*S);numero(q,n.s);for i=1,q.u do local g=q.l[i];g.ImageColor3=i%2==1 and CB or n.c;g.ImageTransparency=1-a end end end
	if J.cirL and J.cirL.Parent then J.cirL.Transparency=.35+.35*sin(tt*2.1) end
	local g1=J.G[1];if J.leve<2 then luz(1,g1 and V3(g1.p.X,1.5,g1.p.Y+.25) or Vector3.zero,cor("#ffdca0"),g1 and .55 or 0,4.2);local c=J.cortes[1];luz(2,c and V3(c.p.X+cos(c.a)*1.2,.7,c.p.Y+sin(c.a)*1.2) or Vector3.zero,c and c.c or W,c and 1.3*(1-c.t/.26) or 0,3.8);local p=J.tir[1] or J.bal[1];luz(3,p and V3(p.p.X,.6,p.p.Y) or Vector3.zero,p and p.c or W,p and .8 or 0,2.4);local o=ondas[1];luz(4,o and V3(o.p.X,.7,o.p.Y) or Vector3.zero,o and o.i.ImageColor3 or W,o and 1.6*max(0,1-o.t) or 0,4.5) end
	J.descarrega();solta_hl();if J.painel then J.painel(d) end
end
end
