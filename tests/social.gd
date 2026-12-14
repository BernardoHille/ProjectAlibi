extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var suite:=preload("res://tests/check_social.gd").new()
	root.add_child(suite)
	var result:Array=await suite.run()
	quit(1 if result[1] else 0)
