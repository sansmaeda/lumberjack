extends CharacterBody3D
var speed: float = 3
var jump_height: float = 1.2
var max_grab_force: float = 400
var max_grab_torque: float = 75
var grabbing: bool = false:
	set(value):
		if value == false:
			grabbing_object.can_sleep = true
			grabbing_object = null
			grabbing_point.queue_free()
			grabbing_point = null
			pid_x.free()
			pid_y.free()
			pid_z.free()
			pid_x = PID.new(kp, ki, kd)
			pid_y = PID.new(kp, ki, kd)
			pid_z = PID.new(kp, ki, kd)
			$Camera3D/GrabCursor.rotation = Vector3(0,0,0)
		$Camera3D/GrabCursor.visible = value
		grabbing = value
var grab_range: float = 2.5
var drop_range: float = 0.5
var grabbing_object: RigidBody3D
var grabbing_point: Node3D
var kp = 100
var ki = 20
var kd = 30
var rkp = 100
var rkd = 10
var pid_x: PID = PID.new(kp, ki, kd)
var pid_y: PID = PID.new(kp, ki, kd)
var pid_z: PID = PID.new(kp, ki, kd)

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta):
	var input: Vector3 = Vector3(
		Input.get_axis("left","right"),
		0,
		Input.get_axis("forward","backward")
	)
	if(Vector2(input.x, input.y).length() > 1):
		var y = input.y
		input.y = 0
		input = input.normalized()
		input.y = y
	velocity.x = input.rotated(Vector3.UP, rotation.y).x * speed
	velocity.z = input.rotated(Vector3.UP, rotation.y).z * speed
	velocity += get_gravity() * delta
	move_and_slide()

func _physics_process(delta):
	if(grabbing):
		#Position
		var measured = grabbing_point.global_position
		var desired = $Camera3D/GrabCursor.global_position
		var output = Vector3(
			pid_x.update(measured.x, desired.x, delta),
			pid_y.update(measured.y, desired.y, delta),
			pid_z.update(measured.z, desired.z, delta)
		)
		if output.length() > max_grab_force:
			output = output.normalized() * max_grab_force
		grabbing_object.apply_central_force(output)
		#Rotation
		measured = grabbing_point.global_basis.get_rotation_quaternion()
		desired = $Camera3D/GrabCursor.global_basis.get_rotation_quaternion()
		var error: Quaternion = desired * measured.inverse()
		if error.w < 0:
			error = -error
		var axis: Vector3 = error.get_axis()
		var angle: float = error.get_angle()
		var angular_error: Vector3 = axis * angle
		var torque = Vector3.ZERO
		torque += angular_error * rkp
		torque -= grabbing_object.angular_velocity * rkd
		if torque.length() > max_grab_torque:
			print(torque.length())
			torque = torque.normalized() * max_grab_torque
		grabbing_object.apply_torque(torque)
		if grabbing_point.global_position.distance_to($Camera3D/GrabCursor.global_position) - \
			$Camera3D/GrabCursor.position.z > grab_range + drop_range:
				grabbing = false

func _unhandled_input(event):
	if event.is_action_pressed("jump") && is_on_floor():
		velocity.y = sqrt(2 * get_gravity().length() * jump_height)
	elif event.is_action_pressed("temp_cut"):
		var forward = -$Camera3D.global_basis.z.normalized()
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create($Camera3D.global_position, $Camera3D.global_position + forward * grab_range)
		var result = space_state.intersect_ray(query)
		if result and result["collider"] is Branch:
			var branch_bottom = result["collider"].global_position - result["collider"].global_basis.y * result["collider"].length/2
			var branch_top = result["collider"].global_position + result["collider"].global_basis.y * result["collider"].length/2
			var c = result["position"]
			var branch_vector = branch_top - branch_bottom
			var point = c - branch_bottom
			var t = point.dot(branch_vector) / branch_vector.length_squared()
			result["collider"].damage(t, 1)
	elif event is InputEventMouseMotion:
		if Input.is_action_pressed("rotate") and grabbing:
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.x, -event.relative.y / 1000)
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.y, -event.relative.x / 1000)
		else:
			$Camera3D.rotation.x -= event.relative.y / 1000
			rotation.y -= event.relative.x / 1000
			$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -PI/2, PI/2)
	elif event.is_action_pressed("interact"):
		var forward = -$Camera3D.global_basis.z.normalized()
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create($Camera3D.global_position, $Camera3D.global_position + forward * grab_range)
		var result = space_state.intersect_ray(query)
		if result and result["collider"] is RigidBody3D:
			grabbing_object = result["collider"]
			grabbing_point = Node3D.new()
			grabbing_object.add_child(grabbing_point)
			grabbing_point.global_position = result["position"]
			grabbing_point.global_rotation = $Camera3D.global_rotation
			$Camera3D/GrabCursor.global_position = result["position"]
			grabbing_object.can_sleep = false
			grabbing = true
	elif event.is_action_released("interact"):
		if grabbing:
			grabbing = false
	elif event.is_action("away"):
		$Camera3D/GrabCursor.position.z -= 0.1
		$Camera3D/GrabCursor.position.z = clamp($Camera3D/GrabCursor.position.z, -grab_range, -1)
	elif event.is_action("near"):
		$Camera3D/GrabCursor.position.z += 0.1
		$Camera3D/GrabCursor.position.z = clamp($Camera3D/GrabCursor.position.z, -grab_range, -1)
