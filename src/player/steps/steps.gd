class_name Steps
extends AudioStreamPlayer3D
## The sound of the feet. It counts the meters, so that who does not move makes no noise.

## How many meters there are from one step to the next.
@export var stride: float = 0.8

var _walked: float = 0.0


## Adds what the body moved, and plays a step each time that the stride is complete.
func walk(meters: float) -> void:
	_walked += meters
	if _walked >= stride:
		_walked = fmod(_walked, stride)
		play()
