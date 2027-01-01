local X=require("../src/Xadrez")
local function perft(j,d) local L=X.lances(j);if d==1 then return #L end;local n=0;for _,m in L do n+=perft(X.aplica(j,m),d-1) end;return n end
local T={{"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1",3,8902},{"r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1",2,2039},{"8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1",3,2812}}
for _,q in T do print(q[2],perft(X.fen(q[1]),q[2]),"quer",q[3]) end
print("mate",X.fim(X.fen("rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3")),"afogado",X.fim(X.fen("7k/5Q2/6K1/8/8/8/8/8 b - - 0 1")))
local s=7;local R={NextNumber=function() s=(s*16807)%2147483647;return s/2147483647 end};R.NextInteger=function(self,a,b) return a+math.floor(R.NextNumber()*(b-a+1)) end
print("mate em 1:",(function() local j=X.fen("k7/8/1K6/8/8/8/8/7R w - - 0 1");local m=X.robo(j,2,R);return X.fim(X.joga(j,m)) end)())
for g=1,3 do local j=X.novo();local t0=os.clock();local mx=0;local n=0;while n<140 do local f=X.fim(j);if f then print("partida",g,f,n,j.v);break end;local a=os.clock();local m=X.robo(j,j.v=="w" and 3 or 1,R);mx=math.max(mx,os.clock()-a);j=X.joga(j,m);n+=1 end;print("lances",n,"maior espera",mx) end
