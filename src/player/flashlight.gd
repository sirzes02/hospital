class_name Flashlight
extends SpotLight3D
## The light in the player's hand. It uses its battery only while it is on.

## Something changed in the battery. It goes from 0, empty, to 1, full.
signal charge_changed(charge: float)

## How many seconds a full battery lasts.
@export var battery_life: float = 180.0

## From 0, empty, to 1, full.
var charge: float = 1.0:
	set(value):
		charge = clampf(value, 0.0, 1.0)
		charge_changed.emit(charge)


func _ready() -> void:
	visible = false


func _process(delta: float) -> void:
	drain(delta)


## Turns it on or off. Without battery, it stays off.
func toggle() -> void:
	visible = not visible and charge > 0.0


## Uses the battery for some seconds, and turns the light off when nothing is left.
func drain(seconds: float) -> void:
	if not visible:
		return

	charge -= seconds / battery_life

	if charge == 0.0:
		visible = false
