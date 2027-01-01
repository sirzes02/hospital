extends GutTest

const DOOR_SCENE: String = "res://src/world/door/door.tscn"
const PLAYER_SCENE: String = "res://src/player/player.tscn"
const ROOM_SCENE: String = "res://src/world/room.tscn"

var door: Door


func before_each() -> void:
	door = (load(DOOR_SCENE) as PackedScene).instantiate()
	door.open_time = 0.1
	door.rotation.y = -PI / 2.0
	add_child_autofree(door)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_starts_closed() -> void:
	assert_false(door.is_open)
	assert_almost_eq(door.rotation.y, -PI / 2.0, 0.001)


func test_opens_from_the_angle_it_has_in_the_room() -> void:
	door.interact()
	await wait_seconds(0.3)
	assert_true(door.is_open)
	assert_almost_eq(door.rotation.y, 0.0, 0.01)


func test_closes_again() -> void:
	door.interact()
	await wait_seconds(0.3)
	door.interact()
	await wait_seconds(0.3)
	assert_false(door.is_open)
	assert_almost_eq(door.rotation.y, -PI / 2.0, 0.01)


func test_goes_back_in_the_middle_of_a_turn() -> void:
	door.open_time = 0.4
	door.interact()
	await wait_seconds(0.2)
	assert_between(door.rotation.y, -1.5, -0.05)
	door.interact()
	await wait_seconds(0.6)
	assert_almost_eq(door.rotation.y, -PI / 2.0, 0.01)


func test_the_player_opens_it_only_from_near() -> void:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	player.set_physics_process(false)
	# The door goes from x = 0, z = 0 to z = 1, and the player looks to +X
	player.rotation.y = -PI / 2.0
	player.position = Vector3(-4.0, 0.0, 0.5)
	await wait_physics_frames(3)
	player.interact()
	assert_false(door.is_open, "It is too far")
	player.position.x = -1.0
	await wait_physics_frames(3)
	player.interact()
	assert_true(door.is_open, "It is near")


func test_the_door_of_the_room_covers_a_way_out() -> void:
	var room: Node3D = (load(ROOM_SCENE) as PackedScene).instantiate()
	room.position.y = 100.0
	add_child_autofree(room)
	var inside: Door = room.get_node_or_null("Door")
	assert_not_null(inside, "Put door.tscn inside room.tscn")
	if inside == null:
		return
	inside.open_time = 0.1
	await wait_physics_frames(3)
	var center: Vector3 = (inside.get_node("Body") as Node3D).global_position
	var out: Vector3 = inside.global_basis.z.normalized() * 1.5
	var space: PhysicsDirectSpaceState3D = room.get_world_3d().direct_space_state
	var way: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		center - out, center + out
	)
	assert_eq(space.intersect_ray(way).get("collider"), inside, "The door closes the way")
	inside.interact()
	await wait_seconds(0.3)
	assert_true(space.intersect_ray(way).is_empty(), "Nothing closes the way when it is open")


func test_a_door_makes_noise_when_it_is_used() -> void:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	player.set_physics_process(false)
	player.rotation.y = -PI / 2.0
	player.position = Vector3(-1.0, 0.0, 0.5)
	await wait_physics_frames(3)
	watch_signals(player)
	player.interact()
	assert_signal_emitted(player, "made_noise")
