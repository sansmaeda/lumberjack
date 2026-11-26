extends Button
@export_file("*.tscn") var game_scene: String


func _ready():
	grab_focus()


func _pressed():
	get_tree().change_scene_to_file(game_scene)
