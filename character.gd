extends CharacterBody3D
## The player character.

const _CONTROLLER_SENS: float = 10
## Move speed.
@export var speed: float = 3
## Height at the apex of the jump.
@export var jump_height: float = 1.2
## Maximum force that the player can apply when grabbing.
@export var max_grab_force: float = 400
## Maximum torque that the player can apply when grabbing.
@export var max_grab_torque: float = 75
## Range that the player can initiate a grab from.
var grab_range: float = 2.5
## Tolerated distance that the player accepts before dropping an object.
var drop_range: float = 1
var kp = 100
var ki = 20
var kd = 30
var rkp = 100
var rkd = 10
var _grabbing: bool = false:
	set(value):
		if value == false:
			_grabbing_object.can_sleep = true
			_grabbing_object = null
			_grabbing_point.queue_free()
			_grabbing_point = null
			_pid_x.free()
			_pid_y.free()
			_pid_z.free()
			_pid_x = PID.new(kp, ki, kd)
			_pid_y = PID.new(kp, ki, kd)
			_pid_z = PID.new(kp, ki, kd)
			$Camera3D/GrabCursor.rotation = Vector3(0,0,0)
		$Camera3D/GrabCursor.visible = value
		_grabbing = value
var _grabbing_object: RigidBody3D
var _grabbing_point: Node3D
var _pid_x: PID = PID.new(kp, ki, kd)
var _pid_y: PID = PID.new(kp, ki, kd)
var _pid_z: PID = PID.new(kp, ki, kd)


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta):
	var input: Vector3 = Vector3(
		Input.get_axis("left","right"),
		0,
		Input.get_axis("forward","backward")
	)
	if(input.length() > 1):
		input = input.normalized()
	velocity.x = input.rotated(Vector3.UP, rotation.y).x * speed
	velocity.z = input.rotated(Vector3.UP, rotation.y).z * speed
	velocity += get_gravity() * delta
	move_and_slide()


func _physics_process(delta):
	if(_grabbing):
		#Position
		var measured = _grabbing_point.global_position
		var desired = $Camera3D/GrabCursor.global_position
		var force = Vector3(
			_pid_x.update(measured.x, desired.x, delta),
			_pid_y.update(measured.y, desired.y, delta),
			_pid_z.update(measured.z, desired.z, delta),
		)
		if force.length() > max_grab_force:
			force = force.normalized() * max_grab_force
		_grabbing_object.apply_central_force(force)
		
		#Rotation
		measured = _grabbing_point.global_basis.get_rotation_quaternion()
		desired = $Camera3D/GrabCursor.global_basis.get_rotation_quaternion()
		var error: Quaternion = desired * measured.inverse()
		if error.w < 0:
			error = -error
		var axis: Vector3 = error.get_axis()
		var angle: float = error.get_angle()
		var angular_error: Vector3 = axis * angle
		var torque = Vector3.ZERO
		torque += angular_error * rkp
		torque -= _grabbing_object.angular_velocity * rkd
		if torque.length() > max_grab_torque:
			torque = torque.normalized() * max_grab_torque
		_grabbing_object.apply_torque(torque)
		
		if _grabbing_point.global_position.distance_to($Camera3D/GrabCursor.global_position) > drop_range:
				_grabbing = false


func _unhandled_input(event):
	if event.is_action_pressed("jump") && is_on_floor():
		velocity.y = sqrt(2 * get_gravity().length() * jump_height)
	
	elif event.is_action_pressed("interact"):
		var forward = -$Camera3D.global_basis.z.normalized()
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create($Camera3D.global_position, $Camera3D.global_position + forward * grab_range)
		var result = space_state.intersect_ray(query)
		if result and result["collider"] is RigidBody3D:
			_grabbing_object = result["collider"]
			_grabbing_point = Node3D.new()
			_grabbing_object.add_child(_grabbing_point)
			_grabbing_point.global_position = result["position"]
			_grabbing_point.global_rotation = $Camera3D.global_rotation
			$Camera3D/GrabCursor.global_position = result["position"]
			_grabbing_object.can_sleep = false
			_grabbing = true
	
	elif event.is_action_released("interact"):
		if _grabbing:
			_grabbing = false
	
	elif event.is_action_pressed("cut"):
		var forward = -$Camera3D.global_basis.z.normalized()
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create($Camera3D.global_position, $Camera3D.global_position + forward * grab_range)
		var result = space_state.intersect_ray(query)
		if result and result.collider is BranchGroup:
			pass
			var collider: BranchGroup = result.collider
			var shape_id = result.shape
			var shape_owner = collider.shape_find_owner(shape_id)
			var branch_model = collider.shape_owner_get_owner(shape_owner)
			print(branch_model.name)
			if branch_model is BranchModel:
				var branch: Branch = branch_model.b
				var branch_bottom = branch.global_position - branch.global_basis.y * branch.length/2
				var branch_top = branch.global_position + branch.global_basis.y * branch.length/2
				var point = result.position - branch_bottom
				var branch_vector = branch_top - branch_bottom
				var t = point.dot(branch_vector) / branch_vector.length_squared()
				print(t)
				branch.damage(t, 0.5)
	
	elif event is InputEventMouseMotion:
		if Input.is_action_pressed("rotate") and _grabbing:
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.x, -event.relative.y / 1000)
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.y, -event.relative.x / 1000)
		else:
			$Camera3D.rotation.x -= event.relative.y / 1000
			rotation.y -= event.relative.x / 1000
			$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -PI/2, PI/2)
	
	elif event is InputEventJoypadMotion:
		var motion = Vector2(
			Input.get_axis("look_left","look_right"),
			Input.get_axis("look_up","look_down"),
		) * _CONTROLLER_SENS
		if Input.is_action_pressed("rotate") and _grabbing:
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.x, -motion.y / 1000)
			$Camera3D/GrabCursor.global_rotate($Camera3D.global_basis.y, -motion.x / 1000)
		else:
			$Camera3D.rotation.x -= motion.y / 1000
			rotation.y -= motion.x / 1000
			$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -PI/2, PI/2)
	
	elif event.is_action("away"):
		$Camera3D/GrabCursor.position.z -= 0.1
		$Camera3D/GrabCursor.position.z = clamp($Camera3D/GrabCursor.position.z, -grab_range, -1)
	
	elif event.is_action("near"):
		$Camera3D/GrabCursor.position.z += 0.1
		$Camera3D/GrabCursor.position.z = clamp($Camera3D/GrabCursor.position.z, -grab_range, -1)
