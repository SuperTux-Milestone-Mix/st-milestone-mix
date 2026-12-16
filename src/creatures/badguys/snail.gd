extends Badguy
class_name Snail

var wait_to_collide = 0.0

var previous_velocity_x = 0

var bounce_timer = 0.0

@export var movingflat_speed = 500

@export var image_offset_x_left = 30.0 # miletux leftover, remove later
@export var image_offset_x_right = 30.0 # miletux leftover, remove later

@export var ground_detector_x_left = 0.0
@export var ground_detector_x_right = 30.0

var gd_was_colliding = true

@export var wait_time = 0.25

func _ready() -> void:
	$TuxDetector.connect("area_entered", _on_td_area_entered)
	$TuxDetector.connect("body_entered", _on_td_body_entered)
	super()

func _physics_process(delta: float) -> void:
	if Global.paused:
		velocity.x = 0
		velocity.y = 0
		return
	
	if wait_to_collide > 0:
		wait_to_collide -= delta
	
	if not is_on_floor() and not current_heldbadguy_state == HeldBadguyStates.HELD:
		velocity += get_gravity() * delta
	
	if current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT:
		kill_other_badguys = true
		kill_self_on_touching_badguy = false
		set_collision_mask_value(1, true)
		set_collision_mask_value(9, true)
		set_collision_layer_value(3, false)
		set_collision_mask_value(3, false)
		set_collision_layer_value(5, true)
	elif current_heldbadguy_state == HeldBadguyStates.HELD:
		kill_other_badguys = true
		kill_self_on_touching_badguy = true
		set_collision_mask_value(1, false)
		set_collision_mask_value(9, false)
		set_collision_layer_value(3, false)
		set_collision_mask_value(3, false)
		set_collision_layer_value(5, true)
	else:
		kill_other_badguys = false
		kill_self_on_touching_badguy = false
		set_collision_mask_value(1, true)
		set_collision_mask_value(9, true)
		set_collision_layer_value(3, true)
		set_collision_mask_value(3, true)
		set_collision_layer_value(5, false)
	
	if current_state == BadguyStates.ALIVE:
		if direction == -1:
			$GroundDetector.position.x = ground_detector_x_left
		else:
			$GroundDetector.position.x = ground_detector_x_right
		
		if not $GroundDetector.is_colliding() and is_on_floor() and gd_was_colliding and current_heldbadguy_state == HeldBadguyStates.NORMAL:
			flip_direction()
	
	if current_heldbadguy_state == HeldBadguyStates.HELD and not held_by == null:
		if TuxManager.facing_direction == -1:
			direction = -1
			global_position.x = held_by.global_position.x - image_offset_x_left
		else:
			direction = 1
			global_position.x = held_by.global_position.x + image_offset_x_right
		
		if TuxManager.current_state == TuxManager.TuxStates.SMALL:
			global_position.y = held_by.global_position.y - (held_by.get_node("CollisionShape2D").shape.size.y / 8)
		else:
			global_position.y = held_by.global_position.y - (held_by.get_node("CollisionShape2D").shape.size.y / 4)
	
	animate()
	move()
	
	# These were moved to be after the move function to fix a bug
	if is_on_wall() and not current_heldbadguy_state == HeldBadguyStates.FLAT:
		if velocity.x * get_wall_normal().x < 0:
			flip_direction()
	if current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT and is_on_wall():
		if velocity.x * get_wall_normal().x < 0:
			$Ricochet.play()
	
	previous_velocity_x = velocity.x
	gd_was_colliding = $GroundDetector.is_colliding()
	
	move_and_slide()

func animate():
	if Global.paused:
		return
	
	if current_heldbadguy_state == HeldBadguyStates.NORMAL:
		if current_state == BadguyStates.ALIVE:
			$Image.play("walk")
		else:
			$Image.play("flat")
	else:
		$Image.play("flat")
	
	if direction == -1:
		$Image.flip_h = false
	else:
		$Image.flip_h = true

func flip_direction():
	direction = -direction

func move():
	if Global.paused:
		return
	
	if not current_state == BadguyStates.DEAD:
		if current_heldbadguy_state == HeldBadguyStates.NORMAL:
			velocity.x = direction * speed
		elif current_heldbadguy_state == HeldBadguyStates.FLAT or current_heldbadguy_state == HeldBadguyStates.HELD:
			velocity.x = 0
			if current_heldbadguy_state == HeldBadguyStates.HELD:
				velocity.y = 0
		elif current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT:
			velocity.x = direction * movingflat_speed

