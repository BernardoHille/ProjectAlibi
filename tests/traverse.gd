extends Node
## Keyboard and pointer harness. No flags, coordinates or outcomes are injected.
var g:Node
var errors:=0
var route:="pizza"
var frame:=0
var failed:=false
var full:=false
var interventions:=0

var last:=""
var verdict:=""
var automated:=false
var running:=false
var studio:SubViewport
var latest:=""
var route_start:=0
var measurements:Array[float]=[]
var previous_frame:=0
var with_extras:=true
var high_res:=false
var qa_quality:=2
var rate:=1
var capture_run:=false
var qa_frames:=0
var longest_draw:=0
var steps:Array[float]=[]
var last_signal:=0
var profile_name:=""

func configure(extras:bool=true,hd:bool=false,save_pictures:bool=false,quality:int=2) -> String:
	if running: return "busy"
	with_extras=extras
	high_res=hd
	qa_quality=clampi(quality,0,2)
	capture_run=save_pictures
	profile_name=("_1080" if hd else "_720")+("_base" if not extras else "")+("_q"+str(qa_quality))
	return "ready"+profile_name

func make_stage(sx:int,sy:int) -> SubViewport:
	var stage:=SubViewport.new()
	stage.size=Vector2i(sx,sy)
	stage.size_2d_override=Vector2i(1280,720)
	stage.size_2d_override_stretch=true
	stage.own_world_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(stage)
	return stage

func take(label:String) -> void:
	if not capture_run: return
	await RenderingServer.frame_post_draw
	var im:Image=g.get_viewport().get_texture().get_image()
	im.save_png("res://builds/jogo_"+label+".png")
	im.save_jpg("res://builds/jogo_"+label+"_hd.jpg",.94)
	im.resize(768,432,Image.INTERPOLATE_LANCZOS)
	im.save_jpg("res://builds/jogo_"+label+".jpg",.931)
	previous_frame=0

func start(path:String,entire:bool=true,speed:int=1,cli:bool=false) -> String:
	if running: return "busy"
	if is_instance_valid(studio):
		studio.queue_free()
	elif is_instance_valid(g):
		g.queue_free()
	qa_frames=0
	longest_draw=0
	running=true
	automated=cli
	rate=speed
	route=path
	full=entire
	errors=0
	frame=0
	failed=false
	interventions=0
	verdict="running"
	measurements.clear()
	previous_frame=0
	Engine.physics_ticks_per_second=60*speed
	Engine.time_scale=speed
	Engine.max_physics_steps_per_frame=8*speed
	run.call_deferred()
	return "running / "+route

