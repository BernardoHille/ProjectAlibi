extends RefCounted
## Ambient speech, never routes input to the choice UI.
const SCENES := [
	["fumaca", "", [["rui","Ô, Davi! Essa fumaça toda é da carne?"],["davi","É o carvão que o doutor compra. Diz que é importado."],["rui","Importaram molhado, então."]]],
	["vozinha","celia",[["celia","Escutou? Tossiu de novo."],["dora","Na adega? Achei que o Marcelo tinha esvaziado aquilo."],["celia","Não comenta perto do doutor."]]],
	["sala","varanda",[["lia","Ele vai passar o jantar inteiro no telefone?"],["tomas","Olha lá, já voltou. Do jantar pra varanda e da varanda pro jantar."]]],
	["piscina","",[["vera","Eu tinha trinta e dois alunos na primeira turma."],["amanda","E não sobrou uma foto?"],["vera","Deve ter uma cópia na suíte do Augusto."]]],
	["barulho","",[["lucas","Sim, o carro tá pronto. Mas se ele não sair agora, vai perder o voo."]]],
	["atraso","",[["juninho","Vire à esquerda na porteira... qual das quinze, meu Deus?"]]],
	["repouso","",[["mauro","Três a zero e ainda tem o segundo tempo inteiro."]]],
	["despacho","",[["marcelo","Põe a mala no carro. E deixa a do escritório onde está."]]],
	["safra","",[["irene","Toda noite some uma garrafa daquela reserva. Quem é que anota isso?"]]],
	["noturno","",[["jair","Depois da festa sou eu que tiro copo de dentro dessa piscina."]]],
	["garagem","",[["pedro","Pelo jeito o Lucas não vai voltar cedo hoje."]]]
]
var active:=-1
var index:=0
var time:=0.
var previous:=""
var cooldown:=.4
var check_time:=0.

func reset(g:Node) -> void:
	if previous!="": g.actors[previous].talking=false
	previous=""
	active=-1
	cooldown=2.6
	index=0
	time=0.

func tick(g:Node,dt:float) -> void:
	if g.state.alert>0.:
		reset(g)
		return
	cooldown-=dt
	if cooldown>0: return
	if active<0:
		check_time-=dt
		if check_time>0.: return
		check_time=.28
		var best:=7.5
		for i in SCENES.size():
			var row:Array=SCENES[i]
			if g.state.has("ouvi_"+row[0]): continue
			if row[0]=="atraso" and g.state.has("favor"): continue
			if row[0]=="vozinha" and g.state.has("resgate"): continue
			if row[0]=="sala" and g.state.has("alvo"): continue
			var npc:CharacterBody3D=g.actors[row[2][0][0]]
			var dist:=npc.position.distance_to(g.hero.position)
			if dist>best or npc.dead or not g.camera.is_position_in_frustum(npc.position+Vector3.UP): continue
			if not g.can_see(npc.position+Vector3.UP*1.45,g.hero.position+Vector3.UP*1.45): continue
			active=i
			best=dist
	if active<0: return
	var group:Array=SCENES[active]
	var lines:Array=group[2]
	if index==lines.size():
		g.state.set_once("ouvi_"+group[0])
		if group[1]!="": g.state.apply(group[1])
		reset(g)
		return
	var line:Array=lines[index]
	var npc:CharacterBody3D=g.actors[line[0]]
	if npc.position.distance_to(g.hero.position)>9. or npc.dead or not g.can_see(npc.position+Vector3.UP*1.46,g.hero.position+Vector3.UP*1.37):
		reset(g)
		return
	if previous!=line[0]:
		if previous!="": g.actors[previous].talking=false
		previous=line[0]
		time=clampf(line[1].length()*.067,2.7,5.7)
	g.ui.overhead={previous:line[1]}
	npc.talking=true
	if lines.size()>1:
		var other:Node3D=g.actors[lines[(index+1)%lines.size()][0]]
		npc.turn(other.position-npc.position,dt)
	time-=dt
	if time<=0.:
		index+=1
		previous=""
		npc.talking=false
