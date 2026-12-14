extends "interiors.gd"
var water:ShaderMaterial
var pool_lights:Array[OmniLight3D]=[]
var status_light:Node3D

func garden() -> void:
	block(-4.55,-.025,-14,26,.027,7.95,"c49772","madeira",false)
	block(16.28,-.025,-14,14.89,.027,7.95,"d6bf99","pedra",false)
	block(8.61,-.025,-14,.43,.027,7.95,"f1cfac","pedra",false)
	for s:int in [-1,1]:
		block(12.5,.002,-14.1+s*2.49,11.88,.061,.37,"fff2d1","pedra",false)
		block(12.5+s*5.76,.002,-14.1,.36,.061,4.62,"fff2d1","pedra",false)
	solid(Vector3(12.5,.33,-14.1),Vector3(11.14,.73,4.56))
	var sheet:=MeshInstance3D.new()
	sheet.mesh=PlaneMesh.new()
	sheet.mesh.size=Vector2(11.25,4.71)
	water=ShaderMaterial.new()
	water.shader=preload("res://shaders/water.gdshader")
	sheet.material_override=water
	add_child(sheet)
	sheet.position=Vector3(12.5,.022,-14.1)
	for i in 3:
		var x:float=8.64+i*3.8
		for s:int in [-1,1]:
			pool_lights.append(lamp(Vector3(x,.22,-14.1+s*1.94),"49dbe3",.93,3.71))
	for i in 2:
		var z:float=-13.44-i*.552
		rod(Vector3(18.74,0,z),Vector3(18.74,.69,z),.034,.034,"dfd8c4",7,"metal")
		rod(Vector3(18.74,.69,z),Vector3(17.86,.69,z),.034,.034,"dfd8c4",7,"metal")
		rod(Vector3(17.86,.69,z),Vector3(17.86,0,z),.034,.034,"dfd8c4",7,"metal")
	for x:float in [4.22,5.77,20.46,21.95]:
		block(x,.26,-15.32,.93,.153,2.34,"934a32","madeira")
		for s:int in [-1,1]:
			for dz:int in [-1,1]:
				block(x+s*.41,0,-15.32+dz*.98,.074,.318,.078,DARK,"metal",false)
		for i in 9:
			block(x,.418,-16.37+i*.168,.89,.084,.158,"fbd7a6","linho",false)
		for i in 6:
			block(x,.473+i*.096,-14.95+i*.135,.89,.123,.143,"fbdfae","linho",false)
		block(x,.509,-15.95,.86,.05,.54,"3c847f","linho",false)
	pot(Vector3(4.98,0,-16.16),2.51,.039,.039,WOOD)
	pot(Vector3(4.98,2.39,-16.16),.49,1.86,.13,"bc572e",10,"linho")
	pot(Vector3(4.98,2.28,-16.16),.12,1.86,1.86,"e6af58",10,"linho")
	lamp(Vector3(5.11,1.84,-15.73),"ffb76d",1.65,4.9)
	lamp(Vector3(4.86,2.56,-10.96),"9bc6ee",.93,5.83).light_specular=.24
	# Poolside service cabinet.
	block(17.27,0,-8.26,1.31,1.44,.51,"354b50","metal")
	sign_at(Vector3(17.27,1.16,-8.002),"PISCINA",.00254)
	sign_at(Vector3(17.27,.93,-8.002),"L U Z   /   0 2",.00174)
	status_light=preload("fabric.gd").new()
	add_child(status_light)
	status_light.box(Vector3(17.27,.68,-7.97),Vector3(.12,.068,.04),"ffffff","light")
	status_light.finish()
	item("painel",Vector3(17.27,1.14,-7.93),"Ver iluminação")
	for i in 4:
		for s:int in [-1,1]:
			var z:float=-7.+i*4.09
			fern(Vector3(15.81*s,0,z),.85)
	for i in 10:
		var p:=Vector3(-16+i*4.13,0,-17.36)
		fern(p,.76)
		if i%2==0: lamp(p+Vector3.UP*.43,"ff8b48",.94,3.16)
	# Churrasqueira with clay-brick surround and open flue.
	block(-12.65,0,-16.36,4.2,1.,1.62,"b96442","muro")
	block(-12.65,1.,-16.36,4.29,.08,1.72,"575353","pedra",false)
	block(-13.36,1.08,-17.01,2.52,1.37,.29,"793b2a","muro",false)
	for s:int in [-1,1]: block(-13.36+s*1.23,1.08,-16.33,.23,1.38,1.67,"a75533","muro",false)
	for i in 6: block(-13.36,2.46+i*.132,-16.33,2.75-i*.293,.137,1.74-i*.12,"b76743","muro",false)
	block(-13.36,3.25,-16.33,1.16,1.83,1.01,"a65b44","muro",false)
	block(-13.36,5.09,-16.33,1.48,.145,1.24,"514341","cimento",false)
	for i in 12:
		rod(Vector3(-14.38,1.41,-16.76+i*.091),Vector3(-12.32,1.41,-16.76+i*.091),.015,.015,"8a7865",5,"metal")
		pot(Vector3(-14.24+rng.randf()*1.86,1.08,-16.76+rng.randf()*.88),.111,.14,.09,"e3813a",6,"light" if i%4==0 else "pista")
	lamp(Vector3(-13.41,1.33,-15.66),"ff5924",2.,4.15)
	block(-10.26,0,-12.68,5.9,1.,.93,"723e2c","madeira")
	block(-10.26,1.,-12.68,6.06,.106,1.14,"625958","pedra",false)
	for i in 8:
		var p:=Vector3(-12.76+i*.68,1.107,-12.57+rng.randf_range(-.25,.21))
		pot(p,.218,.05,.051,"254a30",9)
		pot(p+Vector3.UP*.21,.097,.05,.024,"224637",9)
		pot(p+Vector3.UP*.07,.084,.052,.052,"edc05b" if i%2 else "c44735")
	for i in 4:
		var p:=Vector3(-11.79+i*1.23,0,-11.61)
		pot(p,.083,.28,.26,DARK,8)
		pot(p+Vector3.UP*.08,.62,.044,.044,DARK)
		pot(p+Vector3.UP*.7,.129,.31,.3,"d07742",10,"linho")
		solid(p+Vector3.UP*.41,Vector3(.6,.82,.6))
	for x:float in [-15.51,-6.1]:
		block(x,0,-16.63,.27,3.51,.27,WOOD,"madeira")
		block(x,3.36,-13.55,.31,.21,7.39,"844530","madeira",false)
	for i in 15: block(-10.8,3.56,-10.33-i*.47,9.85,.16,.183,"9b5f3c","madeira",false)
	for i in 3:
		var p:=Vector3(-13.19+i*2.32,2.48,-12.69)
		rod(p,p+Vector3.UP*1.23,.012,.012,DARK,5)
		pot(p,.28,.25,.072,"bf803f",9)
		pot(p-Vector3.UP*.074,.07,.19,.19,PALE,9,"light")
		lamp(p-Vector3.UP*.22,"ffad57",2.4,4.41)
	item("jornal",Vector3(-8.1,1.26,-12.16),"Ler jornal")
	box(Vector3(-8.13,1.135,-12.296),Vector3(.54,.026,.319),"f7e0b6","",false,.1)
	sign_at(Vector3(-8.13,1.15,-12.29),"A VOZ DA SERRA",.0011,0,DARK).rotation.x=-PI/2
	garage()

