extends Node3D

func _ready() -> void:
	var particles = $"Ring Particles"
	particles.restart()
	await particles.finished
	queue_free()
