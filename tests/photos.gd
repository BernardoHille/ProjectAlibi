extends RefCounted
func run(g:Node,exit_game:bool=true,single:String="") -> void:
	if not g.session.game: g.session.start(g)
	var poses:Dictionary={
		"menu":[Vector3(2.5,0,28.6),.19,-.13],
		"opcoes":[Vector3(2.5,0,28.6),.19,-.13],
		"estrada":[Vector3(2.5,0,28.6),.19,-.13],
		"guarita":[Vector3(-1.14,0,21.65),.54,-.115],
		"van":[Vector3(-11.1,0,24.84),.58,-.14],
		"sala":[Vector3(-10.56,0,-3.53),2.37,-.105],
		"hall":[Vector3(.62,0,3.47),-.19,-.056],
		"adega":[Vector3(-10.9,-3.8,-5.04),2.72,-.133],
		"escritorio":[Vector3(-9.14,3.8,.04),.55,-.172],
		"servico":[Vector3(11.34,0,1.84),.73,-.16],
		"piscina":[Vector3(6.41,0,-11.33),-1.15,-.11],
		"varanda":[Vector3(-4.7,0,-13.63),1.31,-.081],
		"carro":[Vector3(1.6,0,29.05),-2.05,-.18],
		"rosto":[Vector3(-10.,0,23.53),.47,-.06],
	}
	poses["agente"]=[Vector3(2.5,0,28.6),.19,-.13]
	poses["casaco"]=[Vector3(-10.56,0,-3.53),2.37,-.105]
	poses["mesa"]=[Vector3(-10.27,0,-4.37),.45,-.231]
	poses["copa"]=[Vector3(11.44,0,1.77),-1.09,-.135]
	poses["garagem"]=[Vector3(19.3,0,7.65),-.08,-.19]
	poses["suite"]=[Vector3(8.95,3.8,-2.01),-2.38,-.17]
	poses["ferraz"]=[Vector3(-8.49,0,-3.19),.71,-.13]
	poses["cozinha"]=[Vector3(8.13,0,.39),-.81,-.179]
	poses["deposito"]=[Vector3(-10.59,-3.8,.27),2.83,-.16]
	poses["recorte"]=[Vector3(-12.41,3.8,2.69),3.06,.016]
	poses["instituto"]=poses["recorte"]
	poses["encomenda"]=[Vector3(2.5,0,28.6),.19,-.13]
	poses["cru"]=poses["sala"]
	poses["casaco_cru"]=poses["casaco"]
	poses["fala"]=[Vector3(-.94,0,22.44),.56,-.139]
	poses["dialogo"]=[Vector3(-1.2,0,21.33),.27,-.136]
	for id:String in poses:
		if single!="" and id!=single: continue
		if g.mode=="dialogue": g.close_chat()
		g.mode="photo"
		g.hero.dress("entrega" if id in ["encomenda","dialogo"] else "civil")
		g.hero.carrying=id in ["encomenda","dialogo"]
		var raw:=id in ["cru","casaco_cru"]
		g.sun.preset(2)
		g.sun.environment.adjustment_enabled=not raw
		g.sun.environment.glow_enabled=not raw
		if raw:
			g.sun.environment.ssao_enabled=false
			g.sun.environment.ssil_enabled=false
			g.sun.environment.ssr_enabled=false
			g.get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED
		g.ui.queue_redraw()
		var a:Array=poses[id]
		g.hero.position=a[0]
		g.hero.yaw=a[1]
		g.hero.rotation.y=a[1]
		g.hero.pitch=a[2]
		g.hero.animate(.1,0.)
		await g.get_tree().physics_frame
		g.hero.camera_tick(.1,true)
		for npc in g.actors.values(): npc.adjust_distance(g)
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
		if id=="agente":
			g.camera.position=Vector3(2.31,1.564,27.58)
			g.camera.look_at(Vector3(2.5,1.431,28.6))
			g.camera.fov=43.
		if id in ["casaco","casaco_cru"]:
			g.camera.position=g.hero.position+Vector3.UP*1.55+g.hero.basis.z*1.29+g.hero.basis.x*.11
			g.camera.look_at(g.hero.position+Vector3.UP*1.326)
			g.camera.fov=48.
		if id=="recorte":
			g.reading="retrato"
			g.switch("inspect")
		if id=="instituto":
			g.camera.position=Vector3(-11.74,5.61,2.48)
			g.camera.look_at(Vector3(-12.65,5.49,4.74))
			g.camera.fov=47.
		if id=="encomenda":
			g.camera.position=g.hero.position+Vector3(1.34,1.353,-1.11)
			g.camera.look_at(g.hero.position+Vector3(0,1.193,-.21))
			g.camera.fov=51.
		if id=="ferraz":
			var alvo:Node3D=g.actors.augusto
			g.camera.position=alvo.position+Vector3.UP*1.6-alvo.basis.z*1.57+alvo.basis.x*.25
			g.camera.look_at(alvo.position+Vector3.UP*1.489)
			alvo.rig.show()
			g.camera.fov=46.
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
		im.save_jpg("res://builds/"+id+"_hd.jpg",.94)
		im.resize(768,432,Image.INTERPOLATE_LANCZOS)
		im.save_jpg("res://builds/"+id+".jpg",.92)
		print("PHOTO ",id," FPS ",Engine.get_frames_per_second()," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if exit_game: g.get_tree().quit()
