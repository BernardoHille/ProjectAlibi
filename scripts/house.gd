extends "garden.gd"

var box_on_counter:Node3D

func kitchen() -> void:
	block(10.76,.001,-2.52,8.47,.014,14.93,"95a698","pedra",false)
	block(14.833,.961,-.16,.073,.85,9.94,PALE,"azulejo",false)
	block(10.75,.64,-5.852,8.34,.79,.046,PALE,"azulejo",false)
	block(14.41,0,-.16,1.02,.88,9.99,"56766b","madeira")
	block(14.37,.88,-.16,1.1,.08,10.02,"323034","pedra")
	for i in 10:
		var z:float=4.31-i
		block(14.56,1.71,z,.66,1.12,.969,"d5c099","madeira",false)
		block(14.2,1.83,z,.07,.041,.56,GOLD,"metal",false)
		block(13.882,.71,z,.055,.03,.56,GOLD,"metal",false)
	block(14.24,1.66,-.14,.1,.04,9.97,PALE,"light",false)
	block(9,0,2.82,3.61,.94,1.16,"6d978a","madeira")
	block(9,.94,2.82,3.76,.084,1.28,"f9e7cb","pedra")
	block(9,.14,3.42,3.62,.66,.03,"41655a","linho",false)
	sign_at(Vector3(9,.49,3.448),"E N T R E G A S",.0034)
	item("bancada",Vector3(9.76,1.13,3.33),"Deixar pizza")
	box_on_counter=preload("fabric.gd").new()
	add_child(box_on_counter)
	if art.has("pizza_box_semi_close_with_pizza"):
		art.place("pizza_box_semi_close_with_pizza",Vector3(9.76,1.024,2.94),.53,-.16,box_on_counter)
	else:
		box_on_counter.box(Vector3(9.76,1.06,3.09),Vector3(.47,.07,.47),"ebc999")
		box_on_counter.box(Vector3(9.76,1.098,3.09),Vector3(.48,.018,.48),"af2524")
	box_on_counter.finish()
	box_on_counter.hide()
	block(7.73,1.024,2.76,.45,.48,.43,"29262b","metal",false)
	block(7.73,1.21,2.986,.36,.23,.05,"a33829","",false)
	sign_at(Vector3(7.73,1.34,3.017),"SERRA",.00125)
	for i in 4:
		pot(Vector3(8.14+i*.158,1.024,2.96),.124,.05,.066,"fbefd9")
	for i in 8: pot(Vector3(14.18,.964+i*.038,3.48),.037,.126,.184,PALE,12)
	pot(Vector3(14.37,.97,1.96),.77,.189,.18,"ac532f",12)
	pot(Vector3(14.37,1.71,1.96),.07,.2,.074,WOOD,12)
	rod(Vector3(14.29,1.19,1.96),Vector3(14.06,1.19,1.96),.026,.026,DARK)
	for i in 6:
		block(14.32,.966,-2+i*.179,.23,.33,.155,["a24624","d89d48","416352"][i%3],"",false)
	for i in 3:
		pendant(Vector3(7.86+i,2.52,2.76),3.53)
		lamp(Vector3(11.22,2.61,2.16-i*4.63),"ffe4ae",1.14,4.62)
	lamp(Vector3(8.65,2.21,2.77),"ffbf72",.38,2.86).light_specular=.073
	block(11.45,0,-3.21,4.34,.93,1.32,"446955","madeira")
	block(11.45,.93,-3.21,4.5,.068,1.48,"473e3a","pedra")
	for i in 4:
		if i==3 and art.has("pan"): continue
		pot(Vector3(10.38+i*.63,1.,-3.19),.31,.226,.256,"9e9486",12,"metal")
		pot(Vector3(10.38+i*.63,1.31,-3.19),.05,.269,.058,"aca59b",12,"metal")
	block(11.45,2.29,-3.21,4.5,.24,1.48,"bbb2a6","metal",false)
	block(11.45,2.53,-3.21,2.,1.,.87,"aaa8a3","metal",false)
	block(10.75,0,-6.,8.36,3.54,.24,PALE)
	for i in 3:
		block(13.83-i*1.1,0,-5.34,1.03,2.3,.95,"a6b1a8","metal")
		block(13.44-i*1.1,.83,-4.83,.036,.64,.08,DARK,"metal",false)
	sign_at(Vector3(9.05,1.9,-5.865),"COPA   /   01",.005,0,DARK)

