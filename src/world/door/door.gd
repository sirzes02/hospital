class_name Door
extends AnimatableBody3D
## A door that turns on its hinge, which is the origin of the scene.

## How far it opens, in degrees.
@export var open_angle: float = 90.0
## How many seconds it takes.
@export var open_time: float = 1.2

var is_open: bool = false

var _tween: Tween

@onready var _closed_angle: float = rotation.y


## Opens it, or closes it. In the middle of a turn, it goes back.
func interact() -> void:
	is_open = not is_open
	var angle: float = _closed_angle
	if is_open:
		angle += deg_to_rad(open_angle)

	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "rotation:y", angle, open_time)
