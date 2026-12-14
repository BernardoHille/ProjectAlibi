"""Blender 5.1, run with -b -t 4 -P tools/cast.py. +Y is forward."""
import bpy, math, os
from math import sin,cos,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
mats={}
def mat(k):
    if k not in mats:
        m=bpy.data.materials.new(k)
        m.diffuse_color=(.5,.45,.4,1)
        mats[k]=m
    return mats[k]
def joint(name,pos,parent=None):
    global bone
    o=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(o)
    o.parent=parent
    o.location=pos
    bone=o
    return o
def geo(name,v,f,k):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(v,[],f)
    mesh.update()
    o=bpy.data.objects.new(name,mesh)
    o.parent=bone
    bpy.context.collection.objects.link(o)
    o.data.materials.append(mat(k))
    return o
def ring(name,k,rows,n=8):
    v=[];f=[]
    for z,w,d,*offset in rows:
        x,y=(offset+[0,0])[:2]
        for j in range(n):
            a=(j+.5)*2*pi/n
            v.append((x+w*sin(a),y+d*cos(a),z))
        if len(v)>n:
            for j in range(n):
                a=len(v)-2*n+j;b=len(v)-2*n+(j+1)%n
                f.append((b,a,a+n,b+n))
    f.extend([tuple(range(n)),tuple(reversed(range(len(v)-n,len(v))))])
    return geo(name,v,f,k)
def patch(k,vs,name='seam'):
    a,b,c=vs[:3]
    winding=(b[2]-a[2])*(c[0]-a[0])-(b[0]-a[0])*(c[2]-a[2])
    if winding*sum(v[1] for v in vs)<0: vs=list(reversed(vs))
    return geo(name,vs,[list(range(len(vs)))],k)
def band(k,z,w,d,h,x=0,y=0,name='detail'):
    return ring(name,k,[(z,w,d,x,y),(z+h,w,d,x,y)])
hip=joint('Hip',(0,0,.93))
ring('Seat','pants',[(-.09,.157,.104),(0,.177,.124),(.102,.156,.109)])
band('shoe',.055,.166,.121,.042)
body=joint('Chest',(0,0,.066),hip)
ring('Coat','coat',[(-.056,.18,.146),(.02,.186,.134),(.127,.158,.121),(.295,.209,.147,0,.005),(.394,.225,.132),(.437,.2,.112),(.478,.082,.09)])
ring('Neck','skin',[(.429,.071,.068),(.54,.064,.067,0,.023)])
for s in [-1,1]:
    patch('lapel',[(0,.144,.29),(.084*s,.116,.47),(.144*s,.119,.404),(.101*s,.141,.36),(.121*s,.137,.339),(.009*s,.139,.14)])
    patch('lapel',[(s*.016,-.138,.295),(s*.142,-.106,.387),(s*.154,-.109,.366),(s*.016,-.139,.273)])
    patch('lapel',[(s*.033,-.138,.35),(s*.115,-.125,.369),(s*.089,-.115,.432),(s*.012,-.117,.44)])
    patch('shirt',[(0,.112,.47),(s*.057,.119,.46),(0,.154,.26)])
    patch('trim',[(s*.021,-.127,.316),(s*.167,-.113,.366),(s*.18,-.115,.352),(s*.021,-.133,.303)])
    band('trim',.055,.056,.008,.016,s*.112,.11)
    band('lapel',.425,.059,.057,.013,s*.15,0,'epaulette')
patch('shirt',[(-.093,-.079,.46),(.093,-.079,.46),(.069,-.103,.424),(-.069,-.103,.424)])
band('lapel',.438,.097,.097,.04)
patch("trim",[(-.017,.127,.46),(.017,.127,.46),(.014,.159,.285),(0,.16,.267),(-.014,.159,.285)])
band('gold',.265,.011,.006,.014,0,.139)
head=joint('Head',(0,.019,.516),body)
ring('Face','skin',[(-.022,.048,.049,0,.045),(.002,.075,.079,0,.021),(.071,.092,.103),(.099,.094,.105),(.164,.091,.105),(.209,.069,.075),(.224,.04,.041)],10)
ring('Hair','hair',[(.054,.086,.07,0,-.045),(.133,.102,.099,0,-.017),(.186,.106,.114,0,-.003),(.229,.081,.085,-.014,-.021),(.245,.039,.055,-.009,-.013)],10)
ring('Brim','coat',[(.149,.113,.128),(.217,.115,.127),(.259,.07,.091)])
band('coat',.15,.107,.09,.015,0,.115,'Visor')
ring('Bun','hair',[(.04,.056,.046,0,-.13),(.101,.075,.08,0,-.131),(.164,.044,.042,0,-.122)])
ring('Nose','skin',[(.041,.019,.017,0,.1),(.053,.014,.023,0,.103),(.1,.009,.012,0,.092)],5)
for s in [-1,1]:
    band('skin',.048,.016,.023,.051,s*.092,-.008)
    patch('hair',[(s*.065,.086,.165),(s*.094,.047,.17),(s*.09,.04,.064),(s*.079,.059,.083)])
    patch('hair',[(s*.012,.108,.105),(s*.062,.091,.115),(s*.069,.096,.104),(s*.014,.108,.092)])
    patch('white',[(s*.015,.108,.081),(s*.059,.095,.092),(s*.053,.096,.079),(s*.023,.107,.076)])
    band('shoe',.077,.008,.006,.014,s*.036,.106)
    patch('lip',[(0,.103,.022),(s*.036,.098,.025),(0,.103,.014)])
    patch('shade',[(s*.079,.059,.046),(s*.06,.086,.001),(0,.098,-.02),(s*.062,.072,-.004)])
for s,tag in [(-1,'L'),(1,'R')]:
    arm=joint('Arm'+tag,(.214*s,0,.376),body)
    ring('Sleeve','coat',[(-.311,.062,.067,s*.028,0),(-.243,.065,.068,s*.026),(-.131,.083,.091,s*.015),(.009,.081,.098),(.055,.055,.069,-s*.012)],7)
    band('trim',-.157,.084,.092,.023,s*.015)
    fore=joint('Fore'+tag,(.028*s,0,-.296),arm)
    ring('Cuff','coat',[(-.262,.049,.051),(-.113,.067,.077),(.022,.065,.068)])
    band('shirt',-.277,.047,.05,.025)
    ring('Hand','skin',[(-.397,.033,.043),(-.37,.044,.058),(-.302,.041,.06),(-.261,.033,.042)])
    band('skin',-.361,.022,.028,.063,-s*.025,.042)
    thigh=joint('Thigh'+tag,(s*.101,0,-.02),hip)
    ring('Slacks','pants',[(-.417,.077,.082),(-.335,.082,.086),(-.15,.095,.104),(.021,.093,.116)],8)
    leg=joint('Leg'+tag,(0,0,-.401),thigh)
    ring('Shin','pants',[(-.435,.075,.093),(-.385,.074,.089),(-.35,.078,.08),(-.178,.069,.08,0,-.018),(-.102,.08,.086,0,-.014),(.027,.079,.084)])
    foot=joint('Foot'+tag,(0,0,-.417),leg)
    ring('Oxford','shoe',[(-.086,.075,.152,0,.058),(-.045,.076,.156,0,.06),(-.017,.075,.134,0,.045),(.033,.068,.084)])
    band('sole',-.091,.077,.158,.02,0,.059)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/ator.glb'),export_format='GLB',export_yup=True,export_cameras=False,export_lights=False)
