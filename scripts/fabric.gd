extends Node3D
## Static kit. Bake triangles per spatial cell and material, collision kept independent.

const TAU_STEP := TAU / 8.0
var batches := {}
var materials := {}
var bodies := {}
var rng := RandomNumberGenerator.new()
var lights: Array[OmniLight3D] = []
var volumes: Array[FogVolume] = []
var points := {}
var blockers: Array[Rect2] = []
var columns: Array[Vector2] = []

const TILE_INFO:={
	"pedra":[0,.87,.872,.53,1.33],"madeira":[1,.96,.39,.386,1.81],
	"cimento":[2,.62,.02,.136,1.96],"muro":[3,.75,.06,.39,1.28],
	"tapete":[4,.56,.0,1.,1.22],"couro":[5,.875,.417,.72,1.49],
	"azulejo":[6,1.34,.39,1.,1.15],"pista":[7,.628,.18,.1,1.49],
	"grama":[8,.927,.0,.68,1.374]
}

func material(key:String) -> Material:
	if materials.has(key): return materials[key]
	if key in TILE_INFO:
		var tile:=ShaderMaterial.new()
		tile.shader=preload("res://shaders/patrimonio.gdshader")
		tile.set_shader_parameter("sheet",preload("res://assets/figurino/materiais.png"))
		var names:=["tile","pitch","gloss","pigment","value"]
		for i in 5: tile.set_shader_parameter(names[i],TILE_INFO[key][i])
		materials[key]=tile
		return tile
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.82
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if key == "light":
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.emission_enabled = true
		m.emission = Color("ffbf75")
		m.emission_energy_multiplier = 2.4
	elif key in ["hardware","furnishing"]:
		m.albedo_texture=preload("res://assets/figurino/detalhes.png")
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.metallic=.21 if key=="hardware" else .012
		m.roughness=.58 if key=="hardware" else .789
	elif key == "metal":
		m.metallic = 0.57
		m.roughness = 0.32
	elif key == "glass":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1,1,1,0.13)
		m.roughness = 0.08
	elif key != "":
		m.albedo_texture = load("res://assets/"+key+".png")
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
		if key == "pedra": m.roughness = 0.29
	materials[key] = m
	return m

func surface(p:Vector3, key:String) -> SurfaceTool:
	var id := "%d,%d,%d/" % [floori(p.x/18),floori(p.y/9),floori(p.z/18)] + key
	if not batches.has(id):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(material(key))
		batches[id] = st
	return batches[id]

func finish() -> void:
	for id:String in batches:
		var st:SurfaceTool = batches[id]
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		if id.ends_with("glass") or id.ends_with("light"): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	batches.clear()

func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color,scale_uv:float=0.62) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n == Vector3.ZERO: return
	var axis := n.abs().max_axis_index()
	st.set_normal(n)
	st.set_color(col)
	for v:Vector3 in ([a,b,c] if c==d else [a,b,c,a,c,d]):
		st.set_uv((Vector2(v.z,v.y) if axis==0 else Vector2(v.x,v.z if axis==1 else v.y))*scale_uv)
		st.add_vertex(v)

func solid(p:Vector3,size:Vector3,rot:Vector3=Vector3.ZERO,layer:int=1) -> StaticBody3D:
	var key := Vector3i(floori(p.x/12),layer,floori(p.z/12))
	if not bodies.has(key):
		var body := StaticBody3D.new()
		add_child(body)
		body.collision_layer = layer
		bodies[key]=body
	var obj:StaticBody3D = bodies[key]
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	obj.add_child(cs)
	cs.position=p
	cs.rotation=rot
	if size.y>0.36 and rot==Vector3.ZERO and layer==1:
		blockers.append(Rect2(p.x-size.x/2,p.z-size.z/2,size.x,size.z))
	return obj

func box(p:Vector3,size:Vector3,hue:String,key:String="",collide:bool=false,angle:float=0.0) -> void:
	var basis := Basis(Vector3.UP,angle)
	var a := basis.x*size.x*0.5
	var b := basis.y*size.y*0.5
	var c := basis.z*size.z*0.5
	var st := surface(p,key)
	var col := Color(hue)
	for s:float in [-1.,1.]:
		var u := a*s
		var w := c*s
		face(st,p+u-b-w,p+u-b+w,p+u+b+w,p+u+b-w,col)
		face(st,p-u-b+w,p-u+b+w,p+u+b+w,p+u-b+w,col)
		face(st,p-a+b*s-w,p+a+b*s-w,p+a+b*s+w,p-a+b*s+w,col)
	if collide: solid(p,size,Vector3(0,angle,0))

