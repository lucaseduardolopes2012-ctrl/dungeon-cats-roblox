# foto do modelo ja com as texturas gravadas. uso: confere.py nome [exporta]
import sys,bpy,cena,json,os
n=sys.argv[1];bpy.ops.wm.open_mainfile(filepath=f'/tmp/{n}.blend');O=os.path.abspath(os.path.dirname(__file__)+'/..')+'/modelos/'
if 'exporta' in sys.argv:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=O+n+'.glb',export_format='GLB',use_selection=True,export_image_format='JPEG',export_image_quality=90,export_yup=True);print('KB',os.path.getsize(O+n+'.glb')//1024)
cena.estudio();cena.foto(f'/tmp/a_{n}.png',*dict(gigante=((-8.5,-24,8.0),(0,0,6.1),50),caranguejo=((8,-34,9.),(-.8,-.8,6.0),40))[n],w=860,h=860,am=32)
