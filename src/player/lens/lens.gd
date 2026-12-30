class_name Lens
extends CanvasLayer
## What the eyes do to the picture. With less battery there is more fear, and it looks worse.

## The fear starts when the battery gets here.
const CALM_CHARGE: float = 0.4

@onready var _screen: ColorRect = $Screen


## Changes the fear for a battery that goes from 0, empty, to 1, full.
func show_charge(charge: float) -> void:
	var material: ShaderMaterial = _screen.material
	material.set_shader_parameter("fear", fear_at(charge))


## The fear for some battery, from 0, calm, to 1, terrified.
func fear_at(charge: float) -> float:
	return 1.0 - smoothstep(0.0, CALM_CHARGE, charge)
