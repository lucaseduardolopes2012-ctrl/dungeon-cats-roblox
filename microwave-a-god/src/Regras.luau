--!nonstrict
-- regras: monstros, deuses, sorte do forno, dinheiro guardado e offline. Só contas.
local M={}
M.MON={harpia={hp=30,v=1,dano=7,vel=17,alc=6,grana=3,av=.55},estatua={hp=75,v=2.2,dano=13,vel=10,alc=7.5,grana=8,av=.8},minotauro={hp=170,v=6,dano=22,vel=14,alc=9,grana=25,av=.9}}
M.ORD={"hermes","hefesto","artemis","medusa","poseidon","hades","zeus"}
M.DEUS={ -- peso na sorte, renda por segundo, força do poder
	hermes={p=50,r=2,f=2.5,n={"Hermes","Hermes"},ra={"COMUM","COMMON"},cor={255,214,90}},hefesto={p=27,r=6,f=3.2,n={"Hefesto","Hephaestus"},ra={"COMUM","COMMON"},cor={255,120,50}},
	artemis={p=13,r=18,f=4,n={"Ártemis","Artemis"},ra={"RARO","RARE"},cor={120,230,140}},medusa={p=6.5,r=60,f=5.5,n={"Medusa","Medusa"},ra={"ÉPICO","EPIC"},cor={80,220,120}},
	poseidon={p=2.7,r=220,f=8,n={"Poseidon","Poseidon"},ra={"LENDÁRIO","LEGENDARY"},cor={60,150,255}},hades={p=.7,r=900,f=12,n={"Hades","Hades"},ra={"MÍTICO","MYTHIC"},cor={170,80,255}},zeus={p=.1,r=5000,f=20,n={"Zeus","Zeus"},ra={"DIVINO","DIVINE"},cor={255,250,170}},
}
M.LIMITE=18;M.VAGAS=6;M.OFFLINE=8*3600;M.PARTE=.5;M.VIRA=40;M.RECARGA=60
function M.sorte(v,t,s) return math.max(1,v)*(1+math.min(t,M.LIMITE)/5)*(1+.10*((s and s.forno) or 0)) end
-- quanto mais sorte, mais os pesos dos raros crescem. Devolve as chances (somam 1)
function M.chances(q) local L,t={},0;for i,k in M.ORD do local w=M.DEUS[k].p*q^((i-1)*.20);L[k]=w;t=t+w end;for k in L do L[k]=L[k]/t end;return L end
function M.sorteia(q,u) local L=M.chances(q);for _,k in M.ORD do u=u-L[k];if u<=0 then return k end end;return "zeus" end
function M.novo() return {g=0,forca=0,forno=0,pe=0,D={},n=0} end
function M.preco(q,s) if q=="forca" then return math.floor(25*1.75^s.forca) elseif q=="forno" then return s.forno<30 and math.floor(60*2.1^s.forno) or nil elseif q=="pe" then return s.pe<8 and math.floor(40*2^s.pe) or nil end end
function M.compra(s,q) local p=M.preco(q,s);if not p or s.g<p then return false end;s.g=s.g-p;s[q]=s[q]+1;return true end
function M.dano(s) return 10*1.28^s.forca end
function M.ganha(s,k) s.D[k]=(s.D[k] or 0)+1;s.n=s.n+1;return s.D[k]==1 end
function M.templo(s) local L={};for i=#M.ORD,1,-1 do local k=M.ORD[i];for _=1,math.min(s.D[k] or 0,M.VAGAS) do if #L<M.VAGAS then table.insert(L,k) end end end;return L end
function M.renda(s) local r=0;for _,k in M.templo(s) do r=r+M.DEUS[k].r end;return r end
function M.offline(s,seg) if type(seg)~="number" or seg~=seg or seg<60 then return 0 end;return math.floor(M.renda(s)*math.min(seg,M.OFFLINE)*M.PARTE) end
function M.melhor(s) return M.templo(s)[1] end
function M.limpa(d) local s=M.novo();if type(d)~="table" then return s end;local function n(x,b) return type(x)=="number" and x==x and math.clamp(math.floor(x),0,b) or 0 end;s.g=n(d.g,1e15);s.forca=n(d.forca,200);s.forno=n(d.forno,30);s.pe=n(d.pe,8);if type(d.D)=="table" then for _,k in M.ORD do local q=n(d.D[k],1e6);if q>0 then s.D[k]=q;s.n=s.n+q end end end;return s end
function M.curto(n) local L={"","K","M","B","T"};local i=1;while n>=1000 and i<5 do n=n/1000;i=i+1 end;if i==1 then return tostring(math.floor(n)) end;return string.format(n<10 and "%.2f" or n<100 and "%.1f" or "%.0f",n)..L[i] end
return M
