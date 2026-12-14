extends RefCounted
## Staging in metres. Anchor props to finished surfaces and keep corridors clear.
var home:Node3D
var art:Node3D

func dress(h:Node3D) -> void:
	home=h
	art=h.art
	road()
	terrace()
	supper()
	service()
	upstairs()
	reserve()
	garage()

func p(id:String,x:float,y:float,z:float,size:float,yaw:float=0.) -> Node3D:
	return art.place(id,Vector3(x,y,z),size,yaw)

func road() -> void:
	for x:float in [-22.,-7.,12.,28.]:
		p("manhole_cover",x,-.02,29.08,.61,x)
	for side:int in [-1,1]:
		for i in 11:
			p("guard_rail",side*(14.+i*2.62),-.28,32.29,2.645,PI)
	for i in 3:
		p("traffic_cone_square_rubber",24.54+i*.9,-.01,21.6+i*.17,.66,i*.21)
	if art.has("busstop_clean_bench"):
		p("busstop_clean_bench",-26.22,-.03,31.8,-2.7,PI/2)
		home.solid(Vector3(-26.22,1.02,32.26),Vector3(3.51,2.09,.78))
		home.sign_at(Vector3(-26.2,2.33,30.67),"SERRA DAS ANTAS      •      312",.0022,PI)
	p("metaltrashcan_closed",-23.91,-.024,31.91,-.81)
	if not p("sov_radio",-4.95,.92,19.05,.414,.12): home.transistor(Vector3(-4.95,.92,19.05),.12)
	p("trip_cup",-4.45,.92,19.16,.132)
	p("papers_log_1_stack",-3.61,.92,19.04,.37,.2)
	p("farm_phone",-2.86,.92,19.01,.302,-.21)
	p("panel_misc",-2.159,1.21,18.404,.319)
	p("drink_can_soda_4",-10.97,-.01,21.996,-.124)
	p("panel_electrical_closed",7.58,.78,18.26,-.72)
	p("more_ar16",-8.13,.91,18.19,1.19)
	p("more_ar19",-19.18,.38,18.23,1.77)
	p("more_ar18",18.21,.89,18.21,1.245)
	p("more_ar16",9.06,1.16,18.187,.962)
	var rng:=RandomNumberGenerator.new()
	rng.seed=4177
	# Distinct planting palettes for the road, planted court and forest margin.
	for i in 125:
		var x:=rng.randf_range(-37.,37.)
		var z:=rng.randf_range(18.38,19.43)
		if i%2: z=rng.randf_range(31.96,33.21)
		if z<25 and (absf(x)<7.35 or (x<0 and x> -15.5) or absf(x-22.4)<2.7): continue
		if z>25 and (absf(x-6.)<3. or absf(x+26.22)<2.6): continue
		var f:=rng.randf_range(.33,1.14)
		var id:String=["bush_04","bush_05","more_ar2","more_ar8","more_ar9","bush_01","more_ar6"][i%7]
		p(id,x,-.075,z,f,float(i))
	for i in 54:
		var x:float=-52.+i*1.95
		var z:float=-22.1-rng.randf_range(0.,7.3) if i%2 else 36.2+rng.randf_range(.5,4.4)
		var size:=rng.randf_range(2.7,5.8)
		p("rock_handpainted_"+str(i%5+1),x,-.83,z,size,x*.42)
		p("bush_0"+str(i%5+1),x,-.37,z-1.93,size*.69,x*.47)
		if i%3!=0: p("home_tree_001",x,-.55,z+1.63,size*2.12,x)
		if i%4==0: p("sapling",x,-.08,z+2.35,size*1.24,x)
	for i in 15:
		var x:float=-23.28 if i%2==0 else 23.58
		var z:float=-16.7+i*2.13
		p("bush_0"+str(i%5+1),x,-.17,z,1.68,z)
		p("home_tree_001",x*1.21,-.28,z,6.74+i%3,z)
	for x:float in [-20.,-12.6,-8.4,8.04,14.34]:
		p("more_ar21",x,-.1,16.97,3.84)
		p("bush_05",x+.41,-.03,16.12,1.41,.61)
		p("home_plants_flowers_010",x-.71,-.08,15.94,1.31)
	for pos:Vector3 in [Vector3(-8.3,0,9.45),Vector3(7.05,0,12.46),Vector3(-15.9,0,-4.28),Vector3(-20.42,0,-12.8),Vector3(-16.01,0,2.93)]:
		art.place("bush_03",pos,1.49,pos.x)
		art.place("bush_05",pos+Vector3(-.83,-.07,.63),1.36,pos.z)
		art.place("more_ar3",pos+Vector3(.51,.02,.44),.78,pos.x)
		art.place("rock_handpainted_1",pos+Vector3(-1.01,-.18,-.3),1.47,pos.z)

