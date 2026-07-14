extends Node

var midi_data: MidiData = load("res://samples/12to13_Stripped_MIDI.mid")

@export var is_playing: bool = false

@export var track_parent: Node3D
@export var audio_player: AudioStreamPlayer
@export var fountain_animator: AnimationPlayer
@export var fade_animator: AnimationPlayer
@export var model_scene: Node3D

@export var anim_start_offset: float = 20
@export var speed_scale: float = 4
@export var speed_mod: float = 0.2
@export var audio_sync_tweak: float = 0.0
@export var intro_delay: float = 10.0
@export var foreground_delay: float = 30.0
@export var fountain_delay: float = 82.0
@export var end_transition: float = 201.2
@export var fade_out_delay: float = 265
	
func _ready() -> void:
	track_parent.position.x = anim_start_offset
	track_parent.scale.x = speed_scale
	#await get_tree().create_timer(intro_delay).timeout
	#_play()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") && !is_playing:
		fade_animator.play("fade_in")
		await get_tree().create_timer(intro_delay).timeout
		_play()
	
	if is_playing:
		track_parent.position.x -= delta * (speed_scale + speed_mod)

func _play() -> void:
	print("play song")
	is_playing = true
	model_scene.start_timer()
	await get_tree().create_timer( ((anim_start_offset-(speed_scale*.1))/speed_scale) + audio_sync_tweak).timeout
	#audio_player.play()
	_play_foreground_anim()
	_play_fountain_anim()
	_play_outro_anim()
	_play_fadeout_anim()

func _play_foreground_anim() -> void:
	await get_tree().create_timer(foreground_delay).timeout
	fade_animator.play("foreground_fades")
	
func _play_fountain_anim() -> void:
	await get_tree().create_timer(fountain_delay).timeout
	fountain_animator.play("fountain_activate")
	
func _play_outro_anim() -> void:
	await get_tree().create_timer(end_transition).timeout
	fade_animator.play("13am_transition")
	
func _play_fadeout_anim() -> void:
	await get_tree().create_timer(fade_out_delay).timeout
	fade_animator.play("fade_out")

func _on_audio_stream_player_finished() -> void:
	fade_animator.play("fade_out")
