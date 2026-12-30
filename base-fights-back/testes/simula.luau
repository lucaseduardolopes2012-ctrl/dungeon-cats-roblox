local M=require("../src/Luta");local NAN=0/0
local function roda(sem,noite,gente,hab,joga,pec) local L=M.novo(sem,noite,pec);local V={};for i=1,4 do L.p[i].hab=hab;if gente[i] then M.ocupa(L,i,true) end end
	local dt=1/30;while L.t<400 and (L.fase=="intro" or L.fase=="luta") do if joga then joga(L) end;M.passo(L,dt);for _,e in M.eventos(L) do V[e[1]]=(V[e[1]] or 0)+1;if e[1]=="aviso" then V["a_"..e[2]]=(V["a_"..e[2]] or 0)+1 end;if e[1]=="soco" then V["s_"..e[2]]=(V["s_"..e[2]] or 0)+1 end end
		for _,o in {L.g,L.c} do for k,v in o do if type(v)=="number" then assert(v==v and math.abs(v)<1e6,"numero ruim "..k) end end end;assert(L.g.hp>=0 and L.g.hp<=L.g.hpm and L.c.hp>=0) end
	return L,V end
local tudo={}
local function lote(nome,n,noite,gente,hab,joga,pec) local w,t,a,hp,mx=0,0,0,0,0;for s=1,n do local L,V=roda(s*7919,noite,gente,hab,joga,pec);if L.fase=="vitoria" then w=w+1;hp=hp+L.g.hp/L.g.hpm end;if L.fase=="luta" then a=a+1 end;t=t+L.t-4.2;mx=math.max(mx,L.t);for k,v in V do tudo[k]=(tudo[k] or 0)+v end end
	print(string.format("%-34s vence %5.1f%%  dura %5.1fs (max %3.0f)  vida que sobra %3.0f%%  sem fim %d",nome,w/n*100,t/n,mx,w>0 and hp/w*100 or 0,a));return w/n,t/n,a end
local N={};local bom={}
for q=1,5 do N[q]=lote("time bom, noite "..q,150,q,{},.88) end
local med=lote("so ajudantes, noite 1",150,1,{},.62);local par,_,s1=lote("todos parados",60,1,{true,true,true,true},0)
local um=lote("1 parado + ajudantes",80,1,{false,true,false,false},.62)
lote("time bom noite 3 com pecas",100,3,{},.88,nil,{garra=true,casco=true,lampada=true})
local r=1;local function R() r=(r*16807)%2147483647;return r/2147483647 end
local AC={"A","a","B","b","junta","anda","xx"};local _,_,s2=lote("apertando tudo ao acaso",80,1,{true,true,true,true},0,function(L) for _=1,2 do M.entrada(L,1+math.floor(R()*4),AC[1+math.floor(R()*7)],R()*2-1,R()*2-1) end end)
lote("lixo e NaN",40,1,{true,true,true,true},0,function(L) M.entrada(L,math.floor(R()*9)-2,AC[1+math.floor(R()*7)],NAN,1/0);M.entrada(L,"x",{},{},nil);M.entrada(L,1,"anda",1e300,"q");M.votar(L,1,NAN) end)
local falta={};for _,k in {"a_martelo","a_investida","a_cracas","a_facho","a_belisca","s_rapido","s_forte","s_voadora","s_toc","desviou","aparou","parou","apagou","preso","casa","casacaiu","fase2","girou","cara","quebrou","ruge","empurra","tonto"} do if not tudo[k] then table.insert(falta,k) end end
print("nunca aconteceu:",#falta==0 and "nada" or table.concat(falta," "))
assert(N[1]>=.93,"noite 1 dificil demais");assert(par==0);assert(s1==0 and s2==0);assert(#falta==0);for q=2,5 do assert(N[q]<=N[q-1]+.02,"noite "..q.." mais facil") end;print("TUDO CERTO")
