extends CharacterBody3D

# important components
@export var player_path : NodePath
@onready var nav_agent = $NavigationAgent3D
@onready var vision_ray: RayCast3D = $VisionRay
@onready var mat = $MeshInstance3D.get_surface_override_material(0)
@onready var stair_walker: Node3D = $StairWalker
@onready var stair_ray_cast_3d: RayCast3D = $StairWalker/StairRayCast3D
@onready var front_ray_cast_3d: RayCast3D = $StairWalker/FrontRayCast3D
@onready var front_wall_ray_cast_3d: RayCast3D = $StairWalker/FrontWallRayCast3D


# general variables
@export var patrol_points: Array[Node3D] = []
@export var walk_speed = 3.0
@export var chase_speed = 4.0
@export var attack_range = 0.5
@export var investigate_wait = 3.0
@export var patrol_wait = 2.0
@export var stun_wait = 2.0
@export var update_interval = 0.2
const VIEW_ANGLE = 190.0
const SMOOTHING_FACTOR = 0.2

# state machine variables
enum State {IDLE, PATROL, INVESTIGATE, CHASE, ATTACK, STUN, RETURN}
var current_state = State.IDLE

var patrol_index = 0
var patrol_timer = 0.0
var investigate_timer = 0.0
var investigate_pos: Vector3
var return_pos: Vector3
var player = null
var update_timer = 0.0
var stun_timer = 0.0


func _ready() :
	update_interval = 0.0
	add_to_group("killer")
	player = get_node(player_path)
	enter_state( State.IDLE if patrol_points.is_empty() else State.PATROL)

func _physics_process(delta: float) -> void:	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	update_path(delta)
	
	# state machine
	match current_state:
		State.IDLE:
			handle_idle()
			mat.albedo_color = Color.WHITE
		State.PATROL:
			handle_patrol(delta)
			mat.albedo_color = Color.GREEN
		State.CHASE:
			handle_chase(delta)
			mat.albedo_color = Color.RED
		State.INVESTIGATE:
			nav_agent.target_desired_distance = 1.8
			handle_investigate(delta)
			mat.albedo_color = Color.ORANGE
		State.ATTACK:
			handle_attack()
			mat.albedo_color = Color.BLACK
		State.RETURN:
			handle_return(delta)
			mat.albedo_color = Color.PURPLE
		State.STUN:
			handle_stun(delta)
			mat.albedo_color = Color.YELLOW
	
	looking()
	move_and_slide()
	stair_handler()

# state machine handlers
func handle_idle():
	if can_see_player():
		enter_state(State.CHASE)
	else:
		enter_state(State.PATROL)

func handle_patrol(delta):
	if nav_agent.is_navigation_finished():
		if patrol_timer <= 0.0:
			patrol_timer = patrol_wait
			stop_and_idle()
		else:
			patrol_timer -= delta
			if patrol_timer <= 0.0:
				go_to_next_patrol()
	else:
		move_towards(nav_agent.get_next_path_position(), walk_speed)
	
	if can_see_player():
		enter_state(State.CHASE)

func handle_chase(delta):
	if not player:
		enter_state(State.RETURN)
		return
	
	move_towards(nav_agent.get_next_path_position(), chase_speed)
	
	if global_transform.origin.distance_to(player.global_transform.origin) < attack_range:
		enter_state(State.ATTACK)
	elif not can_see_player():
		investigate_pos = player.global_transform.origin
		enter_state(State.INVESTIGATE)

func handle_investigate(delta):
	if nav_agent.is_navigation_finished():
		if investigate_timer <= 0.0:
			investigate_timer = investigate_wait
			stop_and_idle()
		else:
			investigate_timer -= delta
			if investigate_timer <= 0.0:
				enter_state(State.RETURN)
	else:
		move_towards(nav_agent.get_next_path_position(), walk_speed)
	
	if can_see_player():
		enter_state(State.CHASE)

func handle_return(delta):
	if nav_agent.is_navigation_finished():
		enter_state(State.PATROL)
	else:
		move_towards(nav_agent.get_next_path_position(), walk_speed)
	
	if can_see_player():
		enter_state(State.CHASE)


