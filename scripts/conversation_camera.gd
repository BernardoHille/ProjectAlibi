extends RefCounted
## Dialogue is a cut, followed by a slow push along a swept, unobstructed line.
var pending:=false
var before:Transform3D
var previous_fov:=60.
var visible_before:=true
var position:Vector3
var aim:Vector3
var shot_field:=43.
var age:=0.

func begin(g:Node) -> void:
	pending=true
	before=g.camera.global_transform
	previous_fov=g.camera.fov
	visible_before=g.hero.rig.visible
	age=0.

func phone(g:Node) -> void:
	begin(g)
	pending=false
	position=Vector3(-11.622,5.24,-2.196)
	aim=Vector3(-11.97,4.747,-3.044)
	shot_field=37.
	g.hero.rig.visible=false

func restore(g:Node) -> void:
	g.camera.global_transform=before
	g.camera.fov=previous_fov
	g.hero.rig.visible=visible_before
	pending=false

func frame(g:Node,person:Node3D) -> void:
	var feet:Vector3=person.global_position
	var forward:Vector3=(feet-g.hero.global_position).slide(Vector3.UP)
	var gap:=forward.length()
	forward=forward.normalized() if gap>.05 else -g.hero.basis.z
	var side:=forward.cross(Vector3.UP)*float(g.hero.shoulder)
	var head:Vector3=feet+Vector3.UP*(1.61*person.rig.scale.y)
	var start:=head-Vector3.UP*.08
	var reach:=clampf(gap+1.05,2.31,3.24)
	var shot:=PhysicsShapeQueryParameters3D.new()
	shot.shape=g.hero.radius
	shot.transform=Transform3D(Basis.IDENTITY,start)
	shot.collision_mask=1|4|8
	var physics:=person.get_world_3d().direct_space_state
	var best:=-100.
	position=before.origin
	aim=head-Vector3.UP*.29
	for factor:float in [1.,-1.,1.59,-1.59,.51,-.51]:
		var flank:=side*factor
		var offset:=flank*1.13-forward*reach+Vector3.UP*.096
		shot.motion=offset
		var safe:float=physics.cast_motion(shot)[0]
		var lens:=start+offset*safe
		var range_to_lens:=start.distance_to(lens)
		if range_to_lens<1.03: continue
		var view:=PhysicsRayQueryParameters3D.create(lens,head,shot.collision_mask)
		if not physics.intersect_ray(view).is_empty(): continue
		var near_hero:Vector3=g.hero.global_position+Vector3.UP*1.48
		var clearance:=near_hero.distance_to(Geometry3D.get_closest_point_to_segment(near_hero,lens,head))
		# Favor three-quarter portraits with the player's shoulder at a frame edge.
		var score:=safe*3.-absf(absf(factor)-1.)-maxf(.45-clearance,0.)*9.
		if range_to_lens<1.81: score-=2.
		for other:Node3D in g.actors.values():
			if other==person or other.dead: continue
			var p:=other.global_position+Vector3.UP*1.54
			var line:=Geometry3D.get_closest_point_to_segment(p,lens,head)
			if p.distance_to(line)<.34: score-=1.7
		if factor>0: score+=.1
		if score<=best: continue
		best=score
		position=lens
		aim=head-Vector3.UP*minf(.35,range_to_lens*.128)-flank.normalized()*.185-forward*.16
	var near:Vector3=g.hero.global_position+Vector3.UP*1.45
	g.hero.rig.visible=position.distance_to(near)>.77 and near.distance_to(Geometry3D.get_closest_point_to_segment(near,position,head))>.39
	shot_field=clampf(44.-(position.distance_to(head)-2.45)*6.,38.,55.)
	pending=false

func tick(g:Node,dt:float) -> void:
	if pending: frame(g,g.actors[g.chat.speaker])
	age+=dt
	var push:=1.-exp(-age*3.1)
	var origin:=position.lerp(aim,.039*push)
	if origin.distance_squared_to(aim)>.001:
		g.camera.global_transform=Transform3D(Basis.IDENTITY,origin).looking_at(aim,Vector3.UP)
	g.camera.fov=shot_field+4.*(1.-push)
