extends SceneTree
## Keyboard and pointer harness. No flags, coordinates or outcomes are injected.
var g:Node
var errors:=0
var route:="pizza"
var frame:=0
var failed:=false

func _initialize() -> void:
	run.call_deferred()

func verify(ok:bool,what:String) -> bool:
	if not ok:
		errors+=1
		printerr("FAIL ",what," at ",g.hero.position," mode=",g.mode," prompt=",g.nearby," chat=",g.chat.node)
		failed=true
	else: print("OK ",what)
	return ok

func wait_frames(n:int) -> void:
	for i in n:
		await physics_frame
		frame+=1

func key(k:int) -> void:
	for down in [true,false]:
		var ev:=InputEventKey.new()
		ev.physical_keycode=k
		ev.keycode=k
		ev.pressed=down
		Input.parse_input_event(ev)
		await wait_frames(2)

func face_to(x:float,z:float) -> void:
	var rel:Vector3=Vector3(x,0,z)-g.hero.position
	var e:=InputEventMouseMotion.new()
	e.relative=Vector2(wrapf(g.hero.yaw-atan2(-rel.x,-rel.z),-PI,PI)/.0026,0.)
	g._input(e)
	await wait_frames(2)

func walk(x:float,z:float,sprint:bool=true) -> void:
	if failed: return
	await face_to(x,z)
	Input.action_press("frente")
	if sprint: Input.action_press("correr")
	var previous:=1000.
	var stuck:=0
	for i in 600:
		await wait_frames(1)
		var d:=Vector2(x-g.hero.position.x,z-g.hero.position.z).length()
		if d<(.805 if sprint else .24): break
		if g.mode!="play": break
		if d>=previous-.001: stuck+=1
		else: stuck=0
		if stuck>19: break
		previous=d
	Input.action_release("frente")
	Input.action_release("correr")
	await wait_frames(20)
	verify(Vector2(x-g.hero.position.x,z-g.hero.position.z).length()<.77,"walk %.1f %.1f"%[x,z])

func use_id(id:String) -> void:
	if failed: return
	var p:Vector3=g.actors[id].position if g.actors.has(id) else g.house.points[id][0]
	await face_to(p.x,p.z)
	if verify(g.nearby==id,"E "+id): await key(KEY_E)

func choose(index:int=0) -> void:
	if failed: return
	if verify(g.mode=="dialogue" and g.chat.options.size()>index,"choice "+g.chat.node): await key(KEY_1+index)

func run() -> void:
	if not OS.get_cmdline_user_args().is_empty(): route=OS.get_cmdline_user_args()[0]
	g=load("res://main.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	await wait_frames(12)
	await key(KEY_TAB)
	verify(g.mode=="journal","journal")
	await key(KEY_TAB)
	await key(KEY_ESCAPE)
	verify(g.mode=="pause","pause")
	await key(KEY_ESCAPE)
	if route=="pizza" or route=="van":
		if route=="pizza":
			await walk(-1.6,23.9)
			await wait_frames(935)
			verify(g.state.has("pedido"),"PIZ-01")
		await walk(-10.1,24.)
		await use_id("juninho")
		await choose()
		await choose()
		await walk(-13.5,23.21)
		await use_id("van")
		verify(g.state.pizza() and g.hero.outfit=="entrega","PIZ-03")
		await walk(-6.2,23.61)
		await walk(-1.39,21.48)
		await use_id("beto")
		verify(not g.chat.options.is_empty() and (g.chat.options[0][1]=="sabores")==(route=="pizza"),"PIZ-02")
		await choose()
		await choose()
		await wait_frames(80)
		await walk(0,19.65)
		await walk(0,13.58)
		await walk(11.92,10.51)
		await walk(11.97,4.51)
		await walk(10.04,4.19,false)
		await use_id("bancada")
		verify(g.state.has("entregue"),"pizza entregue")
	elif route=="social":
		await walk(-4.15,22.)
		await use_id("nilo")
		await choose()
		await choose()
		await choose()
		await wait_frames(77)
		await walk(.2,20.8)
		await walk(.2,13.5)
		verify(g.state.role=="visita","ALT-01")
	else:
		await walk(23.12,19.42)
		await use_id("salto")
		await wait_frames(60)
		verify(g.hero.position.z<18,"ALT-02")
	verify(g.state.has("dentro"),"property")
	print("RUN ",route," frames=",frame," errors=",errors)
	quit(1 if errors else 0)
