extends StaticBody3D

func interact(player):
	get_parent().get_parent().get_parent().toggle_door()