func block(x:float,y:float,z:float,w:float,h:float,d:float,hue:String,key:String="cimento",hit:bool=true) -> void:
	box(Vector3(x,y+h*.5,z),Vector3(w,h,d),hue,key,hit)

func rod(a:Vector3,b:Vector3,r:float,r2:float,hue:String,n:int=8,key:String="") -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.UP if absf(axis.y)<.94 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var st := surface(a,key)
	var col := Color(hue)
	for i in n:
		var ang := TAU*i/n
		var ang2 := TAU*(i+1)/n
		var e := u*cos(ang)+v*sin(ang)
		var f := u*cos(ang2)+v*sin(ang2)
		face(st,a+e*r,b+e*r2,b+f*r2,a+f*r,col)
		face(st,a,a+e*r,a+f*r,a+f*r,col)
		if r2>0: face(st,b,b+f*r2,b+e*r2,b+e*r2,col)

func pot(p:Vector3,h:float,r:float,r2:float,color:String,n:int=8,key:String="") -> void:
	rod(p,p+Vector3.UP*h,r,r2,color,n,key)

func sign_at(pos:Vector3,title:String,size:float=0.003,angle:float=0.,color:String="ffedbf") -> Label3D:
	var l := Label3D.new()
	add_child(l)
	l.position=pos
	l.rotation.y=angle
	l.text=title
	l.double_sided=false
	l.pixel_size=size
	l.font_size=52
	l.outline_size=0
	l.modulate=Color(color)
	l.alpha_cut=Label3D.ALPHA_CUT_DISCARD
	return l

func lamp(p:Vector3,c:String="ffb462",power:float=2.0,reach:float=5.) -> OmniLight3D:
	var l := OmniLight3D.new()
	add_child(l)
	l.position=p
	l.light_color=Color(c)
	l.light_energy=power
	l.omni_range=reach
	l.omni_attenuation=1.2
	l.light_volumetric_fog_energy=.23
	l.set_meta("power",power)
	lights.append(l)
	return l

func item(id:String,p:Vector3,prompt:String) -> void:
	points[id] = [p,prompt]

func advert(p:Vector3,extent:Vector2,angle:float) -> MeshInstance3D:
	var decal:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=extent
	var ink:=StandardMaterial3D.new()
	ink.albedo_texture=preload("res://assets/figurino/nono.png")
	ink.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	ink.roughness=.73
	quad.material=ink
	decal.mesh=quad
	decal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(decal)
	decal.position=p
	decal.rotation.y=angle
	return decal

enum Paint { GRILLE, FRIDGE, CABINET, BOOKS, CANE, LEATHER, RADIO, ALBUM, LINEN }

## Small details on a shared atlas, batched like the building instead of separate decals.
func inset(p:Vector3,w:float,h:float,tile:Paint,yaw:float=0.,pitch:float=0.,tint:String="ffffff",cut:Rect2=Rect2(0,0,1,1)) -> void:
	var basis:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)
	var a:=basis.x*w*.5
	var b:=basis.y*h*.5
	var mat:="hardware" if tile in [Paint.GRILLE,Paint.FRIDGE] else "furnishing"
	var st:=surface(p,mat)
	st.set_normal(basis.z)
	st.set_color(Color(tint))
	var corners:=[p-a+b,p+a+b,p+a-b,p-a-b]
	var uv:=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
	var origin:=Vector2(tile%3,floorf(float(tile)/3.))
	for i:int in [0,1,2,0,2,3]:
		var local:Vector2=cut.position+uv[i]*cut.size
		st.set_uv((origin+Vector2.ONE*.012+local*.976)/3.)
		st.add_vertex(corners[i])

func transistor(p:Vector3,yaw:float=0.) -> void:
	var axis:=Basis(Vector3.UP,yaw)
	box(p+Vector3.UP*.134,Vector3(.418,.268,.157),"804428","madeira",false,yaw)
	inset(p+Vector3.UP*.134+axis.z*.081,.398,.254,Paint.RADIO,yaw)
	rod(p+Vector3.UP*.267-axis.x*.142,p+Vector3.UP*.539-axis.x*.278,.008,.003,"d6d0aa",5,"metal")
