extends CharacterBody3D

# movement variables
var speed
const WALK_SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 4.5
const SENSITIVITY = 0.003

# bob variables
const BOB_FREQ = 2.0
const BOB_AMP = 0.08
var t_bob = 0.0

@onready var head = $head
@onready var camera = $head/Camera3D
@onready var ray : RayCast3D = $head/Camera3D/RayCast3D
@onready var stun_ray : RayCast3D = $head/Camera3D/StunRay
@onready var stair_walker: Node3D = $StairWalker
@onready var stair_ray_cast_3d: RayCast3D = $StairWalker/StairRayCast3D
@onready var front_ray_cast_3d: RayCast3D = $StairWalker/FrontRayCast3D
@onready var front_wall_ray_cast_3d: RayCast3D = $StairWalker/FrontWallRayCast3D

func _ready():
	add_to_group("player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	ray.add_exception(self)
	stun_ray.add_exception(self)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		#head.rotate_y(-event.relative.x * SENSITIVITY)
		#camera.rotate_x(-event.relative.y * SENSITIVITY)
		#camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-75), deg_to_rad(80))

		rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-75), deg_to_rad(80))
			
	if event.is_action_pressed("interact"):
		_try_interact()

	if event.is_action_pressed("equip_flashlight"):
		Inventory.equip(Inventory.Item.FLASHLIGHT)
	elif event.is_action_pressed("equip_stungun"):
		Inventory.equip(Inventory.Item.STUN_GUN)

	if event.is_action_pressed("use_item") and Inventory.equipped == Inventory.Item.STUN_GUN:
		_shoot_stun_gun()

func _try_interact() -> void:
	if not ray.is_colliding():
		return
	var target = ray.get_collider()
	if target and target.has_method("interact"):
		target.interact(self)

func _shoot_stun_gun() -> void:
	stun_ray.try_shoot()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# handle sprint
	if Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED
	else:
		speed = WALK_SPEED

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# check if on floor, cannot control movement in air
	if is_on_floor():
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			# inertia so we dont just stop on a dime
			velocity.x = lerp(velocity.x, direction.x * speed, delta * 7.0)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * 7.0)
	else:
		# inertia again
		velocity.x = lerp(velocity.x, direction.x * speed, delta * 2.0)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * 2.0)

	# head bob
	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(t_bob)

	move_and_slide()
	
	stair_handler(input_dir)

# headbob function, sin wave scaled with speed
func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	pos.y = cos(time * BOB_FREQ)/2 * BOB_AMP
	return pos

# hide func
func enter_spot():
	set_physics_process(false)
	# hiding animation?
	self.rotation_degrees = Vector3.ZERO

# exit hiding
func exit_spot():
	set_physics_process(true)

# step up function
func stair_handler(input_dir):
	if abs(input_dir.length()) > 0.1:
		stair_walker.rotation.y = atan2(-input_dir.x, -input_dir.y)
		if is_on_wall() and is_on_floor() and front_wall_ray_cast_3d:
			if stair_ray_cast_3d.is_colliding() and !front_ray_cast_3d.is_colliding():
				var step_height = stair_ray_cast_3d.get_collision_point().y - position.y
				global_position.y += step_height + 0.1
