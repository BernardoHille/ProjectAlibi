extends "fabric.gd"

const DARK="252830"
const WOOD="b26e47"
const PALE="efdfc6"
const BLACK="17171d"
const GOLD="d9984f"
var gate:Node3D
var gate_hit:CollisionShape3D

func landscape() -> void:
	rng.seed=19099
	# Road shoulder and garden around a hollow foundation.
	block(0,-.29,26,140,.29,8,"686777","pista")
	for side:int in [-1,1]:
		block(0,.001,26+side*3.72,140,.006,.11,"ece4c5","pista",false)
		block(0,.002,26+side*.105,140,.006,.107,"ffbd53","pista",false)
		block(0,-.31,26+side*5,140,.30,2,"988674","pista")
		solid(Vector3(32*side,2,0),Vector3(.2,5,90))
		solid(Vector3(0,2,33*side),Vector3(80,5,.2))
		block(side*39,-.33,-2.5,48,.30,15,"819052","grama")
	block(0,-.33,13,126,.30,16,"819052","grama")
	block(0,-.33,-35,126,.30,50,"748750","grama")
	block(0,-.33,47,126,.30,30,"747545","grama")
	block(0,-.2,13,5,.201,16,"b9afa2","pedra")
	block(0,-.19,6.6,29,.19,3.2,"d5c8ae","pedra")
	block(6,-.16,14.6,9,.16,2,"bab19d","pedra")
	for i in 38:
		var a:=TAU*i/38.
		var p:=Vector3(cos(a)*93,-14,sin(a)*93)
		var h:=rng.randf_range(21,34)+5*sin(i*1.61)
		pot(p,h,38,9,"434f61" if i%2 else "354453",8)
		pot(p+Vector3.UP*h,2.4,9,.1,"39485b",8)
	for i in 100:
		var p:=Vector3(rng.randf_range(-57,57),-.3,rng.randf_range(-50,51))
		if absf(p.x)<29 and p.z>-28 and p.z<34: continue
		if absf(p.z-26)<5: continue
		pine(p,rng.randf_range(6,20),false)
	for p:Vector3 in [Vector3(-9,0,16),Vector3(11,0,19),Vector3(22,0,11),Vector3(-23,0,14),Vector3(-26,0,-8),Vector3(23,0,-13),Vector3(-8,0,-23),Vector3(-18,0,32),Vector3(9,0,32),Vector3(21,0,32),Vector3(-28,0,32),Vector3(0,0,-27)]:
		pine(p,rng.randf_range(9.,15.),true)
		for j in 10: fern(p+Vector3(rng.randf_range(-2.1,2.1),0,rng.randf_range(-.96,.96)),rng.randf_range(.45,1.4))
	for i in 68:
		var p:=Vector3(rng.randf_range(-42,42),0,rng.randf_range(-28,16))
		if absf(p.x)>24 or p.z < -19:
			broadleaf(p,rng.randf_range(3.2,9.4))
	for p:Vector3 in [Vector3(6.83,0,13.6),Vector3(-7.6,0,11.3),Vector3(-18.3,0,3.8),Vector3(-20.2,0,-13.3),Vector3(-16.7,0,15.3),Vector3(17.9,0,16.6),Vector3(19.6,0,20.6),Vector3(-23,0,31.9),Vector3(15,0,32.1)]:
		broadleaf(p,rng.randf_range(5.,7.7),p.x>6.8 and p.x<7. or p.x< -18.)
		solid(p+Vector3.UP*1.5,Vector3(.59,3,.59))
	for i in 145:
		var p:=Vector3(rng.randf_range(-31,31),0,[20.75,32.1,8.7][i%3]+rng.randf_range(-.34,.34))
		if absf(p.x)>5 and (p.z>25 or p.x>6 or p.x< -16): fern(p,rng.randf_range(.22,.75))
	for i in 260:
		var p:=Vector3(rng.randf_range(-32,32),.012,[21.9,30.2][i%2]+rng.randf_range(-.95,.95))
		box(p,Vector3(.055,.003,rng.randf_range(.07,.18)),["aa7039","e79f3c","664832","7e7b3d"][i%4],"",false,rng.randf()*PI)
	for i in 6:
		var x:float=i*13-32
		var p:=Vector3(x,0,31.83)
		pot(p,7.2,.126,.08,"978675",7,"cimento")
		solid(p+Vector3.UP*3,Vector3(.23,6,.23))
		rod(p+Vector3.UP*5.8,p+Vector3(0,6.7,-1.8),.04,.04,DARK)
		box(p+Vector3(0,6.7,-1.8),Vector3(.35,.12,.73),DARK)
		box(p+Vector3(0,6.62,-1.8),Vector3(.3,.07,.66),PALE,"light")
		lamp(p+Vector3(0,6.4,-1.8),"ffd594",3.,9.)
		for j in 10:
			var a:=j*.1
			var b:float=(j+1)*.1
			rod(p+Vector3(13*a,7-sin(a*PI)*.49,0),p+Vector3(13*b,7-sin(b*PI)*.49,0),.014,.014,BLACK,4)
	for i in 4:
		for s:int in [-1,1]:
			var p:=Vector3(s*2.8,0,9+i*2.35)
			pot(p,.55,.087,.087,DARK)
			pot(p+Vector3.UP*.55,.09,.084,.084,PALE,8,"light")
			pot(p+Vector3.UP*.64,.06,.09,.09,DARK)
			lamp(p+Vector3.UP*.55,"ffb766",.85,2.2)
	for i in 2:
		box(Vector3(24 if i else -24,1.25,0),Vector3(.25,2.5,36),"9c8774","muro",true)
	for s:int in [-1,1]:
		block(28*s,0,18,8,2.35,.4,"705d4d","muro")
	block(0,0,-18,48,1.2,.24,"847865","muro")
	block(-13,0,18,22,2.05,.32,"716458","muro")
	block(12,0,18,20,2.05,.32,"716458","muro")
	block(23,0,18,2,.81,.36,"897a65","muro")
	item("salto",Vector3(23,.86,18),"Transpor mureta")
	for s:int in [-1,1]:
		block(s*2.16,0,18,.5,2.85,.64,"c4b7a4")
		block(s*2.16,2.85,18,.42,.096,.48,PALE,"light",false)
		block(s*2.16,2.95,18,.55,.1,.61,DARK,"metal",false)
	block(-4.1,0,18.2,3.5,.92,2.4,"ccbaa7")
	block(-4.1,.92,18.2,3.42,1.5,2.32,"6f938f","glass")
	block(-4.1,2.42,18.2,3.5,.21,2.4,WOOD,"madeira")
	block(-4.1,2.63,18.2,4.35,.22,3.4,PALE)
	for i in 4: block(-5.8+i*1.13,.92,19.37,.067,1.5,.084,BLACK,"metal",false)
	block(-4.1,1.02,17.24,3.35,1.37,.12,"4d4f50","",false)
	lamp(Vector3(-4.1,1.99,18.7),"ffcc83",1.,3.)
	lamp(Vector3(-3.4,2.43,20.25),"ffbc82",1.6,4.5)
	sign_at(Vector3(-4.1,.58,19.411),"P O R T A R I A",.0028)
	block(4.66,0,18.23,4.52,2.32,.4,"564133","madeira")
	for i in 22: block(2.52+i*.2,.02,18.45,.072,2.3,.12,WOOD,"madeira",false)
	block(4.67,.71,18.53,3.94,.91,.087,DARK,"metal",false)
	sign_at(Vector3(4.67,1.28,18.59),"C A S A    F E R R A Z",.004)
	sign_at(Vector3(4.67,.94,18.59),"S E R R A    D A S    A N T A S      /      7 1",.0016,0,"d99f64")
	lamp(Vector3(4.6,1.96,19.22),"ffb062",1.9,3.4)
	gate=Node3D.new()
	add_child(gate)
	gate.position=Vector3(0,0,18)
	var part:=preload("fabric.gd").new()
	gate.add_child(part)
	for i in 21: part.block(-1.8+i*.18,.08,0,.076,2.09,.095,DARK,"metal",false)
	for i in 2: part.block(0,.18+i*1.79,0,3.82,.105,.12,DARK,"metal",false)
	part.finish()
	var body:=StaticBody3D.new()
	gate.add_child(body)
	body.collision_layer=4
	gate_hit=CollisionShape3D.new()
	gate_hit.shape=BoxShape3D.new()
	gate_hit.shape.size=Vector3(3.85,2.24,.18)
	gate_hit.position.y=1.12
	body.add_child(gate_hit)
	car(Vector3(-12,0,21.08),true,"eee8d9")
	car(Vector3(6,0,30.96),false,"343848")
	item("van",Vector3(-13.72,1,21.94),"Pegar uniforme e pizza")
	car(Vector3(15.7,0,21.19),false,"432837")
	item("ordem",Vector3(13.18,1.,21.31),"Vestir uniforme de manutenção")
	item("carro",Vector3(5.7,1.,30.),"Sair da serra")

