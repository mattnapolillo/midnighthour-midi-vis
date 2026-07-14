extends Node3D

@export var note_block: Node3D
var start_x: float = 0

var note_color: Color

func _ready() -> void:
	note_color = (note_block as GeometryInstance3D).material_override.albedo_color

func _process(delta: float) -> void:
	if position.x < start_x && position.x > -(note_block as Cube_Gen).dimensions.x:
		(note_block as GeometryInstance3D).material_override.albedo_color = note_color * 2
	else :
		(note_block as GeometryInstance3D).material_override.albedo_color = note_color
