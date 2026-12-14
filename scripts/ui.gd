extends Control
const Dossier=preload("res://data/dossier.gd")
const Book=preload("res://data/dialogues.gd")
const State=preload("mission.gd")
const Dialogue=preload("dialogue.gd")
const PAPER=Color("f8efd8")
const DIM=Color("c6c5b9")
const GOLD=Color("ffb94f")
const RED=Color("ff845c")
const INK=Color("0c1116ed")
var game:Node
var state:State
var chat:Dialogue
var regions:Array[Rect2]=[]
var focus:=0
var font:Font
var bold:FontVariation
var narrow:FontVariation
var center:=640.
var h:=720.
var w:=1280.
var zone:=""
var prompt:=""
var tip:=""
var subtitle:=""
var speaker:=""
var danger:=0.
var warning:=""
var selection:Array=[]
var overhead:Dictionary={}
var page:=0
var pages:=1
var saved_until:=0.
var time_label:=""

func setup(g:Node) -> void:
	game=g
	state=g.state
	chat=g.chat
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	font=ThemeDB.fallback_font
	bold=FontVariation.new()
	bold.base_font=font
	bold.variation_embolden=.68
	narrow=FontVariation.new()
	narrow.base_font=font
	narrow.variation_transform=Transform2D(Vector2(.76,0),Vector2(0,1),Vector2.ZERO)
	narrow.variation_embolden=.92

