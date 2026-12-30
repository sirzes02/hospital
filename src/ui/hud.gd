class_name Hud
extends CanvasLayer
## What is drawn over the game: for now, the battery of the flashlight.

## From here down, the battery is shown in red.
const LOW_CHARGE: float = 0.2
const LOW_COLOR: Color = Color(0.9, 0.2, 0.15)

@onready var _battery: ProgressBar = $Margin/Battery


## Shows the battery, from 0, empty, to 1, full.
func show_charge(charge: float) -> void:
	_battery.value = charge
	_battery.modulate = LOW_COLOR if charge <= LOW_CHARGE else Color.WHITE
