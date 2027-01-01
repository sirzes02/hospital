class_name Mind
extends RefCounted
## What the monster has in its head, and when it changes. It knows nothing about nodes.

signal state_changed(state: State)

enum State { PATROL, LISTEN, CHASE, SEARCH }

## For this long after the first noise, it is not sure. Who stops in time is safe.
const DOUBT_TIME: float = 0.8
## How many seconds it listens before it forgets.
const LISTEN_TIME: float = 4.0
## How many seconds it looks around where the last noise was.
const SEARCH_TIME: float = 6.0

var state: State = State.PATROL
## Where it heard or saw something for the last time.
var clue: Vector3 = Vector3.ZERO

var _time: float = 0.0


## Something sounded there.
func hear(place: Vector3) -> void:
	clue = place
	match state:
		State.PATROL:
			_change(State.LISTEN)
		State.LISTEN when _time >= DOUBT_TIME:
			_change(State.CHASE)
		State.SEARCH:
			_change(State.CHASE)


## Somebody is there, in front of its eyes: it has no doubt.
func see(place: Vector3) -> void:
	clue = place
	if state != State.CHASE:
		_change(State.CHASE)


## Lets the time pass. It needs to know if the body is already where it was going.
func think(delta: float, arrived: bool) -> void:
	_time += delta
	match state:
		State.LISTEN when _time >= LISTEN_TIME:
			_change(State.PATROL)
		State.CHASE when arrived:
			_change(State.SEARCH)
		State.SEARCH when _time >= SEARCH_TIME:
			_change(State.PATROL)


func _change(next: State) -> void:
	state = next
	_time = 0.0
	state_changed.emit(state)