func _process(_dt:float) -> void:
	if not running or frame<60: return
	qa_frames+=1
	longest_draw=maxi(longest_draw,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	var now:=Time.get_ticks_usec()
	if previous_frame!=0: measurements.append((now-previous_frame)/1000.)
	previous_frame=now

func detail() -> Array:
	return [route,frame,last,verdict,latest,g.mode if is_instance_valid(g) else "idle"]

func done() -> void:
	Engine.time_scale=1
	Engine.physics_ticks_per_second=60
	Engine.max_physics_steps_per_frame=8
	running=false
	verdict="PASS" if errors==0 else "FAIL"
	if not measurements.is_empty():
		measurements.sort()
		latest="%.1f fps p50 %.2f p95 %.2f max %.2f"%[1000.*measurements.size()/measurements.reduce(func(a,b):return a+b),measurements[measurements.size()/2],measurements[int(measurements.size()*.95)],measurements.back()]
	var summary:="%s %s frames=%d interventions=%d recovery=%d alarms=%d hp=%d events=%s %s"%[verdict,route,frame,interventions,g.recoveries,g.state.alarms,g.state.hp,str(g.state.history),latest]
	summary+=" rendered=%d draw_max=%d res=%s extras=%s"%[qa_frames,longest_draw,str(g.get_viewport().get_texture().get_size()),with_extras]
	var env:Environment=g.sun.environment
	summary+=" scale=%.3f speed=%d quality=%d ssil=%s ssr=%s fog=%s"%[g.get_viewport().scaling_3d_scale,rate,g.sun.quality,env.ssil_enabled,env.ssr_enabled,env.volumetric_fog_enabled]
	print(summary)
	var log:=FileAccess.open("res://builds/qa_"+route+profile_name+".log",FileAccess.WRITE)
	if log: log.store_line(summary)
	if automated: get_tree().quit(1 if errors else 0)

func verify(ok:bool,what:String) -> bool:
	last=what
	if not ok:
		errors+=1
		printerr("FAIL ",what," at ",g.hero.position," mode=",g.mode," prompt=",g.nearby," chat=",g.chat.node)
		failed=true
	else: print("OK ",what)
	return ok

func wait_frames(n:int) -> void:
	for i in n:
		await get_tree().physics_frame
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
			await get_tree().physics_frame

func key(k:int) -> void:
	for down in [true,false]:
		var ev:=InputEventKey.new()
		ev.physical_keycode=k
		ev.keycode=k
		ev.pressed=down
		if not automated: g.get_viewport().push_input(ev,true)
		else:
			Input.parse_input_event(ev)
			Input.flush_buffered_events()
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
	if verify(g.nearby==id,"E "+id):
		await key(KEY_E)
		if g.mode=="dialogue" and id in ["rafael","augusto","juninho","nilo","amanda"]: await take(id)
		if g.mode=="inspect":
			await take(id)
			verify(g.reading==id,"Leitura "+id)
			await key(KEY_SPACE)
			verify(g.mode=="play","Voltar após leitura")

func choose(index:int=0) -> void:
	if failed: return
	if verify(g.mode=="dialogue" and g.chat.options.size()>index,"choice "+g.chat.node): await key(KEY_1+index)

func run() -> void:
	g=load("res://main.tscn").instantiate()
	g.testing=true
	g.get_node("Casa").art.local_enabled=with_extras
	if not automated:
		studio=make_stage(1920,1080) if high_res else make_stage(1280,720)
		studio.add_child(g)
	else: add_child(g)
	g.session.options.quality=qa_quality
	g.session.apply()
	verify(g.sun.quality==qa_quality and is_equal_approx(g.get_viewport().scaling_3d_scale,[.62,.8,1.][qa_quality]),"Qualidade solicitada")
	await wait_frames(12)
	await take("inicio")
	await key(KEY_TAB)
	verify(g.mode=="journal","journal")
	await key(KEY_TAB)
	await key(KEY_ESCAPE)
	verify(g.mode=="pause","pause")
	await key(KEY_ESCAPE)
	if route in ["pizza","van","recado"]:

		if route in ["pizza","recado"]:
			await walk(-1.6,23.9)
			await wait_frames(120)
			await take("guarita")
			await wait_frames(815)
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
		await take("entregador")
		await use_id("beto")
		await take("beto")
		verify(not g.chat.options.is_empty() and (g.chat.options[0][1]=="sabores")==(route in ["pizza","recado"]),"PIZ-02")
		await choose()
		await choose()
		await wait_frames(80)
		await walk(0,19.65)
		await walk(0,13.58)
		await walk(11.92,10.51)
		await walk(11.97,4.51)
		await walk(10.04,4.19,false)
		await use_id("bancada")
		await take("pizza")
		verify(g.state.has("entregue"),"pizza entregue")
	elif route=="acao":
		await walk(-1.78,20.85)
		await face_to(-1.87,19.29)
		for b in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_LEFT]:
			var click:=InputEventMouseButton.new()
			click.button_index=b
			click.pressed=true
			g._input(click)
			click.pressed=false
			if b==MOUSE_BUTTON_LEFT: g._input(click)
		var release:=InputEventMouseButton.new()
		release.button_index=MOUSE_BUTTON_RIGHT
		g._input(release)
		verify(g.state.alarms==1 and g.state.incidents==1,"ação")
		await wait_frames(60)
		await walk(.1,19.92)
		await walk(.1,13.52)
		await walk(0,7.41)
		await walk(-16.98,7.19)
		await walk(-17.1,-8.76)
		await walk(-17.14,7.29)
		await walk(0.,7.27)
		await wait_frames(90)
	elif route=="ordem":
		await walk(12.21,24.27)
		await use_id("lucas")
		await choose(1)
		await choose()
		await walk(12.27,21.45)
		await use_id("ordem")
		await walk(6.23,22.67)
		await walk(.19,20.83)
		await walk(.15,13.51)
		verify(g.state.role=="apoio","ordem de serviço")
	elif route in ["social","stairs","jornal","radio","planta"]:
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
	if route=="radio": await broadcast()
	if route=="planta": await carbon()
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
	done()

