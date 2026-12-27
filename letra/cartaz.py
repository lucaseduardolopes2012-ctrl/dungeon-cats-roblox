from PIL import Image,ImageDraw,ImageFont
D='/home/claude/gatos/fonte_bichana/';W,H=1600,2900
im=Image.open('/tmp/rb3_v/papel.png').convert('RGB').resize((W,H)) if __import__('os').path.exists('/tmp/rb3_v/papel.png') else Image.new('RGB',(W,H),'#f6e6cb')
d=ImageDraw.Draw(im);f=lambda n,z:ImageFont.truetype(D+'Bichana-%s.ttf'%n,z)
TI,VE,OU,RX='#3a1d5a','#d02a50','#a8651a','#6b3fa0'
import numpy as np
g=np.mgrid[0:1000,0:W].astype(np.float32);q=np.hypot((g[1]-W/2)/W,(g[0]-480)/1000);im.paste(Image.fromarray((np.array([92,54,140])*np.clip(1-q*1.35,.16,1)[...,None]).astype(np.uint8)),(0,0));d=ImageDraw.Draw(im)
lg=Image.open(D+'logo.png');lg=lg.resize((1300,int(1300*lg.height/lg.width)),Image.LANCZOS);im.paste(lg,((W-1300)//2,48),lg)
y=1030
for s,z,c in(('ABCDEFGHIJKLM',158,TI),('NOPQRSTUVWXYZ',158,TI),('abcdefghijklm',160,VE),('nopqrstuvwxyz',160,VE),('Seu gato caiu? Miau!',130,RX),('0123456789',138,OU)):
    d.text((W/2,y),s,font=f('Titulo',z),fill=c,anchor='ma');y+=z*1.17
d.line((90,y+40,W-90,y+40),fill=OU,width=3);y+=66
d.text((90,y),'Texto',font=f('Titulo',46),fill=OU);y+=66
for s,z in(('Oito andares, e uma lembrança que falta.',66),('Seu Bigode já desceu na frente.',66),('Golpe largo de perto. O 3º solta uma onda de fogo. (Miau!)',46),('ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789',46)):
    d.text((90,y),s,font=f('Texto',z),fill=TI);y+=z*1.3
print(y);im.crop((0,0,W,int(y+40))).save('/home/claude/gatos/Letra_Bichana.png')
