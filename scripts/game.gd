extends Node3D

@export var path: String
@export var block: PackedScene
@export var music_player: AudioStreamPlayer3D
@export var player: Node
@export var next_scene: String

var notes = []
const bpm = 120
var song_offset = 0.0
var start_time = 0.0
var current_time = 0.0

var started: bool = false
var done: bool = false

func _ready() -> void:
	var file = FileAccess.open(path, FileAccess.READ)
	var map_data = JSON.parse_string(file.get_as_text())
	file.close()

	var raw_notes = map_data["colorNotes"]

	notes = raw_notes

	set_physics_process(true)

func _physics_process(delta) -> void:
	current_time += delta

	if started && !music_player.playing && !done:
		done = true
		fade_out()

	if current_time >= 4.5 && !music_player.playing || notes.size() <= 1:
		if !started:
			music_player.play()
			started = true

	for note in notes:
		var note_time = note["b"]
		if note_time <= current_time:
			spawn_note(note)
			notes.erase(note)

func spawn_note(note) -> void:
	var instance = block.instantiate()
	var col = note["x"]
	var row = note["y"]

	instance.position = Vector3(0.25 * (col - 1.5), 0.25 * (row - 1), -25)
	
	add_child(instance)

func fade_out() -> void:
	if !done:
		return
	
	player.fade_out()

	var t: Timer = Timer.new()
	t.wait_time = 0.5
	t.one_shot = true
	t.timeout.connect(load_next)
	add_child(t)
	t.start()

func load_next() -> void:
	print("load_next")
	get_tree().change_scene_to_file("res://scenes/" + next_scene + ".tscn")
