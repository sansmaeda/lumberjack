class_name BranchModel
extends CollisionShape3D
## Class that holds the collider and mesh of a [Branch]

var b: Branch

func _init(branch: Branch):
	b = branch
	var mesh:= MeshInstance3D.new()
	mesh.name = "Mesh"
	add_child(mesh) 
