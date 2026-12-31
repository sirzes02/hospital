extends GutTest

const LAMP_SCENE: String = "res://src/props/lamp/lamp.tscn"
const CORRIDOR_SCENE: String = "res://src/world/corridor.tscn"

var lamp: Lamp


func before_each() -> void:
	lamp = (load(LAMP_SCENE) as PackedScene).instantiate()
	add_child_autofree(lamp)
	# The tests decide the power
	lamp.set_process(false)


func test_the_light_and_the_glass_get_the_same_power() -> void:
	var light: OmniLight3D = lamp.get_node("Light")
	var glass: MeshInstance3D = lamp.get_node("Glass")
	for power: float in [0.0, 0.5, 1.0]:
		lamp.set_power(power)
		assert_almost_eq(light.light_energy, lamp.energy * power, 0.001)
		assert_almost_eq(float(glass.get_instance_shader_parameter("power")), power, 0.001)


func test_the_hum_gets_the_power_too() -> void:
	var hum: AudioStreamPlayer3D = lamp.get_node("Hum")
	for power: float in [0.0, 0.5, 1.0]:
		lamp.set_power(power)
		assert_almost_eq(hum.volume_linear, power, 0.001)


func test_the_hum_never_ends() -> void:
	var hum: AudioStreamPlayer3D = lamp.get_node("Hum")
	assert_true(hum.playing, "Turn on Autoplay")
	var sound: AudioStreamWAV = hum.stream as AudioStreamWAV
	assert_not_null(sound, "The Stream of Hum is hum.wav")
	if sound != null:
		assert_eq(sound.loop_mode, AudioStreamWAV.LOOP_FORWARD, "Import it with Loop Mode: Forward")


func test_the_power_goes_from_0_to_1() -> void:
	for i: int in 600:
		assert_between(lamp.power_at(i * 0.1), 0.0, 1.0)


func test_in_a_minute_it_fails_but_it_is_mostly_on() -> void:
	assert_not_null(lamp.noise, "Give it a FastNoiseLite")
	var on: int = 0
	var off: int = 0
	for i: int in 3600:
		var power: float = lamp.power_at(i / 60.0)
		on += int(power > 0.9)
		off += int(power < 0.1)
	assert_gt(off, 0, "It never fails")
	assert_gt(on, off * 2, "It fails too much")


func test_without_noise_it_does_not_flicker() -> void:
	lamp.noise = null
	assert_eq(lamp.power_at(3.0), 1.0)


func test_the_glass_uses_the_shader_with_its_noise() -> void:
	var glass: MeshInstance3D = lamp.get_node("Glass")
	var material: ShaderMaterial = glass.get_active_material(0) as ShaderMaterial
	assert_not_null(material, "The Glass needs a ShaderMaterial")
	if material != null:
		assert_not_null(material.get_shader_parameter("gas"), "Give a NoiseTexture2D to Gas")


func test_the_corridor_has_the_lamp() -> void:
	var corridor: Node3D = (load(CORRIDOR_SCENE) as PackedScene).instantiate()
	add_child_autofree(corridor)
	assert_true(corridor.get_node_or_null("Lamp") is Lamp, "Put lamp.tscn in the corridor")
