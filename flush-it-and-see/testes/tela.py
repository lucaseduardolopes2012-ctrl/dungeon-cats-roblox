# desenha a interface do jogo como fica no celular (844x390)
import json,sys
from PIL import Image,ImageDraw,ImageFont
import os
R=os.path.dirname(os.path.abspath(__file__))+'/../';Z=2;W,H=844*Z,390*Z
def desenha(guis,fundo,arq):
    im=Image.open(fundo).convert('RGBA').resize((W,W*Image.open(fundo).height//Image.open(fundo).width)).crop((0,60,W,60+H)) if fundo else Image.new('RGBA',(W,H),(120,170,120,255))
    cor=lambda c:tuple(int(255*min(1,x)) for x in c)
    def filho(n,c):return next((x for x in n['f'] if x['c']==c),None)
    def no(n,x,y,w,h,e):
        nonlocal im
        v=n['v'];c=n['c']
        if c not in('Frame','TextLabel','TextButton','ImageLabel') or v.get('Visible') is False:return
        u=filho(n,'UIScale');p=v.get('Position',[0,0,0,0]);s=v.get('Size',[0,0,0,0]);a=v.get('AnchorPoint',[0,0]);ww,hh=s[0]*w+s[1]*e,s[2]*h+s[3]*e;xx,yy=x+p[0]*w+p[1]*e-a[0]*ww,y+p[2]*h+p[3]*e-a[1]*hh;e2=e
        if u:k=u['v'].get('Scale',1);xx+=ww*(1-k)*a[0];yy+=hh*(1-k)*a[1];ww*=k;hh*=k;e2=e*k
        la=Image.new('RGBA',im.size,(0,0,0,0));d=ImageDraw.Draw(la);st=filho(n,'UIStroke');rc=filho(n,'UICorner');bt=v.get('BackgroundTransparency',0)
        if ww>=1 and hh>=1:
            r=0
            if rc:q=rc['v']['CornerRadius'];r=min(q[0]*min(ww,hh)+q[1]*e2,min(ww,hh)/2)
            if bt<1:
                g=filho(n,'UIGradient');o=int(255*(1-bt));bx=[xx,yy,xx+ww,yy+hh]
                if st and st['v'].get('ApplyStrokeMode')=='Border':t=st['v']['Thickness']*e2;d.rounded_rectangle([xx-t,yy-t,xx+ww+t,yy+hh+t],r+t,cor(st['v']['Color'])+(o,))
                if g:
                    A,B=(g['v']['Color']+[[.4,.8,1]]*2)[:2] if g['v']['Color'][0] else ([.4,.8,1],[.9,.4,1]);m=Image.new('L',im.size,0);ImageDraw.Draw(m).rounded_rectangle(bx,r,fill=o);gr=Image.new('RGBA',im.size)
                    gd=ImageDraw.Draw(gr)
                    for i in range(int(hh)+1):t=i/max(hh,1);gd.line([(xx,yy+i),(xx+ww,yy+i)],fill=cor([A[k]+(B[k]-A[k])*t for k in range(3)])+(255,))
                    la.paste(gr,(0,0),m)
                else:d.rounded_rectangle(bx,r,cor(v.get('BackgroundColor3',[1,1,1]))+(o,))
            if c=='ImageLabel' and v.get('Image','').startswith('rbxassetid://'):
                f=R+'imagens/'+v['Image'][13:]+'.png'
                if os.path.exists(f):
                    i=Image.open(f).convert('RGBA').resize((int(ww),int(hh)));k=v.get('ImageColor3')
                    if k and max(k)<.05:i=Image.merge('RGBA',[Image.new('L',i.size,0)]*3+[i.split()[3]])
                    la.alpha_composite(i,(max(0,int(xx)),max(0,int(yy))))
            if v.get('Text') and v.get('TextTransparency',0)<1:
                tx=v['Text'];sz=v.get('TextSize',14)*e2;ml=filho(n,'UITextSizeConstraint')
                if v.get('TextScaled'):
                    sz=min(hh*.95,(ml['v']['MaxTextSize'] if ml else 999)*Z)
                    while sz>6 and ImageFont.truetype('/tmp/ft/fredoka.ttf',int(sz)).getlength(tx)>ww:sz-=2
                F=ImageFont.truetype('/tmp/ft/fredoka.ttf',max(6,int(sz*.86)));al=v.get('TextXAlignment','Center');ax={'Left':xx,'Center':xx+ww/2,'Right':xx+ww}[al];sw=int(st['v']['Thickness']*e2) if st else 0
                if v.get('TextWrapped') and F.getlength(tx)>ww and ' ' in tx:tx=tx.replace(' ','\n',1) if tx.count(' ')==1 else tx.replace(' ','\n',1)
                d.multiline_text((ax,yy+hh/2),tx,cor(v.get('TextColor3',[1,1,1]))+(255,),F,anchor={'Left':'lm','Center':'mm','Right':'rm'}[al],stroke_width=sw,stroke_fill=cor(st['v']['Color']) if st else None,align='center')
            im=Image.alpha_composite(im,la)
        fs=sorted(n['f'],key=lambda q:q['v'].get('ZIndex',1));ll=filho(n,'UIListLayout')
        if ll:
            K=[q for q in fs if q['c']=='Frame' and q['v'].get('Visible',True)];K.sort(key=lambda q:q['v'].get('LayoutOrder',0));pd=ll['v']['Padding'][1]*e2;L=[q['v']['Size'][1]*e2 for q in K];x0=xx+(ww-sum(L)-pd*(len(K)-1))/2
            for q,l in zip(K,L):no(q,x0,yy,ww,hh,e2);x0+=l+pd
        else:
            for q in fs:no(q,xx,yy,ww,hh,e2)
    for g in guis:
        if g['v'].get('Enabled') is False:continue
        u=filho(g,'UIScale');e=(u['v'].get('Scale',1) if u else 1)*Z
        for q in sorted(g['f'],key=lambda q:q['v'].get('ZIndex',1)):no(q,0,0,W,H,e)
    im.convert('RGB').save(arq,quality=90)
def painel(guis,w,h=0,tab=0):
    for g in guis:
        for q in g['f']:
            z=q['v'].get('Size');
            if z and abs(z[1]-w)<1 and (not h or abs(z[3]-h)<1) and q['v'].get('ZIndex')==5:
                q['v']['Visible']=True
                if tab:
                    for i,a in enumerate([k for k in q['f'] if k['c']=='Frame' and k['v'].get('Size')==[1.0,0.0,1.0,-100.0]]):a['v']['Visible']=i==tab-1
    return guis
if __name__=='__main__':
    T={}
    for l in open('/tmp/gui.txt'):_,n,j=l.split(' ',2);T.setdefault(n,[]).append(json.loads(j))
    for n,g in T.items():desenha(g,sys.argv[1] if len(sys.argv)>1 else None,'/tmp/tela_%s.jpg'%n);print(n)
    import copy
    F=sys.argv[1] if len(sys.argv)>1 else None
    for n,a in dict(loja1=(560,314,1),loja2=(560,314,2),loja3=(560,314,3),bichos=(566,),salas=(576,),missoes=(520,),premio=(560,250)).items():desenha(painel(copy.deepcopy(T['d']),*a),F,'/tmp/tela_%s.jpg'%n)
