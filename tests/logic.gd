extends SceneTree

const Mission=preload("res://scripts/mission.gd")
const Dialogue=preload("res://scripts/dialogue.gd")
var count:=0
var failed:=0

func check(value:bool,what:String) -> void:
	count+=1
	if not value:
		printerr("FAIL ",what)
		failed+=1

func _initialize() -> void:
	for first:bool in [false,true]:
		var m:=Mission.new()
		var d:=Dialogue.new()
		d.state=m
		check(not m.apply("entrega"),"PIZ-04")
		if first: m.set_once("pedido")
		d.begin("juninho","Estrada")
		d.choose(0)
		check(m.apply("kit"),"PIZ kit")
		d.begin("beto","Estrada")
		check((d.options[0][1]=="sabores")==first,"PIZ 1/2")
		d.choose(0)
		check(m.has("gorjeta")==first and m.has("aberto"),"PIZ permissão")
		check(m.access("Serviço")==0 and m.access("Escritório")==2,"SOC 06")
		m.enter()
		check(m.apply("entregue") and not m.pizza() and m.access("Serviço")!=0,"PIZ 03")
		check(not m.apply("entregue"),"entrega única")
		for k:String in d.Book.NODES:
			d.go(k)
			check(not d.options.is_empty(),"choices "+k)
			for c:Array in d.options: check(c[2]=="" or d.Book.NODES.has(c[2]),k+" next")
	for a in ["alvo","seguir","provas"]:
		for b in ["alvo","seguir","provas"]:
			if b==a: continue
			var m:=Mission.new()
			check(not m.extract(true),"EXT 01")
			m.enter()
			check(not m.apply("provas"),"investigar primeiro")
			m.apply("catalogo")
			var order:=[a,b]
			for c in ["alvo","seguir","provas"]:
				if c!=a and c!=b: order.append(c)
			for goal in order:
				check(m.apply(goal),"QST 04 "+goal)
				m.apply(goal)
			check(m.history.size()==3,"QST 05")
			var other:=Mission.new()
			other.restore(m.serialize())
			check(other.history==m.history and other.companion=="junto","restore")
			other.apply("ficar")
			check(not other.extract(true),"EXT 03")
			other.apply("seguir")
			check(not other.extract(false) and other.extract(true) and not other.extract(true),"EXT 02")
			print("Ordem ",order," => ",other.companion)
	print("CHECKS ",count," FAIL ",failed)
	quit(1 if failed else 0)
