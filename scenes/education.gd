extends Node3D

@export var speech: AudioStreamPlayer3D
@export var photos: Array[MeshInstance3D]
@export var timing: PackedFloat32Array
@export var next_scene: PackedScene
@export var next_scene_time: float = 5;
@export var player: Node
@export var ending: AudioStreamMP3
@export var starting_level: bool = false
@export var text: Label3D

const scale_speed: float = 10

var starting_scales: PackedVector3Array = []
var index: int = 0

var time: float = 1
var done: bool = false

func _ready() -> void:
	if global.final && starting_level:
		text.text = "Thank You!\nTeam 2082-901\nPA TSA States\nScore: " + str(global.score)
		speech.stream = ending
		speech.autoplay = true
		player.position.x += 5.0
	elif text != null:
		text.visible = false
	
	for i in photos:
		starting_scales.append(i.scale)
		i.scale = Vector3.ZERO

func _process(delta: float) -> void:
	for i in range(0, index):
		photos[i].scale = photos[i].scale.lerp(starting_scales[i], scale_speed * delta)

	if speech.playing && timing.size() > index:
		if timing[index] - 0.2 <= speech.get_playback_position():
			index += 1
	
	if time > 0:
		time -= delta
		if time <= 0 && !done:
			speech.play()
	
	
	if !speech.playing && time <= 0 && !done:
		done = true;
		if global.final && starting_level:
			fade_out()
		else:
			time = next_scene_time
	elif !speech.playing && time <= 0 && done:
		fade_out()
	
func fade_out(_a: Area3D = null) -> void:
	if !done:
		return
		
	player.fade_out()

	var t: Timer = Timer.new()
	t.wait_time = 0.5
	t.one_shot = true
	if !(starting_level && global.final):
		t.timeout.connect(load_next)
	add_child(t)
	t.start()
	global.final = true

func load_next() -> void:
	get_tree().change_scene_to_packed(next_scene)
