class_name Cube_Gen
extends MeshInstance3D

#@export var reload := false :
	#set(new_reload):
		#reload = false
		#_generate()
		
@export_range(1, 32) var subdivisions := 1 
	#set(new_subdivisions):
		#subdivisions = new_subdivisions
		#_generate()
		
@export var dimensions := Vector3.ONE
	#set(new_dimensions):
		#dimensions = new_dimensions
		#_generate()

@export var mesh_origin := Vector3.ZERO
	#set(new_mesh_origin):
		#mesh_origin = new_mesh_origin
		#_generate()

@export var is_midi_note := true
@export var global_pos := Vector3.ZERO
@export var vfx_scene : PackedScene
@export var vfx_spawn : Node3D

var array_mesh: ArrayMesh
var start_x: float = 0
var note_color: Color
var has_activated: bool = false
var is_active: bool = false
var emission_mult: float = 3
var note_geometry: GeometryInstance3D

func _ready() -> void:	
	note_geometry = (self as GeometryInstance3D)
	if is_midi_note && note_geometry.material_override != null:
		note_geometry.material_override.transparency = true
		note_geometry.material_override.emission_enabled = true
		note_geometry.material_override.resource_local_to_scene = false
		note_geometry.material_override.emission = note_geometry.material_override.albedo_color
		note_geometry.material_override.emission_energy_multiplier = 0.3
		note_geometry.material_override.no_depth_test = false
		note_geometry.material_override.render_priority = 20

func _process(delta: float) -> void:
	global_pos = global_position
	if is_midi_note:
		if !has_activated && (global_position.x < start_x):
		#if (global_position.x < start_x && global_position.x > -dimensions.x):
			on_note_activated()
			note_geometry.material_override.emission_energy_multiplier = 3
			#print("$s active", self.name)
			has_activated = true
			is_active = true
		if is_active && global_position.x < -((dimensions.x*0.01) * global_transform.basis.get_scale().x):
			#print(global_position.x)
			emission_mult -= clamp((delta/(dimensions.x*0.5)), 0.0, 0.3)
			note_geometry.material_override.emission_energy_multiplier = emission_mult
			if emission_mult <= 0.3:
				is_active = false

func on_note_activated() -> void:
	if vfx_scene != null:
		var vfx = vfx_scene.instantiate()
		vfx_spawn.add_child(vfx)

func _generate() -> void:
	if !array_mesh:
		array_mesh = ArrayMesh.new()
		mesh = array_mesh
	else:
		array_mesh.clear_surfaces()
		
	var surface_array = _create_cube(subdivisions)
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface_array)
	
func _assign_material(template_material: BaseMaterial3D, color: Color) -> void:
	var new_mat = template_material.duplicate()
	new_mat.albedo_color = color;
	new_mat.emission = color;
	(self as GeometryInstance3D).material_override = new_mat

func _create_plane(subdiv: int, index: int, direction: Vector3, center: Vector3) -> Array:
	var surface_array = []
	surface_array.resize(Mesh.ARRAY_MAX)
	
	var verts = PackedVector3Array()
	#var uvs = PackedVector2Array()
	var normals = PackedVector3Array()
	var indices = PackedInt32Array()
	
	direction = direction.normalized()
	var binormal = Vector3(direction.z, direction.x, direction.y) / subdiv
	var tangent = binormal.rotated(direction, PI / 2.0)
	var offset = -subdiv * (binormal + tangent) / 2.0 + center

	for x in subdiv:
		for y in subdiv:
			var vertex_offset = binormal * x + tangent * y + offset
			var index_offset = 4 * (x * subdiv + y) + index
			var origin_offset = mesh_origin * dimensions
			
			verts.append_array([
				origin_offset + dimensions * vertex_offset,
				origin_offset + dimensions * (vertex_offset + tangent),
				origin_offset + dimensions * (vertex_offset + tangent + binormal),
				origin_offset + dimensions * (vertex_offset + binormal),
			])
			
			normals.append_array([
				direction, direction, direction, direction,
			])
			
			indices.append_array([
				index_offset, index_offset + 1, index_offset + 2,
				index_offset, index_offset + 2, index_offset + 3,
			])

	surface_array[Mesh.ARRAY_VERTEX] = verts
	#surface_array[Mesh.ARRAY_TEX_UV] = uvs
	surface_array[Mesh.ARRAY_NORMAL] = normals
	surface_array[Mesh.ARRAY_INDEX] = indices
	
	return surface_array
	
func _create_cube(subdiv: int) -> Array:
	var surface_array = []
	surface_array.resize(Mesh.ARRAY_MAX)
	
	var verts = PackedVector3Array()
	#var uvs = PackedVector2Array()
	var normals = PackedVector3Array()
	var indices = PackedInt32Array()

	var directions: PackedVector3Array = [
		Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK,
	]
	
	for i: int in directions.size():
		var index = 4 * i * subdiv * subdiv
		var plane = _create_plane(subdiv, index, directions[i], directions[i] / 2.0)
		verts.append_array(plane[Mesh.ARRAY_VERTEX])
		normals.append_array(plane[Mesh.ARRAY_NORMAL])
		indices.append_array(plane[Mesh.ARRAY_INDEX])
	
	surface_array[Mesh.ARRAY_VERTEX] = verts
	#surface_array[Mesh.ARRAY_TEX_UV] = uvs
	surface_array[Mesh.ARRAY_NORMAL] = normals
	surface_array[Mesh.ARRAY_INDEX] = indices
	
	return surface_array
