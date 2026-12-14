extends RefCounted
const Book=preload("res://data/dialogues.gd")
const State=preload("mission.gd")
var state:State
var speaker:=""
var line:=""
var node:=""
var options:Array=[]
var place:=""

func allowed(condition:String) -> bool:
	match condition:
		"sem_numero": return not state.has("numero")
		"recado_agente": return state.has("recado") and not state.has("ouviu")
		"placar_ok": return speaker=="mauro" and place=="Subsolo" and state.has("placar")
		"patrao_ok": return state.has("visita_autorizada") and place in ["Galeria","Escritório"]
		"piscina_ok": return state.role=="apoio" and place=="Varanda"
		"sem_provas": return not state.has("provas")
		"sem_caixa": return not state.has("caixa")
		"beto_ok": return state.has("gorjeta") and place=="Salão"
		"foto_ok": return state.has("reuniao") and state.role=="visita" and place=="Galeria" and speaker!="marcelo"
		"vinho_ok": return state.has("celia") and place=="Subsolo" and speaker!="marcelo"
	return state.has(condition)

func begin(who:String,zone:String,override:String="") -> void:
	speaker=who
	place=zone
	var id:=who
	if who in ["beto","nilo"]:
		if state.pizza() and not state.has("entrega"): id="pizza"
		elif state.has("aberto"): id="liberado"
	elif who=="marta" and state.has("recado"): id="marta_fim"
	elif who=="paulo" and state.has("dedicatoria"): id="paulo_fim"
	elif who=="alvaro" and state.has("assinou"): id="alvaro_fim"
	elif who=="alvaro" and state.has("croqui"): id="alvaro_volta"
	elif who=="alvaro" and state.has("planta"): id="testemunho"
	elif who=="amanda" and state.has("publicado"): id="publicado"
	elif who=="rafael" and state.has("resgate"): id="solto"
	elif who=="juninho" and state.has("favor"): id="kit"
	elif who=="celia" and state.pizza(): id="cozinha"
	go(id if override=="" else override)

func go(id:String) -> void:
	node=id
	options=[]
	if id.is_empty(): return
	var d:Array=Book.NODES[id]
	line=d[0]
	if id=="retorno":
		var proof:="O livro já está com você? Então temos uma chance." if state.has("provas") else "Livro verde de 1999, no escritório. Anotei tudo lá."
		var host:="Ferraz morreu? Os sócios dele ainda estão soltos." if state.has("alvo") else "Ainda dá tempo de pegar o Ferraz."
		line="Consigo andar. "+proof+" "+host
	elif id=="solto" and state.has("alvo") and state.has("provas"): line="O livro, o Ferraz... acabou? Vamos embora, por favor."
	for o:Array in d[1]:
		if o.size()<4 or allowed(o[3]): options.append(o)

func choose(index:int) -> String:
	if index<0 or index>=options.size(): return ""
	var c:Array=options[index]
	var effect:String=c[1]
	if effect!="" and effect not in ["passar","recuar","insistir"] and not state.apply(effect):
		if not state.has(effect):
			go("")
			return "invalido"
	go(c[2])
	return effect
