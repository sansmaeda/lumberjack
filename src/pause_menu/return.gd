extends Button

@export_file("*.tscn") var menu: String


func _pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file(menu)
