local R={}
R.E=.28;R.ALT=3 -- escala do tabuleiro e altura do tampo
R.MESAS={{x=-27,z=14},{x=27,z=14},{x=-27,z=-20},{x=27,z=-20},{x=-20,z=44},{x=20,z=44}};R.CAD=7.1;R.TEMPO=75
R.VAL={p=5,n=12,b=12,r=20,q=40,k=0};R.GANHA={[1]=40,[2]=90,[3]=180,pvp=200};R.EMPATE=25
R.NIVEL={{"Fácil","Easy"},{"Médio","Medium"},{"Difícil","Hard"}}
-- a corpo, b base, c detalhe, o enfeite, g pedra
R.COR={
 {n={"Laranja","Orange"},p=0,a="#ff6d10",b="#d94308",c="#ffe3b8",o="#ffb52e",g="#ffcf3a"},
 {n={"Azul","Blue"},p=0,a="#1f6bff",b="#1238c8",c="#dbe7ff",o="#a9c0f5",g="#3fd0ff"},
 {n={"Uva","Grape"},p=250,a="#8a3dff",b="#5a1cc2",c="#f0ddff",o="#ffb52e",g="#ff6bf0"},
 {n={"Limão","Lime"},p=250,a="#5ed12a",b="#2f8f18",c="#f2ffd0",o="#ffd84a",g="#c8ff3a"},
 {n={"Chiclete","Bubblegum"},p=400,a="#ff5fa8",b="#d42c7c",c="#fff0f7",o="#ffd0e6",g="#7af0ff"},
 {n={"Gelo","Ice"},p=700,a="#8fe3ff",b="#3aa6dc",c="#ffffff",o="#dff6ff",g="#4a7bff"},
 {n={"Sombra","Shadow"},p=1200,a="#2b2438",b="#15101f",c="#6a5a86",o="#ff3b5c",g="#ff3b5c"},
 {n={"Ouro","Gold"},p=3000,a="#ffc21f",b="#d98a00",c="#fff6d0",o="#ffffff",g="#ff3b3b"},
}
-- o que sai de dentro das pecas que VOCE corta
R.REC={
 {n={"Carne","Flesh"},p=0,c={"#c40d26","#e8243c","#8f0717"}},
 {n={"Morango","Strawberry"},p=150,c={"#ff4f7b","#ff9db8","#ffd6e2"}},
 {n={"Slime","Slime"},p=300,c={"#8cff3a","#d0ff8a","#46d61c"},m="Neon"},
 {n={"Chocolate","Chocolate"},p=500,c={"#6b3a1c","#a8683a","#f4e0c4"}},
 {n={"Arco-íris","Rainbow"},p=900,c={"#ff4f5e","#ffb52e","#fff04a","#5ee04a","#4ab6ff","#b46bff"}},
 {n={"Lava","Lava"},p=1400,c={"#ff7a1a","#ffd23a","#ff3b1a"},m="Neon"},
 {n={"Gelatina","Jelly"},p=150,c={"#7fe9ff","#c8f7ff","#39c6ff"}},
 {n={"Galáxia","Galaxy"},p=2200,c={"#5a2bff","#ff4ad8","#2bd4ff","#ffffff"},m="Neon"},
}
function R.paleta(i) local q=R.COR[i] or R.COR[1];local o={};for _,k in {"a","b","c","o","g"} do o[k]=Color3.fromHex(q[k]) end;o.j=Color3.fromHex("#c40d26");return o end
function R.novo() return {g=0,v=0,n=0,C={[1]=true,[2]=true},R={[1]=true},c=1,r=1,curta=false,tut=false} end
return R
