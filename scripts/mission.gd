extends RefCounted

signal changed(event:String)
enum Access { LIVRE, QUESTIONAVEL, RESTRITO }
const PERMISSIONS := {
	"civil":[1,1,1,2,2,2,2],
	"entrega":[0,0,1,2,2,2,2],
	"visita":[0,1,0,0,1,2,2],
	"apoio":[0,0,0,1,1,2,2],
	"guarda":[0,0,0,0,0,1,1]
}
const ZONES := ["Jardim","Serviço","Salão","Varanda","Galeria","Escritório","Subsolo"]
const NAMES := {"civil":"Civil","entrega":"Entregador","visita":"Convidado","apoio":"Manutenção","guarda":"Segurança"}
const GOALS := {"resgate":"Libertar Rafael","provas":"Recuperar os arquivos","alvo":"Eliminar Augusto Ferraz"}
const NOTES := {
	"escola":"Vera e Amanda procuram o álbum na suíte do andar de cima.",
	"foto_turma":"Levar a foto da turma de 1998 até Amanda, junto à piscina.",
	"publicado":"Amanda confirmou a publicação da matéria. Vera está protegida.",
	"luzes":"Iluminação da piscina restaurada. Acesso temporário à varanda.",
	"visita_autorizada":"Ferraz me autorizou a ver a foto na galeria e no escritório.",
	"pedido":"Beto pediu meia calabresa, meia frango com catupiry.",
	"favor":"Juninho me empresta o uniforme e a caixa na van.",
	"entrega":"A entrada de serviço fica à direita da porta principal.",
	"convite":"Nilo me incluiu na recepção do Instituto da Serra.",
	"celia":"Dona Célia ouviu alguém na adega. A escada fica à esquerda no hall.",
	"reuniao":"O brinde de Augusto é pelo Instituto da Serra.",
	"voo":"Lucas está esperando Augusto para ir ao aeroporto.",
	"caderno":"A safra de 1999 não está na adega. Ferraz guarda o livro lá em cima.",
	"catalogo":"A fotografia da inauguração tem a mesma data da lombada verde.",
	"informante":"Rafael marcou o livro de 1999 com um recorte verde.",
	"bilhete":"Há um quarto ocupado no final do depósito.",
	"ordem":"Lucas pediu ajuda com a iluminação da piscina.",
	"arquivo":"O Instituto usou obras fictícias para encobrir transferências.",
	"varanda":"Augusto volta à mesa depois do brinde na varanda."
}
var flags:Dictionary={}
var role:="civil"
var route:=""
var companion:="preso"
var time:=0.
var alarms:=0
var talks:=0
var incidents:=0
var hp:=100
var alert:=0.
var warnings:Dictionary={}
var cleared:Dictionary={}
var history:Array=[]

func has(id:String) -> bool:
	return flags.has(id)

func set_once(id:String) -> bool:
	if has(id): return false
	flags[id]=true
	if id in GOALS: history.append(id)
	changed.emit(id)
	return true

func apply(action:String) -> bool:
	match action:
		"kit":
			if not has("favor") or has("entregue"): return false
			role="entrega"
			set_once("caixa")
		"entrega","sabores":
			if not pizza(): return false
			if action=="sabores":
				if not has("pedido"): return false
				set_once("gorjeta")
			set_once("entrega")
			set_once("aberto")
		"entregue":
			if not pizza() or not has("entrega"): return false
			flags.erase("caixa")
			set_once("entregue")
		"convite":
			if has("caixa"): return false
			role="visita"
			set_once("convite")
			set_once("aberto")
		"servico":
			if not has("ordem") or has("caixa"): return false
			role="apoio"
			set_once("servico")
			set_once("aberto")
		"seguir","ficar":
			if not has("dentro") or has("fim"): return false
			companion="junto" if action=="seguir" else "espera"
			set_once("informante")
			set_once("resgate")
		"alvo","provas":
			if not has("dentro"): return false
			if action=="provas":
				if not has("informante") and not has("catalogo") and not has("caderno"): return false
				set_once("arquivo")
			return set_once(action)
		_:
			if not NOTES.has(action): return false
			return set_once(action)
	return true

func pizza() -> bool:
	return role=="entrega" and has("caixa")

func enter() -> void:
	if has("dentro"): return
	route="Forno do Nono" if has("entrega") else ("Recepção" if has("convite") else ("Ordem de serviço" if has("servico") else ("Confronto" if alarms else "Jardim")))
	set_once("dentro")

func missing() -> Array[String]:
	var a:Array[String]=[]
	for k:String in GOALS:
		if not has(k): a.append(GOALS[k])
	return a

func extract(near:bool) -> bool:
	if not missing().is_empty() or not near or companion!="junto" or hp<=0: return false
	companion="extraido"
	return set_once("fim")

func goal() -> String:
	if not has("dentro"): return "Infiltre-se na propriedade"
	if pizza() and has("entrega"): return "Entregue a pizza na área de serviço"
	if missing().is_empty(): return "Volte ao carro com Rafael"
	if missing().size()==1: return missing()[0]
	return "Casa de Vidro    /    %d de 3"%history.size()

func zone(p:Vector3) -> String:
	if p.z>18.0: return "Estrada"
	if p.y<-.36: return "Subsolo"
	if p.y>2.5: return "Escritório" if p.x< -6.24 else "Galeria"
	if p.z< -10: return "Varanda"
	if p.z>5 or absf(p.x)>15: return "Jardim"
	if p.x>6.25: return "Serviço"
	return "Salão"

func access(z:String) -> int:
	if z=="Estrada" or cleared.get(z,-1.)>time: return Access.LIVRE
	if role=="entrega":
		if not has("entrega"): return Access.RESTRITO
		if has("entregue") and z=="Serviço": return Access.QUESTIONAVEL
	return PERMISSIONS[role][ZONES.find(z)]

func rank_title() -> String:
	if alarms: return "Caos"
	if has("entregue") or has("convite") or has("servico"): return "Impostor"
	return "Fantasma"

func serialize() -> Dictionary:
	var data:Dictionary={}
	for key in ["flags","role","route","companion","time","alarms","talks","incidents","hp","alert","warnings","cleared","history"]:
		data[key]=get(key)
	return data.duplicate(true)

func restore(data:Dictionary) -> void:
	for key:String in serialize(): set(key,data[key])
