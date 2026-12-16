extends Node

var level_width = 100
var tile_size = 32
var level_name = ""
var level_author = ""
var checkpoint_reached = false
var checkpoint_position = Vector2(0, 0)
var current_level:String
var paused = false

var coins = 0
var tux_star_invincible = false
var tux_reached_end = false
var tux_state = TuxManager.current_state
