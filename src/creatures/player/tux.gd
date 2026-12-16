extends CharacterBody2D

var max_speed = 0 # Don't change!
var min_walk_speed = 100
var min_run_speed = 150
var max_walk_speed = 230
var max_run_speed = 320
var current_acceleration = 0.0 # Don't change!
var walk_acceleration = 300
var run_acceleration = 400

var min_jump_height = -520
var max_jump_height = -580

var skid_threshold = 200

var holding_badguy = false
var held_badguy:CharacterBody2D = null
var badguy_stomped = false

var dead = false

func _ready() -> void:
	add_to_group("Player")
	$StompBox.add_to_group("Stomp")
	reload()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		badguy_stomped = false
	
	if position.x < 0:
		position.x = 0
	
	if position.x > Global.level_width - $CollisionShape2D.shape.size.x:
		position.x = Global.level_width - $CollisionShape2D.shape.size.x
	
	if position.y > 480:
		kill()
	
	if not Global.paused:
		if Input.is_action_just_released("player_action") and not held_badguy == null and not held_badguy.held_by == null:
			throw_object()
	
	horizontal_movement(delta)
	vertical_movement()
	move_and_slide()
	animate()

func horizontal_movement(delta: float):
	var direction = 0
	
	if Input.is_action_pressed("player_left") and not Input.is_action_pressed("player_right"):
		direction = -1
		TuxManager.facing_direction = -1
		flip_image(true)
	elif Input.is_action_pressed("player_right") and not Input.is_action_pressed("player_left"):
		direction = 1
		TuxManager.facing_direction = 1
		flip_image(false)
	elif Input.is_action_pressed("player_left") and Input.is_action_pressed("player_right"):
		direction = 0
	
	if direction == 0:
		if abs(velocity.x) < min_walk_speed:
			velocity.x = 0
		else:
			var friction = walk_acceleration * 1.5 * delta
			
			if velocity.x > 0:
				velocity.x = max(0, velocity.x - friction)
			else:
				velocity.x = min(0, velocity.x + friction)
				
		return
	
	if Input.is_action_pressed("player_action"):
		max_speed = max_run_speed
		current_acceleration = run_acceleration
	else:
		max_speed = max_walk_speed
		current_acceleration = walk_acceleration
	
	var acceleration = current_acceleration
	
	if abs(velocity.x) < min_walk_speed:
		velocity.x = direction * min_walk_speed
	
	if is_on_floor() and velocity.x * direction < 0:
		var friction = 2.0
		
		if abs(velocity.x) > skid_threshold:
			friction = 2.5
			
			if $SkidTimer.is_stopped():
				$SkidTimer.start()
		
		acceleration *= friction
	
	velocity.x += direction * (acceleration * delta)
	velocity.x = clamp(velocity.x, -max_speed, max_speed)

func vertical_movement():
	if Input.is_action_just_pressed("player_jump"):
		$JumpbufferTimer.start()
	
	if $JumpbufferTimer.time_left > 0 and is_on_floor():
		$JumpbufferTimer.stop()
		
		if abs(velocity.x) > max_walk_speed:
			velocity.y = max_jump_height
		else:
			velocity.y = min_jump_height
		
		$Jump.play()
	elif not Input.is_action_pressed("player_jump") and not is_on_floor() and not badguy_stomped:
		if velocity.y < 0:
			velocity.y = 0

func animate():
	if not $SkidTimer.time_left > 0:
		if (velocity.x == 0 or is_on_wall()) and is_on_floor():
			play_animation("stand", true)
		if (not velocity.x == 0 and not is_on_wall()) and is_on_floor():
			play_animation("walk", true)
		if not is_on_floor():
			play_animation("jump", true)
	else:
		if not $SmallImage.animation == "skid":
			play_animation("skid", true)
			$Skid.play()

func kill():
	dead = true
	get_tree().call_deferred("reload_current_scene")

# Badguys use this for Tux stomping on them
func stomp_bounce():
	badguy_stomped = true
	
	if Input.is_action_pressed("player_jump"):
		velocity.y = min_jump_height
	else:
		velocity.y = min_jump_height * 0.5

# Badguys use this for Tux stomping on them
func get_collision_bottom():
	return global_position.y + $CollisionShape2D.position.y + ($CollisionShape2D.shape.size.y / 2)

func reload():
	match (TuxManager.TuxStates):
		TuxManager.TuxStates.SMALL:
			$SmallImage.visible = true
			$BigImage.visible = false
			$FireImage.visible = false
		TuxManager.TuxStates.BIG:
			$SmallImage.visible = false
			$BigImage.visible = true
			$FireImage.visible = false
		TuxManager.TuxStates.FIRE:
			$SmallImage.visible = false
			$BigImage.visible = false
			$FireImage.visible = true

func play_animation(animation:StringName, small_included:bool):
	if small_included:
		$SmallImage.play(animation)
	
	$BigImage.play(animation)
	$FireImage.play(animation)

func flip_image(flip:bool):
	$SmallImage.flip_h = flip
	$BigImage.flip_h = flip
	$FireImage.flip_h = flip

func hold_object(object):
	# Don't hold object if the held object isn't null, or if Tux is in a cutscene or if the game is paused
	if not held_badguy == null or Global.paused:
		return
	
	held_badguy = object
	holding_badguy = true
	object.pick_up(self)

func throw_object():
	if held_badguy == null or Global.paused: # Even though this should never happen if Global.paused, it's best to be safe
		return
	
	held_badguy.throw()
	holding_badguy = false
	held_badguy = null

func stop_holding():
	holding_badguy = false
	held_badguy = null
