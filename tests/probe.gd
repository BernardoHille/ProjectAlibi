extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var floor_body := StaticBody3D.new()
	world.add_child(floor_body)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(12,0.2,12)
	floor_body.add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = shape.shape.size
	floor_body.add_child(mesh)
	var actor := CharacterBody3D.new()
	world.add_child(actor)
	actor.position.y = 2
	mesh = MeshInstance3D.new()
	mesh.mesh = CapsuleMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ac452a")
	mesh.material_override = mat
	actor.add_child(mesh)
	shape = CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	actor.add_child(shape)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(4,3,5)
	camera.look_at(Vector3.UP)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32,-35,0)
	sun.shadow_enabled = true
	world.add_child(sun)
	var env := Environment.new()
	camera.environment = env
	env.volumetric_fog_enabled = true
	world.add_child(FogVolume.new())
	var region := NavigationRegion3D.new()
	var nav := NavigationMesh.new()
	nav.vertices = PackedVector3Array([Vector3(-4,0,-4),Vector3(4,0,-4),Vector3(4,0,4),Vector3(-4,0,4)])
	nav.add_polygon(PackedInt32Array([0,1,2,3]))
	region.navigation_mesh = nav
	world.add_child(region)
	for i in 40:
		await physics_frame
		actor.velocity.y = -4
		actor.move_and_slide()
	var path := NavigationServer3D.map_get_path(region.get_navigation_map(),Vector3.LEFT,Vector3.RIGHT,true)
	print("Floor=",actor.is_on_floor()," Path=",path)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://builds/probe.png")
	quit(0 if actor.is_on_floor() and path.size() >= 2 else 1)
