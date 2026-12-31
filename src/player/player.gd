class_name Player
extends CharacterBody3D
## The body of the player: walks with WASD and looks with the mouse.

## In meters per second: somebody who walks slowly.
const WALK_SPEED: float = 2.5
## Radians for each pixel of the mouse.
const MOUSE_SENSITIVITY: float = 0.002
## How far up and down the head goes.
const MAX_PITCH: float = deg_to_rad(85.0)

@onready var _head: Node3D = $Head
@onready var _flashlight: Flashlight = $Head/Flashlight
@onready var _reach: RayCast3D = $Head/Reach
@onready var _steps: Steps = $Steps


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## The mouse and the keys that are pressed once.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	elif event.is_action_pressed("toggle_flashlight"):
		_flashlight.toggle()
	elif event.is_action_pressed("interact"):
		interact()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## The keys that are held down, at the fixed rate of the physics.
func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var walk: Vector3 = walk_velocity(input)
	velocity.x = walk.x
	velocity.z = walk.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if is_on_floor():
		# The real velocity: who pushes against a wall does not walk
		var moved: Vector3 = get_real_velocity() * delta
		_steps.walk(Vector2(moved.x, moved.z).length())


## The body turns to the sides, and only the head goes up and down.
func look(motion: Vector2) -> void:
	rotate_y(-motion.x * MOUSE_SENSITIVITY)
	var pitch: float = _head.rotation.x - motion.y * MOUSE_SENSITIVITY
	_head.rotation.x = clampf(pitch, -MAX_PITCH, MAX_PITCH)


## Uses what is in front of the eyes, when it is near and knows how to be used.
func interact() -> void:
	var target: Object = _reach.get_collider()
	if target != null and target.has_method("interact"):
		target.call("interact")


## From the keys to a velocity in the world, for where the body looks. Forward is -Z.
func walk_velocity(input: Vector2) -> Vector3:
	return basis * Vector3(input.x, 0.0, input.y) * WALK_SPEED
