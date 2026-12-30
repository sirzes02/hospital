class_name Decay
extends Node
## Makes the hospital get dirtier while the player is inside.

## The material of the walls. All of them share it, so they change together.
@export var material: ShaderMaterial
## How many seconds the dirt needs to run down all the way.
@export var duration: float = 180.0

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	material.set_shader_parameter("dirt", dirt_at(_time))


## The dirt at some second, from 0 to 1. It is fast at first, and slower later.
func dirt_at(time: float) -> float:
	return ease(clampf(time / duration, 0.0, 1.0), 0.5)
