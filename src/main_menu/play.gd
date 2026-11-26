extends Button
@export var game_scene: PackedScene


func _ready():
	grab_focus()


func _pressed():
	get_tree().change_scene_to_packed(game_scene)
