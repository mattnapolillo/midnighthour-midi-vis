extends Node3D

@export var start_position : Vector3
@export var offset_direction : Vector3
@export var scaled_offset : Vector3
@export var offset_distance : float = 10.0
@export var window_particles : Array[Node3D]

func _process(delta: float) -> void:
	var w_index = 0
	scaled_offset = start_position+(offset_direction*offset_distance)
	for particle in window_particles:
		particle.position = lerp(start_position, scaled_offset, (w_index+1.0)/window_particles.size())
		w_index += 1
