class_name StunGun
extends RayCast3D

signal cooldown_changed(remaining: float, total: float)

const COOLDOWN := 60.0

var cooldown_remaining := 0.0

func _process(delta: float) -> void:
	if cooldown_remaining > 0.0:
		cooldown_remaining = max(cooldown_remaining - delta, 0.0)
		cooldown_changed.emit(cooldown_remaining, COOLDOWN)

func try_shoot() -> bool:
	if cooldown_remaining > 0.0:
		return false

	cooldown_remaining = COOLDOWN
	cooldown_changed.emit(cooldown_remaining, COOLDOWN)

	force_raycast_update()
	if is_colliding():
		var target = get_collider()
		if target and target.has_method("stun"):
			target.stun()
	return true
