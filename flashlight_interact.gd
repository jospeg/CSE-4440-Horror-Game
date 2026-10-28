extends StaticBody3D

@export var pickup_delay: float = 0.0

var _picked_up := false

func interact(player) -> void:
	if _picked_up:
		return
	_picked_up = true

	$CollisionShape3D.set_deferred("disabled", true)
	
	await get_tree().create_timer(pickup_delay).timeout
	Inventory.has_flashlight = true
	Inventory.equip(Inventory.Item.FLASHLIGHT)  
	get_parent().queue_free()  
