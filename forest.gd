extends Area3D
class_name Forest

@export var tree: WoodType


func _ready():
	generate_trees()


func generate_trees():
	const MAX_ATTEMPTS: int = 10
	
	var spawn := tree.resource
	var box = _get_aabb()
	
	


func _get_aabb() -> AABB:
	var box: AABB = AABB()
	for i in get_children():
		if i is CollisionShape3D:
			var child_aabb = i.shape.get_debug_mesh().get_aabb()
			box = box.merge(child_aabb)
	return box


func _generate_point(
	origin: Vector2,
	min_dist: float,
	max_dist: float,
) -> Vector2:
	var angle: float = randf() * TAU
	var distance: float = randf_range(min_dist, max_dist)
	return origin + distance*Vector2(cos(angle), sin(angle))


func _check_point(
	point: Vector2, 
	list: Array[Vector2],
	min_dist: float,
	aabb: AABB,
) -> bool:
	var min_squared := min_dist*min_dist
	var test_point = Vector3(point.x,aabb.get_center().y,point.y)
	if !aabb.has_point(test_point): 
		return false
	for i in list:
		if point.distance_squared_to(i) < min_squared:
			return false
	return true


func _project_point(point: Vector2, aabb: AABB) -> Vector3:
	var top: float = aabb.size.y + aabb.position.y
	var bottom := aabb.position.y
	var from := Vector3(point.x, top, point.y)
	var to := Vector3(point.x, bottom, point.y)
	
	var space_state := get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to, collision_mask)
	var result = space_state.intersect_ray(query)
	if result: return result.position
	else: return Vector3.ZERO