func terrace() -> void:
	for i in 11:
		var x:float=-15.5+i*3.76
		p("bush_0"+str([5,1,4][i%3]),x,-.089,-17.46,1.24,x)
		if x> -8: p("home_plants_flowers_010",x+.62,-.12,-17.28,1.19,-x)
		p("home_tree_001",x,-.46,-20.8,5.34+i%3,x*.8)
		if i%2==0:p("sapling",x-.67,-.16,-19.27,-3.81,x)
	for i in 4:
		p("more_ar19",-9.+i*6.3,.01,-17.86,1.27)
	for i in 3:
		p("beer_bottle",-12.43+i*.49,1.106,-12.27,-.274)
	p("soda_bottle",-9.32,1.106,-12.28,.337,.31)
	p("dirty_plate",-10.38,1.106,-13.01,.29,.36)
	p("loft_sauce",-11.51,1.08,-16.38,.237)
	p("cuttingboard",-11.39,1.08,-15.997,.65,-.14)
	p("loft_onion",-11.46,1.111,-15.97,.109)
	p("loft_onion",-11.29,1.111,-16.02,.084)
	p("sov_radio",-11.087,1.08,-16.89,.459,-.364)
	p("drink_can_soda_2",5.19,.062,-11.777,.143)
	p("loft_magazine",5.78,.565,-15.98,.33,-.063)
	p("conditioner",15.39,2.26,-6.93,1.3)
	p("conditioner",15.39,2.26,-4.89,1.3)
	p("home_hose",15.14,.35,-6.25,-.76)
	p("panel_electrical_closed",16.914,.31,-7.954,-.361)

func supper() -> void:
	# The household eats in stages. Only two seats have been served.
	for x:float in [-11.6,-9.96,-8.51]:
		p("beer_bottle",x,.786,-7.38,-.278)
	p("farm_box_strawberries",-12.46,.786,-7.31,.31,.17)
	p("loft_pineapple",-10.83,.786,-7.32,.346,-.84)
	p("loft_orange",-10.975,.786,-7.23,.11)
	p("loft_apple",-10.978,.786,-7.38,.094)
	p("loft_banana",-10.567,.786,-7.335,.29,1.23)
	p("book_blue_04",-10.39,.455,-.36,.309,.19)
	p("loft_control",-10.49,.406,.174,.224,.59)
	p("farm_books",-10.994,.405,.238,.259,.61)
	p("loft_plants",-13.03,.01,4.27,-1.25)
	p("loft_plants",-6.98,.01,-8.96,-1.54)
	# Motor and rotor are separate components.
	for x:float in [-10.64,11.86]:
		var y:=3.53 if x<0. else 7.15
		var z:=.076 if x<0. else .48
		var motor:=p("farm_ceiling_fan",x,y-.48,z,-.48)
		if motor:
			var blades:=p("farm_ceiling_fan_blades",x,y-.441,z,2.26)
			if blades: art.moving.append(blades)

func service() -> void:
	p("microwave",14.33,.961,4.134,.67,-PI/2)
	p("dori_blender_xd",14.28,.961,2.72,-.467,-PI/2)
	p("toaster",14.32,.961,1.04,.369,-PI/2)
	p("toasted_toast",14.25,1.094,1.04,.137,-PI/2)
	p("sov_kittle",14.26,.961,.36,.33,-1.67)
	p("sov_jar_of_pickles",14.19,.961,-3.21,.228)
	p("sov_jar_of_tomato",14.49,.961,-3.11,.205)
	p("food_baking_flour",14.36,.961,-3.64,.278,-1.65)
	p("loft_rice",14.32,.961,-4.07,.308,-.48)
	p("pan",12.27,1.,-3.12,.73,1.72)
	p("bowl_01",13.06,1.,-3.24,.32)
	p("pizza_slice",9.953,1.,-3.608,.201,.33)
	p("loft_onion",12.87,1.,-2.801,.098)
	p("bowl_04",9.71,1.,-3.34,.341)
	p("loft_watermelon",9.58,1.,-2.864,.327)
	p("loft_mango",9.83,1.,-2.916,.153)
	p("loft_papaya",9.468,1.,-3.491,.197)
	p("sov_cup",8.86,1.025,2.77,.167,.81)
	p("loft_basket",14.46,.01,-6.776,-.75)
	p("loft_broom",14.57,.01,-8.857,-1.39,1.18)
	if art.has("home_washing_machine"):
		for x:float in [11.93,13.1]:
			p("home_washing_machine",x,0,-9.21,-1.26,-PI/2)
			home.solid(Vector3(x,.63,-9.21),Vector3(.907,1.26,.882))
		p("loft_soap_powder",12.06,1.262,-9.27,.267,.1)
		home.sign_at(Vector3(12.47,1.92,-9.95),"L A V A N D E R I A",.00291)
	home.block(8.42,0,-9.24,2.21,.867,.91,"8d6b53","madeira")
	home.item("radio",Vector3(9.035,1.06,-8.94),"Sintonizar o rádio")
	if art.has("sov_tv"):
		p("sov_tv",8.077,.867,-9.226,.87,.06)
		p("sov_radio",9.03,.867,-9.05,.43,-.17)
		p("drink_can_soda_4",8.763,.867,-8.969,.142)
		p("loft_control",8.371,.867,-8.928,.169,.28)
	else:
		home.transistor(Vector3(9.03,.867,-9.05),-.17)
		p("book_red_01",8.09,.87,-9.13,.332,.24)
		p("book_blue_04",8.087,.92,-9.144,.312,.139)

