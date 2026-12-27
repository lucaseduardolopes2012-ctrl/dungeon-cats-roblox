-- GERADO por ferr/dados.py a partir do codigo do jogo. Nao editar.
local Vector3={new=function(x,y,z) return {x,y,z} end}
local M={}
M.GATOS={
 caramelo={n="Caramelo",el="Fogo",c="#ff8a3a",at="espada",dmg=13,cad=0.40,alc=1.9,vt=9,vel=4.7,r=0.36,vid=6,d="Cavaleiro valente, lata de atum na cabeça.",an="Espada de peixe",ad_="Golpe largo de perto. O 3º solta uma onda de fogo.",tn="Explosão",td="Explode em volta e põe fogo em todo mundo."},
 mistica={n="Mística",el="Estrelas",c="#8a9aff",at="estrela",dmg=8,cad=0.40,alc=6.5,vt=8,vel=4.6,r=0.34,vid=5,d="Maga siamesa. Jura que previu isso.",an="Estrelas",ad_="Estrelas que perseguem os monstros sozinhas.",tn="Chuva de estrelas",td="Solta 12 estrelas de uma vez."},
 bolota={n="Bolota",el="Gelo",c="#7ae0ff",at="neve",dmg=19,cad=0.78,alc=6,vt=6.4,vel=3.9,r=0.42,vid=8,d="Pesado, fofo e difícil de parar.",an="Bolona de neve",ad_="Lenta e enorme. Atravessa e deixa devagar.",tn="Barrigada gelada",td="Congela a sala inteira por um tempo."},
 faisca={n="Faísca",el="Folhas",c="#5af09a",at="novelo",dmg=5.2,cad=0.19,alc=9,vt=10.5,vel=5.1,r=0.34,vid=5,d="Não para quieta. Os novelos também não.",an="Novelos",ad_="Metralhadora de novelos que quicam na parede.",tn="Novelada",td="Atira 20 novelos para todos os lados."},
 pelado={n="Pelado",el="Raio",c="#ff7ad8",at="raio",dmg=33,cad=0.85,alc=20,vt=1,vel=5.4,r=0.32,vid=4,d="Ninja sem pelo. Rápido e frágil.",an="Raio carregado",ad_="Segure para carregar, solte e fura a sala toda.",tn="Bote relâmpago",td="Dispara para a frente sem levar dano."},
 sombra={n="Sombra",el="Lua",c="#b07aff",at="lua",dmg=10,cad=0.46,alc=4.4,vt=9.5,vel=4.9,r=0.34,vid=5,d="Dizem que dá azar, só que para os monstros.",an="Lua bumerangue",ad_="A lua vai e volta, e acerta nos dois caminhos.",tn="Buraco da lua",td="Puxa todos os monstros e estoura."},
 fraque={n="Fraque",el="Cartas",c="#ff5a6a",at="carta",dmg=6.2,cad=0.40,alc=7,vt=10.5,vel=4.8,r=0.34,vid=5,d="Mágico de festa. Some até com o seu lanche.",an="Leque de cartas",ad_="Joga três cartas de uma vez, e elas atravessam.",tn="Baralho inteiro",td="Espalha 26 cartas girando pela sala.",onde=1},
 pintado={n="Pintado",el="Selva",c="#a8e04a",at="garra",dmg=7.2,cad=0.19,alc=1.75,vt=9,vel=5.5,r=0.33,vid=5,d="Criado em apartamento, mas jura que é onça.",an="Garras rápidas",ad_="Arranhões velozes de perto. Cada um envenena.",tn="Instinto selvagem",td="Pula de monstro em monstro arranhando todos.",onde=2},
 nuvem={n="Nuvem",el="Som",c="#ffa0c8",at="miado",dmg=11,cad=0.52,alc=3.7,vt=8,vel=4.3,r=0.38,vid=7,d="Fofa por fora. Por dentro, cantora de ópera.",an="Megafone",ad_="Miado que empurra os monstros e apaga os tiros.",tn="Miadão",td="Joga todo mundo longe e deixa tonto.",onde=3},
 barao={n="Barão",el="Terra",c="#d8a050",at="martelo",dmg=31,cad=0.80,alc=2.3,vt=8,vel=4,r=0.42,vid=9,d="Grandão de juba. Resolve tudo na martelada.",an="Martelo de lata",ad_="Bate no chão e machuca tudo em volta da pancada.",tn="Terremoto",td="Treme a sala inteira e atordoa.",onde=4},
 brisa={n="Brisa",el="Vento",c="#6ae8e0",at="vento",dmg=10,cad=0.50,alc=6.5,vt=6.2,vel=5.2,r=0.33,vid=5,d="Chega sem barulho e sai antes da conta.",an="Leque de vento",ad_="Redemoinhos que seguem e atravessam os monstros.",tn="Furacão",td="Gira os monstros no ar e solta com tudo.",onde=5},
 cosmo={n="Cosmo",el="Universo",c="#a08aff",at="planeta",dmg=17,cad=0.62,alc=5.2,vt=7.5,vel=4.7,r=0.35,vid=6,d="Dorme no telhado e acorda em outra galáxia.",an="Planetas",ad_="Lança planetas que explodem quando chegam.",tn="Big Bang",td="Chove meteoro em cima de cada monstro.",onde=9}}
