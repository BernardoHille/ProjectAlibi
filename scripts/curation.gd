extends Node3D
## Geometry only. Volumes, traversal and prompts belong to the floor plan.
const PUBLIC:="res://assets/curated/"
const PRIVATE:="res://assets/local_psx/"
var originals:Dictionary={}
var missing:Dictionary={}
var tallies:Dictionary={}
var local_enabled:=true
var moving:Array[Node3D]=[]
var fleet:Node3D

func has(id:String) -> bool:
	if id in originals: return true
	if id in missing: return false
	var path:=PUBLIC+id+".glb"
	if not ResourceLoader.exists(path):
		path=PRIVATE+id+".glb"
		if not local_enabled or not ResourceLoader.exists(path):
			missing[id]=true
			return false
	var scene:=load(path) as PackedScene
	if not scene: return false
	var model:=scene.instantiate() as Node3D
	var parts:Array=[]
	var bounds:AABB
	var foliage:=id.begins_with("bush_") or id.begins_with("more_") or id in ["home_tree_001","home_plants_flowers_010","loft_plants","sapling"]
	for child:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var t:=child.transform
		var owner_node:=child.get_parent() as Node3D
		while owner_node:
			t=owner_node.transform*t
			owner_node=owner_node.get_parent() as Node3D
		var b:AABB=t*child.get_aabb()
		bounds=b if parts.is_empty() else bounds.merge(b)
		var surfaces:Array=[]
		for i in child.mesh.get_surface_count():
			var m:=child.get_active_material(i) as StandardMaterial3D
			if not m:
				surfaces.append(null)
				continue
			m=m.duplicate()
			m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
			m.roughness=.84
			m.cull_mode=BaseMaterial3D.CULL_DISABLED
			if foliage:
				m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m.alpha_scissor_threshold=.38
				m.albedo_color=Color("ddd5b0") if id=="home_tree_001" else Color("d9dcb8")
			elif id.begins_with("car"):
				m.roughness=.31
				m.metallic=.21
			elif id in ["pan","guard_rail","rolling_tool_chest","metaltrashcan_closed","manhole_cover","pipe","pipe_corner"]:
				m.metallic=.31
				m.roughness=.54
			surfaces.append(m)
		parts.append([child.mesh,t,surfaces])
	model.free()
	if parts.is_empty(): return false
	originals[id]=[parts,bounds]
	return true

## Origin at the centre of the footprint. Negative size sets height, positive sets longest side.
func place(id:String,p:Vector3,size:float,yaw:float=0.,parent:Node3D=null) -> Node3D:
	if not has(id): return null
	var proto:Array=originals[id]
	var bounds:AABB=proto[1]
	var extent:=bounds.size.y if size<0 else bounds.size[bounds.size.max_axis_index()]
	var factor:=absf(size)/maxf(.0001,extent)
	var root:=Node3D.new()
	root.name=id+"_"+str(tallies.get(id,0))
	tallies[id]=1+tallies.get(id,0)
	if parent: parent.add_child(root)
	else: add_child(root)
	root.position=p
	root.rotation.y=yaw
	root.scale=Vector3.ONE*factor
	var center:=bounds.get_center()
	center.y=bounds.position.y
	for part:Array in proto[0]:
		var instance:=MeshInstance3D.new()
		root.add_child(instance)
		instance.mesh=part[0]
		instance.transform=part[1]
		instance.position-=center
		for j in part[2].size():
			if part[2][j]: instance.set_surface_override_material(j,part[2][j])
		if absf(size)<.42:
			instance.visibility_range_end=23.
			instance.visibility_range_end_margin=1.5
		elif absf(size)<.94:
			instance.visibility_range_end=38.
			instance.visibility_range_end_margin=2.5
	return root

func _process(dt:float) -> void:
	for blade in moving: blade.rotate_y(dt*1.96)

var canopy:Dictionary={}

func crown(id:String,center:Vector3,diameter:float,rise:float,turn:float) -> void:
	if not has(id): return
	var key:="%s_%d_%d"%[id,floori(center.x/26.),floori(center.z/26.)]
	if key not in canopy: canopy[key]=[id,[]]
	var bounds:AABB=originals[id][1]
	var sx:=diameter/maxf(bounds.size.x,bounds.size.z)
	var basis_tree:=Basis(Vector3.UP,turn).scaled(Vector3(sx,rise/bounds.size.y,sx))
	canopy[key][1].append(Transform3D(basis_tree,center-basis_tree*bounds.get_center()))

func groves() -> void:
	for key:String in canopy:
		var id:String=canopy[key][0]
		var transforms:Array=canopy[key][1]
		for part:Array in originals[id][0]:
			var bundle:=MultiMesh.new()
			bundle.transform_format=MultiMesh.TRANSFORM_3D
			bundle.mesh=part[0]
			bundle.instance_count=transforms.size()
			for i in transforms.size(): bundle.set_instance_transform(i,transforms[i]*part[1])
			var mi:=MultiMeshInstance3D.new()
			mi.multimesh=bundle
			mi.material_override=part[2][0]
			mi.name=key
			add_child(mi)
	canopy.clear()
