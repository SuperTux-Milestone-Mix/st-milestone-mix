extends Node2D

var last_tux_x = 0.0 # float

@export_file("*.ogg") var music = "res://data/music/forest.ogg"

@export var width = 100

@export var level_name = "Unnamed"
@export var level_creator = "Unnamed"

const hud = preload("res://src/hud/hud.tscn")

func _ready() -> void:
	Music.play_music(music)
	Global.level_width = width * Global.tile_size
	
	var hud_2 = hud.instantiate()
	get_tree().current_scene.add_child(hud_2)
	
	if not get_node_or_null("Camera") == null:
		$Camera.limit_left = 0
		$Camera.limit_top = 0
		$Camera.limit_bottom = 480
		$Camera.limit_right = Global.level_width

func _physics_process(_delta: float) -> void:
	if not get_node_or_null("Camera") == null:
		if not get_node_or_null("Tux") == null:
			$Camera.global_position.x = $Tux.global_position.x