M.ORD_GATOS={"caramelo","mistica","bolota","faisca","pelado","sombra","fraque","pintado","nuvem","barao","brisa","cosmo"}
M.SLOT={cab="Cabeça",ros="Rosto",pes="Pescoço",cos="Costas"}
M.ORD_SLOT={"cab","ros","pes","cos"}
M.ROUPA={
 ac_laco={n="Laço de Bolinha",s="cab",p=0,d="Presente de boas-vindas."},ac_palha={n="Chapéu de Palha",s="cab",p=12,d="Para tirar cochilo no sol."},ac_sapo={n="Touca de Sapo",s="cab",p=18,d="Ele coaxa quando ninguém olha."},ac_flor={n="Coroa de Flores",s="cab",p=22,d="Cheira a jardim depois da chuva."},ac_chef={n="Chapéu de Chef",s="cab",p=25,d="Especialidade da casa: atum."},
 ac_natal={n="Gorro de Natal",s="cab",p=25,d="Vale o ano inteiro."},ac_pirata={n="Chapéu de Pirata",s="cab",p=32,d="Nove vidas e um tesouro."},ac_bruxo={n="Chapéu de Bruxo",s="cab",p=36,d="Um pouco grande, muito mágico."},ac_viking={n="Elmo Viking",s="cab",p=42,d="Os chifres não atrapalham as orelhas."},ac_cartola={n="Cartola",s="cab",p=48,d="Tem um rato dentro. Ou tinha."},
 ac_aureola={n="Auréola",s="cab",p=70,d="Ninguém acredita, mas fica bem."},ac_coroa={n="Coroa Real",s="cab",p=120,d="Todo gato já se acha rei mesmo."},
 ac_nariz={n="Nariz de Rena",s="ros",p=10,d="Brilha no escuro."},ac_oculos={n="Óculos Redondos",s="ros",p=20,d="Mais inteligente na hora."},ac_escuros={n="Óculos Escuros",s="ros",p=34,d="Deu bom."},ac_tapaolho={n="Tapa-olho",s="ros",p=28,d="Os dois olhos funcionam. É estilo."},ac_monoculo={n="Monóculo",s="ros",p=45,d="Muito fino, muito distinto."},
 ac_gravata={n="Gravata Borboleta",s="pes",p=0,d="Presente de boas-vindas."},ac_cachecol={n="Cachecol Listrado",s="pes",p=20,d="A vovó que fez."},ac_sino={n="Guizo Dourado",s="pes",p=30,d="Adeus, ataque surpresa."},
 ac_mochila={n="Mochilinha",s="cos",p=26,d="Cabe um sachê e um sonho."},ac_morcego={n="Asas de Morcego",s="cos",p=60,d="Bate sozinha quando ele corre."},ac_anjo={n="Asas de Anjo",s="cos",p=90,d="Não voa, mas pousa bonito."}}
