extends SceneTree
## Small perception fixtures, separate from the uninterrupted traversal tests.
const State=preload("res://scripts/mission.gd")
var errors:=0
func _initialize() -> void: run.call_deferred()
func expect(ok:bool,id:String) -> void:
	if not ok:
		printerr("FAIL ",id)
		errors+=1
	else: print("OK ",id)
func tick(n:int) -> void:
	for i in n: await physics_frame
func run() -> void:
	var g:Node=load("res://main.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	await tick(8)
	var guard:Node=g.actors.ivo
	guard.route=[]
	guard.position=Vector3(1.9,0,3.7)
	guard.rest_angle=0.
	guard.rotation.y=0.
	g.hero.position=Vector3(1.9,0,1.3)
	g.state.apply("favor")
	g.state.apply("kit")
	g.state.apply("pedido")
	g.state.apply("sabores")
	await tick(110)
	expect(guard.suspicion>.2 and g.actors.beto.suspicion==0,"SOC-07 local")
	await tick(140)
	expect(g.mode=="dialogue" and g.chat.node=="aborda","SOC-02 abordagem")
	if g.mode=="dialogue":
		expect(g.chat.options[0][1]=="passar","SOC-03 pista")
		g.decide(0)
		g.decide(0)
		expect(g.state.access("Salão")==State.Access.LIVRE,"SOC-03 resolvido")
		await tick(80)
		expect(g.mode=="play" and guard.suspicion==0.,"SOC-01")
		g.state.cleared.clear()
		guard.grace=0.
		await tick(257)
		g.decide(1)
		g.decide(0)
		await tick(90)
		expect(g.truce>0. and g.state.alert<=0 and g.mode=="play","SOC-04")
		await tick(950)
		expect(g.chat.node=="fora","SOC-05 nova abordagem")
		g.decide(1)
		expect(g.state.alert>0 and g.state.alarms==1,"SOC-05 alerta")
		await tick(130)
		expect(g.state.hp<100,"ALT-03 risco")
	expect(not g.can_see(Vector3(-4,1.,18.36),Vector3(-4,1.,16.61)),"oclusão")
	print("SOCIAL errors=",errors)
	quit(1 if errors else 0)
