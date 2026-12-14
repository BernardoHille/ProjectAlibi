extends SceneTree
func _initialize() -> void:
	var f:=FileAccess.open("res://builds/Alibi/LICENCAS.txt",FileAccess.WRITE)
	f.store_line("GODOT ENGINE\n"+Engine.get_license_text())
	for component in Engine.get_copyright_info():
		f.store_line(component.name)
		for part in component.parts:
			f.store_line("\n".join(part.copyright)+"\n"+part.license)
	var licenses:=Engine.get_license_info()
	for key in licenses: f.store_line("\n"+key+"\n"+licenses[key])
	f.close()
	quit()
