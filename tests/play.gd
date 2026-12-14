extends SceneTree
func _initialize() -> void:
	var runner:=preload("traverse.gd").new()
	root.add_child(runner)
	var args:=OS.get_cmdline_user_args()
	runner.start("pizza" if args.is_empty() else args[0],"full" in args,1,true)
