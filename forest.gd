extends Area3D
class_name Forest

@export var tree: TreeType


func _ready():
	generate_trees()


func _unhandled_input(event):
	if event.is_action_pressed("debug_generate_forest"):
		generate_trees()


func generate_trees():
	const MAX_ATTEMPTS: int = 10
	
	var spawn := tree.resource
	var min_dist := tree.min_distance
	var max_dist := min_dist * 2
	var box := _get_aabb()
	
	# Delete existing trees
	for child in get_children():
		if child is BranchGroup:
			child.queue_free()
	await get_tree().process_frame
	
	var points: Array[Vector2] = []
	var active: Array[Vector2] = []
	
	# Generate first point
	var center_2d := Vector2(box.get_center().x, box.get_center().z)
	var initial_point := _generate_point(center_2d, min_dist, max_dist)
	points.append(initial_point)
	active.append(initial_point)
	
	# Generate other points
	while !active.is_empty():
		var current := active[randi_range(0,active.size()-1)]
		var success := false
		for i in range(MAX_ATTEMPTS):
			var test := _generate_point(current, min_dist, max_dist)
			if _check_point(test, points, min_dist, box):
				success = true
				points.append(test)
				active.append(test)
				break
		if !success:
			active.erase(current)
	
	var projected_points: Array[Vector3] = []
	
	for i in points:
		var test = _project_point(i, box)
		if test == null: continue
		
		var space_state := get_world_3d().direct_space_state
		var query := PhysicsPointQueryParameters3D.new()
		query.position = test
		query.collision_mask = 1
		query.collide_with_areas = true
		var result := space_state.intersect_point(query)
		for hit in result:
			if hit.collider == self:
				projected_points.append(test)
				break
	
	for point in projected_points:
		var new_tree = spawn.instantiate()
		add_child(new_tree)
		new_tree.global_position = point


func _get_aabb() -> AABB:
	var box: AABB = AABB()
	var first := true
	for i in get_children():
		if i is CollisionShape3D:
			var local_aabb = i.shape.get_debug_mesh().get_aabb()
			var global_aabb = i.global_transform * local_aabb
			if first:
				first = false
				box = global_aabb
			else: box = box.merge(global_aabb)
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


func _project_point(point: Vector2, aabb: AABB) -> Variant:
	var top: float = aabb.size.y + aabb.position.y
	var bottom := aabb.position.y
	var from := Vector3(point.x, top, point.y)
	var to := Vector3(point.x, bottom, point.y)
	
	var space_state := get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to, collision_mask)
	var result = space_state.intersect_ray(query)
	if result: return result.position
	else: return null
