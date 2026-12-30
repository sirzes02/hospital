extends GutTest

const BED_SCENE: String = "res://src/props/bed/bed.tscn"
const ROOM_SCENE: String = "res://src/world/room.tscn"
const PLAYER_SCENE: String = "res://src/player/player.tscn"

var bed: StaticBody3D


func before_each() -> void:
	bed = (load(BED_SCENE) as PackedScene).instantiate()
	add_child_autofree(bed)


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_the_collision_is_as_big_as_the_model() -> void:
	var meshes: Array[Node] = bed.find_children("*", "MeshInstance3D", true, false)
	assert_eq(meshes.size(), 1)
	var body: CollisionShape3D = bed.get_node("Body")
	var box: BoxShape3D = body.shape
	var mesh: MeshInstance3D = meshes[0]
	var model: AABB = mesh.global_transform * mesh.get_aabb()
	assert_almost_eq(box.size, model.size, Vector3.ONE * 0.1)
	assert_almost_eq(body.global_position, model.get_center(), Vector3.ONE * 0.1)


func test_stops_the_player() -> void:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	player.position = Vector3(0.0, 0.01, 2.0)
	add_child_autofree(player)
	player.set_physics_process(false)
	await wait_physics_frames(2)
	assert_true(player.test_move(player.global_transform, Vector3(0.0, 0.0, -1.5)))
	assert_false(player.test_move(player.global_transform, Vector3(0.0, 0.0, 1.5)))


func test_the_room_has_a_bed_on_the_floor() -> void:
	var room: Node3D = (load(ROOM_SCENE) as PackedScene).instantiate()
	add_child_autofree(room)
	var inside: Node3D = room.get_node_or_null("Bed")
	assert_not_null(inside, "Put bed.tscn inside room.tscn")
	if inside != null:
		assert_almost_eq(inside.position.y, 0.0, 0.001)
