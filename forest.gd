extends Area3D
class_name Forest

@export var tree: WoodType


func _ready():
	generate_trees()


func generate_trees():
	const MAX_ATTEMPTS: int = 10
	
	# Generate bounding box
	var box: AABB = AABB()
	for i in get_children():
		if i is CollisionShape3D:
			var child_aabb = i.shape.get_debug_mesh().get_aabb()
			box = box.merge(child_aabb)
	print(box)
	
	
	var spawn := tree.resource


func _check_point(
	point: Vector2, 
	list: Array[Vector2],
	min: float,
	aabb: AABB,
) -> bool:
	var min_squared := min*min
	var test_point = Vector3(point.x,aabb.get_center().y,point.y)
	if !aabb.has_point(test_point): 
		return false
	for i in list:
		if point.distance_squared_to(i) < min_squared:
			return false
	return true


#func _try_generate_point(
	#origin: Vector2, 
	#min: float, max: float
#) -> Vector2:
	#pass


#func _project_point() -> Vector3:
	#pass