func complete() -> void:
	if route in ["pizza","van","recado"]:
		await walk(11.9,4.38,false)
		await walk(11.88,6.64)
		await walk(0,6.65)
	elif route=="muro":
		await walk(21.03,10.56)
		await walk(1.55,10.72)
		await walk(.12,7.62)
	await walk(0,4.19)
	if route=="van":
		await captive()
		await host()
		await files()
	elif route=="acao":
		await host()
		await captive()
		await files()
	elif route=="ordem":
		await files()
		await host()
		await captive()
	elif route=="social":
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
		await take("resultado")
		g.get_viewport().get_texture().get_image().save_png("res://builds/resultado.png")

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
	if route=="recado":
		await choose(g.chat.options.size()-2)
		verify(g.state.has("numero") and g.chat.node=="varandinha","Telefone de Lurdes")
	if route=="van":
		await choose(g.chat.options.size()-1)
		verify(g.state.companion=="espera","EXT-03")
		await use_id("rafael")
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
	if route=="recado" and not failed:
		await walk(-11.79,-2.,false)
		await wait_frames(93)
		await use_id("telefone")
		await take("ligacao")
		await choose()
		await choose()
		verify(g.state.has("recado") and g.state.has("ouviu"),"Rafael fala com a mãe")
		await key(KEY_TAB)
		await take("diario")
		await key(KEY_RIGHT)
		await take("pessoas")
		await key(KEY_RIGHT)
		await take("acervo")
		await key(KEY_E)
		verify(g.mode=="inspect" and g.reading=="provas","Reler provas")
		await key(KEY_ESCAPE)
		verify(g.mode=="journal" and g.ui.notebook.tab==2,"Voltar ao acervo")
		await key(KEY_TAB)
		verify(g.mode=="play","Encerrar diário")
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

func gallery(size_x:int=1920,size_y:int=1080) -> String:
	if running: return "busy"
	if is_instance_valid(g): g.queue_free()
	running=true
	verdict="running"
	route="photos"
	frame=0
	last="Capturas"
	make_gallery.call_deferred(size_x,size_y)
	return "photos"

func make_gallery(sx:int,sy:int) -> void:
	if studio and is_instance_valid(studio):
		studio.queue_free()
	studio=make_stage(sx,sy)
	g=load("res://main.tscn").instantiate()
	g.testing=true
	g.get_node("Casa").art.local_enabled=with_extras
	studio.add_child(g)
	g.mode="photo"
	var photos:RefCounted=load("res://tests/photos.gd").new()
	await photos.run(g,false)
	running=false
	verdict="PASS"
	last=str(studio.get_texture().get_size())
	studio.render_target_update_mode=SubViewport.UPDATE_DISABLED

func show_pose(id:String) -> String:
	if running or not is_instance_valid(g): return "busy"
	var photos:RefCounted=load("res://tests/photos.gd").new()
	studio.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	photos.run(g,false,id)
	return id

func resolution(x:int,y:int) -> void:
	get_window().size=Vector2i(x,y)

func preview() -> String:
	if running: return "busy"
	running=true
	verdict="running"
	last="Catálogo"
	route="models"
	inspect_assets.call_deferred()
	return "preview"

func inspect_assets() -> void:
	var stage:RefCounted=load("res://tests/catalog_view.gd").new()
	await stage.run(self,"props")
	await stage.run(self,"people")
	running=false
	verdict="PASS"

