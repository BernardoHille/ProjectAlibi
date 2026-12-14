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
var batches:Array[MeshInstance3D]=[]
var parts:Array[MeshInstance3D]=[]
var trim_nodes:Array[Node3D]=[]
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
	for m:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		if not parcel.is_ancestor_of(m):
			parts.append(m)
			m.hide()
	dress(style)
	phase=hash(id)%31

func dress(style:String) -> void:
	outfit=style
	var colors := {"skin":shade,"lip":"854138","shade":"654237","white":"f9e9d0","gold":"c2924f","shoe":"201a1a","sole":"141416"}
	var i:=0
	for k in ["coat","pants","lapel","shirt","hair","trim"]:
		colors[k]=LOOKS[style][i]
		i+=1
	for batch in batches: batch.queue_free()
	batches.clear()
	for extra in trim_nodes: extra.queue_free()
	trim_nodes.clear()
	match who:
		"amanda": colors.coat="847933"; colors.hair="19151c"; colors.trim="fff0a2"
		"davi": colors.hair="42281e"; colors.coat="c2b590"
		"pedro": colors.coat="2a4c6b"; colors.pants="46464c"
		"irene": colors.coat="87b8a9"; colors.hair="3b271b"
		"nilo": colors.coat="41505b"; colors.hair="503632"
		"dora": colors.coat="d7ae89"; colors.hair="261e18"
		"vera": colors.coat="16615c"; colors.hair="7d3d28"
		"rui": colors.coat="a77e58"; colors.hair="635d54"
		"tomas": colors.coat="354439"
		"mauro": colors.coat="363743"
		"Agente": colors.hair="18151d"
	# One vertex-coloured draw per articulated joint instead of one per detail.
	var grouped:Dictionary={}
	for mesh in parts:
		var joint:=mesh.get_parent()
		var key:=mesh.mesh.surface_get_material(0).resource_name
		if mesh.name in ["Visor","Brim"] and style not in ["guarda","entrega","apoio"]: continue
		if mesh.name=="Bun" and style not in ["cozinha","visita"]: continue
		if mesh.name.begins_with("epaulette") and style not in ["guarda","chefe"]: continue
		if mesh.name=="seam" and style=="preso": continue
		if not grouped.has(joint):
			var surface:=SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			grouped[joint]=surface
		var st:SurfaceTool=grouped[joint]
		var data:=mesh.mesh.surface_get_arrays(0)
		var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
		var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		var base:=Color(colors[key])
		st.set_color(base)
		for ix in (indices.size() if not indices.is_empty() else vertices.size()):
			var j:=indices[ix] if not indices.is_empty() else ix
			var p:=mesh.transform*vertices[j]
			var n:=mesh.basis*normals[j]
			st.set_normal(n)
			if key in ["coat","lapel","pants"]: st.set_uv(Vector2(p.x+p.z,p.y)*1.6)
			else: st.set_uv(Vector2(.5,.5))
			st.add_vertex(p)
	var m:=StandardMaterial3D.new()
	m.vertex_color_use_as_albedo=true
	m.albedo_texture=preload("res://assets/linho.png")
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.roughness=.81
	for joint:Node3D in grouped:
		var node:=MeshInstance3D.new()
		joint.add_child(node)
		node.mesh=grouped[joint].commit()
		node.material_override=m
		batches.append(node)
	details(style,colors)

func details(style:String,colors:Dictionary) -> void:
	var kit=preload("fabric.gd").new()
	var head=preload("fabric.gd").new()
	joints.Chest.add_child(kit)
	joints.Head.add_child(head)
	trim_nodes.append(kit)
	trim_nodes.append(head)
	if style=="guarda" or style=="chefe":
		kit.box(Vector3(.115,.278,-.126),Vector3(.055,.071,.009),"b78a43")
		kit.box(Vector3(-.115,.285,-.126),Vector3(.081,.021,.012),"ded5b4")
		kit.box(Vector3(0,.284,.13),Vector3(.256,.08,.023),"171d2c")
		kit.sign_at(Vector3(0,.286,.143),"SEGURANÇA",.00058)
		head.box(Vector3(0,.18,-.121),Vector3(.04,.039,.009),"e6a76c")
	if style=="entrega":
		kit.box(Vector3(0,.27,.127),Vector3(.248,.139,.031),"98211a")
		kit.sign_at(Vector3(0,.289,.145),"NONO",.00119)
		kit.sign_at(Vector3(0,.24,.145),"P I Z Z A R I A",.000366)
		head.sign_at(Vector3(0,.18,-.126),"N",.000728,PI)
	if style=="cozinha":
		kit.box(Vector3(0,.171,-.129),Vector3(.258,.327,.044),"c1c3ac","linho")
		kit.box(Vector3(0,.059,-.151),Vector3(.183,.087,.017),"896743","linho")
	if who in ["augusto","celia","marcelo","rui"]:
		for s:int in [-1,1]:
			head.box(Vector3(s*.04,.087,-.11),Vector3(.072,.04,.005),"af9069","glass")
			head.box(Vector3(s*.04,.107,-.112),Vector3(.075,.005,.006),"4f3e34")
			head.box(Vector3(s*.077,.089,-.109),Vector3(.005,.041,.006),"795634")
			head.rod(Vector3(s*.077,.105,-.111),Vector3(s*.1,.088,.02),.003,.003,"463730",5)
		head.box(Vector3(0,.096,-.114),Vector3(.022,.006,.006),"614633")
	if who in ["beto","augusto","rafael","marcelo"]:
		for s:int in [-1,1]:
			head.box(Vector3(.021*s,.032,-.105),Vector3(.043,.01,.005),colors.hair)
			head.rod(Vector3(.072*s,.046,-.063),Vector3(.033*s,-.009,-.079),.012,.019,colors.hair,5)
		head.box(Vector3(0,-.006,-.091),Vector3(.077,.033,.019),colors.hair)
	if who=="Agente" and style=="civil":
		kit.rod(Vector3(.098,.402,.101),Vector3(.069,.464,.079),.012,.012,"644638")
		kit.box(Vector3(0,.011,.135),Vector3(.06,.02,.007),"9e7441")
	if who in ["rafael","juninho","dora"]: joints.Head.scale=Vector3(.975,.97,.99)
	if who in ["beto","augusto","rui"]: joints.Chest.scale=Vector3(1.11,1.,1.12)
	kit.finish()
	head.finish()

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
