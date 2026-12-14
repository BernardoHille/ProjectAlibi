extends RefCounted
## Only what the player has actually learned. Entries are reconstructed from the save.
const Book=preload("res://data/dialogues.gd")
const State=preload("res://scripts/mission.gd")
const Dossier=preload("res://data/dossier.gd")
const ROLES={
	"beto":"Portaria   /   turno da tarde","nilo":"Portaria   /   recepção do Instituto",
	"juninho":"Forno do Nono   /   estrada","celia":"Cozinheira da família   /   cozinha",
	"lucas":"Motorista de Ferraz   /   estrada","augusto":"Presidente do Instituto   /   salão e varanda",
	"rafael":"Informante   /   contabilidade","marcelo":"Chefe da segurança   /   galeria superior",
	"lia":"Convidada   /   sala de jantar","tomas":"Convidado   /   salão",
	"ivo":"Segurança   /   jardim","vera":"Professora do Cedro   /   varanda",
	"rui":"Convidado   /   churrasqueira","dora":"Auxiliar de cozinha   /   copa",
	"mauro":"Segurança   /   subsolo","davi":"Churrasqueiro   /   varanda",
	"irene":"Responsável pela adega   /   subsolo","amanda":"Repórter da Voz da Serra   /   piscina",
	"pedro":"Ajudante de Lucas   /   garagem","jair":"Jardineiro   /   piscina",
	"alvaro":"Engenheiro   /   galeria superior","marta":"Governanta   /   lavanderia",
	"paulo":"Técnico de som   /   varanda","mae":"Mãe de Rafael   /   telefone"
}
const DONE={"escola":"foto_turma","foto_turma":"publicado","favor":"entregue","entrega":"entregue",
	"planta":"croqui","croqui":"assinou","numero":"recado","partida":"placar","placar":"dedicatoria",
	"bilhete":"resgate","caderno":"provas","catalogo":"provas","informante":"provas",
	"celia":"resgate","ordem":"luzes","visita_autorizada":"provas"}
const TABS=["NOTAS","PESSOAS","DOCUMENTOS"]
var tab:=0
var cursor:=0
var lists:Array=[[],[],[]]
var buttons:Array[Rect2]=[]
var cells:Array[Rect2]=[]
var reviewing:=false
var offset:=0
var page_size:=8

func enter(g:Node) -> void:
	if reviewing:
		reviewing=false
		return
	var state:RefCounted=g.state
	tab=0
	cursor=0
	offset=0
	lists=[[],[],[]]
	for id:String in state.flags:
		if State.NOTES.has(id) and not (id in DONE and state.has(DONE[id])): lists[0].push_front(id)
		elif id.begins_with("contato_"): lists[1].push_front(id.trim_prefix("contato_"))
		elif id.begins_with("lido_") and Dossier.PAGES.has(id.trim_prefix("lido_")):
			lists[2].push_front(id.trim_prefix("lido_"))
	buttons.clear()
	cells.clear()

func select(section:int) -> void:
	tab=posmod(section,3)
	cursor=0
	offset=0
	cells.clear()

func move_cursor(step:int) -> void:
	if lists[tab].is_empty(): return
	cursor=posmod(cursor+step,lists[tab].size())
	offset=floori(float(cursor)/page_size)*page_size

func read(g:Node) -> void:
	if tab!=2 or lists[2].is_empty(): return
	reviewing=true
	g.reading=lists[2][cursor]
	g.switch("inspect")

func input(g:Node,ev:InputEvent) -> void:
	if ev is InputEventKey and ev.pressed:
		match g.key_value(ev):
			KEY_ESCAPE,KEY_TAB: if not ev.echo: g.switch("play")
			KEY_LEFT,KEY_A: select(tab-1)
			KEY_RIGHT,KEY_D: select(tab+1)
			KEY_DOWN,KEY_S: move_cursor(1)
			KEY_UP,KEY_W: move_cursor(-1)
			KEY_ENTER,KEY_SPACE,KEY_E: if not ev.echo: read(g)
			KEY_1,KEY_2,KEY_3: select(g.key_value(ev)-KEY_1)
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			for i in buttons.size():
				if buttons[i].has_point(ev.position):
					select(i)
					g.ui.queue_redraw()
					return
			for i in cells.size():
				if cells[i].has_point(ev.position):
					cursor=i+offset
					read(g)
					break
		if ev.button_index==MOUSE_BUTTON_RIGHT: g.switch("play")
		if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN: move_cursor(1)
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP: move_cursor(-1)
	g.ui.queue_redraw()

