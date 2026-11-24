class_name TreeLayer
extends Resource


@export var wood_type: WoodType
@export_range(0, 180, 1, "radians_as_degrees") var max_angle: float = 0.1
@export var branch_count: Vector2i = Vector2i(1,3)
@export var thickness_range: Vector2 = Vector2(0.2,0.3)
@export var length_range: Vector2 = Vector2(0.8,1.2)
