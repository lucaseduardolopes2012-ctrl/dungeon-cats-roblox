import sys,math;sys.path.insert(0,'/home/claude/gatos/fonte_bichana')
from bichana import *
from viva import feitas_viva
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from shapely.geometry.polygon import orient
def lisa(P): # contorno fechado -> pontos quadráticos (pontos fora da curva nos trechos lisos, cantos preservados)
    P=P[:-1] if P[0]==P[-1] else P;n=len(P);o=[]
    for i in range(n):
        a,b,c=P[i-1],P[i],P[(i+1)%n];v,w=(b[0]-a[0],b[1]-a[1]),(c[0]-b[0],c[1]-b[1]);t=abs(math.atan2(v[0]*w[1]-v[1]*w[0],v[0]*w[0]+v[1]*w[1]));longo=max(math.hypot(*v),math.hypot(*w))
        o.append((b,t>.62 or longo>90))
    return o
def fonte(nome,estilo,pena,alvo,sai,sub,des):
    G=feitas_viva() if pena.tit else feitas(pena);E=espaca(G,alvo);cm={};gl={};mt={};ordem=['.notdef','space'];gl['.notdef']=TTGlyphPen(None).glyph();gl['space']=TTGlyphPen(None).glyph();mt['.notdef']=(500,0);esp=int(alvo*1.55+(150 if pena.tit else 90));mt['space']=(esp,0);cm[32]=cm[160]='space'
    for c,s in G.items():
        n='uni%04X'%ord(c);dx,adv,_,_=E[c];p=TTGlyphPen(None);s=affinity.translate(s,dx,0).buffer(1.2).buffer(-1.2)
        for q in (s.geoms if hasattr(s,'geoms') else [s]):
            if q.area<60:continue
            q=orient(q.simplify(.7),-1)
            for a in [q.exterior]+list(q.interiors):
                L=lisa([(x,y) for x,y in a.coords]);k=next((i for i,z in enumerate(L) if z[1]),None)
                if k is None:p.qCurveTo(*[(round(x),round(y)) for (x,y),_ in L],None);p.closePath();continue
                L=L[k:]+L[:k]+[L[k]];p.moveTo(tuple(map(round,L[0][0])));off=[]
                for (b,cant) in L[1:]:
                    b=tuple(map(round,b))
                    if cant:
                        if off:p.qCurveTo(*off,b)
                        else:p.lineTo(b)
                        off=[]
                    else:off.append(b)
                p.closePath()
        gl[n]=p.glyph();ordem.append(n);cm[ord(c)]=n;mt[n]=(round(adv),0)
    fb=FontBuilder(1080,isTTF=True);fb.setupGlyphOrder(ordem);fb.setupCharacterMap(cm);fb.setupGlyf(gl);gt=fb.font['glyf'];mt={n:(a,getattr(gt[n],'xMin',0) or 0) for n,(a,_) in mt.items()};fb.setupHorizontalMetrics(mt);fb.setupHorizontalHeader(ascent=sub,descent=-des)
    fb.setupNameTable(dict(familyName=nome,styleName=estilo,fullName=nome+' '+estilo,psName=nome+'-'+estilo,version='1.0',copyright='Desenhada para o jogo Dungeon Cats'));fb.setupOS2(sTypoAscender=sub,sTypoDescender=-des,usWinAscent=sub,usWinDescent=des,sxHeight=XH,sCapHeight=CAP);fb.setupPost()
    # pares: aproxima o que sobra de branco entre maiúscula aberta e a próxima letra
    pares=[];par={}
    A='AFKLPRTVWYVf';B='aceoquvyáàâãçéêíóôõú.,TVWYAJ'
    import shapely
    for a in 'FKLPRTVWYAfr':
        for b in B:
            if a not in G or b not in G:continue
            sa=affinity.translate(G[a],E[a][0],0);sb=affinity.translate(G[b],E[b][0]+E[a][1],0);d=sa.distance(sb);meta=alvo*.98
            if d>meta+14:k=-round(min(d-meta,95));pares.append('pos uni%04X uni%04X %d;'%(ord(a),ord(b),k));par[a+b]=k
    from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
    fin=[c for c in G if 0xE000<=ord(c)<0xE200 and chr(ord(c)-0xE000) in G]
    calt=''
    if fin:
        U_=lambda L:' '.join('uni%04X'%ord(c) for c in L);let=[c for c in G if c.isalpha() and ord(c)<0x200];orig=[chr(ord(c)-0xE000) for c in fin];calt='@L=[%s];@F=[%s];@G=[%s];\nfeature calt {\n ignore sub @F\' @L;\n sub @L @F\' by @G;\n} calt;\n'%(U_(let),U_(orig),U_(fin))
    if pares:addOpenTypeFeaturesFromString(fb.font,calt+'feature kern {\n'+'\n'.join(pares)+'\n} kern;')
    fb.save(sai);return par
if __name__=='__main__':
    D='/home/claude/gatos/fonte_bichana/';import json
    k=fonte('Bichana','Titulo',Pena(74,38,17,True),50,D+'Bichana-Titulo.ttf',1058,283);fonte('Bichana Texto','Regular',Pena(42,30,16,False),66,D+'Bichana-Texto.ttf',1125,337)
    json.dump(k,open(D+'pares.json','w'),ensure_ascii=False)
    from PIL import Image,ImageDraw,ImageFont
    im=Image.new('RGB',(1900,1650),'#f5e6c8');d=ImageDraw.Draw(im);t=lambda s,y,z,f='Titulo',c='#3a1d5a',x=40:d.text((x,y),s,c,ImageFont.truetype(D+'Bichana-%s.ttf'%f,z))
    t('ABCDEFGHIJKLM',10,170);t('NOPQRSTUVWXYZ',190,170);t('abcdefghijklmnopqrs',370,150);t('tuvwxyz 0123456789',530,150);t('áàâãçéêíóôõú ÁÂÃÇÉÊÍÓÔÕÚ',700,110);t('! ? . , : ; - + % ( ) \' · “” 3º',850,110);t('Dungeon Cats  Começar  Seu gato',1000,110,c='#b8405a');t('A Casa · O Esgoto · Quintal das Nove Vidas · pular',1140,64)
    t('ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789',1240,64,'Texto');t('Oito andares, e uma lembrança que falta. Seu Bigode já desceu na frente.',1330,50,'Texto');t('Golpe largo de perto. O 3º solta uma onda de fogo. Você está vestindo? (Não!)',1410,40,'Texto');t('Explode em volta e põe fogo em todo mundo. Um pouco grande, muito mágico.',1480,30,'Texto');t('Comprar por 36   Trocar gato   Vestir   Monstros   Como joga   Capítulo 2',1550,44)
    im.save('/tmp/f.png')