func draw(ui:Control) -> void:
	var x:float=ui.center-548
	var y:float=ui.h*.5-303
	var state:RefCounted=ui.state
	var gold:Color=ui.GOLD
	var ink:Color=ui.PAPER
	var dim:Color=ui.DIM
	ui.shade()
	ui.panel(x,y,1096,606,Color("0e1419f9"))
	ui.panel(x,y,1096,4,gold)
	ui.text(x+36,y+47,"OPERAÇÃO   /   01      •      DIÁRIO DE CAMPO",14,gold,ui.bold)
	ui.text(x+33,y+105,"CASA DE VIDRO",42,ink,ui.narrow)
	ui.text(x+36,y+157,"OBJETIVOS",14,gold,ui.bold)
	var i:=0
	for key:String in State.GOALS:
		var done:bool=state.has(key)
		ui.text(x+36,y+193+30*i,("✓    " if done else "○    ")+State.GOALS[key],17,dim if done else ink)
		i+=1
	ui.text(x+36,y+283,"○    Sair com Rafael",17,ink)
	ui.text(x+36,y+331,"IDENTIDADE    /    ITENS",14,gold,ui.bold)
	var items:Array[String]=[State.NAMES[state.role]]
	if state.has("caixa"):items.append("Pizza")
	if state.has("provas"):items.append("Arquivos")
	if state.has("foto_turma") and not state.has("publicado"):items.append("Foto de 98")
	if state.has("croqui") and not state.has("assinou"):items.append("Planta")
	ui.text(x+36,y+362,"   ·   ".join(items),15,ink,ui.font,326)
	ui.text(x+36,y+410,"HISTÓRIAS DA CASA",14,gold,ui.bold)
	var threads:Array=state.threads()
	if threads.is_empty():ui.text(x+36,y+443,"Converse com os convidados.",15,dim)
	for j in threads.size():
		var status:bool=threads[j][1]
		ui.text(x+36,y+442+j*25,("✓    " if status else "○    ")+threads[j][0],16,gold if status else ink)
	ui.text(x+36,y+567,"TAB    Voltar à operação",16,dim,ui.bold)
	ui.panel(x+368,y+38,1,529,Color("534337"))
	var left:=x+395.
	buttons.clear()
	for j in 3:
		var xx:=left+224*j
		buttons.append(Rect2(xx,y+42,215,60))
		ui.text(xx+6,y+76,str(j+1)+"   "+TABS[j]+"  ("+str(lists[j].size())+")",15,gold if tab==j else dim,ui.bold)
		ui.panel(xx,y+99,215,3 if tab==j else 1,gold if tab==j else Color("514b44"))
	var rows:Array=lists[tab]
	cells.clear()
	if rows.is_empty():
		var hints:=["O que você ouvir ou descobrir ficará aqui.","As pessoas com quem você falar aparecerão aqui.","Leia um documento da casa para guardar uma cópia."]
		ui.text(left+7,y+149,hints[tab],17,dim)
	for j in mini(rows.size()-offset,page_size):
		var id:String=rows[j+offset]
		var yy:=y+119+j*49
		cells.append(Rect2(left,yy,664,47))
		if j+offset==cursor:
			ui.panel(left,yy,664,45,Color("263039"))
			ui.panel(left,yy,3,45,gold)
		else: ui.panel(left,yy+45,664,1,Color("263039"))
		match tab:
			0: ui.draw_multiline_string(ui.font,Vector2(left+12,yy+19),State.NOTES[id],HORIZONTAL_ALIGNMENT_LEFT,637,15,2,ink)
			1:
				ui.text(left+12,yy+29,Book.PEOPLE[id],16,ink,ui.bold)
				ui.text(left+201,yy+29,ROLES[id],15,dim)
			2:
				ui.text(left+12,yy+29,Dossier.PAGES[id][1],17,ink,ui.bold)
				ui.text(left+573,yy+29,Dossier.PAGES[id][4],15,gold,ui.bold)
	if rows.size()>page_size:
		ui.text(left+6,y+531,"Página %d de %d"%[offset/page_size+1,ceili(float(rows.size())/page_size)],14,gold)
	ui.text(left+6,y+567,"← →    Seção         ↑ ↓    Percorrer"+("         E    Reler" if tab==2 and not rows.is_empty() else ""),15,dim,ui.bold)
