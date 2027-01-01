class_name Husk
extends Node3D
## What is seen of the monster. It is told how fast it goes, and it moves the legs.

## The speed that the Walk animation was made for, in meters per second, with our scale.
const WALK_PACE: float = 1.55
## Under this speed, it mixes walking with standing still.
const SLOW: float = 0.6
## How fast the animation follows a change of speed, in meters per second squared.
const SMOOTHNESS: float = 4.0

var _speed: float = 0.0

@onready var _tree: AnimationTree = $AnimationTree
@onready
var _glow: StandardMaterial3D = $Armature/GeneralSkeleton/Head/LeftEye.get_active_material(0)


## The legs go as fast as the floor, so that the feet do not slide.
func walk(speed: float, delta: float) -> void:
	_speed = move_toward(_speed, speed, SMOOTHNESS * delta)
	_tree.set("parameters/Walking/blend_amount", clampf(_speed / SLOW, 0.0, 1.0))
	_tree.set("parameters/Pace/scale", _speed / WALK_PACE)


## Changes the color of the eyes.
func glow(color: Color) -> void:
	_glow.emission = color
