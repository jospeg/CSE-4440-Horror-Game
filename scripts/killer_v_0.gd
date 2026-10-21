extends CharacterBody3D

# important components
@export var player_path : NodePath
@onready var nav_agent = $NavigationAgent3D
@onready var vision_ray: RayCast3D = $VisionRay

# general variables
@export var patrol_points: Array[Node3D] = []
@export var walk_speed = 3.0
@export var chase_speed = 4.0
@export var attack_range = 1.5
@export var investigate_wait = 3.0
@export var patrol_wait = 2.0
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


func _ready() :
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
		State.PATROL:
			handle_patrol(delta)
		State.CHASE:
			handle_chase()
	
	move_and_slide()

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
		else:
			patrol_timer -= delta
			if patrol_timer <= 0.0:
				go_to_next_patrol()
	else:
		move_towards(nav_agent.get_next_path_position(), walk_speed)
	
	if can_see_player():
		enter_state(State.CHASE)

func handle_chase():
	nav_agent.set_target_position(player.global_position)
	var next_nav_point = nav_agent.get_next_path_position()
	velocity = (next_nav_point - global_position).normalized() * chase_speed

func handle_investigate():
	pass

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

# vision
func can_see_player() -> bool:
	return player and vision_ray.is_colliding() and vision_ray.get_collider() == player
