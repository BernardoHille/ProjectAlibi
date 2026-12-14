extends "grounds.gd"

const HIGH=3.8
const LOW=-3.8

func floors() -> void:
	for floor_id in 2:
		var y:=floor_id*HIGH
		var a:float=-5.7 if not floor_id else -2.82
		var b:float=-3 if not floor_id else 5.7
		var lo:float=-15 if not floor_id else -16
		var hi:float=15 if not floor_id else 16
		var edge:float=-10 if not floor_id else -10.85
		var front:float=5 if not floor_id else 5.85
		var key:="pedra" if not floor_id else "madeira"
		var color:=PALE if not floor_id else "c18c66"
		block((lo+a)*.5,y-.27,-.5,a-lo,.27,7.6,color,key)
		block((b+hi)*.5,y-.27,-.5,hi-b,.27,7.6,color,key)
		block(0,y-.27,(edge-4.3)*.5,hi-lo,.27,-4.3-edge,color,key)
		block(0,y-.27,(front+3.3)*.5,hi-lo,.27,front-3.3,color,key)
		# Mask the underside of the upper slabs in plaster.
		if floor_id:
			block((lo+a)*.5,y-.292,-.5,a-lo,.021,7.6,"dbcfb8","cimento",false)
			block((b+hi)*.5,y-.292,-.5,hi-b,.021,7.6,"dbcfb8","cimento",false)
			block(0,y-.292,(edge-4.3)*.5,hi-lo,.021,-4.3-edge,"dbcfb8","cimento",false)
			block(0,y-.292,(front+3.3)*.5,hi-lo,.021,front-3.3,"dbcfb8","cimento",false)
		stairs(-4.35 if not floor_id else 4.35,LOW if not floor_id else 0.)
		rail(Vector3(a,y,-4.3),Vector3(a,y,3.3))
		rail(Vector3(b,y,-4.3),Vector3(b,y,3.3))
		if floor_id:
			rail(Vector3(a,y,-4.3),Vector3(3,y,-4.3))
			rail(Vector3(a,y,3.3),Vector3(b,y,3.3))
		else:
			rail(Vector3(a,y,-4.3),Vector3(b,y,-4.3))
	for sx:float in [3.,5.7]:
		block(sx,0,-.5,.1,.98,7.6,"99724d","madeira")
		solid(Vector3(sx,1.84,-.5),Vector3(.082,3.68,7.6))
		for i in 20:
			var top:float=(i+1)*.19
			block(sx,0,3.11-i*.38,.091,top,.375,"794a36","madeira",false)
	# Low ceiling under the basement stair is closed to circulation.
	for sx:float in [-5.7,-3.]:
		solid(Vector3(sx,-1.88,-.5),Vector3(.1,3.76,7.6))
		for i in 20: block(sx,LOW,3.11-i*.38,.119,3.8-i*.19,.38,"746558","muro",false)
	block(-4.35,LOW,3.34,2.7,3.56,.13,"62564c","muro")
	sign_at(Vector3(-4.35,.032,4.63),"ADEGA",.004,0,DARK).rotation.x=-PI/2
	sign_at(Vector3(4.35,.032,4.63),"GALERIA",.004,0,DARK).rotation.x=-PI/2
	for s:int in [-1,1]:
		block(s*4.35,.007,4.558,1.89,.021,.46,"eac590","",false)

func rail(p:Vector3,q:Vector3) -> void:
	var mid:=(p+q)*.5
	var size:=(q-p).abs()+Vector3(.074,.98,.074)
	box(mid+Vector3.UP*.51,size,"96bdd1","glass",true)
	rod(p+Vector3.UP*1.02,q+Vector3.UP*1.02,.044,.044,GOLD,7,"metal")
	var count:=ceili(p.distance_to(q)/1.56)
	for i in count+1:
		var base:=p.lerp(q,float(i)/count)
		rod(base,base+Vector3.UP, .027,.027,DARK,6)

