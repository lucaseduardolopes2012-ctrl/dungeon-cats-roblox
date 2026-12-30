-- monta um boneco com as peças ancoradas e põe todas no lugar de uma vez, seguindo as juntas
local M={};local S=4;local W=workspace
local function v3(t) return Vector3.new(t[1],t[3],-t[2])*S end -- do Blender para o jogo
function M.novo(pasta,mapa,PAI,raiz,ordem,nome)
	local m=Instance.new("Model");m.Name=nome;local B={modelo=m,P={},CF={},cur={},luz={},juntas={}};local pv={}
	for k,v in mapa.juntas do pv[k]=v3(v) end
	for k,q in mapa.partes do local o=pasta:FindFirstChild(k);if o then local p=o:Clone();p.Parent=m;p.CastShadow=not string.find(k,"_luz");table.insert(B.P,p);table.insert(B.juntas,{q.de,CFrame.new(v3(q.c)-pv[q.de])});table.insert(B.CF,p.CFrame);if string.sub(k,-4)=="_luz" then B.luz[k]=p end;B[k]=p end end
	for _,n in ordem do B.cur[n]={0,0,0} end;B.cur.raiz={0,0,0,0,0,0};B.C={};B.pv=pv;m.Parent=W
	local cur=B.cur;local C=B.C
	-- J: pose alvo; k: rapidez; base: onde está no mundo
	function B.poe(base,J,dt,k,lento)
		for n,a in J do local c=cur[n];local f=1-math.exp(-dt*((lento and lento[n]) or k));for i=1,#a do local d=a[i]-c[i];if (n~="raiz" and true or i>3) and math.abs(d)>math.pi*1.2 then c[i]+=d>0 and 2*math.pi or -2*math.pi;d=a[i]-c[i] end;c[i]+=d*f end end
		local r=cur.raiz;for _,n in ordem do local q=cur[n];local g=CFrame.fromEulerAnglesYXZ(q[1],q[2],q[3])
			if n==raiz then C[n]=base*CFrame.new(pv[n]+Vector3.new(r[1],r[2],r[3])*S)*CFrame.fromEulerAnglesYXZ(r[4],r[5],r[6])*g else local pa=PAI[n];C[n]=C[pa]*CFrame.new(pv[n]-pv[pa])*g end end
		for i,j in B.juntas do B.CF[i]=C[j[1]]*j[2] end;W:BulkMoveTo(B.P,B.CF,Enum.BulkMoveMode.FireCFrameChanged)
	end
	return B
end
return M
