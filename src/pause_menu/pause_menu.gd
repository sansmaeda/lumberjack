extends CanvasLayer
var paused: bool = false
@export var default_focus: Control

func _input(event):
	if event.is_action_pressed("pause"):
		paused = !paused
		get_tree().paused = paused
		visible = paused
		match paused:
			true: 
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				if get_viewport().gui_get_focus_owner() == null:
					default_focus.grab_focus()
			false:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				get_viewport().gui_release_focus()
	
