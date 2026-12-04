extends SpotLight3D

# battery variables
const BATTERY_DURATION := 300.0   # battery timer
const FLICKER_INTERVAL := 30.0    # flicker interval
const DIM_START := 60.0           # last minute dimming

# sway variables
const MOUSE_SWAY_AMOUNT := 0.0006
const MOUSE_SWAY_MAX := 0.12
const SWAY_RETURN_SPEED := 8.0
const WALK_SWAY_AMP := Vector2(0.015, 0.02)
const WALK_SWAY_FREQ := 2.0        #synced to player script camera bob

var battery := BATTERY_DURATION
var _flicker_timer := 0.0
var _flicker_mult := 1.0

var _base_energy: float
var _base_rotation: Vector3
var _mouse_sway := Vector2.ZERO
var _walk_t := 0.0
var _walk_strength := 0.0

@onready var player := get_tree().get_first_node_in_group("player") as CharacterBody3D

func _ready() -> void:
	_base_energy = light_energy
	_base_rotation = rotation
	Inventory.equipped_changed.connect(func(item):
		if item != Inventory.Item.FLASHLIGHT:
			visible = false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_sway.x += event.relative.x * MOUSE_SWAY_AMOUNT
		_mouse_sway.y += event.relative.y * MOUSE_SWAY_AMOUNT
		_mouse_sway = _mouse_sway.clamp(Vector2.ONE * -MOUSE_SWAY_MAX, Vector2.ONE * MOUSE_SWAY_MAX)

	if event.is_action_pressed("use_item") and Inventory.equipped == Inventory.Item.FLASHLIGHT:
		visible = not visible

func _process(delta: float) -> void:
	_update_battery(delta)
	_update_sway(delta)

# ---------- battery functionality ----------
func _update_battery(delta: float) -> void:
	if not visible:
		return

	battery = max(battery - delta, 0.0)

	# flicker on a fixed interval, independent of battery level
	_flicker_timer += delta
	if _flicker_timer >= FLICKER_INTERVAL:
		_flicker_timer -= FLICKER_INTERVAL
		_flicker()

	# dims over the last minute, then stays at the 0.25 floor
	var dim := clampf(battery / DIM_START, 0.25, 1.0)
	light_energy = _base_energy * dim * _flicker_mult

func _flicker() -> void:
	for i in 6:
		_flicker_mult = randf_range(0.0, 0.35)
		await get_tree().create_timer(randf_range(0.03, 0.1)).timeout
		_flicker_mult = randf_range(0.7, 1.0)
		await get_tree().create_timer(randf_range(0.03, 0.1)).timeout
	_flicker_mult = 1.0

# ---------- light sway ----------
func _update_sway(delta: float) -> void:
	_mouse_sway = _mouse_sway.lerp(Vector2.ZERO, delta * SWAY_RETURN_SPEED)

	var target_strength := 0.0
	if player and player.is_on_floor():
		var speed := Vector2(player.velocity.x, player.velocity.z).length()
		_walk_t += delta * speed
		target_strength = clampf(speed / 5.0, 0.0, 1.6)  # 5.0 = walk speed
	_walk_strength = lerpf(_walk_strength, target_strength, delta * 8.0)

	var walk := Vector3(
		cos(_walk_t * WALK_SWAY_FREQ * 2.0) * WALK_SWAY_AMP.x,  # pitch
		sin(_walk_t * WALK_SWAY_FREQ) * WALK_SWAY_AMP.y,        # yaw
		0.0
	) * _walk_strength

	rotation = _base_rotation + Vector3(_mouse_sway.y, _mouse_sway.x, 0.0) + walk
