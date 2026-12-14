extends Node
var loops:Dictionary={}
var files:Dictionary={}
var game:Node
var step:=0
var enabled:=true
var receiver:=AudioStreamPlayer.new()

func start(g:Node) -> void:
	game=g
	for id in ["music","sfx","dialogue"]:
		if AudioServer.get_bus_index(id)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,id)
	enabled=DisplayServer.get_name()!="headless"
	if not enabled: return
	for id:String in ["car_door_close","car_engine_start_up","car_acceleration"]:
		files[id]=load("res://assets/som/"+id+".ogg")
	for id:String in ["chamada","sintonia","arquibancada","plantao","serenata","vidro","pulso","vento","mata","agua","louca","porta","nota","impacto","papel","piso1","piso2","piso3","rua1","rua2","rua3","madeira1","madeira2","madeira3"]:
		files[id]=load("res://assets/som/"+id+".wav")
	for id:String in ["vidro","pulso","vento","mata","agua","louca"]:
		var stream:AudioStreamWAV=files[id]
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_end=stream.get_length()*stream.mix_rate
		var emitter:Node
		if id in ["mata","agua","louca"]:
			emitter=AudioStreamPlayer3D.new()
			add_child(emitter)
			emitter.max_distance=45 if id=="mata" else 19
			emitter.unit_size=10. if id=="mata" else 3.8
			emitter.position={"mata":Vector3(-11,4,18),"agua":Vector3(12,.73,-14),"louca":Vector3(12,1.27,1)}[id]
		else:
			emitter=AudioStreamPlayer.new()
			add_child(emitter)
		emitter.stream=stream
		emitter.bus="music" if id in ["vidro","pulso"] else "sfx"
		emitter.volume_db=-48.
		emitter.play()
		loops[id]=emitter
	add_child(receiver)
	receiver.bus="sfx"
	game.hero.footstep.connect(foot)

func tune(id:String) -> void:
	if not enabled: return
	receiver.stop()
	if id=="": return
	var stream:AudioStreamWAV=files[id]
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=int(stream.get_length()*stream.mix_rate)
	receiver.stream=stream
	receiver.volume_db=-24. if id=="sintonia" else -14.
	receiver.play()

func foot() -> void:
	step=(step+1)%3
	var kind:="rua" if game.current_zone in ["Estrada","Jardim"] else ("madeira" if game.current_zone in ["Galeria","Escritório","Varanda"] else "piso")
	play(kind+str(step+1),-22. if game.hero.crouching else (-11. if game.hero.pace>3 else -16.))

func play(id:String,db:float=-16.) -> void:
	if not enabled: return
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.bus="sfx"
	p.volume_db=db
	p.stream=files[id]
	p.finished.connect(p.queue_free)
	p.play()

func _process(dt:float) -> void:
	if loops.is_empty(): return
	var outside:bool=game.current_zone in ["Jardim","Estrada","Varanda"]
	var menu:bool=game.mode in ["menu","pause","journal","settings"]
	var goal:={"vidro":-15. if menu else -21.,"pulso":-15. if game.state.alert>0. else -49.,"vento":-23. if outside else -37.,"mata":-19.,"agua":-18.,"louca":-16.}
	if game.mode=="radio": goal.vidro=-42.
	for id:String in goal:
		loops[id].volume_db=move_toward(loops[id].volume_db,goal[id],dt*19.)
