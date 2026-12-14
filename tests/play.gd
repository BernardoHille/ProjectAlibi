extends SceneTree
## Keyboard and pointer harness. No flags, coordinates or outcomes are injected.
var g:Node
var errors:=0
var route:="pizza"
var frame:=0
var failed:=false
var full:=false
var interventions:=0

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
		if g.mode=="dialogue" and g.challenge_id!="":
			interventions+=1
			print("ABORDAGEM ",g.chat.speaker," ",g.current_zone)
			var first:int=0
			for j in g.chat.options.size():
				if g.chat.options[j][1]=="passar": first=j
			for j in 2:
				if g.mode!="dialogue": break
				var ev:=InputEventKey.new()
				ev.physical_keycode=KEY_1+first
				ev.pressed=true
				g._input(ev)
				first=0
			await physics_frame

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
	full="full" in OS.get_cmdline_user_args()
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
	elif route in ["social","stairs","jornal"]:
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
	if route=="jornal": await press()
	if route=="stairs":
		await walk(0,4.23)
		await walk(4.33,4.18,false)
		await walk(4.33,-6.77)
		verify(absf(g.hero.position.y-3.8)<.15,"upper")
		await walk(-9.2,-6.9)
		await walk(4.33,-6.7)
		await walk(4.33,4.02)
		verify(absf(g.hero.position.y)<.15,"main")
		await walk(-4.35,4.07)
		await walk(-4.35,-6.9)
		verify(absf(g.hero.position.y+3.8)<.15,"lower")
		await walk(-11.3,-6.88)
		await walk(-4.35,-6.96)
		await walk(-4.35,4.03)
		verify(absf(g.hero.position.y)<.15,"return")
	if full and not failed: await complete()
	print("RUN ",route," frames=",frame," errors=",errors," recovery=",g.recoveries," alerts=",g.state.alarms," events=",g.state.history)
	quit(1 if errors else 0)

func complete() -> void:
	if route in ["pizza","van"]:
		await walk(11.9,4.38,false)
		await walk(11.88,6.64)
		await walk(0,6.65)
	elif route=="muro":
		await walk(21.03,10.56)
		await walk(1.55,10.72)
		await walk(.12,7.62)
	await walk(0,4.19)
	if route=="social":
		await files()
		await captive()
		await host()
	elif route=="muro":
		await host()
		await files()
		await captive()
	else:
		await captive()
		await files()
		await host()
	if failed: return
	await walk(0,7.14)
	await walk(0,16.34)
	await walk(0,23.5)
	await walk(5.42,28.81)
	await wait_frames(131)
	print("Rafael final: ",g.actors.rafael.position)
	await use_id("carro")
	verify(g.state.has("fim") and g.mode in ["result","ending"],"EXTRAÇÃO")
	await wait_frames(440)
	verify(g.mode=="result","RESULTADOS")
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://builds/resultado.png")

func captive() -> void:
	if failed: return
	await walk(-4.35,4.11,false)
	await walk(-4.35,-6.91)
	await walk(-2.36,-7.47)
	await use_id("bilhete")
	await walk(-11.24,-6.9)
	await walk(-11.3,-2.65)
	await use_id("cela")
	await wait_frames(47)
	await walk(-11.3,1.02)
	await use_id("rafael")
	await choose()
	if not failed: print("Rafael: ",g.chat.line)
	await choose()
	verify(g.state.companion=="junto","QST Rafael")
	await walk(-11.3,-6.96)
	await walk(-4.35,-6.88)
	await walk(-4.35,4.13)
	await walk(0,4.13)

func files() -> void:
	if failed: return
	await walk(4.35,4.13,false)
	await walk(4.35,-6.91)
	await walk(-8.14,-6.91)
	await walk(-8.05,-1.54)
	if not g.state.has("informante"):
		await walk(-8.53,2.21)
		await walk(-13,2.82)
		await use_id("retrato")
		await walk(-10.8,-1.78)
	else:
		await walk(-10.81,-1.74)
	await use_id("provas")
	verify(g.state.has("provas"),"QST livro")
	await walk(-8.05,-1.54)
	await walk(-8.14,-6.91)
	await walk(4.35,-6.91)
	await walk(4.35,4.13)
	await walk(0,4.13)

func host() -> void:
	if failed: return
	await walk(-1.82,3.47,false)
	await walk(-1.83,-7.18)
	await walk(-7.36,-7.17)
	await walk(-7.41,-4.11)
	for i in 145:
		if failed: return
		var pos:Vector3=g.actors.augusto.position
		if pos.distance_to(g.hero.position)<2.5:
			await face_to(pos.x,pos.z)
			if g.nearby=="augusto": break
		await wait_frames(20)
	print("Augusto: ",g.actors.augusto.position)
	await use_id("augusto")
	if failed: return
	await choose(g.chat.options.size()-2)
	await choose()
	verify(g.state.has("alvo"),"QST Augusto")
	await walk(-7.36,-7.17)
	await walk(-1.83,-7.18)
	await walk(-1.83,3.67)
	await walk(.05,4.15,false)

func press() -> void:
	await walk(0,4.12)
	await walk(4.35,4.12,false)
	await walk(4.35,-6.98)
	await walk(8.68,-6.78)
	await walk(8.68,.75)
	await use_id("album")
	await walk(8.68,-6.78)
	await walk(4.35,-6.78)
	await walk(4.35,4.1)
	await walk(1.83,4.11)
	await walk(1.82,-6.95)
	await walk(.09,-7.61)
	await walk(.08,-12.24)
	await walk(1.68,-13.11,false)
	await use_id("amanda")
	await choose()
	await choose()
	verify(g.state.has("publicado"),"A escola de papel")