M.ORD_ROUPA={"ac_laco","ac_palha","ac_sapo","ac_flor","ac_chef","ac_natal","ac_pirata","ac_bruxo","ac_viking","ac_cartola","ac_aureola","ac_coroa","ac_nariz","ac_oculos","ac_escuros","ac_tapaolho","ac_monoculo","ac_gravata","ac_cachecol","ac_sino","ac_mochila","ac_morcego","ac_anjo"}
M.MON={
 pepino={n="Pepino",hp=26,r=0.42,e=0.9,a=1,p=1,c="#8ae04a",d="O clássico. Pula até você e dá uma cabeçada."},
 pulga={n="Pulga",hp=14,r=0.34,e=0.8,a=1,p=0.55,c="#ff9a5a",d="Fraquinha, mas nunca vem sozinha."},
 borrifador={n="Borrifador",hp=24,r=0.42,e=0.9,a=1,p=1.2,c="#6ac8ff",d="Varre a sala com um jato d'água. Que horror."},
 balao={n="Balão",hp=26,r=0.38,e=0.9,a=1,p=0.9,c="#ff6a9a",d="Chega perto e estoura. Acerta os outros monstros também."},
 robozinho={n="Robozinho",hp=36,r=0.5,e=0.9,a=1,p=1.4,c="#8ab0ff",d="Ficou na linha dele? Ele vem com tudo."},
 bolapelo={n="Bola de Pelo",hp=32,r=0.48,e=0.85,a=2,p=1.5,c="#b0a0d8",d="Cospe bolas de pelo que espalham no chão."},
 papelao={n="Caixa Faminta",hp=38,r=0.48,e=0.9,a=2,p=1.5,c="#e8b47a",d="Parece uma caixa comum. Não é. E morde."},
 cortador={n="Cortador de Unha",hp=28,r=0.42,e=0.95,a=2,p=1.4,c="#c0d0ff",d="Chega perto e corta duas vezes seguidas."},
 pantufa={n="Pantufa",hp=34,r=0.48,e=0.9,a=2,p=1.7,c="#ff8ac8",d="Tem escudo na frente e um chute forte. Acerte pelas costas."},
 ratocorda={n="Rato de Corda",hp=28,r=0.4,e=0.85,a=2,p=1,c="#d0b0f0",d="Corre em diagonal e bate nas paredes."},
 secador={n="Secador",hp=36,r=0.44,e=0.9,a=3,p=1.8,c="#ff8ad0",d="Sopra você para longe e cospe calor."},
 despertador={n="Despertador",hp=40,r=0.46,e=0.9,a=3,p=1.6,c="#5affe0",d="Toca e solta uma onda de barulho. Passe pela brecha."},
 meia={n="Meia Fantasma",hp=26,r=0.42,e=0.9,a=3,p=1.6,c="#c8d0ff",d="Some, aparece do seu lado e morde."},
 remedio={n="Remédio",hp=24,r=0.4,e=0.85,a=4,p=1.4,c="#8affa0",d="Foge de você e cura os outros. Acabe com ele primeiro."},
 espanador={n="Espanador Bruxo",hp=36,r=0.42,e=0.9,a=4,p=1.7,c="#b08aff",d="Aparece do seu lado rodando, e chama pulgas do nada."},
 limao={n="Limão Azedo",hp=26,r=0.40,e=0.9,a=1,p=1.2,c="#ffe23a",d="Pinga ácido no chão. Quando perde, vira dois limõezinhos."},
 sabonete={n="Sabonete",hp=24,r=0.42,e=0.88,a=1,p=1,c="#ff8ac8",d="Desliza pela sala e deixa bolhas no caminho."},
 cebola={n="Cebola Chorona",hp=30,r=0.42,e=0.88,a=2,p=1.3,c="#d88ae0",d="Joga nuvens de fedor. Não fique parado dentro delas."},
 escova={n="Escova",hp=34,r=0.44,e=0.86,a=2,p=1.4,c="#5aeadc",d="Se você bate, sobem espinhos em volta dela. Bata e saia de perto."},
 pato={n="Pato do Banho",hp=32,r=0.44,e=0.98,a=3,p=1.5,c="#ffd23a",d="Três bicadas seguidas. QUAC!"},
 vassoura={n="Vassoura",hp=44,r=0.42,e=0.86,a=3,p=1.7,c="#ffc04a",d="Corre até você e varre tudo em volta."},
 termometro={n="Termômetro",hp=30,r=0.38,e=0.84,a=4,p=1.6,c="#ff5a5a",d="Marca uma linha e solta febre pela sala toda."},
 guia={n="Guia de Passeio",hp=40,r=0.44,e=0.86,a=4,p=1.6,c="#ff4a6a",d="Laça você de longe e puxa para perto."},
 rojao={n="Rojão",hp=26,r=0.38,e=0.82,a=5,p=1.3,c="#6a9aff",d="Voa até você e estoura. Pega os outros monstros também."},
 espelho={n="Espelho",hp=38,r=0.44,e=0.88,a=5,p=1.9,c="#8ae0ff",d="Quando você ataca, ele devolve um raio de luz."},
 cone={n="Cone da Vergonha",hp=52,r=0.50,e=0.92,a=6,p=2.1,c="#a8e8ff",d="Pula bem alto, cai em cima de você e o chão treme."},
 fita={n="Fita Grudenta",hp=46,r=0.44,e=0.92,a=6,p=1.6,c="#b88aff",d="Rola pela sala e deixa cola no chão. A cola te deixa lento."}}
