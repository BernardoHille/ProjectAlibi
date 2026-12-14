"""Build original skinned character meshes and diffuse atlases with Blender 5.1.
Coordinate system: +Y forward, Z up. All dimensions in metres.
Source illustrations for texture projection are in tools/art, outside the Godot import.
"""
import bpy, math, os, sys
from math import sin, cos, pi
from pathlib import Path
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
out=root/'assets/figurino'
out.mkdir(exist_ok=True)
source=root/'tools/art'
maps={}
def textile(name,dims):
    im=bpy.data.images.load(str(source/(name+'.png')))
    im.scale(*dims)
    im.filepath_raw=str(out/(name+'.png'))
    im.file_format='PNG'
    im.save()
    # Retain read-only samples from the small atlases for UV fitting.
    if name in ('agente','uniformes','convidados'):
        import numpy as np
        w,h=dims
        rgba=np.empty(w*h*4,dtype='f')
        im.pixels.foreach_get(rgba)
        rgb=rgba.reshape(h,w,4)[::-1,:,:3]
        delta=rgb.max(axis=2)-rgb.min(axis=2)
        lum=rgb.mean(axis=2)
        gray=(delta<.032)&(lum>.376)&(lum<.502)
        unsafe=gray.copy()
        for dx,dy in ((1,0),(-1,0),(0,-1),(0,1)):
            unsafe|=np.roll(gray,(dy,dx),axis=(0,1))
        maps[name]=unsafe
    bpy.data.images.remove(im)

def fit_uv(tex,uv):
    # Pull outlines away from the neutral background, including the texel
    # beside the silhouette. This moves UVs only, never paints the source.
    if tex not in maps:return uv
    mask=maps[tex]
    h,w=mask.shape
    x,y=int(uv[0]*w),int(uv[1]*h)
    if not (0<=x<w and 0<=y<h) or not mask[y,x]:return uv
    for i in range(1,10):
        for ox in (-i,i):
            if 0<=x+ox<w and not mask[y,x+ox]:
                return ((x+ox+.5)/w,uv[1])
    return uv
# Shirt centre (front/back), y offset in source art, face index.
costumes={
    'civil':('agente',294,756,0,-1),
    'entrega':('uniformes',259,562,0,0),
    'guarda':('uniformes',966,1285,0,1),
    'apoio':('uniformes',254,564,513,7),
    'chefe':('uniformes',966,1286,513,2),
    'cozinha':('convidados',255,561,0,3),
    'visita':('convidados',961,1283,0,4),
    'preso':('convidados',254,564,514,5),
    'alvo':('convidados',962,1285,514,6)}
def make_rig():
    global arm
    rig=bpy.data.armatures.new('Corpo')
    arm=bpy.data.objects.new('Esqueleto',rig)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active=arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    def bone(name,a,b,parent=None):
        ob=rig.edit_bones.new(name)
        ob.head=a
        ob.tail=b
        if parent:ob.parent=rig.edit_bones[parent]
    bone('Hips',(0,0,.937),(0,0,1.056))
    bone('Spine',(0,0,1.056),(0,0,1.501),'Hips')
    bone('Head',(0,.015,1.512),(0,.015,1.759),'Spine')
    for s,k in [(-1,'Left'),(1,'Right')]:
        bone(k+'Arm',(s*.21,0,1.461),(s*.251,0,1.146),'Spine')
        bone(k+'ForeArm',(s*.251,0,1.146),(s*.266,0,.895),k+'Arm')
        bone(k+'Hand',(s*.266,0,.895),(s*.266,.01,.737),k+'ForeArm')
        bone(k+'UpLeg',(s*.095,0,.954),(s*.11,.018,.531),'Hips')
        bone(k+'Leg',(s*.11,.018,.531),(s*.122,0,.095),k+'UpLeg')
        bone(k+'Foot',(s*.122,0,.095),(s*.122,.137,.032),k+'Leg')
    bpy.ops.object.mode_set(mode='OBJECT')