func show_rig(actor_id:String) -> Array:
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	doc.append_from_file("res://builds/catalog/models/"+actor_id+".glb",state)
	var model:=doc.generate_scene(state)
	add_child(model)
	var skel:=model.find_child("*keleton*",true,false) as Skeleton3D
	var result:=[str(model.transform),str(skel.global_transform)]
	for name_bone in ["Hips","Head","LeftArm","RightArm","LeftHand","LeftFoot","LeftToeBase"]:
		var index:=skel.find_bone(name_bone)
		result.append([name_bone,str(skel.global_transform*skel.get_bone_global_rest(index))])
	model.queue_free()
	return result

func sheet() -> void:
	var stage:RefCounted=load("res://tests/catalog_view.gd").new()
	await stage.run(self,"people")

func checks() -> String:
	if running:return "busy"
	if is_instance_valid(g):g.queue_free()
	verdict="running"
	running=true
	route="checks"
	frame=0
	run_checks.call_deferred()
	return "checks"

func run_checks() -> void:
	var results:Dictionary={}
	var failures:=0
	Engine.time_scale=3.
	Engine.physics_ticks_per_second=180
	Engine.max_physics_steps_per_frame=24
	for id in ["logic","social","save","camera"]:
		last=id
		var suite:Node=load("res://tests/check_"+id+".gd").new()
		add_child(suite)
		var result:Array=await suite.run()
		results[id]=result
		failures+=result[1]
		suite.queue_free()
		await get_tree().process_frame
	Engine.time_scale=1.
	Engine.physics_ticks_per_second=60
	Engine.max_physics_steps_per_frame=8
	running=false
	verdict="PASS" if failures==0 else "FAIL"
	latest=str(results)
	var log:=FileAccess.open("res://builds/qa_checks.log",FileAccess.WRITE)
	log.store_line(verdict+" "+latest)

func broadcast() -> void:
	await walk(0,4.12)
	await walk(1.82,4.08)
	await walk(1.82,-7.27)
	await walk(7.3,-7.27)
	await walk(9.,-8.,false)
	await use_id("radio")
	if not verify(g.mode=="radio","Rádio no mundo"): return
	await key(KEY_RIGHT)
	await wait_frames(46)
	await take("radio")
	verify(g.state.has("placar"),"94,7")
	await key(KEY_LEFT)
	await wait_frames(43)
	verify(g.state.has("frequencia"),"89,1")
	await key(KEY_E)
	verify(g.mode=="play","Deixar rádio")
	await walk(7.22,-7.12)
	await walk(1.88,-7.36)
	await walk(.21,-7.72)
	await walk(.11,-12.52)
	await walk(-3.1,-13.46)
	await walk(-5.64,-14.4,false)
	await walk_up("paulo")
	await choose()
	await choose()
	verify(g.state.has("dedicatoria"),"A virada")

func walk_up(id:String) -> void:
	if failed: return
	for i in 4:
		var person:Vector3=g.actors[id].position
		if person.distance_to(g.hero.position)<1.94: break
		await walk(person.x,person.z)
	await use_id(id)

func carbon() -> void:
	await walk(0,4.12)
	await walk(4.35,4.12,false)
	await walk(4.35,-7.)
	await walk(-2.18,-7.14)
	await walk_up("alvaro")
	await choose()
	await choose()
	await choose()
	verify(g.state.has("planta"),"Falar com o engenheiro")
	await walk(4.35,-7.)
	await walk(4.35,4.13)
	await walk(.17,4.12)
	await walk(0,10.81)
	await walk(19.96,10.92)
	await walk(21.42,8.89)
	await use_id("croqui")
	verify(g.state.has("croqui"),"Via da garagem")
	await walk(20.,10.86)
	await walk(.08,10.88)
	await walk(.11,4.17)
	await walk(4.35,4.12,false)
	await walk(4.35,-7.)
	await walk(-2.18,-7.14)
	await walk_up("alvaro")
	await choose()
	await choose()
	verify(g.state.has("assinou"),"A quarta via")
