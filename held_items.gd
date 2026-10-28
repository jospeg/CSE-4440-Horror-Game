extends Node3D

@onready var models := {
	Inventory.Item.FLASHLIGHT: $Flashlight,
	# Inventory.Item.STUN_GUN: $Stungun,  
}

func _ready() -> void:
	Inventory.equipped_changed.connect(_on_equipped_changed)
	_on_equipped_changed(Inventory.equipped)

func _on_equipped_changed(item: Inventory.Item) -> void:
	for key in models:
		models[key].visible = (key == item)
