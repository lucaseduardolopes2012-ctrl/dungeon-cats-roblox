local R={}
R.E=.28;R.ALT=3 -- escala do tabuleiro e altura do tampo
R.MESAS={{x=-20,z=9},{x=20,z=9},{x=-20,z=-10},{x=20,z=-10},{x=-8,z=-27},{x=8,z=-27}};R.CAD=7.1;R.TEMPO=75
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
 {n={"Carne","Flesh"},p=0,c={"#ee0420","#ff2a3c","#b00016"}},
 {n={"Morango","Strawberry"},p=150,c={"#ff4f7b","#ff9db8","#ffd6e2"}},
 {n={"Slime","Slime"},p=300,c={"#8cff3a","#d0ff8a","#46d61c"},m="Neon"},
 {n={"Chocolate","Chocolate"},p=500,c={"#6b3a1c","#a8683a","#f4e0c4"}},
 {n={"Arco-íris","Rainbow"},p=900,c={"#ff4f5e","#ffb52e","#fff04a","#5ee04a","#4ab6ff","#b46bff"}},
 {n={"Lava","Lava"},p=1400,c={"#ff7a1a","#ffd23a","#ff3b1a"},m="Neon"},
 {n={"Gelatina","Jelly"},p=150,c={"#7fe9ff","#c8f7ff","#39c6ff"}},
 {n={"Galáxia","Galaxy"},p=2200,c={"#5a2bff","#ff4ad8","#2bd4ff","#ffffff"},m="Neon"},
}
-- golpes: animacao especial que qualquer peca sua usa pra matar. so muda o visual
R.ATQ={
 {k="",n={"Da peça","Classic"},p=0,ic="ic_cena"},
 {k="motosserra",n={"Motosserra","Chainsaw"},p=400,ic="golpe_motosserra"},
 {k="maos",n={"Mãos de Gigante","Giant Hands"},p=700,ic="golpe_maos"},
 {k="laser",n={"Laser do Céu","Sky Laser"},p=1100,ic="golpe_laser"},
 {k="facas",n={"Tornado de Facas","Knife Tornado"},p=1600,ic="golpe_facas"},
 {k="tubarao",n={"Tubarão","Shark Attack"},p=2400,ic="golpe_tubarao"},
 {k="buraco",n={"Buraco Negro","Black Hole"},p=3800,ic="golpe_buraco"},
}
-- pacotes de moedas, so por Robux. b = quanto vem a mais por Robux, comparado com o primeiro
R.PAC={{k="m1",g=500,ic="ic_moedas1"},{k="m2",g=1300,ic="ic_moedas2",b=28},{k="m3",g=3000,ic="ic_moedas3",b=47},{k="m4",g=8000,ic="ic_moedas4",b=74}}
function R.paleta(i) local q=R.COR[i] or R.COR[1];local o={};for _,k in {"a","b","c","o","g"} do o[k]=Color3.fromHex(q[k]) end;o.j=Color3.fromHex("#ee0420");return o end
function R.novo() return {g=0,v=0,n=0,C={[1]=true,[2]=true},R={[1]=true},A={[1]=true},c=1,r=1,a=1,curta=false,tut=false,sq=0,pd={d=0,n=0},mi={d=0,c=0,j=0,v=0,ok={}},xp=0,tp={d=0,n=0,t=0}} end
R.ESPERA=7 -- segundos esperando gente antes de entrar um robo
R.LOJA={x=20.5,z=27,a=2.45}
-- liga: sobe so jogando, nunca desce. x = pontos, g = premio ao subir
R.LIGA={{n={"Peão","Pawn"},x=0,g=0,c="#9fb0d8"},{n={"Cavalo","Knight"},x=150,g=100,c="#25cf45"},{n={"Bispo","Bishop"},x=500,g=200,c="#18aef5"},{n={"Torre","Rook"},x=1200,g=350,c="#9b4dff"},{n={"Dama","Queen"},x=3000,g=600,c="#ff4fb0"},{n={"Rei","King"},x=7000,g=1000,c="#ffb41e"},{n={"Lenda","Legend"},x=15000,g=2000,c="#ff3b52"}}
function R.liga(x) local i=1;for k,q in R.LIGA do if x>=q.x then i=k end end;return i end
-- presente por tempo no dia: minutos e moedas
R.TEMPOS={{m=3,g=30},{m=8,g=60},{m=15,g=100},{m=25,g=150}}
-- cortes em jogadas seguidas
R.COMBO={[2]={"CORTE DUPLO!","DOUBLE RIP!"},[3]={"CORTE TRIPLO!","TRIPLE RIP!"},[4]={"MASSACRE!","RAMPAGE!"},[5]={"IMPARÁVEL!","UNSTOPPABLE!"}}
-- missoes do dia: corta pecas, joga, ganha
R.MISSOES={{k="c",n=5,g=60,t={"Corte 5 peças","Cut 5 pieces"}},{k="j",n=3,g=80,t={"Jogue 3 partidas","Play 3 matches"}},{k="v",n=1,g=100,t={"Ganhe 1 partida","Win 1 match"}}}
-- premio de entrar no dia. faltar um dia nao zera: continua de onde parou
R.DIARIO={40,60,80,100,130,160,300}
function R.dia() return (os.time()-10800)//86400 end
-- todo dia um golpe fica liberado de graca pra todo mundo experimentar
function R.gratis() return 2+R.dia()%(#R.ATQ-1) end
function R.pode(s,i) return s.A[i]==true or i==R.gratis() end
R.AULAGOLPE={"motosserra",nil,"maos"}
-- aula: cavalo corta a rainha, peao preto anda, torre da mate no fundo. casas: a1=1, h8=64
R.AULA={{22,37},{50,42},{1,57}};R.PREMIO=100
function R.aula() local t=table.create(64,"");for s,l in {[1]="R",[7]="K",[22]="N",[14]="P",[15]="P",[16]="P",[63]="k",[54]="p",[55]="p",[56]="p",[50]="p",[37]="q"} do t[s]=l end;return {t=t,v="w",r="",e=0,m=0,h={}} end
return R
