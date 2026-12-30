import sys,importlib,cena
m=importlib.import_module(sys.argv[1]);cena.limpa();cena.monta(m.tudo());cena.estudio()
C=dict(gigante=dict(frente=((-8.5,-24,8.0),(0,0,6.1),50),costas=((8,24,10.5),(0,0,6.1),52)),caranguejo=dict(frente=((8,-34,9.),(-.8,-.8,6.0),40),olho=((-1.5,-13,6),(0,-3,4.6),50),costas=((-12,22,12),(0,0,6),40)))[sys.argv[1]]
for k in sys.argv[2:]:cena.foto(f'/tmp/{sys.argv[1][0]}_{k}.png',*C[k],w=860 if sys.argv[1]!='gigante' else 720,h=860,am=40)
