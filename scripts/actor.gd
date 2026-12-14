extends CharacterBody3D
## Original and local cast use one pose in actor space, corrected for each bone's rest basis.
const EXTRAS:={"lia":"f08","vera":"f31","amanda":"f37","irene":"f39","dora":"f48",
	"davi":"m07","tomas":"m40","rui":"m45","lucas":"m36","pedro":"m48","jair":"m46",
	"marta":"f49","alvaro":"m29","paulo":"m08"}
const FIG:="res://assets/figurino/"
var rig:Node3D
var model:Node3D
var skeleton:Skeleton3D
var joints:Dictionary={}
var shoulder_rest:Dictionary={}
var outfit:String
var who:String
var shade:String
var phase:=0.
var walking:=0.
var duck:=0.
var down:=0.
var gesture:=0.
var carrying:=false
var parcel:Node3D
var talking:=false
var expression:=0.
var manner:=0
var dead:=false
var pace:=0.
var body_shape:CollisionShape3D
var local_enabled:=true
var variation:=1.
var casting:=""

func setup(id:String,style:String,skin:String="bd8568",height:float=1.) -> void:
	who=id
	shade=skin
	name=id
	collision_layer=2
	collision_mask=1|4
	floor_snap_length=.32
	floor_constant_speed=true
	body_shape=CollisionShape3D.new()
	var cap:=CapsuleShape3D.new()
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
	tex.gradient.colors=PackedColorArray([Color(0,0,0,.62),Color(0,0,0,0)])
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
	rig=Node3D.new()
	rig.name="Figura"
	add_child(rig)
	rig.scale=Vector3.ONE*height
	manner=posmod(hash(id),4)
	variation=.97+float(posmod(hash(id),9))*.008
	phase=hash(id)%31
	if who=="Agente": package()
	dress(style)

func package() -> void:
	parcel=preload("fabric.gd").new()
	rig.add_child(parcel)
	parcel.name="FornoDoNono"
	parcel.box(Vector3.ZERO,Vector3(.435,.066,.439),"edcf94","linho")
	parcel.box(Vector3(0,.026,0),Vector3(.445,.017,.447),"b32420")
	parcel.advert(Vector3(0,.036,0),Vector2(.392,.2),0.).rotation.x=-PI/2
	parcel.finish()
	parcel.visible=false

