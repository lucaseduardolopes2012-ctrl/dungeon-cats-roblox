import cv2,numpy as np
a=cv2.imread('/tmp/rb3/capa_fora.png',1);h,w=a.shape[:2];f=a.astype(np.float32);b,g,r=f[...,0],f[...,1],f[...,2]
o=np.clip((r-b-35)/45,0,1)*np.clip((g-75)/40,0,1);yy,xx=np.mgrid[0:h,0:w];u=xx/w;v=yy/h
o[(v>.16)&(v<.345)&(u>.1)&(u<.9)]=0
for cu in(0,1):
    for cv_ in(0,1):o[(abs(u-cu)+abs(v-cv_))<.185]=0
o[(u<.055)|(u>.935)|(v<.055)|(v>.945)]=0;d=np.hypot((u-.4925)*2.02,(v-.611)*2.16);o[(d>.40)&(d<.475)]=0
for y,x in ():pass
dentro=cv2.GaussianBlur((d<.44).astype(np.float32),(0,0),2);o=cv2.GaussianBlur(o,(0,0),1.1);hgt=cv2.GaussianBlur(o,(0,0),3.5)*.75+.25*o;cv2.imwrite('/tmp/lv/masc.png',(np.dstack([hgt,dentro,o])*255).astype(np.uint8));cv2.imwrite('/tmp/lv/arte.png',cv2.bilateralFilter(a,9,40,7))
p=cv2.imread('/home/claude/gatos/jogo/l/pagina.png').astype(np.float32);H,W=p.shape[:2];y,x=np.mgrid[0:H,0:W];m=((x>.27*W)&(x<.73*W)&(y>.30*H)&(y<.67*H)).astype(np.float32);m=cv2.dilate(m,np.ones((9,9)));k=1-m;bl=lambda q:cv2.GaussianBlur(q,(0,0),110);lo=np.dstack([bl(p[...,c]*k)/np.maximum(bl(k),1e-4) for c in range(3)]);rn=np.random.RandomState(1);nz=cv2.GaussianBlur(rn.rand(H,W).astype(np.float32),(0,0),22);nz=(nz-nz.mean())/nz.std()*5;m=cv2.GaussianBlur(m,(0,0),12)[...,None];p=p*(1-m)+(lo+nz[...,None])*m
p=cv2.resize(p.clip(0,255).astype(np.uint8),(1024,1024),interpolation=cv2.INTER_CUBIC);p=cv2.addWeighted(p,1.6,cv2.GaussianBlur(p,(0,0),1.6),-.6,0)
for n in('pd','pe'):cv2.imwrite('/tmp/lv/%s.png'%n,p)
