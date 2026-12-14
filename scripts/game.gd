extends Node3D
const Thouse=preload("house.gd")
const Tlighting=preload("lighting.gd")
const Tplayer=preload("player.gd")
const Actor=preload("actor.gd")
const NPC=preload("npc.gd")
const Routes=preload("res://data/routes.gd")
const State=preload("mission.gd")
const Book=preload("res://data/dialogues.gd")
const Dialogue=preload("dialogue.gd")
const Screen=preload("ui.gd")
@onready var house:Thouse=$Casa
@onready var sun:Tlighting=$Entardecer
@onready var hero:Tplayer=$Agente
@onready var camera:Camera3D=$Camera3D
var radio:=preload("radio.gd").new()
var chatter:=preload("chatter.gd").new()
var sound:=preload("audio.gd").new()
var session:=preload("session.gd").new()
var state:=State.new()
var chat:=Dialogue.new()
var ui:=Screen.new()
var reading:=""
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
var challenge_id:=""
var truce:=0.
var action_timer:=0.
var hit_grace:=0.
var recovery:=0.
var recoveries:=0
var trail:Array[Vector3]=[]
var nav:=preload("nav.gd").new()
var dialogue_camera:=preload("conversation_camera.gd").new()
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
		var logical:=InputEventKey.new()
		logical.keycode=bindings[key]
		InputMap.action_add_event(key,logical)
	var ctrl:=InputEventKey.new()
	ctrl.physical_keycode=KEY_CTRL
	InputMap.action_add_event("baixo",ctrl)
	house.build()
	add_child(nav)
	nav.generate(house)
	sun.setup(house)
	hero.start(camera)
	spawn("beto","guarda",Vector3(-1.87,0,19.29),-2.72,"965b3b",1.04)
	spawn("nilo","guarda",Vector3(-3.95,0,20.4),-1.79,"d0976d",.969)
	spawn("juninho","entrega",Vector3(-10.41,0,22.39),-2.56,"bd794d",.965)
	spawn("celia","cozinha",Vector3(9.3,0,1.26),2.93,"b98061",.941)
	spawn("ivo","guarda",Vector3(3.69,0,14.52),.46,"a36446",1.03)
	spawn("lia","visita",Vector3(-12.65,0,-4.51),-.89,"d8a17e",.942)
	spawn("rafael","preso",Vector3(-11.46,-3.8,2.43),.08,"bd805b",.99)
	spawn("augusto","alvo",Vector3(-8.19,0,-4.55),1.38,"dba17d",1.054)
	spawn("marcelo","chefe",Vector3(7.22,3.8,-7.21),1.34,"8a573c",1.055)
	spawn("mauro","guarda",Vector3(-1.,-3.8,-2.16),.31,"bc8968",.992)
	spawn("lucas","motorista",Vector3(12.68,0,22.97),-2.81,"976348",1.02)
	spawn("rui","motorista",Vector3(-4.53,0,-11.8),-2.1,"cf9974",1.012)
	spawn("vera","visita",Vector3(3.7,0,-11.68),1.54,"ab7055",.978)
	spawn("dora","cozinha",Vector3(9.38,0,-1.49),-.39,"804833",.926)
	spawn("tomas","civil",Vector3(-8.11,0,3.18),1.24,"c49372",1.008)
	spawn("amanda","visita",Vector3(2.53,0,-13.68),-2.25,"9c5d3f",.962)
	spawn("davi","cozinha",Vector3(-11.43,0,-14.7),2.41,"d5a37d",1.01)
	spawn("irene","cozinha",Vector3(-13.32,-3.8,-7.86),-1.7,"a26045",.946)
	spawn("jair","apoio",Vector3(20.48,0,-10.37),1.58,"e0a781",.973)
	spawn("pedro","apoio",Vector3(18.85,0,6.73),2.08,"a46a47",1.04)
	spawn("marta","cozinha",Vector3(11.04,0,-7.113),-2.15,"a7653c",.945)
	spawn("alvaro","motorista",Vector3(-2.58,3.8,-8.41),.62,"b98f76",.99)
	spawn("paulo","apoio",Vector3(-7.14,0,-15.62),-2.91,"875136",1.017)
	chat.state=state
	state.changed.connect(on_event)
	var layer:=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.setup(self)
	add_child(sound)
	sound.start(self)
	if OS.has_feature("editor") and "--shots" in OS.get_cmdline_user_args():
		testing=true
		mode="photo"
		var photos:RefCounted=load("res://tests/photos.gd").new()
		await photos.run(self)
	else: session.start(self)