func dress(style:String) -> void:
	outfit=style
	var key:String=style
	if who=="Agente":
		key={"entrega":"entregador","apoio":"tecnico"}.get(style,"civil")
	elif who in ["ivo","nilo"]: key=who
	elif who=="mauro": key="nilo"
	elif style=="motorista" or who in ["davi","tomas"]: key="chefe"
	var path:=FIG+key+".glb"
	var local:=false
	if local_enabled and EXTRAS.has(who):
		var extra:="res://assets/local_psx/npc_"+str(EXTRAS[who])+".glb"
		if ResourceLoader.exists(extra):
			local=true
			path=extra
	if casting==path: return
	casting=path
	if model: model.free()
	joints.clear()
	var scene:=load(path) as PackedScene
	model=scene.instantiate()
	rig.add_child(model)
	skeleton=model.find_children("*","Skeleton3D",true,false)[0]
	for mesh:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if local:
			var bb:=mesh.get_aabb().size
			model.scale=Vector3.ONE*1.785/maxf(.5,bb[bb.max_axis_index()])
			model.rotation.y=PI/2
			model.position.y=.018
		for i in mesh.mesh.get_surface_count():
			var m:StandardMaterial3D=mesh.get_active_material(i).duplicate()
			if not local:
				m.albedo_texture=load(FIG+m.resource_name+".png")
				m.albedo_color=Color.WHITE
				m.cull_mode=BaseMaterial3D.CULL_DISABLED
				if m.resource_name=="uniformes" and who=="mauro": m.albedo_color=Color(.73,.84,1.)
				if m.resource_name=="uniformes" and who=="paulo": m.albedo_color=Color(.99,.79,.49)
				if m.resource_name=="uniformes" and who=="alvaro": m.albedo_color=Color(.85,.89,1.)
				if m.resource_name=="convidados" and who=="marta": m.albedo_color=Color(.64,.82,.76)
			var cloth:=ShaderMaterial.new()
			cloth.shader=preload("res://shaders/figurino.gdshader")
			cloth.set_shader_parameter("paint",m.albedo_texture)
			cloth.set_shader_parameter("tint",m.albedo_color)
			cloth.set_shader_parameter("material_gloss",.79 if who=="Agente" and key=="civil" else .09)
			cloth.set_shader_parameter("exposure",1.098 if not local else .959)
			mesh.set_surface_override_material(i,cloth)
	if not local:
		if who in ["beto","augusto","mauro"]:model.scale=Vector3(1.069,.992,1.092)
		elif who in ["juninho","rafael","nilo"]:model.scale=Vector3(.945,1.,.95)
	var base:=rig.global_transform.affine_inverse()*skeleton.global_transform
	for idx in skeleton.get_bone_count():
		var axis:Basis=(base*skeleton.get_bone_global_rest(idx)).basis.orthonormalized()
		var rest:=skeleton.get_bone_rest(idx).basis.orthonormalized().get_rotation_quaternion()
		var orient:=axis.get_rotation_quaternion()
		joints[String(skeleton.get_bone_name(idx))]=[idx,rest*orient.inverse(),orient]
	for side:String in ["Left","Right"]:
		var start:Vector3=(base*skeleton.get_bone_global_rest(joints[side+"Arm"][0])).origin
		var elbow:Vector3=(base*skeleton.get_bone_global_rest(joints[side+"ForeArm"][0])).origin
		var rel:=elbow-start
		shoulder_rest[side]=atan2(rel.x,-rel.y)
	if not local and style in ["guarda","entrega"]: badge(style)
	animate(.001,0.)

func badge(style:String) -> void:
	var mount:=BoneAttachment3D.new()
	skeleton.add_child(mount)
	mount.bone_name="Spine"
	var tag:=Label3D.new()
	mount.add_child(tag)
	# Spine in the generated rig points up. The label follows it in actor space.
	var t:=skeleton.get_bone_global_rest(joints.Spine[0])
	tag.transform=t.affine_inverse()*Transform3D(Basis.IDENTITY,Vector3(0,1.348,.163))
	tag.pixel_size=.00059 if style=="guarda" else .00079
	tag.font_size=47
	tag.text="SEGURANÇA" if style=="guarda" else "FORNO DO NONO"
	tag.modulate=Color("ffdca4")
	tag.outline_size=4
	tag.double_sided=false
	tag.alpha_cut=Label3D.ALPHA_CUT_DISCARD

func rotate_joint(id:String,euler:Vector3) -> void:
	var joint:Array=joints[id]
	var delta:=Quaternion.from_euler(euler)
	skeleton.set_bone_pose_rotation(joint[0],(joint[1]*delta*joint[2]).normalized())

