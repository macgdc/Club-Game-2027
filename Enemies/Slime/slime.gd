extends CharacterBody2D


const SPEED: int = 100
const KNOCKBACK_RES: int = 0

var is_alive: bool = true
var health: int = 100
var value: int = 1
var target = null

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var take_damage_sound = $TakeDamage
@onready var health_bar = $HealthBar


func _physics_process(delta: float) -> void:
	if is_alive and target:
		_attack(delta)


func _attack(delta: float) -> void:
	var direction = (target.position - position).normalized()
	position += direction * SPEED * delta
	animated_sprite_2d.play("attack")


func take_damage(damage: int, knockback_force: int, attacker_position: Vector2) -> void:
	health -= damage
	health_bar.update_health(health)
	if health <= 0:
		_die()
	else:
		take_damage_sound.play()
		# Knockback
		var knockback_direction = (position - attacker_position).normalized()
		var knockback = max((knockback_force - KNOCKBACK_RES), 0)
		var target_position = position + knockback_direction * knockback
		
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "position", target_position, 0.5)


func _die() -> void:
	is_alive = false
	animated_sprite_2d.play("die")
	
	take_damage_sound.pitch_scale = 0.5
	take_damage_sound.play()

	var player = get_node("/root/Main/LevelRoot/Player")
	player.gain_currency(self.value)

	# Disabling collision
	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/CollisionShape2D.set_deferred("disabled", true)

func _on_sight_body_entered(body):
	if body.name == "Player":
		target = body


func _on_sight_body_exited(body):
	if body.name == "Player" and is_alive:
		target = null
		animated_sprite_2d.play("idle")
