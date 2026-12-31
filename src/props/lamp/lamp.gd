class_name Lamp
extends Node3D
## A lamp that is about to fail. The light, the glass and the hum always get the same power.

## The energy of the light when it works well.
@export var energy: float = 0.4
## Decides when it fails. Without it, the lamp does not flicker.
@export var noise: FastNoiseLite
## How fast it goes along the noise.
@export var speed: float = 1.5

var _time: float = 0.0

@onready var _glass: MeshInstance3D = $Glass
@onready var _light: OmniLight3D = $Light
@onready var _hum: AudioStreamPlayer3D = $Hum


func _process(delta: float) -> void:
	_time += delta
	set_power(power_at(_time))


## The power at some second, from 0 to 1. The same second always gives the same.
func power_at(time: float) -> float:
	if noise == null:
		return 1.0
	return smoothstep(-0.3, -0.1, noise.get_noise_1d(time * speed))


## Gives the same power to the light, to the glass and to the hum.
func set_power(power: float) -> void:
	_light.light_energy = energy * power
	_glass.set_instance_shader_parameter("power", power)
	_hum.volume_linear = power
