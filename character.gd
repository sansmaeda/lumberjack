extends CharacterBody3D
var speed = 3
var jump_height = 1

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta):
	var input: Vector3 = Vector3(
		Input.get_axis("left","right"),
		0,
		Input.get_axis("forward","backward")
	)
	velocity.x = input.rotated(Vector3.UP, rotation.y).x
	velocity.z = input.rotated(Vector3.UP, rotation.y).z
	velocity += get_gravity() * delta
	print(velocity)	
	move_and_slide()
	
func _input(event):
	if event.is_action_pressed("jump"):
		velocity.y = sqrt(2 * get_gravity().length() * jump_height)
	if event is InputEventMouseMotion:
		$Camera3D.rotation.x -= event.relative.y / 1000
		rotation.y -= event.relative.x / 1000
