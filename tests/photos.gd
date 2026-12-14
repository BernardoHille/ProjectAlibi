extends RefCounted
func run(g:Node) -> void:
	g.session.start(g)
	var poses:Dictionary={
		"menu":[Vector3(2.5,0,28.6),.19,-.13],
		"opcoes":[Vector3(2.5,0,28.6),.19,-.13],
		"estrada":[Vector3(2.5,0,28.6),.19,-.13],
		"guarita":[Vector3(-1.14,0,21.65),.54,-.115],
		"van":[Vector3(-10.7,0,25.12),.22,-.14],
		"sala":[Vector3(-9.11,0,-3.54),2.28,-.11],
		"hall":[Vector3(.62,0,3.47),-.19,-.056],
		"adega":[Vector3(-9.1,-3.8,-6.19),2.6,-.126],
		"escritorio":[Vector3(-9.14,3.8,.04),.55,-.172],
		"servico":[Vector3(11.49,0,4.1),.76,-.14],
		"piscina":[Vector3(6.41,0,-11.33),-1.15,-.11],
		"varanda":[Vector3(-4.7,0,-13.63),1.31,-.081],
		"rosto":[Vector3(-10.,0,23.53),.47,-.06],
	}
	poses["fala"]=[Vector3(-.94,0,22.44),.56,-.139]
	poses["dialogo"]=[Vector3(-1.2,0,21.33),.27,-.136]
	for id:String in poses:
		g.mode="photo"
		var a:Array=poses[id]
		g.hero.position=a[0]
		g.hero.yaw=a[1]
		g.hero.rotation.y=a[1]
		g.hero.pitch=a[2]
		g.hero.animate(.1,0.)
		await g.get_tree().physics_frame
		g.hero.camera_tick(.1,true)
		if id=="menu" or id=="opcoes":
			g.camera.position=Vector3(-3.63,1.82,15.7)
			g.camera.look_at(Vector3(-5.4,3.03,4.82))
			g.camera.fov=47.
			g.session.open("menu" if id=="menu" else "settings")
		else: g.camera.fov=60.
		if id in ["piscina","varanda"]: g.sun.apply(.91)
		else: g.sun.apply(0.)
		if id=="rosto":
			g.camera.position=Vector3(-9.84,1.59,23.39)
			g.camera.look_at(Vector3(-10.41,1.48,22.39))
		if id=="fala":
			g.mode="play"
			g.ambient(.1)
		if id=="dialogo":
			g.state.set_once("pedido")
			g.state.apply("favor")
			g.state.apply("kit")
			g.hero.dress("entrega")
			g.hero.carrying=true
			g.converse("beto")
		for i in (60 if id=="dialogo" else 12): await RenderingServer.frame_post_draw
		var im:Image=g.get_viewport().get_texture().get_image()
		im.save_png("res://builds/"+id+".png")
		im.resize(768,432,Image.INTERPOLATE_LANCZOS)
		im.save_jpg("res://builds/"+id+".jpg",.92)
		print("PHOTO ",id," FPS ",Engine.get_frames_per_second()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	g.get_tree().quit()
