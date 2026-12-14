extends Node3D
const Thouse=preload("house.gd")
const Tlighting=preload("lighting.gd")
const Tplayer=preload("player.gd")
const Actor=preload("actor.gd")
const State=preload("mission.gd")
const Book=preload("res://data/dialogues.gd")
const Dialogue=preload("dialogue.gd")
const Screen=preload("ui.gd")
@onready var house:Thouse=$Casa
@onready var sun:Tlighting=$Entardecer
@onready var hero:Tplayer=$Agente
@onready var camera:Camera3D=$Camera3D
var state:=State.new()
var chat:=Dialogue.new()
var ui:=Screen.new()
var actors:Dictionary={}
var mode:="play"
var testing:=false
var nearby:=""
var tip_end:=0.
var phone_index:=0
var phone_time:=.6
var gate_index:=0
var gate_time:=0.
var ambient_id:=""
var current_zone:="Estrada"
var last_pose:Transform3D
var subtitle_end:=0.
var vault_time:=0.
var vault_from:Vector3
var vault_to:Vector3

func _ready() -> void:
	var bindings:={"frente":KEY_W,"tras":KEY_S,"esq":KEY_A,"dir":KEY_D,"correr":KEY_SHIFT,"baixo":KEY_C}
	for key:String in bindings:
		var k:=InputEventKey.new()
		k.physical_keycode=bindings[key]
		if not InputMap.has_action(key): InputMap.add_action(key)
		InputMap.action_add_event(key,k)
	var ctrl:=InputEventKey.new()
	ctrl.physical_keycode=KEY_CTRL
	InputMap.action_add_event("baixo",ctrl)
	house.build()
	sun.setup(house)
	hero.start(camera)
	spawn("beto","guarda",Vector3(-1.87,0,19.29),-2.72,"965b3b",1.04)
	spawn("nilo","guarda",Vector3(-3.95,0,20.4),-1.79,"d0976d",.969)
	spawn("juninho","entrega",Vector3(-10.41,0,22.39),-2.56,"bd794d",.965)
	spawn("celia","cozinha",Vector3(9.3,0,1.26),2.93,"b98061",.941)
	chat.state=state
	state.changed.connect(on_event)
	var layer:=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.setup(self)
	if OS.has_feature("editor") and "--shots" in OS.get_cmdline_user_args():
		testing=true
		mode="photo"
		await preload("res://tests/photos.gd").new().run(self)
	else: switch("play")

func spawn(id:String,style:String,p:Vector3,a:float,tint:String,height:float) -> void:
	var npc:=Actor.new()
	add_child(npc)
	npc.setup(id,style,tint,height)
	npc.position=p
	npc.rotation.y=a
	actors[id]=npc

func switch(next:String) -> void:
	mode=next
	ui.focus=0
	ui.regions.clear()
	hero.aiming=false
	if not testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" else Input.MOUSE_MODE_VISIBLE
	ui.queue_redraw()

func on_event(id:String) -> void:
	match id:
		"pedido": tip("Pista registrada    /    O pedido do Beto")
		"aberto": tip("Entrada autorizada    /    "+State.NAMES[state.role])
		"dentro": tip("Objetivos disponíveis    /    TAB")
		"favor": tip("Oportunidade    /    Forno do Nono")
		"entregue": tip("Entrega concluída    /    Permissão encerrada")
		_: if State.NOTES.has(id): tip("Nova anotação no diário")

func tip(s:String,seconds:float=3.) -> void:
	ui.tip=s
	tip_end=state.time+seconds

func subtitle(who:String,s:String,seconds:float=3.3) -> void:
	ui.speaker=who
	ui.subtitle=s
	subtitle_end=state.time+seconds

func can_see(a:Vector3,b:Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1|4)).is_empty()

func select_target() -> void:
	nearby=""
	ui.prompt=""
	var best:=4.0
	for id:String in actors.keys()+house.points.keys():
		var person:=actors.has(id)
		if person and actors[id].dead: continue
		if id=="van" and (state.has("caixa") or state.has("entregue")): continue
		var pos:Vector3=actors[id].position+Vector3.UP*1.3 if person else house.points[id][0]
		var rel:=pos-hero.position-Vector3.UP*1.21
		var dist:=rel.length()
		if dist>2.65 or camera.is_position_behind(pos): continue
		var dot:=rel.normalized().dot(-camera.basis.z)
		if dot<-.25 and dist>1.05: continue
		var score:=dist-dot*.91
		if score>=best: continue
		if not can_see(hero.position+Vector3.UP*1.42,pos): continue
		best=score
		nearby=id
		ui.prompt="Conversar   /   "+Book.PEOPLE[id] if person else house.points[id][1]
		if id=="van" and not state.has("favor"): ui.prompt="Examinar a van"

func converse(id:String,override:String="") -> void:
	var person:Actor=actors[id]
	chat.begin(id,current_zone,override)
	person.talking=true
	hero.turn(person.position-hero.position,1.)
	person.turn(hero.position-person.position,1.)
	last_pose=camera.global_transform
	ui.overhead={id:""}
	switch("dialogue")

func close_chat() -> void:
	if mode!="dialogue": return
	actors[chat.speaker].talking=false
	state.talks+=1
	camera.global_transform=last_pose
	ui.overhead.clear()
	chat.node=""
	switch("play")

