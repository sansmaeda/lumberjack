extends RigidBody3D
class_name BranchGroup

# TODO Delete self when base branch is cut


func _ready():
	generate()


func generate():
	print(name, ": Generated")
	var branches: Array[Branch] = []
	for b in find_children("*", "Branch", true, false):
		branches.append(b)
	# Free all current branch models
	for m in find_children("*", "BranchModel", true, false):
		m.queue_free()
	# Generate new branch models
	for b in branches:
		var bm := BranchModel.new(b)
		bm.global_transform = b.global_transform
		add_child(bm)
		var bm_m = bm.get_child(0)
		
		var mesh = BoxMesh.new()
		var hitbox = BoxShape3D.new()
		mesh.size = Vector3(b.thickness,b.length,b.thickness)
		bm_m.mesh = mesh
		bm_m.mesh.surface_set_material(0,b.inner_material)
		hitbox.size = Vector3(b.thickness,b.length,b.thickness)
		bm.shape = hitbox
	# Calculate mass and center
	var sum_mass: float = 0
	var sum_vector: Vector3 = Vector3.ZERO
	for b in branches:
		sum_mass += b.mass
		sum_vector += b.mass * (b.global_position - global_position)
	mass = sum_mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = sum_vector / sum_mass
	print(name, " COM: ", center_of_mass)
