class_name WoodType
extends Resource

@export var resource: PackedScene
@export var inner_material: Material
@export var outer_material: Material
@export var bark_thickness: float = 0.1
## Mass per cubic meter
@export var density: float = 70
## HP per meter of thickness
@export var toughness: float = 10
## Sell value per cubic meter
@export var value: float = 10
## Minimum distance from other trees
@export var min_distance: float = 2
