extends RefCounted
## Contact sheets from the quarantined GLBs. These files never enter an export.
const DIR:="res://builds/catalog/"
const COLS:=6
const ROWS:=4
func run(host:Node,group:String) -> void:
	var book:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DIR+"preview.json"))
	var keys:Array=[]
	for id:String in book:
		if (book[id]=="people")==(group=="people"): keys.append(id)
	var vp:=SubViewport.new()
	vp.size=Vector2i(COLS*212,ROWS*222)
	vp.own_world_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	host.add_child(vp)
	var camera:=Camera3D.new()
	vp.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=vp.size.y*.01
	camera.position.z=20.
	camera.current=true
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("363342")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("cfdaff")
	env.ambient_light_energy=.66
	camera.environment=env
	var sun:=DirectionalLight3D.new()
	vp.add_child(sun)
	sun.light_color=Color("fff1d9")
	sun.light_energy=1.55
	sun.look_at(Vector3(.4,-.65,-.83))
	var summary:Dictionary={}
	var page:=0
	while not keys.is_empty():
		var holder:=Node3D.new()
		vp.add_child(holder)
		for i in mini(keys.size(),ROWS*COLS):
			var id:String=keys.pop_front()
			var doc:=GLTFDocument.new()
			var state:=GLTFState.new()
			if doc.append_from_file(DIR+"models/"+id+".glb",state)!=OK: continue
			var obj:Node3D=doc.generate_scene(state)
			if not obj: continue
			var pivot:=Node3D.new()
			holder.add_child(pivot)
			pivot.add_child(obj)
			var bounds:AABB
			var tris:=0
			var textures:Array=[]
			for m:MeshInstance3D in obj.find_children("*","MeshInstance3D",true,false):
				var b:AABB=m.global_transform*m.get_aabb()
				if bounds.size==Vector3.ZERO: bounds=b
				else: bounds=bounds.merge(b)
				for j in m.mesh.get_surface_count():
					var mat:=m.get_active_material(j) as StandardMaterial3D
					tris+=maxi(m.mesh.surface_get_array_index_len(j),m.mesh.surface_get_array_len(j))/3
					if mat:
						mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
						mat.cull_mode=BaseMaterial3D.CULL_DISABLED
						if mat.transparency!=0:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
						if mat.albedo_texture: textures.append(str(mat.albedo_texture.get_size()))
			summary[id]=[str(bounds.size),tris,textures]
			if group=="people":
				obj.position=Vector3(0,-bounds.size.z*.5,0)
			else: obj.position-=bounds.get_center()
			pivot.scale=Vector3.ONE*(1.69 if group=="people" else 1.47)/maxf(.001,bounds.size[bounds.size.max_axis_index()])
			pivot.rotation=Vector3(.06,-1.58,0) if group=="people" else Vector3(.36,-.46,0)
			pivot.position=Vector3((i%COLS-2.5)*2.12,(1.5-floorf(i/float(COLS)))*2.22+.1,0)
			var tag:=Label.new()
			tag.text=id
			tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			tag.add_theme_font_size_override("font_size",13)
			tag.size=Vector2(212,21)
			tag.position=Vector2(i%COLS*212,floori(i/float(COLS))*222+195)
			holder.add_child(tag)
		for j in 4:await RenderingServer.frame_post_draw
		var im:=vp.get_texture().get_image()
		im.save_jpg(DIR+group+str(page)+".jpg",.96)
		holder.free()
		page+=1
		host.last=group+str(page)
	var report:=FileAccess.open(DIR+group+".json",FileAccess.WRITE)
	report.store_string(JSON.stringify(summary,"  "))
	vp.queue_free()