func handle_attack():
	velocity = Vector3.ZERO
	# TODO play attack anim
	# TODO await anim.animation_finished
	enter_state(State.CHASE)


func stun(duration: float = -1.0) -> void:
	if current_state == State.STUN:
		return
	stun_timer = duration if duration > 0.0 else stun_wait
	enter_state(State.STUN)
	
# TODO implement stun with stun gun
func handle_stun(delta):
	velocity.x = 0.0
	velocity.z = 0.0
	stun_timer -= delta
	if stun_timer <= 0.0:
		enter_state(State.CHASE if can_see_player() else State.RETURN)

# helper functions
func enter_state(new_state: State) :
	current_state = new_state
	match current_state:
		State.PATROL:
			patrol_timer = 0.0
			go_to_next_patrol()
		State.INVESTIGATE:
			investigate_timer = 0.0
			nav_agent.set_target_position(investigate_pos)
		State.IDLE, State.CHASE:
			return_pos = global_transform.origin

func update_agent_target():
	
	match current_state:
		State.PATROL:
			if patrol_points.size() > 0:
				nav_agent.set_target_position(patrol_points[patrol_index].global_transform.origin)
		State.INVESTIGATE:
			nav_agent.set_target_position(investigate_pos)
		State.CHASE:
			if player:
				nav_agent.set_target_position(player.global_transform.origin)
		State.RETURN:
			nav_agent.set_target_position(return_pos)

func update_path(delta):
	update_timer -= delta
	if update_timer <= 0.0:
		update_agent_target()
		update_timer = update_interval

func go_to_next_patrol():
	patrol_index = (patrol_index + 1) % patrol_points.size()
	nav_agent.set_target_position(patrol_points[patrol_index].global_transform.origin)

func move_towards(next_pos, speed):
	var dir = (next_pos - global_transform.origin)
	dir.y = 0.0
	
	# if at destination lerp to a stop
	if is_zero_approx( dir.length() ):
		velocity.x = lerp(velocity.x, 0.0, SMOOTHING_FACTOR)
		velocity.y = lerp(velocity.y, 0.0, SMOOTHING_FACTOR)
		return

	dir = dir.normalized()
	var current_facing = -global_transform.basis.z
	var new_dir = current_facing.slerp(dir, 0.12).normalized()
	look_at(global_transform.origin + new_dir, Vector3.UP)
	
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed

func stop_and_idle():
	velocity = Vector3.ZERO
	# TODO add idle animation

func set_raycast_mask(layer: int, boolean: bool):
	vision_ray.set_collision_mask_value(layer, boolean)

# when thing(player/item) emits noise, call this function from the thing and pass global_position
func sound_alert(pos: Vector3 ):
	if State not in [State.CHASE, State.ATTACK, State.STUN]:
		investigate_pos = pos
		enter_state(State.INVESTIGATE)

# vision
func can_see_player() -> bool:
	return player and vision_ray.is_colliding() and vision_ray.get_collider() == player

func looking():
	if current_state == State.STUN:
		return
	if not player:
		return
	
	var to_player = (player.global_transform.origin - global_transform.origin).normalized()
	to_player.y = 0.0
	var forward = -global_transform.basis.z
	var angle_deg = rad_to_deg(acos(clamp(forward.dot(to_player), -1.0, 1.0)))
	if angle_deg > VIEW_ANGLE * 0.5:
		return # if the player is out of killer FOV, do nothing
	
	# if the player is in FOV, turn towards them
	var ray_forward = -vision_ray.global_transform.basis.z
	var new_dir = ray_forward.slerp(to_player, SMOOTHING_FACTOR).normalized()
	vision_ray.look_at(vision_ray.global_transform.origin + new_dir, Vector3.UP)

# step up
func stair_handler():
	if is_on_wall() and is_on_floor() and front_wall_ray_cast_3d:
		if stair_ray_cast_3d.is_colliding() and !front_ray_cast_3d.is_colliding():
			var step_height = stair_ray_cast_3d.get_collision_point().y - position.y
			global_position.y += step_height + 0.1
