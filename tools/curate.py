"""Build a temporary preview library with Blender 5.1+
blender -b --factory-startup --disable-autoexec -t 4 -P tools/curate.py
All source reads are non-destructive. Only tools/install_art.py selects game assets.
"""
import bpy,json,sys,re,math,shutil
from pathlib import Path
from mathutils import Vector,Matrix
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from select_assets import cache,library,classic,kitchen,street,urban,retro
out=cache/'models'
out.mkdir(exist_ok=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
catalog={}
def wanted(group):return not args or group in args
def read(f):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if f.suffix=='.blend':
        with bpy.data.libraries.load(str(f)) as (a,b): b.objects=a.objects
        for o in b.objects:
            if o: bpy.context.scene.collection.objects.link(o)
    elif f.suffix=='.obj':
        bpy.ops.wm.obj_import(filepath=str(f))
    else:
        bpy.ops.import_scene.fbx(filepath=str(f),use_anim=False)
    bpy.context.view_layer.update()
    return [o for o in bpy.context.scene.objects if o.type=='MESH']
def new_mat(im,cut=False):
    m=bpy.data.materials.new(Path(im.name).stem)
    m.use_nodes=True
    tree=m.node_tree
    shader=tree.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=.83
    tex=tree.nodes.new('ShaderNodeTexImage')
    tex.image=im
    tex.interpolation='Closest'
    tree.links.new(tex.outputs['Color'],shader.inputs['Base Color'])
    if cut:tree.links.new(tex.outputs['Alpha'],shader.inputs['Alpha'])
    return m
def assets(folder):
    return {p.name.lower():p for p in folder.rglob('*') if p.suffix.lower() in ('.jpg','.png','.jpeg')}
def fix(name,obs,texs,override=None,cut=False):
    lookup={}
    for o in obs:
        for s in o.material_slots:
            m=s.material
            if not m: continue
            old=next((n.image for n in m.node_tree.nodes if n.type=='TEX_IMAGE' and n.image),None) if m.node_tree else None
            if m not in lookup:
                if override:img=bpy.data.images.load(str(override),check_existing=True)
                elif old and old.packed_file:img=old
                else:
                    tag=Path(old.filepath).name.lower() if old else ''
                    file=texs.get(tag) or texs.get(m.name.lower()+'.png') or texs.get(m.name.lower()+'.jpg')
                    if not file:
                        print('MISSING',name,m.name,tag)
                        return False
                    img=bpy.data.images.load(str(file),check_existing=True)
                if not img.size[0]:print('BROKEN',name,img.name);return False
                lookup[m]=new_mat(img,cut)
            s.material=lookup[m]
        if not o.material_slots and override:
            im=bpy.data.images.load(str(override),check_existing=True)
            o.data.materials.append(new_mat(im,cut))
    return True
def output(group,name,obs,texs,override=None,cut=False,pose=False,spin=0):
    if not obs:print('NONE',name);return
    bpy.ops.object.select_all(action='DESELECT')
    if not fix(name,obs,texs,override,cut):return
    for o in obs:
        o.hide_viewport=False
        o.hide_select=False
        o.hide_set(False)
        o.select_set(True)
    bpy.context.view_layer.objects.active=obs[0]
    if pose:
        for o in bpy.context.scene.objects:
            if o.type=='ARMATURE':
                o.select_set(True)
                for bone in o.data.bones:bone.name=bone.name.split(':')[-1]
    else:
        bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
        # Applied mesh transforms keep dimensions predictable even for old FBX scenes.
        for o in obs:
            if spin:o.matrix_world=Matrix.Rotation(math.radians(spin),4,'X')@o.matrix_world
        bpy.context.view_layer.update()
        verts=[o.matrix_world@v.co for o in obs for v in o.data.vertices]
        if not verts:return
        vmin=Vector(min(v[i] for v in verts) for i in range(3))
        vmax=Vector(max(v[i] for v in verts) for i in range(3))
        offset=(vmin+vmax)*.5
        offset.z=vmin.z
        for o in obs:
            if o.data.users>1:o.data=o.data.copy()
            o.data.transform(Matrix.Translation(-offset)@o.matrix_world)
            o.matrix_world=Matrix.Identity(4)
        bpy.context.view_layer.update()
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',
       use_selection=True,export_animations=False,export_cameras=False,export_lights=False,
       export_skins=pose,export_texcoords=True,export_yup=True,export_image_format='AUTO',
       export_apply=not pose,export_extras=False,export_keep_originals=False)
    catalog[name]=group
    print('DONE',name,flush=True)
