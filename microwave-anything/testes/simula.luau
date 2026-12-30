local R=require("../src/Regras");for _,a in R.ORDEM do for _,b in R.ORDEM do assert(#R.nome(a,b,"pt")>3 and #R.nome(a,b,"en")>2) end end
print(R.nome("pato","pimenta","pt"),R.nome("privada","pato","pt"),R.nome("banana","foguete","pt"),R.nome("queijo","cacto","pt"),R.nome("carro","abacaxi","pt"),R.nome("bomba","banana","pt"),R.nome("cacto","privada","en"),R.nome("pineapple" and "abacaxi","peixe","en"))
for _,n in {0,7,999,1000,1500,12345,100000,2500000} do io=nil;print(n,R.curto(n)) end
-- calor: toques por segundo -> o que sai
for _,tps in {0,1,2,3,3.5,4,5,6,8} do local c,t,ac=0,0,0;local x;while t<R.TEMPO do t=t+1/30;c=R.esfria(c,1/30);ac=ac+tps/30;if ac>=1 then ac=ac-1;c=R.esquenta(c) end;if c>1 then x="BOOM em "..string.format("%.1f",t);break end end;print("toques/s",tps,x or R.saida(c)) end
-- partida de uma criança: 24 s por fornada, compra o que der
local r=99;local function rnd() r=(r*16807)%2147483647;return r/2147483647 end
local s=R.novo();local t=0;local marcos={};while t<3600*1.5 do t=t+24;s.moedas=s.moedas+R.total(s)*24;local P={};for _,k in R.ORDEM do if R.COISAS[k].z<=s.zona then table.insert(P,k) end end;local z=s.zona;local a,b=P[math.max(1,#P-math.floor(rnd()*5))],P[1+math.floor(rnd()*#P)];local q=rnd();R.guarda(s,a,b,q<.12 and "queimado" or q<.6 and "normal" or q<.92 and "ouro" or "arco")
	if t<=24 then print("1a fornada: moedas",s.moedas,"renda",R.total(s)) end
	local ok=true;while ok do ok=false;for _,c in {"ren","zona","pot","vel"} do if R.compra(s,c) then ok=true;local n=c..(c=="zona" and s.zona or c=="ren" and s.ren or "");if not marcos[n] and (c=="zona" or c=="ren") then marcos[n]=t;print(string.format("%s em %.1f min  renda %d  album %d",n,t/60,R.total(s),s.n)) end;break end;if c=="zona" and R.preco("zona",s) and s.moedas>R.preco("zona",s)*.5 then break end end end end
local d=R.limpa(R.grava(s));assert(d.n==s.n and d.moedas==s.moedas and R.total(d)==R.total(s));assert(R.limpa({moedas=0/0,B={{"x"}},A={3,"a+b"}}).moedas==0);print("CERTO")
