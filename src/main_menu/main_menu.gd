extends Node2D
@export var timer: float = 3
@export var tree: TreeType
@export var spin: float = 0.05 * PI
var spawned: BranchGroup


func _ready():
	_generate_tree_loop()


func _process(delta):
	var camera := $CameraParent/Camera3D
	var hfov = deg_to_rad(camera.get_camera_projection().get_fov())
	camera.rotation.y = hfov/6
	$CameraParent.rotation.y += spin * delta


func _generate_tree_loop():
	while(true):
		if spawned: spawned.queue_free()
		spawned = tree.resource.instantiate()
		add_child(spawned)
		await get_tree().create_timer(timer).timeout
