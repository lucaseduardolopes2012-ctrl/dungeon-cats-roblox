--!nonstrict
-- regras: salas, itens, bichos, sorte, tamanho, raridade, dinheiro. Só contas.
local M={}
M.RAR={
	{n={"COMUM","COMMON"},cor={190,200,214}},{n={"INCOMUM","UNCOMMON"},cor={110,226,96}},{n={"RARO","RARE"},cor={70,160,255}},{n={"ÉPICO","EPIC"},cor={190,96,255}},
	{n={"LENDÁRIO","LEGENDARY"},cor={255,176,46}},{n={"MÍTICO","MYTHIC"},cor={255,64,110}},{n={"SECRETO","SECRET"},cor={255,240,130}},
}
M.PESO={100,34,9,1.9,.30,.030,.0012};M.EXPO=.20
M.BICHOS={ -- raridade, renda por segundo
	{k="meleco",r=1,g=1,n={"Meleco","Snotty"}},{k="barata",r=1,g=1.4,n={"Barata Beto","Roach Rob"}},{k="ratao",r=1,g=1.8,n={"Ratão Sarnento","Scabby Rat"}},
	{k="pombo",r=2,g=5,n={"Pombo Careca","Bald Pigeon"}},{k="peixe",r=2,g=7,n={"Peixe Zoiudo","Bug-Eyed Fish"}},
	{k="sapao",r=3,g=26,n={"Sapo Verruga","Wart Toad"}},{k="pezao",r=3,g=36,n={"Pezão Fedido","Stinky Foot"}},
	{k="lingua",r=4,g=170,n={"Língua Solta","Big Mouth"}},{k="narigudo",r=4,g=230,n={"Narigudo","Runny Nose"}},
	{k="mumia",r=5,g=1300,n={"Múmia de Papel","Paper Mummy"}},{k="bafao",r=5,g=1800,n={"Bafão","Bad Breath"}},
	{k="cano",r=6,g=13000,n={"Dragão de Cano","Pipe Dragon"}},{k="coco",r=7,g=150000,n={"Cocô de Ouro","Golden Poop"}},
}
M.B={};for i,b in M.BICHOS do M.B[b.k]=b;b.i=i end
M.TAM={{n={"Mini","Tiny"},p=16,e=.62,m=.6},{n={"Normal","Normal"},p=54,e=.88,m=1},{n={"Grande","Big"},p=20,e=1.2,m=1.8},{n={"Gigante","Giant"},p=8,e=1.6,m=3.5},{n={"COLOSSAL","COLOSSAL"},p=2,e=2.15,m=8}}
M.MUT={{n={"",""},p=88,m=1},{n={"Dourado","Golden"},p=7.5,m=2,cor={255,205,60}},{n={"Tóxico","Toxic"},p=3.5,m=3.5,cor={130,255,60}},{n={"Arco-íris","Rainbow"},p=1,m=8,cor={255,120,220}}}
M.ITR={{p=62,m=1},{p=25,m=1.7},{p=9.5,m=3},{p=3,m=6},{p=.5,m=14}} -- raridade do item (cores das 5 primeiras)
M.SALAS={ -- hp, dano, ouro por derrota, sorte dos itens, nível de força recomendado
	{k="vovo",n={"Banheiro da Vovó","Grandma's Bathroom"},hp=26,d=9,ouro=2,s=1,nv=0,it={"papel","dentadura"}},
	{k="posto",n={"Posto de Gasolina","Gas Station"},hp=95,d=13,ouro=9,s=4,nv=6,it={"lata","pneu"}},
	{k="esgoto",n={"Esgoto","The Sewer"},hp=370,d=17,ouro=45,s=16,nv=13,it={"espinha","bota"}},
	{k="gelo",n={"Banheiro Congelado","Frozen Bathroom"},hp=1500,d=21,ouro=240,s=64,nv=20,it={"picole","patogelo"}},
	{k="lava",n={"Banheiro de Lava","Lava Bathroom"},hp=6200,d=25,ouro=1300,s=260,nv=27,it={"pimenta","pedralava"}},
	{k="espaco",n={"Banheiro Espacial","Space Bathroom"},hp=26000,d=29,ouro=7000,s=1050,nv=34,it={"meteoro","ovoalien"}},
	{k="rei",n={"Trono Real","The Royal Throne"},hp=110000,d=33,ouro=38000,s=4200,nv=41,it={"coroa","papelouro"}},
}
M.IT={papel={"Papel Higiênico","Toilet Paper"},dentadura={"Dentadura","Dentures"},lata={"Lata de Óleo","Oil Can"},pneu={"Pneu Velho","Old Tire"},espinha={"Espinha de Peixe","Fish Bone"},bota={"Bota Furada","Holey Boot"},picole={"Picolé Triste","Sad Popsicle"},patogelo={"Patinho Congelado","Frozen Ducky"},pimenta={"Pimenta Brava","Angry Pepper"},pedralava={"Pedra de Lava","Lava Rock"},meteoro={"Meteorito","Meteorite"},ovoalien={"Ovo Alien","Alien Egg"},coroa={"Coroa Perdida","Lost Crown"},papelouro={"Papel de Ouro","Golden Paper"}}
M.ITS={};for i,s in M.SALAS do for j,k in s.it do M.ITS[k]={sala=i,m=j==1 and 1 or 1.5} end end
M.L=168;M.W=112;M.CASA=136;M.VAGAS=8;M.OFF=8*3600;M.CHEFE=70 -- medidas do mapa e tempos
function M.zs(i,y) return -(i-1)*M.L-8-y end -- profundidade dentro da sala i
function M.alt(x,z) local y=-z-6*M.L-8;if y<112 then return 0 end;for k=2,0,-1 do if math.abs(x)<26-k*3 and math.abs(y-136-k*2.2)<20-k*2.5 then return k+1 end end;return 0 end -- degraus do trono
-- vagas da estante: duas fileiras no lote (s = lado, x para dentro)
function M.vaga(l,v) local s=l%2==1 and -1 or 1;local z=20+math.floor((l-1)/2)*31;local c=math.floor((v-1)/2);return s*(22+c*6.4),z+(v%2==1 and -9.6 or 9.6) end
local function roda(L,u) local t=0;for _,x in L do t+=x.p end;u*=t;for i,x in L do u-=x.p;if u<=0 then return i end end;return #L end
M.roda=roda
function M.item(sala,rn,chefe) local S=M.SALAS[sala];local k=S.it[rn()<.62 and 1 or 2];local t,r=roda(M.TAM,rn()),roda(M.ITR,rn());if chefe then t=math.max(3,t);r=math.max(3,r) end;return {k=k,t=t,r=r} end
function M.valor(i) local q=M.ITS[i.k];return M.SALAS[q.sala].s*q.m*M.TAM[i.t].m*M.ITR[i.r].m end
function M.sorte(L,s) local q=0;for _,i in L do q+=M.valor(i) end;return math.max(1,q)*(1+.20*(s.so or 0)) end
function M.chances(q) local L,t={},0;for i,p in M.PESO do local w=p*q^((i-1)*M.EXPO);L[i]=w;t+=w end;for i in L do L[i]/=t end;return L end
function M.bicho(q,rn) local C=M.chances(q);local u=rn();local r=#C;for i,c in C do u-=c;if u<=0 then r=i;break end end;local O={};for _,b in M.BICHOS do if b.r==r then table.insert(O,b.k) end end;return {k=O[math.min(#O,1+math.floor(rn()*#O))],t=roda(M.TAM,rn()),m=roda(M.MUT,rn())} end
function M.renda(b) return M.B[b.k].g*M.TAM[b.t].m*M.MUT[b.m].m end
function M.total(s) local r=0;for _,b in s.B do r+=M.renda(b) end;return r end
function M.novo() return {g=0,fo=0,mo=0,ve=0,so=0,es=0,B={},D={},sala=0,n=0,int=false,Q={},di=0,sq=0} end
M.UP={fo={max=60,p=function(n) return math.floor(14*1.62^n) end},mo={max=7,p=function(n) return math.floor(60*5.2^n) end},ve={max=10,p=function(n) return math.floor(45*3.6^n) end},so={max=30,p=function(n) return math.floor(90*2.5^n) end},es={max=4,p=function(n) return math.floor(150*14^n) end}}
function M.preco(q,s) local u=M.UP[q];if not u or s[q]>=u.max then return nil end;return u.p(s[q]) end
function M.compra(s,q) local p=M.preco(q,s);if not p or s.g<p then return false end;s.g-=p;s[q]+=1;return true end
function M.forca(n) return 9*1.225^n end;function M.cabe(s) return 3+s.mo end;function M.veloc(s) return 21+2*s.ve end;function M.lugares(s) return 4+s.es end
function M.preco_v(b) return math.max(5,math.floor(M.renda(b)*60))+math.floor(b.a or 0) end -- venda: 1 minuto de renda + o que estava guardado
-- missões: derrotar, chefe, descarga, item raro, bicho raro
M.QS={{k="bate",a={12,20,30}},{k="desc",a={3,5,8}},{k="chefe",a={1,1,2}},{k="item",a={2,3,4}},{k="feio",a={1,2,3}}}
function M.missao(s,rn) local tem={};for _,q in s.Q do tem[q.k]=true end;local L={};for i,q in M.QS do if not tem[q.k] and not (q.k=="chefe" and s.fo<4) then table.insert(L,q) end end;local q=L[math.min(#L,1+math.floor(rn()*#L))];local d=math.min(3,1+math.floor(rn()*3));local base=M.SALAS[math.clamp(s.sala,1,7)].ouro*22+M.total(s)*75;return {k=q.k,n=0,a=q.a[d],p=math.floor(base*(.8+.4*d)*(q.k=="chefe" and 1.6 or 1))+20} end
function M.faz(s,k,x) for _,q in s.Q do if q.k==k and q.n<q.a then q.n=math.min(q.a,q.n+(x or 1)) end end end
function M.diario(s,dia) return dia>s.di and (dia==s.di+1 and s.sq%7+1 or 1) or nil end -- qual dia da sequência pode pegar agora
function M.premio(s,d) return math.floor((120+M.total(s)*240)*d) end
-- guarda o bicho: se não cabe, o mais fraco é vendido (1 minuto de renda)
function M.guarda(s,b) s.D[b.k]=(s.D[b.k] or 0)+1;s.n+=1;table.insert(s.B,b);table.sort(s.B,function(x,y) return M.renda(x)>M.renda(y) end);if #s.B>M.lugares(s) then local f=table.remove(s.B);local g=M.preco_v(f);s.g+=g;return f,g end;return nil,0 end
function M.offline(s,seg) if type(seg)~="number" or seg~=seg or seg<60 then return 0 end;return math.floor(M.total(s)*math.min(seg,M.OFF)*.5) end
function M.limpa(d) local s=M.novo();if type(d)~="table" then return s end;local function n(x,b) return type(x)=="number" and x==x and math.clamp(math.floor(x),0,b) or 0 end;s.g=n(d.g,1e15);for q,u in M.UP do s[q]=n(d[q],u.max) end;s.sala=n(d.sala,7);s.int=d.int==true;s.di=n(d.di,1e6);s.sq=n(d.sq,7);if type(d.Q)=="table" then for _,q in d.Q do local ok=false;if type(q)=="table" then for _,x in M.QS do ok=ok or x.k==q.k end end;if ok and #s.Q<3 then local a=math.max(1,n(q.a,50));table.insert(s.Q,{k=q.k,n=math.min(a,n(q.n,50)),a=a,p=n(q.p,1e14)}) end end end
	if type(d.D)=="table" then for _,b in M.BICHOS do local q=n(d.D[b.k],1e6);if q>0 then s.D[b.k]=q;s.n+=q end end end
	if type(d.B)=="table" then for _,b in d.B do if type(b)=="table" and M.B[b.k] and M.TAM[b.t] and M.MUT[b.m] and #s.B<M.lugares(s) then table.insert(s.B,{k=b.k,t=b.t,m=b.m,a=n(b.a,1e15)}) end end end;return s end
function M.curto(n) local L={"","K","M","B","T"};local i=1;while n>=1000 and i<5 do n/=1000;i+=1 end;if i==1 then return tostring(math.floor(n)) end;return string.format(n<10 and "%.2f" or n<100 and "%.1f" or "%.0f",n)..L[i] end
return M
