extends RigidBody3D
class_name BranchGroup


func _ready():
	pass


func generate() -> void:
	var branches: Array[Branch] = []
	for b in find_children("*", "Branch", true, false):
		branches.append(b)
	if branches.is_empty():
		queue_free()
		return
	# Free all current branch models
	for m in find_children("*", "BranchModel", true, false):
		m.queue_free()
	# Generate new branch models
	for b in branches:
		var bm := BranchModel.new(b)
		add_child(bm)
		bm.global_transform = b.global_transform
		var bm_m = bm.get_child(0)
		
		var mesh = _generate_branch_mesh(b.thickness, b.length, Branch.CLOSED)
		var hitbox = BoxShape3D.new()
		bm_m.mesh = mesh
		bm_m.mesh.surface_set_material(0,b.wood_type.inner_material)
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
	# Fixes inertia
	PhysicsServer3D.body_reset_mass_properties(get_rid())


func _generate_branch_mesh(w: float, l: float, state: int) -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices: PackedVector3Array
	var surface_vertices: PackedVector3Array
	var normals: PackedVector3Array
	var tangents: PackedFloat32Array
	var uvs: PackedVector2Array
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	match state:
		Branch.CLOSED:
			vertices = [
				Vector3(-w/2, -l/2, -w/2),
				Vector3(-w/2, -l/2, w/2),
				Vector3(-w/2, l/2, -w/2),
				Vector3(-w/2, l/2, w/2),
				Vector3(w/2, -l/2, -w/2),
				Vector3(w/2, -l/2, w/2),
				Vector3(w/2, l/2, -w/2),
				Vector3(w/2, l/2, w/2),
			]
			surface_vertices = [
				# Front
				vertices[0b000], vertices[0b100], vertices[0b110],
				vertices[0b000], vertices[0b110], vertices[0b010],
				# Left
				vertices[0b001], vertices[0b000], vertices[0b010],
				vertices[0b001], vertices[0b010], vertices[0b011],
				# Back
				vertices[0b101], vertices[0b001], vertices[0b011],
				vertices[0b101], vertices[0b011], vertices[0b111],
				# Right
				vertices[0b100], vertices[0b101], vertices[0b111],
				vertices[0b100], vertices[0b111], vertices[0b110],
				# Top
				vertices[0b111], vertices[0b011], vertices[0b010],
				vertices[0b111], vertices[0b010], vertices[0b110],
				# Bottom
				vertices[0b000], vertices[0b001], vertices[0b101],
				vertices[0b000], vertices[0b101], vertices[0b100],
			]
			normals = [
				# Front
				Vector3(0,0,-1), Vector3(0,0,-1), Vector3(0,0,-1),
				Vector3(0,0,-1), Vector3(0,0,-1), Vector3(0,0,-1),
				# Left
				Vector3(-1,0,0), Vector3(-1,0,0), Vector3(-1,0,0),
				Vector3(-1,0,0), Vector3(-1,0,0), Vector3(-1,0,0),
				# Back
				Vector3(0,0,1), Vector3(0,0,1), Vector3(0,0,1),
				Vector3(0,0,1), Vector3(0,0,1), Vector3(0,0,1),
				# Right
				Vector3(1,0,0), Vector3(1,0,0), Vector3(1,0,0),
				Vector3(1,0,0), Vector3(1,0,0), Vector3(1,0,0),
				# Top
				Vector3(0,1,0), Vector3(0,1,0), Vector3(0,1,0),
				Vector3(0,1,0), Vector3(0,1,0), Vector3(0,1,0),
				# Bottom
				Vector3(0,-1,0), Vector3(0,-1,0), Vector3(0,-1,0),
				Vector3(0,-1,0), Vector3(0,-1,0), Vector3(0,-1,0),
			]
			tangents = [
				# Front
				1,0,0,1, 1,0,0,1, 1,0,0,1,
				1,0,0,1, 1,0,0,1, 1,0,0,1,
				# Left
				0,0,1,1, 0,0,1,1, 0,0,1,1, 
				0,0,1,1, 0,0,1,1, 0,0,1,1, 
				# Back
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
				# Right
				0,0,-1,1, 0,0,-1,1, 0,0,-1,1, 
				0,0,-1,1, 0,0,-1,1, 0,0,-1,1, 
				# Top
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
				# Bottom
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
				-1,0,0,1, -1,0,0,1, -1,0,0,1,
			]
			uvs = [
				# Front
				Vector2(0*w,0), Vector2(1*w, 0), Vector2(1*w, l),
				Vector2(0*w,0), Vector2(1*w, l), Vector2(0*w, l),
				# Left
				Vector2(1*w,0), Vector2(2*w, 0), Vector2(2*w, l),
				Vector2(1*w,0), Vector2(2*w, l), Vector2(1*w, l),
				# Back
				Vector2(2*w,0), Vector2(3*w, 0), Vector2(3*w, l),
				Vector2(2*w,0), Vector2(3*w, l), Vector2(2*w, l),
				# Right
				Vector2(3*w,0), Vector2(4*w, 0), Vector2(4*w, l),
				Vector2(3*w,0), Vector2(4*w, l), Vector2(3*w, l),
				# Top
				Vector2(0,0), Vector2(w, 0), Vector2(w, w),
				Vector2(0,0), Vector2(w, w), Vector2(0, w),
				# Bottom
				Vector2(0,0), Vector2(w, 0), Vector2(w, w),
				Vector2(0,0), Vector2(w, w), Vector2(0, w),
			]
			arrays[Mesh.ARRAY_VERTEX] = surface_vertices
			arrays[Mesh.ARRAY_NORMAL] = normals
			arrays[Mesh.ARRAY_TANGENT] = tangents
			arrays[Mesh.ARRAY_TEX_UV] = uvs
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		Branch.BOTTOM_OPEN:
			pass
		Branch.TOP_OPEN:
			pass
		Branch.BOTH_OPEN:
			pass
		_:
			assert(false, "Invalid branch state")
	return mesh
