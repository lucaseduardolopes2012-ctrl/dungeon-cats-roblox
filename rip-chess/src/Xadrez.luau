--!nonstrict
-- regras completas do xadrez e o robo. casas 1..64: 1=a1, 8=h1, 64=h8. branca = maiuscula
local X={}
export type Jogo={t:{string},v:string,r:string,e:number,m:number,h:{string}}
local function cr(s:number) return (s-1)%8,(s-1)//8 end
local function dono(p:string) if p=="" then return "" end;return string.upper(p)==p and "w" or "b" end
X.dono=dono
function X.novo():Jogo
	local t=table.create(64,"");local f="RNBQKBNR";for i=1,8 do t[i]=string.sub(f,i,i);t[8+i]="P";t[48+i]="p";t[56+i]=string.lower(string.sub(f,i,i)) end
	return {t=t,v="w",r="KQkq",e=0,m=0,h={}}
end
function X.fen(s:string):Jogo
	local a=string.split(s," ");local t=table.create(64,"");local l=7;local c=0
	for ch in string.gmatch(a[1],".") do if ch=="/" then l-=1;c=0 elseif tonumber(ch) then c+=tonumber(ch)::number else t[l*8+c+1]=ch;c+=1 end end
	local e=0;if a[4] and a[4]~="-" then e=(string.byte(a[4],1)-97)+(tonumber(string.sub(a[4],2,2))::number-1)*8+1 end
	return {t=t,v=a[2],r=a[3]=="-" and "" or a[3],e=e,m=tonumber(a[5] or "0")::number,h={}}
end
local DN={{1,2},{2,1},{2,-1},{1,-2},{-1,-2},{-2,-1},{-2,1},{-1,2}};local DB={{1,1},{1,-1},{-1,1},{-1,-1}};local DR={{1,0},{-1,0},{0,1},{0,-1}};local DQ={{1,1},{1,-1},{-1,1},{-1,-1},{1,0},{-1,0},{0,1},{0,-1}}
local function atacada(t:{string},s:number,por:string):boolean
	local c,l=cr(s);local function em(a:number,b:number):string if a<0 or a>7 or b<0 or b>7 then return "" end;return t[b*8+a+1] end
	local w=por=="w";local dp=w and -1 or 1;local P=w and "P" or "p";if em(c-1,l+dp)==P or em(c+1,l+dp)==P then return true end
	local N=w and "N" or "n";for _,d in DN do if em(c+d[1],l+d[2])==N then return true end end
	local K=w and "K" or "k";for _,d in DQ do if em(c+d[1],l+d[2])==K then return true end end
	local B,R,Q=w and "B" or "b",w and "R" or "r",w and "Q" or "q"
	for i,d in DQ do local a,b=c+d[1],l+d[2];while a>=0 and a<8 and b>=0 and b<8 do local p=t[b*8+a+1];if p~="" then if p==Q or p==(i<=4 and B or R) then return true end;break end;a+=d[1];b+=d[2] end end
	return false