func _on_td_area_entered(area):
	if Global.paused:
		return
	
	if area.is_in_group("Stomp") and not current_state == BadguyStates.DEAD:
		interact(area, null, null, null)
	if area.is_in_group("TuxDetector") and not area.get_parent() == self:
		interact(null, null, null, area.get_parent())

func _on_td_body_entered(body):
	if Global.paused:
		return
	
	if (body.is_in_group("Player") and current_heldbadguy_state == HeldBadguyStates.HELD) or current_state == BadguyStates.DEAD:
		return
	
	if body.is_in_group("Player") and not wait_to_collide > 0:
		interact(null, body, null, null)
	elif body.is_in_group("Badguy") and not body == self:
		interact(null, null, null, body)

func interact(stomp, tux, fireball, holdable): # TODO: Add Fireball bullets later
	if Global.paused:
		return
	
	if not stomp == null and tux == null and fireball == null and holdable == null:
		if current_state == BadguyStates.DEAD:
			return
		
		if get_tux_stomp(stomp.get_parent(), true):
			if not Global.tux_star_invincible:
				stomp.get_parent().stomp_bounce()
			else:
				death_fall(true)
				stomp.get_parent().stop_holding()
				return
			
			if wait_to_collide <= 0:
				if current_heldbadguy_state == HeldBadguyStates.NORMAL or current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT:
					turn_flat()
				elif current_heldbadguy_state == HeldBadguyStates.FLAT:
					if stomp.get_parent().global_position.x < global_position.x + 16:
						turn_movingflat(1)
					elif stomp.get_parent().global_position.x > global_position.x + 16:
						turn_movingflat(-1)
					elif stomp.get_parent().global_position.x == global_position.x + 16:
						turn_movingflat(1)
	if stomp == null and not tux == null and fireball == null and holdable == null:
		if wait_to_collide <= 0:
			if current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT or current_heldbadguy_state == HeldBadguyStates.NORMAL:
				if not get_tux_stomp(tux, false):
					held_badguy_check(false, tux)
			elif current_heldbadguy_state == HeldBadguyStates.FLAT:
				if Input.is_action_pressed("player_action") and tux.held_badguy == null:
					if not Global.tux_star_invincible:
						tux.hold_object(self)
					else:
						death_fall(true)
				else:
					if not Global.tux_star_invincible:
						turn_movingflat(TuxManager.facing_direction)
					else:
						death_fall(true)
			else:
				if not Global.tux_star_invincible:
					turn_movingflat(TuxManager.facing_direction) # i honestly forgot why this is here
				else:
					death_fall(true)
	if stomp == null and tux == null and not fireball == null and holdable == null:
		fireball.queue_free()
		death_fall(true)
	if stomp == null and tux == null and fireball == null and not holdable == null:
		if holdable == self:
			print(":(")
			return
		
		if not holdable is Snail: # HACK?
			print(":-(")
			return
		
		if current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT:
			if holdable.current_heldbadguy_state == HeldBadguyStates.MOVINGFLAT:
				holdable.death_fall(true)
				death_fall(true)
				return
			holdable.death_fall(true)
			return
		
		if current_heldbadguy_state == HeldBadguyStates.HELD:
			holdable.death_fall(true)
			death_fall(true)

func turn_movingflat(dir:int):
	if Global.paused:
		return
	
	current_heldbadguy_state = HeldBadguyStates.MOVINGFLAT
	direction = dir
	velocity.x = direction * movingflat_speed
	wait_to_collide = wait_time
	set_collision_layer_value(3, false)
	set_collision_layer_value(5, true)
	$Kick.play()

func turn_flat():
	if Global.paused:
		return
	
	current_heldbadguy_state = HeldBadguyStates.FLAT
	velocity.x = 0
	wait_to_collide = wait_time
	set_collision_layer_value(3, true)
	set_collision_layer_value(5, false)
	$Stomp.play()

func pick_up(tux:CharacterBody2D):
	if Global.paused:
		return
	
	current_heldbadguy_state = HeldBadguyStates.HELD
	held_by = tux

func throw():
	if Global.paused:
		return
	
	turn_movingflat(TuxManager.facing_direction)
	held_by = null