func stairs(x:float,y:float) -> void:
	var dir:=1. if y==0 else -1.
	var length:=sqrt(7.6*7.6+3.8*3.8)
	var ang:=atan(.5)*dir
	solid(Vector3(x,y+1.9-.111,-.5),Vector3(2.7,.2,length+.04),Vector3(ang,0,0))
	for i in 20:
		var z:float=-.5+dir*(3.61-i*.38)
		var h:float=y+i*.19
		block(x,h-.224,z,2.67,.345,.383,"a56941" if y==0 else "827267","madeira" if y==0 else "cimento",false)
		block(x,h+.102,z+.181*dir,2.62,.021,.036,"c69050","metal",false)
		if i%3==1:
			block(x,h+.048,z+.191*dir,1.95,.018,.019,PALE,"light",false)
	for s:int in [-1,1]:
		var a:=Vector3(x+s*1.24,y+.95,-.5+dir*3.79)
		var b:=Vector3(x+s*1.24,y+4.75,-.5-dir*3.79)
		rod(a,b,.044,.044,WOOD,8,"madeira")
		for i in 11:
			var p:=a.lerp(b,i*.1)
			rod(p,p-Vector3.UP*.96,.024,.024,DARK,5)
	lamp(Vector3(x,y+3.18,-.5),"ffab5c" if y==0 else "76cbe8",2.4,5.7)

func basement() -> void:
	block(-6.75,LOW-.27,-2.5,16.5,.27,15,"655f63","cimento")
	block(-15,LOW,-2.5,.36,3.54,15,"837871","muro")
	block(1.5,LOW,-2.5,.28,3.54,15,"857c75","muro")
	for z:float in [-10,5]: block(-6.75,LOW,z,16.5,3.54,.28,"594d4c","muro")
	block(-7.15,LOW,-.18,.32,3.54,10.36,"827368","muro")
	block(-7.15,LOW,-9.21,.32,3.54,1.58,"827368","muro")
	block(-7.15,LOW+2.42,-6.91,.32,1.12,3.18,"827368","muro")
	block(-13.65,LOW,-1.26,2.7,3.54,.32,"484445","muro")
	block(-8.74,LOW,-1.26,3.16,3.54,.32,"484445","muro")
	block(-11.31,LOW+2.36,-1.26,2.,1.18,.32,"484445","muro")
	lamp(Vector3(-4.1,-1.18,-6.84),"4ca7c9",3.1,5.45)
	lamp(Vector3(-11,-1.47,-5.93),"ff8651",1.22,5.13).light_specular=.11
	lamp(Vector3(-10,-1.23,2.11),"52a3c6",1.33,4.96).light_specular=.18
	item("bilhete",Vector3(-2.18,LOW+1.24,-8.37),"Ler registro de turno")
	item("cela",Vector3(-11.3,LOW+1.4,-1.65),"Examinar a dependência")

func upstairs() -> void:
	lamp(Vector3(-10,6.56,-3.81),"ffa845",2.23,6.33)
	lamp(Vector3(3.,6.51,-6.15),"ffb564",3.31,6.)
	lamp(Vector3(10,6.01,1.19),"ff9f62",2.74,6.)
	block(-11,HIGH,-3.51,3.36,.84,1.38,"845134","madeira")
	item("provas",Vector3(-10.78,4.86,-2.93),"Examinar livro-caixa")
	item("retrato",Vector3(-13.2,5.26,4.71),"Observar fotografia")

var cell_door:Node3D
var ledger:Node3D
var album:Node3D

