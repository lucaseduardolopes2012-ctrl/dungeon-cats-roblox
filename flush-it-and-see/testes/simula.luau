-- joga sozinho: quanto tempo leva cada sala?
local function vida(seed) math.randomseed(seed);local rn=math.random;local s=R.novo();local t=0;local MAR={};local rar={};local ult=0
	local function passa(d) t+=d;s.g+=R.total(s)*d end
	while t<3600*12 do
		local sala=1;for i,S in R.SALAS do if R.F(s)>=R.forca(S.nv)*.8 then sala=i end end;if not MAR[sala] then MAR[sala]=t end
		local S=R.SALAS[sala];passa(4+sala*3);local L={}
		while #L<R.cabe(s) do local i=R.item(sala,rn);local hp=S.hp*R.TAM[i.t].e;passa(math.max(1,math.ceil(hp/(R.F(s)*1.25)))*.36+1.6);s.g+=S.ouro;table.insert(L,i) end
		passa(5+4);local b=R.bicho(R.sorte(L,s),rn);local r=R.B[b.k].r;rar[r]=rar[r] or t;R.guarda(s,b)
		for _,q in {'ar','tr'} do R.pega(s,q,s[q]+1) end;do local b=1;for _,q in R.TREINO do if s.fo>=q.nv then b=q.m end end;R.treina(s,b*4*20);passa(24) end
		for _=1,40 do local m,mp;for _,q in {"mo","so","ve","es"} do local p=R.preco(q,s);if p and (not mp or p*(q=="es" and .7 or 1)<mp) then m,mp=q,p*(q=="es" and .7 or 1) end end;if not m or not R.compra(s,m) then break end end
	end
	return MAR,rar,s end
local A,B={},{};for i=1,30 do local m,r=vida(i);for k=1,7 do A[k]=A[k] or {};table.insert(A[k],m[k] or 1e9);B[k]=B[k] or {};table.insert(B[k],r[k] or 1e9) end end
for k=1,7 do table.sort(A[k]);table.sort(B[k]);print(k,"sala em",string.format("%.1f min",A[k][15]/60),"raridade em",string.format("%.1f min (cedo %.1f)",B[k][15]/60,B[k][3]/60)) end
for _,q in {3,12,60,300,1500,6000,30000,2e5} do local c=R.chances(q);local o="";for _,x in c do o..=string.format("%.3f%% ",x*100) end;print("sorte",q,o) end
local s=R.novo();s.B={{k="coco",t=5,m=4}};assert(R.offline(s,1e9)==R.offline(s,8*3600));assert(#R.limpa({B={{k="x"}},g=0/0}).B==0);assert(R.limpa(nil).g==0);print("CERTO")
