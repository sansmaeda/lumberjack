extends DirectionalLight3D
@export var time: float
func _physics_process(delta):
	rotation.x += delta*PI*2/time
