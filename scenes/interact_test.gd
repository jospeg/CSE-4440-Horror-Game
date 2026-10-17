extends StaticBody3D

@onready var mesh: MeshInstance3D = $MeshInstance3D

func interact(interactor: Node) -> void:
	Inventory.has_key = true
	queue_free()
	
