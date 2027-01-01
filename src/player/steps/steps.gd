class_name Steps
extends AudioStreamPlayer3D
## The sound of the feet. It counts the meters, so that who does not move makes no noise.

## A foot touched the floor. The loudness goes from 0 to 1.
signal stepped(loudness: float)

## How many meters there are from one step to the next.
@export var stride: float = 0.8

var _walked: float = 0.0

## The volume of the Inspector is that of a step with a loudness of 1.
@onready var _full_volume: float = volume_linear


## Adds what the body moved, and plays a step each time that the stride is complete.
func walk(meters: float, loudness: float = 1.0) -> void:
	_walked += meters
	if _walked >= stride:
		_walked = fmod(_walked, stride)
		volume_linear = _full_volume * loudness
		play()
		stepped.emit(loudness)