func build() -> void:
	landscape()
	shell()
	lounge()
	kitchen()
	basement()
	upstairs()
	reserve()
	office()
	garden()
	preload("set_dressing.gd").new().dress(self)
	art.groves()
	finish()

func shell() -> void:
	floors()
	block(0,7.15,-2.5,31.3,.3,16.4,"e8d4ad")
	for y:float in [0,3.8]:
		block(-12.1,y,5,5.8,3.53,.32,"dab18a","muro")
		block(5.7,y,5,4.1,3.53,.34,"9c623c","madeira")
		for i in 18: block(3.8+i*.222,y,5.22,.085,3.52,.27,"c78952","madeira",false)
		panes(Vector3(-9.19,y,5),7.42,false)
		panes(Vector3(1.8,y,5),1.81,false)
		panes(Vector3(7.76,y,5),3.0,false)
		panes(Vector3(13.18,y,5),1.82,false)
		if y>0:
			panes(Vector3(-1.77,y,5),3.56,false)
			block(12,y,5,2.44,3.53,.32,WOOD,"madeira")
		else:
			block(0,2.46,5,3.57,1.06,.29,WOOD,"madeira")
			block(12,2.46,5,2.44,1.06,.32,"ccbc9e")
			sign_at(Vector3(12,2.82,5.19),"S E R V I Ç O",.0031,0,DARK)
		panes(Vector3(-15,y,-10),15,true)
		block(15,y,-2.5,.26,3.54,15,PALE)
		panes(Vector3(-15,y,-10),13,false)
		panes(Vector3(2,y,-10),13,false)
		if y>0: panes(Vector3(-2,y,-10),4,false)
		else: block(0,2.65,-10,4,.89,.22,WOOD,"madeira")
		for x:float in [-6.25,6.25]:
			block(x,y,3.5,.25,3.54,3,PALE)
			block(x,y,-3.2,.25,3.54,5.3,WOOD,"madeira")
			block(x,y,-9.35,.25,3.54,1.31,PALE)
			block(x,y+2.55,-2.5,.26,.98,14.95,PALE)
		for x:float in [-14.6,-6.,1.5,9.,14.5]:
			box(Vector3(x,y+3.48,5.41),Vector3(.34,.044,.145),PALE,"light")
			lamp(Vector3(x,y+3.18,5.61),"ffb35c",2.4,4.3)
	block(-8.8,3.4,6,14.44,.4,2.4,"debfa1")
	for i in 9: block(-15.81+i*1.76,3.8,7.04,.047,1.02,.049,DARK,"metal",false)
	block(-8.77,4.82,7.04,14.21,.045,.062,WOOD,"madeira",false)
	block(-8.77,3.84,7.04,14.2,.96,.026,"9cdbff","glass",false)
	block(0,3.14,7,7.25,.28,5.16,"ccab7e","madeira")
	for s:int in [-1,1]:
		block(s*3.36,0,9,.32,3.15,.32,"665b50","muro")
		lamp(Vector3(s*2.4,2.83,8.66),"ffb569",1.86,4.4)
	block(0,0,1.5,1.34,.46,1.29,"41372f","pedra")
	for i in 15:
		var a:=i*.31
		var p:=Vector3(sin(a)*.46,.56+i*.138,1.53+cos(a)*.39)
		rod(p,p+Vector3(cos(a)*.63,.3,-sin(a)*.63),.139,.075,"d9692e",6,"metal")
	lamp(Vector3(-1,1.92,2.2),"ff9254",2.3,4.2)
	for i in 8: pendant(Vector3(-1.82+cos(i*2.4)*.85,3.12+i*.432,-2+sin(i*2.4)*.91),7.15)
	lamp(Vector3(-2,2,-2),"ffae5f",3.9,6.)
	for p:Vector3 in [Vector3(-7.2,0,4.26),Vector3(5.64,0,4),Vector3(-14.25,0,-9.25),Vector3(6.85,0,-9.35)]:
		planter(p)

