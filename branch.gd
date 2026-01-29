class_name Branch
extends RigidBody3D


const CUT_WIDTH: float = 0.05
const CUT_EPSILON: float = 0.05
var thickness: float = 0.2
var length: float = 1
var toughness: float = 10 #Damage per meter of thickness
var inner_material: Material
var outer_material: Material
var _cuts: Array[cut] = []


func _ready():
	var mesh = BoxMesh.new()
	var hitbox = BoxShape3D.new()
	mesh.size = Vector3(thickness,length,thickness)
	$Mesh.mesh = mesh
	$Mesh.mesh.surface_set_material(0,inner_material)
	hitbox.size = Vector3(thickness,length,thickness)
	$Hitbox.shape = hitbox


func damage(pos: float, damage: float):
	var target: cut
	#Find nearby existing _cuts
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
	
	#Mesh generation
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
			-thickness/2-CUT_WIDTH/2+width_z/2
		)
	target.cut_mark.position.z = -thickness/2-CUT_WIDTH/2+width_z/2


class cut:
	var position: float
	var progress: float = 0
	var cut_mark: MeshInstance3D
	func _init(position: float):
		self.position = position
