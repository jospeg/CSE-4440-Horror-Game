extends StaticBody3D

signal button_pressed

@onready var mesh: MeshInstance3D = $MeshInstance3D

func interact(interactor: Node) -> void:
	print("Interact Test on ", name)
	button_pressed.emit()
