# Midnight Hour - MIDI Visualizer Project


## video link: 
[Midnight Hour - a DELTARUNE medley](https://www.youtube.com/watch?v=hDqcQIf4drc)


### main components:

`midi_mesh_gen.gd`

i utilized G0retZ's MIDI Import plugin to build a tool that takes the midi data and instantiates node prefabs for each note, organized under track parent nodes, and populates each note node with track color, dimensions, and positional data. 
there's also functionality on this script to generate a piano roll mesh.


`cube_gen.gd`

each of the note nodes has this script on it which actually generates the note mesh based on some parameters, and handles runtime material animation based on world position, 
as well as VFX scene instantion for synced particle effects. 


`sequence_player.gd`

then brought in the model and animation assets i made in Blender (as well as created a bunch from scratch directly in Godot), and programmed a sequence to animate everything to the song!

this script handles the main animations that aren't just loops.
