extends Node
var errors:=0
var count:=0
func check(ok:bool,detail:String) -> void:
	count+=1
	if ok: print("OK ",detail)
	else:
		errors+=1
		printerr("FAIL ",detail)
func run() -> Array:
	var scene:=load("res://main.tscn") as PackedScene
	var g:Node=scene.instantiate()
	g.testing=true
	add_child(g)
	for i in 20: await get_tree().physics_frame
	# Set a known starting profile so rerunning this suite in the same process is safe.
	g.session.options.quality=2
	g.session.options.invert=false
	g.session.options.volume=.8
	g.session.apply()
	var service:RefCounted=g.session.store
	g.state.apply("favor")
	g.state.apply("kit")
	g.state.apply("entrega")
	g.state.enter()
	g.state.apply("ficar")
	g.state.apply("alvo")
	g.actors.augusto.dead=true
	g.actors.marcelo.suspicion=.55
	g.state.set_once("cela")
	check(service.write(g),"save")
	var pos:Vector3=g.actors.marcelo.position
	var saved:Dictionary=service.read(g)
	check(not saved.is_empty(),"read")
	var previous:Dictionary=saved.duplicate(true)
	previous.version=2
	for id in service.ADDED_CAST: previous.people.erase(id)
	var legacy:=FileAccess.open(service.path,FileAccess.WRITE)
	legacy.store_var(previous,false)
	legacy.close()
	var migrated:Dictionary=service.read(g)
	check(migrated.version==service.VERSION and migrated.people.has_all(service.ADDED_CAST),"v2 elenco")
	check(migrated==saved,"v2 progresso")
	g.state.apply("entregue")
	check(service.write(g),"overwrite")
	g.state.alert=3.
	check(not service.write(g),"block alert")
	var file:=FileAccess.open(service.path,FileAccess.WRITE)
	file.store_string("invalid")
	file.close()
	check(service.read(g)==saved,"backup")
	g.session.open("pause")
	g.session.open("settings")
	g.session.choose(0)
	check(g.sun.quality==0,"quality")
	g.session.choose(5)
	check(g.hero.invert,"invert")
	g.session.choose(1,-1)
	check(g.session.options.volume<.8,"volume")
	g.queue_free()
	await get_tree().process_frame
	g=scene.instantiate()
	g.testing=true
	add_child(g)
	check(g.state.flags.is_empty() and g.state.role=="civil" and g.state.companion=="preso","reset")
	service.restore(g,saved)
	check(g.state.companion=="espera" and g.hero.carrying and g.hero.outfit=="entrega","companion and disguise")
	check(g.actors.marcelo.position==pos and g.actors.marcelo.suspicion==.55 and g.actors.augusto.dead,"npc")
	check(g.state.has("alvo") and not g.state.apply("alvo"),"idempotent")
	for i in 12: await get_tree().physics_frame
	check(g.hero.is_on_floor(),"ground")
	print("SAVE errors=",errors)
	return [count,errors]
