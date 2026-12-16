extends Badguy
class_name Greeny

func _ready() -> void:
	$TuxDetector.connect("area_entered", _on_tux_detector_area_entered)
	$TuxDetector.connect("body_entered", _on_tux_detector_body_entered)
	$Image.play("walk")
	super()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if current_state == BadguyStates.ALIVE:
		velocity.x = direction * speed
	else:
		velocity.x = 0
	
	if is_on_wall():
		if velocity.x * get_wall_normal().x < 0:
			flip_direction()
	
	if direction == 1:
		$Image.flip_h = true
	else:
		$Image.flip_h = false
	
	move_and_slide()

func flip_direction():
	direction = -direction

func _on_tux_detector_area_entered(area):
	if area.is_in_group("Stomp"):
		if current_state == BadguyStates.DEAD:
			return
		
		if get_tux_stomp(area.get_parent(), true):
			if not Global.tux_star_invincible:
				area.get_parent().stomp_bounce()
				death_squish()
			else:
				death_fall(false)

func _on_tux_detector_body_entered(body):
	if body.is_in_group("Player") and not get_tux_stomp(body, false):
		held_badguy_check(true, body)
	if body.is_in_group("Badguy"):
		if body == self:
			return
			
		if body.kill_other_badguys:
			death_fall(false)
		if body.kill_self_on_touching_badguy:
			body.death_fall(true)
		if not body.kill_other_badguys or not body.kill_self_on_touching_badguy:
			flip_direction()
