extends Node

const Mission=preload("res://scripts/mission.gd")
const Dialogue=preload("res://scripts/dialogue.gd")
var count:=0
var failed:=0

func check(value:bool,what:String) -> void:
	count+=1
	if not value:
		printerr("FAIL ",what)
		failed+=1

func run() -> Array:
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
	var side:=Mission.new()
	var speech:=Dialogue.new()
	speech.state=side
	check(side.threads().is_empty(),"opcionais ocultos")
	for effect in ["publicado","assinou","croqui","recado","ouviu","dedicatoria"]:
		check(not side.apply(effect),"sem pista "+effect)
	side.enter()
	side.apply("planta")
	check(side.threads().size()==1 and side.apply("croqui"),"pasta")
	speech.begin("alvaro","Galeria")
	check(speech.node=="alvaro_volta","engenheiro")
	speech.choose(0)
	check(side.has("assinou") and side.apply("provas") and not side.apply("assinou"),"provas por Álvaro")
	side.apply("numero")
	side.apply("ficar")
	check(not side.apply("ouviu"),"Rafael longe")
	side.apply("seguir")
	check(side.apply("ouviu") and side.has("recado") and not side.apply("recado"),"telefone único")
	side.apply("placar")
	speech.begin("mauro","Subsolo","aborda")
	check(speech.options[0][3]=="placar_ok","placar na adega")
	speech.begin("marcelo","Galeria","aborda")
	check(not speech.allowed("placar_ok"),"placar restrito")
	speech.begin("paulo","Varanda")
	speech.choose(0)
	check(side.has("dedicatoria") and not side.apply("dedicatoria"),"paulo uma vez")
	var memory:=Mission.new()
	memory.restore(side.serialize())
	check(memory.threads()==side.threads() and memory.threads().size()==3,"memória opcional")
	check(memory.history==["provas","resgate"],"história paralela")
	var ending=preload("res://data/epilogue.gd")
	check(ending.reports(Mission.new()).is_empty(),"sem revelar outras histórias")
	check("sopa" in ending.exchange(memory)[0],"jantar")
	memory.apply("foto_turma")
	check(ending.reports(memory).size()==4 and not ending.reports(memory)[0][2],"história pendente")
	memory.apply("publicado")
	check(ending.reports(memory).all(func(row):return row[2]),"quatro histórias concluídas")
	check("entrevista" in ending.reports(memory)[2][1],"Álvaro e a matéria")
	var mother:=Mission.new()
	mother.apply("numero")
	mother.apply("recado")
	check("nunca" in ending.exchange(mother)[1],"recado sem telefonema de Rafael")
	print("CHECKS ",count," FAIL ",failed)
	return [count,failed]