func reserve() -> void:
	cell_door=preload("fabric.gd").new()
	add_child(cell_door)
	cell_door.position=Vector3(-11.3,LOW,-1.26)
	cell_door.block(0,0,0,1.98,2.34,.175,"394c50","metal",false)
	cell_door.block(0,.05,-.095,1.874,2.26,.019,"4c7269","madeira",false)
	cell_door.block(0,.115,-.11,1.865,.181,.025,"635c56","metal",false)
	cell_door.inset(Vector3(0,.484,-.118),.813,.264,Paint.GRILLE,PI,0.,"8d907c",Rect2(.04,.14,.89,.51))
	cell_door.block(0,1.26,-.108,.53,.34,.03,DARK,"",false)
	cell_door.block(.758,.84,-.145,.06,.42,.098,"d2ac68","metal",false)
	for side:int in [-1,1]:
		block(-11.3+side*1.061,LOW,-1.467,.114,2.46,.16,"68452e","madeira",false)
	block(-11.3,LOW+2.347,-1.468,2.22,.123,.16,"654331","madeira",false)
	cell_door.sign_at(Vector3(0,1.42,-.132),"03",.005,PI)
	cell_door.solid(Vector3(0,1.17,0),Vector3(1.98,2.34,.18),Vector3.ZERO,4)
	cell_door.finish()
	for i in 4:
		var z:float=-9.38+i*.2
		rod(Vector3(-14.8,-.66,z),Vector3(1.36,-.66,z),.076,.076,"874c39" if i<2 else "4c605a",7,"metal")
		rod(Vector3(-14.63,-.66,z),Vector3(-14.63,LOW,z),.081,.081,"735545",7,"metal")
	for p:Vector3 in [Vector3(-4.1,-.74,-6.84),Vector3(-10,-.73,2.11)]:
		box(p,Vector3(1.81,.145,.34),DARK)
		box(p-Vector3.UP*.1,Vector3(1.64,.06,.199),"96c8eb","light")
	for i in 3:
		rod(Vector3(-11+i*.33,-1.28,-5.93),Vector3(-11+i*.33,-.27,-5.93),.017,.017,DARK,5)
		pot(Vector3(-11+i*.33,-1.38,-5.93),.16,.118,.09,PALE,7,"light")
	block(-2.32,LOW,-8.91,3.29,.87,1.12,"72523d","madeira")
	block(-2.32,LOW+.87,-8.91,3.46,.072,1.22,"946749","madeira",false)
	box(Vector3(-2.18,LOW+.96,-8.66),Vector3(.46,.037,.54),"ede0b2","",false,.13)
	sign_at(Vector3(-2.18,LOW+.984,-8.66),"TURNO B\n14 DE MAIO\n•  •  •",.0011,0,DARK).rotation.x=-PI/2
	block(-2.19,LOW+1.11,-9.8,2.3,.88,.035,"353b36","",false)
	sign_at(Vector3(-2.19,LOW+1.59,-9.762),"ADEGA    /    RESERVA",.0034)
	sign_at(Vector3(-2.19,LOW+1.31,-9.762),"Registro de turno",.0022)
	for i in 3:
		var x:float=-1.93+i*1.12
		block(x,LOW,.14,1.07,2.74,1.4,"465354","metal")
		for j in 9: block(x,LOW+1.7+j*.068,.86,.57,.029,.034,"232325","",false)
		block(x,LOW+1.28,.878,.09,.11,.04,"9bc873","light",false)
	for i in 5:
		var x:float=-14.18+i*1.26
		block(x,LOW,-9.33,1.24,2.8,.86,"583a2f","madeira")
		for j in 5:
			block(x,LOW+.23+j*.49,-8.85,1.17,.068,.51,"a06642","madeira",false)
			for k in 6:
				var p:=Vector3(x-.47+k*.186,LOW+.27+j*.49,-8.82)
				pot(p,.28,.061,.061,"272f21",7)
				pot(p+Vector3.UP*.28,.065,.061,.026,"343f24",7)
				pot(p+Vector3.UP*.337,.102,.026,.026,"8a472d",7)
				pot(p+Vector3.UP*.08,.13,.062,.062,"efc795" if k%2 else "cb6856",7)
	for i in 3:
		var p:=Vector3(-14.03,LOW,-2.28-i*1.42)
		pot(p,.58,.51,.59,WOOD,12,"madeira")
		pot(p+Vector3.UP*.58,.58,.59,.51,WOOD,12,"madeira")
		for j in 3: pot(p+Vector3.UP*(.09+.45*j),.065,.543 if j!=1 else .606,.543 if j!=1 else .606,DARK,12,"metal")
		solid(p+Vector3.UP*.58,Vector3(1.09,1.16,1.09))
	block(-9.22,LOW,2.2,1.34,.41,2.51,"564033","madeira")
	block(-9.22,LOW+.41,2.2,1.31,.18,2.47,"a0a196","linho",false)
	box(Vector3(-9.22,LOW+.63,3.),Vector3(.85,.166,.43),"d6c9a7","linho",false,.11)
	block(-9.22,LOW+.59,1.5,1.35,.086,.87,"485965","linho",false)
	box(Vector3(-14.75,-2.08,1.821),Vector3(.11,.89,2.43),"305667","metal")
	for i in 9: block(-14.65,-2.5,.8+i*.25,.125,.87,.055,"414946","metal",false)
	for i in 4:
		block(-13.81,LOW,3.96-i*1.22,1.,1.06 if i%2 else 1.92,1.07,"8e6342","madeira")
		block(-13.806,LOW+.46,3.96-i*1.22,1.025,.073,1.086,"503625","",false)
	pot(Vector3(-10.58,LOW,3.71),.57,.23,.241,"6d6657")
	pot(Vector3(-10.58,LOW+.57,3.71),.29,.058,.057,"76a4bf")
	sign_at(Vector3(-11.25,-1.036,-1.44),"D E P Ó S I T O",.0032,PI)
	lamp(Vector3(-11.76,-1.88,-2.41),"df6737",.78,2.4)
	item("safra",Vector3(-11.63,-2.36,-8.34),"Consultar safras")

