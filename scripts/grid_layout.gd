@tool
extends Node3D

@export var columns : int = 5:
	set(new_setting):
		columns = new_setting
		_update_layout()
@export var x_spacing : float = 1:
	set(new_setting):
		x_spacing = new_setting
		_update_layout()
@export var y_spacing : float = 1:
	set(new_setting):
		y_spacing = new_setting
		_update_layout()

var childCount : int

func _update_layout() -> void:
	var row = 0
	var col = 0
	for child in get_children():
		child.position = Vector3(x_spacing * col, child.position.y, y_spacing * row)
		col += 1
		if col >= columns:
			col = 0
			row += 1;
		
	