end
X.atacada=atacada
export type Lance={de:number,pa:number,x:string,pr:string,es:string}
local function pseudo(j:Jogo,so:boolean?):{Lance}
	local L:{Lance}={};local t=j.t;local w=j.v=="w";local eu=j.v
	local function poe(a:number,b:number,x:string,pr:string,es:string) L[#L+1]={de=a,pa=b,x=x,pr=pr,es=es} end
	for s=1,64 do local p=t[s];if p=="" or dono(p)~=eu then continue end;local c,l=cr(s);local k=string.lower(p)
		if k=="p" then local d=w and 1 or -1;local fim=w and 7 or 0
			if not so or l+d==fim then local f=s+8*d;if t[f]=="" then poe(s,f,"",l+d==fim and "q" or "","");if l==(w and 1 or 6) and t[f+8*d]=="" then poe(s,f+8*d,"","","2") end end end
			for _,x in {-1,1} do local a=c+x;if a>=0 and a<8 then local f=(l+d)*8+a+1;local q=t[f];if q~="" and dono(q)~=eu then poe(s,f,q,l+d==fim and "q" or "","") elseif f==j.e and j.e>0 then poe(s,f,w and "p" or "P","","e") end end end
		elseif k=="n" or k=="k" then for _,d in (k=="n" and DN or DQ) do local a,b=c+d[1],l+d[2];if a>=0 and a<8 and b>=0 and b<8 then local f=b*8+a+1;local q=t[f];if q=="" then if not so then poe(s,f,"","","") end elseif dono(q)~=eu then poe(s,f,q,"","") end end end
			if k=="k" and not so then local b=w and 0 or 56;local ini=w and "b" or "w";local K,Q=w and "K" or "k",w and "Q" or "q"
				if s==b+5 and not atacada(t,s,ini) then
					if string.find(j.r,K,1,true) and t[b+6]=="" and t[b+7]=="" and not atacada(t,b+6,ini) then poe(s,b+7,"","","k") end
					if string.find(j.r,Q,1,true) and t[b+4]=="" and t[b+3]=="" and t[b+2]=="" and not atacada(t,b+4,ini) then poe(s,b+3,"","","q") end
				end end
		else for _,d in (k=="b" and DB or k=="r" and DR or DQ) do local a,b=c+d[1],l+d[2];while a>=0 and a<8 and b>=0 and b<8 do local f=b*8+a+1;local q=t[f];if q=="" then if not so then poe(s,f,"","","") end else if dono(q)~=eu then poe(s,f,q,"","") end;break end;a+=d[1];b+=d[2] end end end
	end;return L
end
X.pseudo=pseudo
local TIRA:{[number]:string}={[1]="Q",[8]="K",[5]="KQ",[57]="q",[64]="k",[61]="kq"}
function X.aplica(j:Jogo,m:Lance):Jogo
	local t=table.clone(j.t);local p=t[m.de];t[m.de]="";t[m.pa]=m.pr~="" and (j.v=="w" and string.upper(m.pr) or m.pr) or p
	if m.es=="e" then t[m.pa+(j.v=="w" and -8 or 8)]="" elseif m.es=="k" then t[m.pa-1]=t[m.pa+1];t[m.pa+1]="" elseif m.es=="q" then t[m.pa+1]=t[m.pa-2];t[m.pa-2]="" end
	local r=j.r;if r~="" then for _,s in {m.de,m.pa} do local q=TIRA[s];if q then r=string.gsub(r,"["..q.."]","") end end end
	return {t=t,v=j.v=="w" and "b" or "w",r=r,e=m.es=="2" and (m.de+m.pa)//2 or 0,m=(m.x~="" or string.lower(p)=="p") and 0 or j.m+1,h=j.h}
end
local function rei(t:{string},c:string):number return table.find(t,c=="w" and "K" or "k") or 0 end
function X.xeque(j:Jogo,c:string?):boolean local q=c or j.v;local s=rei(j.t,q);return s>0 and atacada(j.t,s,q=="w" and "b" or "w") end
function X.lances(j:Jogo):{Lance} local R:{Lance}={};for _,m in pseudo(j) do local n=X.aplica(j,m);if not X.xeque(n,j.v) then R[#R+1]=m end end;return R end
function X.chave(j:Jogo):string local s="";for i=1,64 do local p=j.t[i];s..=p=="" and "." or p end;return s..j.v..j.r..j.e end
-- joga de verdade (guarda a historia pra repeticao)
function X.joga(j:Jogo,m:Lance):Jogo local n=X.aplica(j,m);n.h=table.clone(j.h);table.insert(n.h,X.chave(n));return n end
function X.fim(j:Jogo):string? -- "mate", "afogado", "empate" ou nil
	if #X.lances(j)==0 then return X.xeque(j) and "mate" or "afogado" end
	if j.m>=100 then return "empate" end;local n=0;local c=j.h[#j.h];if c then for _,q in j.h do if q==c then n+=1 end end;if n>=3 then return "empate" end end
	local f=0;for _,p in j.t do local k=string.lower(p);if k=="p" or k=="r" or k=="q" then return nil elseif k=="n" or k=="b" then f+=1 end end;if f<=1 then return "empate" end;return nil
end
-- robo
local VAL={p=100,n=320,b=330,r=500,q=900,k=0}
local function valor(t:{string}):number
	local s=0;for i=1,64 do local p=t[i];if p=="" then continue end;local k=string.lower(p);local w=p~=k;local c,l=cr(i);local y=w and l or 7-l;local ce=3.5-math.max(math.abs(c-3.5),math.abs(l-3.5));local v=(VAL::any)[k]
		if k=="p" then v+=y*y*1.6+((c==3 or c==4) and y>=2 and 18 or 0) elseif k=="k" then v+=-ce*12+(y==0 and 14 or 0) elseif k=="q" then v+=ce*3 else v+=ce*11-(y==0 and 12 or 0) end;s+=w and v or -v end;return s
end
X.valor=valor
local nos=0
local function ordena(L:{Lance},t:{string}) table.sort(L,function(a,b) local x=a.x~="" and (VAL::any)[string.lower(a.x)]*10-(VAL::any)[string.lower(t[a.de])] or (a.pr~="" and 800 or -1000);local y=b.x~="" and (VAL::any)[string.lower(b.x)]*10-(VAL::any)[string.lower(t[b.de])] or (b.pr~="" and 800 or -1000);if x==y then return a.de*64+a.pa<b.de*64+b.pa end;return x>y end) end
local function quieta(j:Jogo,a:number,b:number,d:number,pausa:()->()):number
	nos+=1;if nos%200==0 then pausa() end;local v=valor(j.t)*(j.v=="w" and 1 or -1);if v>=b or d==0 then return v end;if v>a then a=v end
	local L=pseudo(j,true);ordena(L,j.t);for _,m in L do if string.lower(m.x)=="k" then return 50000 end;local s=-quieta(X.aplica(j,m),-b,-a,d-1,pausa);if s>=b then return s end;if s>a then a=s end end;return a
end
local function busca(j:Jogo,d:number,a:number,b:number,pausa:()->()):number
	if d<=0 then return quieta(j,a,b,4,pausa) end;nos+=1;if nos%200==0 then pausa() end
	local L=pseudo(j);ordena(L,j.t);local tem=false;for _,m in L do if string.lower(m.x)=="k" then return 50000+d end;local n=X.aplica(j,m);local s=-busca(n,d-1,-b,-a,pausa);if s<-40000 then continue end;tem=true;if s>=b then return s end;if s>a then a=s end end
	if not tem then return X.xeque(j) and -30000-d or 0 end;return a
end
-- nivel 1..3
function X.robo(j:Jogo,nivel:number,rng:any,pausa:(()->())?):Lance?
	local L=X.lances(j);if #L==0 then return nil end;local ps=pausa or function() end;if nivel<=1 and rng:NextNumber()<.28 then return L[rng:NextInteger(1,#L)] end
	ordena(L,j.t);local R:{any}={};local al=-1e9;local folga=nivel==1 and 130 or nivel==2 and 28 or 6;local d=nivel==1 and 0 or nivel==2 and 1 or 2
	for _,m in L do local n=X.aplica(j,m);local s=-busca(n,d,-1e9,-(al-folga),ps);if #j.h>0 then for _,q in j.h do if q==X.chave(n) then s-=40;break end end end;if s>al then al=s end;R[#R+1]={m=m,s=s} end
	local B={};for _,r in R do if r.s>=al-folga then B[#B+1]=r.m end end;return B[rng:NextInteger(1,#B)]
end
return X