func artwork(p:Vector3,angle:float,w:float,print_texture:Texture2D=null) -> void:
	var height:=w*.5 if print_texture==null else w*print_texture.get_height()/print_texture.get_width()
	var z:=Vector3.BACK.rotated(Vector3.UP,angle)
	box(p,Vector3(w+.12,height+.15,.084),DARK,"madeira",false,angle)
	var mi:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(w,height)
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=print_texture if print_texture else preload("res://assets/serra.png")
	mat.roughness=.58 if print_texture else .88
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	quad.material=mat
	mi.mesh=quad
	add_child(mi)
	mi.position=p+z*.05
	mi.rotation.y=angle

func shelf(x:float,y:float,z:float,width:float,angle:float=0.) -> void:
	var center:=Vector3(x,y,z)
	var axis:=Vector3.RIGHT.rotated(Vector3.UP,angle)
	var front:=Vector3.BACK.rotated(Vector3.UP,angle)
	box(center+Vector3.UP*1.39,Vector3(width,2.78,.38),"66422e","madeira",true,angle)
	# The lip of the shelves and the spines project beyond the structural back.
	# Layer 8 affects only lenses and stays out of Recast and movement queries.
	solid(center+Vector3.UP*1.39+front*.126,Vector3(width+.064,2.78,.66),Vector3(0,angle,0),8)
	for i in 6:
		var p:=center+Vector3.UP*(.22+i*.431)+front*.23
		box(p,Vector3(width,.056,.41),"bb8051","madeira",false,angle)
		var a:float=-width*.5+.12
		while a<width*.5-.09:
			# Leather-bound runs share a single front. Individual volumes break the silhouette.
			var room:float=width*.5-a-.11
			if room>.38 and rng.randf()<.42:
				var span:=minf(room,rng.randf_range(.381,.793))
				var bh:=rng.randf_range(.279,.357)
				var part:=rng.randf_range(.41,.482) if span<.51 else rng.randf_range(.646,.99)
				var left:=rng.randf_range(0.,.999-part)
				var offset:=rng.randf_range(.12,.143)
				var mid:=p+axis*(a+span*.5)+Vector3.UP*(.03+bh*.5)
				box(mid,Vector3(span,bh,2.*offset),"503833","madeira",false,angle)
				var col:String=["ffe7ca","f2d5b8","cedfde","fffaf1"][rng.randi()%4]
				inset(mid+front*(offset+.003),span,bh,Paint.BOOKS,angle,0.,col,Rect2(left,0.,part,1.))
				a+=span+.042
				continue
			var h:=rng.randf_range(.21,.37)
			var w:=rng.randf_range(.044,.103)
			var color:String=["9c4d36","6b523b","bc8c4b","336059","37353b","cdb389","823b30","284351"][rng.randi()%8]
			box(p+axis*a+Vector3.UP*(.029+h*.5),Vector3(w,h,.247),color,"linho",false,angle)
			box(p+axis*a+Vector3.UP*(.061+h*.52)+front*.128,Vector3(w*.8,.028,.013),"d8b373","",false,angle)
			a+=w+.015
	for i in ceili(width/1.25)+1:
		box(center+axis*(width*(float(i)/ceili(width/1.25)-.5))+Vector3.UP*1.37+front*.26,Vector3(.057,2.74,.38),"724830","madeira",false,angle)

