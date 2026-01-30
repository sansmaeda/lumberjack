class_name Branch
extends RigidBody3D


const CUT_WIDTH: float = 0.05
const CUT_EPSILON: float = 0.05
@export var thickness: float
@export var length: float
@export var toughness: float #Damage per meter of thickness
@export var inner_material: Material
@export var outer_material: Material
var _cuts: Array[cut] = []


func _ready():
	_generate()


func _generate():
	var mesh = BoxMesh.new()
	var hitbox = BoxShape3D.new()
	mesh.size = Vector3(thickness,length,thickness)
	$Mesh.mesh = mesh
	$Mesh.mesh.surface_set_material(0,inner_material)
	hitbox.size = Vector3(thickness,length,thickness)
	$Hitbox.shape = hitbox


func damage(pos: float, damage: float):
	var target: cut
	#Find nearby existing cuts
	var handled: bool = false
	for c in _cuts:
		if abs(c.position - pos) < CUT_EPSILON:
			target = c
			handled = true
			break
	if handled == false:
		target = cut.new(pos)
		target.cut_mark = MeshInstance3D.new()
		add_child(target.cut_mark)
		_cuts.append(target)
	target.progress += damage
	
	if target.progress >= thickness * toughness:
		for c in _cuts:
			c.cut_mark.free()
		_cuts = []
		if pos * length < 0.5:
			print("Bottom cut")
			pass
		elif pos * length > length - 0.5:
			print("Top cut")
			pass
		else:
			var new_branch: Branch = duplicate()
			for i in get_children():
				if i is Branch:
					i.free()
			print(new_branch.thickness)
			new_branch.length = lerpf(0, length, pos)
			length -= new_branch.length
			get_tree().current_scene.add_child(new_branch)
			position -= basis.y * lerpf(0, length, pos)
			new_branch.global_position = global_position + basis.y * length/2
			new_branch.mass = lerpf(0, mass, pos)
			print(new_branch.mass)
			mass -= new_branch.mass
			new_branch.freeze = false
			_generate()
	else:
		# Cut mesh generation
		var mesh = BoxMesh.new()
		var width_z: float = lerpf(0, thickness+CUT_WIDTH, target.progress / (thickness * toughness))
		mesh.size = Vector3(thickness+CUT_WIDTH,CUT_WIDTH,width_z)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color.BLACK
		mesh.material = mat
		target.cut_mark.mesh = mesh
		if handled == false:
			target.cut_mark.position = Vector3(
				0,
				lerpf(-length/2, length/2, pos),
				-thickness/2-CUT_WIDTH/2+width_z/2,
			)
		target.cut_mark.position.z = -thickness/2-CUT_WIDTH/2+width_z/2
		# TODO Cut mark rotation


class cut:
	var position: float
	var progress: float = 0
	var cut_mark: MeshInstance3D
	func _init(position: float):
		self.position = position
