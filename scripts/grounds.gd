extends "fabric.gd"

var art:=preload("curation.gd").new()

const DARK="252830"
const WOOD="b26e47"
const PALE="efdfc6"
const BLACK="17171d"
const GOLD="d9984f"
var gate:Node3D
var gate_hit:CollisionShape3D

func landscape() -> void:
	art.name="Acervo"
	add_child(art)
	rng.seed=19099
	# Road shoulder and garden around a hollow foundation.
	block(0,-.29,26,140,.29,8,"686777","pista")
	for side:int in [-1,1]:
		block(0,.001,26+side*3.72,140,.006,.11,"ece4c5","linho",false)
		block(0,.002,26+side*.105,140,.006,.107,"ffbd53","linho",false)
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
	ridges()
	for i in 38: rng.randf()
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
	item("van",Vector3(-13.61,1.12,22.303),"Pegar uniforme e pizza")
	car(Vector3(15.7,0,21.19),false,"432837")
	item("ordem",Vector3(13.18,1.,21.31),"Vestir uniforme de manutenção")
	item("carro",Vector3(5.7,1.,30.),"Sair da serra")

func ridge_point(a:float,band:int) -> Vector3:
	var t:=a+band*1.99
	var r:=78.+band*41.+14.*cos(t*5.)
	var y:=11.+band*8.4+4.*sin(3.*t)+3.54*sin(t*8.)+1.84*cos(t*22.)+.57*sin(t*63.)
	return Vector3(cos(a)*r,y,sin(a)*r)

func ridges() -> void:
	for band in 3:
		var hue:=Color(["293c3a","405367","687489"][band])
		for i in 180:
			var a:=ridge_point(TAU*i/180.,band)
			var b:=ridge_point(TAU*(i+1)/180.,band)
			var c:=Vector3(b.x*.8,-12,b.z*.8)
			var d:=Vector3(a.x*.8,-12,a.z*.8)
			var st:=surface(a,"")
			face(st,a,b,c,d,hue)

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
			rng.randi()
			if j>0:continue
			var id:="bush_02" if bloom and i%3!=0 else "bush_05"
			if p.length()>26. and art.has("home_tree_001"): id="home_tree_001"
			art.crown(id,c.lerp(b,.54),m*3.32,m*2.17,a)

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
			if k>0:continue
			var id:="bush_05" if hit or not art.has("home_tree_001") else "home_tree_001"
			art.crown(id,q+Vector3.UP*.14,r*3.38,r*.967,a)

func fern(p:Vector3,h:float) -> void:
	# Root a different silhouette in each bed. Keep the random stream of the grove stable.
	var variants:=["more_ar6","home_plants_flowers_010","more_ar8","bush_04","bush_03"]
	var which:=posmod(hash(p),variants.size())
	var id:String=variants[which]
	var scale_plant:=1.2
	var high:=.73
	if p.y>.08:
		id="bush_04" if p.y>.58 else "home_plants_flowers_010"
		scale_plant=.82
		high=.85
	if not art.has(id): id="bush_04" if which%2==0 else "bush_01"
	if art.has(id):
		art.crown(id,p+Vector3.UP*high*h*.417,h*scale_plant,h*high,p.x+p.z+h)
		for j in 34: rng.randf()
		return
	var st:=surface(p,"")
	for i in 17:
		var a:=i*2.4
		var dir:=Vector3(cos(a),0,sin(a))
		var perp:=Vector3(-dir.z,0,dir.x)*h*.034
		var tip:=p+(dir*rng.randf_range(.22,.96)+Vector3.UP*rng.randf_range(.12,.82))*h
		var mid:=tip.lerp(p,.45)+Vector3.UP*.33*h
		var col:=Color(["355233","596d32","788540","234c39","697a38"][i%5])
		face(st,p,mid-perp,tip,tip,col)
		face(st,p,tip,mid+perp,mid+perp,col.lightened(.08))

