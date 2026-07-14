extends Node3D

@export var anim_player: AnimationPlayer
@export var delay := 1.0
@export var anim_name : String

func start_timer() -> void:
	await get_tree().create_timer(delay).timeout
	print("playing $s", anim_name)
	anim_player.play(anim_name)
