# materiais pintados, montagem no Blender e fotos
import bpy,sys,math,numpy as np
from mathutils import Vector
import colorsys
class _C(dict):
    def __missing__(s,k): # material 'k#rrggbb': plastico colorido e brilhante
        if k[:2]=='s#':s[k]=(k[1:],k[1:],k[1:],(1,1),0,.6,0,0,0);return s[k] # 's#': cor lisa de anime
        r,g,b=[int(k[i:i+2],16)/255 for i in (2,4,6)];h,l,v=colorsys.rgb_to_hls(r,g,b);f=lambda dl,ds,dh=0:'#%02x%02x%02x'%tuple(int(255*min(max(q,0),1)) for q in colorsys.hls_to_rgb((h+dh)%1,min(max(l*dl[0]+dl[1],0),1),min(v*ds,1)));s[k]=(k[1:],k[1:],k[1:],(.5,.5),0,.22,.35,0,0);return s[k]
hx=lambda h:tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/255/12.92 for i in (1,3,5))+(1,)
# nome: (escuro, medio, claro, veio(x,y), relevo, rugosidade, brilho do fio, musgo, emissao)
CFG=_C(
 gra_c=('#5cb83e','#7ed052','#a4e470',(.5,.5),.12,.9,0,0,0),gra_e=('#3c9440','#54ac4c','#78c860',(.6,.6),.2,.9,0,0,0),agu_c=('#5ac8f4','#8adcfa','#d8f6ff',(.5,.3),.05,.08,.5,0,.2),azu_s=('#3a9a92','#54b8aa','#84d4c4',(.5,.5),.05,.3,.5,0,0),cre_s=('#dcc48c','#f4e6bc','#fff6da',(.5,.5),.05,.35,.5,0,0),reb_s=('#e0a856','#f2c074','#fcd898',(.25,.18),.15,.85,.4,0,0),conc=('#8c888c','#aaa6a8','#c8c4c6',(.5,.5),.2,.9,.5,0,0),lata_v=('#d8402c','#ee5440','#ff7a62',(.4,.3),.02,.3,.6,0,0),lata_a=('#2e84c0','#46a4e0','#74c4f2',(.4,.3),.02,.3,.6,0,0),borr=('#141218','#26222c','#45404e',(2,2),.15,.7,.5,0,0),tij=('#8a3a26','#c8603c','#e89468',(.8,.8),.4,.9,.6,0,0),aco_s=('#8e96a6','#a8b2c2','#c6d0dc',(.5,.5),.02,.3,.7,0,0),
 tij_v=('#627a56','#7c9468','#9cb082',(.35,.35),.3,.85,.6,.12,0),tij_e=('#4a6252','#607a62','#7e9678',(.35,.35),.3,.85,.6,.12,0),cano_v=('#3e7a62','#58987a','#80b894',(.5,.5),.04,.35,.7,0,0),cano_c=('#b06030','#d0804a','#f0a872',(.5,.5),.04,.3,.8,0,0),luz_g=('#6ae82a','#9cff4a','#d8ffa0',(1,1),0,.3,0,0,1.2),
 gelo_a=('#86ccf4','#b4e4fc','#e4f8ff',(.4,.4),.08,.12,.8,0,0),gelo_e=('#4a94d8','#6cb8ee','#a4dcfa',(.4,.4),.08,.12,.8,0,0),neve=('#d4e6f8','#f6fbff','#ffffff',(.6,.6),.12,.95,0,0,0),
 basal=('#3e3452','#54466c','#6e5e88',(.35,.35),.4,.85,.9,0,0),basal_l=('#5e5078','#786892','#9686ae',(.35,.35),.4,.85,.9,0,0),luz_f=('#ff4a08','#ff7414','#ffb03a',(1,1),0,.3,0,0,1.2),
 nave=('#c0c6de','#d2d8ee','#e4e8fa',(.5,.5),.02,.3,.6,0,0),nave_e=('#443c7c','#4e468c','#5c54a0',(.5,.5),.02,.3,.7,0,0),nave_r=('#7a54cc','#8a66de','#9c7aee',(.5,.5),.02,.3,.7,0,0),luz_c=('#2ae0ff','#6af0ff','#d0fcff',(1,1),0,.3,0,0,1.2),luz_m=('#ff3ad0','#ff78e4','#ffd0f6',(1,1),0,.3,0,0,1.2),
 velu=('#7a1030','#bc2450','#e8587c',(6,6),.2,.9,.3,0,0),velu_e=('#4a0a24','#7c1838','#b03a5c',(6,6),.2,.9,.3,0,0),luz_r=('#ff3a4a','#ff6a74','#ffc0c4',(1,1),0,.3,0,0,1.2),luz_y=('#ffb01a','#ffd04a','#fff0a8',(1,1),0,.3,0,0,1.2),luz_z=('#3a7aff','#6aa4ff','#c0d8ff',(1,1),0,.3,0,0,1.2),
 madeira_v=('#7a4426','#a8683c','#cf9460',(.9,.10),.25,.5,.6,0,0),madeira_e=('#4a2618','#6e3c26','#96603e',(.9,.10),.25,.45,.6,0,0),croche=('#d8b8c8','#fff2f6','#ffffff',(5,5),.5,.9,.3,0,0),la_r=('#c02a5a','#f0508a','#ff9abc',(9,1.5),.7,.9,.3,0,0),la_a=('#2a6ab8','#58a4f0','#a8d4ff',(9,1.5),.7,.9,.3,0,0),luz_q=('#ffd89a','#ffeec4','#fffaf0',(1,1),0,.5,0,0,1.5),luz_j=('#a8dcff','#d8f2ff','#ffffff',(.3,.3),0,.5,0,0,1.5),
 luz_l=('#ff4a0a','#ff9a1e','#ffe06a',(1.2,1.2),0,.4,0,0,1.2),luz_v=('#1affb0','#7affd8','#e0fff6',(1,1),0,.3,0,0,1.2),
 luz_b=('#ffffff','#ffffff','#ffffff',(1,1),0,.3,0,0,1.1),luz_o=('#ffc42e','#ffe07a','#fff6c8',(1,1),0,.3,0,0,1.2),
 pele_z=('#b5714a','#d99a70','#f2c49c',(1.2,1.2),.10,.50,.25,0,0),cabelo_z=('#a9adbd','#e6e7ee','#ffffff',(12,1.2),.35,.55,.35,0,0),luz_raio=('#ffd23a','#fff3a8','#ffffff',(2,2),0,.2,0,0,2.6),
 azul_t=('#123a78','#1f62b8','#4f9be8',(2,2),.1,.5,.4,0,0),telha_a=('#0f3f7a','#1f74c4','#63b8f2',(3,1),.3,.45,.6,0,0),luz_ouro=('#ff9a1a','#ffd45a','#fff6c8',(1,1),0,.3,0,0,2.2),luz_forno=('#ff3a7a','#ff8a3a','#ffd86a',(.5,.5),0,.4,0,0,1.8),folha_o=('#5a9a3c','#9ccc58','#e0f29a',(4,1),0,.65,.2,0,0),folha_e=('#2c6a30','#468f3e','#74b852',(4,1),0,.8,.2,0,0),folha_c=('#26694a','#44a067','#84d48c',(4,1),0,.7,.2,0,0),folha_h=('#1f5a2a','#3f9440','#95d160',(4,1),0,.6,.2,0,0),oliva=('#2a2140','#4a3a6a','#7a68a0',(2,2),0,.3,.3,0,0),nuvem=('#dfe6f8','#fbfaff','#ffffff',(.6,.6),0,.95,0,0,.28),rocha_o=('#6a6880','#a59fb0','#ddd4d8',(.8,.8),.7,.9,.6,.7,0),grama=('#3f8a34','#6cba44','#b2e066',(1.6,1.6),.3,.9,0,0,0),grama_l=('#3f8f36','#74c248','#cdf07a',(4,1),0,.7,0,0,0),petala_r=('#e04a8a','#ff86b8','#ffd0e4',(3,3),0,.6,0,0,0),petala_b=('#cfd4f0','#f6f4ff','#ffffff',(3,3),0,.6,0,0,0),petala_a=('#7a4ad0','#a884f0','#dcc8ff',(3,3),0,.6,0,0,0),agua=('#5ab8f0','#a8e2ff','#ffffff',(6,.8),.2,.1,0,0,.35),vidro_p=('#bfe4ff','#e0f4ff','#ffffff',(1,1),0,.05,0,0,0),pele_h=('#c98a5c','#e8b080','#f6cda4',(1,1),0,.6,.2,0,0),toga=('#d8d2c8','#f6f2ea','#ffffff',(6,1),.2,.8,.3,0,0),aco_m=('#3a4252','#aab4c4','#eef4fa',(2,2),.05,.18,.5,0,0),piso=('#8a8078','#d8cbb6','#f4ecdc',(1.,1.),.2,.55,0,0,0),
 ouro_m=('#c98a1e','#f5b52e','#ffdc7a',(2,2),.04,.22,.5,0,0),bronze_m=('#1d3a34','#8a5626','#d99a55',(2,2),.14,.36,.5,0,0),marmore_l=('#a9a8ac','#dcdad6','#f6f3ec',(.8,.8),.06,.38,.35,0,0),bico=('#0f0d12','#2c2830','#7d7480',(3,1.5),.15,.28,.4,0,0),pr1=('#120a22','#33205c','#6d4aa8',(12,1.2),.35,.6,.35,0,0),pr2=('#241246','#5a2f96','#a374dc',(12,1.2),.35,.6,.35,0,0),pr3=('#6a5a86','#b7a6cf','#efe6f7',(12,1.2),.3,.65,.3,0,0),pr4=('#0c0914','#1d1630','#43346a',(12,1.2),.35,.55,.4,0,0),garra_p=('#4a3410','#b98a34','#efcf7c',(6,6),.8,.5,.5,0,0),olho_ag=('#d05a00','#ffb21a','#ffe97a',(2,2),0,.12,0,0,.9),
 bronze_v=('#1e4a44','#7a6a34','#c99a4a',(2.2,2.2),.5,.42,.85,0,0),manto=('#5c1420','#9c2433','#cf5a52',(9,1.2),.4,.8,.5,.05,0),crina=('#4a0c16','#a01c2a','#e0524a',(14,2),.4,.8,.3,0,0),preto_garra=('#0c0a0e','#2a2630','#6a6478',(5,2),.2,.25,.7,0,0), rachado=('#8f9098','#cfd0d2','#f4f2ee',(1.3,1.3),.4,.5,.6,.10,0),luz_azul=('#1a86ff','#5fd0ff','#eafaff',(3,3),0,.2,0,0,1.55),luz_roxa=('#a01cff','#e06aff','#ffe6ff',(3,3),0,.2,0,0,1.55), pele_touro=('#2a130c','#5e3120','#94593a',(3.2,3.2),.75,.62,.35,0,0),pelo_escuro=('#120807','#2c1712','#5a3626',(14,2.5),.4,.8,.25,0,0),chifre=('#3a2c22','#b59a74','#efe0bd',(5,1.6),.6,.42,.4,0,0),casco=('#16100e','#352822','#6b5444',(9,2.),.6,.5,.5,0,0),couro=('#24120a','#54301b','#8c5a34',(4.5,4.5),.7,.7,.7,0,0),bronze=('#3a2210','#94602a','#dca659',(3.5,3.5),.5,.34,.85,0,0),ouro=('#7a4c12','#d79a2c','#ffe08a',(4,4),.25,.25,.7,0,0),aco=('#3c4250','#8a93a3','#e2e8ee',(2,9),.35,.25,.9,0,0),dente=('#8d7a55','#dccb9e','#f7efd2',(4,2),.2,.4,.3,0,0),preto=('#050304','#0c0809','#181113',(3,3),0,.3,0,0,0),olho_brasa=('#c23a04','#ff9a1c','#ffe98a',(3,3),0,.2,0,0,1.55),madeira_real=('#2a180d','#6a4224','#a06e40',(11,1.),.6,.7,.5,0,0),marmore=('#8f9098','#cfd0d2','#f4f2ee',(1.3,1.3),.35,.45,.6,.12,0),pena1=('#1c0f33','#4a2a7a','#8a5fc4',(10,2.),.5,.6,.5,0,0),pena2=('#0f3a4a','#1f8a94','#7fe0c8',(10,2.),.5,.5,.5,0,0),pena3=('#5a3a7a','#b58ad8','#efdcff',(10,2.),.5,.6,.4,0,0),escama=('#3a2a10','#a87a2a','#e8c468',(7,7),.8,.5,.6,0,0),
 tora=('#4a2814','#9a5c2c','#d29552',(9,.9),.35,.8,.55,.35,0),casca=('#2c1a14','#5e3d2a','#8d6444',(5,1.3),1.0,.95,.5,.75,0),galho=('#3c2417','#7a5133','#ab7b4d',(10,1.),.4,.85,.5,.2,0),
 corte=('#8a5426','#d9a25c','#f4d08d','anel',.25,.8,.4,0,0),tabua=('#4d3020','#93643a','#c99a63',(8,.7),.4,.8,.7,.25,0),madeirac=('#6a3a1b','#b8763a','#e8ad66',(8,.7),.35,.7,.6,.1,0),moldura=('#2f3f45','#4c6a6e','#7d9f9c',(9,.8),.3,.75,.8,.1,0),
 telha=('#163b46','#2b6d74','#59a79a',(7,1.2),.4,.75,.8,.45,0),pedra=('#42465a','#767c90','#aeb3bd',(2.2,2.2),.5,.9,.7,.6,0),ferro=('#1d2029','#3a404d','#6b7484',(4,4),.25,.42,.9,0,0),cobre=('#7a3b14','#d08a34','#ffd483',(4,4),.15,.3,.7,0,0),
 corda=('#6b4a26','#c09a5e','#ecd29a','corda',.8,.9,.2,0,0),pano=('#5e0f1c','#b32632','#e8584a',(14,14),.2,.95,.3,0,0),escuro=('#0c0709','#1a1012','#24171a',(3,3),0,1.,0,0,0),osso=('#a08763','#e6d6b4','#fff6dc',(6,1),.25,.6,.4,0,0),
 creme=('#c9b48c','#f1e4c4','#fffaf0',(3,3),0,.8,.2,0,0),cogu=('#8c1f1c','#d8412f','#ff8658',(3,3),.1,.45,.3,0,0),folha=('#1d4a26','#4a8f38','#a5d458',(3,1),0,.9,0,0,0),flor=('#d24a78','#ff8fae','#ffd0dc',(3,3),0,.8,0,0,0),
 quitina=('#8c1f2e','#cc3f2e','#f0764a',(1.1,1.1),.22,.45,.55,0,0),quitclara=('#c4683c','#eb9a5a','#ffd8a0',(1.8,1.8),.3,.5,.5,0,0),carne=('#5a1c3a','#a84a5e','#e89a90',(3,3),.2,.5,.2,0,0),concha=('#4a3552','#b58a94','#f3dcc0',(1.1,3.2),.7,.6,.5,.4,0),rocha=('#262f40','#4f6074','#8c9da8',(1.6,1.6),.7,.95,.6,.8,0),coral=('#a02a5c','#f0608a','#ffb8b0',(5,5),.4,.7,.5,0,0),craca=('#7a7468','#c9c2ac','#f6f0dc',(9,3),.5,.8,.5,.1,0),alga=('#123a2c','#2f7a4a','#8fc45a',(6,1),.2,.5,0,0,0),cal=('#b4aa98','#d8cebc','#f0e8d8',(.6,.6),.25,.9,.4,.06,0),tinta=('#6a1418','#c43a30','#ee7a5c',(1.8,1.8),.4,.8,.5,.2,0),tijolo=('#5a2418','#a34a30','#d07a50',(4,4),.5,.9,.5,0,0),vela=('#8a7c66','#d8caa8','#f7eed4',(5,1.4),.3,.95,.2,.1,0),olhob=('#a89a70','#f2e6bc','#fffbe8',(1,1),0,.25,0,0,0),vidro=('#ffb04a','#ffd88a','#fff4cc',(1,1),0,.2,0,0,1.6), areia=('#6a5a5e','#b89a78','#ecd2a0',(.35,.35),.5,.95,0,.55,0),agulha=('#0f3438','#1f6052','#6aa35c',(5,1.4),.3,.9,.5,0,0),azulm=('#2a4658','#4f8494','#93bdb8',(8,.7),.4,.8,.7,.25,0),
 luz=('#d9540a','#ff9a26','#ffd061',(2,2),0,.5,0,0,1.6),olho=('#e0500a','#ffa21f','#ffe07a','olho',0,.4,0,0,1.7),fogo=('#8f1603','#f0500a','#ffc13a',(3,3),0,.6,0,0,1.9),brasa=('#7a1204','#ff5a14','#ffc04a',(6,6),.3,.8,0,0,2.5),cristal=('#1c7f9a','#4fdce0','#d8fff4',(2,1.2),0,.2,.9,0,1.1))
