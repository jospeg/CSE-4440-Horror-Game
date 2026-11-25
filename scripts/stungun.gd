extends RayCast3D

func try_shoot() -> bool:
	force_raycast_update()
	if is_colliding():
		var target = get_collider()
		if target and target.has_method("stun"):
			target.stun()
	return true
