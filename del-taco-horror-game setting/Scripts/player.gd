extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5
var crouch_speed = 2.5

#var sensitivity = 0.003
@onready var camera = $head/Camera3DCamera3D
@onready var collision = $CollisionShape3D
@onready var headbob = $head/AnimationPlayer
@onready var head = $head

var crouch_height = 0.5
var stand_height = 1.8
var crouching = false


func _ready() -> void:
	#$head/AnimationPlayer.play("headbob")
	collision.shape = collision.shape.duplicate()
	collision.shape.height = scale.y
	collision.position.y = scale.y / 1.8
	
	head.position.y = stand_height
	headbob.play("headbob")


func crouch():
	if Input.is_action_just_pressed("crouch"):
		crouching = !crouching
		if crouching:
			$CollisionShape3D.shape.height = crouch_height
		else:
			$CollisionShape3D.shape.height = scale.y 


func _process(delta):
	if Input.is_action_just_pressed("escape"):
		get_tree().quit()



func _physics_process(delta: float) -> void:
	# add crouch function
	crouch()
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		if $head/AnimationPlayer.speed_scale != 1.0:
			$head/AnimationPlayer.speed_scale = 1.0
		
		if !crouching:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		elif crouching:
			velocity.x = direction.x * crouch_speed
			velocity.z = direction.z * crouch_speed
	else:
		if $head/AnimationPlayer.speed_scale != 0.0:
			$head/AnimationPlayer.speed_scale = 0.0
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
