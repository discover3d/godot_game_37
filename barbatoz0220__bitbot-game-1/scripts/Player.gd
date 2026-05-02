extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every  frame. 'delta' is the elapsed time since the previous frame.
func _process(delta): 
	
	# Movement
	var direction = Input.get_vector("Left", "Right", "Up", "Down")
	position += direction * 200 * delta
	
	# Primary Action
	if (Input.is_action_pressed("Primary Action")):
		print("Shooting laser...")
	
	# Secondary Action
	if (Input.is_action_pressed("Secondary Action")):
		print("Shooting grenade...")
