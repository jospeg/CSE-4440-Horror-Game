extends CanvasLayer

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

var can_pause: bool = true   # set to false in menus/cutscenes
var _previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_HIDDEN

func _ready() -> void:
	visible = false
	resume_button.pressed.connect(resume)
	quit_button.pressed.connect(get_tree().quit)

func _unhandled_input(event: InputEvent) -> void:
	if not can_pause:
		return
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()

func pause() -> void:
	get_tree().paused = true
	visible = true
	_previous_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_crosshair_visible(false)
	resume_button.grab_focus()

func resume() -> void:
	get_tree().paused = false
	visible = false
	Input.mouse_mode = _previous_mouse_mode
	_set_crosshair_visible(true)

func _set_crosshair_visible(value: bool) -> void:
	# Looks up whatever crosshair exists in the current scene
	for node in get_tree().get_nodes_in_group("crosshair"):
		node.visible = value