func broadleaf(p:Vector3,h:float,bloom:bool=false) -> void:
	var base:=p+Vector3(.21,h*.43,.13)
	rod(p,base,h*.049,h*.033,"503d31",7,"madeira")
	for i in (14 if bloom else 8):
		var a:=i*2.4
		var r:=h*rng.randf_range(.13,.28)
		var b:=base+Vector3(cos(a)*r,h*rng.randf_range(.13,.51),sin(a)*r)
		var k:=b.lerp(base,.41)+Vector3(.14,-.38,.14)
		rod(base,k,h*.025,h*.012,"42372e",5)
		rod(k,b,h*.013,.041,"493529",5)
		for j in (7 if bloom else 3):
			var c:=Vector3(cos(j*2.4),rng.randf_range(-.55,.48),sin(j*2.4))*r*.61+b
			var m:=r*rng.randf_range(.52,.99)
			var hue:String=["f7a527","fab334","ebb653","ec8d19","ffca51"][rng.randi()%5] if bloom else ["354827","334932","243d32","596533"][rng.randi()%4]
			pot(c-Vector3.UP*m*.72,m*.74,m*.34,m,hue,7,"grama")
			pot(c,m*.62,m,m*.28,hue,7,"grama")

func pine(p:Vector3,h:float,hit:bool) -> void:
	var top:=p+Vector3.UP*h
	rod(p,top,h*.021,.09,"60483c",7,"madeira")
	if hit: solid(p+Vector3.UP*h*.45,Vector3(.4,h*.9,.4))
	for i in (17 if hit else 9):
		var a:=i*2.39
		var f:=float(i)/(17 if hit else 9)
		var base:=top-Vector3.UP*h*(.37-.33*f)
		var tip:=base+Vector3(cos(a),.43,sin(a))*h*(.32-f*.216)*rng.randf_range(.78,1.15)
		var knee:=base.lerp(tip,.72)-Vector3.UP*h*.058
		rod(base,knee,.1,.061,"48382f",5)
		rod(knee,tip,.062,.027,"48382f",5)
		for k in (3 if hit else 1):
			var q:=tip+Vector3(cos(a+2*k),0,sin(a+2*k))*h*.049
			var r:=rng.randf_range(.065,.108)*h
			pot(q-Vector3.UP*.23,.42,r*.37,r,["203e32","244837","38513b"][i%3],6,"grama")
			pot(q+Vector3.UP*.19,.52,r,r*.32,["486530","375b38","57693c"][i%3],6,"grama")

