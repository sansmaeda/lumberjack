extends BranchGroup
## A tree. 
##
## Randomly generates branches based on parameters.


enum {GROWING, DONE}
@export var layers: Array[TreeLayer]
@export var timer_range: Vector2 = Vector2(1,5)
var status: int = GROWING
var _growth: int = 0


func _ready():
	# TODO Grow over time
	full_grow()


func full_grow():
	while status == GROWING:
		grow()


func grow():
	if !status == GROWING:
		return
	elif _growth >= layers.size():
		status = DONE
		return
	var layer: TreeLayer = layers[_growth]
	#Find branch spawn points based on current growth
	var points = [self]
	for i in _growth:
		var temp_points: Array[Branch] = []
		for p in points:
			for c in p.get_children():
				if c is Branch:
					temp_points.append(c)
		points = temp_points
	for p in points:
		for i in randf_range(layer.branch_count.x, layer.branch_count.y):
			var branch: Branch = Branch.new()
			var length = randf_range(layer.length_range.x, layer.length_range.y)
			var thickness = randf_range(layer.thickness_range.x, layer.thickness_range.y)
			branch.length = length
			branch.thickness = thickness
			branch.inner_material = layer.inner_material
			branch.outer_material = layer.outer_material
			branch.toughness = layer.toughness
			p.add_child(branch)
			branch.rotation = Vector3.UP + Vector3(
				randf_range(-layer.max_angle, layer.max_angle),
				randf_range(-layer.max_angle, layer.max_angle),
				randf_range(-layer.max_angle, layer.max_angle),
			)
			if p is Branch:
				branch.global_position += branch.global_basis.y * length/2 + p.global_basis.y * p.length/2
			else:
				branch.position = branch.basis.y * length/2
				print(name, " Length:", length/2, ", Distance: ", branch.position.length())
			branch.mass = layer.density * length * thickness * thickness
	generate()
	_growth += 1
