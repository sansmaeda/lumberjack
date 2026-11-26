extends CharacterBody3D
## The player character.

const _CONTROLLER_SENS: float = PI

## Move speed.
@export var speed: float = 3
## Height at the apex of the jump.
@export var jump_height: float = 1.2
## Maximum force that the player can apply when grabbing.
@export var max_grab_force: float = 200
## Maximum torque that the player can apply when grabbing.
@export var max_grab_torque: float = 20
@export var can_cut: bool = true
@export var cut_speed: float = 1

@onready var grab_point = $Camera3D/GrabPoint
@onready var grab_cursor = $GrabCursor
@onready var grab_crosshair = $GrabCrosshair

## Range that the player can initiate a grab from.
var grab_range: float = 2.5
## Tolerated distance that the player accepts before dropping an object.
var drop_range: float = 1.5
var kp = 300
var kd = 60
var rkp = 200
var rkd = 30
var _grabbing: bool = false:
	set(value):
		if _grabbing and value == false:
			if is_instance_valid(_grabbing_point):
				_grabbing_point.queue_free()
			_grabbing_point = null
			if is_instance_valid(_grabbing_object):
				_grabbing_object.can_sleep = true
			_grabbing_object = null
			grab_point.rotation = Vector3(0,0,0)
		grab_cursor.visible = value
		grab_crosshair.visible = value
		grab_crosshair.position = Vector2(get_window().size)/2
		_grabbing = value
var _grabbing_object: RigidBody3D
var _grabbing_point: Node3D


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta):
	if _grabbing && !is_instance_valid(_grabbing_object): 
		_grabbing = false
	
	var motion = Vector2(
		Input.get_axis("look_left","look_right"),
		Input.get_axis("look_up","look_down"),
	) * _CONTROLLER_SENS * delta
	if Input.is_action_pressed("rotate") and _grabbing:
		grab_point.global_rotate($Camera3D.global_basis.x, -motion.y)
		grab_point.global_rotate($Camera3D.global_basis.y, -motion.x)
	else:
		$Camera3D.rotation.x -= motion.y
		rotation.y -= motion.x
		$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -PI/2, PI/2)


func _physics_process(delta):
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
	if(_grabbing):
		_handle_grab()
		_handle_grab_cursor()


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
			grab_point.global_position = result["position"]
			_grabbing_object.can_sleep = false
			_grabbing = true
	
	elif event.is_action_released("interact"):
		if _grabbing:
			_grabbing = false
	
	elif event.is_action_pressed("cut"):
		_handle_cut()
	
	elif event is InputEventMouseMotion:
		if Input.is_action_pressed("rotate") and _grabbing:
			grab_point.global_rotate($Camera3D.global_basis.x, -event.relative.y / 1000)
			grab_point.global_rotate($Camera3D.global_basis.y, -event.relative.x / 1000)
		else:
			$Camera3D.rotation.x -= event.relative.y / 1000
			rotation.y -= event.relative.x / 1000
			$Camera3D.rotation.x = clampf($Camera3D.rotation.x, -PI/2, PI/2)
	
	elif event.is_action_pressed("away"):
		grab_point.position.z -= 0.1
		grab_point.position.z = clamp(grab_point.position.z, -grab_range, -1)
	
	elif event.is_action_pressed("near"):
		grab_point.position.z += 0.1
		grab_point.position.z = clamp(grab_point.position.z, -grab_range, -1)


func _handle_cut():
	if !can_cut: return
	if _grabbing: return
	can_cut = false
	$AxeAnimator.play("swing")
	$AxeAnimator.speed_scale = cut_speed
	var forward = -$Camera3D.global_basis.z.normalized()
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create($Camera3D.global_position, $Camera3D.global_position + forward * grab_range)
	var result = space_state.intersect_ray(query)
	if result and result.collider is BranchGroup:
		var collider: BranchGroup = result.collider
		var shape_id = result.shape
		var shape_owner = collider.shape_find_owner(shape_id)
		var branch_model = collider.shape_owner_get_owner(shape_owner)
		if branch_model is BranchModel:
			var branch: Branch = branch_model.b
			var branch_bottom = branch.global_position - branch.global_basis.y * branch.length/2
			var branch_top = branch.global_position + branch.global_basis.y * branch.length/2
			var point = result.position - branch_bottom
			var branch_vector = branch_top - branch_bottom
			var t = point.dot(branch_vector) / branch_vector.length_squared()
			branch.damage(t, 0.5)
	await get_tree().create_timer(1/cut_speed).timeout
	can_cut = true


## Called in _physics_process()
func _handle_grab():
	if !is_instance_valid(_grabbing_object):
		_grabbing_object = null
		_grabbing = false
		return
	# var standing_on_object: bool = false
	
	# Position PID
	var measured = _grabbing_point.global_position
	var desired = grab_point.global_position
	var accel_p = desired - measured
	var accel_d = -_grabbing_object.linear_velocity
	var accel = accel_p * kp + accel_d * kd
	# F=ma
	var force = accel * _grabbing_object.mass
	if force.length() > max_grab_force:
		force = force.normalized() * max_grab_force
	_grabbing_object.apply_central_force(force)
	
	# Rotation PID
	measured = _grabbing_point.global_basis.get_rotation_quaternion()
	desired = grab_point.global_basis.get_rotation_quaternion()
	var error: Quaternion = desired * measured.inverse()
	if error.w < 0:
		error = -error
	var axis: Vector3 = error.get_axis()
	var angle: float = error.get_angle()
	var angular_error: Vector3 = axis * angle
	var rot_p = angular_error
	var rot_d = -_grabbing_object.angular_velocity
	var rot = rot_p * rkp + rot_d * rkd
	var inertia = _grabbing_object.get_inverse_inertia_tensor().inverse()
	var torque: Vector3 = rot * inertia
	if torque.length() > max_grab_torque:
		torque = torque.normalized() * max_grab_torque
	_grabbing_object.apply_torque(torque)
	
	if _grabbing_point.global_position.distance_to(grab_point.global_position) > drop_range:
			_grabbing = false


func _handle_grab_cursor():
	if !is_instance_valid(_grabbing_point): return
	grab_cursor.position = $Camera3D.unproject_position(_grabbing_point.global_position)
	grab_cursor.visible = !$Camera3D.is_position_behind(_grabbing_point.global_position)
	
	grab_crosshair.position = $Camera3D.unproject_position(grab_point.global_position)
