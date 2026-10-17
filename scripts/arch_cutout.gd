extends CSGCylinder3D

func _onready() :
	operation = CSGShape3D.OPERATION_UNION

func _on_test_cube_button_pressed() -> void:
	operation = CSGShape3D.OPERATION_SUBTRACTION
