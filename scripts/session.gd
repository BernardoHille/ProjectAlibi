extends RefCounted
const Store=preload("storage.gd")
var store:=Store.new()
var game:Node
var parent:="menu"
var menu_ids:Array=[]
var options:={"sens":1.,"invert":false,"quality":2,"volume":.8,"sub":true,"orbit":2.88,"fov":60.,"contrast":false,"music":.66,"sfx":.87}
var pending:=false
var timer:=0.
var ending:=0.
var available:=false
var origin:Vector3
var notice:=""
var config_path:="user://preferencias.cfg"

func start(g:Node) -> void:
	game=g
	if game.testing:
		store.base="res://builds/test_%s_%s"%[OS.get_process_id(),game.get_instance_id()]
		config_path=store.base+".cfg"
	var cfg:=ConfigFile.new()
	if cfg.load(config_path)==OK:
		for id:String in options:
			var value:Variant=cfg.get_value("opcoes",id,options[id])
			if typeof(value)==typeof(options[id]): options[id]=value
	apply()
	available=not store.read(game).is_empty()
	var cmd:String=game.get_tree().get_meta("start","menu")
	if game.get_tree().has_meta("start"): game.get_tree().remove_meta("start")
	if cmd=="load" and available: store.restore(game,store.read(game))
	elif cmd=="new" or game.testing: game.switch("play")
	else:
		game.camera.position=Vector3(-3.63,1.82,15.7)
		game.camera.look_at(Vector3(-5.4,3.03,4.82))
		game.camera.fov=47.
		open("menu")

func apply() -> void:
	game.hero.sensitivity=clampf(options.sens,.25,3.)
	game.hero.invert=options.invert
	game.hero.orbit=clampf(options.orbit,1.8,4.)
	game.hero.lens=clampf(options.fov,50,79)
	game.sun.preset(clampi(options.quality,0,2))
	AudioServer.set_bus_volume_db(0,linear_to_db(clampf(options.volume,0,1)))
	for channel in ["music","sfx"]:
		var idx:=AudioServer.get_bus_index(channel)
		if idx>=0: AudioServer.set_bus_volume_db(idx,linear_to_db(clampf(options[channel],0,1)))

func save_options() -> void:
	var cfg:=ConfigFile.new()
	for key:String in options: cfg.set_value("opcoes",key,options[key])
	cfg.save(config_path)

func add(key:String,title:String) -> void:
	menu_ids.append(key)
	game.ui.selection.append(title)

func open(id:String) -> void:
	notice=""
	menu_ids.clear()
	game.ui.selection.clear()
	if id!="settings": parent=id
	match id:
		"pause":
			add("resume","Continuar")
			add("save","Salvar ponto de controle")
			if available: add("load","Voltar ao ponto de controle")
			add("restart","Reiniciar missão")
			add("settings","Configurações")
			add("home","Menu principal")
		"menu":
			if available: add("load","Continuar")
			add("new","Nova operação" if available else "Jogar")
			add("settings","Configurações")
			add("exit","Sair")
		"result","fail":
			if id=="fail" and available: add("load","Retomar do ponto de controle")
			add("new","Reiniciar missão")
			add("home","Menu principal")
		"settings":
			add("quality","Gráficos       "+["Baixo","Médio","Alto"][options.quality])
			add("volume","Volume geral       %d%%"%roundi(options.volume*100))
			add("music","Música       %d%%"%roundi(options.music*100))
			add("sfx","Ambiente e efeitos       %d%%"%roundi(options.sfx*100))
			add("sens","Sensibilidade       %.2f"%options.sens)
			add("invert","Inverter eixo Y       "+("Sim" if options.invert else "Não"))
			add("fov","Campo de visão       %d°"%options.fov)
			add("orbit","Distância de câmera       %.1f m"%options.orbit)
			add("sub","Legendas ambientes       "+("Sim" if options.sub else "Não"))
			add("contrast","Alto contraste       "+("Sim" if options.contrast else "Não"))
			add("back","Voltar")
	game.switch(id)

func choose(i:int,step:int=1) -> void:
	if i<0 or i>=menu_ids.size(): return
	var key:String=menu_ids[i]
	if game.mode=="settings":
		match key:
			"back":
				open(parent)
				return
			"quality": options.quality=posmod(options.quality+step,3)
			"invert","sub","contrast": options[key]=not options[key]
			_:
				var bounds:Array={"sens":[.25,3.,.25],"orbit":[1.8,4.,.2],"fov":[50.,78.,2.]}.get(key,[0.,1.,.1])
				var v:float=options[key]+step*bounds[2]
				options[key]=bounds[0] if v>bounds[1]+.001 else (bounds[1] if v<bounds[0]-.001 else clampf(v,bounds[0],bounds[1]))
		apply()
		save_options()
		open("settings")
		game.ui.focus=i
		return
	match key:
		"resume": game.switch("play")
		"save":
			if store.write(game):
				available=true
				open("pause")
				notice="Ponto de controle salvo"
			else: notice="Aguarde o fim do alerta ou da travessia para salvar."
		"settings": open("settings")
		"new","restart","home","load":
			if key=="new" and game.mode=="menu":
				game.hero.camera_tick(.1,true)
				game.camera.fov=game.hero.lens
				game.switch("play")
				return
			if key=="load" and game.mode=="menu":
				var data:=store.read(game)
				if not data.is_empty():
					store.restore(game,data)
					game.hero.camera_tick(.1,true)
				else: notice="Ponto indisponível"
				return
			game.get_tree().set_meta("start",{"home":"menu","restart":"new"}.get(key,key))
			game.get_tree().reload_current_scene.call_deferred()
		"exit": game.get_tree().quit()

func tick(dt:float) -> void:
	if pending and game.mode=="play" and game.state.alert<=0 and game.hero.is_on_floor():
		timer-=dt
		if timer<=0:
			available=store.write(game)
			pending=false
			game.ui.saved_until=game.state.time+2.5 if available else 0.

func outcome() -> void:
	ending=0.
	game.switch("ending")
	origin=game.actors.rafael.position
	game.hero.turn(Vector3(5,0,31)-game.hero.position,1.)
	game.camera.position=Vector3(10.47,1.62,26.49)
	game.camera.look_at(Vector3(5.25,1.22,30.2))
	game.camera.fov=49.

func finale(dt:float) -> void:
	var prev:=ending
	ending+=dt
	if prev<2.6 and ending>=2.6: game.sound.play("car_door_close",-12.)
	if prev<3.3 and ending>=3.3: game.sound.play("car_engine_start_up",-13.)
	if prev<4.8 and ending>=4.8: game.sound.play("car_acceleration",-17.)
	if ending>4.8 and game.house.art.fleet:
		game.house.art.fleet.position.x=6.+2.6*pow(ending-4.8,2.)
	var r:Node=game.actors.rafael
	var t:=clampf(ending/2.4,0.,1.)
	var seat:=Vector3(4.74,0,29.89)
	r.turn(seat-r.position,dt)
	r.position=origin.lerp(seat,t)
	r.animate(dt,1.4 if t<1. else 0.)
	if ending>2.6: r.hide()
	if ending>3.25: game.hero.hide()
	game.hero.animate(dt,0.)
	game.ui.queue_redraw()
	if ending>7.1: open("result")
