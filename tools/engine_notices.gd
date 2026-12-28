extends SceneTree
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://licenses"))
	var license := FileAccess.open("res://licenses/GODOT_LICENSE.txt",FileAccess.WRITE)
	license.store_string(Engine.get_license_text())
	license.close()
	var notices := FileAccess.open("res://licenses/GODOT_THIRD_PARTY.txt",FileAccess.WRITE)
	notices.store_string(JSON.stringify({"licenses":Engine.get_license_info(),"copyright":Engine.get_copyright_info()},"  "))
	notices.close()
	quit()