func upstairs() -> void:
	home.item("telefone",Vector3(-11.955,4.901,-2.991),"Telefonar para Lurdes")
	if not p("farm_phone",-11.955,4.761,-3.047,.322,2.648):
		var handset:=Vector3(-11.955,4.761,-3.047)
		home.box(handset+Vector3.UP*.031,Vector3(.274,.062,.228),"29272a")
		home.box(handset+Vector3(0,.071,-.068),Vector3(.301,.052,.068),"15151c","linho")
		for i in 12:
			home.box(handset+Vector3((i%3-1)*.042,.066,.017+floorf(i/3.)*.022),Vector3(.029,.008,.016),"ddc4a4")
		for s:int in [-1,1]:
			home.pot(handset+Vector3(.122*s,.052,-.068),.058,.051,.041,"181a21",8)
	p("papers_envolope_redacted",-11.54,4.783,-3.72,.397,-.31)
	p("floppy",-11.249,4.783,-3.258,.112,-.36)
	p("papers_log_1_stack",-9.81,4.913,-3.43,.427,.074)
	p("book_red_01",-10.19,4.761,-3.97,.303,-.017)
	p("book_brown_02",-10.872,4.783,-3.863,.286,.138)
	p("loft_plants",-14.29,3.8,-8.39,-1.731)
	p("dori_bag",11.19,4.618,-.326,.51,-.211)
	p("loft_magazine",12.15,4.618,-.048,.392,.285)
	p("dori_guitar",14.41,3.807,1.782,-1.116,1.63)
	p("clock",13.924,4.51,1.824,-.153,1.56)
	p("farm_desk_lamp",-14.051,4.65,4.138,-.615)
	p("book_blue_04",-13.438,4.65,4.148,.27,.06)

func reserve() -> void:
	p("papers_envolope_redacted",-2.836,-2.857,-8.719,.394,-.216)
	p("trip_cup",-3.264,-2.857,-8.571,.15)
	p("sov_radio",-1.143,-2.857,-9.027,.49,-.185)
	p("trip_backpack",-9.161,-3.21,2.456,.524,.782)
	p("trip_water",-9.956,-3.8,1.752,-.328)
	p("trip_cup",-10.153,-3.8,1.871,.198)
	p("trip_antiseptic",-10.501,-3.23,3.651,.164)
	p("bucket",-8.118,-3.8,4.413,-.395)
	p("bottles",-13.81,-2.74,2.74,.479,.674)
	p("box_02",-13.878,-1.88,1.551,.601)
	p("box_04",-13.77,-2.74,.31,.643,-.09)
	for i in 3:p("vent_cover",-6.937,-2.118,-3.03+i*1.27,.875)
	p("pipe_corner",-6.783,-1.17,-4.67,.483)
	p("pipe",-6.887,-3.8,-4.67,-2.64)
	p("panel_electrical_closed",-6.914,-3.12,-2.93,-.85,PI/2)

func garage() -> void:
	p("rolling_tool_chest",21.31,.005,.458,-1.124)
	home.solid(Vector3(21.31,.55,.458),Vector3(.858,1.11,.511))
	p("home_toolbox",18.802,.93,1.28,.55,1.47)
	p("papers_log_1_stack",17.445,.93,1.01,.396,.197)
	p("drink_can_soda_2",17.362,.93,1.425,.147,-.453)
	p("box_03",21.491,1.101,6.11,.643,-.038)
	p("box_01",21.987,1.101,7.035,.494,.117)
	if not p("dori_clothbag",21.49,1.101,7.714,.57,.68):
		home.box(Vector3(21.49,1.239,7.714),Vector3(.571,.276,.312),"495562","linho",false,.19)
		for s:int in [-1,1]: home.box(Vector3(21.49+.183*s,1.239,7.714-.035*s),Vector3(.047,.284,.317),"824725","madeira",false,.19)
		home.box(Vector3(21.49,1.398,7.714),Vector3(.192,.054,.041),"543722","linho",false,.19)
	home.item("croqui",Vector3(21.47,1.406,7.843),"Examinar a bolsa de Álvaro")
	home.sign_at(Vector3(21.61,.736,8.089),"A. PEREIRA     /     04",.00214)
	p("home_paint_pot",21.179,1.101,6.999,.36)
	p("home_mower",22.339,.011,1.25,1.19,PI/2)
	p("wood_pallet",16.89,.008,6.94,1.37)
	p("box_04",16.719,.137,6.801,.551)
	p("box_02",17.161,.137,7.328,.352,-.2)
	home.solid(Vector3(16.89,.309,6.94),Vector3(1.34,.612,1.34))
	for i in 2:
		var x:float=19.554+i*.659
		if p("metallockerstorage",x,0,.489,-1.71,-PI/2):
			home.solid(Vector3(x,.849,.489),Vector3(.616,1.698,.597))
	p("trashbag_1",23.363,-.03,-1.422,.57)
	p("metaltrashcan_closed",23.318,-.03,-2.257,.941)
