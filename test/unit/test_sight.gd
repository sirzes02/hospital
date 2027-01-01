extends GutTest

const MONSTER_SCENE: String = "res://src/monster/monster.tscn"
const PLAYER_SCENE: String = "res://src/player/player.tscn"

var monster: Monster
var sight: Sight
var player: Player
var flashlight: Flashlight


func before_each() -> void:
	monster = (load(MONSTER_SCENE) as PackedScene).instantiate()
	add_child_autofree(monster)
	monster.set_physics_process(false)
	sight = monster.get_node("Sight")
	player = (load(PLAYER_SCENE) as PackedScene).instantiate()
	add_child_autofree(player)
	player.set_physics_process(false)
	flashlight = player.get_node("Head/Flashlight")


func after_each() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_sees_in_front_and_not_behind() -> void:
	assert_true(sight.covers(Vector3(0.0, 1.7, -3.0), 1.0))
	assert_false(sight.covers(Vector3(0.0, 1.7, 3.0), 1.0))
	assert_false(sight.covers(Vector3(3.0, 1.7, 0.0), 1.0), "It is at its side")


func test_turns_its_eyes_with_the_body() -> void:
	monster.rotation.y = PI
	assert_true(sight.covers(Vector3(0.0, 1.7, 3.0), 1.0))


func test_the_flashlight_gives_the_player_away() -> void:
	await _put_player(Vector3(0.0, 0.0, -sight.reach * 0.5))
	assert_false(sight.sees(player), "Too far, in the dark")
	flashlight.toggle()
	assert_true(sight.sees(player), "Look at the layer of Player, and at the mask of Sight")


func test_sees_in_the_dark_who_is_near() -> void:
	await _put_player(Vector3(0.0, 0.0, -1.5))
	assert_true(sight.sees(player))


func test_a_wall_or_a_door_hides_the_player() -> void:
	await _put_player(Vector3(0.0, 0.0, -2.5))
	flashlight.toggle()
	assert_true(sight.sees(player), "There is nothing in the middle yet")
	for layer: int in [1, 2]:
		var wall: StaticBody3D = StaticBody3D.new()
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		(shape.shape as BoxShape3D).size = Vector3(3.0, 4.0, 0.1)
		wall.add_child(shape)
		wall.collision_layer = 0
		wall.set_collision_layer_value(layer, true)
		wall.position = Vector3(0.0, 1.0, -1.2)
		add_child(wall)
		await wait_physics_frames(2)
		assert_false(sight.sees(player), "It sees through the layer %d" % layer)
		wall.free()
		await wait_physics_frames(2)


func test_chases_who_it_sees_without_any_doubt() -> void:
	await _put_player(Vector3(0.0, 0.0, -1.5))
	monster.prey = player
	monster._look_for_prey()
	assert_eq(monster.mind.state, Mind.State.CHASE)
	assert_eq(monster.mind.clue, player.global_position)


func test_without_a_prey_it_is_blind() -> void:
	await _put_player(Vector3(0.0, 0.0, -1.5))
	assert_false(monster._look_for_prey())
	assert_eq(monster.mind.state, Mind.State.PATROL)


func _put_player(place: Vector3) -> void:
	player.position = place
	await wait_physics_frames(2)
