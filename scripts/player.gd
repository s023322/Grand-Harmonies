extends Node3D

enum {NONE, RIGHT, LEFT}

@export var baton_enabled: bool
@export var baton_places: Array[Node3D]
@export var baton: Node3D
@export var baton_text: Node3D
@export var env: WorldEnvironment
@export var skybox: bool
@export var fade_sprite: Sprite3D

var alpha: float = 0.0
var from_alpha: bool = false

var baton_hand: int = NONE

func _ready() -> void:
	baton.visible = false
	var interface = XRServer.find_interface("name of the plugin")
	if interface and interface.initialize():
		get_viewport().arvr = true
		get_viewport().use_xr = true
		
		Engine.physics_ticks_per_second = 90
	
	if !skybox:
		env.environment.background_mode = Environment.BG_COLOR
	
	baton_text.visible = baton_enabled

func _process(delta: float) -> void:
	if alpha > 0 && !from_alpha:
		alpha -= 2.0 * delta
	elif alpha < 1.0 && from_alpha:
		alpha += 2.0 * delta
	
	fade_sprite.modulate = Color.from_rgba8(0, 0, 0, roundi(256.0 * alpha))
	
func fade_out() -> void:
	from_alpha = true

func on_left_button_pressed(button_name: String) -> void:
	if !baton_enabled:
		return
	
	if button_name == "index_pinch" && baton_hand == NONE:
		baton.visible = true
		baton_hand = LEFT
		baton.reparent(baton_places[LEFT - 1])
		baton.global_position = baton_places[LEFT - 1].global_position
		baton.global_rotation = baton_places[LEFT - 1].global_rotation
		baton_text.visible = false
		print(baton.get_parent())

func on_right_button_pressed(button_name: String) -> void:
	if !baton_enabled:
		return

	if button_name == "index_pinch" && baton_hand == NONE:
		baton.visible = true
		baton_hand = RIGHT
		baton.reparent(baton_places[RIGHT - 1])
		baton.global_position = baton_places[RIGHT - 1].global_position
		baton.global_rotation = baton_places[RIGHT - 1].global_rotation
		baton_text.visible = false
		print(baton.get_parent())


func on_left_button_released(button_name: String) -> void:
	if !baton_enabled:
		return

	if button_name == "index_pinch" && baton_hand == LEFT:
		baton_hand = NONE
		#baton.visible = false


func on_right_button_released(button_name: String) -> void:
	if !baton_enabled:
		return
		
	if button_name == "index_pinch" && baton_hand == RIGHT:
		baton_hand = NONE
		#baton.visible = false