func decide(i:int) -> void:
	if mode=="dialogue":
		var effect:=chat.choose(i)
		if effect=="invalido": tip("Termine a entrega primeiro.")
		if chat.node.is_empty(): close_chat()
		ui.focus=0
		ui.queue_redraw()
	elif mode=="pause":
		match i:
			0: switch("play")
			1: get_tree().reload_current_scene()
			2: get_tree().quit()

func interact() -> void:
	if nearby=="": return
	if actors.has(nearby):
		converse(nearby)
		return
	match nearby:
		"van":
			if state.apply("kit"):
				hero.dress(state.role)
				hero.carrying=true
				tip("Forno do Nono    /    Leve o pedido à guarita")
			else: tip("Um uniforme dobrado. O entregador está ao lado.")
		"salto":
			vault_time=.74
			vault_from=hero.position
			vault_to=Vector3(23,0,16.94 if hero.position.z>18 else 19.15)
		"bancada":
			if state.apply("entregue"):
				hero.carrying=false
				house.box_on_counter.show()
				subtitle("Dona Célia","Até que enfim! O Beto já tava roendo o rádio.")
			else: tip("Bancada de entregas")
		"carro":
			if state.extract(actors.has("rafael") and actors.rafael.position.distance_to(hero.position)<4.8):
				switch("result")
			else: tip("Falta   /   "+("  •  ".join(state.missing()) if not state.missing().is_empty() else "Traga Rafael até o carro"),4.)

func ambient(dt:float) -> void:
	if state.time>tip_end: ui.tip=""
	if state.time>subtitle_end: ui.subtitle=""
	var near_gate:=hero.position.distance_to(actors.beto.position)<6.5 and hero.position.z>18.
	if near_gate and not state.has("pedido") and not state.has("aberto"):
		phone_index=Book.PHONE.size()
		ui.subtitle=""
		gate_time-=dt
		if gate_time<=0:
			if gate_index>=Book.GATE.size():
				state.set_once("pedido")
				ui.overhead.clear()
			else:
				var pair:Array=Book.GATE[gate_index]
				ambient_id=pair[0].to_lower()
				ui.overhead={ambient_id:pair[1]}
				gate_index+=1
				gate_time=2.9
		elif ambient_id!="": ui.overhead={ambient_id:Book.GATE[gate_index-1][1]}
	else:
		ui.overhead.clear()
		if phone_index<Book.PHONE.size():
			phone_time-=dt
			if phone_time<=0.:
				var pair:Array=Book.PHONE[phone_index]
				phone_time=clampf(pair[1].length()*.055,2.15,4.65)
				subtitle(pair[0],pair[1],phone_time)
				phone_index+=1
	for id:String in ["beto","nilo"]:
		actors[id].talking=ui.overhead.has(id)

func _physics_process(dt:float) -> void:
	if mode not in ["play","photo","dialogue"]: return
	if mode=="play":
		state.time+=dt
		if vault_time>0:
			vault_time=maxf(0.,vault_time-dt)
			var k:=1.-vault_time/.74
			hero.position=vault_from.lerp(vault_to,k)+Vector3.UP*sin(PI*k)*1.13
			hero.animate(dt,2.,true)
		else:
			hero.walk(dt)
		hero.camera_tick(dt)
		current_zone=state.zone(hero.position)
		if hero.position.z<17.61 and vault_time<=0: state.enter()
		ui.zone=current_zone
		ambient(dt)
		select_target()
	elif mode=="dialogue":
		var focus:Vector3=actors[chat.speaker].position+Vector3.UP*1.22
		var desired:=camera.global_transform.looking_at(focus)
		camera.global_transform=camera.global_transform.interpolate_with(desired,1.-exp(-dt*4.))
		camera.fov=lerpf(camera.fov,46.,dt*4.)
		hero.animate(dt,0.)
	house.gate.position.x=move_toward(house.gate.position.x,4.23 if state.has("aberto") else 0.,dt*3.1)
	for npc:Actor in actors.values(): npc.animate(dt,0.)
	ui.queue_redraw()

func _input(ev:InputEvent) -> void:
	if testing and mode=="photo": return
	if mode=="play":
		if ev is InputEventMouseMotion: hero.look(ev.relative)
		if ev is InputEventKey and ev.pressed and not ev.echo:
			match ev.physical_keycode:
				KEY_E: if vault_time<=0: interact()
				KEY_TAB: switch("journal")
				KEY_ESCAPE:
					ui.selection=["Continuar","Reiniciar missão","Sair"]
					switch("pause")
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key:int=ev.physical_keycode
		if key==KEY_ESCAPE or (mode=="journal" and key==KEY_TAB):
			if mode=="dialogue": close_chat()
			else: switch("play")
			return
		var n:int=chat.options.size() if mode=="dialogue" else ui.selection.size()
		if n==0: return
		if key==KEY_UP or key==KEY_W: ui.focus=posmod(ui.focus-1,n)
		if key==KEY_DOWN or key==KEY_S: ui.focus=posmod(ui.focus+1,n)
		if key>=KEY_1 and key<KEY_1+n: decide(key-KEY_1)
		if key==KEY_ENTER or key==KEY_SPACE: decide(ui.focus)
	elif ev is InputEventMouseMotion or ev is InputEventMouseButton:
		for i in ui.regions.size():
			if ui.regions[i].has_point(ev.position):
				ui.focus=i
				if ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT: decide(i)
				break
	ui.queue_redraw()
