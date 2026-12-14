extends RefCounted
## As cenas de saída apenas consultam as pistas reunidas na operação.
const State=preload("res://scripts/mission.gd")
const OUTCOMES={
	"escola":["Amanda estampa a foto da turma na capa. O nome da Vera fica fora da matéria.","O jornal fecha sem a foto da turma de 98."],
	"recado":["Lurdes espera o filho na varanda. A lâmpada continua acesa.","O telefone de Lurdes não toca naquela noite."],
	"planta":["Álvaro protocola a planta com uma assinatura que faltava havia anos.","A quarta via segue sem assinatura."],
	"partida":["Paulo dedica a última música ao turno da noite. Mauro fica devendo uma pizza.","Paulo vai embora sem saber quem ganhou a aposta."]
}

static func exchange(s:State) -> Array:
	if s.has("ouviu"):
		return ["A mãe mandou levar você também. Sobrou sopa.","Então vai me dizendo o caminho."]
	if s.has("recado"):
		return ["E a luz? Você falou com a minha mãe?","Ela disse que nunca apagou, Rafael. Nunca."]
	if s.has("publicado"):
		return ["Vão publicar com o nome da Vera?","A foto vai pra capa. A Vera fica de fora."]
	if s.has("assinou"):
		return ["O Álvaro assinou mesmo?","Até com a data de hoje. Pode conferir."]
	if s.has("dedicatoria"):
		return ["Aquele grito lá em cima… era o quê?","Gol do União. Quatro a três."]
	if s.alarms:
		return ["Acho que viram a gente.","Da próxima vez a gente sai mais cedo."]
	return ["Você sempre trabalha desse jeito?","Só esqueci de cobrar a entrega." if s.has("entregue") else "Hoje eu até pedi licença."]

static func reports(s:State) -> Array:
	var facts:Array=[]
	for key:String in State.THREADS:
		var row:Array=State.THREADS[key]
		var done:=s.has(row[2])
		if not done and not row[1].any(func(flag):return s.has(flag)): continue
		var line:String=OUTCOMES[key][0 if done else 1]
		if key=="recado" and s.has("ouviu"): line="Lurdes põe outro prato na mesa. Hoje a sopa é pra três."
		if key=="planta" and done and s.has("publicado"): line="Álvaro liga para a redação. Desta vez, aceita dar entrevista."
		facts.append([row[0],line,done])
	return facts
