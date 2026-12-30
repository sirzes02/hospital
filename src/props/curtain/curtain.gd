class_name Curtain
extends Node3D
## A curtain that the wind moves. The movement is in its shader.

## Too small to be seen, in meters.
const NUDGE: float = 0.0001

@onready var _cloth: MeshInstance3D = $Cloth


func _ready() -> void:
	_cloth.position.z = NUDGE


## Godot keeps the shadow of what does not move, and it does not know that the shader moves the
## cloth. A tiny step in each frame makes it draw the shadow again.
func _process(_delta: float) -> void:
	_cloth.position.z = -_cloth.position.z
