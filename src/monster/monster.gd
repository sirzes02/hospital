class_name Monster
extends CharacterBody3D
## Something that walks around the hospital, and goes after what it hears and sees.

## In meters per second: slower than the player, for now.
const WALK_SPEED: float = 1.2
## The player can run away, but not by much.
const CHASE_SPEED: float = 2.0
## In radians per second.
const TURN_SPEED: float = 3.0
## How fast it looks around when it searches, in radians per second.
const SEARCH_SPEED: float = 1.5
## From how many meters it hears a noise with a loudness of 1.
const HEARING: float = 8.0
## The color of the eyes tells what it is thinking.
const EYES: Dictionary[Mind.State, Color] = {
	Mind.State.PATROL: Color(0.3, 0.03, 0.02),
	Mind.State.LISTEN: Color(1.0, 0.6, 0.1),
	Mind.State.CHASE: Color(1.0, 0.05, 0.02),
	Mind.State.SEARCH: Color(1.0, 0.6, 0.1),
}

## Where it goes, in order. After the last one, it starts again.
@export var route: Array[Marker3D] = []
## Who it looks for. Without it, the monster is blind.
@export var prey: Player
## How many seconds it stays at each stop.
@export var rest: float = 3.0
var mind: Mind = Mind.new()

var _stop: int = -1
var _rested: float = 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _reach: RayCast3D = $Reach
@onready var _steps: Steps = $Steps
@onready var _sight: Sight = $Sight

@onready var _glow: StandardMaterial3D = $Eyes.get_active_material(0)


func _ready() -> void:
	mind.state_changed.connect(_on_state_changed)
	_glow.emission = EYES[mind.state]


func _physics_process(delta: float) -> void:
	# The map is empty until the first update of the navigation: there are no paths yet
	if NavigationServer3D.map_get_iteration_id(_agent.get_navigation_map()) == 0:
		return

	var sees_prey: bool = _look_for_prey()
	var arrived: bool = _agent.is_navigation_finished()
	# It does not search for who it has in front
	mind.think(delta, arrived and not sees_prey)
	var walk: Vector3 = Vector3.ZERO
	match mind.state:
		Mind.State.PATROL:
			walk = _patrol(delta)
		Mind.State.LISTEN:
			turn(flat_direction(mind.clue), delta)
		Mind.State.CHASE:
			if arrived:
				turn(flat_direction(mind.clue), delta)
			else:
				walk = _follow_path(CHASE_SPEED, delta)
		Mind.State.SEARCH:
			rotate_y(SEARCH_SPEED * delta)

	velocity.x = walk.x
	velocity.z = walk.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if is_on_floor():
		var moved: Vector3 = get_real_velocity() * delta
		_steps.walk(Vector2(moved.x, moved.z).length())


## A noise, with a loudness from 0 to 1. It hears the loud ones from farther away.
func hear(place: Vector3, loudness: float) -> void:
	if global_position.distance_to(place) > HEARING * loudness:
		return
	mind.hear(place)
	if mind.state == Mind.State.CHASE:
		_agent.target_position = place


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
func walk_velocity(direction: Vector3, speed: float = WALK_SPEED) -> Vector3:
	return direction * speed * maxf(0.0, -basis.z.dot(direction))


## Opens the closed door that it has in front.
func open_door() -> void:
	var door: Door = _reach.get_collider() as Door
	if door != null and not door.is_open:
		door.interact()


## Goes after the prey when it sees it. Tells if it does.
func _look_for_prey() -> bool:
	if prey == null or not _sight.sees(prey):
		return false
	mind.see(prey.global_position)
	_agent.target_position = mind.clue
	return true


## Goes to its stop, and rests there before the next one.
func _patrol(delta: float) -> Vector3:
	if not _agent.is_navigation_finished():
		return _follow_path(WALK_SPEED, delta)
	_rested += delta
	if _rested >= rest:
		go_on()
	return Vector3.ZERO


## One more bit of the way. Gives the velocity to walk it.
func _follow_path(speed: float, delta: float) -> Vector3:
	var direction: Vector3 = flat_direction(_agent.get_next_path_position())
	turn(direction, delta)
	open_door()
	return walk_velocity(direction, speed)


func _on_state_changed(state: Mind.State) -> void:
	_glow.emission = EYES[state]
	# After a chase it goes back to the stop that it left
	if state == Mind.State.PATROL and _stop >= 0:
		_agent.target_position = route[_stop].global_position
