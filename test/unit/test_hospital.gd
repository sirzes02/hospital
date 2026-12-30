extends GutTest

const HOSPITAL_SCENE: String = "res://src/world/hospital.tscn"
const ROOM_SCENE: String = "res://src/world/room.tscn"

var hospital: Node3D


func before_each() -> void:
	hospital = (load(HOSPITAL_SCENE) as PackedScene).instantiate()
	add_child_autofree(hospital)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_the_game_starts_here() -> void:
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_eq(ResourceUID.ensure_path(main), HOSPITAL_SCENE)


func test_both_rooms_are_the_same_scene() -> void:
	for room_name: String in ["RoomA", "RoomB"]:
		var room: Node = hospital.get_node_or_null(room_name)
		assert_not_null(room, room_name)
		if room != null:
			assert_eq(room.scene_file_path, ROOM_SCENE)


func test_a_room_is_only_a_room() -> void:
	var room: Node = (load(ROOM_SCENE) as PackedScene).instantiate()
	add_child_autofree(room)
	for moved: String in ["Player", "Night", "Closet"]:
		assert_null(room.get_node_or_null(moved), moved + " is not of the room now")


func test_the_player_stays_on_the_floor() -> void:
	var player: Player = hospital.get_node_or_null("Player")
	assert_not_null(player, "Put player.tscn inside hospital.tscn")
	if player == null:
		return
	await wait_physics_frames(60)
	assert_true(player.is_on_floor())
	assert_almost_eq(player.position.y, 0.0, 0.05)


func test_there_are_no_holes_from_one_room_to_the_other() -> void:
	await wait_physics_frames(3)
	# Out of the room A, along the corridor, and into the room B
	var way: Array[Vector3] = [
		Vector3(3.0, 1.0, 1.0),
		Vector3(5.4, 1.0, 1.0),
		Vector3(5.4, 1.0, -1.0),
		Vector3(7.8, 1.0, -1.0),
	]
	for i: int in way.size() - 1:
		for step: int in 49:
			var from: Vector3 = way[i].lerp(way[i + 1], step / 48.0)
			var hit: Dictionary = _ray(from, from + Vector3.DOWN * 3.0)
			if hit.is_empty() or absf(hit["position"].y) > 0.01:
				fail_test("The floor is not right under %s" % from)
				return
	pass_test("All the way has floor")


func test_the_corridor_is_closed_at_both_ends() -> void:
	await wait_physics_frames(3)
	var center: Vector3 = Vector3(5.4, 1.5, 0.0)
	for end: Vector3 in [Vector3.FORWARD, Vector3.BACK, Vector3.UP]:
		assert_false(_ray(center, center + end * 8.0).is_empty(), "Open to %s" % end)


func test_the_doors_open_to_the_corridor() -> void:
	for room_name: String in ["RoomA", "RoomB"]:
		var door: Door = hospital.get_node(room_name + "/Door")
		door.open_time = 0.1
		door.interact()
		await wait_seconds(0.3)
		var middle: Vector3 = (door.get_node("Body") as Node3D).global_position
		assert_between(middle.x, 4.2, 6.6, room_name)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	return hospital.get_world_3d().direct_space_state.intersect_ray(query)
