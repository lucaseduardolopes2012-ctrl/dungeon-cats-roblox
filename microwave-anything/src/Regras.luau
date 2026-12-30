--!nonstrict
-- regras do Micro-ondas: coisas, nomes, calor e dinheiro. Só contas, roda igual no teste.
local M={}
M.COISAS={ -- valor, zona, {começo,fim} do nome em português e em inglês
	pato={v=1,z=1,pt={"Pato","pato"},en={"Duck","duck"},n={"Pato","Duck"}},banana={v=1,z=1,pt={"Bana","nana"},en={"Bana","nana"},n={"Banana","Banana"}},
	pimenta={v=2,z=1,pt={"Pimen","menta"},en={"Pep","epper"},n={"Pimenta","Pepper"}},queijo={v=2,z=1,pt={"Quei","queijo"},en={"Chee","cheese"},n={"Queijo","Cheese"}},
	cacto={v=9,z=2,pt={"Cac","acto"},en={"Cac","actus"},n={"Cacto","Cactus"}},peixe={v=10,z=2,pt={"Pei","peixe"},en={"Fi","fish"},n={"Peixe","Fish"}},
	sorvete={v=13,z=2,pt={"Sorve","vete"},en={"Ice","cream"},n={"Sorvete","Ice Cream"}},abacaxi={v=16,z=2,pt={"Abaca","caxi"},en={"Pine","apple"},n={"Abacaxi","Pineapple"}},
	carro={v=60,z=3,pt={"Car","carro"},en={"Car","car"},n={"Carro","Car"}},bomba={v=75,z=3,pt={"Bom","bomba"},en={"Bom","bomb"},n={"Bomba","Bomb"}},
	privada={v=95,z=3,pt={"Priva","vada"},en={"Toi","toilet"},n={"Privada","Toilet"}},foguete={v=120,z=3,pt={"Fogue","guete"},en={"Rock","rocket"},n={"Foguete","Rocket"}},
}
M.ORDEM={"pato","banana","pimenta","queijo","cacto","peixe","sorvete","abacaxi","carro","bomba","privada","foguete"}
M.TIPOS={normal=1,ouro=3,arco=8,queimado=.6}
M.TEMPO=5.2;M.VAGAS=8
M.PRECO_ZONA={0,700,30000};M.RENASCE=2500000
function M.nome(a,b,l) local A,B=M.COISAS[a],M.COISAS[b];l=l=="pt" and "pt" or "en";if a==b then return (l=="pt" and "Super " or "Super ")..A.n[l=="pt" and 1 or 2] end;local x,y=A[l][1],B[l][2];if string.lower(string.sub(x,-1))==string.sub(y,1,1) then y=string.sub(y,2) end;return x..y end
function M.renda(a,b,t,s) return math.max(1,math.floor((M.COISAS[a].v+M.COISAS[b].v)*M.TIPOS[t]*(1+.5*((s and s.pot) or 0))*2^((s and s.ren) or 0)+.5)) end
-- calor: cada toque soma, e ele cai sozinho. Passou de 1, explode.
M.TOQUE=.085;M.CAI=.16
function M.esquenta(c) return c+M.TOQUE end
function M.esfria(c,dt) return math.max(0,c-M.CAI*dt) end
function M.saida(c) if c>1 then return "queimado" elseif c>=.86 then return "arco" elseif c>=.58 then return "ouro" end;return "normal" end
function M.preco(q,s) if q=="vel" then return s.vel<8 and math.floor(60*2.1^s.vel) or nil elseif q=="pot" then return s.pot<20 and math.floor(90*2.35^s.pot) or nil elseif q=="zona" then return M.PRECO_ZONA[s.zona+1] elseif q=="ren" then return s.zona>=3 and M.RENASCE*3^s.ren or nil end end
function M.novo() return {moedas=0,zona=1,vel=0,pot=0,ren=0,B={},A={},n=0} end
function M.compra(s,q) local p=M.preco(q,s);if not p or s.moedas<p then return false end;s.moedas=s.moedas-p;if q=="ren" then s.ren=s.ren+1;s.moedas=0;s.zona=1;s.vel=0;s.pot=0;s.B={} else s[q]=s[q]+1 end;return true end
-- bicho novo: entra numa vaga livre, troca o pior ou é vendido. Devolve novidade, renda, prêmio e vaga
function M.guarda(s,a,b,t) local k=a.."+"..b;local nova=not s.A[k];if nova then s.A[k]=true;s.n=s.n+1 end;local base=M.renda(a,b,t);local r=M.renda(a,b,t,s);local pr=nova and r*12 or 0;local vaga;for i=1,M.VAGAS do if not s.B[i] then vaga=i;break end end
	if not vaga then local p,pv=nil,base;for i=1,M.VAGAS do local q=s.B[i];local v=M.renda(q[1],q[2],q[3]);if v<pv then p,pv=i,v end end;if p then vaga=p;pr=pr+M.renda(s.B[p][1],s.B[p][2],s.B[p][3],s)*10 else pr=pr+r*10 end end
	if vaga then s.B[vaga]={a,b,t} end;s.moedas=s.moedas+pr;return nova,r,pr,vaga end
function M.total(s) local x=0;for i=1,M.VAGAS do local q=s.B[i];if q then x=x+M.renda(q[1],q[2],q[3],s) end end;return x end
function M.limpa(d) -- confere o que veio salvo
	local s=M.novo();if type(d)~="table" then return s end;local function n(x,a,b) return type(x)=="number" and x==x and math.clamp(math.floor(x),a,b) or a end
	s.moedas=n(d.moedas,0,1e15);s.zona=n(d.zona,1,3);s.vel=n(d.vel,0,8);s.pot=n(d.pot,0,20);s.ren=n(d.ren,0,50);if type(d.B)=="table" then for i=1,M.VAGAS do local q=d.B[tostring(i)] or d.B[i];if type(q)=="table" and M.COISAS[q[1]] and M.COISAS[q[2]] and M.TIPOS[q[3]] then s.B[i]={q[1],q[2],q[3]} end end end
	if type(d.A)=="table" then for _,k in d.A do if type(k)=="string" then local a,b=string.match(k,"^(%a+)%+(%a+)$");if a and M.COISAS[a] and M.COISAS[b] and not s.A[k] then s.A[k]=true;s.n=s.n+1 end end end end;return s end
function M.grava(s) local B,A={},{};for i,q in s.B do B[tostring(i)]=q end;for k in s.A do table.insert(A,k) end;return {moedas=s.moedas,zona=s.zona,vel=s.vel,pot=s.pot,ren=s.ren,B=B,A=A} end
-- lugares do mapa (studs)
M.LOTES={{-70,-64,0},{0,-64,0},{70,-64,0},{-70,64,math.pi},{0,64,math.pi},{70,64,math.pi}}
M.FAIXA={{0,34},{36,70},{72,106}}
function M.curto(n) local L={"","K","M","B","T"};local i=1;while n>=1000 and i<5 do n=n/1000;i=i+1 end;if i==1 then return tostring(math.floor(n)) end;return (string.gsub(string.format(n<10 and "%.2f" or n<100 and "%.1f" or "%.0f",n),"%.?0+$",n<100 and "" or "%0"))..L[i] end
return M
