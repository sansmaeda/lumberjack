class_name Branch
extends Node3D
## Class for branches held under a [BranchGroup].


const CUT_WIDTH: float = 0.05
const CUT_EPSILON: float = 0.05
const EDGE_EPSILON: float = 0.5
@export var thickness: float = 0
@export var length: float = 0
## Damage per meter of thickness
@export var toughness: float = 0
@export var inner_material: Material
@export var outer_material: Material
var mass: float = 0
var model: BranchModel
var _cuts: Array[cut] = []


func damage(pos: float, damage: float):
	var target: cut
	#Find nearby existing cuts or create a new one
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
		
		var old_branch_group: BranchGroup
		var temp = self
		while(true):
				temp = temp.get_parent()
				if temp is BranchGroup:
					old_branch_group = temp
					break
		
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
			pass
			#var new_branch: Branch = duplicate()
			#for i in get_children():
				#if i is Branch:
					#i.free()
			#print(new_branch.thickness)
			#new_branch.length = lerpf(0, length, pos)
			#length -= new_branch.length
			#get_tree().current_scene.add_child(new_branch)
			#position -= basis.y * lerpf(0, length, pos)
			#new_branch.global_position = global_position + basis.y * length/2
			#new_branch.mass = lerpf(0, mass, pos)
			#print(new_branch.mass)
			#mass -= new_branch.mass
			#new_branch.freeze = false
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
