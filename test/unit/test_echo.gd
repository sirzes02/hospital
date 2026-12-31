extends GutTest

const HOSPITAL_SCENE: String = "res://src/world/hospital.tscn"
const BUS: StringName = &"Echo"

var hospital: Node3D


func before_each() -> void:
	hospital = (load(HOSPITAL_SCENE) as PackedScene).instantiate()
	add_child_autofree(hospital)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_the_bus_has_only_the_echo() -> void:
	var bus: int = AudioServer.get_bus_index(BUS)
	assert_ne(bus, -1, "Add the bus Echo in the Audio panel")
	if bus == -1:
		return
	assert_eq(AudioServer.get_bus_effect_count(bus), 1)
	var reverb: AudioEffectReverb = AudioServer.get_bus_effect(bus, 0) as AudioEffectReverb
	assert_not_null(reverb, "The effect is a Reverb")
	if reverb != null:
		assert_eq(reverb.dry, 0.0, "The clean sound already goes to Master")


func test_every_place_has_its_echo() -> void:
	for place: String in ["RoomA", "RoomB", "Corridor"]:
		var echo: Area3D = hospital.get_node_or_null(place + "/Echo")
		assert_not_null(echo, place)
		if echo != null:
			assert_true(echo.reverb_bus_enabled, place)
			assert_eq(echo.reverb_bus_name, BUS, place)
			# Without it, the area takes the clean sound away and leaves only the echo
			assert_true(echo.audio_bus_override, place + ": turn on Audio Bus > Override")
			assert_eq(echo.audio_bus_name, &"Master", place)


func test_the_corridor_has_more_echo_than_a_room() -> void:
	var corridor: Area3D = hospital.get_node("Corridor/Echo")
	var room: Area3D = hospital.get_node("RoomA/Echo")
	assert_gt(corridor.reverb_bus_amount, room.reverb_bus_amount)


func test_the_sounds_are_inside_an_echo() -> void:
	await wait_physics_frames(3)
	for path: String in ["Player/Steps", "Corridor/Lamp/Hum"]:
		var sound: AudioStreamPlayer3D = hospital.get_node(path)
		var query: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
		query.position = sound.global_position
		query.collision_mask = sound.area_mask
		query.collide_with_areas = true
		query.collide_with_bodies = false
		var found: Array[Dictionary] = hospital.get_world_3d().direct_space_state.intersect_point(
			query
		)
		assert_eq(found.size(), 1, path + ": look at its Area Mask, and at the box of Echo")
