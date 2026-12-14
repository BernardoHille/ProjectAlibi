extends RefCounted
## Dial units are tenths of a MHz. Short presets and fine adjustment share the needle.
const STATIONS={
	891:["A VOZ DA SERRA","plantao","O Instituto vai financiar pela quarta vez a mesma reforma no Cedro. Os moradores querem saber onde foram parar as telhas."],
	947:["ARQUIBANCADA","arquibancada","Foi no último lance! União quatro, Ferroviário três. O União é campeão da serra depois de levar três no primeiro tempo."],
	1013:["NOITE NA SERRA","serenata","Uma serenata para quem ainda está no trabalho. A próxima vai para a equipe da cozinha da Casa Ferraz."],
}
var dial:=921
var tuned:=-1
var held:=0.
var angle:=921.
var locked:=false
var x:=0.
var y:=0.

func open(g:Node) -> void:
	g.chatter.reset(g)
	g.switch("radio")
	dial=921
	for hz:int in STATIONS:
		if g.state.has("fm_"+str(hz)): dial=hz
	angle=float(dial)
	tuned=-1
	adjust(g,dial)

func adjust(g:Node,value:int) -> void:
	dial=clampi(value,880,1080)
	var frequency:=0
	for hz:int in STATIONS:
		if absi(hz-dial)<=1: frequency=hz
	if frequency==tuned: return
	held=0.
	locked=false
	tuned=frequency
	g.sound.tune("sintonia" if tuned==0 else STATIONS[tuned][1])

func skip(g:Node,direction:int) -> void:
	var target:=891 if direction>0 else 1013
	for hz:int in STATIONS:
		if direction>0 and hz>dial+1:
			target=hz
			break
		if direction<0 and hz<dial-1: target=hz
	adjust(g,target)

func tick(g:Node,dt:float) -> void:
	angle=lerpf(angle,float(dial),1.-exp(-dt*22.))
	held+=dt
	if tuned>0 and not locked and held>=.49:
		locked=true
		for hz:int in STATIONS: g.state.flags.erase("fm_"+str(hz))
		g.state.set_once("fm_"+str(tuned))
		if tuned==947: g.state.apply("placar")
		if tuned==891:
			g.state.apply("frequencia")
			g.state.apply("reuniao")
	g.ui.queue_redraw()

func close(g:Node) -> void:
	g.sound.tune("")
	g.switch("play")
	if tuned==947 and locked: g.tip("União 4 × 3 Ferroviário   /   Paulo está na varanda")
	if tuned==891 and locked: g.tip("A Voz da Serra   /   Nota no diário")

func input(g:Node,ev:InputEvent) -> void:
	if ev is InputEventKey and ev.pressed:
		match g.key_value(ev):
			KEY_D: adjust(g,dial+1)
			KEY_A: adjust(g,dial-1)
			KEY_RIGHT: if not ev.echo: skip(g,1)
			KEY_LEFT: if not ev.echo: skip(g,-1)
			KEY_SPACE,KEY_ENTER,KEY_ESCAPE,KEY_E: if not ev.echo: close(g)
	if ev is InputEventMouseButton and ev.pressed:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP: adjust(g,dial+1)
			MOUSE_BUTTON_WHEEL_DOWN: adjust(g,dial-1)
			MOUSE_BUTTON_RIGHT: close(g)
			MOUSE_BUTTON_LEFT:
				if Rect2(x+44,y+94,696,119).has_point(ev.position):
					adjust(g,880+roundi(200.*(ev.position.x-x-49.)/686.))
				elif Rect2(x+220,y+399,370,63).has_point(ev.position): close(g)

func draw(ui:Control) -> void:
	var gold:=Color("ebb35d")
	var cream:=Color("f6ecd8")
	var ash:=Color("9f9889")
	var active:=Color("df5033")
	x=ui.center-392.
	y=ui.h*.5-205.
	ui.shade()
	ui.panel(x+9,y+12,784,387,Color("0505059c"))
	ui.panel(x,y,784,387,Color("161918"))
	ui.panel(x,y,784,4,gold)
	ui.text(x+43,y+53,"SERRA     /     RECEPTOR FM",16,gold,ui.bold)
	ui.text(x+561,y+59,("%.1f"%(.1*dial)).replace(".",",")+"  MHz",32,cream,ui.narrow,181,HORIZONTAL_ALIGNMENT_RIGHT)
	ui.panel(x+34,y+86,716,125,Color("070d0f"))
	ui.panel(x+45,y+161,695,1,ash)
	for i in 101:
		var u:=x+49+i*6.86
		var h:=25. if i%5==0 else 11.
		ui.panel(u,y+158.-h,1,h,cream if i%5==0 else ash)
		if i%10==0:
			ui.text(u-19,y+186,str(88+i/5),13,cream,ui.bold,38,HORIZONTAL_ALIGNMENT_CENTER)
	for hz:int in STATIONS:
		var marker:=x+49+(hz-880)*3.43
		ui.draw_circle(Vector2(marker,y+109),4,gold)
	ui.panel(x+47+(angle-880.)*3.43,y+97,4,99,active)
	ui.text(x+46,y+253,STATIONS[tuned][0] if locked else "BUSCANDO SINAL",18,gold,ui.bold)
	var line:String=STATIONS[tuned][2] if locked else "Use as setas para procurar uma emissora ou clique na escala."
	ui.draw_multiline_string(ui.font,Vector2(x+46,y+291),line,HORIZONTAL_ALIGNMENT_LEFT,690,18,3,cream)
	ui.text(x+46,y+363,"←  →    Buscar emissora               A  D    Ajuste fino",15,ash,ui.bold)
	ui.centered_bar(y+432,"E   /   ESC     Desligar o rádio",cream)