def grafo(m): # monta o desenho do material; devolve (cor pintada, normal, forca de luz)
    d,c,l,ve,rel,ru,fio,mus,em=CFG[m.name.split('.')[0]];m.use_nodes=True if not m.node_tree else True;T=m.node_tree;N=T.nodes;N.clear();K=T.links
    def n(t,**k):
        q=N.new(t)
        for a,b in k.items():
            if a.startswith('i_'):q.inputs[a[2:].replace('_',' ')].default_value=b
            else:setattr(q,a,b)
        return q
    def mt(op,a,b=None,cl=False):
        q=n('ShaderNodeMath',operation=op,use_clamp=cl)
        for i,x in enumerate((a,b)):
            if x is None:continue
            if isinstance(x,(int,float)):q.inputs[i].default_value=x
            else:K.new(x,q.inputs[i])
        return q.outputs[0]
    def mix(a,b,f,bl='MIX'):
        q=n('ShaderNodeMix',data_type='RGBA',blend_type=bl);I=[x for x in q.inputs if x.enabled]
        for i,x in zip(I,(f,a,b)):
            if isinstance(x,(int,float,tuple)):i.default_value=x
            else:K.new(x,i)
        return [o for o in q.outputs if o.enabled][0]
    def faixa(x,a,b,c0=0.,c1=1.):
        q=n('ShaderNodeMapRange',clamp=True,interpolation_type='SMOOTHSTEP');K.new(x,q.inputs[0])
        for i,v in enumerate((a,b,c0,c1)):q.inputs[i+1].default_value=v
        return q.outputs[0]
    gc=n('ShaderNodeAttribute',attribute_name='gc');ti=n('ShaderNodeAttribute',attribute_name='tint');g=n('ShaderNodeNewGeometry');s=n('ShaderNodeSeparateXYZ');K.new(gc.outputs['Vector'],s.inputs[0]);t=n('ShaderNodeSeparateXYZ');K.new(ti.outputs['Vector'],t.inputs[0])
    des=n('ShaderNodeCombineXYZ');[K.new(mt('MULTIPLY',t.outputs[i],37.+i*11),des.inputs[i]) for i in range(3)]
    def ruido(sc,det=5,dis=0.,vec=None):
        q=n('ShaderNodeTexNoise',i_Scale=1.,i_Detail=float(det),i_Distortion=float(dis),i_Roughness=.6);cb=n('ShaderNodeCombineXYZ')
        for i in range(3):K.new(mt('MULTIPLY',(vec or s).outputs[i],float(sc[i])),cb.inputs[i])
        v=n('ShaderNodeVectorMath',operation='ADD');K.new(cb.outputs[0],v.inputs[0]);K.new(des.outputs[0],v.inputs[1]);K.new(v.outputs[0],q.inputs['Vector']);return q.outputs[0]
    ps=n('ShaderNodeSeparateXYZ');K.new(g.outputs['Position'],ps.inputs[0])
    if ve=='anel':
        r=mt('SQRT',mt('ADD',mt('POWER',mt('ABSOLUTE',s.outputs[0]),2.),mt('POWER',mt('ABSOLUTE',s.outputs[1]),2.)));q=mt('ADD',mt('MULTIPLY',r,62.),mt('MULTIPLY',ruido((3,3,1),3),7.));h=mt('ADD',mt('MULTIPLY',mt('SINE',q),.26),.55);h=mt('ADD',h,mt('MULTIPLY',mt('SUBTRACT',ruido((14,14,1),4),.5),.5))
    elif ve=='corda':h=mt('ADD',mt('MULTIPLY',mt('SINE',mt('ADD',mt('MULTIPLY',s.outputs[0],26.),mt('MULTIPLY',s.outputs[1],30.))),.4),.5);h=mt('ADD',h,mt('MULTIPLY',mt('SUBTRACT',ruido((60,10,1),3),.5),.5))
    elif ve=='olho':r=mt('SQRT',mt('ADD',mt('POWER',mt('ABSOLUTE',s.outputs[0]),2.),0.));h=faixa(s.outputs[1],.42,0.)
    else:
        a=ruido((ve[0],ve[1],ve[0]),6,.6);b=ruido((ve[0]*4.5,ve[1]*2.2,ve[0]*4.5),4,.2);h=mt('ADD',mt('MULTIPLY',a,.62),mt('MULTIPLY',b,.38));h=faixa(h,.28,.72)
    rp=n('ShaderNodeValToRGB');e=rp.color_ramp.elements;e[0].position=.05;e[0].color=hx(d);e[1].position=.95;e[1].color=hx(l);x=e.new(.5);x.color=hx(c);K.new(h,rp.inputs[0]);cor=rp.outputs[0]
    if em>1.5:
        out=cor;alt=h
    else:
        # variacao por peca (tom e brilho)
        if m.name[:2]=='s#': # sombra suave e colorida, sem sujeira
            sn=n('ShaderNodeSeparateXYZ');K.new(g.outputs['Normal'],sn.inputs[0]);ao=n('ShaderNodeAmbientOcclusion',samples=8);ao.inputs['Distance'].default_value=.35;cor=mix(cor,(.86,.66,.80,1),mt('MULTIPLY',faixa(ao.outputs['AO'],.75,.15),.75),'MULTIPLY');cor=mix(cor,mix((.90,.84,.98,1),(1.05,1.04,1.02,1),faixa(sn.outputs[2],-.9,.6)),1.,'MULTIPLY');return dict(T=T,N=N,K=K,n=n,cor=cor,nor=g.outputs['Normal'],em=0,ru=.62,metal=0.)
        hs=n('ShaderNodeHueSaturation');K.new(mt('ADD',.497 if m.name[:2]=='k#' or m.name[-2:]=='_m' else .478,mt('MULTIPLY',t.outputs[0],.006 if m.name[:2]=='k#' or m.name[-2:]=='_m' else .044)),hs.inputs['Hue']);LM=m.name[:2]=='k#' or m.name[-2:]=='_m';K.new(mt('ADD',.97 if LM else .85,mt('MULTIPLY',t.outputs[1],.06 if LM else .3)),hs.inputs['Saturation']);K.new(mt('ADD',.975 if LM else .74,mt('MULTIPLY',t.outputs[2],.05 if LM else .5)),hs.inputs['Value']);K.new(cor,hs.inputs['Color']);cor=hs.outputs[0]
        sn=n('ShaderNodeSeparateXYZ');K.new(g.outputs['Normal'],sn.inputs[0])
        if mus: # musgo por cima, onde junta agua
            w=n('ShaderNodeVectorMath',operation='SCALE');K.new(g.outputs['Position'],w.inputs[0]);w.inputs['Scale'].default_value=1.7;q=n('ShaderNodeTexNoise',i_Scale=1.,i_Detail=5.);K.new(w.outputs[0],q.inputs['Vector']);w2=n('ShaderNodeTexNoise',i_Scale=22.,i_Detail=3.);K.new(g.outputs['Position'],w2.inputs['Vector'])
            f=mt('MULTIPLY',faixa(mt('ADD',q.outputs[0],mt('MULTIPLY',mt('SUBTRACT',w2.outputs[0],.5),.35)),.60-mus*.12,.70-mus*.1),faixa(sn.outputs[2],-.1,.55));mc=mix(hx('#254f22'),hx('#86b23e'),faixa(w2.outputs[0],.3,.7));cor=mix(cor,mc,mt('MULTIPLY',f,min(1.,.6+mus*.5)))
        if m.name[-2:]=='_m': # metal de verdade: cor lisa, manchas largas e patina nos cantos
            w=n('ShaderNodeTexNoise',i_Scale=2.2,i_Detail=6.);K.new(g.outputs['Position'],w.inputs['Vector']);cor=mix(hx(c),hx(l),mt('MULTIPLY',faixa(w.outputs[0],.35,.75),.25));h=n('ShaderNodeTexNoise',i_Scale=9.,i_Detail=3.);K.new(g.outputs['Position'],h.inputs['Vector']);h=h.outputs[0];pa=n('ShaderNodeAmbientOcclusion',samples=8);pa.inputs['Distance'].default_value=.12;cor=mix(cor,hx(d),mt('MULTIPLY',faixa(pa.outputs['AO'],.75,.25),.7))
        if m.name in('rachado','marmore_l'): # veios finos do marmore
            w=n('ShaderNodeTexNoise',i_Scale=1.1,i_Detail=8.,i_Distortion=1.6);K.new(g.outputs['Position'],w.inputs['Vector']);cor=mix(mix(hx('#d5d2cd'),hx('#f3efe7'),faixa(w.outputs[0],.3,.7)),hx('#8b8d99'),mt('MULTIPLY',faixa(mt('ABSOLUTE',mt('SUBTRACT',w.outputs[0],.5)),.018,.0),.65))
        if m.name=='piso': # praca de marmore em aneis, 8 caminhos, gramado e medalhao do sol
            X,Y=ps.outputs[0],ps.outputs[1];A=lambda a,b:mt('ADD',a,b);Mu=lambda a,b:mt('MULTIPLY',a,b);Fr=lambda a:mt('FRACT',a);Ab=lambda a:mt('ABSOLUTE',a);Mi=lambda a,b:mt('MINIMUM',a,b)
            def rd(e,dt=4.):
                q=n('ShaderNodeTexNoise',i_Scale=e,i_Detail=dt);K.new(g.outputs['Position'],q.inputs['Vector']);return q.outputs[0]
            rr=mt('SQRT',A(Mu(X,X),Mu(Y,Y)));th=mt('ARCTAN2',Y,X);q_=Mu(rr,1/2.2);idx=mt('FLOOR',q_);fr=Fr(q_);NN=Mu(A(idx,1.),6.);tt=A(Mu(Mu(th,1/6.28318),NN),Mu(idx,.5));ft=Fr(tt);d1=Mu(Mi(fr,mt('SUBTRACT',1.,fr)),2.2);d2=mt('DIVIDE',Mu(Mu(Mi(ft,mt('SUBTRACT',1.,ft)),6.28318),rr),NN);jd=Mi(d1,d2)
            wn=n('ShaderNodeTexWhiteNoise',noise_dimensions='2D');cb=n('ShaderNodeCombineXYZ');K.new(idx,cb.inputs[0]);K.new(mt('FLOOR',mt('MODULO',tt,NN)),cb.inputs[1]);K.new(cb.outputs[0],wn.inputs['Vector']);rn=wn.outputs[0];v=n('ShaderNodeTexNoise',i_Scale=.55,i_Detail=9.,i_Distortion=1.8);K.new(g.outputs['Position'],v.inputs['Vector']);veio=faixa(Ab(mt('SUBTRACT',v.outputs[0],.5)),.02,0.)
            pe=mix(mix(hx('#cdbfa8'),hx('#f3eadb'),rn),hx('#a9a3b4'),Mu(faixa(rn,.86,.9),.7));pe=mix(pe,hx('#9b8f8a'),Mu(veio,.45));pe=mix(pe,(.86,.80,.74,1),Mu(faixa(rd(.35),.45,.7),.6),'MULTIPLY')
            az=mt('MAXIMUM',mt('COMPARE',idx,6.),mt('COMPARE',idx,28.));pe=mix(pe,mix(hx('#1c4f96'),hx('#3a86d6'),rn),Mu(az,.9))
            sol=faixa(mt('SUBTRACT',A(5.2,Mu(mt('POWER',Ab(mt('COSINE',Mu(th,8.))),3.),3.6)),rr),-.05,.05);pe=mix(pe,hx('#2464b0'),faixa(rr,9.6,9.5));pe=mix(pe,mix(hx('#c98a24'),hx('#ffd768'),rd(1.5)),sol);pe=mix(pe,hx('#f6eedc'),faixa(rr,4.3,4.2));pe=mix(pe,hx('#e0a436'),faixa(rr,3.7,3.6))
            for r_ in (9.6,15.4,63.8):pe=mix(pe,hx('#dca23a'),faixa(Ab(mt('SUBTRACT',rr,r_)),.17,.13))
            gr=faixa(jd,.075,.03);pe=mix(pe,mix(hx('#6f6670'),hx('#5c8a3c'),faixa(rd(.5),.5,.6)),Mu(gr,.85))
            an=Mu(mt('SUBTRACT',Fr(A(Mu(th,8/6.28318),.5)),.5),6.28318/8);di=Ab(Mu(rr,mt('SINE',an)));bo_=Mu(mt('SUBTRACT',rd(.9),.5),.5);dg=Mi(Mi(mt('SUBTRACT',di,4.7),mt('SUBTRACT',rr,17.)),mt('SUBTRACT',61.,rr));gm=faixa(A(dg,bo_),-.05,.12);kb=Mu(faixa(dg,-.62,-.58),faixa(dg,.08,.0))
            pe=mix(pe,mix(hx('#efe6d4'),hx('#fffaf0'),rn),kb);gc_=mix(mix(hx('#3d8a35'),hx('#72c046'),faixa(rd(.35,6.),.35,.65)),hx('#b6e262'),Mu(faixa(rd(3.,6.),.48,.72),.6));cor=mix(pe,gc_,gm);cor=mix(cor,hx('#8f8898'),faixa(ps.outputs[2],-.25,-.6))
            ht=A(mt('SUBTRACT',faixa(jd,.02,.12),Mu(gm,.3)),Mu(rd(7.),.35));bp=n('ShaderNodeBump',i_Strength=.5,i_Distance=.08);K.new(ht,bp.inputs['Height']);ao=n('ShaderNodeAmbientOcclusion',samples=6);ao.inputs['Distance'].default_value=1.8;cor=mix(cor,(.34,.30,.52,1),Mu(faixa(ao.outputs['AO'],.95,.25),.75),'MULTIPLY');return dict(T=T,N=N,K=K,n=n,cor=cor,nor=bp.outputs[0],em=0,ru=.5,metal=0.)
        if m.name=='rachado': # marmore rachado com luz por dentro
            v=n('ShaderNodeTexVoronoi');v.feature='DISTANCE_TO_EDGE';v.inputs['Scale'].default_value=1.7;dq=n('ShaderNodeTexNoise',i_Scale=2.4,i_Detail=5.);K.new(g.outputs['Position'],dq.inputs['Vector']);ad=n('ShaderNodeMix',data_type='VECTOR');ad.inputs[0].default_value=.22;I_=[x for x in ad.inputs if x.enabled];K.new(g.outputs['Position'],I_[1]);K.new(dq.outputs['Color'],I_[2]);K.new([o for o in ad.outputs if o.enabled][0],v.inputs['Vector']);mk=n('ShaderNodeTexNoise',i_Scale=.9,i_Detail=2.);K.new(g.outputs['Position'],mk.inputs['Vector']);on=faixa(mk.outputs[0],.44,.56);dd=v.outputs['Distance'];cor=mix(cor,hx('#5a5f70'),mt('MULTIPLY',faixa(dd,.05,.02),on));cor=mix(cor,hx('#ffb43a'),mt('MULTIPLY',faixa(dd,.022,.010),on));cor=mix(cor,hx('#fff3c0'),mt('MULTIPLY',faixa(dd,.009,.003),on))
        if m.name=='areia': # praia: ondinhas, areia molhada perto do mar, conchas e uma trilha gasta no meio
            pz=ps.outputs[2];rr=mt('SQRT',mt('ADD',mt('POWER',mt('ABSOLUTE',ps.outputs[0]),2.),mt('POWER',mt('ABSOLUTE',ps.outputs[1]),2.)))
            def rd(e,d=4.,dis=0.):
                q=n('ShaderNodeTexNoise',i_Scale=e,i_Detail=d,i_Distortion=dis);K.new(g.outputs['Position'],q.inputs['Vector']);return q.outputs[0]
            on=mt('SINE',mt('ADD',mt('MULTIPLY',ps.outputs[1],5.2),mt('ADD',mt('MULTIPLY',ps.outputs[0],1.3),mt('MULTIPLY',rd(.22,3.),26.))));cor=mix(cor,(1.22,1.17,1.05,1),mt('MULTIPLY',faixa(on,.1,1.),.55),'MULTIPLY');cor=mix(cor,(.74,.70,.80,1),mt('MULTIPLY',faixa(on,-.1,-1.),.5),'MULTIPLY')
            cor=mix(cor,hx('#8d6f5c'),mt('MULTIPLY',mt('MULTIPLY',faixa(mt('ADD',rr,mt('MULTIPLY',rd(.3),12.)),36.,20.),faixa(rd(.45,5.,.6),.42,.62)),.55))
            v=n('ShaderNodeTexVoronoi');v.inputs['Scale'].default_value=1.15;K.new(g.outputs['Position'],v.inputs['Vector']);cor=mix(cor,mix(hx('#fff0d8'),hx('#d98a74'),v.outputs['Color']),mt('MULTIPLY',faixa(v.outputs['Distance'],.13,.10),faixa(rd(.5),.5,.6)))
            cor=mix(cor,hx('#5d5566'),mt('MULTIPLY',faixa(mt('ADD',pz,mt('MULTIPLY',rd(.6),.5)),.35,-.9),faixa(rr,46.,51.)))
            up=1;ed=0.;fio=0
        # fio claro nas quinas e sombra nos cantos
        bv=n('ShaderNodeBevel',samples=6);bv.inputs['Radius'].default_value=.045;dt=n('ShaderNodeVectorMath',operation='DOT_PRODUCT');K.new(bv.outputs[0],dt.inputs[0]);K.new(g.outputs['True Normal'],dt.inputs[1]);ed=faixa(mt('SUBTRACT',1.,dt.outputs['Value']),.03,.28)
        ao=n('ShaderNodeAmbientOcclusion',samples=8);ao.inputs['Distance'].default_value=.75;A=ao.outputs['AO'];ao2=n('ShaderNodeAmbientOcclusion',samples=6);ao2.inputs['Distance'].default_value=.16
        if m.name=='areia':bp=n('ShaderNodeBump',i_Strength=.35,i_Distance=.06);K.new(on,bp.inputs['Height']);return dict(T=T,N=N,K=K,n=n,cor=cor,nor=bp.outputs[0],em=em,ru=ru,metal=0.)
        cor=mix(cor,mix(cor,hx(l),.75),mt('MULTIPLY',mt('MULTIPLY',ed,fio),faixa(A,.35,.8)))
        cor=mix(cor,(.10,.075,.17,1),mt('MULTIPLY',faixa(A,.92,.12),.80),'MULTIPLY');cor=mix(cor,(.13,.08,.12,1),mt('MULTIPLY',faixa(ao2.outputs['AO'],.85,.2),.7),'MULTIPLY')
        up=faixa(sn.outputs[2],-1.,1.);cor=mix(cor,mix((.62,.62,.86,1),(1.16,1.09,.98,1),up),1.,'MULTIPLY');out=cor;alt=h
    bp=n('ShaderNodeBump',i_Strength=min(1.,rel),i_Distance=.045);K.new(alt,bp.inputs['Height'])
    return dict(T=T,N=N,K=K,n=n,cor=out,nor=bp.outputs[0],em=em,ru=ru,metal=2. if m.name[-2:]=='_m' else .75 if m.name in('ferro','cobre') else 0.)