M.ORD_MON={"pepino","pulga","borrifador","balao","robozinho","bolapelo","papelao","cortador","pantufa","ratocorda","secador","despertador","meia","remedio","espanador","limao","sabonete","cebola","escova","pato","vassoura","termometro","guia","rojao","espelho","cone","fita"}
M.BOSS={
 aspirador={n="Rei Aspirador",c="#ff7a6a",at={"mangueira","engole","escovao","corrida"},d="O inimigo número um. Suga todo mundo."},
 banheira={n="Banheira",c="#6ae0ff",at={"enxurrada","jatao","geiser","tampada"},d="Hora do banho. Corre."},
 caixa={n="Caixa de Transporte",c="#5affe0",at={"bote","maos","tesouros","tampada"},d="Ninguém entra por vontade própria."},
 agulha={n="Doutora Agulha",c="#7affa0",at={"espetadas","costura","injecoes","invoca"},d="Diz que não vai doer nada."},
 cachorro={n="Cachorro do Vizinho",c="#ffb06a",at={"mordidas","rabada","enterra","patada"},d="Late, baba e corre atrás."},
 porta={n="Porta Fechada",c="#d08aff",at={"portadas","corredor","maos","invoca"},d="Todo gato odeia uma porta fechada."},
 trovao={n="Trovão",c="#8ab0ff",at={"raios","varredura","trovoada","teleporte"},d="Assusta até o Sombra."},
 lavadora={n="Lavadora",c="#a0c8ff",at={"centrifuga","roupa_suja","enxurrada","tampada"},d="Engole meias. E gatos distraídos."}}
M.ORD_BOSS={"aspirador","banheira","caixa","agulha","cachorro","porta","trovao","lavadora"}
M.CORPO={pepino=0.71,pulga=0.65,borrifador=0.52,balao=0.74,robozinho=0.88,bolapelo=0.62,papelao=0.90,cortador=0.67,pantufa=0.83,ratocorda=0.85,secador=0.68,despertador=0.59,meia=0.64,remedio=0.62,espanador=0.67,limao=0.95,sabonete=0.81,cebola=0.93,escova=0.61,pato=1.02,vassoura=0.74,termometro=0.74,guia=0.75,rojao=0.71,espelho=0.59,cone=0.98,fita=0.82,aspirador=0.93,banheira=0.80,caixa=0.81,agulha=0.80,cachorro=0.75,porta=0.65,trovao=0.79,lavadora=0.74,morte=0.62}
M.ORD_CORPO={"pepino","pulga","borrifador","balao","robozinho","bolapelo","papelao","cortador","pantufa","ratocorda","secador","despertador","meia","remedio","espanador","limao","sabonete","cebola","escova","pato","vassoura","termometro","guia","rojao","espelho","cone","fita","aspirador","banheira","caixa","agulha","cachorro","porta","trovao","lavadora","morte"}
M.GOLPES={"maos","trovoada","costura","raios","patada","varredura","corrida","pisao"}
M.FEIT={{"",""},{"em Chamas","#ff6a2a"},{"de Gelo","#6ad8ff"},{"de Ouro","#ffcf3a"},{"Venenoso","#8aff3a"},{"das Trevas","#7a3aff"},{"Cor-de-Rosa","#ff7ac8"}}
M.AD={
 unhas={n="Unhas Afiadas",d="+25% de dano"},bigodes={n="Bigodes Longos",d="+22% de alcance e +8% de dano"},mola={n="Mola",d="Seus tiros quicam mais uma vez"},
 fogo={n="Pelo em Chamas",d="Seus golpes põem fogo"},gelo={n="Patas Geladas",d="Seus golpes deixam os monstros lentos"},raio={n="Estática",d="O golpe pula para outro monstro perto"},
 leite={n="Pires de Leite",d="+2 de vida máxima e cura 2"},erva={n="Erva-Gateira",d="Você anda 12% mais rápido"},gemeos={n="Gato Gêmeo",d="+1 tiro por ataque"},
 amigos={n="Amizade",d="Outro gato vem junto e ajuda a atirar"},peixe={n="Cheiro de Peixe",d="Monstros largam mais peixes"},truque={n="Varinha",d="O truque carrega mais rápido"},
 bolha={n="Bolha de Sabão",d="Segura 1 dano por sala"},gigante={n="Gatão",d="Tiros maiores e +15% de dano"},alvo={n="Pontinho de Laser",d="Seus tiros perseguem os monstros"},miau={n="Miau Sônico",d="Ao levar dano, um miado machuca todo mundo"},
 cafe={n="Café",d="Ataca 18% mais rápido"},espinha={n="Espinha de Peixe",d="Seus tiros atravessam mais um monstro"},orbita={n="Novelo em Órbita",d="Um novelo gira em volta e segura tiros"},sorte={n="Trevo",d="Mais sorte em tudo que cai"},
 ratinho={n="Ratinho Amigo",d="Corre atrás dos monstros e morde"},mapa={n="Mapa da Casa",d="Mostra o andar inteiro, até o segredo"},bombona={n="Bombona",d="+4 bombas, e elas explodem maior"},carteira={n="Carteira",d="+15 moedas"},
 chaveiro={n="Chaveiro",d="+4 chaves"},asas={n="Asinhas",d="Passa por cima dos móveis"},furia={n="Fúria Felina",d="+60% de dano com pouca vida"},dente={n="Dente de Leite",d="O tiro se divide quando acerta"},
 sino={n="Sininho",d="Monstros começam a sala tontos"},almofada={n="Almofada",d="Chance de curar ao limpar a sala"},tesoura={n="Tesoura",d="12% de chance de golpe triplo"},veneno={n="Poção Verde",d="Seus golpes envenenam"}}