func fern(p:Vector3,h:float) -> void:
	var st:=surface(p,"")
	for i in 17:
		var a:=i*2.4
		var dir:=Vector3(cos(a),0,sin(a))
		var perp:=Vector3(-dir.z,0,dir.x)*h*.073
		var tip:=p+(dir*rng.randf_range(.22,.96)+Vector3.UP*rng.randf_range(.12,.82))*h
		var mid:=tip.lerp(p,.45)+Vector3.UP*.33*h
		var col:=Color(["355233","596d32","788540","234c39","697a38"][i%5])
		face(st,p,mid-perp,tip,tip,col)
		face(st,p,tip,mid+perp,mid+perp,col.lightened(.08))

func car(p:Vector3,van:bool,col:String) -> void:
	var st:=surface(p,"metal")
	var windshield:="2c4147"
	var rows:=[[-2.18,.36,.78],[-2.12,.88,.88],[-1.29,.95,.88],[-.95,1.87,.81],[.64,1.9,.81],[1.29,.94,.87],[2.03,.82,.82],[2.12,.38,.8]] if not van else [[-2.2,.36,.79],[-2.2,1.84,.855],[-2.08,1.98,.83],[.26,1.98,.835],[.44,1.72,.81],[.88,1.69,.78],[1.49,1.01,.86],[2.03,.91,.83],[2.14,.37,.78]]
	for i in rows.size():
		var a:Array=rows[i]
		var b:Array=rows[(i+1)%rows.size()]
		var glass:bool=(i==5 if van else i in [2,4])
		face(st,p+Vector3(a[0],a[1],a[2]),p+Vector3(b[0],b[1],b[2]),p+Vector3(b[0],b[1],-b[2]),p+Vector3(a[0],a[1],-a[2]),Color(windshield if glass else col))
		for s:int in [-1,1]:
			var start:=p+Vector3(0,.66,s*.872)
			face(st,start,p+Vector3(a[0],a[1],a[2]*s),p+Vector3(b[0],b[1],b[2]*s),p+Vector3(b[0],b[1],b[2]*s),Color(col))
	solid(p+Vector3(0,.79,0),Vector3(4.26,1.58,1.72))
	for s:int in [-1,1]:
		for x:float in [-1.41,1.43]:
			var a:=p+Vector3(x,.345,s*.752)
			rod(a,a+Vector3(0,0,s*.183),.353,.353,BLACK,12)
			a.z+=s*.184
			rod(a,a+Vector3(0,0,s*.019),.205,.205,"bfbbaa",10,"metal")
			rod(a,a+Vector3(0,0,s*.036),.092,.092,DARK,8)
		box(p+Vector3(0,.53,.881*s),Vector3(4.13,.084,.034),DARK)
		box(p+Vector3(1.17,1.12,s*.98),Vector3(.19,.13,.26),DARK)
		box(p+Vector3(2.126,.752,s*.551),Vector3(.055,.17,.4),"fff7ca","light")
		box(p+Vector3(-2.204,.765,s*.63),Vector3(.04,.25,.19),"c82524")
		box(p+Vector3(s*2.13,.411,0),Vector3(.21,.19,1.68),DARK)
		var lo:=.37 if van else -.84
		var y:=1.62 if van else 1.801
		face(st,p+Vector3(lo,.996,s*.887),p+Vector3(lo,y,s*.84),p+Vector3(.805,y,s*.84),p+Vector3(1.31,.996,s*.887),Color(windshield))
		box(p+Vector3(.388,1.34,s*.893),Vector3(.06,.735,.04),BLACK)
		box(p+Vector3(.53,.913,s*.892),Vector3(.155,.037,.035),BLACK)
		if van:
			box(p+Vector3(-.943,1.308,.883*s),Vector3(2.29,.93,.024),"af221d")
			box(p+Vector3(-.94,.773,.89*s),Vector3(2.36,.084,.029),"27845e")
			sign_at(p+Vector3(-.94,1.444,s*.906),"Forno do Nono",.00497,0 if s==1 else PI)
			sign_at(p+Vector3(-.94,1.106,s*.906),"P I Z Z A R I A    •    D E S D E   1 9 8 2",.00187,0 if s==1 else PI)
			sign_at(p+Vector3(-2.211,1.33,0),"NONO",.005,-PI/2,"b6281f")
	box(p+Vector3(2.156,.69,0),Vector3(.049,.235,.653),BLACK)
	for i in 3: box(p+Vector3(2.187,.621+i*.064,0),Vector3(.02,.012,.552),PALE)
	box(p+Vector3(2.248,.44,0),Vector3(.02,.14,.45),PALE)
	sign_at(p+Vector3(2.261,.44,0),"SRA • 1978",.00123,PI/2,BLACK)