def pele(m): # material para foto direta
    q=grafo(m);n,K=q['n'],q['K'];b=n('ShaderNodeBsdfPrincipled');o=n('ShaderNodeOutputMaterial');K.new(q['cor'],b.inputs['Base Color']);K.new(q['nor'],b.inputs['Normal']);b.inputs['Roughness'].default_value=q['ru'];b.inputs['Metallic'].default_value=q['metal']*.5
    if q['em']>1.5:K.remove(b.inputs['Base Color'].links[0]);b.inputs['Base Color'].default_value=(0,0,0,1)
    if q['em']:K.new(q['cor'],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=q['em']
    K.new(b.outputs[0],o.inputs[0])
def liso(me,ang=38):
    bpy_=me;me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));import bmesh;b=bmesh.new();b.from_mesh(me)
    for e in b.edges:e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(ang))
    b.to_mesh(me);b.free()
def monta(P,mats=True):
    O={}
    for nm,p in P.items():
        me=bpy.data.meshes.new(nm);me.from_pydata(np.vstack(p.V).tolist(),[],p.F);
        for k,A in (('gc',p.G),('tint',p.T)):a=me.attributes.new(k,'FLOAT_VECTOR','POINT');a.data.foreach_set('vector',np.vstack(A).astype(np.float32).ravel())
        for m in p.mats:
            M=bpy.data.materials.get(m)
            if M is None:M=bpy.data.materials.new(m);pele(M)
            me.materials.append(M)
        me.polygons.foreach_set('material_index',p.M);me.update();liso(me);o=bpy.data.objects.new(nm,me);bpy.context.collection.objects.link(o);O[nm]=o
    return O