M.ORD_AD={"unhas","bigodes","mola","fogo","gelo","raio","leite","erva","gemeos","amigos","peixe","truque","bolha","gigante","alvo","miau","cafe","espinha","orbita","sorte","ratinho","mapa","bombona","carteira","chaveiro","asas","furia","dente","sino","almofada","tesoura","veneno"}
M.SALA={morte={n="CHEFE",c="#c86aff",i="caveira"},inicio={c="#8a7aff"},luta={c="#8a7aff"},dura={n="Perigo",c="#ff5a3a",i="perigo"},peixes={n="Cochilo",c="#ff8ac0",i="coracao"},premio={n="Tesouro",c="#ffd85a",i="coroa"},loja={n="Loja",c="#5ad8ff",i="loja"},segredo={n="Segredo",c="#c07aff",i="segredo"},boss={n="CHEFE",c="#ff2a4a",i="caveira"}}
M.ORD_SALA={"morte","inicio","luta","dura","peixes","premio","loja","segredo","boss"}
M.ANIMA={
 borrifador={an=0.14,mo="passo",mol=0.7,y0=0.1,ol={0.59,0.14,0.09,0.115}},
 balao={mo="voa",mol=0.55,y0=0,ol={0.93,0.15,0.105,0.14}},
 robozinho={mo="desliza",mol=0.25,y0=0.1,ol={0.42,0.17,0.13,0.10}},
 bolapelo={mo="pulo",mol=0.35,y0=0,ol={0.58,0.19,0.11,0.125}},
 papelao={om={0.46,0.78},ax=0.47,oy={0.70,0.86},mo="pulo",mol=0.45,y0=0.3,ol={0.95,0.19,0.16,0.20},asa=1},
 cortador={an=0.30,px=0.2,q=1,mo="passo",mol=0.3,y0=0.3,ol={0.56,0.115,0.12,0.135}},
 pantufa={mo="pulo",mol=1.5,y0=0.62},
 ratocorda={mo="corda",mol=0.3,y0=0.2,ol={0.45,0.08,0.075,0.085}},
 secador={an=0.15,mo="pulo",mol=0.8,y0=0.2,ol={1.25,0.15,0.095,0.105}},
 despertador={an=0.27,px=0.06,mo="passo",mol=0.45,y0=0.25,ol={0.70,0.12,0.095,0.11}},
 meia={om={0.26,0.76},ax=0.265,oy={0.56,1.0},mo="voa",mol=0.9,y0=0.2,ol={0.85,0.115,0.105,0.135}},
 remedio={om={0.35,0.57},ax=0.355,oy={0.40,0.73},mo="voa",mol=0.35,y0=0.1,ol={0.62,0.15,0.10,0.135}},
 espanador={om={0.23,0.82},ax=0.235,oy={0.60,0.955},mo="pulo",mol=0.8,y0=0.4,ol={0.85,0.115,0.095,0.105}},
 pepino={om={0.42,1.13},ax=0.455,oy={0.42,1.45},mo="pulo",mol=0.6,y0=0.2,ol={1.27,0.15,0.14,0.09}},
 pulga={mo="pulo",mol=0.0,y0=0,ol={0.45,0.10,0.06,0.065}},
 limao={an=0.20,px=0.06,om={0.38,0.52},ax=0.405,oy={0.28,0.72},mo="passo",mol=0.55,y0=0.2,ol={0.64,0.135,0.105,0.105}},
 sabonete={om={0.40,0.56},ax=0.42,oy={0.39,0.74},mo="desliza",mol=0.45,y0=0.1,ol={0.70,0.135,0.10,0.11}},
 cebola={an=0.20,px=0.06,om={0.41,0.48},ax=0.44,oy={0.25,0.64},mo="passo",mol=0.9,y0=0.55,ol={0.62,0.145,0.115,0.115}},
 escova={an=0.22,px=0.07,mo="passo",mol=0.7,y0=0.2,ol={0.67,0.115,0.092,0.10}},
 pato={om={0.31,0.50},ax=0.33,oy={0.28,0.70},mo="boia",mol=0.4,y0=0.3,ol={0.94,0.135,0.082,0.095},asa=0.6},
 vassoura={om={0.28,0.50},ax=0.34,oy={0.34,0.78},mo="pulo",mol=0.95,y0=0.3,ol={0.42,0.135,0.10,0.11}},
 termometro={an=0.13,px=0.07,om={0.31,0.42},ax=0.35,oy={0.20,0.62},mo="passo",mol=0.6,y0=0.3,ol={0.47,0.125,0.10,0.105}},
 guia={mo="cobra",mol=1.1,y0=0.35,ol={1.20,0.105,0.085,0.09}},
 rojao={mo="pulo",mol=0.45,y0=0.1,ol={0.72,0.115,0.095,0.10}},
 espelho={an=0.27,px=0.08,om={0.46,0.78},ax=0.50,oy={0.52,1.0},mo="passo",mol=0.35,y0=0.2,ol={0.80,0.105,0.082,0.088}},
 cone={an=0.16,px=0.06,mo="passo",mol=0.35,y0=0.1},
 fita={an=0.10,px=0.08,om={0.50,0.52},ax=0.525,oy={0.30,0.78},mo="passo",mol=0.35,y0=0.1,ol={0.605,0.09,0.07,0.08}},
 aspirador={mo="desliza",mol=0.45,y0=0.7,ol={1.20,0.22,0.17,0.20}},
 banheira={lev=0.55,an=0.34,px=0.3,om={0.96,0.84},ax=0.97,oy={0.50,1.02},mo="passo",mol=0.4,y0=0.4,ol={0.72,0.28,0.18,0.20}},
 caixa={om={0.71,0.42},ax=0.725,oy={-0.1,0.66},mo="aranha",mol=0.4,y0=0.7,ol={1.12,0.30,0.17,0.20}},
 agulha={lev=0.45,om={0.44,0.88},ax=0.49,oy={0.50,1.72},mo="desliza",mol=0.6,y0=0.2,ol={1.38,0.15,0.155,0.17}},
 cachorro={an=0.50,px=0.08,q=1,om={0.50,1.55},ax=0.51,oy={0.88,1.72},mo="passo",mol=0.3,y0=0.7,ol={1.58,0.20,0.17,0.20},orelha=1},
 porta={an=0.16,px=0.2,om={0.74,1.12},ax=0.755,oy={0.72,1.45},mo="passo",mol=0.6,y0=0.1,ol={1.55,0.23,0.18,0.22}},
 trovao={om={0.86,1.10},ax=0.88,oy={0.72,1.40},mo="voa",mol=0.35,y0=0.1,ol={1.15,0.21,0.17,0.22}},
 lavadora={om={0.75,0.96},ax=0.77,oy={0.10,1.32},mo="treme",mol=0.45,y0=0.1,ol={0.85,0.18,0.17,0.18}}}
