extends CharacterBody3D

const MODEL = preload("res://assets/ator.glb")
const LOOKS := {
	"civil":["272635","1d1e29","443842","eee2bf","14121a","292535"],
	"entrega":["a62423","262e3b","761e22","fff1c9","322326","f6c562"],
	"guarda":["334756","202534","1a2732","87a6ad","241a1a","c59446"],
	"chefe":["171f27","161d22","2f333d","d3d5ce","62564a","bd914b"],
	"cozinha":["ece1c4","414856","b7aa8d","fffce3","aca299","692a22"],
	"alvo":["ddd2b2","654736","f4e7c8","9c4834","716356","bb914b"],
	"preso":["598281","303c4c","404e58","bfbca9","362629","304c4d"],
	"visita":["672740","372633","97475b","dfb97e","2c1b19","e6a048"],
	"motorista":["5b6174","262834","343a4c","ffffff","281916","282d39"],
	"apoio":["377474","29383a","236666","d3d5ce","281916","e59540"]}
var rig:Node3D
var joints:Dictionary
var outfit:String
var who:String
var shade:String
var phase := 0.
var walking := 0.
var duck := 0.
var down := 0.
var gesture := 0.
var carrying := false
var parcel:Node3D
var moving := false
var talking := false
var dead := false
var pace := 0.0
var body_shape:CollisionShape3D

func setup(id:String,style:String,skin:String="bd8568",height:float=1.) -> void:
	who=id
	shade=skin
	name=id
	collision_layer=2
	collision_mask=1|4
	floor_snap_length=.32
	floor_constant_speed=true
	body_shape=CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius=.305
	cap.height=1.76
	body_shape.shape=cap
	add_child(body_shape)
	body_shape.position.y=.89
	var shadow:=MeshInstance3D.new()
	var plate:=PlaneMesh.new()
	plate.size=Vector2(1.12,.82)
	var shade_mat:=StandardMaterial3D.new()
	var tex:=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color(0,0,0,.64),Color(0,0,0,0)])
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.98,.5)
	shade_mat.albedo_texture=tex
	shade_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.mesh=plate
	shadow.material_override=shade_mat
	shadow.position.y=.022
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)
	rig=MODEL.instantiate()
	add_child(rig)
	rig.scale=Vector3(height,height,height)
	for part in ["Hip","Chest","Head","ArmL","ArmR","ThighL","ThighR","ForeL","ForeR","FootL","FootR","LegL","LegR"]:
		joints[part]=rig.find_child(part,true,false)
	parcel=Node3D.new()
	joints.Chest.add_child(parcel)
	parcel.position=Vector3(0,.05,-.388)
	var kit=preload("fabric.gd").new()
	parcel.add_child(kit)
	kit.box(Vector3.ZERO,Vector3(.435,.066,.439),"edcf94")
	kit.box(Vector3(0,.026,0),Vector3(.445,.017,.447),"b32420")
	kit.pot(Vector3(0,.035,0),.002,.156,.156,"ffdd92",16)
	var logo:Label3D=kit.sign_at(Vector3(0,.038,0),"NONO",.00155,0,"9f241d")
	logo.rotation.x=-PI/2
	kit.finish()
	parcel.visible=false
	dress(style)
	phase=hash(id)%31

func dress(style:String) -> void:
	outfit=style
	var colors := {"skin":shade,"lip":"854138","shade":"654237","white":"f9e9d0","gold":"c2924f","shoe":"201a1a","sole":"141416"}
	var i:=0
	for k in ["coat","pants","lapel","shirt","hair","trim"]:
		colors[k]=LOOKS[style][i]
		i+=1
	var palette:Dictionary={}
	for key:String in colors:
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(colors[key])
		if key in ["coat","pants","lapel"]:
			m.albedo_texture=preload("res://assets/linho.png")
			m.uv1_triplanar=true
			m.uv1_scale=Vector3.ONE*1.5
			m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.roughness=.79
		palette[key]=m
	for mesh:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		if parcel.is_ancestor_of(mesh): continue
		var key:=mesh.mesh.surface_get_material(0).resource_name
		mesh.material_override=palette.get(key)
		if mesh.name in ["Visor","Brim"]: mesh.visible=style in ["guarda","entrega","apoio"]
		if mesh.name=="Bun": mesh.visible=style in ["cozinha","visita"]
		if mesh.name.begins_with("epaulette"): mesh.visible=style in ["guarda","chefe"]

func animate(dt:float,speed:float,crouch:bool=false) -> void:
	pace=speed
	walking=move_toward(walking,clampf(speed/1.4,0.,1.),dt*7.)
	phase+=dt*(1.45 if speed<.1 else 5.8+speed*1.58)
	duck=move_toward(duck,float(crouch),dt*4.)
	down=move_toward(down,float(dead),dt*2.)
	gesture=maxf(0.,gesture-dt)
	parcel.visible=carrying
	var run:=clampf((speed-2.6)*.46,0.,1.)
	var swing:=sin(phase)*walking+.103*(1.-walking)
	var idle:=sin(phase)*.023*(1.-walking)
	var strike:=sin(gesture*PI/.45)
	rig.position.y=-duck*.32+down*.124+(1.-cos(phase*2.-PI))*.022*walking
	rig.rotation.x=down*1.56
	rig.position.z=-down*.81
	joints.Chest.rotation=Vector3(-.045-run*.21-duck*.4+idle, swing*.125-strike*.7,idle)
	joints.Head.rotation=Vector3(.04+duck*.32+sin(phase*3.)*.08*float(talking),idle*5.,0)
	for s:int in [-1,1]:
		var t:="L" if s<0 else "R"
		var a:=s*swing
		var lift:=maxf(0.,cos(phase)*s)*walking
		joints["Thigh"+t].rotation.x=duck*.87+a*(.5+.28*run)+lift*.27
		joints["Leg"+t].rotation.x=-duck*1.66-lift*(.87+run*.61)-.1
		joints["Foot"+t].rotation.x=duck*.79+lift*.32
		joints["Arm"+t].rotation=Vector3(.06-a*(.4+.18*run)+idle if not carrying else .18,0,s*.064)
		joints["Fore"+t].rotation.x=.24+walking*.26+run*.6+duck*.27 if not carrying else 1.35
		if talking and s==1 and not carrying: joints.ForeR.rotation.x+=.8+idle*12.
	joints.ArmR.rotation.x+=strike*1.52

func turn(dir:Vector3,dt:float) -> void:
	if dir.length_squared()>.001:
		rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),1.-exp(-dt*13.))
