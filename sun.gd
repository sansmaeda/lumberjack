extends DirectionalLight3D


@export var cycle_time: float


func _process(delta):
	rotation.x += delta*PI*2/cycle_time
