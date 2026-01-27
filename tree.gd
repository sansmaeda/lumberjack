extends Node3D

@export var variance_angle: Vector3 = Vector3(0.5,0.5,0.5)
@export var layers: Array[TreeLayer]
var growth: int = 0
var status: int = GROWING
enum {GROWING, DONE}
var branch_scene: PackedScene = load("res://branch.tscn")

func _ready():
	grow()
	grow()
	grow()

func grow():
	if growth >= layers.size():
		status = DONE
		print("Stopped Growing")
		return
	print("Growing")
	var layer: TreeLayer = layers[growth]
	var points = [self]
	for i in growth:
		var temp_points: Array[Branch] = []
		for p in points:
			for c in p.get_children():
				if c is Branch:
					temp_points.append(c)
		points = temp_points
	for p in points:
		for i in randf_range(layer.branch_count.x,layer.branch_count.y):
			var branch: RigidBody3D = branch_scene.instantiate()
			var length = randf_range(layer.length_range.x,layer.length_range.y)
			var thickness = randf_range(layer.thickness_range.x,layer.thickness_range.y)
			branch.length = length
			branch.thickness = thickness
			branch.inner_material = layer.inner_material
			p.add_child(branch)
			branch.rotation = Vector3.UP + Vector3(
				randf_range(-layer.max_angle,layer.max_angle),
				randf_range(-layer.max_angle,layer.max_angle),
				randf_range(-layer.max_angle,layer.max_angle)
			)
			if(p is Branch):
				branch.position += branch.basis.y * length/2 + p.basis.y * p.length/2
			else:
				branch.position += branch.basis.y * length/2
			branch.mass = layer.density * length * thickness * thickness
			branch.freeze = true
	growth += 1
