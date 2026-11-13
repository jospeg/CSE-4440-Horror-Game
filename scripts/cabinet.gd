extends StaticBody3D

@onready var hide_pos: Marker3D = $hidePos
@onready var label_3d: Label3D = $Label3D

var canInteract = false
var isOccupied = false

@onready var player = get_tree().get_first_node_in_group("player")
@onready var killer = get_tree().get_first_node_in_group("killer")

func _ready() -> void:
	label_3d.hide()

func _input(event: InputEvent) -> void:
	if not canInteract: return
	
	if Input.is_action_just_pressed("interact") and not isOccupied:
		enter()
		
	elif Input.is_action_just_pressed("interact") and isOccupied:
		exit()

func enter():
	isOccupied = true
	
	killer.set_raycast_mask(2, false)
	player.global_position = hide_pos.global_position
	player.enter_spot()
	player.look_at(player.global_position - global_basis.z)
	
	label_3d.hide()
	
func exit():
	isOccupied = false
		
	killer.set_raycast_mask(2, true)
	player.global_position = global_position + global_basis.x
	player.look_at(player.global_position + global_basis.z)
	player.exit_spot()
	label_3d.show()

func handle_minigame():
	# TODO killer minigame QTE
	pass

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		set_interaction(true)
	if body.is_in_group("killer") and isOccupied:
		handle_minigame()


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		set_interaction(false)

func set_interaction(boolean: bool):
	label_3d.visible = boolean
	canInteract = boolean
