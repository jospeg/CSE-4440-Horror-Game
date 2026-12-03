extends Node

signal equipped_changed(item: Item)

enum Item { NONE, FLASHLIGHT, STUN_GUN }

var has_flashlight: bool = false
var has_stunGun: bool = false
var has_key: bool = false
var keys_found = [ "BackDoor"]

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