func planter(p:Vector3) -> void:
	pot(p,.56,.24,.35,"b36143",10,"cimento")
	pot(p+Vector3.UP*.55,.05,.37,.37,"ad593c",10)
	fern(p+Vector3.UP*.6,1.02)
	fern(p+Vector3.UP*.6,.68)

func panes(p:Vector3,width:float,side:bool) -> void:
	var axis:=Vector3.BACK if side else Vector3.RIGHT
	var deep:=Vector3.RIGHT if side else Vector3.BACK
	var n:=ceili(width/1.69)
	box(p+axis*width*.5+Vector3.UP*1.76,axis*width+deep*.022+Vector3.UP*3.52,"87bcc7","glass",true)
	for i in n+1:
		box(p+axis*i*width/n+Vector3.UP*1.76,Vector3(.107,3.52,.107),DARK,"metal")
	for y:float in [.06,2.72,3.49]:
		box(p+axis*width*.5+Vector3.UP*y,axis*width+deep*.143+Vector3.UP*.081,DARK,"metal")

func pendant(p:Vector3,ceiling:float) -> void:
	rod(p,p+Vector3.UP*(ceiling-p.y),.012,.012,BLACK,5)
	pot(p,.22,.27,.089,GOLD,10,"metal")
	pot(p-Vector3.UP*.053,.052,.198,.224,PALE,10,"light")

