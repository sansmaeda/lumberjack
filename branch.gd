extends RigidBody3D
class_name Branch

var thickness: float = 0.2
var length: float = 1
var toughness: float #Damage per meter of thickness
var status: int = UNCUT
var inner_material: Material
var outer_material: Material
enum {UNCUT, CUT}

func _ready():
	var mesh = BoxMesh.new()
	var hitbox = BoxShape3D.new()
	mesh.size = Vector3(thickness,length,thickness)
	$Mesh.mesh = mesh
	$Mesh.mesh.surface_set_material(0,inner_material)
	hitbox.size = Vector3(thickness,length,thickness)
	$Hitbox.shape = hitbox

func damage(pos: float, damage: float):
	print(pos," ", damage)

class cut:
	var position: float
	var progress: float