func spawn(id:String,style:String,p:Vector3,a:float,tint:String,height:float) -> void:
	var npc:=NPC.new()
	add_child(npc)
	npc.local_enabled=house.art.local_enabled
	npc.setup(id,style,tint,height)
	npc.position=p
	npc.rotation.y=a
	npc.plan(Routes.ROUTES.get(id,[]))
	actors[id]=npc

func switch(next:String) -> void:
	mode=next
	if mode=="journal": ui.notebook.enter(self)
	if next in ["journal","dialogue","pause","inspect"]: sound.play("papel")
	ui.focus=0
	ui.regions.clear()
	hero.aiming=false
	if not testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" else Input.MOUSE_MODE_VISIBLE
	ui.queue_redraw()

func on_event(id:String) -> void:
	if id in ["cela","aberto"]: sound.play("porta")
	elif id in State.GOALS or id in State.NOTES: sound.play("nota",-21.)
	if id in ["dentro","entregue","resgate","provas","alvo","publicado","luzes","recado","assinou","dedicatoria","croqui","numero"]:
		session.pending=true
		session.timer=.84
	match id:
		"recado": tip("Deixa a luz acesa   /   Lurdes recebeu o recado")
		"numero": tip("Deixa a luz acesa   /   Telefone do escritório")
		"planta": tip("A quarta via   /   Procure a bolsa na garagem")
		"croqui": tip("A quarta via   /   Volte à galeria com a planta")
		"assinou": tip("A quarta via   /   Depoimento confirmado")
		"dedicatoria": tip("A virada   /   Aposta encerrada")
		"publicado": tip("A escola de papel    /    Matéria confirmada")
		"resgate":
			state.set_once("aberto")
			tip("Rafael libertado    /    Converse para mudar a ordem")
		"provas": tip("Objetivo concluído    /    Arquivos recuperados")
		"alvo": tip("Objetivo concluído    /    Augusto Ferraz")
		"pedido": tip("Pista registrada    /    O pedido do Beto")
		"aberto": tip("Entrada autorizada    /    "+State.NAMES[state.role])
		"dentro":
			phone_index=Book.PHONE.size()
			ui.subtitle=""
			tip("Objetivos disponíveis    /    TAB")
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
		if id=="rafael" and not state.has("cela"): continue
		if id=="telefone" and (not state.has("numero") or state.has("recado")): continue
		if id=="croqui" and (not state.has("planta") or state.has("croqui")): continue
		if id=="album" and state.has("foto_turma"): continue
		if id=="cela" and state.has("cela"): continue
		if id=="provas" and state.has("provas"): continue
		if id=="bancada" and not state.pizza(): continue
		if id=="ordem" and (not state.has("ordem") or state.has("servico")): continue
		if id=="van" and (state.has("caixa") or state.has("entregue")): continue
		var pos:Vector3=actors[id].position+Vector3.UP*1.3 if person else house.points[id][0]
		var rel:=pos-hero.position-Vector3.UP*1.21
		var dist:=rel.length()
		if dist>2.65 or camera.is_position_behind(pos): continue
		var dot:=rel.normalized().dot(-camera.basis.z)
		if dot<-.25 and dist>1.05: continue
		var score:=dist-dot*.91
		if id=="rafael" and state.companion=="junto": score+=.46
		if id=="telefone" and not state.has("provas") and dot<.94: score+=.27
		if score>=best: continue
		if not can_see(hero.position+Vector3.UP*1.42,pos): continue
		best=score
		nearby=id
		ui.prompt="Conversar   /   "+Book.PEOPLE[id] if person else house.points[id][1]
		if id=="van" and not state.has("favor"): ui.prompt="Examinar a van"

func converse(id:String,override:String="") -> void:
	chatter.reset(self)
	var person:Actor=actors[id]
	state.set_once("contato_"+id)
	chat.begin(id,current_zone,override)
	person.talking=true
	hero.turn(person.position-hero.position,1.)
	person.turn(hero.position-person.position,1.)
	dialogue_camera.begin(self)
	ui.overhead={id:""}
	switch("dialogue")