func garage() -> void:
	block(20.13,-.025,4.41,7.29,.03,9.27,"978b80","cimento",false)
	block(20.13,0,-.14,7.41,3.16,.29,"856048","muro")
	block(20.13,3.15,4.38,7.78,.27,9.58,"d3b895")
	for x:float in [16.72,23.46]:
		block(x,0,8.46,.28,3.16,.28,DARK,"metal")
		block(x,0,.97,.28,3.16,.28,DARK,"metal")
	for i in 3:
		block(19.9,3.07,1.48+i*2.94,3.,.062,.094,PALE,"light",false)
		lamp(Vector3(19.9,2.84,1.5+i*2.94),"93bacc",2.09,5.)
	car(Vector3(20.1,0,3.63),false,"183932")
	for i in 3:
		block(21.62,.01,6.11+i*.81,1.42,1.09,.721,"95653e","madeira")
		block(21.62,.53,6.11+i*.81,1.44,.081,.736,"373a39","",false)
	block(18.05,0,1.13,2.35,.93,.91,"645247","madeira")
	box(Vector3(18.05,.953,1.16),Vector3(.54,.031,.48),"e8dab3")
	sign_at(Vector3(18.05,.971,1.16),"PARTIDAS",.00178,0,DARK).rotation.x=-PI/2
	item("agenda",Vector3(18.1,1.15,1.51),"Conferir agenda de Lucas")
	sign_at(Vector3(19.81,2.32,.037),"F E R R A Z     /     GARAGEM",.0041)
	for i in 7: fern(Vector3(23.2,0,-1.6-i*1.35),1.1)
