class_name Monster
extends CharacterBody3D
## Something that walks alone around the hospital, from one stop to the next.

## In meters per second: slower than the player, for now.
const WALK_SPEED: float = 1.2
## In radians per second.
const TURN_SPEED: float = 3.0

## Where it goes, in order. After the last one, it starts again.
@export var route: Array[Marker3D] = []
## How many seconds it stays at each stop.
@export var rest: float = 3.0

var _stop: int = -1
var _rested: float = 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _reach: RayCast3D = $Reach
@onready var _steps: Steps = $Steps


func _physics_process(delta: float) -> void:
	# The map is empty until the first update of the navigation: there are no paths yet
	if NavigationServer3D.map_get_iteration_id(_agent.get_navigation_map()) == 0:
		return

	var walk: Vector3 = Vector3.ZERO
	if _agent.is_navigation_finished():
		_rested += delta
		if _rested >= rest:
			go_on()
	else:
		var direction: Vector3 = flat_direction(_agent.get_next_path_position())
		turn(direction, delta)
		walk = walk_velocity(direction)
		open_door()

	velocity.x = walk.x
	velocity.z = walk.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if is_on_floor():
		var moved: Vector3 = get_real_velocity() * delta
		_steps.walk(Vector2(moved.x, moved.z).length())


## Leaves for the next stop of the route.
func go_on() -> void:
	if route.is_empty():
		return
	_rested = 0.0
	_stop = (_stop + 1) % route.size()
	_agent.target_position = route[_stop].global_position


## Where a point is from here, without going up or down.
func flat_direction(point: Vector3) -> Vector3:
	var way: Vector3 = point - global_position
	way.y = 0.0
	return way.normalized()


## Turns a bit to look there, by the shortest side.
func turn(direction: Vector3, delta: float) -> void:
	if direction.is_zero_approx():
		return
	# Forward is -Z, and an angle of 0 looks there
	var angle: float = atan2(-direction.x, -direction.z)
	rotation.y = rotate_toward(rotation.y, angle, TURN_SPEED * delta)


## Fast only when it already looks there: with its back to the way, it turns first.
func walk_velocity(direction: Vector3) -> Vector3:
	return direction * WALK_SPEED * maxf(0.0, -basis.z.dot(direction))


## Opens the closed door that it has in front.
func open_door() -> void:
	var door: Door = _reach.get_collider() as Door
	if door != null and not door.is_open:
		door.interact()