func text(x:float,y:float,s:String,pt:int=18,c:Color=PAPER,face:Font=null,width:float=-1.,align:HorizontalAlignment=HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(font if face==null else face,Vector2(x,y),s,align,width,pt,c)

func mid(y:float,s:String,pt:int=18,col:Color=PAPER,face:Font=null) -> void:
	text(0,y,s,pt,col,face,w,HORIZONTAL_ALIGNMENT_CENTER)

func panel(x:float,y:float,dx:float,dy:float,color:Color=INK) -> void:
	if color==INK and game.session.options.contrast: color=Color.BLACK
	draw_rect(Rect2(x,y,dx,dy),color)

func centered_bar(y:float,s:String,col:Color=PAPER) -> void:
	var dx:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+48
	panel(center-dx*.5,y-25,dx,36)
	mid(y,s,18,col)

func shade(full:bool=true) -> void:
	panel(0,0,w,h,Color(0.025,.034,.046,.7 if full else .35))

func option(i:int,x:float,y:float,dx:float,s:String,special:bool=false) -> void:
	var lit:=focus==i
	regions.append(Rect2(x,y,dx,39))
	panel(x,y,dx,39,GOLD if lit else Color("10161ced"))
	panel(x,y,3,39,GOLD if special or lit else Color("545656"))
	text(x+16,y+26,"%02d"%(i+1),14,INK if lit else GOLD,bold)
	text(x+54,y+26,("◆   " if special else "")+s,18,INK if lit else PAPER,bold if lit else font,dx-63)

func _draw() -> void:
	if not game: return
	w=size.x
	h=size.y
	center=w*.5
	regions.clear()
	match game.mode:
		"play": hud()
		"dialogue": conversation()
		"journal": journal()
		"inspect": inspect_page()
		"photo": pass
		_: menus()

func bubbles() -> void:
	if not game.session.options.sub and game.mode=="play": return
	for id:String in overhead:
		var npc:Node3D=game.actors[id]
		var p:=npc.global_position+Vector3.UP*1.96
		var cam:Camera3D=game.camera
		if cam.is_position_behind(p) or not game.can_see(cam.global_position,npc.global_position+Vector3.UP*1.58): continue
		var at:=cam.unproject_position(p)
		if at.x<0 or at.x>w or at.y<0 or at.y>h: continue
		var s:String=overhead[id]
		var dx:=minf(370.,font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+38.)
		var dy:=39. if s=="" else 43.+font.get_multiline_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,dx-26,17).y
		if s=="": dx=maxf(dx,bold.get_string_size(Book.PEOPLE[id],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+40)
		var x:=clampf(at.x-dx*.5,12.,w-dx-12.)
		var y:=maxf(43.,at.y-dy-15)
		if y+dy>at.y+5: continue
		panel(x,y,dx,dy)
		panel(x,y,3,dy,GOLD)
		var px:=clampf(at.x,x+13,x+dx-13)
		draw_colored_polygon(PackedVector2Array([Vector2(px-8,y+dy),Vector2(px+8,y+dy),Vector2(px,y+dy+9)]),INK)
		text(x+14,y+24,Book.PEOPLE[id].to_upper(),14,GOLD,bold)
		if s!="": draw_multiline_string(font,Vector2(x+14,y+48),s,HORIZONTAL_ALIGNMENT_LEFT,dx-26,17,3,PAPER)

func hud() -> void:
	bubbles()
	var goal:=state.goal()
	var dx:=bold.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+64
	panel(32,31,maxf(262,dx),73,Color("0b1016df"))
	panel(32,31,4,73,GOLD)
	text(52,57,"01   /   CASA DE VIDRO",13,GOLD,bold)
	text(52,86,goal,18,PAPER,bold)
	if state.companion in ["junto","espera"]:
		text(34,130,"RAFAEL   /   "+("ACOMPANHANDO" if state.companion=="junto" else "AGUARDANDO"),14,GOLD,bold)
	var status:=state.access(zone) if not zone.is_empty() else 0
	var area:=zone.to_upper()
	if status: area+="   /   "+("RESTRITO" if status==2 else "ATENÇÃO")
	var span:=bold.get_string_size(area,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+41
	panel(w-33-span,32,span,36)
	text(w-span-13,56,area,14,RED if status==2 else (GOLD if status else PAPER),bold)
	if danger>0. or warning!="":
		centered_bar(69,warning if warning!="" else "Alguém está de olho",RED if state.alert>0 else GOLD)
		if danger>0:
			panel(center-97,83,194,4,INK)
			panel(center-97,83,194*danger,4,RED)
	if tip!="": centered_bar(164,tip,GOLD)
	if prompt!="": centered_bar(h-146,"[ E ]     "+prompt)
	if subtitle!="": centered_bar(h-89,speaker+"    /    "+subtitle)
	if state.time<saved_until: text(w-245,93,"✓   Progresso salvo",16,GOLD,bold)
	if game.hit_grace>.75:
		var c:=Color(.75,.16,.08,(game.hit_grace-.75)*.57)
		draw_rect(Rect2(1,1,w-2,h-2),c,false,18)
	if state.hp<100:
		panel(33,h-79,202,9,INK)
		panel(34,h-78,2*state.hp,7,RED)
	if game.hero.aiming:
		draw_circle(size*.5,4,INK)
		draw_circle(size*.5,2.4,PAPER)
	panel(32,h-61,211,34)
	text(48,h-39,"TAB   Diário    /    "+State.NAMES[state.role],14,PAPER,bold)
	if state.time<21:
		panel(w-391,h-61,358,34)
		text(w-373,h-39,"WASD   Andar     SHIFT   Correr     C   Agachar",14,PAPER,bold)

func conversation() -> void:
	bubbles()
	panel(0,0,w,38,Color("090d11"))
	panel(0,h-27,w,27,Color("090d11"))
	var x:=center-433
	var y:=h-143-chat.options.size()*43
	panel(x,y,866,82)
	panel(x,y,4,82,GOLD)
	text(x+20,y+26,Book.PEOPLE.get(chat.speaker,chat.speaker).to_upper(),15,GOLD,bold)
	draw_multiline_string(font,Vector2(x+20,y+51),chat.line,HORIZONTAL_ALIGNMENT_LEFT,826,18,2,PAPER)
	for i in chat.options.size():
		var o:Array=chat.options[i]
		option(i,x,y+87+43*i,866,o[0],o.size()>3 and o[3]!="sem_caixa")
	text(34,25,"Á L I B I     /     "+zone.to_upper(),14,DIM,bold)
	text(w-322,25,"↑ ↓    Escolher     ENTER    Confirmar",14,DIM)

func journal() -> void:
	shade()
	var x:=center-548
	var y:=h*.5-303
	panel(x,y,1096,606)
	panel(x,y,1096,4,GOLD)
	text(x+41,y+51,"OPERAÇÃO   /   01                                        DIÁRIO DE CAMPO",15,GOLD,bold)
	text(x+41,y+119,"CASA DE VIDRO",54,PAPER,narrow)
	text(x+41,y+174,"OBJETIVOS",15,GOLD,bold)
	var i:=0
	for id:String in State.GOALS:
		text(x+41,y+216+i*36,("✓   " if state.has(id) else "○   ")+State.GOALS[id],18,DIM if state.has(id) else PAPER)
		i+=1
	text(x+41,y+324,("✓   " if state.has("fim") else "○   ")+"Sair com Rafael",18)
	text(x+41,y+396,"IDENTIDADE   /   ITENS",15,GOLD,bold)
	text(x+41,y+432,State.NAMES[state.role]+("    +    Pizza" if state.has("caixa") else ""),19)
	if state.has("provas"): text(x+41,y+469,"Arquivos do Instituto",18)
	text(x+41,y+558,"TAB    Voltar à operação",16,DIM)
	panel(x+374,y+146,1,404,Color("363937"))
	text(x+413,y+174,"ANOTAÇÕES",15,GOLD,bold)
	var notes:Array[String]=[]
	for id:String in state.flags:
		if id=="foto_turma" and state.has("publicado"): continue
		if id=="escola" and state.has("foto_turma"): continue
		if id=="favor" and state.has("entregue"): continue
		if id=="entrega" and state.has("entregue"): continue
		if State.NOTES.has(id): notes.push_front(State.NOTES[id])
	pages=maxi(1,ceili(notes.size()/10.))
	page=clampi(page,0,pages-1)
	for j in mini(10,notes.size()-page*10):
		text(x+413,y+211+j*29,notes[j+page*10],16,PAPER,font,660)
	if notes.is_empty(): text(x+413,y+211,"Observe a casa e converse com quem está por perto.",17,DIM)
	if pages>1: text(x+413,y+510,"←  →    Página %d de %d"%[page+1,pages],14,GOLD)
	text(x+413,y+556,"E   Interagir      C   Agachar      Botão direito + esquerdo   Ação próxima",15,DIM)
	if state.has("publicado"): text(x+41,y+509,"✓   A escola de papel",16,GOLD,bold)
	elif state.has("escola") or state.has("foto_turma"): text(x+41,y+509,"○   A escola de papel   /   opcional",16,GOLD)

func menus() -> void:
	var x:=maxf(60.,center-554)
	var top:=h*.5-300
	match game.mode:
		"ending":
			panel(0,0,w,69,Color.BLACK)
			panel(0,h-69,w,69,Color.BLACK)
			if game.session.ending<3.2: mid(h-29,"Rafael   /   "+("A Amanda conseguiu publicar. A Vera vai poder voltar." if state.has("publicado") else "Você sempre trabalha desse jeito?"))
			else: mid(h-29,"Você   /   "+("Hoje foi até tranquilo. Só esqueci de cobrar a entrega." if state.has("entregue") else "O importante é que você está aqui."))
			panel(0,0,w,h,Color(0,0,0,clampf(game.session.ending-6.,0.,1.)))
			return
		"menu":
			var left:=Color(.015,.026,.04,.97)
			var right:=Color(.015,.026,.04,0.)
			draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(w*.75,0),Vector2(w*.75,h),Vector2(0,h)]),PackedColorArray([left,right,right,left]))
			panel(x,top+19,44,3,GOLD)
			text(x+62,top+26,"S E R R A   D A S   A N T A S      /      B R",14,GOLD,bold)
			text(x-6,top+211,"ÁLIBI",155,PAPER,narrow)
			text(x+3,top+257,"OPERAÇÃO   01      /      CASA DE VIDRO",19,GOLD,bold)
			text(x+3,top+304,"Todo mundo tem algo a esconder.",19,DIM)
			for i in selection.size(): option(i,x,top+376+i*48,348,selection[i])
			text(x,h-31,"↑ ↓    Navegar      /      Enter    Selecionar",15,DIM)
			text(x+382,top+425,game.session.notice,17,GOLD)
			return
		"settings":
			shade()
			x=center-312
			panel(x-40,top-16,704,636)
			text(x,top+42,"CONFIGURAÇÕES",42,PAPER,narrow)
			text(x,top+76,"←  →    Ajustar valor       /       Esc    Voltar",16,GOLD)
			for i in selection.size(): option(i,x,top+107+i*44,624,selection[i])
			return
		"result":
			shade()
			panel(x,top+14,1108,574,INK)
			panel(x,top+14,1108,4,GOLD)
			text(x+47,top+75,"OPERAÇÃO CONCLUÍDA     /     CASA DE VIDRO",19,GOLD,bold)
			text(x+43,top+177,state.rank_title().to_upper(),86,PAPER,narrow)
			if state.has("publicado"):
				text(x+658,top+120,"A VOZ DA SERRA",15,GOLD,bold)
				text(x+658,top+151,"A escola que só existiu no papel",21,PAPER,bold)
			text(x+48,top+222,"3 / 3     •     Rafael extraído     •     Arquivos enviados     •     Ferraz eliminado",20,PAPER,bold)
			var discovered:=0
			for key in ["favor","reuniao","ordem","celia","voo","varanda","catalogo","caderno","foto_turma"]:
				discovered+=int(state.has(key))
			var values:=[["Acesso",state.route],["Tempo","%02d:%02d"%[int(state.time)/60,int(state.time)%60]],["Alertas",str(state.alarms)],["Conversas",str(state.talks)],["Oportunidades",str(discovered)],["Seguranças afastados",str(state.incidents)]]
			for i in values.size():
				var xx:=x+48+(i%3)*345
				var yy:=top+282+floorf(i/3.)*79
				text(xx,yy,values[i][0].to_upper(),14,DIM,bold)
				text(xx,yy+32,values[i][1],24,PAPER,bold)
			for i in selection.size(): option(i,x+47+i*391,top+486,368,selection[i])
			return
	shade()
	mid(top+114,"MISSÃO INTERROMPIDA" if game.mode=="fail" else "PAUSA",56,PAPER,narrow)
	mid(top+158,"OPERAÇÃO   /   CASA DE VIDRO",16,GOLD,bold)
	for i in selection.size(): option(i,center-228,top+217+i*46,456,selection[i])
	mid(top+561,game.session.notice,17,GOLD)

