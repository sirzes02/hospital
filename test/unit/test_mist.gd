extends GutTest

const NIGHT: String = "res://src/world/night.tres"
const HOSPITAL: String = "res://src/world/hospital.tscn"

var hospital: Node3D


func before_each() -> void:
	hospital = (load(HOSPITAL) as PackedScene).instantiate()
	add_child_autofree(hospital)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_there_is_a_bit_of_fog_everywhere() -> void:
	var night: Environment = load(NIGHT) as Environment
	assert_true(night.volumetric_fog_enabled, "Volumetric Fog > Enabled in night.tres")
	assert_between(night.volumetric_fog_density, 0.01, 0.06)
	# With 0.9, the light leaves a trail in the fog when the player turns
	assert_almost_eq(night.volumetric_fog_temporal_reprojection_amount, 0.5, 0.01)


func test_the_mist_has_its_shader_and_its_clouds() -> void:
	var mist: FogVolume = hospital.get_node_or_null("Mist") as FogVolume
	assert_not_null(mist, "Put a FogVolume called Mist in hospital.tscn")
	if mist == null:
		return
	var material: ShaderMaterial = mist.material as ShaderMaterial
	assert_not_null(material, "Its material has to be a ShaderMaterial, not a FogMaterial")
	if material == null:
		return
	assert_eq(material.shader.get_mode(), Shader.MODE_FOG)
	assert_true(material.get_shader_parameter("clouds") is Texture3D, "Fill Clouds")


func test_the_mist_covers_the_floor_of_all_the_hospital() -> void:
	var mist: FogVolume = hospital.get_node_or_null("Mist") as FogVolume
	assert_not_null(mist)
	if mist == null:
		return
	var box: AABB = AABB(mist.global_position - mist.size / 2.0, mist.size)
	# From the far corner of the room A to the far corner of the room B
	for corner: Vector3 in [Vector3(-4.0, 0.1, -5.0), Vector3(14.8, 0.1, 5.0)]:
		assert_true(box.has_point(corner), "There is no mist at %s" % corner)


func test_the_lights_are_seen_in_the_fog() -> void:
	var flashlight: Light3D = hospital.get_node("Player/Head/Flashlight")
	assert_almost_eq(flashlight.light_volumetric_fog_energy, 1.5, 0.01)
	var lamp: Light3D = hospital.get_node("Corridor/Lamp/Light")
	assert_almost_eq(lamp.light_volumetric_fog_energy, 6.0, 0.01)