def geom(name,verts,faces,uvs,groups,tex,smooth=True):
    m=bpy.data.meshes.new(name)
    m.from_pydata(verts,[],faces)
    m.update()
    obj=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(obj)
    obj.parent=arm
    obj.modifiers.new('Rig','ARMATURE').object=arm
    layer=m.uv_layers.new()
    dim=(1254,1254) if tex=='rostos' else (1536,1024)
    assert len(m.polygons)==len(uvs)
    for p,fr in zip(m.polygons,uvs):
        p.use_smooth=smooth
        for ix,uv in zip(p.loop_indices,fr):
            a,b=uv[0]/dim[0],uv[1]/dim[1]
            if name.endswith(('Manga','Sapato','Calca','Mao','Polegar')):
                a,b=fit_uv(tex,(a,b))
            layer.data[ix].uv=(a,1-b)
    if tex not in materials:
        materials[tex]=bpy.data.materials.new(tex)
    obj.data.materials.append(materials[tex])
    for i,d in enumerate(groups):
        if isinstance(d,str):d={d:1}
        for k,w in d.items():
            grp=obj.vertex_groups.get(k) or obj.vertex_groups.new(name=k)
            grp.add([i],w,'REPLACE')
    return obj

def lathe(name,rows,uvmap,tex,n=8,adjust=None,smooth=True):
    pts=[];groups=[];faces=[];uvs=[]
    for r,row in enumerate(rows):
        z,w,d,x,y,g=row[:6]
        for j in range(n):
            a=j*2*pi/n
            v=[x+w*sin(a),y+d*cos(a),z]
            if adjust:v=adjust(v,r,a)
            pts.append(v)
            groups.append(g)
    for r in range(len(rows)-1):
        for j in range(n):
            inds=[(j+1)%n,j,j+n,(j+1)%n+n]
            a=(j+.5)*2*pi/n
            faces.append([r*n+i for i in inds])
            uvs.append([uvmap(rows[r+i//n],i%n*2*pi/n,a) for i in inds])
    # End rings buried in adjacent sections (belt, trousers, cuffs, neck).
    # Leave exterior rims and the underside of the sole closed.
    hidden_top=name.endswith(('Manga','Mao','Sapato','Calca')) or name in ('Pescoco','Quadril')
    hidden_base=name in ('Pescoco','Nuca') or name.endswith('Calca')
    for ri,sgn in [(0,1),(len(rows)-1,-1)]:
        if (ri==0 and hidden_base) or (ri>0 and hidden_top):continue
        indices=list(range(n))[::sgn]
        faces.append([ri*n+i for i in indices])
        uvs.append([uvmap(rows[ri],i*2*pi/n,pi) for i in indices])
    return geom(name,pts,faces,uvs,groups,tex,smooth)

def mix(a,b,x):return {a:1-x,b:x}
def suit(style):
    global female
    tex,cf,cb,yoff,portrait=costumes[style]
    hero=style=='civil'
    lady=style in ('visita','cozinha')
    female=lady
    corp=style in ('alvo','cozinha')
    w=1.12 if corp else .895 if style=='visita' else 1.
    d=1.17 if corp else .93 if style=='visita' else 1.
    def cloth(row,a,side):
        orig=cf if cos(side)>0 else cb
        sign=-1 if cos(side)>0 else 1
        u,v,mid=row[6:9]
        return orig+sign*(mid+u*sin(a)),yoff+v
    def band(z,width,depth,x,y,wgt,u,v,mid=0):
        return (z,width,depth,x,y,wgt,u,v,mid)
    jacket=[]
    hem={'guarda':1.01,'chefe':.868,'visita':.91,'alvo':.845,'preso':.899,'cozinha':.85}.get(style,.957)
    base={'guarda':219,'chefe':263,'visita':247,'alvo':268,'preso':258,'cozinha':259,'apoio':218}.get(style,234)
    width=56 if style in ('alvo','chefe','visita','cozinha') else 45
    if hero:base=410
    for z,x,y,f,coord,w0 in [
        (hem,.184,.146,0.,base,89 if hero else width),
        (hem+.049,.192,.14,.06,381 if hero else base-13,92 if hero else width-2),
        (max(hem+.086,1.099),.184,.136,.29,351 if hero else 189,95 if hero else 44),
        (1.21,.174,.13,.87,289 if hero else 163,91 if hero else 43),
        (1.355,.197,.148,1.,222 if hero else 127,98 if hero else 47),
        (1.461,.221,.127,1.,182 if hero else 104,110 if hero else 53),
        (1.507,.162,.106,1.,162 if hero else 96,80 if hero else 39),
        (1.534,.082,.095,1.,138 if hero else 81,39 if hero else 19)]:
        jacket.append(band(z,x*w,y*d,0,.001,mix('Hips','Spine',f),w0,coord))
    lathe('Blusao',jacket,cloth,tex,12)
    if hero:
        lathe('Gola',[
           band(1.461,.109,.099,0,.005,'Spine',59,172),
           band(1.482,.117,.107,0,.004,'Spine',53,151),
           band(1.542,.109,.103,0,0,'Spine',51,135),
           band(1.568,.094,.093,0,0,'Spine',31,123)],
           cloth,tex,10,lambda v,i,a:(v[0],v[1],v[2]-max(0,cos(a))**2*.073))
    lathe('Quadril',[
        band(.842,.147,.101,0,-.013,'Hips',78 if hero else 44,522 if hero else 260),
        band(.91,.179,.12,0,-.012,'Hips',91 if hero else 47,459 if hero else 241),
        band(1.035,.158,.11,0,0,'Hips',82 if hero else 41,420 if hero else 221)],cloth,tex,10)
    # Sleeves and trouser legs use separately fitted projections.
    for s,k in [(-1,'Left'),(1,'Right')]:
        hand=k+'Hand';fore=k+'ForeArm';upper=k+'Arm'
        rows=[]
        for z,x,dep,c,wt,u,v,m,uh,vh,mh in [
          (.888,.042,.048,.268,mix(fore,hand,.2),6,242,101,11,442,184),
          (.937,.046,.05,.268,fore,11,231,101,13,428,176),
          (.976,.057,.064,.267,fore,12,220,96,21,408,168),
          (1.064,.064,.074,.26,fore,13,196,88,24,365,152),
          (1.135,.06,.073,.251,mix(upper,fore,.62),12,180,81,25,327,143),
          (1.188,.068,.076,.245,mix(upper,fore,.18),13,165,76,25,307,135),
          (1.324,.077,.085,.229,upper,13,133,64,25,247,114),
          (1.429,.077,.09,.206,mix(upper,'Spine',.18),10,115,56,15,197,103),
          (1.474,.052,.064,.19,mix(upper,'Spine',.55),6,108,52,9,184,103),
          (1.491,.027,.032,.183,'Spine',4,104,48,5,179,105)]:
            r=.91 if lady else 1.
            rows.append(band(z,x*r,dep*r,s*(c+(.017 if corp else -.013 if lady else 0)),0,wt,uh if hero else u,vh if hero else v,s*(mh if hero else m)))
        lathe(k+'Manga',rows,cloth,tex,8)
        x=s*(.267+(.017 if corp else -.013 if lady else 0))
        rows=[band(z,dx,dy,x,y,hand,uu if hero else u,vv if hero else v,s*(mm if hero else mid)) for z,dx,dy,y,u,v,mid,uu,vv,mm in [
          (.735,.016,.026,-.008,2,286,108,4,531,196),(.758,.028,.044,.001,4,280,109,7,515,196),
          (.819,.034,.054,.004,6,266,106,11,490,189),(.868,.029,.041,0.,5,254,102,12,461,184),
          (.909,.028,.035,0.,5,246,101,9,452,181)]]
        lathe(k+'Mao',rows,cloth,tex,6)
        lathe(k+'Polegar',[band(.784,.013,.012,x-s*.024,.046,hand,3 if not hero else 6,267 if not hero else 481,s*(102 if not hero else 189)),
            band(.824,.018,.023,x-s*.022,.046,hand,4 if not hero else 6,259 if not hero else 465,s*(104 if not hero else 189)),
            band(.855,.014,.018,x-s*.01,.022,hand,4 if not hero else 6,255 if not hero else 464,s*(103 if not hero else 186))],cloth,tex,4)
        thigh=k+'UpLeg';leg=k+'Leg';foot=k+'Foot'
        rows=[]
        for z,dx,dy,c,y,weight,u,v,mid,uu,vv,mm in [
          (.091,.073,.09,.122,.004,leg,16,471,42,24,946,76),
          (.115,.082,.095,.122,.004,leg,18,461,42,27,924,76),
          (.157,.075,.087,.121,0.,leg,18,449,41,28,902,75),
          (.29,.073,.084,.119,-.01,leg,17,413,39,29,819,71),
          (.446,.079,.085,.115,.002,leg,18,363,35,31,713,64),
          (.518,.079,.085,.11,.015,mix(thigh,leg,.61),18,333,31,32,661,59),
          (.577,.083,.086,.107,.01,mix(thigh,leg,.09),18,314,29,36,602,56),
          (.746,.091,.096,.103,0.,thigh,21,281,28,43,528,52),
          (.884,.098,.111,.094,-.006,mix(thigh,'Hips',.14),20,250,26,41,466,51),
          (.984,.087,.107,.088,0,mix(thigh,'Hips',.79),18,238,24,41,419,49)]:
            rows.append(band(z,dx,dy,s*c,y,weight,uu if hero else u,vv if hero else v,s*(mm if hero else mid)))
        lathe(k+'Calca',rows[:3]+rows[4:],cloth,tex,8)
        rows=[band(z,dx,dep,s*.122,y,foot,24 if hero else 14,yy if hero else v,s*(81 if hero else 45)) for z,dx,dep,y,v,yy in [
            (.005,.073,.145,.061,497,998),(.027,.075,.153,.062,493,990),(.06,.072,.149,.059,488,975),
            (.078,.071,.129,.045,483,965),(.121,.056,.082,0,479,957)]]
        lathe(k+'Sapato',rows,cloth,tex,8, smooth=False)
    if style=='cozinha':
        apron=[]
        for i,(z,wid,dep,uvy) in enumerate([(.604,.243,.143,344),(.855,.204,.148,269),(1.083,.196,.17,196)]):
            apron.append(band(z,wid,dep,0,.036,'Hips',60-i*8,uvy))
        lathe('Avental',apron,cloth,tex,10)
# Each face is unwrapped from brow to jaw, plus side and occipital projections.
def sculpt(style,portrait):
    top=[(219,194,16,348,110),(628,188,14,347,108),(1041,179,25,346,107),
        (217,611,472,748,98),(642,594,452,733,98),(1046,596,444,745,104),
        (224,1003,854,1167,115),(629,1022,850,1173,109),(1045,1015,850,1187,108)]
    hero=portrait<0
    xf,ye,yt,yb,fw=(1260,191,10,358,125) if hero else top[portrait]
    text='agente' if hero else 'rostos'
    body,cf,cb,off,normal=costumes[style]
    w=.943 if female else (1.052 if style=='alvo' else 1.)
    def headmap(row,a,side):
        _,_,_,_,_,_,f,rx,*_=row
        if cos(side)<-.001 and hero:
            return 755+sin(a)*rx*43,14+min(1.,max(0.,f+.045))*90
        return xf-fw*rx*sin(a),yt+(ye-yt)*(f/.53) if f<=.53 else ye+(yb-ye)*(f-.53)/.47
    levels=[
    (1.559,.043,.047,.059,1.,.42),(1.581,.066,.076,.033,.917,.61),
    (1.609,.076,.092,.021,.795,.736),(1.633,.083,.099,.018,.704,.815),
    (1.658,.089,.106,.009,.603,.88),(1.675,.089,.104,.01,.535,.91),
    (1.699,.092,.106,.011,.447,.934),(1.742,.095,.106,.008,.279,.952),
    (1.773,.088,.1,.003,.138,.87),(1.797,.061,.076,-.003,.062,.599),
    (1.807,.032,.042,-.005,.04,.346)]
    def reshape(v,r,a):
        delta=min(a,2*pi-a)
        if delta<.03:
            v[1]+=[.003,.006,.006,.028,.014,.008,.002,0,0,0,0][r]
        if r==0 and cos(a)<0:v[2]+=.024
        if cos(a)<0 and r in [6,7,8]:v[1]-=.014
        return v
    def front(row,a,side):
        if not hero and cos(side)<0:return (xf-fw*.8,ye+6)
        return headmap(row,a,side)
    lathe('Rosto',[(z,rx*w,dep,0,cy,'Head',f,sw) for z,rx,dep,cy,f,sw in levels],
        front,text,16,reshape)
    # Avoid projecting a second face onto the back of an NPC. Rear hair and ears have their own islands.
    def nape(row,a,side):
        z=row[0]
        t=min(1.,max(0.,(1.807-z)/.199))
        if hero:return 755+sin(a)*row[1]*401,22+82*t
        return cb+sin(a)*row[1]*(179 if portrait!=4 else 281),off+17+40*t
    def cut(v,r,a):
        if cos(a)>0:
            v[1]=min(v[1],.004)
        v[2]+=max(0,cos(a))*.026
        return v
    radius=.837 if style in ('guarda','entrega') else (1.25 if portrait==4 else 1.)
    lathe('Nuca',[(z,rx*radius*w,dep*radius,0,cy,'Head') for z,rx,dep,cy in [
        (1.621 if portrait!=4 else 1.529,.072,.063,-.037),
        (1.664,.1,.095,-.02),(1.733,.102,.103,-.017),(1.774,.092,.087,-.023),
        (1.798,.063,.072,-.016)]],nape,'agente' if hero else body,12,cut)
    def profile(row,a,side):
        return (xf-fw*.836+sin(a)*9,ye+(1.674-row[0])*1060)
    for s in [-1,1]:
        lathe('Orelha',[(1.625,.01,.013,s*.086*w,.003,'Head'),
            (1.653,.013,.021,s*.09*w,.002,'Head'),(1.676,.01,.013,s*.089*w,.002,'Head')],profile,text,5)
        if hero:
            # Sideburn and brushed-back grey temple. Projected from the profile.
            xv=[(.017,1.665,.094),(.061,1.703,.078),(.028,1.752,.095),(-.03,1.762,.1),(-.064,1.704,.089),(-.031,1.679,.102)]
            face=[0,1,2,3,4,5] if s>0 else [5,4,3,2,1,0]
            uv=[(1254,723),(1203,650),(1230,581),(1322,566),(1390,648),(1337,683)]
            geom('Têmpora',[(x*s,y,z) for y,z,x in xv],[face],[[uv[i] for i in face]],['Head']*6,text)
    def throat(row,a,side):
        return (xf+sin(a)*fw*.46, yb+(.27 if hero else .177)*(ye-yt)*max(.065,min(1.,(1.596-row[0])*11.)))
    lathe('Pescoco',[(1.481,.092,.088,0,.008,'Spine'),(1.539,.067,.067,0,.012,mix('Spine','Head',.4)),(1.562,.061,.066,0,.018,mix('Spine','Head',.7)),
        (1.596,.067,.074,0,.021,'Head'),(1.624,.056,.074,0,.012,'Head')],throat,text,8)
    if style in ('guarda','entrega'):
        def cap(row,a,side):
            u=259 if style=='entrega' else 966
            b=562 if style=='entrega' else 1285
            if cos(side)>0:return u-17*sin(a),row[6]
            return b+18*sin(a),row[6]
        lathe('Bone',[(1.7,.115,.134,0,0,'Head',26),(1.756,.119,.131,0,0,'Head',17),(1.796,.098,.119,0,0,'Head',12),
            (1.815,.045,.058,0,0,'Head',11)],cap,'uniformes',10)
        lathe('Aba',[(1.703,.103,.069,0,.103,'Head',26),(1.713,.107,.075,0,.103,'Head',22)],cap,'uniformes',8,
            lambda v,r,a:(v[0],v[1],v[2]-.027*max(cos(a),0)),False)
    if portrait==3:
        lathe('Coque',[(1.732,.062,.057,0,-.073,'Head'),(1.792,.084,.077,0,-.071,'Head'),
            (1.842,.051,.051,0,-.067,'Head')],nape,body,10)

def export(name,style,portrait):
    global materials
    bpy.ops.wm.read_factory_settings(use_empty=True)
    materials={}
    make_rig()
    suit(style)
    sculpt(style,portrait)
    bpy.ops.object.select_all(action='DESELECT')
    objects=[o for o in bpy.context.scene.objects if o.type=='MESH']
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.join()
    obj=bpy.context.view_layer.objects.active
    obj.name='Corpo_'+name
    obj.data.calc_loop_triangles()
    print('CAST',name,len(obj.data.loop_triangles),'triangles')
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_yup=True,
        export_animations=False,export_texcoords=True,export_skins=True,export_cameras=False,export_lights=False)
if __name__=='__main__':
    for n,dim in [('agente',(512,342)),('uniformes',(768,512)),('convidados',(768,512)),('rostos',(384,384)),('materiais',(384,384)),('nono',(256,128)),('instituto',(384,256)),('detalhes',(384,384))]:
        textile(n,dim)
    for style,data in costumes.items():export(style,style,data[4])
    export('entregador','entrega',-1)
    export('tecnico','apoio',-1)
    export('nilo','guarda',7)
    export('ivo','guarda',8)