def single(group,kind,chosen):
    texs=assets(cache/group)
    for f in sorted((cache/group).rglob('*.'+kind)):
        if f.stem not in chosen:continue
        name=f.stem.replace(' ','_').lower()
        obs=read(f)
        if name=='guard_rail':obs=[o for o in obs if o.name=='Guardrail']
        override=texs.get(f.stem.lower()+'.png') if group!='classic' else None
        output(group,name,obs,texs,override,name.startswith(('bush','sapling')),False,90 if name.startswith('book_') else 0)
if wanted('classic'):single('classic','blend',classic)
if wanted('retro'):single('retro','fbx',retro)
if wanted('street'):single('street','fbx',street)
if wanted('auto'):
    texs=assets(cache/'auto')
    for f in sorted((cache/'auto').rglob('*.obj')):
        name=f.stem.lower()
        if name=='wheel':continue
        skin={'car':'car_gray','car2':'car2_black','car4':'car4_lightgrey','car5':'car5_grey','car7':'car7_green','car8':'car8_grey'}.get(name,name)
        output('auto',name,read(f),texs,texs[skin+'.png'])
for group in ['urban','kitchen']:
    if wanted(group):
        for f in sorted((cache/group).rglob('*.glb')):
            name=f.stem.lower()
            shutil.copyfile(f,out/(name+'.glb'))
            catalog[name]=group
sets={
'loft':'Orange Papaya Pineapple Banana Mango Coconut Watermelon Onion Apple Flour Rice Water Sauce Broom Basket Coffee_maker Soap_powder Plants TV Video_player Control Magazine Book',
'farm':'Phone Desk_lamp Alarm_clock Books Armchair Plate_food Flan Box_strawberries Bottle Ceiling_Fan Ceiling_Fan_Blades',
'trip':'Backpack Water Cup Antiseptic sleeping_bag',
'home':'Plants_01 NaturePlants Tree_01 Tree_001 Flowers plants_flowers_010 Toolbox Tool_Cabinet hose Paint_pot Washing_machine Gadgets Watering_can Mower',
'more':'Ar2 Ar3 Ar4 Ar5 Ar6 Ar7 Ar8 Ar9 Ar10 Ar12 Ar14 Ar16 Ar18 Ar19 Ar20 Ar21 Ar22',
'dori':'guitar keyboard mouse monitor parlant radio bag backpack clothbag blender?XD',
'sov':'cup radio kittle tv jar_of_tomato jar_of_pickles'}
for group,selection in sets.items():
    if not wanted(group):continue
    f=library/'itchiosovpack1.blend' if group=='sov' else (library/'DoriHome.fbx' if group=='dori' else next((cache/group).rglob('*.fbx')))
    all_objs=read(f)
    texs=assets(library if group in ('sov','dori') else cache/group)
    groups={o.name.replace(' ','_'):o for o in all_objs}
    for n in selection.split():
        name=group+'_'+n.lower().replace('?','_')
        if n not in groups:print('NONE',name);continue
        cut=group=='more' or n.startswith(('Plants','plants','Tree','Nature','Flowers'))
        output(group,name,[groups[n]],texs,cut=cut)
if wanted('people'):
    texs=assets(cache/'people')
    for f in sorted((cache/'people').rglob('*.fbx')):
        name='npc_'+('f' if 'Female' in f.name else 'm')+re.search(r'\d\d',f.stem).group()
        img=texs.get(f.stem.lower()+'.png')
        if not img:print('NONE',name);continue
        output('people',name,read(f),texs,img,pose=True)
file=cache/'preview.json'
if args and file.exists():
    prior=json.loads(file.read_text())
    prior.update(catalog)
    catalog=prior
file.write_text(json.dumps(catalog,indent=2))
print('CATALOG',len(catalog))
