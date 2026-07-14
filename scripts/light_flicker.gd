extends OmniLight3D

@export var speed := 1.0
@export var min_energy := 0.2
@export var max_energy := 1.0
@export var noise: Noise

@export var noise_sample := 0.0
@export var time_delta: float

#func _init() -> void:
	#if noise == null:
		#noise = FastNoiseLite.new()

func _process(delta: float) -> void:
	noise_sample = (noise.get_noise_1d(time_delta)+1.0)/1.5
	light_energy = clamp(noise_sample, min_energy, max_energy)
	time_delta = time_delta + (delta*speed)