func call_home() -> void:
	chatter.reset(self)
	var near:bool=state.companion=="junto" and actors.rafael.position.distance_to(hero.position)<3.5
	state.set_once("contato_mae")
	chat.begin("mae",current_zone,"mae_perto" if near else "mae")
	dialogue_camera.phone(self)
	ui.overhead.clear()
	sound.play("chamada")
	switch("dialogue")

func close_chat() -> void:
	if mode!="dialogue": return
	if challenge_id!="": resolve("recuar")
	if actors.has(chat.speaker): actors[chat.speaker].talking=false
	state.talks+=1
	dialogue_camera.restore(self)
	ui.overhead.clear()
	chat.node=""
	switch("play")

func decide(i:int) -> void:
	if mode=="dialogue":
		var effect:=chat.choose(i)
		if effect in ["passar","recuar","insistir"]: resolve(effect)
		if effect=="alvo": eliminate(actors.augusto)
		if effect=="invalido": tip("Termine a entrega primeiro.")
		if chat.node.is_empty(): close_chat()
		ui.focus=0
		ui.queue_redraw()
	elif mode not in ["journal","ending"]: session.choose(i)

func interact() -> void:
	if nearby=="": return
	if actors.has(nearby):
		if state.alert>0 and actors[nearby].security:
			tip("Agora não dá para conversar.")
			return
		converse(nearby)
		return
	match nearby:
		"telefone": call_home()
		"radio": radio.open(self)
		"croqui": state.apply("croqui")
		"ordem":
			if state.apply("servico"):
				hero.dress("apoio")
				tip("Ordem de serviço    /    Iluminação da piscina")
		"album":
			state.apply("foto_turma")
			house.album.visible=false
			tip("Turma de 1998    /    Amanda está na varanda da piscina",4.)
		"agenda":
			state.apply("voo")
			tip("Partida antecipada    /    Ferraz vai ao aeroporto depois do brinde")
		"jornal":
			state.apply("reuniao")
			tip("A Voz da Serra    /    Instituto anuncia 4ª reforma de escola fechada",4.4)
		"painel":
			if state.has("servico"):
				state.set_once("luzes")
				state.cleared["Varanda"]=state.time+180.
				house.status_light.hide()
				tip("Piscina iluminada    /    Serviço registrado na varanda")
			else: tip("Iluminação pendente    /    Falar com Lucas")
		"bilhete":
			state.apply("bilhete")
			tip("Registro de turno    /    Rafael · Depósito 03 · sem visitas",4.)
		"cela":
			if state.has("bilhete") or state.has("celia"):
				state.set_once("cela")
				tip("Depósito 03    /    Porta liberada")
			else: tip("Ocupado    /    Consulte o registro de turno junto à escada")
		"safra":
			state.apply("caderno")
			tip("1999    /    Reservado no escritório de A. Ferraz")
		"retrato":
			state.apply("catalogo")
			tip("1999    /    O recorte verde coincide com o livro da mesa")
		"provas":
			if state.apply("provas"):
				house.ledger.hide()
				subtitle("Contato","Recebi os arquivos. "+("Agora traga o Rafael." if state.has("resgate") else "Falta encontrar o Rafael lá embaixo."),4.3)
			else: tip("Qual volume? Uma anotação cita a foto de inauguração nesta sala.",4.)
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
				session.outcome()
			else: tip("Falta   /   "+("  •  ".join(state.missing()) if not state.missing().is_empty() else "Traga Rafael até o carro"),4.)
	if nearby in Screen.Dossier.PAGES and (nearby!="provas" or state.has("provas")):
		reading=nearby
		state.set_once("lido_"+reading)
		switch("inspect")

func ambient(dt:float) -> void:
	if state.time>tip_end: ui.tip=""
	if state.time>subtitle_end: ui.subtitle=""
	var near_gate:=hero.position.distance_to(actors.beto.position)<6.5 and hero.position.z>18.
	if near_gate and not state.has("pedido") and not state.has("aberto") and not actors.beto.dead and not actors.nilo.dead:
		phone_index=Book.PHONE.size()
		ui.subtitle=""
		chatter.reset(self)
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
		if phone_index>=Book.PHONE.size() and ui.subtitle=="": chatter.tick(self,dt)
	for id:String in ["beto","nilo"]:
		actors[id].talking=ui.overhead.has(id)

