class_name Branch
extends Node3D
## Class for branches held under a [BranchGroup].


enum {CLOSED, TOP_OPEN, BOTTOM_OPEN, BOTH_OPEN}
const CUT_WIDTH: float = 0.05
const CUT_EPSILON: float = 0.05
const EDGE_EPSILON: float = 0.2
var wood_type: WoodType
var thickness: float = 0
var length: float = 0
var state: int = CLOSED
## Damage per meter of thickness
var mass: float = 0
var _cuts: Array[cut] = []


func damage(pos: float, damage: float) -> void:
	var target: cut
	# Find nearby existing cuts or create a new one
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
	
	if target.progress >= thickness * wood_type.toughness:
		for c in _cuts:
			c.cut_mark.free()
		_cuts = []
		
		var old_branch_group := get_branch_group()
		
		# Bottom cut
		if pos * length < EDGE_EPSILON:
			print("Bottom cut")
			var new_branch_group := BranchGroup.new()
			old_branch_group.get_parent().add_child(new_branch_group)
			reparent(new_branch_group)
			new_branch_group.generate()
			old_branch_group.generate()
		
		# Top cut
		elif pos * length > length - EDGE_EPSILON:
			for child_branch in get_children():
				var new_branch_group := BranchGroup.new()
				old_branch_group.get_parent().add_child(new_branch_group)
				child_branch.reparent(new_branch_group)
				new_branch_group.generate()
			old_branch_group.generate()
		
		# Middle cut
		else:
			var new_branch_group := BranchGroup.new()
			new_branch_group.name = "New Branch Group"
			var new_branch := Branch.new()
			new_branch.thickness = thickness
			new_branch.length = length * (1-pos)
			new_branch.wood_type = wood_type
			new_branch.mass = mass * (1-pos)
			new_branch_group.add_child(new_branch)
			old_branch_group.get_parent().add_child(new_branch_group)
			new_branch.global_rotation = global_rotation
			new_branch.global_position = global_position - global_basis.y * length/2 \
				+ new_branch.global_basis.y * length * pos \
				+ new_branch.global_basis.y * new_branch.length/2
			for child in get_children():
				child.reparent(new_branch)
			
			position -= basis.y * length/2
			length *= pos
			position += basis.y * length/2
			mass *= pos
			
			new_branch_group.generate()
			old_branch_group.generate()
	
	else: # target.progress < thickness * wood_type.toughness
		# Cut mesh generation
		var mesh = BoxMesh.new()
		var width_z: float = lerpf(0, thickness+CUT_WIDTH, target.progress / (thickness * wood_type.toughness))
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


func sell() -> void:
	var old_branch_group := get_branch_group()
	for child_branch in get_children():
		var new_branch_group := BranchGroup.new()
		old_branch_group.get_parent().add_child(new_branch_group)
		child_branch.reparent(new_branch_group)
		new_branch_group.generate()
	var value: float = wood_type.value * thickness * thickness * length
	GLOBAL.money += value
	if get_parent() is BranchGroup:
		old_branch_group.queue_free()
	get_parent().remove_child(self)
	queue_free()
	old_branch_group.generate()


func get_branch_group() -> BranchGroup:
	var ret: BranchGroup
	var temp = self
	while(true):
			temp = temp.get_parent()
			if temp is BranchGroup:
				ret = temp
				break
	return ret


class cut:
	var position: float
	var progress: float = 0
	var cut_mark: MeshInstance3D
	func _init(position: float):
		self.position = position
