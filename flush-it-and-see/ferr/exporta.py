# junta as posicoes de todas as salas em lugares.json (x, altura, profundidade, giro, escala), caixas de colisao e luzes
import json,importlib,os
R=os.path.dirname(os.path.abspath(__file__))+'/../';S=dict(casa='sala_casa',vovo='vovo_sala',posto='sala_posto',esgoto='sala_esgoto',gelo='sala_gelo',lava='sala_lava',espaco='sala_espaco',rei='sala_rei');O={}
for k,m in S.items():
    M=importlib.import_module(m);L=[q for q in M.lugares() if not q[0].endswith('_porta') and q[0] not in('c_vaga',)];C=[];f=R+'modelos/sala_%s.json'%k
    if os.path.exists(f):
        P={}
        for q in list(json.load(open(f))['partes'].values())+([q for w in('extras','armas') for q in json.load(open(R+'modelos/%s.json'%w))['partes'].values()] if k=='casa' else []):
            a=[q['c'][i]-q['s'][i]/2 for i in range(3)];b=[q['c'][i]+q['s'][i]/2 for i in range(3)];o=P.setdefault(q['de'],[a,b]);o[0]=[min(x,y) for x,y in zip(o[0],a)];o[1]=[max(x,y) for x,y in zip(o[1],b)]
        for n,x,y,z,g,e in L:
            if n in M.SOLIDO:a,b=P[n];C.append([x,y,g]+[round(v,2) for v in((a[0]+b[0])/2*e,(a[1]+b[1])/2*e,(b[0]-a[0])*e*.86,(b[1]-a[1])*e*.86,b[2]*e)])
        falta={q[0] for q in L}-set(P);print(k,len(L),'colisoes',len(C),'falta',falta or '')
    O[k]=dict(l=[[n,round(x,2),round(z,2),round(y,2),round(g,1),round(e,3)] for n,x,y,z,g,e in L],c=C,z=[[x,h,y,c,r,round(f_,2)] for x,h,y,c,r,f_ in M.LUZ],b=getattr(M,'BARRA',55.4))
json.dump(O,open(R+'lugares.json','w'),separators=(',',':'));print(os.path.getsize(R+'lugares.json'))
