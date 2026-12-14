extends "actor.gd"

var yaw:=0.
var pitch:=-.13
var orbit:=2.88
var lens:=60.
var sensitivity:=1.
var invert:=false
var crouching:=false
var cam:Camera3D
var radius:=SphereShape3D.new()
var last_distance:=2.88
var aiming:=false
var shoulder:=1.
var shoulder_blend:=1.
var step_distance:=0.
signal footstep

func start(c:Camera3D) -> void:
	setup("Agente","civil")
	cam=c
	radius.radius=.15
	position=Vector3(2.5,.04,28.6)
	yaw=.19

func look(diff:Vector2) -> void:
	yaw-=diff.x*.0026*sensitivity
	pitch=clampf(pitch-diff.y*.0023*sensitivity*(-1 if invert else 1),-1.08,.68)

func walk(dt:float) -> void:
	var stick:=Input.get_vector("esq","dir","frente","tras")
	var dir:=Vector3(stick.x,0,stick.y).rotated(Vector3.UP,yaw)
	crouching=Input.is_action_pressed("baixo")
	var run:=Input.is_action_pressed("correr") and not aiming and not carrying
	var speed:=1.43 if crouching else (5.5 if run else 2.65)
	var v:=Vector3(velocity.x,0,velocity.z).move_toward(dir*speed,dt*19.)
	velocity=Vector3(v.x,velocity.y-18.*dt,v.z)
	move_and_slide()
	turn(Vector3.FORWARD.rotated(Vector3.UP,yaw) if aiming else dir,dt)
	var actual:=get_real_velocity().slide(Vector3.UP).length()
	animate(dt,actual,crouching)
	body_shape.shape.height=1.76-duck*.39
	body_shape.position.y=body_shape.shape.height*.5+.008
	step_distance+=actual*dt
	if step_distance>(1.17 if run else .8) and is_on_floor():
		step_distance=0.
		footstep.emit()

func camera_tick(dt:float,snap:bool=false) -> void:
	var axis:=Basis.from_euler(Vector3(pitch,yaw,0))
	var pivot:=global_position+Vector3.UP*(1.53-duck*.39)
	shoulder_blend=shoulder if snap else lerpf(shoulder_blend,shoulder,1.-exp(-dt*12.))
	var offset:=axis.x*.58*shoulder_blend+axis.z*(1.48 if aiming else orbit)
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=radius
	q.transform=Transform3D(Basis(),pivot)
	q.motion=offset
	q.collision_mask=1|4|8
	var safe:=get_world_3d().direct_space_state.cast_motion(q)[0]*offset.length()
	last_distance=safe if snap or safe<last_distance else lerpf(last_distance,safe,1.-exp(-dt*9.))
	cam.global_position=pivot+offset.normalized()*last_distance
	cam.basis=axis
	cam.fov=lerpf(cam.fov,lens-(10. if aiming else 0.),1.-exp(-dt*10.))
	rig.visible=last_distance>.72
