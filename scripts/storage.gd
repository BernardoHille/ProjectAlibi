extends RefCounted

const VERSION=3
const ADDED_CAST=["marta","paulo","alvaro"]
var base:="user://casa"
var path:String:
	get: return base+".sav"

func capture(g:Node) -> Dictionary:
	var people:Dictionary={}
	for id:String in g.actors: people[id]=g.actors[id].record()
	return {"version":VERSION,"state":g.state.serialize(),"people":people,"position":g.hero.position,"rotation":g.hero.rotation.y,"yaw":g.hero.yaw,"pitch":g.hero.pitch,"truce":g.truce,"sun":g.sun.dusk,"phone":g.phone_index,"gate":g.gate_index}

func write(g:Node) -> bool:
	if g.vault_time>0 or g.state.alert>0 or g.state.hp<=0 or g.state.has("fim") or g.mode not in ["play","pause"] or not g.hero.is_on_floor(): return false
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_var(capture(g),false)
	f.flush()
	if f.get_error()!=OK: return false
	f.close()
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

func read(g:Node) -> Dictionary:
	for suffix in ["",".bak"]:
		var file:String=path+suffix
		if not FileAccess.file_exists(file): continue
		var f:=FileAccess.open(file,FileAccess.READ)
		if not f or f.get_length()<48 or f.get_length()>1000000: continue
		var obj:Variant=f.get_var(false)
		if typeof(obj)!=TYPE_DICTIONARY: continue
		var data:Dictionary=obj
		if data.get("version") not in [2,VERSION]: continue
		if not data.has_all(["state","people","position","rotation","yaw","pitch","truce","sun","phone","gate"]): continue
		if typeof(data.state)!=TYPE_DICTIONARY or typeof(data.people)!=TYPE_DICTIONARY: continue
		if data.version==2:
			# Old saves predate these contacts. Initialize only the newcomers.
			for id:String in ADDED_CAST:
				if not data.people.has(id): data.people[id]=g.actors[id].record()
			data.version=VERSION
		if not data.state.has_all(g.state.serialize().keys()) or not data.people.has_all(g.actors.keys()): continue
		if typeof(data.position)!=TYPE_VECTOR3 or not data.position.is_finite() or data.position.y< -4.1: continue
		if not data.state.role in g.state.PERMISSIONS or data.state.hp<=0: continue
		var ok:=true
		for id:String in g.actors:
			if typeof(data.people[id])!=TYPE_DICTIONARY or not data.people[id].has_all(g.actors[id].record().keys()): ok=false
		if ok: return data
	return {}

func restore(g:Node,data:Dictionary) -> void:
	g.state.restore(data.state)
	g.hero.position=data.position+Vector3.UP*.024
	g.hero.rotation.y=data.rotation
	g.hero.velocity=Vector3.ZERO
	g.hero.yaw=data.yaw
	g.hero.pitch=data.pitch
	g.hero.dress(g.state.role)
	g.hero.carrying=g.state.has("caixa")
	g.hero.animate(.01,0.)
	g.current_zone=g.state.zone(g.hero.position)
	g.truce=data.truce
	g.sun.apply(data.sun)
	g.phone_index=data.phone
	g.gate_index=data.gate
	for id:String in g.actors: g.actors[id].restore(data.people[id])
	g.house.cell_door.position.x=-13.38 if g.state.has("cela") else -11.3
	g.house.gate.position.x=4.23 if g.state.has("aberto") else 0.
	g.house.box_on_counter.visible=g.state.has("entregue")
	g.house.album.visible=not g.state.has("foto_turma")
	g.house.status_light.visible=not g.state.has("luzes")
	g.house.ledger.visible=not g.state.has("provas")
	g.switch("play")
	g.tip("Ponto de controle restaurado")