func _physics_process(dt:float) -> void:
	if mode=="radio":
		radio.tick(self,dt)
		return
	if mode=="ending":
		session.finale(dt)
		return
	if mode not in ["play","photo","dialogue"]: return
	session.tick(dt)
	if mode=="play":
		state.time+=dt
		hit_grace=maxf(0.,hit_grace-dt)
		action_timer=maxf(0.,action_timer-dt)
		if hero.is_on_floor() and (trail.is_empty() or hero.position.distance_to(trail.back())>.72):
			trail.append(hero.position)
			if trail.size()>30: trail.pop_front()
		var target_dusk:=clampf(state.time/1800.+state.history.size()*.275,0.,1.)
		if absf(target_dusk-sun.dusk)>.002: sun.apply(move_toward(sun.dusk,target_dusk,dt*.078))
		if vault_time>0:
			vault_time=maxf(0.,vault_time-dt)
			var k:=1.-vault_time/.74
			hero.position=vault_from.lerp(vault_to,k)+Vector3.UP*sin(PI*k)*1.13
			hero.animate(dt,2.,true)
		else:
			hero.walk(dt)
		hero.camera_tick(dt)
		for l in house.pool_lights: l.visible=state.has("luzes") or sun.dusk>.54
		house.water.set_shader_parameter("night",1. if state.has("luzes") else sun.dusk)
		current_zone=state.zone(hero.position)
		if hero.position.z<17.61 and vault_time<=0: state.enter()
		ui.zone=current_zone
		ambient(dt)
		select_target()
	elif mode=="dialogue":
		dialogue_camera.tick(self,dt)
		hero.animate(dt,0.)
	house.cell_door.position.x=move_toward(house.cell_door.position.x,-13.38 if state.has("cela") else -11.3,dt*2.9)
	house.gate.position.x=move_toward(house.gate.position.x,4.23 if state.has("aberto") else 0.,dt*3.1)
	if mode=="play":
		truce=maxf(0.,truce-dt)
		state.alert=maxf(0.,state.alert-dt)
		ui.danger=0.
		ui.warning="Alerta    /    %ds"%ceili(state.alert) if state.alert>0 else ("Recue    /    %ds"%ceili(truce) if truce>0 and state.access(current_zone)>0 else "")
	for npc:NPC in actors.values():
		if mode=="photo": npc.animate(dt,0.)
		else:
			npc.tick(self,dt)
			if npc.security and not npc.dead:
				ui.danger=maxf(ui.danger,npc.suspicion)
	ui.queue_redraw()

func key_value(ev:InputEventKey) -> int:
	var key:int=ev.keycode if ev.keycode!=KEY_NONE else ev.physical_keycode
	return KEY_ENTER if key==KEY_KP_ENTER else key

func _input(ev:InputEvent) -> void:
	if testing and mode=="photo": return
	if mode=="journal":
		ui.notebook.input(self,ev)
		return
	if mode=="radio":
		radio.input(self,ev)
		return
	if mode=="inspect":
		var close_key:bool=ev is InputEventKey and ev.pressed and not ev.echo and key_value(ev) in [KEY_ESCAPE,KEY_SPACE,KEY_E,KEY_ENTER]
		var click:bool=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT
		if close_key or click:
			reading=""
			switch("journal" if ui.notebook.reviewing else "play")
		return
	if mode=="play":
		if ev is InputEventMouseMotion: hero.look(ev.relative)
		if ev is InputEventMouseButton:
			if ev.button_index==MOUSE_BUTTON_RIGHT: hero.aiming=ev.pressed
			if ev.button_index==MOUSE_BUTTON_LEFT and ev.pressed and hero.aiming: act()
		if ev is InputEventKey and ev.pressed and not ev.echo:
			match key_value(ev):
				KEY_E: if vault_time<=0: interact()
				KEY_Q: hero.shoulder*=-1.
				KEY_TAB: switch("journal")
				KEY_ESCAPE: session.open("pause")
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key:int=key_value(ev)
		if mode=="ending":
			if key in [KEY_SPACE,KEY_ESCAPE,KEY_ENTER]: session.open("result")
			return
		if key==KEY_ESCAPE:
			if mode=="dialogue": close_chat()
			elif mode=="pause": switch("play")
			elif mode=="settings": session.open(session.parent)
			return
		if mode=="settings" and key in [KEY_LEFT,KEY_RIGHT]:
			session.choose(ui.focus,-1 if key==KEY_LEFT else 1)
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

