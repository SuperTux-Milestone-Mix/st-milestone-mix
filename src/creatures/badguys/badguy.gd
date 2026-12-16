extends CharacterBody2D
class_name Badguy

enum BadguyStates
{
	ALIVE,
	DEAD
}

enum HeldBadguyStates
{
	NORMAL,
	FLAT,
	MOVINGFLAT,
	HELD
}

var current_state = BadguyStates.ALIVE
var current_heldbadguy_state = HeldBadguyStates.NORMAL

@export var direction = -1
@export var speed = 80
@export var death_time = 2

var kill_other_badguys = false
var kill_self_on_touching_badguy = false

var flammable = true

var smart = false

var held_by:CharacterBody2D = null

var jumpy = false
var bouncing = false

func _ready() -> void:
	add_to_group("Badguy")
	$TuxDetector.add_to_group("BadguyTuxDetector")

func held_badguy_check(stompable:bool, tux:CharacterBody2D):
	if not tux.holding_badguy:
		if not Global.tux_star_invincible:
			tux.kill()
		else:
			if stompable:
				death_fall(false)
			else:
				death_fall(true)
	else:
		if stompable:
			death_fall(false)
		else:
			death_fall(false)
		
		tux.held_badguy.death_fall(true)
		tux.stop_holding()

func death_fall(held:bool):
	if current_state == BadguyStates.DEAD:
		return
	
	current_state = BadguyStates.DEAD
	
	if held:
		current_heldbadguy_state = HeldBadguyStates.FLAT
		
		if not held_by == null:
			held_by.stop_holding()
			held_by = null
	
	$TuxDetector.set_deferred("monitoring", false)
	$TuxDetector.set_deferred("monitorable", false)
	
	if jumpy:
		$TuxDetectorLeft.set_deferred("monitoring", false)
		$TuxDetectorRight.set_deferred("monitoring", false)
		$TuxDetectorLeft.set_deferred("monitorable", false)
		$TuxDetectorRight.set_deferred("monitorable", false)
	
	velocity.x = 0
	velocity.y = 0
	
	$Collision.set_deferred("disabled", true)
	$Image.flip_v = true
	$Fall.play()

func death_squish():
	if current_state == BadguyStates.DEAD:
		return
	
	current_state = BadguyStates.DEAD
	
	$TuxDetector.set_deferred("monitoring", false)
	$TuxDetector.set_deferred("monitorable", false)
	
	set_collision_layer_value(4, true)
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	
	$Squish.play()
	$Image.play("squished")
	
	await get_tree().create_timer(death_time).timeout
	
	queue_free()

func get_tux_stomp(tux:CharacterBody2D, area:bool):
	if tux.dead:
		return false
	
	if area:
		return tux.get_real_velocity().y > 0
	else:
		if tux.get_collision_bottom() < (get_collision_top() + 16):
			return true
		
		return false

func get_collision_top():
	return global_position.y + $Collision.position.y - ($Collision.shape.size.y / 2)
