extends CharacterBody2D


var walk_speed = 300.0
var sprint_speed = 450.0
var dodge_speed = 600.0
var time_left_in_dodge = 0.0
@export var stamina = 3

var last_direction: Vector2 = Vector2.RIGHT
var weapon: Weapon
@export var starting_weapon: PackedScene
@export var pivot_dist: float = 15.0

@onready var weapon_pivot = $WeaponPivot
@onready var animated_sprite_2d = $AnimatedSprite2D

func _ready() -> void:
	if starting_weapon:
		equip(starting_weapon)

func _physics_process(delta: float) -> void:
	process_movement(delta)
	#update_hitbox_offset()
	process_animation(last_direction)
	move_and_slide()
	_handle_aim()
	_handle_attack()


# ----------------------------------------------------------------
# MOVEMENT & ANIMATION
# ----------------------------------------------------------------
func process_movement(delta) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_vector("left", "right", "up", "down")
	
	if time_left_in_dodge > 0:
		velocity = last_direction * dodge_speed
	elif direction != Vector2.ZERO:
		if Input.is_action_pressed("sprint"):
			velocity = direction * sprint_speed
		else:
			velocity = direction * walk_speed
		last_direction = direction
	else:
		velocity = Vector2.ZERO
		
	if Input.is_action_just_pressed("sprint") and stamina >= 1:
		time_left_in_dodge = 0.3
		stamina -= 1
	time_left_in_dodge -= delta
	
	stamina = clampf(stamina + delta * 0.2, 0, 3)


func process_animation(direction: Vector2) -> void:
	#if is_attacking:
		#return
		#
	if velocity != Vector2.ZERO:
		play_animation("run", direction)
	else:
		play_animation("idle", direction)


func play_animation(prefix: String, dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix + "_right")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_down")


# ----------------------------------------------------------------
# Weapon
# ----------------------------------------------------------------
func _handle_aim() -> void:
	weapon_pivot.look_at(get_global_mouse_position())
	var weapon_rot = abs(weapon_pivot.rotation_degrees as int % 360)
	# Flips the weapon sprite
	if weapon_rot > 90.0 and weapon_rot < 270.0:
		weapon_pivot.scale.y = -1
		#print("left side")
	else:
		#print("right side")
		weapon_pivot.scale.y = 1
	


func _handle_attack() -> void:
	if weapon and Input.is_action_pressed("attack"):
		weapon.attack()

func equip(weapon_scene: PackedScene) -> void:
	if weapon:
		weapon.queue_free()
	weapon = weapon_scene.instantiate()
	weapon.position.x += pivot_dist
	weapon_pivot.add_child(weapon)
	

#func attack() -> void:
	#is_attacking = true
	#hitbox.monitoring = true
	#swing_sword.play()
	#play_animation("attack", last_direction)
#
#
#func _on_animated_sprite_2d_animation_finished():
	#if is_attacking:
		#is_attacking = false


# ----------------------------------------------------------------
# HITBOX
# ----------------------------------------------------------------
#func update_hitbox_offset() -> void:
	#var x := hitbox_offset.x
	#var y := hitbox_offset.y
	#
	#match last_direction:
		#Vector2.RIGHT:
			#hitbox.position = Vector2(x, y)
		#Vector2.LEFT:
			#hitbox.position = Vector2(-x, y)
		#Vector2.UP:
			#hitbox.position = Vector2(y, -x)
		#Vector2.DOWN:
			#hitbox.position = Vector2(y, x)
#
#
#func _on_hitbox_body_entered(body) -> void:
	#if is_attacking and body.is_in_group("enemy"):
		#body.take_damage(strength, position)
