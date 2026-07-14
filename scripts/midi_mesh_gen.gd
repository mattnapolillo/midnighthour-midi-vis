@tool
extends Node3D

@export var generate_piano := false :
	set(new_generate_piano):
		generate_piano = false
		_generate_piano()
		
@export var generate_tracks := false :
	set(new_generate_tracks):
		generate_tracks = false
		_generate_tracks()
		
#@export var start_playback := false :
	#set(new_start_playback):
		#start_playback = false
		#_play()

@export var track_count: int = 8
@export var piano_roll_height: float = 22
@export var anim_start_offset: float = 20

@export var white_key_material: Material
@export var black_key_material: Material

@export var track_materials: Array[Material]
@export var track_material: BaseMaterial3D
@export var track_colors: ColorPalette
@export var piano_roll: Node3D
@export var track_parent: Node3D

var midi_data: MidiData = load("res://samples/12amRP_MIDI.mid")
var piano_octave_amount: int = 10
var key_dimensions: Vector3

const OCTAVE_KEYS = [0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0]

func _init() -> void:
	print("init")
	key_dimensions = Vector3(
		piano_roll_height * 0.1,
		piano_roll_height / (piano_octave_amount * 12),
		0.1
	)
	
func _generate_tracks() -> void:
	if track_parent.get_children().size() > 0:
		for track in track_parent.get_children():
			for note_mesh in track.get_children():
				note_mesh.array_mesh.clear_surfaces()
				note_mesh.queue_free()
			track.queue_free()
	
	for track in track_count:
		_generate_track(track+2)
		
	#_generate_track(2) # Sub Bass
	#_generate_track(3) # Bass Synth
	#_generate_track(4) # Lead Synth
	track_parent.position.x = anim_start_offset


func _generate_piano() -> void:	
	if piano_roll.get_child_count() > 0:
		for key in piano_roll.get_children():
			(key as Cube_Gen).array_mesh.clear_surfaces()
			key.queue_free()
	
	key_dimensions = Vector3(
		piano_roll_height * 0.1,
		piano_roll_height / (piano_octave_amount * 12),
		0.1
	)
	
	var key_num = 0
	for octave in piano_octave_amount:
		# Build keys
		for key in OCTAVE_KEYS.size():
			var key_mesh = Cube_Gen.new()
			key_mesh.mesh_origin = Vector3(0.5, 0, 0)
			key_mesh.material_override = black_key_material if OCTAVE_KEYS[key] else white_key_material
			key_mesh.dimensions = key_dimensions * Vector3(0.7, 1, 1) if OCTAVE_KEYS[key] else key_dimensions
			piano_roll.add_child(key_mesh)
			key_mesh.owner = get_tree().edited_scene_root
			key_mesh.position.y = (key_num * key_dimensions.y) - (piano_roll_height * 0.5)
			key_mesh.position.x = -key_dimensions.x
			key_mesh._generate()
			key_mesh.name = MidiData.NOTES_KEYS[key_num % 12]
			key_num += 1

func _generate_note(note: int, start_time: float, end_time: float, note_name: String, track_index: int, track_node: Node3D) -> void:
#	Instantiate MeshInstance3D and add to scene

	var note_mesh = Cube_Gen.new()
	note_mesh.mesh_origin = Vector3(0.5, 0, 0)
	note_mesh._assign_material(track_material, track_colors.colors[track_index-2])
	note_mesh.dimensions = Vector3((end_time - start_time), key_dimensions.y, 0.1)
	note_mesh.is_midi_note = true
	track_node.add_child(note_mesh)
	note_mesh.owner = get_tree().edited_scene_root
	note_mesh.position.y = (note * key_dimensions.y) - (piano_roll_height * 0.5)
	note_mesh.position.x = start_time
	note_mesh.position.z = (track_index-2)*.05 + 0.3
	note_mesh.name = note_name
	note_mesh._generate()

func _generate_track(track_index: int):
	var track_node := Node3D.new()
	track_node.name = "track_%d" % (track_index-2)
	track_parent.add_child(track_node)
	track_node.owner = get_tree().edited_scene_root
	
	var initial_delay := midi_data.tracks[0].get_offset_in_seconds()
	var index = 0
	var tempo_map: Array[Vector2i] = midi_data.tracks[0].get_tempo_map()
	var us_per_beat := tempo_map[index].y
	#var time: int = 0
	var e_index = 0
	for event in midi_data.tracks[track_index].events:
		initial_delay += midi_data.header.convert_to_seconds(us_per_beat, event.delta_time)
		var instrument := event as MidiData.Text
		if instrument != null:
			print("Generating track for: %s" % instrument.text)
		var note_on := event as MidiData.NoteOn
		if note_on != null:
			#print("Playing %s : %d " % [note_on.note_name, note_on.note] + (" at %f" % round_to_dec(initial_delay, 2) ))
			var note_end_delay = initial_delay
			# Look for note end
			for off_event in midi_data.tracks[track_index].events.slice(e_index + 1):
				note_end_delay += midi_data.header.convert_to_seconds(us_per_beat, off_event.delta_time)
				var note_off := off_event as MidiData.NoteOff
				if note_off != null:
					if note_off.note == note_on.note:
						# Found note end. Generate note mesh
						#print("Generating Note: %s" % note_off.note_name)
						_generate_note(note_on.note, initial_delay, note_end_delay, note_on.note_name, track_index, track_node)
						break
		e_index += 1

func round_to_dec(num: float, digit: int):
	return round(num * pow(10.0, digit)) / pow(10.0, digit)
