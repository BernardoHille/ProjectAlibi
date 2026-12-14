extends SceneTree
## Graphical throughput. Excludes initial shader compilation and pose changes.
var g:Node
func _initialize() -> void: run.call_deferred()
func run() -> void:
	g=load("res://main.tscn").instantiate()
	g.testing=true
	root.add_child(g)
	var preset:=2 if OS.get_cmdline_user_args().is_empty() else int(OS.get_cmdline_user_args()[0])
	g.sun.preset(preset)
	g.mode="photo"
	print("Hardware ",RenderingServer.get_video_adapter_name()," ",root.size," preset ",preset)
	var poses:Dictionary={"estrada":[Vector3(2.5,0,28.6),.19],"hall":[Vector3(.62,0,3.47),-.19],"sala":[Vector3(-9.1,0,-3.54),2.28],"piscina":[Vector3(7,0,-11.1),-1.26],"escritorio":[Vector3(-9.14,3.8,.04),.55],"adega":[Vector3(-9.1,-3.8,-6.19),2.6]}
	for id:String in poses:
		var a:Array=poses[id]
		g.hero.position=a[0]
		g.hero.yaw=a[1]
		g.hero.rotation.y=a[1]
		g.hero.pitch=-.122
		await physics_frame
		g.hero.camera_tick(.1,true)
		for i in 28: await RenderingServer.frame_post_draw
		var ms:Array[float]=[]
		var begin:=Time.get_ticks_usec()
		var last:=begin
		for i in 90:
			await RenderingServer.frame_post_draw
			var now:=Time.get_ticks_usec()
			ms.append((now-last)/1000.)
			last=now
		ms.sort()
		print("%s %.1f fps p50 %.1f p95 %.1f max %.1f draws %d tris %d"%[id,90000000./(last-begin),ms[45],ms[85],ms[89],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	quit()