func animate(dt:float,speed:float,crouch:bool=false) -> void:
	pace=speed
	walking=move_toward(walking,clampf(speed/1.3,0.,1.),dt*7.)
	phase+=dt*(1.36*variation if speed<.1 else 5.18+speed*1.78)
	duck=move_toward(duck,float(crouch),dt*4.)
	down=move_toward(down,float(dead),dt*2.)
	gesture=maxf(0.,gesture-dt)
	var run:=clampf((speed-2.6)*.46,0.,1.)
	var swing:=sin(phase)*walking+.083*(1.-walking)
	var idle:=sin(phase)*.022*(1.-walking)
	var strike:=sin(gesture*PI/.45)
	var breath:=sin(phase*.53)*.008*(1.-walking)
	expression=move_toward(expression,float(talking and not dead),dt*3.5)
	var pulse:float=sin(phase*2.21)*.5+.5
	var stress:=expression*(.6+.4*sin(phase*1.023))
	var rest:float=(1.-walking)*(1.-duck)*(1.-down)*(1.-expression)
	var tilt:=.02 if carrying else .095
	rig.position.y=-duck*.324+down*.127+(1.-cos(phase*2.-PI))*.017*walking+breath
	rig.rotation.x=down*1.56
	rig.position.z=-down*.81
	rotate_joint("Hips",Vector3(0,-swing*.07,cos(phase)*walking*.023+idle*.5))
	rotate_joint("Spine",Vector3(-.02-run*.2-duck*.38+idle*.44,swing*(tilt+.07)-strike*.64+expression*(pulse-.5)*.137,idle-stress*.04))
	var glance:=sin(phase*.43)*(.034 if who=="Agente" else .178)*(1.-expression*.71)
	rotate_joint("Head",Vector3(.018+duck*.32+sin(phase*3.)*.096*stress,glance-swing*tilt*.7,idle+stress*.057))
	for s:int in [-1,1]:
		var side:="Left" if s<0 else "Right"
		var a:=s*swing
		var lift:=maxf(0.,cos(phase)*s)*walking
		rotate_joint(side+"UpLeg",Vector3(duck*.865+a*(.48+.25*run)+lift*.33+.037,0,s*.009))
		rotate_joint(side+"Leg",Vector3(-duck*1.665-lift*(.87+run*.63)-.079,0,0))
		rotate_joint(side+"Foot",Vector3(duck*.817+lift*.371+.04,-s*.062,0))
		var arm:float=-.066-a*(.376+.18*run)+idle
		var forearm:=.232+walking*.26+run*.63+duck*.27
		var spread:float=s*(.133+.023*walking)-shoulder_rest[side]
		var inward:=.038
		if carrying:
			arm=.265+duck*.342
			spread-=s*.059
			forearm=1.31+duck*.04
			inward=.199
		else:
			# Offset the resting arms. Most of the cast has a favored hand.
			if manner==1 and s<0:
				forearm+=rest*.33
				arm-=rest*.155
			elif manner==2 and s>0:
				arm-=rest*.234
				forearm+=rest*.338
				inward+=rest*.29
			elif manner==3 and who!="Agente":
				arm+=rest*.055
				spread+=s*.044*rest
				inward+=rest*.175
			var lead:=s==(-1 if manner==1 else 1)
			forearm+=expression*((.65+pulse*.54) if lead else (.15+.53*stress))
			arm+=stress*(.337 if lead else .123)
			spread+=s*stress*(.235 if lead else .042)
			inward+=expression*(.416 if lead else .157)
		if s==1:arm+=strike*1.56
		rotate_joint(side+"Arm",Vector3(arm,0,spread))
		rotate_joint(side+"ForeArm",Vector3(forearm,s*inward,0.))
		if side+"Hand" in joints: rotate_joint(side+"Hand",Vector3(.054*expression,s*.14*expression,-s*.159*stress))
	if parcel:
		parcel.visible=carrying
		if carrying:
			var to_rig:=rig.global_transform.affine_inverse()*skeleton.global_transform
			var left:=to_rig*skeleton.get_bone_global_pose(joints.LeftHand[0])
			var right:=to_rig*skeleton.get_bone_global_pose(joints.RightHand[0])
			var along:Vector3=(right.origin-left.origin).normalized()
			var ahead:Vector3=along.cross(Vector3.UP).normalized()
			parcel.position=left.origin.lerp(right.origin,.5)+Vector3.UP*.063-ahead*.087
			parcel.basis=Basis(along,ahead.cross(along),ahead)

func turn(dir:Vector3,dt:float) -> void:
	if dir.length_squared()>.001:
		rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),1.-exp(-dt*13.))
