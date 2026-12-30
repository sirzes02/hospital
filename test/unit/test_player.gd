extends GutTest

const PLAYER_SCENE: String = "res://src/player/player.tscn"
const ROOM_SCENE: String = "res://src/world/room.tscn"

var player: Player


func before_each() -> void:
	player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	# Nothing falls while a test looks at it
	player.set_physics_process(false)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_has_its_nodes() -> void:
	assert_true(player.get_node_or_null("Body") is CollisionShape3D)
	assert_true(player.get_node_or_null("Head/Camera") is Camera3D)
	assert_true(player.get_node_or_null("Head/Flashlight") is Flashlight)


func test_holds_the_flashlight_near_the_eyes() -> void:
	var camera: Camera3D = player.get_node("Head/Camera")
	var flashlight: Flashlight = player.get_node("Head/Flashlight")
	assert_between(camera.position.distance_to(flashlight.position), 0.1, 0.5)


func test_forward_is_minus_z() -> void:
	var velocity: Vector3 = player.walk_velocity(Vector2(0.0, -1.0))
	assert_almost_eq(velocity, Vector3(0.0, 0.0, -Player.WALK_SPEED), Vector3.ONE * 0.001)


func test_walks_where_the_body_looks() -> void:
	player.rotation.y = PI / 2.0
	var velocity: Vector3 = player.walk_velocity(Vector2(0.0, -1.0))
	assert_almost_eq(velocity, Vector3(-Player.WALK_SPEED, 0.0, 0.0), Vector3.ONE * 0.001)


func test_the_mouse_to_the_right_turns_the_body_to_the_right() -> void:
	player.look(Vector2(100.0, 0.0))
	assert_almost_eq(player.rotation.y, -100.0 * Player.MOUSE_SENSITIVITY, 0.0001)


func test_the_mouse_up_raises_only_the_head() -> void:
	player.look(Vector2(0.0, -100.0))
	var head: Node3D = player.get_node("Head")
	assert_almost_eq(head.rotation.x, 100.0 * Player.MOUSE_SENSITIVITY, 0.0001)
	assert_almost_eq(player.rotation.x, 0.0, 0.0001)


func test_the_head_does_not_turn_over() -> void:
	player.look(Vector2(0.0, -10000.0))
	var head: Node3D = player.get_node("Head")
	assert_almost_eq(head.rotation.x, Player.MAX_PITCH, 0.0001)


func test_the_room_has_a_player_that_stays_on_the_floor() -> void:
	var room: Node3D = (load(ROOM_SCENE) as PackedScene).instantiate()
	add_child_autofree(room)
	var inside: Player = room.get_node_or_null("Player")
	assert_not_null(inside, "Put player.tscn inside room.tscn")
	if inside == null:
		return
	await wait_physics_frames(60)
	assert_true(inside.is_on_floor())
	assert_almost_eq(inside.position.y, 0.0, 0.05)