func inspect_page() -> void:
	shade()
	var d:Array=Dossier.PAGES[game.reading]
	var x:=center-354.
	var y:=h*.5-239.
	var ink:=Color("26262a")
	var sepia:=Color("774f36")
	var stamp:=Color("9f3927")
	panel(x+9,y+12,708,478,Color("100e0cb0"))
	panel(x,y,708,478,Color("ebdcb9"))
	panel(x,y,708,6,stamp)
	for i in 11:
		draw_circle(Vector2(x+16,y+34+i*41),4,Color("504139"))
	text(x+52,y+46,d[0],14,sepia,bold)
	text(x+50,y+107,d[1],44,ink,narrow)
	panel(x+51,y+126,604,2,ink)
	panel(x+51,y+131,604,1,ink)
	if game.reading=="retrato":
		var press:=preload("res://assets/figurino/instituto.png")
		draw_set_transform(Vector2(x+201,y+257),-.062)
		panel(-150,-101,308,215,Color("25120556"))
		panel(-154,-106,308,214,Color("fff9e5"))
		draw_texture_rect(press,Rect2(-144,-96,288,192),false)
		panel(-105,79,66,25,Color("31865f"))
		draw_set_transform(Vector2.ZERO)
		draw_multiline_string(font,Vector2(x+381,y+172),d[2],HORIZONTAL_ALIGNMENT_LEFT,277,17,10,ink)
	else:
		draw_multiline_string(font,Vector2(x+52,y+173),d[2],HORIZONTAL_ALIGNMENT_LEFT,604,19,9,ink)
	panel(x+52,y+390,605,1,Color("976947"))
	text(x+52,y+418,"NOTA DE CAMPO",13,sepia,bold)
	text(x+52,y+449,d[3],17,ink,bold)
	draw_set_transform(Vector2(x+609,y+64),-.095)
	draw_rect(Rect2(-48,-23,98,46),stamp,false,2.5)
	text(-47,8,d[4],21,stamp,bold,96,HORIZONTAL_ALIGNMENT_CENTER)
	draw_set_transform(Vector2.ZERO)
	centered_bar(y+532,"E   /   ESPAÇO      Guardar e voltar",PAPER)