M.TEMA={
 {n="Quintal",piso=0,muro=-1,g=1,cA="#24524a",cB="#52846a",cJ="#10302c",cM="#2f7a54",amb="#6aa0b4",fog="#2a8aa4",lz="#ffe6c0",bor="#8ae8ff",runa="#4ae0ff",fx=0,
  m={"s_arvore"},p={"s_cogu","o_arbusto","o_pedra","s_flor","s_cogu","s_tronco","s_fonte"},f="mata",g2={13000,0,"#0f3a33","#2f8f62"},d={{"folha",46,"#e8a050","#6ab86a"},{"flor",34,"#ff9ad0","#9ad8ff"},{"cogu",20,"#ffffff","#a8c8ff"},{"pedra",18,"#8aa0a8","#b8c8c8"}},v="luz"},
 {n="Casa",piso=1,muro=0,cA="#5a3322",cB="#9a6238",cJ="#1c0e0a",cM="#7a4a2a",mA="#4a2a22",mB="#4a2f58",mJ="#1a0e1a",amb="#6f5f8a",fog="#4a2f5a",lz="#ffd8a0",bor="#ffb878",runa="#ffb04a",fx=1,tap={"#7a1f3a","#e8b050"},
  m={"o_estante","o_sofa","o_relogio","s_lareira","o_abajur","o_guarda","o_armario","s_lareira","o_arranhador","o_tv"},p={"o_novelo","o_abajur","o_vaso","o_livros"},w={"o_quadro","o_janela1","o_prateleira"},d={{"novelo",11,"#ff6a7a","#6ac0ff"},{"peixe",8,"#ffffff","#fff0d0"},{"livro",12,"#d05a5a","#5a7ad0"},{"papel",12,"#ffffff","#ffe8c0"}},v="bandeira",lu=2},
 {n="Porão",piso=2,muro=1,cA="#2f3a3f",cB="#56645e",cJ="#0c1214",cM="#2c5a40",mA="#38424a",mB="#5a5f62",mJ="#10161a",amb="#4f7280",fog="#1f4a50",lz="#ffcf9a",bor="#7affc8",runa="#5affa0",fx=4,mo=0.35,
  m={"o_bauzao","s_cano","o_estatua","o_caldeirao","s_cano","o_gaiola","s_barril","o_candelabro"},p={"o_cristais","s_barril","o_candelabro","o_cogumelo","s_barril","o_caldeirao"},g2={2600,1,"#12301f","#3f8a4a"},d={{"tijolo",26,"#8a6a5a","#6a7070"},{"pedra",30,"#5a6a6a","#8a9a90"},{"vela",12,"#ffe0a8","#ffd090"},{"cogu",16,"#8affc0","#6ad8ff"},{"lata",8,"#c8c8c8","#ffffff"}},v="corrente",w={"o_janela2","o_prateleira"}},
 {n="Clínica",piso=3,muro=2,cA="#4f7078",cB="#86a4a2",cJ="#1f3a40",cM="#3a8a7a",mA="#9ab8b8",mB="#3f7a78",mJ="#24484c",amb="#6a9aa4",fog="#2a6a6a",lz="#e8fff4",bor="#8affe0",runa="#4affc8",fx=6,mo=0.15,
  m={"o_maca","s_tubo","o_pocoes","o_gaiola","s_tubo","o_armario","o_maca"},p={"o_capsula","s_tubo","o_capsula","o_pocoes"},d={{"papel",22,"#ffffff","#d0fff0"},{"lata",12,"#a8ffe0","#ffffff"},{"peixe",9,"#d8fff4","#ffffff"},{"cristal",8,"#5affc8","#8ae8ff"}},v="bandeira",w={"o_prateleira","o_espelho","o_janela2"}},
 {n="Rua Alagada",piso=4,muro=-1,cA="#2f3c58",cB="#4c5c7e",cJ="#0a1020",cM="#3a5a8a",amb="#5a74a8",fog="#24406e",lz="#dce6ff",bor="#8ab4ff",runa="#6aa8ff",fx=7,mo=1,
  m={"o_casinha","s_lampiao","o_chamine","s_banco","o_casinha","s_lampiao","s_caixas"},p={"o_caixote","s_banco","o_vaso","s_caixas","s_barril","o_arbusto"},g2={2200,1,"#14304a","#3a6a7a"},d={{"folha",34,"#c87a3a","#5a7a5a"},{"lata",16,"#ffffff","#a8c8ff"},{"papel",14,"#c8d8f0","#ffffff"},{"peixe",10,"#ffffff","#d0e0ff"},{"pedra",20,"#5a6a8a","#8a9ab8"}},v="luz",f="cidade"},
 {n="Sótão",piso=1,muro=3,cA="#43342c",cB="#74604c",cJ="#120c0a",cM="#5a4a3a",mA="#3a2c28",mB="#5a463a",mJ="#140c0a",amb="#6a6288",fog="#3a3464",lz="#fff0c8",bor="#c8b0ff",runa="#b48aff",fx=2,tap={"#2f2a5a","#c8a0ff"},
  m={"o_bauzao","s_telescopio","o_guarda","s_caixas","o_relogio","o_espelho","o_estante","s_caixas"},p={"o_caixote","o_livros","s_caixas","o_ursinho","s_telescopio","o_globo","o_abajur"},lu=1,d={{"livro",18,"#8a5ad0","#d08a5a"},{"papel",24,"#fff0d0","#ffffff"},{"novelo",8,"#c8a0ff","#ffb0c0"},{"vela",9,"#ffe0a8","#ffd090"}},v="corrente",w={"o_janela1","o_quadro","o_janela1"}},
 {n="Oito Portas",piso=5,muro=-1,cA="#1e1040",cB="#482676",cJ="#0a0420",cM="#a860e8",amb="#6a4e98",fog="#5a2a92",lz="#f4e0ff",bor="#ff9aff",runa="#ff7ae8",fx=6,mo=0.35,
  m={"o_portal","s_ampulheta","o_portal","s_livrao","o_relogio","s_ampulheta","o_espelho"},p={"o_candelabro","s_ampulheta","o_cristais2","s_livrao","o_cristais"},d={{"cristal",36,"#c86aff","#ff7ad8"},{"livro",12,"#7a4ad0","#d05ab0"},{"papel",14,"#f0d8ff","#ffffff"},{"vela",12,"#ffd0ff","#ffe0a8"}},v="luz",f="magia"},
 {n="Último Degrau",piso=5,muro=-1,cA="#454060",cB="#7e7490",cJ="#2a2440",cM="#e0b870",amb="#8a82a4",fog="#c88a92",lz="#fff0d0",bor="#ffe0b0",runa="#ffd87a",fx=0,mo=0.25,
  m={"s_coluna","o_estatua","s_sino","o_nuvem","s_coluna","o_candelabro"},p={"s_coluna","o_nuvem","o_candelabro","s_coluna","o_cristais"},g2={3400,1,"#6a5a3a","#ffd88a"},d={{"flor",40,"#ffe0a0","#ffc0d8"},{"pedra",22,"#c8c0d8","#ffffff"},{"folha",20,"#ffd070","#ffe8c0"},{"cristal",10,"#ffe0a0","#ffffff"}},v="luz",f="aurora"}}
