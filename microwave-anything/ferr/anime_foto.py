import cena,anime,bpy,math
cena.limpa();O=cena.monta(anime.tudo())
for i,(n,o) in enumerate(O.items()):o.location=((i-1)*2.9,0,0);o.rotation_euler=(0,0,(i-1)*-.10)
cena.estudio(forca=1.9);S=bpy.context.scene;S.view_settings.view_transform='Standard';S.view_settings.look='None';S.view_settings.exposure=-.75;S.world.node_tree.nodes['Background'].inputs[0].default_value=cena.hx('#b9c8ff')
for o in bpy.data.objects:
    if o.type=='LIGHT':o.data.energy*=.42
cena.foto('/tmp/anime.png',(0,-17,3.1),(0,0,1.72),62,w=1400,h=720,am=40)
