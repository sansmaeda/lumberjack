extends Button

@export var menu: PackedScene


func _pressed():
	get_tree().change_scene_to_packed(menu)