M.FIM={"da Lua Cheia","dos Bigodes","das Mil Velas","do Miado Perdido","dos Sete Rabos","da Meia-Noite","das Patas Leves","do Ronrom Antigo","dos Sussurros","do Último Peixe","sem Fim","do Novelo Dourado","das Nove Vidas","dos Olhos que Brilham","da Preguiça","do Leite Derramado","do Relógio Parado","do Pires Vazio"}
M.LUZ={s_flor={Vector3.new(0,1.25,0.35),"#ff7ae0",0.9},s_fonte={Vector3.new(0,0.9,0.6),"#5ad0ff",0.9},s_lareira={Vector3.new(0,0.7,0.9),"#ff8a3a",1.7},s_tubo={Vector3.new(0,1.1,0.7),"#5affc8",1.4},s_lampiao={Vector3.new(0.55,2.1,0.2),"#ffc870",1.9},s_ampulheta={Vector3.new(0,0.9,0.6),"#c890ff",0.8},s_livrao={Vector3.new(0,1.1,0.3),"#ffd890",0.9},s_sino={Vector3.new(0,1.3,0.6),"#ffd070",0.6},s_coluna={Vector3.new(0,1.6,0.4),"#ffe0b0",0.35},s_telescopio={Vector3.new(0,1.4,0.6),"#a88aff",0.4},s_lustre={Vector3.new(0,0.2,0.3),"#ffc060",1.5},s_arvore={Vector3.new(0,1.35,1.15),"#ffb060",1.05},s_cogu={Vector3.new(0,0.75,0.25),"#5a9aff",0.85},o_sofa={Vector3.new(0,0.9,0.8),"#ff8a5a",0.35},o_abajur={Vector3.new(0,1.6,0.1),"#ffb060",1.6},o_caldeirao={Vector3.new(0,1.1,0),"#5affa0",1.2},o_cristais={Vector3.new(0,0.7,0.2),"#4ac8ff",1.3},o_cristais2={Vector3.new(0,0.7,0.2),"#ff5ad8",1.3},o_cogumelo={Vector3.new(0,0.8,0.4),"#6affd0",0.9},o_pocoes={Vector3.new(0,1.2,0.5),"#9affc8",1.1},o_armario={Vector3.new(0,2,0.3),"#a0c8ff",0.6},o_chamine={Vector3.new(0,1.9,0.4),"#ff9a4a",1.2},o_candelabro={Vector3.new(0,1.7,0.2),"#ffa840",1.6},o_tv={Vector3.new(0,1.1,0.6),"#8a7aff",1.3},o_relogio={Vector3.new(0,0.9,0.5),"#ffc060",0.7},o_vaso={Vector3.new(0,1.1,0.2),"#ffa0e8",0.45},o_pedra={Vector3.new(0,0.7,0.2),"#5ad0ff",0.6},o_janela1={Vector3.new(0,-0.3,0.9),"#ffe0a0",1.1},o_janela2={Vector3.new(0,-0.3,0.9),"#8ac8ff",1.1},o_velaf={Vector3.new(0,0.3,0.1),"#ffb050",0.9},o_estatua={Vector3.new(0,1.4,0.5),"#8ab4ff",0.6},o_casinha={Vector3.new(0,0.7,0.8),"#ffb050",1.2},o_livros={Vector3.new(0,1.3,0),"#ffb050",0.7},o_estante={Vector3.new(0,1.2,0.7),"#ffb060",0.55},o_maca={Vector3.new(0,1.3,0.4),"#c8fff0",0.7},o_gaiola={Vector3.new(0,0.8,0.5),"#7affd0",0.5},o_portal={Vector3.new(0,1,0.6),"#c87aff",1.2},o_espelho={Vector3.new(0,1.1,0.8),"#8ab0ff",0.3},o_nuvem={Vector3.new(0,0.6,0.3),"#ffe0c0",0.7},o_globo={Vector3.new(0,0.8,0.3),"#6ac8ff",0.6},o_bauzao={Vector3.new(0,0.7,0.6),"#ffc860",0.5},o_capsula={Vector3.new(0,0.6,0.3),"#8affd8",0.6}}
M.NOVO={pepino={"s_pepino",0.70,1},pulga={"s_pulga",1.15,2},limao={"s_limao",1.2,5},sabonete={"s_sabonete",1.2,5},cebola={"s_cebola",1.2,5},escova={"s_escova",1.2,5},pato={"s_pato",1.12,5},vassoura={"s_vassoura",1.2,5},termometro={"s_termometro",1.2,5},guia={"s_guia",1.22,5},rojao={"s_rojao",1.2,5},espelho={"s_espelho",1.12,5},cone={"s_cone",1.08,5},fita={"s_fita",1.12,5}}
M.CEN={cone={0,.27},aspirador={.10,.20},caixa={.03,-.18},agulha={-.02,.21}}
return M