func challenge(id:String) -> void:
	if challenge_id!="" or truce>0: return
	challenge_id=id
	actors[id].brain=NPC.Mood.ABORDAGEM
	converse(id,"fora" if state.warnings.get(id,0)>0 else "aborda")

func resolve(effect:String) -> void:
	if challenge_id=="": return
	var npc:NPC=actors[challenge_id]
	npc.suspicion=0.
	npc.grace=13.
	npc.brain=NPC.Mood.ROTINA
	match effect:
		"passar":
			state.cleared[current_zone]=state.time+48.
			tip("Passagem concedida    /    "+current_zone)
		"recuar":
			state.warnings[challenge_id]=state.warnings.get(challenge_id,0)+1
			if state.warnings[challenge_id]>1: alarm(npc)
			else:
				truce=11.
				tip("Advertência    /    Volte para uma área permitida")
		"insistir": alarm(npc)
	challenge_id=""

func alarm(witness:NPC) -> void:
	if state.alert<=0: state.alarms+=1
	state.alert=17.
	truce=0.
	if witness and witness.security and not witness.dead:
		witness.brain=NPC.Mood.CONFRONTO
		witness.last_seen=hero.position
	tip("Identidade comprometida    /    Afaste-se")

func damage(amount:int) -> void:
	if hit_grace>0. or mode!="play": return
	hit_grace=1.32
	sound.play("impacto")
	state.hp=maxi(0,state.hp-amount)
	tip("Ferido    /    %d%%"%state.hp,1.)
	if state.hp<=0:
		session.open("fail")

func rescue_path(npc:NPC,distance:float,dt:float) -> void:
	if distance>10. or npc.stuck>2.2 or (npc.agent.is_navigation_finished() and distance>3.):
		recovery+=dt
	else: recovery=0.
	if recovery>3.2 and trail.size()>2:
		npc.position=trail[trail.size()-3]+Vector3.UP*.08
		npc.velocity=Vector3.ZERO
		npc.last_goal=Vector3.INF
		npc.stuck=0.
		recoveries+=1
		recovery=0.
		print("Rafael / reencontro ",recoveries)

func act() -> void:
	if action_timer>0 or vault_time>0: return
	var best:NPC=null
	var score:=3.05
	for npc:NPC in actors.values():
		if npc.dead or (npc.who!="augusto" and not npc.security): continue
		var rel:=npc.position-hero.position
		if rel.normalized().dot(-camera.basis.z)<.36 or rel.length()>2.3: continue
		if npc.who=="augusto" and not state.has("dentro"): continue
		if not can_see(hero.position+Vector3.UP*1.33,npc.position+Vector3.UP*1.33): continue
		if rel.length()<score:
			best=npc
			score=rel.length()
	if not best:
		tip("Aproxime-se do alvo ou de um segurança",1.6)
		return
	hero.turn(best.position-hero.position,1.)
	hero.gesture=.45
	action_timer=.72
	if best.who=="augusto":
		state.apply("alvo")
	else:
		state.incidents+=1
		state.set_once("aberto")
		alarm(best)
	eliminate(best)

func eliminate(person:NPC) -> void:
	sound.play("impacto")
	person.dead=true
	person.talking=false
	person.brain=NPC.Mood.AFASTADO
	person.suspicion=0.
	hero.gesture=.45
	for npc:NPC in actors.values():
		if npc.dead or npc.who=="rafael": continue
		var delta:=person.position-npc.position
		if delta.length()<6. and -npc.basis.z.dot(delta.normalized())>.18 and can_see(npc.position+Vector3.UP*1.48,person.position+Vector3.UP*1.3):
			alarm(npc)
			break
