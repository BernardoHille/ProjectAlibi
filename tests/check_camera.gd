extends Node
## Deterministic fixtures for collision, reticle, focus and camera restoration.
var count:=0
var errors:=0

func check(ok:bool,label:String) -> void:
	count+=1
	if not ok:
		printerr("FAIL camera ",label)
		errors+=1

func run() -> Array:
	var g:Node=load("res://main.tscn").instantiate()
	g.testing=true
	add_child(g)
	for i in 3: await get_tree().physics_frame
	var key:=InputEventKey.new()
	key.keycode=KEY_Q
	key.pressed=true
	var shoulder:float=g.hero.shoulder
	g._input(key)
	check(g.hero.shoulder==-shoulder,"lateral")
	g._input(key)
	check(g.hero.shoulder==shoulder,"lateral restaurada")
	# Focus the actor from narrow, obstructed areas as well as open spaces.
	for pair:Array in [
		["augusto",Vector3(-7.41,0,-4.11),Vector3(-8.022,0,-4.532)],
		["augusto",Vector3(-7.34,0,-4.18),Vector3(-8.036,0,-5.305)],
		["beto",Vector3(-.87,0,21.16),Vector3(-1.87,0,19.29)],
		["rafael",Vector3(-11.3,-3.8,1.05),Vector3(-11.46,-3.8,2.43)],
		["celia",Vector3(10.88,0,2.16),Vector3(9.42,0,1.36)]]:
		for side in [1.,-1.]:
			var target:Node3D=g.actors[pair[0]]
			g.hero.position=pair[1]
			target.position=pair[2]
			g.hero.shoulder=side
			g.hero.yaw=atan2(pair[1].x-pair[2].x,pair[1].z-pair[2].z)
			g.hero.camera_tick(.1,true)
			var previous:Transform3D=g.camera.global_transform
			var fov:float=g.camera.fov
			g.converse(pair[0])
			g.dialogue_camera.tick(g,.5)
			var eyes:Vector3=target.position+Vector3.UP*1.62*target.rig.scale.y
			var path:=PhysicsRayQueryParameters3D.create(g.camera.position,eyes,1|4|8)
			var space:PhysicsDirectSpaceState3D=g.get_world_3d().direct_space_state
			var label:=str(pair)+" side="+str(side)
			check(space.intersect_ray(path).is_empty(),"visão "+label)
			check(g.camera.is_position_in_frustum(eyes),"enquadramento "+label)
			g.close_chat()
			check(g.camera.global_transform.is_equal_approx(previous) and is_equal_approx(g.camera.fov,fov) and g.mode=="play","saída "+label)
	g.queue_free()
	return [count,errors]
