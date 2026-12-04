extends Control

var stun_gun: StunGun

@onready var bar: ProgressBar = $ProgressBar
@onready var label: Label = $Label

func _ready() -> void:
	bar.min_value = 0.0
	bar.max_value = 1.0

	# show only once the player owns a stun gun
	Inventory.inventory_changed.connect(_update_visibility)
	_update_visibility()

	stun_gun = get_tree().get_first_node_in_group("stun_gun") as StunGun
	if stun_gun == null:
		push_warning("CooldownUI: no node in group 'stun_gun' found")
		return

	stun_gun.cooldown_changed.connect(_on_cooldown_changed)
	_on_cooldown_changed(stun_gun.cooldown_remaining, StunGun.COOLDOWN)

func _update_visibility() -> void:
	visible = Inventory.has_stunGun

func _on_cooldown_changed(remaining: float, total: float) -> void:
	bar.value = (total - remaining) / total
	if remaining > 0.0:
		label.text = "Stun gun: %ds" % ceili(remaining)
	else:
		label.text = "Stun gun: READY"
