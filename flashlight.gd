extends SpotLight3D

func _ready():
	Inventory.equipped_changed.connect(func(item):
		if item != Inventory.Item.FLASHLIGHT:
			visible = false)

func _unhandled_input(event):
	if event.is_action_pressed("use_item") and Inventory.equipped == Inventory.Item.FLASHLIGHT:
		visible = not visible
