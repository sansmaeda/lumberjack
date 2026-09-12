extends Area3D


func _on_body_shape_entered(body_rid, body, body_shape_index, local_shape_index):
	if body is BranchGroup:
		var shape_owner = body.shape_find_owner(body_shape_index)
		var branch_model = body.shape_owner_get_owner(shape_owner)
		if branch_model is BranchModel:
			branch_model.b.sell()
			print("Signal succeeded")
