extends SpotLight3D

func _ready():
	visible = false
	
func _unhandled_input(event):
	if event.is_action_pressed("Flashlight"):
		if Inventory.has_flashlight:
			visible = not visible
		