def limpa(): bpy.ops.wm.read_factory_settings(use_empty=True)
def estudio(chao=True,ceu=('#0d1838','#2c4a7a'),forca=1.0):
    S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.device='CPU';S.cycles.use_denoising=True;S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast'
    W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;W.node_tree.nodes['Background'].inputs[0].default_value=hx('#4562a8');W.node_tree.nodes['Background'].inputs[1].default_value=forca
    def luz(t,loc,alvo,e,cor,tam):
        l=bpy.data.lights.new('l',t);l.energy=e;l.color=hx(cor)[:3]
        if t=='AREA':l.size=tam
        o=bpy.data.objects.new('l',l);o.location=loc;o.rotation_euler=(Vector(alvo)-Vector(loc)).to_track_quat('-Z','Y').to_euler();bpy.context.collection.objects.link(o)
    luz('AREA',(-11,-15,17),(0,0,6),7800,'#ffe2b8',6);luz('AREA',(12,9,14),(0,0,7),5200,'#6fa8ff',5);luz('AREA',(11,-13,5),(0,0,5),2600,'#ffb07a',8)
    if chao:
        bpy.ops.mesh.primitive_plane_add(size=120);m=bpy.data.materials.new('chao_');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=hx('#33496a');b.inputs['Roughness'].default_value=.95;bpy.context.object.data.materials.append(m)
def foto(arq,de,para,lente=60,w=720,h=900,am=48):
    S=bpy.context.scene;c=bpy.data.cameras.new('c');c.lens=lente;o=bpy.data.objects.new('c',c);bpy.context.collection.objects.link(o);o.location=de;o.rotation_euler=(Vector(para)-Vector(de)).to_track_quat('-Z','Y').to_euler();S.camera=o;S.render.resolution_x=w;S.render.resolution_y=h;S.cycles.samples=am;S.render.filepath=arq;bpy.ops.render.render(write_still=True)
