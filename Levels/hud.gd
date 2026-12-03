extends CanvasLayer
@export var max_health = 48.0
var health = max_health
var delayed_health = health
var time_since_last_taken_damage = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta):
	display_health_bar(delta)
	display_disks()

func display_disks():
	var stamina = get_parent().get_node("Player").stamina
	var disks = $Disks.get_children()
	for count in range(len(disks)):
		disks[count].value = stamina - count
		if stamina - count < 1:
			disks[count].tint_progress = "#244060"
		else:
			disks[count].tint_progress = "#FFFFFF"

func display_health_bar(delta):
	time_since_last_taken_damage += delta
	if time_since_last_taken_damage > 0.5:
		if delayed_health > health:
			delayed_health -= delta * 40
		else:
			delayed_health = health
	var slices = $Slices.get_children()
	for count in range(len(slices)):
		slices[count].get_node("OrangeSlice").value = (health - count * 6) + 2
		slices[count].value = (delayed_health - count * 6) + 2

#to test damage
func _on_button_pressed():
	health -= 9
	time_since_last_taken_damage = 0
