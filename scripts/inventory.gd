extends Node

signal equipped_changed(item: Item)
signal inventory_changed

enum Item { NONE, FLASHLIGHT, STUN_GUN }

<<<<<<< HEAD
var has_flashlight: bool = false:
	set(value):
		has_flashlight = value
		inventory_changed.emit()

var has_stunGun: bool = false:
	set(value):
		has_stunGun = value
		inventory_changed.emit()

var has_key: bool = false:
	set(value):
		has_key = value
		inventory_changed.emit()
=======
var has_flashlight: bool = false
var has_stunGun: bool = false
var has_key: bool = false
var keys_found = [ "BackDoor"]
>>>>>>> e2a37e305d119347b6ed086791dfb6d2d972411f

var equipped: Item = Item.NONE

func has_item(item: Item) -> bool:
	match item:
		Item.FLASHLIGHT: return has_flashlight
		Item.STUN_GUN: return has_stunGun
	return false

func equip(item: Item) -> void:
	if not has_item(item):
		return
	equipped = Item.NONE if equipped == item else item
	equipped_changed.emit(equipped)