func office() -> void:
	shelf(-10.52,HIGH,-9.48,7.88)
	shelf(-6.68,HIGH,-3.13,3.52,-PI/2)
	artwork(Vector3(-12.72,5.67,4.74),PI,2.21,preload("res://assets/figurino/instituto.png"))
	box(Vector3(-13.642,4.979,4.665),Vector3(.221,.114,.014),"12825d","linho",false,.034)
	block(-12.72,4.651,4.728,1.21,.167,.073,DARK,"madeira",false)
	sign_at(Vector3(-12.72,4.735,4.68),"CONSELHO DO INSTITUTO",.00142,PI)
	block(-12.22,HIGH,4.08,4.37,.85,.81,"78432b","madeira")
	for i in 3:
		var p:=Vector3(-11.73+i*.56,4.65,4.01)
		pot(p,.083,.14,.154,DARK)
		pot(p+Vector3.UP*.083,.28,.074,.032,GOLD,9,"metal")
		pot(p+Vector3.UP*.36,.17,.04,.17,GOLD,9,"metal")
	block(-11,HIGH+.84,-3.51,3.58,.12,1.52,"bd865a","madeira",false)
	block(-11,HIGH+.965,-3.51,1.92,.017,1.04,"344641","linho",false)
	ledger=preload("fabric.gd").new()
	add_child(ledger)
	ledger.box(Vector3(-10.78,4.825,-3.21),Vector3(.48,.084,.56),"23633f")
	ledger.inset(Vector3(-10.78,4.87,-3.21),.473,.545,Paint.ALBUM,0.,-PI/2,"cff9d7")
	ledger.box(Vector3(-10.95,4.873,-3.2),Vector3(.079,.008,.582),"137449","linho")
	ledger.sign_at(Vector3(-10.78,4.879,-3.08),"1999",.0023,0).rotation.x=-PI/2
	ledger.finish()
	for i in 5:
		box(Vector3(-9.81,4.768+i*.032,-3.43),Vector3(.46,.03,.61),"e9d2aa","",false,rng.randf_range(-.13,.18))
	pot(Vector3(-12.12,4.76,-3.71),.045,.178,.18,GOLD,10,"metal")
	rod(Vector3(-12.12,4.79,-3.71),Vector3(-12.04,5.34,-3.61),.023,.023,GOLD)
	pot(Vector3(-12.04,5.24,-3.61),.167,.236,.19,"246650",10)
	pot(Vector3(-12.04,5.205,-3.61),.032,.191,.212,"fffbd6",10,"light")
	lamp(Vector3(-12.04,5.08,-3.61),"ffb859",1.21,2.75)
	if art.place("farm_armchair",Vector3(-11,HIGH,-4.99),-1.31,-.14):
		solid(Vector3(-11,HIGH+.6,-4.99),Vector3(.84,1.2,.84))
	else:
		block(-11,HIGH,-4.87,.64,.51,.6,DARK,"madeira")
		block(-11,HIGH+.48,-5.18,.67,.8,.12,"824834","linho")
	block(-10.76,HIGH+.003,-2.92,5.46,.013,4.61,"853931","tapete",false)
	for i in 2:
		for s:int in [-1,1]:
			block(-10.76,HIGH+.019,-2.92+s*(2.07+i*.086),5.16,.004,.043,"ddaa6e","",false)
			block(-10.76+s*(2.39+i*.086),HIGH+.019,-2.92,.043,.004,4.12,"ddaa6e","",false)
	lamp(Vector3(-12.41,6.31,2.55),"ffa456",3.51,5.61)
	for x:float in [-13.74,-10.5,-7.51]:
		lamp(Vector3(x,6.45,-8.36),"ffba62",1.04,2.82)
		box(Vector3(x,7.08,-8.36),Vector3(.265,.07,.25),PALE,"light")
	block(12.35,HIGH,-3.49,5.27,3.35,.21,"bcaa95","cimento")
	block(7.04,HIGH,-3.49,1.33,3.35,.21,"bcaa95","cimento")
	block(8.71,HIGH+2.38,-3.49,2.03,.97,.21,"bcaa95","cimento")
	sign_at(Vector3(8.69,6.51,-3.61),"SUÍTE",.0034,PI,DARK)
	block(11.86,HIGH,.79,2.91,.49,3.44,"805a42","madeira")
	block(11.86,HIGH+.49,.79,2.87,.216,3.41,"f4dfca","linho",false)
	block(11.86,HIGH+.71,.34,2.94,.108,2.45,"3e5050","linho",false)
	block(11.86,HIGH,2.58,3.12,1.36,.165,"884932","madeira")
	for i in 4:
		inset(Vector3(10.74+i*.747,4.796,2.491),.713,.632,Paint.CANE,PI)
		inset(Vector3(10.767+i*.728,4.622,.77),.722,1.465,Paint.LINEN,PI,-PI/2,"c7d0c9")
	for s:int in [-1,1]:
		box(Vector3(11.86+.711*s,HIGH+.757,2.02),Vector3(1.2,.182,.63),"e4cbae","linho",false,.04*s)
		block(11.86+2.1*s,HIGH,2.12,.78,.71,.81,"935433","madeira")
		lamp(Vector3(11.86+2.1*s,4.94,2.12),"ffb469",1.43,3.1)
		pot(Vector3(11.86+2.1*s,4.51,2.12),.28,.12,.091,DARK)
		pot(Vector3(11.86+2.1*s,4.79,2.12),.29,.26,.18,PALE,9,"light")
	album=preload("fabric.gd").new()
	add_child(album)
	album.box(Vector3(9.6,4.562,1.91),Vector3(.396,.088,.376),"bb6332")
	album.inset(Vector3(9.6,4.609,1.91),.388,.369,Paint.ALBUM,PI,-PI/2)
	album.sign_at(Vector3(9.6,4.613,1.833),"1998",.00214,0).rotation.x=-PI/2
	album.finish()
	item("album",Vector3(9.6,4.76,1.76),"Abrir álbum da família")
	artwork(Vector3(11.86,5.74,-3.34),0,3.71)
	for i in 4: block(10.38+i*1.28,HIGH,-4.087,1.251,3.29,.879,WOOD,"madeira")
	artwork(Vector3(6.08,5.49,-2.87),-PI/2,2.92)
	sign_at(Vector3(-6.08,5.35,-5.01),"FERRAZ",.0032,PI/2)
	sign_at(Vector3(-6.08,5.12,-5.01),"ESCRITÓRIO",.002,PI/2)
	artwork(Vector3(-12.02,1.9,4.755),PI,2.91)
	shelf(-6.68,0,-3.2,3.61,-PI/2)
	lamp(Vector3(-7.75,2.11,-3.2),"ff993a",1.38,3.24)