func car(p:Vector3,van:bool,col:String) -> void:
	if van and art.has("car4"):
		art.place("car4",p,4.35,PI/2)
		solid(p+Vector3(0,.891,0),Vector3(4.31,1.806,1.948))
		for side:int in [-1,1]:
			var board:=advert(p+Vector3(-.632,1.222,side*1.015),Vector2(2.448,.941),0. if side>0 else PI)
			board.rotation.x=-.127
			lamp(p+Vector3(2.29,.716,side*.571),"ffda91",.39,2.4)
		advert(p+Vector3(-2.118,1.217,0),Vector2(1.59,.72),-PI/2)
		return
	if not van:
		var id:="car2" if p.z>25. else ("car5" if p.z<10. else "car3")
		if art.has(id):
			var model:=art.place(id,p+Vector3.UP*.003,4.4 if id!="car3" else 4.12,PI/2)
			solid(p+Vector3(0,.755,0),Vector3(4.31,1.51,1.75))
			if p.z>25:
				art.fleet=model
				lamp(p+Vector3(-2.43,.71,-.45),"ff5434",.53,1.96)
				lamp(p+Vector3(1.01,1.94,-1.06),"ffd997",1.63,4.2)
			return
	var st:=surface(p,"metal")
	var windshield:="2c4147"
	var rows:=[[-2.18,.32,.765],[-2.17,.816,.849],[-1.46,.926,.886],[-.79,1.439,.735],[.51,1.45,.736],[1.236,.882,.871],[2.102,.758,.823],[2.162,.316,.795]] if not van else [[-2.2,.36,.79],[-2.2,1.84,.855],[-2.08,1.98,.83],[.26,1.98,.835],[.44,1.72,.81],[.88,1.69,.78],[1.49,1.01,.86],[2.03,.91,.83],[2.14,.37,.78]]
	for i in rows.size():
		var a:Array=rows[i]
		var b:Array=rows[(i+1)%rows.size()]
		var glass:bool=(i==5 if van else i in [2,4])
		face(st,p+Vector3(a[0],a[1],a[2]),p+Vector3(b[0],b[1],b[2]),p+Vector3(b[0],b[1],-b[2]),p+Vector3(a[0],a[1],-a[2]),Color(windshield if glass else col))
		for s:int in [-1,1]:
			var start:=p+Vector3(0,.626,s*.873)
			face(st,start,p+Vector3(a[0],a[1],a[2]*s),p+Vector3(b[0],b[1],b[2]*s),p+Vector3(b[0],b[1],b[2]*s),Color(col))
	solid(p+Vector3(0,.776,0),Vector3(4.31,1.534,1.741))
	box(p+Vector3(0,.32,0),Vector3(3.75,.126,1.54),BLACK)
	box(p+Vector3(-2.212,.572,0),Vector3(.053,.23,1.56),BLACK)
	box(p+Vector3(-2.245,.55,0),Vector3(.039,.149,.478),"f1e2c2")
	sign_at(p+Vector3(-2.268,.554,0),"BNT  5421" if van else "SRA  1978",.00136,-PI/2,BLACK)
	if not van:
		box(p+Vector3(-.144,1.443,0),Vector3(1.32,.032,1.451),col,"metal")
		for i in 6:
			var f:=.13*i
			box(p+Vector3(-1.448+.67*f,.942+.51*f,0),Vector3(.012,.009,1.55-.16*f),"5f6567")
		if p.z>25:
			lamp(p+Vector3(-2.43,.74,-.45),"ff5434",.48,1.96)
			lamp(p+Vector3(1.01,1.94,-1.06),"ffd997",1.73,4.2)
	for s:int in [-1,1]:
		for x:float in [-1.41,1.43]:
			var a:=p+Vector3(x,.345,s*.752)
			rod(a,a+Vector3(0,0,s*.183),.353,.353,BLACK,12)
			a.z+=s*.184
			rod(a,a+Vector3(0,0,s*.019),.221,.221,"aeb4b3",14,"metal")
			rod(a,a+Vector3(0,0,s*.036),.145,.145,DARK,12)
			for k in 6:
				var phi:=k*PI/3.
				var center:=a+Vector3(0,0,s*.043)
				rod(center,center+Vector3(.195*cos(phi),.195*sin(phi),0),.036,.026,"c9c4b9",5,"metal")
			rod(a+Vector3(0,0,s*.044),a+Vector3(0,0,s*.068),.065,.065,"918f8c",9,"metal")
		box(p+Vector3(0,.481,.881*s),Vector3(4.13,.049,.042),DARK)
		box(p+Vector3(0,.802,.875*s),Vector3(4.05,.021,.032),"c1b6a5","metal")
		box(p+Vector3(.974,.967,s*.941),Vector3(.203,.12,.241),DARK)
		box(p+Vector3(.868,.976,s*.976),Vector3(.014,.079,.158),"84979a","metal")
		box(p+Vector3(2.126,.664,s*.551),Vector3(.061,.147,.425),"c7b79a","metal")
		box(p+Vector3(2.161,.665,s*.537),Vector3(.017,.109,.312),"fff7ca","light" if van else "")
		box(p+Vector3(-2.236,.643,s*.532),Vector3(.064,.152,.445),"da3224")
		box(p+Vector3(-2.27,.689,s*.532),Vector3(.013,.052,.415),"ff6835")
		box(p+Vector3(s*2.13,.411,0),Vector3(.21,.19,1.68),DARK)
		var lo:=.37 if van else -1.302
		var yl:=1.016 if van else .914
		var y:=1.62 if van else 1.395
		var a:=p+Vector3(lo,yl,s*.89)
		var b:=p+Vector3(.38 if van else -.754,y,s*(.843 if van else .777))
		var c:=p+Vector3(.831 if van else .475,y,s*(.843 if van else .777))
		var d:=p+Vector3(1.31 if van else 1.106,yl,s*.896)
		face(st,a,b,c,d,Color(windshield))
		for pair:Array in [[a,b],[b,c],[c,d],[d,a]]:
			rod(pair[0],pair[1],.026,.026,DARK,5)
		if not van:
			rod(a.lerp(d,.49),b.lerp(c,.49),.049,.052,BLACK,5)
			for dx:float in [-1.16,-.01,1.065]:
				rod(p+Vector3(dx,.53,s*.884),p+Vector3(dx,.898,s*.891),.007,.007,BLACK,4)
			box(p+Vector3(-1.01,.751,s*.89),Vector3(.176,.034,.032),BLACK)
			box(p+Vector3(-.028,.751,s*.89),Vector3(.172,.034,.032),BLACK)
		else:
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
