extends Resource
class_name TreeLayer


@export var max_angle: float = 0.1
@export var branch_count: Vector2i = Vector2i(1,3)
@export var thickness_range: Vector2 = Vector2(0.2,0.3)
@export var length_range: Vector2 = Vector2(0.8,1.2)
@export var bark_material: Material
@export var inner_material: Material
@export var outer_material: Material
@export var bark_thickness: float = 0.1
@export var density: float = 70
@export var toughness: float = 10
@export var value: float = 10