func lounge() -> void:
	block(-10.62,.002,-.18,6.78,.015,4.65,"b95b3b","tapete",false)
	for s:int in [-1,1]:
		box(Vector3(-10.62,.021,-.18+2.251*s),Vector3(6.68,.004,.067),"e4b16d","linho")
		box(Vector3(-10.62+3.31*s,.021,-.18),Vector3(.067,.004,4.58),"e4b16d","linho")
	for s:int in [-1,1]:
		var p:=Vector3(-10.58,0,s*1.75-.21)
		box(p+Vector3.UP*.226,Vector3(4.57,.34,.98),WOOD,"madeira",true)
		box(p+Vector3(0,.63,s*.425),Vector3(4.58,.51,.255),"ad512c","couro",true)
		for i in 4:
			var u:=p+Vector3(i*.994-1.491,.447,0)
			box(u,Vector3(.971,.195,.813),"d47640","couro")
			box(u+Vector3(0,.24,s*.25),Vector3(.958,.426,.276),"d87540","couro")
		for i:int in [-1,1]:
			box(p+Vector3(i*2.13,.534,0),Vector3(.31,.33,.978),"b05937","couro")
			box(p+Vector3(i*1.61,.736,-s*.017),Vector3(.51,.409,.19),"ffdb96" if i==1 else "315054","linho",false,i*s*.46)
	pot(Vector3(-10.66,.022,-.26),.31,.44,.28,DARK,10)
	pot(Vector3(-10.66,.332,-.26),.073,.843,.843,"fdd9af",12,"pedra")
	solid(Vector3(-10.66,.2,-.26),Vector3(1.45,.41,1.45))
	box(Vector3(-10.39,.431,-.36),Vector3(.49,.048,.35),"3c6266","",false,.31)
	pot(Vector3(-11,.405,-.23),.17,.098,.14,"b85127",10)
	fern(Vector3(-11,.575,-.23),.25)
	for x:float in [-13.94,-7.32]:
		pot(Vector3(x,0,3.55),.05,.26,.26,DARK)
		pot(Vector3(x,.05,3.55),1.47,.028,.03,GOLD)
		pot(Vector3(x,1.32,3.55),.43,.33,.24,PALE,10,"light")
		lamp(Vector3(x,1.4,3.55),"ffb662",1.84,4.2)
	for x:float in [-12,-10,-8]: pendant(Vector3(x,2.55,-7.37),3.53)
	lamp(Vector3(-10,2.13,-7.37),"ffae68",3.6,6.3)
	block(-10.33,.66,-7.3,5.5,.126,1.43,WOOD,"madeira")
	for x:float in [-12.5,-8.16]: block(x,0,-7.3,.17,.68,1.16,DARK,"metal")
	for i in 5:
		for s:int in [-1,1]:
			var x:float=-12.33+i
			var z:float=-7.3+s*1.16
			block(x,.39,z,.58,.128,.55,"687551","linho",true)
			block(x,.44,z+.25*s,.55,.489,.083,"916340","madeira",false)
			for a:int in [-1,1]:
				for b:int in [-1,1]:
					block(x+a*.23,0,z+b*.218,.052,.42,.052,DARK,"",false)
			if not art.place("clean_plate",Vector3(x,.786,-7.3+s*.455),.334,float(i)):
				pot(Vector3(x,.795,-7.3+s*.455),.022,.129,.163,"fff9ed",12)
			art.place("fork",Vector3(x+.22*s,.789,-7.3+s*.455),.227,PI if s<0 else 0.)
			art.place("spoon",Vector3(x-.22*s,.789,-7.3+s*.455),.21,PI if s<0 else 0.)
			pot(Vector3(x+.28,.79,-7.3+s*.272),.18,.041,.06,"99c7db",8,"glass")
	for i in 14:
		var z:float=-9.65+i*1.03
		if i in [6,7,11]: continue
		box(Vector3(-15.26,1.78,z),Vector3(.64,3.56,.107),WOOD,"madeira",false,-.25)
	for i in 6:
		fern(Vector3(-16,0,-9+i*2.4),.88)
	var beam:=SpotLight3D.new()
	add_child(beam)
	beam.position=Vector3(-19,4.41,-7.85)
	beam.light_color=Color("ffb358")
	beam.light_energy=5.8
	beam.light_volumetric_fog_energy=4.2
	beam.shadow_enabled=true
	beam.spot_range=14.5
	beam.spot_attenuation=.44
	beam.spot_angle=18.
	beam.look_at(Vector3(-8,-.61,1.63))
	beam.name="Poente"
	for point:Vector3 in [Vector3(-12.6,1.69,-2.28),Vector3(-13.4,1.55,1.92),Vector3(-12.35,5.63,-3.53)]:
		var dust:=GPUParticles3D.new()
		var grain:=ParticleProcessMaterial.new()
		grain.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		grain.emission_box_extents=Vector3(1.22,1.24,1.79)
		grain.gravity=Vector3(.001,-.006,.001)
		grain.direction=Vector3(1,0,0)
		grain.spread=180.
		grain.initial_velocity_min=.014
		grain.initial_velocity_max=.04
		grain.scale_min=.26
		grain.scale_max=1.
		dust.amount=94
		dust.lifetime=5.
		dust.preprocess=3.
		dust.process_material=grain
		var speck:=QuadMesh.new()
		speck.size=Vector2(.009,.009)
		var silk:=StandardMaterial3D.new()
		silk.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		silk.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		silk.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		silk.albedo_color=Color(1.,.85,.52,.48)
		speck.material=silk
		dust.draw_pass_1=speck
		add_child(dust)
		dust.position=point
		dust.visibility_aabb=AABB(Vector3(-2,-2,-2),Vector3(4,4,4))
	var fog:=FogVolume.new()
	add_child(fog)
	fog.position=Vector3(-11,1.72,-2.5)
	fog.size=Vector3(8,3.4,14.85)
	var fm:=FogMaterial.new()
	fm.density=.047
	fm.height_falloff=.04
	fm.albedo=Color("ffe5bc")
	fog.material=fm
	volumes.append(fog)
